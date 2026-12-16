local NewTipsBoxLayer = {}

NewTipsBoxLayer.__index = NewTipsBoxLayer

local LuaResManager = require("Utils.LuaResManager")

function NewTipsBoxLayer:New(parentTransform, index, onfinished)
    local self = {}
    setmetatable(self, NewTipsBoxLayer)

    LuaResManager:loadRes(
        "TwoStage",
        "NewTipsBox",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end
    )

    self.onfinish = onfinished

    self.tex_info = Util.FindChild(self.transform, "info"):GetComponent("Text")
    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnClickHideInfo()
        end
    )

    self:RefeshInfo(index)

    --返回键注册
    DD:AddBackBtn(function (  )
        self:OnClickHideInfo();
    end);

    return self
end

--显示弹出字体
function NewTipsBoxLayer:RefeshInfo(index)
    -- local sysJo = LG.AssetMgr.SystemNoteDic[index];
    self.tex_info.text = index
    if self.endCo then
        coroutine.stop(self.endCo)
        self.endCo =nil;
    end
    self.endCo = coroutine.start(
        function()
            coroutine.wait(2) 
            self:OnClickHideInfo()
        end, self.transform
    )
end

function NewTipsBoxLayer:OnClickHideInfo()
    if self.endCo then
        coroutine.stop(self.endCo)
        self.endCo =nil;
    end
    --删除一个返回键
    DD:DelOneBackBtn()
    self.onfinish(self)
    destroy(self.gameObject)

end

return NewTipsBoxLayer

local AsyncUI = require("Utils.AsyncUI")
local NewTipsBoxLayer = {}

NewTipsBoxLayer.__index = NewTipsBoxLayer

local LuaResManager = require("Utils.LuaResManager")

function NewTipsBoxLayer:New(parentTransform, index, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, NewTipsBoxLayer)
    self.parentTransform = parentTransform
    self.index = index
    self.onfinished = onfinished
    self._uiClass = NewTipsBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.NewTipsBox", AsyncUI.pack(parentTransform, index, onfinished), onloadcomplete)
end

function NewTipsBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/NewTipsBox"
    }, oncomplete)
end

function NewTipsBoxLayer:afterpreload(parentTransform, index, onfinished)



    LuaResManager:loadRes(
        "TwoStage",
        "NewTipsBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.onfinish = onfinished

    self.tex_info = Util.FindChild(self.transform, "info"):GetComponent("Text")
    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnClickHideInfo()
        end, true, false)
    )

    self:RefeshInfo(index)

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:OnClickHideInfo();
    end, true, false));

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
        AsyncUI.action(function()
            if not AsyncUI.wait(2) then return end
            self:OnClickHideInfo()
        end, true, false), self.transform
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


AsyncUI.install(NewTipsBoxLayer, "ControllerLayer.TwoStageBox.NewTipsBox", 4, true)
return NewTipsBoxLayer

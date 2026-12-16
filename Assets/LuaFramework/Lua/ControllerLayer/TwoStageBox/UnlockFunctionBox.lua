local AsyncUI = require("Utils.AsyncUI")
local UnlockFunctionBox = {}

UnlockFunctionBox.__index = UnlockFunctionBox

local LuaResManager = require("Utils.LuaResManager")

function UnlockFunctionBox:New(parentTransform, index, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, UnlockFunctionBox)
    self.parentTransform = parentTransform
    self.index = index
    self.onfinished = onfinished
    self._uiClass = UnlockFunctionBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.UnlockFunctionBox", AsyncUI.pack(parentTransform, index, onfinished), onloadcomplete)
end

function UnlockFunctionBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/UnlockFunctionBox"
    }, oncomplete)
end

function UnlockFunctionBox:afterpreload(parentTransform, index, onfinished)



    LuaResManager:loadRes(
        "TwoStage",
        "UnlockFunctionBox",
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
function UnlockFunctionBox:RefeshInfo(index)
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

function UnlockFunctionBox:OnClickHideInfo()
    if self.endCo then
        coroutine.stop(self.endCo)
        self.endCo =nil;
    end
    --删除一个返回键
    DD:DelOneBackBtn()
    self.onfinish(self)
    destroy(self.gameObject)

end


AsyncUI.install(UnlockFunctionBox, "ControllerLayer.TwoStageBox.UnlockFunctionBox", 4, true)
return UnlockFunctionBox

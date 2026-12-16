local AsyncUI = require("Utils.AsyncUI")
local VivoLawLayer = {}
 
local LuaResManager = require("Utils.LuaResManager");
VivoLawLayer.__index = VivoLawLayer 

function VivoLawLayer:New(parentTransform, name, onFinish, onloadcomplete)
    local self = {}
    setmetatable(self, VivoLawLayer)
    self.parentTransform = parentTransform
    self.name = name
    self.onFinish = onFinish
    self._uiClass = VivoLawLayer
    return AsyncUI.begin(self, "ControllerLayer.VivoLawLayer", AsyncUI.pack(parentTransform, name, onFinish), onloadcomplete)
end

function VivoLawLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/LoginVivo/BiliBiliLaw",
        "UI/LoginVivo/BiliBiliYhxy",
        "UI/LoginVivo/VivoLaw",
        "UI/LoginVivo/VivoYhxy"
    }, oncomplete)
end

function VivoLawLayer:afterpreload(parentTransform, name, onFinish)


    
    LuaResManager:loadRes(
        "LoginVivo",
        name,
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end, true, false)
    )
    local confirm_btn = self.transform:Find("Law/confirm"):GetComponent("JButton")
    --confirm
    confirm_btn:SetOnClickLuaCallback(AsyncUI.action(function ()
        destroy(self.gameObject)
    end, true, false))

    return self

end


AsyncUI.install(VivoLawLayer, "ControllerLayer.VivoLawLayer", 4, true)
return VivoLawLayer

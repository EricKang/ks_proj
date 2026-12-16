local VivoLawLayer = {}
 
local LuaResManager = require("Utils.LuaResManager");
VivoLawLayer.__index = VivoLawLayer 

function VivoLawLayer:New(parentTransform,name,onFinish)
    local self = {}
    setmetatable(self, VivoLawLayer)
    
    LuaResManager:loadRes(
        "LoginVivo",
        name,
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end
    )
    local confirm_btn = self.transform:Find("Law/confirm"):GetComponent("JButton")
    --confirm
    confirm_btn:SetOnClickLuaCallback(function ()
        destroy(self.gameObject)
    end)

    return self
end

return VivoLawLayer

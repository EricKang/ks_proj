local AsyncUI = require("Utils.AsyncUI")
local GachaController2Layer = {}

GachaController2Layer.__index = GachaController2Layer

local GBLua = require "Entity.GBLua"

local LuaResManager = require("Utils.LuaResManager")



function GachaController2Layer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, GachaController2Layer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = GachaController2Layer
    return AsyncUI.begin(self, "ControllerLayer.GachaController2Layer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function GachaController2Layer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Gacha/GachaController"
    }, oncomplete)
end

function GachaController2Layer:afterpreload(parentTransform, onfinished, onAllfinish)



    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Gacha",
        "GachaController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end, true, false)
    )

    



    return self

end


AsyncUI.install(GachaController2Layer, "ControllerLayer.GachaController2Layer", 4, true)
return GachaController2Layer
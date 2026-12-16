local GachaController2Layer = {}

GachaController2Layer.__index = GachaController2Layer

local GBLua = require "Entity.GBLua"

local LuaResManager = require("Utils.LuaResManager")



function GachaController2Layer:New(parentTransform, onfinished, onAllfinish)
    local self = {}

    setmetatable(self, GachaController2Layer)
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Gacha",
        "GachaController",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end
    )

    



    return self
end

return GachaController2Layer
local GameManager = {}

GameManager.__index = GameManager

function GameManager:New()
    local self = {}
    setmetatable(self, GameManager)

    return self
end

function GameManager.instance()
    if GameManager._ins == nil then
        GameManager._ins = GameManager:New()
    end
    return GameManager._ins
end

function GameManager:addInstance(key,ins)
    self[key] = ins;
end 

function GameManager:getInstanceByKey(key)
    return self[key];
end

function GameManager:removeInstance(key)
    self[key] = nil
end

return GameManager

local LuaGameObject = {}


LuaGameObject.__index = LuaGameObject

function LuaGameObject:New(go, createNew) 
    local self = {};    
    setmetatable(self, LuaGameObject);
    if createNew then
        self.gameObject = newObject(go);
    else
        self.gameObject = go;
    end
    self.transform = self.gameObject.transform;

    self.components = {}

    return self;
end

function LuaGameObject:AddLuaComponent(name, component)
    self.components[name] = component;
end

function LuaGameObject:GetLuaComponent(name)
    return self.components[name];
end

function LuaGameObject:RemoveComponent(name)
    self.components[name] = nil;
end

function LuaGameObject:EnableComponent(name)
    
end

function LuaGameObject:DisableComponent(name)
    -- body
end

function LuaGameObject:SetActive(b)
    self.gameObject:SetActive(b)
end

return LuaGameObject
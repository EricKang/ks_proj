local LuaDictionary = {}


LuaDictionary.__index = LuaDictionary

function LuaDictionary:New() 
    local self = {};    
    setmetatable(self, LuaDictionary);


    return self;
end

function LuaDictionary:get_Item(name)
    return self[name];
end

function LuaDictionary:ContainsKey(name)
    if self[name] ~= nil then
        return true;
    end
    return false;
end

return LuaDictionary
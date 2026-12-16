local {moduleName} = {}


{moduleName}.__index = {moduleName}

function {moduleName}:New() 
    local self = {};    
    setmetatable(self, {moduleName});


    return self;
end

return {moduleName}
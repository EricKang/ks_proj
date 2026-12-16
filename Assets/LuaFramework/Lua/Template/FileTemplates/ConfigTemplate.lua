local {moduleName} = {}

{moduleName}.__index = {moduleName};

function {moduleName}.instance()
	-- body
	if {moduleName}.__instance == nil then
		{moduleName}.__instance = {moduleName}:New();
	end

	return {moduleName}.__instance;
end

function {moduleName}:New() 
    local self = {};    
    setmetatable(self, {moduleName});


    return self;
end

return {moduleName}

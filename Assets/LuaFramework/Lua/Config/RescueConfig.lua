local RescueConfig = {}

local rescueData = import(".data.Rescue");
RescueConfig.__index = RescueConfig

function RescueConfig.instance()
	-- body
	if RescueConfig.__instance == nil then
		RescueConfig.__instance = RescueConfig:New();
	end

	return RescueConfig.__instance;
end

function RescueConfig:New() 
    local self = {};    
    setmetatable(self, RescueConfig);

    
    return self;
end

return RescueConfig
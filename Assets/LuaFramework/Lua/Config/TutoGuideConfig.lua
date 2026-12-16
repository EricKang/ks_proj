local TutoGuideConfig = {}

TutoGuideConfig.__index = TutoGuideConfig;

local data = import("Config.data.Guide2")

function TutoGuideConfig.instance()
	-- body
	if TutoGuideConfig.__instance == nil then
		TutoGuideConfig.__instance = TutoGuideConfig:New();
	end

	return TutoGuideConfig.__instance;
end

function TutoGuideConfig:New() 
    local self = {};    
    setmetatable(self, TutoGuideConfig);

	self.cfgs = {}
	for k, v in pairs(data) do
		self.cfgs["tuto" .. v.id] = v
	end
    return self;
end

function TutoGuideConfig:getCfgWithId(id)
	if id == nil then
		return nil
	end

	return self.cfgs["tuto" .. id]
end

return TutoGuideConfig

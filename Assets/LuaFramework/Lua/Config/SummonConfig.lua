local SummonConfig = {}

SummonConfig.__index = SummonConfig
local sdata = import(".data.Summon")

function SummonConfig.instance()
	-- body
	if SummonConfig.__instance == nil then
		SummonConfig.__instance = SummonConfig:New();
	end

	return SummonConfig.__instance;
end

function SummonConfig:New() 
    local self = {};    
    setmetatable(self, SummonConfig);

    self.cfgs = {} 
    for k, v in pairs(sdata) do
        self.cfgs["summon_"..v.id] = v
         
    end
    return self;
end


function SummonConfig:getCfgWithID(_id)
    return self.cfgs["summon_".._id]
end

return SummonConfig
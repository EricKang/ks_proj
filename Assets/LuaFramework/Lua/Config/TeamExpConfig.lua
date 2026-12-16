

local TeamExpConfig = {}



TeamExpConfig.__index = TeamExpConfig;

local Tutodata = import(".data.TeamExp");

function TeamExpConfig.instance()
	-- body
	if TeamExpConfig.__instance == nil then
		TeamExpConfig.__instance = TeamExpConfig:New();
	end

	return TeamExpConfig.__instance;
end

function TeamExpConfig:New()
	local self = {}; 
    setmetatable(self, TeamExpConfig); 

    self.cfgs = {}
    for k,v in pairs(Tutodata) do
    	self.cfgs["tt_"..v.id] = v;
    end
    
    return self
end


function TeamExpConfig:getCfgWithId(_id)
    return self.cfgs["tt_".._id];
end


return TeamExpConfig;
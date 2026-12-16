local PvpRankConfig = {}
PvpRankConfig.__index = PvpRankConfig;

local Paneldata = import(".data.PVPRank");

function PvpRankConfig.instance()
	-- body
	if PvpRankConfig.__instance == nil then
		PvpRankConfig.__instance = PvpRankConfig:New();
	end

	return PvpRankConfig.__instance;
end

function PvpRankConfig:New()
	local self = {}; 
    setmetatable(self, PvpRankConfig); 

    self.cfgs = {}
    for k,v in pairs(Paneldata) do
    	self.cfgs["id_"..v.id] = v;
    end
    
    return self
end


function PvpRankConfig:getCfgWithId(_id)
    return self.cfgs["id_".._id];
end



return PvpRankConfig;


local RankRewConfig = {}
RankRewConfig.__index = RankRewConfig;

local Paneldata = import(".data.RankRew");

function RankRewConfig.instance()
	-- body
	if RankRewConfig.__instance == nil then
		RankRewConfig.__instance = RankRewConfig:New();
	end

	return RankRewConfig.__instance;
end

function RankRewConfig:New()
	local self = {}; 
    setmetatable(self, RankRewConfig); 

    self.cfgs = {}
    for k,v in pairs(Paneldata) do
    	self.cfgs["id_"..v.id] = v;
    end
    
    return self
end


function RankRewConfig:getCfgWithId(_id)
    return self.cfgs["id_".._id];
end



return RankRewConfig;


local Match3Config = {
}


Match3Config.__index = Match3Config;

local itemdata = import(".data.Match3");

function Match3Config.instance()
	-- body
	if Match3Config.__instance == nil then
		Match3Config.__instance = Match3Config:New();
	end

	return Match3Config.__instance;
end

function Match3Config:New()
	local self = {}; 
    setmetatable(self, Match3Config); 

    self.cfgs = {}
    for k,v in pairs(itemdata) do
		self.cfgs["Match3Config_"..v.id] = v;
		self.cfgs["Match3Config_"..v.id].Pars = {};

		if self.cfgs["Match3Config_"..v.id].par_type ~= "" then
			if string.find(self.cfgs["Match3Config_"..v.id].par_type , "|") == nil then
				table.insert( self.cfgs["Match3Config_"..v.id].Pars, tonumber(self.cfgs["Match3Config_"..v.id].par_type) )
			else
	
				local src_arr = string.split( self.cfgs["Match3Config_"..v.id].par_type , '|' )
				for k2,v2 in pairs(src_arr) do
					table.insert( self.cfgs["Match3Config_".. v.id].Pars, tonumber(v2) )
				end
			end
		end
	end
	return self
end

function Match3Config:getItemCfgWithId(id)
	return self.cfgs["Match3Config_"..id];
end

return Match3Config;
local MercenaryConfig = {
}


MercenaryConfig.__index = MercenaryConfig;

local itemdata = import(".data.Mercenary");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function MercenaryConfig.instance()
	-- body
	if MercenaryConfig.__instance == nil then
		MercenaryConfig.__instance = MercenaryConfig:New();
	end

	return MercenaryConfig.__instance;
end

function MercenaryConfig:New()
	local self = {}; 
    setmetatable(self, MercenaryConfig); 

    self.cfgs = {}
	for k,v in pairs(itemdata) do
		
		
		--翻译
		v.name=LuaTextTransConfig.instance():getStr(v.name);
		v.spfun_desc=LuaTextTransConfig.instance():getStr(v.spfun_desc);


		self.cfgs["MercenaryConfig_"..v.id] = v;

		for k3,v3 in pairs(self.cfgs["MercenaryConfig_"..v.id].Levelup) do
			v3.Costs = {};
			if v3.lvup_cost ~= nil then
				v3.lvup_cost = string.gsub(v3.lvup_cost,'{','')
				v3.lvup_cost = string.gsub(v3.lvup_cost,'}','')
				if string.find(v3.lvup_cost , "|") == nil then
					table.insert( v3.Costs, tonumber(v3.lvup_cost) )
				else
					local src_arr = string.split( v3.lvup_cost , '|' )
					for k2,v2 in pairs(src_arr) do
						table.insert( v3.Costs, tonumber(v2) )
					end
				end
			end
	
			v3.Recruits = {};
			if v3.recruit_cost ~= nil then
				v3.recruit_cost = string.gsub(v3.recruit_cost,'{','')
				v3.recruit_cost = string.gsub(v3.recruit_cost,'}','')
				if string.find(v3.recruit_cost , "|") == nil then
					table.insert( v3.Recruits, tonumber(v3.recruit_cost) )
				else
					local src_arr = string.split( v3.recruit_cost , '|' )
					for k2,v2 in pairs(src_arr) do
						table.insert( v3.Recruits, tonumber(v2) )
					end
				end
			end
		end
	end
	
    return self
end

function MercenaryConfig:getItemCfgWithId(id)
	if id == nil then
		return nil
	end
	return self.cfgs["MercenaryConfig_"..id];
end

return MercenaryConfig;
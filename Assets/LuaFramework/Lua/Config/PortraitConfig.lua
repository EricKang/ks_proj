local PortraitConfig = {}



PortraitConfig.__index = PortraitConfig;

local questdata = import(".data.Portrait");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function PortraitConfig.instance()
	-- body
	if PortraitConfig.__instance == nil then
		PortraitConfig.__instance = PortraitConfig:New();
	end

	return PortraitConfig.__instance;
end

function PortraitConfig:New()
	local self = {}; 
    setmetatable(self, PortraitConfig); 

	self.cfgs = {}
	self.specialCfgs = {}
	for k,v in pairs(questdata) do
		
		if v.status_switch == 1 or v.status_switch == nil then
			v.name=LuaTextTransConfig.instance():getStr(v.name);
			v.desc=LuaTextTransConfig.instance():getStr(v.desc);

			if v.goal == 252 then
				table.insert(self.specialCfgs, v)
			end

			self.cfgs["quest_"..v.id] = v;
			
			self.cfgs["quest_"..v.id].SkipTo = {};
			if v.skip_to ~= "" then
				if string.find(v.skip_to , "|") == nil then
					table.insert( self.cfgs["quest_"..v.id].SkipTo, tonumber(v.skip_to) )
				else
					local src_arr = string.split( v.skip_to , '|' )
					for k2,v2 in pairs(src_arr) do
						table.insert( self.cfgs["quest_"..v.id].SkipTo, tonumber(v2) )
					end
				end
			end
		end
	end

    return self
end

function PortraitConfig:getCfgWithId(id)
	return self.cfgs["quest_"..id];
end

return PortraitConfig;
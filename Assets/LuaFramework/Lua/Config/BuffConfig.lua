local BuffConfig = {}



BuffConfig.__index = BuffConfig;

local buffdata = import(".data.Buff");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function BuffConfig.instance()
	-- body
	if BuffConfig.__instance == nil then
		BuffConfig.__instance = BuffConfig:New();
	end

	return BuffConfig.__instance;
end

function BuffConfig:New()
	local self = {}; 
    setmetatable(self, BuffConfig); 

    self.cfgs = {}
	for k,v in pairs(buffdata) do
		
		        		        								--翻译
																v.name=LuaTextTransConfig.instance():getStr(v.name);
																v.desc=LuaTextTransConfig.instance():getStr(v.desc);

    	self.cfgs["buff_"..v.id] = v;
    end
    return self
end



function BuffConfig:getCfgWithId(id)
	local bdfg = self.cfgs["buff_"..id];
	if bdfg == nil then
		if UnityEngine ~= nil then
			UnityEngine.Debug.Log("buff:"..id.." 没有配置")
		end
	end
	return bdfg
end

return BuffConfig;
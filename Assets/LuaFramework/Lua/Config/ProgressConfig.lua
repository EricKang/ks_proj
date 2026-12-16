local ProgressConfig = {}



ProgressConfig.__index = ProgressConfig;

local data = import(".data.Progress");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function ProgressConfig.instance()
	-- body
	if ProgressConfig.__instance == nil then
		ProgressConfig.__instance = ProgressConfig:New();
	end

	return ProgressConfig.__instance;
end

function ProgressConfig:New()
	local self = {}; 
    setmetatable(self, ProgressConfig); 

    self.cfgs = {}
	for k,v in pairs(data) do
		
		--翻译
		v.name=LuaTextTransConfig.instance():getStr(v.name);
		self.cfgs["progress_"..v.id] = v;
		
    end
    return self
end



function ProgressConfig:getCfgWithId(id)
	local bdfg = self.cfgs["progress_"..id];
	if bdfg == nil then
		if UnityEngine ~= nil then
			UnityEngine.Debug.Log("progress_:"..id.." 没有配置")
		end
	end
	return bdfg
end

return ProgressConfig;
local JobBaseConfig = {}



JobBaseConfig.__index = JobBaseConfig;

local buffdata = import(".data.JobBase");
local LuaTextTransConfig = import(".LuaTextTransConfig");

function JobBaseConfig.instance()
	-- body
	if JobBaseConfig.__instance == nil then
		JobBaseConfig.__instance = JobBaseConfig:New();
	end

	return JobBaseConfig.__instance;
end

function JobBaseConfig:New()
	local self = {}; 
    setmetatable(self, JobBaseConfig); 

    self.cfgs = {}
	for k,v in pairs(buffdata) do
		
		--翻译
		v.sname=LuaTextTransConfig.instance():getStr(v.sname);

    	self.cfgs["job_"..v.id] = v;
    end
    return self
end



function JobBaseConfig:getItemCfgWithId(id)
	return self.cfgs["job_"..id];
end

return JobBaseConfig;
local PrivilegeConfig = {}

PrivilegeConfig.__index = PrivilegeConfig;

local Privilege = import(".data.Privilege");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function PrivilegeConfig.instance()
	-- body
	if PrivilegeConfig.__instance == nil then
		PrivilegeConfig.__instance = PrivilegeConfig:New();
	end

	return PrivilegeConfig.__instance;
end

function PrivilegeConfig:New()
	local self = {}; 
    setmetatable(self, PrivilegeConfig); 

    self.cfgs = {}
	for k,v in pairs(Privilege) do
								--翻译
								v.name=LuaTextTransConfig.instance():getStr(v.name);
								v.desc=LuaTextTransConfig.instance():getStr(v.desc);
    	self.cfgs["Privilege_"..v.id] = v;
    end
    return self
end



function PrivilegeConfig:getItemCfgWithId(id)
	return self.cfgs["Privilege_"..id];
end

return PrivilegeConfig;
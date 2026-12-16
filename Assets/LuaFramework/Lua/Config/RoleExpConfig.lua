local RoleExpConfig = {}

local roleExpData = import(".data.RoleExp");
RoleExpConfig.__index = RoleExpConfig

function RoleExpConfig.instance()
    if RoleExpConfig.__instance == nil then
		RoleExpConfig.__instance = RoleExpConfig:New();
	end

	return RoleExpConfig.__instance;
end

function RoleExpConfig:New() 
    local self = {};    
    setmetatable(self, RoleExpConfig);

    self.cfgs = {};
    for i,v in ipairs(roleExpData) do
        self.cfgs["roleexp_"..v.id] = v;
    end

    return self;
end

function RoleExpConfig:getCfgByLv(_lv)
    return self.cfgs["roleexp_".._lv];
end

return RoleExpConfig
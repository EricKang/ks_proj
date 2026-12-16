local RoleCvConfig = {}

RoleCvConfig.__index = RoleCvConfig
local storydata = import(".data.RoleCV")

function RoleCvConfig.instance()
	-- body
	if RoleCvConfig.__instance == nil then
		RoleCvConfig.__instance = RoleCvConfig:New();
	end

	return RoleCvConfig.__instance;
end

function RoleCvConfig:New() 
    local self = {};    
    setmetatable(self, RoleCvConfig);

    self.cfgs = {}
    self.cfgsWithID = {}
    for k, v in pairs(storydata) do
        for _i, _v in ipairs(v) do
            self.cfgs["RoleCv_".. k .. "_" .. _v.type] = _v
        end
        self.cfgsWithID["RoleCv_".. k] = v
    end
    return self;
end

function RoleCvConfig:getCfgWithId(id)
    if id == nil then
        return nil
    end
    return self.cfgs["RoleCv_r"..id]
end

--获取一个角色的所有CV
function RoleCvConfig:getOnHeroCfgWithId(id)
    if id == nil then
        return nil
    end
    return self.cfgsWithID["RoleCv_r"..id]
end

return RoleCvConfig
local BaseBuildingConfig = {}



BaseBuildingConfig.__index = BaseBuildingConfig;

local basebuildingdata = import(".data.BaseBuilding");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function BaseBuildingConfig.instance()
	-- body
	if BaseBuildingConfig.__instance == nil then
		BaseBuildingConfig.__instance = BaseBuildingConfig:New();
	end

	return BaseBuildingConfig.__instance;
end

function BaseBuildingConfig:New()
	local self = {}; 
    setmetatable(self, BaseBuildingConfig); 

    self.cfgs = {}
    for k,v in pairs(basebuildingdata) do
		--翻译
		v.name=LuaTextTransConfig.instance():getStr(v.name);

        self.cfgs["building_"..v.id] = v;
        -- print("building_"..v.id)
    end
    return self
end



function BaseBuildingConfig:getCfgWithId(id)
    -- print("building_"..id)
	return self.cfgs["building_"..id];
end

return BaseBuildingConfig;
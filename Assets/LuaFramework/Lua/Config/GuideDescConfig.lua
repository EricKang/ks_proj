local GuideDescConfig = {}

GuideDescConfig.__index = GuideDescConfig;

local descs = import(".data.Guidedesc")
local LuaTextTransConfig = import(".LuaTextTransConfig");

function GuideDescConfig.instance()
	-- body
	if GuideDescConfig.__instance == nil then
		GuideDescConfig.__instance = GuideDescConfig:New();
	end

	return GuideDescConfig.__instance;
end

function GuideDescConfig:New() 
    local self = {};    
    setmetatable(self, GuideDescConfig);

	self.cfgs = {}
	for k, v in ipairs(descs) do
		if v.id ~= nil then
			
			--翻译
			v.name=LuaTextTransConfig.instance():getStr(v.name);
			v.desc=LuaTextTransConfig.instance():getStr(v.desc);

			self.cfgs[""..v.id] = v
		end
	end
    return self;
end

function GuideDescConfig:getCfgWithId(_id)
	if _id == nil then
		return _id
	end

	return self.cfgs["".._id]
end

return GuideDescConfig

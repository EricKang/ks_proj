local FavorSkillConfig = {}

FavorSkillConfig.__index = FavorSkillConfig;
local data = import(".data.FavorSkill")
local LuaTextTransConfig = import(".LuaTextTransConfig");
function FavorSkillConfig.instance()
	-- body
	if FavorSkillConfig.__instance == nil then
		FavorSkillConfig.__instance = FavorSkillConfig:New();
	end

	return FavorSkillConfig.__instance;
end

function FavorSkillConfig:New() 
    local self = {};    
    setmetatable(self, FavorSkillConfig);

	self.cfgs = {}
	self.lvMax = 0
	for i, v in ipairs(data) do

		--翻译
		v.hero_stage=LuaTextTransConfig.instance():getStr(v.hero_stage);

		if v.id ~= nil then
			self.cfgs[v.id] = v
			v.DescInfos = {}
			if v.desc ~= nil then
				v.DescInfos = string.split(v.desc, "|")
			end
			v.desc = nil
			v.Costs = {}
			if v.cost ~= nil then
				v.Costs = JSToItemArr(v.cost)
			end
			v.cost = nil
			self.lvMax = self.lvMax + 1
		end
	end
    return self;
end

function FavorSkillConfig:getCfgById(_id)
	if _id == nil then
		return nil
	end

	return self.cfgs[tonumber(_id)]
end

function FavorSkillConfig:getCfgs( )
	return self.cfgs
end

return FavorSkillConfig

local ManualConfig = {}

ManualConfig.__index = ManualConfig
local storydata = import(".data.Manual")
local LuaTextTransConfig = import(".LuaTextTransConfig");
function ManualConfig.instance()
	-- body
	if ManualConfig.__instance == nil then
		ManualConfig.__instance = ManualConfig:New();
	end

	return ManualConfig.__instance;
end

function ManualConfig:New() 
    local self = {};    
    setmetatable(self, ManualConfig);

    self.HeroList = {}
    self.DressList = {}
    self.MonsterList = {}
    self.HeroCount = 0
    self.DressCount = 0
    self.MonsterCount = 0
    for k, v in pairs(storydata) do

        --翻译
        if v.status_switch == 1 or v.status_switch == nil then
            v.name=LuaTextTransConfig.instance():getStr(v.name);
                            
            if v.type == 1 then
                self.HeroList[v.id] = v
                self.HeroCount = self.HeroCount + 1
            elseif v.type == 2 then
                self.DressList[v.id] = v
                self.DressCount = self.DressCount + 1
            elseif v.type == 3 then
                self.MonsterList[v.id] = v
                self.MonsterCount = self.MonsterCount + 1
            end
        end
    end
    return self;
end

function ManualConfig:getHeroList()
    return self.HeroList
end
function ManualConfig:getDressList()
    return self.DressList
end
function ManualConfig:getMonsterList()
    return self.MonsterList
end

function ManualConfig:getHeroCfgWithId(id)
    return self.HeroList[id]
end
function ManualConfig:getDressCfgWithId(id)
    return self.DressList[id]
end
function ManualConfig:getMonsterCfgWithId(id)
    return self.MonsterList[id]
end

function ManualConfig:getCfgs(id)
    return self.cfgs
end


return ManualConfig
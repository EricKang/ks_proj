local SkillConfig = {}

SkillConfig.__index = SkillConfig
local skilldata = import(".data.Skill")
local LuaTextTransConfig = import(".LuaTextTransConfig");
function SkillConfig.instance()
    -- body
    if SkillConfig.__instance == nil then
        SkillConfig.__instance = SkillConfig:New()
    end

    return SkillConfig.__instance
end

function SkillConfig:New()
    local self = {}
    setmetatable(self, SkillConfig)

    self.cfgs = {}
    for k, v in pairs(skilldata) do

        --翻译
        v.name=LuaTextTransConfig.instance():getStr(v.name);
        v.desc=LuaTextTransConfig.instance():getStr(v.desc);

        self.cfgs["skl_" .. v.id] = v
    end

    self.UTCfgs = {}
    self.ComCfgs = {}

    return self
end

function SkillConfig:getDressBuffListById(id)
    local cfg = self:getConfigWithId(id)
    local bufftips = cfg.Buff_Tips or ""
    local bufflist = string.split(bufftips, "|")
    return bufflist
end

function SkillConfig:getConfigWithId(id)
    -- body
    if id == nil then
        return nil
    end
    return self.cfgs["skl_" .. id]
end

function SkillConfig:isUTSkill(id)
    if id == nil then
        return false
    end
    if self.UTCfgs["UT" .. id] ~= nil then
        return self.UTCfgs["UT" .. id]
    end
    local cfg = self:getConfigWithId(id)
    if cfg then
        local rs = string.find(cfg.tag, "Ult")
        local result = false
        if rs ~= nil then
            result = true
        end
        self.UTCfgs["UT" .. id] = result
        return result
    else
        return false
    end
end

function SkillConfig:isCommonSkill(id)
	if self.ComCfgs["Com" .. id] ~= nil then
        return self.ComCfgs["Com" .. id]
    end
    local cfg = self:getConfigWithId(id)
    local rs = string.find(cfg.tag, "Com")
    local result = false
    if rs ~= nil then
        result = true
    end
    self.ComCfgs["Com" .. id] = result
    return result
end

return SkillConfig

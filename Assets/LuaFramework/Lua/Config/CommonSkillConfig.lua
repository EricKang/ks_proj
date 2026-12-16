local CommonSkillConfig = {}

CommonSkillConfig.__index = CommonSkillConfig

local ComSkill = import(".data.ComSkill")

function CommonSkillConfig.instance()
    -- body
    if CommonSkillConfig.__instance == nil then
        CommonSkillConfig.__instance = CommonSkillConfig:New()
    end

    return CommonSkillConfig.__instance
end

function CommonSkillConfig:New()
    local self = {}
    setmetatable(self, CommonSkillConfig)

    self.cfgs = {}

    for k, v in pairs(ComSkill) do
        if v.status_switch == nil or v.status_switch == 1 then
            self.cfgs["module_" .. v.id] = v
        end
    end
    return self
end

function CommonSkillConfig:getConfigById(id)
    if id == nil then
        return nil
    end

    return self.cfgs["module_" .. id]
end

function CommonSkillConfig:getSkillByLv(id, lv)
    local cfg = self:getConfigById(id)
    if cfg then
        for k, v in pairs(cfg.SkillList) do
            if v.lv == lv then
                return v.skill_id
            end
        end
    end
    return nil
end

function CommonSkillConfig:getCostByLv(id, lv)
	local cfg = self:getConfigById(id)
    if cfg then
        for k, v in pairs(cfg.SkillList) do
            if v.lv == lv then
                return v.lvup_cost
            end
        end
    end
    return nil
end

return CommonSkillConfig

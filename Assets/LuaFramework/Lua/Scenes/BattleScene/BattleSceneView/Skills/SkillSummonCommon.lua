local SkillSummonCommon = {}

SkillSummonCommon.__index = SkillSummonCommon

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillSummonCommon:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillSummonCommon)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.SkillId = 20097
    self.SummonSkillId = 20097

    return self
end

function SkillSummonCommon:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillSummonCommon:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local summon = skillbase:getSummon()
    if summon then
        skillbase:summonForcePlaySkill(summon, {skillid = self.SummonSkillId,heroid = 40001}, self.onhurt, self.onend)
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillSummonCommon:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:onPlayEnd()
end

return SkillSummonCommon

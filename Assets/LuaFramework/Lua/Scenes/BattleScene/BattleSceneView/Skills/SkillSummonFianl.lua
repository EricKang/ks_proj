local SkillSummonFianl = {}

SkillSummonFianl.__index = SkillSummonFianl

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillSummonFianl:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillSummonFianl)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function SkillSummonFianl:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillSummonFianl:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play({nomusic = true})

    local summon = skillbase:getSummon()
    if summon == nil then
        
    else
        skillbase:summonForcePlaySkill(summon, {skillid = 20111, heroid = 40001}, self.onhurt, self.onend)
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillSummonFianl:onPlayEnd()
    local skillbase = self.skill_base
    -- self.onend()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return SkillSummonFianl

local SkillFinal = {}

SkillFinal.__index = SkillFinal

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillFinal:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFinal)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function SkillFinal:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFinal:Play()
    local skillbase = self.skill_base

    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play()

    skillbase:SetHeroDirc()

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillFinal:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:doFinalEnd()

    skillbase:onPlayEnd()
end

return SkillFinal

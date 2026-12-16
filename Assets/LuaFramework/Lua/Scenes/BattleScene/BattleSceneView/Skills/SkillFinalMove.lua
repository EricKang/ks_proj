local SkillFinalMove = {}

SkillFinalMove.__index = SkillFinalMove

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillFinalMove:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFinalMove)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.moveDelay = 0
    return self
end

function SkillFinalMove:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFinalMove:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play()

    skillbase:delayDo(
        0,
        self.moveDelay,
        function()
            local newPosTile = skillbase:getNewPosTile()
            skillbase.hero:tpToTarget(nil, newPosTile)
        end
    )

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillFinalMove:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return SkillFinalMove

local Skill20115 = {}

Skill20115.__index = Skill20115

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20115:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20115)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.move_delay = 0
    self.move_time = 1
    self.back_delay = 2.2
    self.back_time = 0.8

    return self
end

function Skill20115:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20115:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play()

    skillbase:SetHeroDirc()

    local oldPos = skillbase.hero.transform.position
    local aimPos = skillbase:getSkillReleaseUnitPos()

    skillbase:MakeUnitMove(
        skillbase.hero,
        aimPos,
        self.move_time,
        self.move_delay,
        function()
            local te = skillbase.hero.spin_anim.state:SetAnimation(0, "201152", false)
            te:ClearComplete()
        end,
        true
    )

    skillbase:delayDo(
        0,
        self.back_delay,
        function()
            local te = skillbase.hero.spin_anim.state:SetAnimation(0, "201153", false)
            te:ClearComplete()

            self.onhurt()

            skillbase.hero.transform:DOMove(oldPos, self.back_time):OnUpdate(handler(skillbase.hero, skillbase.hero.SyncHPPos))
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20115:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20115

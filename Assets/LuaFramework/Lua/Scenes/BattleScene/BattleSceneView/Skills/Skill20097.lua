local Skill20097 = {}

Skill20097.__index = Skill20097

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20097:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20097)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.hideDelay = 0.3
        self.showDelay = 1.2
        self.backDelay = 2.5

        self.go_ps1 = self.skill_base:FindChildObject("Act/ps1")
        self.go_ps2 = self.skill_base:FindChildObject("Act/ps2")

    end)
    return self
end

function Skill20097:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20097:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    self.go_ps1:SetActive(true)
    skillbase:delayDo(
        self.hideDelay,
        0,
        function()
            skillbase:showHero(skillbase.hero, false)
            local destile = skillbase:getNewPosTile()
            skillbase.hero:tpToTarget(nil,destile)
        end
    )

    skillbase:delayDo(
        self.showDelay,
        0,
        function()
            self.go_ps2:SetActive(true)
            skillbase.hero:showAvatar(true)
            local te = skillbase.hero.spin_anim.state:SetAnimation(0, "200972", false)
            te:ClearComplete()
        end
    )

    skillbase:delayDo(
        self.backDelay,
        0,
        function()
            skillbase:doSpineAnim("200973", false)
        end
    )

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20097:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20097

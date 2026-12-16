local AttackH = {}
--韩信普攻
AttackH.__index = AttackH

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function AttackH:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, AttackH)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_eff1 = self.skill_base:FindChildObject("Act/attack1")
        self.go_bust1 = self.skill_base:FindChildObject("Act/attack1/bust1")

        self.go_eff2 = self.skill_base:FindChildObject("Act/attack2")
        self.go_bust2 = self.skill_base:FindChildObject("Act/attack2/bust2")

        self.hit1_delay = 0.6
        self.hit2_delay = 0.18
        self.hit2_2_delay = 0.68

    end)
    return self
end

function AttackH:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function AttackH:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    local str_atk = "attack2"
    local atk_type = 2
    skillbase:CheckCounterAndAssist()

    skillbase:Play({animname = str_atk})

    local u2 = skillbase.targets[1].view

    skillbase:SetHeroDirc()

    self.go_bust1.transform.position = u2.transform.position
    self.go_bust2.transform.position = u2.transform.position

    if atk_type == 1 then
        self.go_eff1:SetActive(true)
        self.go_eff2:SetActive(false)
        skillbase:delayDo(
            0,
            self.hit1_delay,
            function()
                skillbase:ShowBusts(self.onhurt)
            end
        )
    else
        self.go_eff1:SetActive(false)
        self.go_eff2:SetActive(true)
        skillbase:delayDo(
            0,
            self.hit2_delay,
            function()
                self.onhurt()
            end
        )
        skillbase:delayDo(
            0,
            self.hit2_2_delay,
            function()
                skillbase:ShowBusts()
            end
        )
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function AttackH:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return AttackH

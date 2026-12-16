local AttackS = {}

AttackS.__index = AttackS

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function AttackS:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, AttackS)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.tr_fly = self.skill_base:FindTransform("Act/fly")

        self.hurt_delay = 1
    end)
    return self
end

function AttackS:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function AttackS:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    local str_atk = "attack"

    skillbase:CheckCounterAndAssist()

    skillbase:Play({animname = str_atk})

    skillbase:SetHeroDirc()

    skillbase:ShowBusts()

    skillbase:delayDo(
        0,
        self.hurt_delay,
        function()
            self.onhurt()
        end
    )

    local u2 = skillbase.targets[1].view
    self.tr_fly.position = u2.transform.position

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function AttackS:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return AttackS

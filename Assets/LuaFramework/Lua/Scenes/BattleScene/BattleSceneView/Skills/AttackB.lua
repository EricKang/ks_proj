local AttackB = {}

AttackB.__index = AttackB

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function AttackB:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, AttackB)

    self.onhurt = onhurt
    self.onend = onend

    local heroid = pms.heroid

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function AttackB:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function AttackB:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    local str_atk = "attack"

    skillbase:CheckCounterAndAssist()

    skillbase:Play({animname = str_atk})

    skillbase:SetHeroDirc()

    skillbase:ShowBullets(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function AttackB:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return AttackB

local AttackA = {}

AttackA.__index = AttackA

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function AttackA:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, AttackA)

    self.onhurt = onhurt
    self.onend = onend

    local heroid = pms.heroid

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function AttackA:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function AttackA:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    local str_atk = "attack"

    skillbase:CheckCounterAndAssist()

    skillbase:Play({animname = str_atk})

    skillbase:SetHeroDirc()

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function AttackA:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return AttackA

local AttackQ = {}
--秦始皇普攻
AttackQ.__index = AttackQ

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function AttackQ:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, AttackQ)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.delay1 = 0
        self.delay2 = 0.3

        self.ling_spine = self.skill_base.hero.spine_go.transform:Find("ling"):GetComponent("SkeletonAnimation")

    end)
    return self
end

function AttackQ:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function AttackQ:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    local str_atk = "attack"

    skillbase:CheckCounterAndAssist()

    skillbase:Play({animname = str_atk})

    skillbase:SetHeroDirc()

    skillbase:ShowBusts(self.onhurt)

    skillbase:delayDo(
        0,
        self.delay1,
        function()
            self.ling_spine.transform.localPosition = Vector3(0, 0.2)
            self.ling_spine.state:ClearTracks()
            self.ling_spine.state:SetAnimation(0, "attack", false)
        end
    )

    skillbase:delayDo(
        0,
        self.delay2,
        function()
            local u2 = skillbase.targets[1].view
            local pos = u2.transform.position
            self.ling_spine.transform.position = Vector3(pos.x,pos.y)
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function AttackQ:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return AttackQ

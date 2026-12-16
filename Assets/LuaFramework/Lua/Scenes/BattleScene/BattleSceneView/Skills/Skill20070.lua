local Skill20070 = {}

Skill20070.__index = Skill20070

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20070:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20070)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.ling_spine = nil

        self.delay = 0
        self.delay2 = 0.2
        self.moveDelay = 0.5

        self.flyDelay = 0.55
        self.flyTime = 0.2

        self.go_ps = self.skill_base:FindChildObject("Act/boom")
        self.go_ps2 = self.skill_base:FindChildObject("Act/200701")

    end)
    return self
end

function Skill20070:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20070:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play({animname = "200701"})

    local skillPos = skillbase:getSkillReleasePos()

    skillbase:SetHeroDirc(skillPos)

    self.go_ps2:SetActive(false)

    local u1 = skillbase.hero
    if self.ling_spine == nil then
        self.ling_spine = u1.spine_go.transform:Find("ling"):GetComponent("SkeletonAnimation")
    end

    transform:DOScaleZ(1, 0):SetDelay(self.delay):OnComplete(
        funcToTweenAction(
            function()
                self.ling_spine.transform.localPosition = Vector3(0, 0.2, 0)
                self.ling_spine.state:SetAnimation(0, "20070", false)
            end
        )
    )

    transform:DOScaleZ(1, 0):SetDelay(self.delay2):OnComplete(
        funcToTweenAction(
            function()
                local dest = skillbase:getSkillReleaseUnitPos()
                self.go_ps.transform.position = dest
                self.ling_spine.transform.position = dest + Vector3.zero
            end
        )
    )

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20070:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    if skillbase.hero.FanjiGo then
        skillbase.hero.FanjiGo:SetActive(false)
    end

    if skillbase.hero.CommonGo then
        skillbase.hero.CommonGo:SetActive(false)
    end

    self.ling_spine.transform.localPosition = Vector3(0, 0.2, 0)
    self.go_ps2:SetActive(false)
    skillbase:onPlayEnd()
end

return Skill20070

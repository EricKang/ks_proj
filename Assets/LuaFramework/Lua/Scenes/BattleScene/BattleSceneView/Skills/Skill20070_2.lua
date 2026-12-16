local Skill20070_2 = {}

Skill20070_2.__index = Skill20070_2

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20070_2:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20070_2)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.ling_spine = nil

        self.delay = 0
        self.go_ps = self.skill_base:FindChildObject("Act/baozha")


    end)
    return self
end

function Skill20070_2:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20070_2:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play({animname = "20070"})

    local skillPos = skillbase:getSkillReleasePos()

    skillbase:SetHeroDirc(skillPos)

    transform:DOScaleZ(1, 0):SetDelay(self.delay):OnComplete(
        funcToTweenAction(
            function()
                local dest = skillbase:getSkillReleaseUnitPos()
				self.go_ps.transform.position = dest;
            end
        )
    )


    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20070_2:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    if skillbase.hero.FanjiGo then
        skillbase.hero.FanjiGo:SetActive(false)
    end

    if skillbase.hero.CommonGo then
        skillbase.hero.CommonGo:SetActive(false)
    end

    skillbase:onPlayEnd()
end

return Skill20070_2

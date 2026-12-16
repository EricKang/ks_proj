local Skill20012 = {}

Skill20012.__index = Skill20012

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20012:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20012)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_zhixiang = self.skill_base:FindChildObject("Act/zhixiang")
        self.back_delay = 1.5

        self.uc = nil

    end)
    return self
end

function Skill20012:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20012:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local hitTarget = skillbase:getHitTarget()

    self.uc = hitTarget[1]:getCurrent().view
    local oldUnitPos = self.uc.transform.position

    self.go_zhixiang.transform.position = oldUnitPos + Vector3(0, 0.7, 0)
    skillbase:ShowBullets(
        function()
            self.onhurt()
            self.onend()
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20012:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:onPlayEnd()
end

return Skill20012

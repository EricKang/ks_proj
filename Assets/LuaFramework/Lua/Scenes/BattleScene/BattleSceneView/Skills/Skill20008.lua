local Skill20008 = {}

Skill20008.__index = Skill20008

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20008:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20008)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_skill1 = self.skill_base:FindChildObject("Act/1")
        self.go_skill2 = self.skill_base:FindChildObject("Act/2")

    end)
    return self
end

function Skill20008:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20008:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local hitTarget = skillbase:getHitTarget()
    local target = hitTarget[1]
    local destPos = target:getUnitPos()
    if target:getCurrent():haveBuffWithType("Xiaoma") then
        self.go_skill1:SetActive(false)
        self.go_skill2:SetActive(true)
        self.go_skill2.transform.position = destPos
    else
        self.go_skill1:SetActive(true)
        self.go_skill2:SetActive(false)
        self.go_skill1.transform.position = destPos
    end

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20008:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20008

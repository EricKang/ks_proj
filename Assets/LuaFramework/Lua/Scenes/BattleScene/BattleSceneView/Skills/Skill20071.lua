local Skill20071 = {}

Skill20071.__index = Skill20071

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20071:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20071)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_aim = self.skill_base:FindChildObject("Act/zhuti")
        self.go_create = self.skill_base:FindChildObject("Act/fuzhi")

        self.show_newHero = 0.9

    end)
    return self
end

function Skill20071:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20071:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    skillbase:Play()

    local skillPos = skillbase:getSkillReleaseUnitPos()

    self.go_aim:SetActive(true)
    self.go_aim.transform.position = skillPos

    skillbase:genPhantom(
        function(pos)
            self.go_create:SetActive(true)
            self.go_create.transform.position = skillbase:getUnitPosWithXY(pos.x, pos.y)
        end,
        self.onhurt,
        self.show_newHero
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20071:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20071

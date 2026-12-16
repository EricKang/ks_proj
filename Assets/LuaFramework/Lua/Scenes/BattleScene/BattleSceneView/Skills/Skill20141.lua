local Skill20141 = {}

Skill20141.__index = Skill20141

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20141:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20141)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)
    
    self.skill_base:WhenReady(function()
        local fx = self.skill_base.skill_fx.fx

        self.go_create = self.skill_base:FindChildObject("Act/xiaoguo")
        self.show_newHero = 0.1

        -- self.go_create = fx.go_create
        -- self.show_newHero = fx.show_newHero

    end)
    return self
end

function Skill20141:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20141:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    self.go_create.transform.position = skillbase:getSkillReleaseUnitPos()
    coroutine.wait(self.show_newHero)
    self.onhurt()
    


    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20141:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20141

local Skill20225 = {}

Skill20225.__index = Skill20225

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20225:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20225)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.rushDelay = 0.5
    self.rushTime = 0.3
    self.jumpDelay = 2

    return self
end

function Skill20225:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20225:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play({animname = "20225"})

    local xoff = skillbase:SetHeroDirc()
    skillbase:ShowBusts()

    local hitTargets = skillbase:getHitTarget()
    local hit_t = hitTargets[1]
    if hit_t then
        local u2 = hit_t:getCurrent().view
        local dest = skillbase.tileManager:getUnitPosWithXY(hit_t.x, hit_t.y)

        skillbase:MakeUnitMove(
            skillbase.hero,
            dest - Vector3(xoff, 0, 0),
            self.rushTime,
            self.rushDelay,
            function()
                self.onhurt()
            end,
            true
        )
    end


    local newPos_t = skillbase:getNewPosTile()

    local dest2 = skillbase.tileManager:getUnitPosWithXY(newPos_t.x, newPos_t.y)
    skillbase:MakeUnitMove(
        skillbase.hero,
        dest2,
        0,
        self.jumpDelay,
        function()
            self.onend()
        end,
        true
    )



    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20225:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:onPlayEnd()
end

return Skill20225

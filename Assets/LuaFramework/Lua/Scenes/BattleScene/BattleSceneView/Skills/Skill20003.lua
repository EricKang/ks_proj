local Skill20003 = {}

Skill20003.__index = Skill20003

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20003:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20003)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function Skill20003:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20003:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local dest = skillbase:getSkillReleaseUnitPos()
    skillbase:ShowBulletToPos(skillbase.hero.transform.position, dest)

    skillbase:ShowBusts()

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self.onhurt()
    self.onend()
    self:onPlayEnd()
end

function Skill20003:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:onPlayEnd()
end

return Skill20003

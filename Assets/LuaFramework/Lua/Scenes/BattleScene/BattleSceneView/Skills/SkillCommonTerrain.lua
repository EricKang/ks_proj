local SkillCommonTerrain = {}

SkillCommonTerrain.__index = SkillCommonTerrain

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillCommonTerrain:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillCommonTerrain)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function SkillCommonTerrain:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillCommonTerrain:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:Play()

    local skillpos = skillbase:getSkillReleasePos()

    skillbase:SetHeroDirc(skillpos)
    skillbase:setSkillDirc(skillpos)

    -- self.onhurt()

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self.onhurt()
    self:onPlayEnd()
end

function SkillCommonTerrain:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return SkillCommonTerrain

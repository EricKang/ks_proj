local SkillCommonRun = {}

SkillCommonRun.__index = SkillCommonRun

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillCommonRun:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillCommonRun)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function SkillCommonRun:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillCommonRun:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    local hero = skillbase.hero
    skillbase:Play({animname = "run"})

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(self.onhurt)
    local des = skillbase:getNewPosTile()
    
    hero:moveToTile(hero.bhlogic:getMyTile(), des)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillCommonRun:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return SkillCommonRun

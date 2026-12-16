local Skill30015 = {}

Skill30015.__index = Skill30015

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill30015:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill30015)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.tr_act = self.skill_base:FindTransform("Act");

    end)
    return self
end

function Skill30015:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill30015:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:CheckCounterAndAssist()

    skillbase:Play()

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(self.onhurt)

    local y = skillbase:getSkillReleasePos().y
    self.tr_act.transform.position = skillbase.tileManager:getUnitPosWithXY(skillbase.tileManager.gridx - 1,y);

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill30015:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill30015

local Skill20104 = {}

Skill20104.__index = Skill20104

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20104:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20104)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)
    self.RushDealy = 0.6
    self.RushSpd = 5

    self.IsSamePos = false

    return self
end

function Skill20104:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20104:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    local u1 = skillbase.hero
    -- 反击
    -- 合击
    skillbase:CheckCounterAndAssist()

    skillbase:Play()

    local skillpos = skillbase:getSkillReleasePos()
    skillbase:SetHeroDirc(skillpos)

    self.IsSamePos = false

    local newPos = skillbase:getNewPosTile()

    if newPos.x == u1.bhlogic.x then
        self.IsSamePos = true
    end

    skillbase:doChargeSkill(
        newPos,
        self.RushDealy,
        self.RushSpd,
        function()
            self:MakeDmgs()
        end
    )

    -- local t = 0.5
    -- if (self.IsSamePos) then
    --     t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    -- end
    -- coroutine.wait(t)
    -- self:onPlayEnd()
end

function Skill20104:MakeDmgs()
    local skillbase = self.skill_base
    local transform = skillbase.transform

    skillbase:ShowBusts(self.onhurt)

    local tt = 0.5
    if self.IsSamePos then
        tt = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    end

    transform:DOScaleZ(1, 0):SetDelay(tt):OnComplete(
        funcToTweenAction(
            function()
                local u1 = skillbase.hero

                skillbase:setFanjiGo(false)
                skillbase:setCommonGo(false)

                skillbase.skill_fx:ReturnCamaraPos()
                coroutine.start(function()
                    self:onPlayEnd()
                end, self.skill_base.transform)
            end
        )
    )
end

function Skill20104:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20104

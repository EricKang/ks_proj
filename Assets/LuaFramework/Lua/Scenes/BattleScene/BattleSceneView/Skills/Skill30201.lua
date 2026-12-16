local Skill30201 = {}

Skill30201.__index = Skill30201

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill30201:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill30201)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)
    self.skill_base:WhenReady(function()
        self.RushDealy = 0
        self.RushSpd = 10

        self.go_ps= self.skill_base:FindChildObject("Act/smoke")
        self.IsSamePos = false

    end)
    return self
end

function Skill30201:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill30201:Play()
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

    local newPos = {x=u1.bhlogic.x,y=u1.bhlogic.y};
    for i=1,#skillbase.targets do
        if skillbase.targets[i].current==nil then
            newPos = {x=skillbase.targets[i].x,y=skillbase.targets[i].y}
        end
    end

    if newPos.x == u1.bhlogic.x then
        self.IsSamePos = true
    end

    if (self.IsSamePos) then
        self.go_ps:SetActive(false);
        skillbase:doSpineAnim("30201_2")
        self:MakeDmgs()
    else
        self.go_ps:SetActive(true);
        skillbase:doChargeSkill(
            newPos,
            self.RushDealy,
            self.RushSpd,
            function()
                skillbase:doSpineAnim("30201_2")
                self:MakeDmgs()
            end
        )
    end

    -- local t = 0.5
    -- if (self.IsSamePos) then
    --     t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    -- end
    -- coroutine.wait(t)
    -- self:onPlayEnd()
end

function Skill30201:MakeDmgs()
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

function Skill30201:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill30201

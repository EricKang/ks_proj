local Skill20037 = {}

Skill20037.__index = Skill20037

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20037:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20037)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.RushDealy = 0.5
    self.RushSpd = 10

    return self
end

function Skill20037:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20037:Play()
    local skillbase = self.skill_base
    skillbase:CheckCounterAndAssist()

    skillbase:Play()

    local chargepms = skillbase.hero.bhlogic:getChargePms(skillbase.targets)
    self.chargePms = chargepms
    local end_y = skillbase.hero.now_y

    local newPos = {x = chargepms.pend_x, y = end_y}
    local aimPosx = skillbase.hero.now_x
    if (aimPosx <= newPos.x) then
        skillbase.hero:SetDir(1)
    else
        skillbase.hero:SetDir(-1)
    end

    skillbase:doChargeSkill(
        newPos,
        self.RushDealy,
        self.RushSpd,
        function()
            self:MakeDmgs()
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    skillbase.skill_fx:ReturnCamaraPos()
    self:onPlayEnd()
end

function Skill20037:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:onPlayEnd()
end

function Skill20037:MakeDmgs()
    local skillbase = self.skill_base
    local bh = self.chargePms.pmoving_target
    local pmoving_to = self.chargePms.pmoving_to
    local pstun_buff = self.chargePms.pstun_buff

    if bh ~= nil then
        local u2 = bh.view
        skillbase:ShowBusts(
            function()
                self.onhurt()
                if pstun_buff then
                    u2.spin_anim.state:SetAnimation(0, "dizzy", true)
                end
            end
        )
        if pmoving_to ~= nil then
            local newPos = pmoving_to:getPos()
            u2:BackToNewPos(newPos, 0.2)
        end
    else
        self.onhurt()
    end

    skillbase.transform:DOScaleZ(1, 0):SetDelay(0.5):OnComplete(
        funcToTweenAction(
            function()
                if skillbase.hero.FanjiGo then
                    skillbase.hero.FanjiGo:SetActive(false)
                end

                if skillbase.hero.CommonGo then
                    skillbase.hero.CommonGo:SetActive(false)
                end
            end
        )
    )
end

return Skill20037

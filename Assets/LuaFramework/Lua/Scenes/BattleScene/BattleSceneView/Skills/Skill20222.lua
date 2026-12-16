local Skill20222 = {}

Skill20222.__index = Skill20222

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20222:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20222)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.hideDelay = 0.4
        self.showDelay = 0.6


        self.go_ps1 = self.skill_base:FindChildObject("Act/shunyi")
        --self.go_ps2 = self.skill_base:FindChildObject("Act/ps2")

    end)
    return self
end

function Skill20222:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20222:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()


    local u2 = nil
    local hitTarget = skillbase:getHitTarget()
    u2 = hitTarget[1]:getCurrent().view

    self.go_ps1:SetActive(false)



    skillbase:delayDo(
        self.hideDelay,
        0,
        function()
            skillbase:showHero(u2, false)
           
        end
    )

    skillbase:delayDo(
        self.showDelay,
        0,
        function()
            self.go_ps1:SetActive(true)
            local destile = u2.bhlogic:getMyTile()
            u2:tpToTarget(nil,destile)
            --self.go_ps2:SetActive(true)
            skillbase:showHero(u2, true)
        end
    )



    skillbase:SetHeroDirc()
    skillbase:ShowBusts(function(  )
        self.onhurt();
        self.onend();
    end )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20222:onPlayEnd()
    local skillbase = self.skill_base
    --self.onend()

    skillbase:onPlayEnd()
end

return Skill20222

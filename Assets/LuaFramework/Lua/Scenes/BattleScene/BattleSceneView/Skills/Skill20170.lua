local Skill20170 = {}

Skill20170.__index = Skill20170

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20170:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20170)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.hideDelay = 0.3
        self.showDelay = 1.2


        self.go_ps1 = self.skill_base:FindChildObject("Act/enemy")
        --self.go_ps2 = self.skill_base:FindChildObject("Act/ps2")

    end)
    return self
end

function Skill20170:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20170:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()


    local u2 = nil
    local hitTarget = skillbase:getHitTarget()
    u2 = hitTarget[1]:getCurrent().view

    self.go_ps1:SetActive(true)
    self.go_ps1.transform.position=u2.transform.position;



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

function Skill20170:onPlayEnd()
    local skillbase = self.skill_base
    --self.onend()

    skillbase:onPlayEnd()
end

return Skill20170

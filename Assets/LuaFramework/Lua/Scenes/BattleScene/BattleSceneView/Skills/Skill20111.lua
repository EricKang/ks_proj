local Skill20111 = {}

Skill20111.__index = Skill20111

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20111:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20111)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.hideDelay = 0
        self.showDelay = 0.6

        self.go_ps1 = self.skill_base:FindChildObject("Act/ps1")
        self.go_ps2 = self.skill_base:FindChildObject("Act/ps2")

    end)
    return self
end

function Skill20111:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20111:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()


    self.go_ps1:SetActive(true)
    skillbase:delayDo(self.hideDelay,0,function()
        skillbase.hero:showAvatar(false)
        local destile = skillbase:getNewPosTile()
        skillbase.hero:tpToTarget(nil,destile)
    end)

    skillbase:delayDo(self.showDelay,0,function()
        self.go_ps2:SetActive(true)
        skillbase.hero:showAvatar(true)
        skillbase:doSpineAnim("201112", false)
        -- local te2 = skillbase.hero.spin_anim.state:SetAnimation(0, "201112", false)
        -- te2:ClearComplete()
    end)

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
    self.go_ps1:SetActive(false)
    self.go_ps2:SetActive(false)
end

function Skill20111:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20111

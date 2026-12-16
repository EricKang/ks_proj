local SkillPullAliy = {}

SkillPullAliy.__index = SkillPullAliy

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillPullAliy:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillPullAliy)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.PullEnemyDelay = 0.8

        self.Go_PullGo = self.skill_base:FindChildObject("Act/zhua")

    end)
    return self
end

function SkillPullAliy:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillPullAliy:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    skillbase:SetHeroDirc()

    self.Go_PullGo:SetActive(true)

    local hitTarget = skillbase:getHitTarget()[1]
    local u2 = hitTarget:getCurrent().view
    self.Go_PullGo.transform.position = u2.transform.position + Vector3(0, 0.56, 0)

    skillbase:delayDo(0, self.PullEnemyDelay, function()
        local aimPos = hitTarget:getUnitPos() + Vector3(0, 0.56, 0)

        self.onhurt()
    end)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillPullAliy:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return SkillPullAliy

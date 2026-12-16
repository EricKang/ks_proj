local SkillFinalScreenCenter = {}

SkillFinalScreenCenter.__index = SkillFinalScreenCenter

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillFinalScreenCenter:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFinalScreenCenter)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_eff = self.skill_base:FindChildObject("Act/xiaohe_qusan")
        self.show_eff_delay = 3.45

    end)
    return self
end

function SkillFinalScreenCenter:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFinalScreenCenter:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play()

    self.go_eff.transform.position = Vector3(0, 0, -13)

    self.go_eff:SetActive(false)

    skillbase:delayDo(
        0,
        self.show_eff_delay,
        function()
            self.go_eff:SetActive(true)
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self.onhurt()
    self.onend()
    self:onPlayEnd()
end

function SkillFinalScreenCenter:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return SkillFinalScreenCenter

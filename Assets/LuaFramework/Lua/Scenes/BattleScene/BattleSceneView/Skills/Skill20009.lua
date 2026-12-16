local Skill20009 = {}

Skill20009.__index = Skill20009

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20009:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20009)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_leiyun = self.skill_base:FindChildObject("Act/leiyun")
        self.tr_shandian = self.skill_base:FindTransform("Act/shandian")
        self.show_delay = 1.6

    end)
    return self
end

function Skill20009:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20009:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    skillbase:Play()

    local go = newObject(self.go_leiyun)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = Vector3(0, 1.32, 0)
    go:SetActive(true)

    skillbase:delayDo(
        0,
        self.show_delay,
        function()
            skillbase.hero.gameObject:SetActive(true)
            skillbase:doSpineAnim(200091, false)
        end
    )

    local hitTarget = skillbase:getHitTarget()
    local target = hitTarget[1]
    self.tr_shandian.position = target:getUnitPos()

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    destroy(go)
    go = nil
    self:onPlayEnd()
end

function Skill20009:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20009

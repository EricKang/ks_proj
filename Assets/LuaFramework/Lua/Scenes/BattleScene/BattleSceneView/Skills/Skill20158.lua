local Skill20158 = {}

Skill20158.__index = Skill20158

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20158:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20158)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_weiyi = self.skill_base:FindChildObject("Act/enemy")
        self.go_weiyi:SetActive(false)
        self.go_shenshang = self.skill_base:FindChildObject("Act/self")

        --self.hide_delay = 0.48
        self.show_delay = 0.5

    end)
    return self
end

function Skill20158:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20158:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local go = newObject(self.go_shenshang)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = skillbase.hero.transform.position
    go:SetActive(true)

    local go2 = nil
    local hitTarget = skillbase:getHitTarget()
    for i, v in ipairs(hitTarget) do
        if go2== nil then
            go2 = newObject(self.go_weiyi)
            go2.transform:SetParent(skillbase:getFxRoot())
            go2.transform.localScale = Vector3(1, 1, 1)
            go2.transform.position = v:getUnitPos()
            go2:SetActive(true)
        end
    end

    skillbase:ShowBusts(
        function()
            self.onhurt()
            self.onend()
        end
    )


    skillbase:delayDo(
        0,
        self.show_delay,
        function()
            --skillbase:doSpineAnim("20158", false)
            local newPosTile = skillbase:getNewPosTile()
            skillbase.hero:tpToTarget(nil, newPosTile)
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    destroy(go)
    destroy(go2)
    go = nil
    go2 = nil
    self:onPlayEnd()
end

function Skill20158:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:onPlayEnd()
end

return Skill20158

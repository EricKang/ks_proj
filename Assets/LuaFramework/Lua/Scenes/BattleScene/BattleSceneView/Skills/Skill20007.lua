local Skill20007 = {}

Skill20007.__index = Skill20007

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20007:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20007)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.tr_laihui = self.skill_base:FindTransform("Act/laihui")
        self.go_weiyi = self.skill_base:FindChildObject("weiyi")
        self.go_shenshang = self.skill_base:FindChildObject("shenshang")

        self.hide_delay = 0.3
        self.show_delay = 1.1

    end)
    return self
end

function Skill20007:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20007:Play()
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
        go2 = newObject(self.go_weiyi)
        go2.transform:SetParent(skillbase:getFxRoot())
        go2.transform.localScale = Vector3(1, 1, 1)
        go2.transform.position = v:getUnitPos()
        go2:SetActive(true)
    end

    skillbase:delayDo(
        0,
        self.hide_delay,
        function()
            --skillbase.hero.gameObject:SetActive(false)
            skillbase.hero.spin_anim.transform.localScale=Vector3(0,0.36,1)
        end
    )

    skillbase:delayDo(
        0,
        self.show_delay,
        function()
            skillbase:doSpineAnim("200071", false)
            skillbase:ShowBusts(
                function()
                    self.onhurt()
                    self.onend()
                    --skillbase.hero.gameObject:SetActive(true)
                    skillbase.hero.spin_anim.transform.localScale=Vector3(0.36,0.36,1)
                end
            )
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

function Skill20007:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:onPlayEnd()
end

return Skill20007

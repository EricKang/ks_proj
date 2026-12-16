local Skill20146 = {}

Skill20146.__index = Skill20146

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20146:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20146)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.RushDelay = 0.3
        self.ShowDelay = 1.5

        self.go_SkillWorld = self.skill_base:FindChildObject("Act/enemy")

    end)
    return self
end

function Skill20146:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20146:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play({animname = "20146_1"})

    local go_item = newObject(self.go_SkillWorld)
    go_item:SetActive(true)
    go_item.transform:SetParent(skillbase:getFxRoot())
    go_item.transform.localScale = Vector3(1, 1, 1)
    go_item.transform.position = transform.parent.position

    local desTile = skillbase:getNewPosTile()
    local des = desTile:getUnitPos()
    local heroPos = skillbase.hero.transform.position

    if heroPos.x <= des.x then
        go_item.transform.localEulerAngles = Vector3(0, 0, 0)
    else
        go_item.transform.localEulerAngles = Vector3(0, 180, 0)
    end

    skillbase:SetHeroDirc()

    skillbase:delayDo(
        0,
        self.RushDelay,
        function()
            skillbase.hero:tpToTarget(nil, desTile)
        end
    )

    skillbase:ShowBusts(self.onhurt)

    skillbase:delayDo(
        0,
        self.ShowDelay,
        function()
            skillbase:doSpineAnim("20146_2", false)
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    destroy(go_item)
    self:onPlayEnd()
end

function Skill20146:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20146

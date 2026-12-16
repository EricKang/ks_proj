local Skill30002 = {}

Skill30002.__index = Skill30002

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill30002:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill30002)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.hideDelay = 0.1
        self.showDelay = 0.7

        self.go_shunyi1_1 = self.skill_base:FindChildObject("chuansong1_1")
        self.go_shunyi2_1 = self.skill_base:FindChildObject("chuansong2_1")
        self.go_shunyi1_2 = self.skill_base:FindChildObject("chuansong1_2")
        self.go_shunyi2_2 = self.skill_base:FindChildObject("chuansong2_2")

    end)
    return self
end

function Skill30002:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill30002:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local skillReleaseTile = skillbase:getSkillReleaseTile()
    local u2 = skillReleaseTile:getCurrent().view

    skillbase:delayDo(
        0,
        self.hideDelay,
        function()
            self.go_shunyi1_1.transform.position = skillbase.hero.transform.position
            self.go_shunyi1_1:SetActive(false)
            self.go_shunyi1_1:SetActive(true)

            self.go_shunyi1_2.transform.position = u2.transform.position
            self.go_shunyi1_2:SetActive(false)
            self.go_shunyi1_2:SetActive(true)
        end
    )

    skillbase:delayDo(
        0,
        self.hideDelay + 0.4,
        function()
            skillbase.hero:showAvatar(false)
            u2:showAvatar(false)
        end
    )

    skillbase:delayDo(
        0,
        self.showDelay - 0.15,
        function()
            self.go_shunyi2_1:SetActive(false)
            self.go_shunyi2_1:SetActive(true)
            self.go_shunyi2_1.transform.position = u2.transform.position

            self.go_shunyi2_2:SetActive(false)
            self.go_shunyi2_2:SetActive(true)
            self.go_shunyi2_2.transform.position = skillbase.hero.transform.position
        end
    )

    skillbase:delayDo(
        0,
        self.showDelay,
        function()
            self.onhurt()
            skillbase.hero:showAvatar(true)
            u2:showAvatar(true)
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill30002:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill30002

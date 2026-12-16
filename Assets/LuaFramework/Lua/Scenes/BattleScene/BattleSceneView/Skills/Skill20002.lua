local Skill20002 = {}

Skill20002.__index = Skill20002

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20002:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20002)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_lichang = self.skill_base:FindChildObject("Act/lichang_chuxian")

        self.puul_delay = 2
        self.show_lichang_delay = 1.2
        self.show_lichang_delay2 = 0.3

    end)
    return self
end

function Skill20002:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20002:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    skillbase:ShowBusts()

    local dest = skillbase:getSkillReleaseUnitPos()
    self.go_lichang.transform.position = dest

    self.go_lichang:SetActive(false)

    skillbase:delayDo(
        0,
        self.show_lichang_delay,
        function()
            self.go_lichang:SetActive(true)

            skillbase:delayDo(
                0,
                self.show_lichang_delay2,
                function()
                    self.onhurt()
                end
            )
        end
    )

    skillbase:delayDo(
        0,
        self.puul_delay,
        function()
            self.onend()
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20002:onPlayEnd()
    local skillbase = self.skill_base
    self.go_lichang:SetActive(false)
    skillbase:onPlayEnd()
end

return Skill20002

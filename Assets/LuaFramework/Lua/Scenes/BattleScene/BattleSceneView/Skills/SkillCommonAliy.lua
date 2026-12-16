local SkillCommonAliy = {}

SkillCommonAliy.__index = SkillCommonAliy

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillCommonAliy:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillCommonAliy)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        local path = "Act/aliy"
        local skillid = self.skill_base.SkillId
        if 20121 == skillid then
            path = "Act/2"
        end

        self.go_skills = self.skill_base:FindChildObject(path)

    end)
    return self
end

function SkillCommonAliy:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillCommonAliy:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    local u1 = skillbase.hero
    skillbase:Play()

    skillbase:ShowBusts(
        nil,
        function(di)
            skillbase:SetHeroDirc(di)
        end,
        function()
            self.go_skills.transform.position = skillbase:getSkillReleaseUnitPos()
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self.onhurt()

    self:onPlayEnd()
end

function SkillCommonAliy:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)

    skillbase:onPlayEnd()
end

return SkillCommonAliy

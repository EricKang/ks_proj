local SkillFinalMouse = {}

SkillFinalMouse.__index = SkillFinalMouse

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillFinalMouse:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFinalMouse)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)
    self.skill_base:WhenReady(function()
        local path = ""
        self.skillid = self.skill_base.SkillId
        local path = ""
        self.se_delay = 1.85
        if 20125 == self.skillid  then
            path = "Act/dixing_simaxiangru"
            self.se_delay = 0
        elseif 20076 == self.skillid  then
            path = "Act/aim"
            self.se_delay = 0
        elseif 20163 == self.skillid  then
            path = "Act/enemy"
            self.se_delay = 0
        end

        self.go_skills = self.skill_base:FindChildObject(path)

    end)
    return self
end

function SkillFinalMouse:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFinalMouse:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:delayDo(
        0,
        self.se_delay,
        function()
            skillbase.skill_fx:PlaySe()
        end
    )

    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play({nomusic = true})

    -- local dest = skillbase:getSkillReleaseTilePos()

    -- if 20163 == self.skillid then
    local dest = skillbase:getSkillReleaseUnitPos()
    -- end
    if dest ~= nil then
        self.go_skills.transform.position = dest
    end

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillFinalMouse:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:doFinalEnd()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return SkillFinalMouse

local SkillCommonMouse = {}

SkillCommonMouse.__index = SkillCommonMouse

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillCommonMouse:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillCommonMouse)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        local path = ""
        local skillid = self.skill_base.SkillId
        if 20124 == skillid then
            path = "Act/youfang"
        elseif 20061 == skillid then
            path = "Act/lichang"
        elseif 20068 == skillid then
            path = "Act/donghua"
        elseif 20154 == skillid then
            path = "Act/donghua"
        elseif 20114 == skillid then
            path = "Act/saoshe"
        end

        self.go_skills = self.skill_base:FindChildObject(path)

    end)
    return self
end

function SkillCommonMouse:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillCommonMouse:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:SetHeroDirc()

    skillbase:Play()

    local dest = skillbase:getSkillReleaseUnitPos()
    self.go_skills.transform.position = dest

    skillbase:ShowBusts( function(  )
        self.onhurt();
        self.onend();
    end )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillCommonMouse:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return SkillCommonMouse

local SkillCommonEnemy = {}

SkillCommonEnemy.__index = SkillCommonEnemy

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillCommonEnemy:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillCommonEnemy)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        local path = "Act/enemy"
        local skillid = self.skill_base.SkillId
        if 20062 == skillid or 20079 == skillid or 20137 == skillid or 20138 == skillid or skillid == 20129 or skillid == 20181 then
            path = "Act/enemy"
        elseif 20067 == skillid then
            path = "Act"
        elseif 20153 == skillid then
            path = "Act/donghua"
        elseif 20117 == skillid or 20118 == skillid then
            path = "Act/zhunxing"
        elseif 20073 == skillid then
            path = "Act/jiqiren"
        end
        self.go_skills = self.skill_base:FindChildObject(path)

    end)
    return self
end

function SkillCommonEnemy:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillCommonEnemy:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    skillbase:SetHeroDirc()

    skillbase:ShowBusts( function(  )
        self.onhurt();
        self.onend();
    end )

    local skillUnitPos = skillbase:getSkillReleaseUnitPos()
    self.go_skills.transform.position = skillUnitPos

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillCommonEnemy:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return SkillCommonEnemy

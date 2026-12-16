local SkillFinalEnemy = {}

SkillFinalEnemy.__index = SkillFinalEnemy

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillFinalEnemy:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFinalEnemy)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        local go_path = nil
        local skillid = self.skill_base.SkillId
        if 20086 == skillid then
            go_path = "Act/direnshenshang"
        elseif 20211 == skillid or 20045 == skillid or 20063 == skillid or 20139 == skillid or 20179 == skillid or 20183 == skillid  then
            go_path = "Act/enemy"
        end

        self.go_skills = self.skill_base.effectTransform:Find(go_path).gameObject

    end)
    return self
end

function SkillFinalEnemy:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFinalEnemy:Play()
    local skillbase = self.skill_base

    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    skillbase:Play()

    skillbase:SetHeroDirc()

    skillbase:ShowBusts(self.onhurt)

    local skillUnitPos = skillbase:getSkillReleaseUnitPos()
    self.go_skills.transform.position = skillUnitPos

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillFinalEnemy:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:doFinalEnd()
    self.onend()

    skillbase:onPlayEnd()
end

return SkillFinalEnemy

local SkillFinalCopy = {}

SkillFinalCopy.__index = SkillFinalCopy

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillFinalCopy:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFinalCopy)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        local go_path = "Act/copy"
        local skillid = self.skill_base.SkillId
        if 20175 == skillid then
            go_path = "Act/copy"
        end

        self.go_skills = self.skill_base.effectTransform:Find(go_path).gameObject
        self.go_skills:SetActive(false);
    end)
    return self
end

function SkillFinalCopy:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFinalCopy:Play()
    local skillbase = self.skill_base

    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    skillbase:Play()

    skillbase:SetHeroDirc()

    skillbase:ShowBusts(self.onhurt)

    local u1 = skillbase.hero

    local hitTargets = skillbase:getHitTarget()
    for i=1,#hitTargets do


        local hit_t = hitTargets[i];
        local u2 = hit_t:getCurrent().view

        if u1~= u2 then

            local dest = skillbase.tileManager:getUnitPosWithXY(hit_t.x, hit_t.y)

            local go = newObject(self.go_skills)
            go.transform:SetParent(skillbase:getFxRoot())
            go.transform.localScale = Vector3(1, 1, 1)
            go.transform.position = dest
            go:SetActive(true)
        end
    end


    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillFinalCopy:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:doFinalEnd()
    self.onend()

    skillbase:onPlayEnd()
end

return SkillFinalCopy

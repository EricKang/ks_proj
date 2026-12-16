local SkillFinalFullScreen = {}

SkillFinalFullScreen.__index = SkillFinalFullScreen

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillFinalFullScreen:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFinalFullScreen)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_skills = self.skill_base.effectTransform:Find("Act/shifang").gameObject

    end)
    return self
end

function SkillFinalFullScreen:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFinalFullScreen:Play()
    local skillbase = self.skill_base
    

    if skillbase.hero.bhlogic.sid<20000 then
        skillbase:doFinalSkill()
        coroutine.wait(1.35)
    end



    skillbase:Play()

    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    local go = newObject(self.go_skills)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = Vector3(0, 0, 0)
    go:SetActive(true)

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillFinalFullScreen:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:doFinalEnd()
    self.onend()
    skillbase:onPlayEnd()
end

return SkillFinalFullScreen

local Skill1044 = {}

Skill1044.__index = Skill1044

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill1044:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill1044)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function Skill1044:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill1044:Play()
    local skillbase = self.skill_base
    skillbase:doFinalSkill()
    coroutine.wait(1.35)
    skillbase:Play()


    -- local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    local go = newObject(self.go_skills)
    go.transform:SetParent(skillbase:getFxRoot());
    go.transform.localScale = Vector3(1, 1, 1);
    go.transform.position = Vector3(0, 0, 0);
    go:SetActive(true);

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill1044:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill1044

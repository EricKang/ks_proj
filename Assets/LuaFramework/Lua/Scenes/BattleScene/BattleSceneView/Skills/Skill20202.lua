local Skill20202 = {}

Skill20202.__index = Skill20202

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20202:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20202)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        local path = "Act/Push"
        self.go_skills = self.skill_base:FindChildObject(path)

    end)
    return self
end

function Skill20202:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20202:Play()
    local skillbase = self.skill_base
    skillbase:CheckCounterAndAssist()

    skillbase:Play()

    local target=skillbase.targets;

    local hero=target[1].current;

    local go2 = newObject(self.go_skills)
    go2.transform:SetParent(hero.view.transform)
    go2.transform.localScale = Vector3(1, 1, 1)
    go2.transform.localPosition = Vector3(0, 0, 0)
    go2:SetActive(true)
    

    self.onhurt()
    self.onend()

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    destroy(go2);
    skillbase.skill_fx:ReturnCamaraPos()
    self:onPlayEnd()
end

function Skill20202:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:onPlayEnd()
    
end



return Skill20202

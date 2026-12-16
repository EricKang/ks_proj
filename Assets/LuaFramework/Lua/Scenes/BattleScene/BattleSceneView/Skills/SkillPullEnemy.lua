local SkillPullEnemy = {}

SkillPullEnemy.__index = SkillPullEnemy

local SkillBase = import(".SkillBase")
local LuaResManager = require("Utils.LuaResManager")

function SkillPullEnemy:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillPullEnemy)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.PullEnemyDelay = 0.8

        self.Go_PullGo = self.skill_base.effectTransform:Find("zhua").gameObject
    end)
    return self
end

function SkillPullEnemy:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillPullEnemy:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    local dirc = 1
    for i, di in ipairs(skillbase.targets) do
        coroutine.start(
            function()
                skillbase.skill_fx:ShowBusts(skillbase.hero, di)
            end, self.skill_base.transform
        )

        skillbase:SetHeroDirc(di)

        self.Go_PullGo:SetActive(true)
        self.Go_PullGo.transform.position = di:getUnitPos() + Vector3(0, 0.56, 0)

        skillbase.transform:DOScaleZ(1,0):SetDelay(self.PullEnemyDelay):OnComplete(
            funcToTweenAction(
                function()
                    local aimPos = di:getUnitPos() + Vector3(0, 0.56, 0);
                    self.Go_PullGo.transform.position = aimPos
                    self.onhurt()
                end
            )
        )
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillPullEnemy:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    self.Go_PullGo:SetActive(false)

    skillbase:onPlayEnd()
end

return SkillPullEnemy

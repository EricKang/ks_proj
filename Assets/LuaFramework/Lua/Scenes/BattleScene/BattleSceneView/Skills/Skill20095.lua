local Skill20095 = {}

Skill20095.__index = Skill20095

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20095:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20095)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_skills = self.skill_base.effectTransform:Find("Act/fx").gameObject
        self.go_bullet = self.skill_base.effectTransform:Find("Act/bullet").gameObject

        self.showBulletDelay = 0.9
        self.speed = 20
        self.showWindDelay = 1.7
        self.makeFlyDelay = 0.2

    end)
    return self
end

function Skill20095:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20095:Play()
    local skillbase = self.skill_base
    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play()

    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    local go = newObject(self.go_skills)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = Vector3(0, 0, 0)
    go:SetActive(true)

    local gos = {}

    for i, di in ipairs(skillbase.targets) do
        coroutine.start(
            function()
                skillbase.skill_fx:ShowBusts(self.hero, di)
                if i == #skillbase.targets then
                    self.onhurt()
                end
            end, self.skill_base.transform
        )
        local go2 = newObject(self.go_bullet)
        go2.transform:SetParent(skillbase:getFxRoot())
        go2.transform.localScale = Vector3(1, 1, 1)
        go2.transform.position = skillbase.hero.transform.position
        go2:SetActive(true)
        self:FlyBullets(go2, di:getCurrent().view.transform, i)
        table.insert(gos, go2)
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    --删除技能
    destroy(go)
    --删除旋风
    for i, v in ipairs(gos) do
        destroy(v)
    end
    table.Clear(gos)

    self:onPlayEnd()
end

function Skill20095:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:doFinalEnd()

    self.onend()
    skillbase:onPlayEnd()
end

function Skill20095:FlyBullets(go2, tr, i)
    local go_bullet = go2.transform:Find("Bust").gameObject
    go_bullet:SetActive(false)
    self.skill_base.transform:DOScaleZ(1, 0):SetDelay(self.showWindDelay):OnComplete(
        funcToTweenAction(
            function()
                go_bullet:SetActive(true)
                local pos1 = tr.position + Vector3(-0.5, 0.5, 0)
                local pos2 = tr.position + Vector3(0.5, 0.8, 0)
                local pos3 = tr.position + Vector3(0, 1, 0)
                local pos4 = tr.position + Vector3(0, 0, 0)
                local poses = {}
                table.insert(poses, pos1)
                table.insert(poses, pos2)
                table.insert(poses, pos3)

                tr:DOPath(poses, 0.5):SetDelay(self.makeFlyDelay)
                tr:DOMove(pos4, 0.1):SetDelay(1.4 + self.makeFlyDelay + 0.2)
            end
        )
    )

    self.skill_base.transform:DOScaleZ(1, 0):SetDelay(self.showBulletDelay + 0.1 * (i - 1)):OnComplete(
        funcToTweenAction(
            function()
                go2.transform:DOMove(tr.position, self.speed):SetEase(Ease.Linear):SetSpeedBased(true)
            end
        )
    )
end

return Skill20095

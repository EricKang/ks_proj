local Skill20032 = {}

Skill20032.__index = Skill20032

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20032:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20032)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_pos = self.skill_base:FindChildObject("Act/weizhi")
        self.go_skills = self.skill_base:FindChildObject("pingmu")
        self.go_enemys = self.skill_base:FindChildObject("difang")

        self.hideEnemy_delay = 0.95
        self.showEnemy_delay = 2.4

    end)
    return self
end

function Skill20032:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20032:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:doFinalSkill()

    local u1 = skillbase.hero

    coroutine.wait(1.35)

    skillbase:Play()

    local GameScene = GameManager.instance():getInstanceByKey("BattleScene")
    local go = newObject(self.go_skills)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = Vector3.zero
    go:SetActive(true)

    local enemys = {}

    local uu2 = nil

    skillbase:ShowBusts(
        nil,
        function(di)
            skillbase:SetHeroDirc(di)

            uu2 = di:getCurrent().view
            local go2 = newObject(self.go_enemys)
            go2.transform:SetParent(uu2.transform)
            go2.transform.localScale = Vector3(1, 1, 1)
            go2.transform.position = uu2.transform.position
            go2:SetActive(true)
            table.insert(enemys, go2)
        end
    )

    self.go_pos.transform.position = skillbase:getSkillReleaseUnitPos()

    local hitTarget = skillbase:getHitTarget()
    self.enemyviews = {}

    transform:DOScaleZ(1, 0):SetDelay(self.hideEnemy_delay):OnComplete(
        funcToTweenAction(
            function()
                for i, v in ipairs(enemys) do
                    destroy(v)
                end
                table.Clear(enemys)

                for i, v in ipairs(hitTarget) do
                    local uu2 = v:getCurrent().view
                    table.insert(self.enemyviews, uu2)
                    uu2:showAvatar(false)
                    -- uu2.hp_go:SetActive(false)
                end
            end
        )
    )

    transform:DOScaleZ(1, 0):SetDelay(self.showEnemy_delay):OnComplete(
        funcToTweenAction(
            function()
                self.onhurt()
                self.onend()

                for i, v in ipairs(self.enemyviews) do
                    v:showAvatar(true)
                    v:SyncHPPos()
                end
            end
        )
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    destroy(go)
    go = nil
    self:onPlayEnd()
end

function Skill20032:onPlayEnd()
    local skillbase = self.skill_base

    table.Clear(self.enemyviews)

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20032

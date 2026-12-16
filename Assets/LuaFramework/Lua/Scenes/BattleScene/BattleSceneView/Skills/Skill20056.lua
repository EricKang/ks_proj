local Skill20056 = {}

Skill20056.__index = Skill20056

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20056:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20056)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)
    self.skill_base:WhenReady(function()
        self.go_skills = self.skill_base:FindChildObject("duimian")
        self.show_delay = 0.7
        self.hide_delay2 = 1.3
        self.show_delay2 = 1.7

    end)
    return self
end

function Skill20056:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20056:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform

    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    --skillbase:Play({animname = "20056_new"})
    skillbase:Play({animname = "200561"})

    --设置炸弹
    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    local go = newObject(self.go_skills)
    go.transform:SetParent(BattleScene.FxRoot)
    go.transform.localScale = Vector3(1, 1, 1)

    local uu2 = nil

    local hitTarget = skillbase:getHitTarget()
    for k, v in ipairs(hitTarget) do
        coroutine.start(
            function()
                skillbase.skill_fx:ShowBusts(skillbase.hero, v)
                if k == #hitTarget then
                    self.onhurt()
                end
            end, self.skill_base.transform
        )

        skillbase:SetHeroDirc(v)
        uu2 = v
    end

    transform:DOScaleZ(1, 0):SetDelay(self.show_delay):OnComplete(
        funcToTweenAction(
            function()
                local dest = uu2:getUnitPos()

                local te = skillbase.hero.spin_anim.state:SetAnimation(0, "200562", false)
                te:ClearComplete()

                if skillbase:curIsPlayer1() then
                    dest = dest + Vector3(1.5, 0, 0)
                    go.transform.localEulerAngles = Vector3(0, 180, 0)
                    skillbase.hero:SetDir(-1)
                else
                    dest = dest + Vector3(-1.5, 0, 0)
                    go.transform.localEulerAngles = Vector3(0, 0, 0)
                    skillbase.hero:SetDir(1)
                end

                skillbase.hero.transform.position = dest

                go.transform.position = dest
                go:SetActive(true)
            end
        )
    )

    --//再一次消失
    transform:DOScaleZ(1, 0):SetDelay(self.hide_delay2):OnComplete(
        funcToTweenAction(
            function()
                local te = skillbase.hero.spin_anim.state:SetAnimation(0, "200562", false)
                te:ClearComplete()

            end
        )
    )

    --//瞬移回原位
    transform:DOScaleZ(1, 0):SetDelay(self.show_delay2):OnComplete(
        funcToTweenAction(
            function()
                local hero = skillbase.hero
                local newPos = hero.bhlogic:getPos()
                local dest = hero.tileManager:getUnitPosWithXY(newPos.x, newPos.y)


                local te = skillbase.hero.spin_anim.state:SetAnimation(0, "200562", false)
                te:ClearComplete()

                hero.transform.position = dest
                hero:SetDir(hero.initDir)
            end
        )
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    destroy(go)
    go = nil
    self:onPlayEnd()
end

function Skill20056:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase.hero:BackToIdle()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20056

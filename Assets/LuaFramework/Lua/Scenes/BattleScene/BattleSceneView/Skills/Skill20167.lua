local Skill20167 = {}

Skill20167.__index = Skill20167

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20167:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20167)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_enemy = self.skill_base:FindChildObject("Act/enemy")

        self.hide_hero_delay = 0.7
        self.show_hero_delay = 0.8

    end)
    return self
end

function Skill20167:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20167:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    skillbase:Play()

    local skillpos = skillbase:getSkillReleasePos()
    skillbase:SetHeroDirc(skillpos)

    skillbase:ShowBusts()

    local tile = skillbase.tileManager:getTile(skillpos.x,skillpos.y)
    local u2 = tile:getCurrent().view

    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    local go1 = newObject(self.go_enemy)
    go1.transform:SetParent(skillbase:getFxRoot())
    go1.transform.localScale = Vector3(1, 1, 1)
    go1.transform.position = u2.transform.position
    go1:SetActive(true)



    local hero = skillbase.hero
    skillbase:delayDo(
        0,
        self.hide_hero_delay,
        function()
            hero.SceneGo:SetActive(false)

            skillbase:showHero(hero, false)
        end
    )


    skillbase:delayDo(
        0,
        self.show_hero_delay,
        function()
            skillbase:showHero(hero, true)
            skillbase:showHero(u2, true)
            self.onhurt()
            self.onend()
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    hero.SceneGo:SetActive(false)
    destroy(go1)
    go1 = nil
    self:onPlayEnd()
end

function Skill20167:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20167

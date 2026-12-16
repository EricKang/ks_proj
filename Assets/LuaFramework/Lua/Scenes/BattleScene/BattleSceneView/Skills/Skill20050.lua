local Skill20050 = {}

Skill20050.__index = Skill20050

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20050:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20050)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_my = self.skill_base:FindChildObject("Act/zishen")
        self.go_enemy = self.skill_base:FindChildObject("Act/youfang")

        self.hide_hero_delay = 2
        self.show_hero_delay = 2.8

        self.hide_enemy_delay = 2.6
        self.show_enemy_delay = 2.8
        self.jiqiren_show_delay = 0.8
        self.jiqiren_hide_delay = 2.75

    end)
    return self
end

function Skill20050:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20050:Play()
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

    local go2 = newObject(self.go_my)
    go2.transform:SetParent(skillbase:getFxRoot())
    go2.transform.localScale = Vector3(1, 1, 1)
    go2.transform.position = skillbase.hero.transform.position
    go2:SetActive(true)

    local spine = go1.transform:Find("jiqiren"):GetComponent("SkeletonAnimation")
    skillbase:delayDo(
        0,
        self.jiqiren_show_delay,
        function()
            spine.gameObject:SetActive(true)
            spine.state:SetAnimation(0, "20050", false)
        end
    )

    skillbase:delayDo(
        0,
        self.jiqiren_hide_delay,
        function()
            spine.gameObject:SetActive(false)
        end
    )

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
        self.hide_enemy_delay,
        function()
            skillbase:showHero(u2, false)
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
    destroy(go2)
    go1 = nil
    go2 = nil
    self:onPlayEnd()
end

function Skill20050:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20050

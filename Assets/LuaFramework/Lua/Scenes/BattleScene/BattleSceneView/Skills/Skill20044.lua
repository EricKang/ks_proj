local Skill20044 = {}

Skill20044.__index = Skill20044

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20044:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20044)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_skills = self.skill_base.effectTransform:Find("Act/5").gameObject
        self.go_heros = nil

        self.show_delay = 0.2

        self.fly1_delay = 3.15
        self.fly1_time = 0.05

        self.fly1_1_delay = 3.2
        self.fly1_1_time = 0.35

        self.fly2_delay = 3.55
        self.fly2_time = 0.05

        self.fly2_2_delay = 3.6
        self.fly2_2_time = 1

        self.fly3_delay = 5.75
        self.fly3_time = 0.08

        self.off_y1 = 0.5
        self.off_y1_1 = 0.5

        self.off_y2 = 1.1
        self.off_y2_2 = 1.2

        self.back_delay = 5.9

    end)
    return self
end

function Skill20044:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20044:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform

    if skillbase.hero.bhlogic.sid<20000 then
        skillbase:doFinalSkill()
        coroutine.wait(1.35)
    end


    skillbase:Play()

    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")

    local go = newObject(self.go_skills)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = Vector3.zero
    go:SetActive(true)

    local u2 = nil
    local hitTarget = skillbase:getHitTarget()

    for i, v in ipairs(hitTarget) do
        u2 = v:getCurrent().view
        coroutine.start(
            function()
                skillbase.skill_fx:ShowBusts(skillbase.hero, v)
                if (i == #hitTarget) then
                    if self.onhurt then
                        self.onhurt()
                    end
                end
            end, self.skill_base.transform
        )

        skillbase:SetHeroDirc(v)
        

        local y = u2.transform.position.y
        local x = u2.transform.position.x
        if (skillbase.hero.bhlogic.isEnemy) then
            u2.transform:DOMoveX(x - 0.0, 0):SetDelay(self.fly1_delay)
        else
            u2.transform:DOMoveX(x + 0.0, 0):SetDelay(self.fly1_delay)
        end
        --第一段起飞
        u2.transform:DOMoveY(y + self.off_y1, self.fly1_time):SetDelay(self.fly1_delay):OnComplete(
            funcToTweenAction(
                function()
                    u2.spin_anim.state:SetAnimation(0, "hit2", false)
                end
            )
        )
        u2.transform:DOMoveY(y + self.off_y1_1, self.fly1_1_time):SetDelay(self.fly2_delay)

        --第二段起飞
        u2.transform:DOMoveY(y + self.off_y2, self.fly2_time):SetDelay(self.fly2_delay)
        u2.transform:DOMoveY(y + self.off_y2_2, self.fly2_2_time):SetDelay(self.fly2_2_delay)

        --敌人落下
        u2.transform:DOMoveY(y, self.fly3_time):SetDelay(self.fly3_delay):OnComplete(
            funcToTweenAction(
                function()
                    u2.transform:DOMoveX(x, 0)
                end
            )
        )
    end

    local orgPos = skillbase.hero.transform.position
    --瞬移到目标点
    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.show_delay):OnComplete(
        funcToTweenAction(
            function()
                local dest = u2.transform.position
                local isRight = nil
                local sameX = false
                if skillbase.hero.now_x == u2.now_x then
                    sameX = true
                elseif skillbase.hero.now_x > u2.now_x then
                    isRight = true
                else
                    isRight = false
                end
                --相同x,1P到目标左边，2P到目标右边
                if sameX then
                    if skillbase:curIsPlayer1() then
                        isRight = false
                    else
                        isRight = true
                    end
                elseif not skillbase:curIsPlayer1() then
                    isRight = not isRight
                end

                -- if (skillbase.hero.now_x > u2.now_x) then
                if isRight then
                    dest = dest + Vector3(1.5, 0, 0)
                    skillbase.hero:SetDir(-1)
                else
                    dest = dest - Vector3(1.5, 0, 0)
                    skillbase.hero:SetDir(1)
                end
                skillbase.hero.transform.position = dest
                -- skillbase.hero:SyncHPPos()
            end
        )
    )
    --跳回原来的位置
    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.back_delay):OnComplete(
        funcToTweenAction(
            function()
                skillbase.hero.transform.position = orgPos
                skillbase.hero:SetDir(skillbase.hero.initDir)
                -- skillbase.hero:SyncHPPos()
            end
        )
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    destroy(go)
    self:onPlayEnd()
end

function Skill20044:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:doFinalEnd()

    self.onend()

    skillbase:onPlayEnd()
end

return Skill20044

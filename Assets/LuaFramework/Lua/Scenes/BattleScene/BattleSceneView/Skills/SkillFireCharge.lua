local SkillFireCharge = {}

SkillFireCharge.__index = SkillFireCharge

local SkillBase = import(".SkillBase")
local LuaResManager = require("Utils.LuaResManager")
local GameManager = import ".....Common.GameManager"
--[[
    @desc: 
    --@pms: 
        --hero : 释放者，类型： BattleHeroView
        --targets: 被攻击的,类型 [TileLogic]
        --skillcard: 技能 type：skillcard Logic
	--@onhurt:
	--@onend: 
    @return: self
]]
function SkillFireCharge:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillFireCharge)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_skills = self.skill_base.effectTransform:Find("Fx").gameObject
        self.go_heros = self.skill_base.effectTransform:Find("fx_hero").gameObject

        self.show_delay = 0.2

        self.fly1_delay = 1.3
        self.fly1_time = 0.05

        self.fly2_delay = 2.05
        self.fly2_time = 0.05

        self.fly2_2_delay = 2.1
        self.fly2_2_time = 1.3

        self.fly3_delay = 3.4
        self.fly3_time = 0.03

        self.offy_1 = 0.7
        self.offy_2 = 1.5
        self.offy_3 = 1.7

        self.BattleScene = GameManager.instance():getInstanceByKey("BattleScene")

    end)
    return self
end

function SkillFireCharge:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillFireCharge:Play()
    -- 设置背景为黑色

    local skillbase = self.skill_base
    local transform = skillbase.transform

    skillbase:doFinalSkill()

    coroutine.wait(0.35)
    skillbase.skill_fx:PlaySe()
    coroutine.wait(1)
    skillbase.skill_fx.ActGO:SetActive(true)
    skillbase.skill_fx:LetsShakeAndFps()
    skillbase:doStartAnim()

    local go = newObject(self.go_skills)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = Vector3(0, 0, 0)
    go:SetActive(true)

    local go2 = newObject(self.go_heros)
    go2.transform:SetParent(skillbase:getFxRoot())
    go2.transform.localScale = Vector3(1, 1, 1)
    go2.transform.position = skillbase.hero.gameObject.transform.position
    go2:SetActive(true)

    local des_tile = nil
    local target_tile = nil
    for key, var in ipairs(skillbase.targets) do
        local tl = var
        if tl:getCurrent() == nil then
            des_tile = tl
        else
            target_tile = tl
        end
    end

    -- 没有获得des,说明就在这个点上
    if des_tile == nil then
        des_tile = skillbase.hero.bhlogic:getMyTile()
    end

    skillbase.skill_fx.ActGO.transform.position = skillbase.hero.bhlogic:getMyTile():getUnitPos()

    -- 瞬移到目标点
    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.show_delay):OnComplete(
        funcToTweenAction(
            function()
                -- local newPos = hero.
                skillbase.hero:tpToTarget(nil, des_tile)
            end
        )
    )

    local hitTarget = skillbase:getHitTarget()
    for i, var in ipairs(hitTarget) do
        if var:getCurrent() ~= nil and var:getCurrent().view ~= skillbase.hero then
            coroutine.start(
                function()
                    skillbase.skill_fx:ShowBusts(skillbase.hero, var)
                    if (i == #hitTarget) then
                        self.onhurt()
                    end
                end, self.skill_base.transform
            )

            local dirc = skillbase:SetHeroDirc(var)
            skillbase:setSkillDirc(var)
            --敌人被揍飞的延迟

            local y = var:getUnitPos().y
            local x = var:getUnitPos().x

            local enemy = var:getCurrent().view
            local enemy_t = enemy.gameObject.transform
            if skillbase:curIsPlayer1() then --hero是我方的
                enemy_t:DOMoveX(x - 0, 0):SetDelay(self.fly1_delay)
            else
                enemy_t:DOMoveX(x + 0, 0):SetDelay(self.fly1_delay)
            end
            enemy.spin_anim.state:SetAnimation(0, "hit", false)

            enemy_t:DOMoveY(y + self.offy_1, self.fly1_time):SetDelay(self.fly1_delay)
            enemy_t:DOMoveY(y + self.offy_2, self.fly2_time):SetDelay(self.fly2_delay):OnComplete(
                funcToTweenAction(
                    function()
                        enemy.spin_anim.state:SetAnimation(0, "hit2", false)
                        -- local te2 = enemy.spin_anim.state:SetAnimation(0, "hit2", false)
                        -- te2:ClearComplete();
                    end
                )
            )

            enemy_t:DOMoveY(y + self.offy_3, self.fly2_2_time):SetDelay(self.fly2_2_delay)
            enemy_t:DOMoveY(y, self.fly3_time):SetDelay(self.fly3_delay):OnComplete(
                funcToTweenAction(
                    function()
                        -- onhurt()
                        enemy_t:DOMoveX(x, 0)
                        -- enemy:BackToIdle()
                    end
                )
            )
        end
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime

    coroutine.wait(t)

    -- 回血处理

    -- 刷buff

    self:onPlayEnd()
end

function SkillFireCharge:onPlayEnd()
    local skillbase = self.skill_base
    skillbase:doFinalEnd()
    self.onend()
    skillbase:onPlayEnd()
end

return SkillFireCharge

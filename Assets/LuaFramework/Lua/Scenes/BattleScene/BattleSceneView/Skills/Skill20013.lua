local Skill20013 = {}

Skill20013.__index = Skill20013

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20013:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20013)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_zhixiang = self.skill_base:FindChildObject("Act/zhixiang")
        self.go_acts = {}

        local go = nil
        for i = 1, 4 do
            go = self.skill_base:FindChildObject("Act/act" .. i)
            table.insert(self.go_acts, go)
        end
        go = nil

        self.time_2 = {1.167, 0.433}
        self.time_3 = {1.167, 0.433, 0.93}
        self.time_4 = {1.167, 0.433, 0.47, 0.2}
        self.time_5 = {1.167, 0.433, 0.47, 0.2, 0.93}

    end)
    return self
end

function Skill20013:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20013:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    for i, v in ipairs(self.go_acts) do
        v:SetActive(false)
    end

    self.hitTarget = skillbase:getHitTarget()
    local targetCount = #self.hitTarget
    print("TARGET COUNT -----------------------------------------------" .. targetCount)

    local animname = "20013"
    if targetCount == 2 then
        animname = "20013"
    elseif targetCount == 3 then
        animname = "200132"
    elseif targetCount == 4 then
        animname = "200133"
    elseif targetCount == 5 then
        animname = "200134"
    end

    skillbase:Play({animname = animname})
    self.go_zhixiang:SetActive(false)
    self.go_acts[targetCount - 1]:SetActive(true)

    local onNextFunc = function(next_hero)
        coroutine.start(
            function()
                skillbase.hurtWait = true
                --防止没有置为false
                coroutine.wait(2)
                if skillbase.hurtWait then
                    skillbase.hurtWait = false
                end
            end, self.skill_base.transform
        )
    end

    local onHurtEnd = function()
        self:onPlayEnd()
    end

    local delaytime = 0

    --表现层正常执行，与逻辑层判定无关
    for k, v in ipairs(self["time_" .. targetCount]) do
        delaytime = delaytime + v
        skillbase:delayDo(
            0,
            delaytime,
            function()
                if not skillbase.hurtWait then
                    skillbase.hurtWait = true
                end
                -- 如果已经被打死了，动画那么跳过这一目标
                -- if self.hitTarget[k]:getCurrent() ~= nil then
                self.go_zhixiang:SetActive(false)
                self.go_zhixiang:SetActive(true)
                self.go_zhixiang.transform.position = self.hitTarget[k]:getUnitPos() + Vector3(0, 0.7, 0)
                
                coroutine.start(
                    function()
                        skillbase.skill_fx:ShowBullets(skillbase.hero, self.hitTarget[k],function()
                            skillbase.hurtWait = false
                        end )
                    end
                )
                -- else 
                --     coroutine.start(
                --         function()
                --             coroutine.wait(1)
                --             skillbase.hurtWait = false
                --         end
                --     )
                -- end
            end
        )
    end
    
    skillbase.hurtWait = true
    skillbase:divideHurt(self.onhurt, onNextFunc, onHurtEnd)

    
end

function Skill20013:onPlayEnd()
    local skillbase = self.skill_base

    self.onend()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20013

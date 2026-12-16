local Skill20099 = {}

Skill20099.__index = Skill20099

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20099:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20099)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.showeff_delay = 1.67
        self.moveSpd = 8

        self.go_eff = self.skill_base:FindChildObject("loop")

    end)
    return self
end

function Skill20099:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20099:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play()

    local u1 = skillbase.hero
    transform:DOScaleZ(1, 0):SetDelay(self.showeff_delay):OnComplete(
        funcToTweenAction(
            function()
                self.go_eff:SetActive(true)
                local te2 = skillbase:doSpineAnim("200991", true)
            end
        )
    )

    self.FinishMove = false

    local aimPos = Vector3(0, 0, 0)
    local nowPos = u1.transform.position

    local isLeft = 1
    local skillPos = skillbase:getSkillReleasePos()
    local skillX = skillPos.x
    local heroX = u1.bhlogic.x

    isLeft = skillbase:SetHeroDirc(skillPos)
    if (skillX > heroX) then
        aimPos = skillbase:getUnitPosWithXY(skillbase.tileManager.gridx - 1, skillPos.y)
    else
        aimPos = skillbase:getUnitPosWithXY(0, skillPos.y)
    end

    u1.transform:DOMoveX(aimPos.x, self.moveSpd)
            :SetDelay(self.showeff_delay)
            :SetEase(Ease.Linear)
            :SetSpeedBased(true)
            :OnUpdate(handler(u1,u1.SyncHPPos))
            :OnComplete(
                funcToTweenAction(
                    function()
                        
                        u1:SetDir(isLeft * -1)
                        u1.transform:DOMoveX(nowPos.x, self.moveSpd)
                                :SetEase(Ease.Linear)
                                :SetDelay(0.2)
                                :SetSpeedBased(true)
                                :OnUpdate(handler(u1,u1.SyncHPPos))
                                :OnComplete(
                                    funcToTweenAction(
                                        function()
                                            skillbase:ShowBusts(self.onhurt)
                                            self.FinishMove = true
                                        end
                                    )
                                )
                    end
                )
            )

    coroutine.waitWhile(
        function()
            return self.FinishMove == false
        end
    )

    -- local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    -- coroutine.wait(t)
    
    self:onPlayEnd()
end

function Skill20099:onPlayEnd()
    local skillbase = self.skill_base
    self.go_eff:SetActive(false)
    self.onend()

    skillbase.hero:BackToIdle()
    skillbase.hero:SyncHPPos()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20099

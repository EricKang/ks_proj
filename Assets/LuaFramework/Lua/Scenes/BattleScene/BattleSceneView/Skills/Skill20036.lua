local Skill20036 = {}

Skill20036.__index = Skill20036

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20036:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20036)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.move_delay = 0.2
        self.move_time = 0.2
        self.back_delay = 5.2
        self.back_time = 0.1
        self.show_delay = 0.4
        self.hide_delay = 5

        self.go_ps = self.skill_base:FindChildObject("Act/yanwu")
        self.SkillId = 20036

    end)
    return self
end

function Skill20036:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20036:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform

    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    skillbase:Play()

    transform:DOScaleZ(1, 0):SetDelay(self.show_delay):OnComplete(
        funcToTweenAction(
            function()
                self.go_ps:SetActive(true)
            end
        )
    )

    transform:DOScaleZ(1, 0):SetDelay(self.hide_delay):OnComplete(
        funcToTweenAction(
            function()
                self.go_ps:SetActive(false)
            end
        )
    )

    local hitTarget = skillbase:getHitTarget()
    local skillPos = skillbase:getSkillReleasePos()
    local di_pos = nil
    for k, v in ipairs(hitTarget) do
        di_pos = v:getPos()
        --目标敌人是技能释放位置的敌人
        if di_pos.x == skillPos.x and di_pos.y == skillPos.y then
            coroutine.start(
                function()
                    skillbase.skill_fx:ShowBusts(skillbase.hero, v)
                    self.onhurt()
                end, self.skill_base.transform
            )

            skillbase:SetHeroDirc(v)

            local u1 = skillbase.hero
            local u2 = v:getCurrent().view
            local oldPos = u1.transform.position
            u1.transform:DOMove(u2.transform.position, self.move_time):OnUpdate(handler(u1,u1.SyncHPPos)):SetDelay(self.move_delay)
            u1.transform:DOMove(oldPos, self.back_time):OnUpdate(handler(u1,u1.SyncHPPos)):SetDelay(self.back_delay):OnComplete(
                funcToTweenAction(
                    function()
                        u1:SetDir(u1.initDir)
                    end
                )
            )
        end
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20036:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20036

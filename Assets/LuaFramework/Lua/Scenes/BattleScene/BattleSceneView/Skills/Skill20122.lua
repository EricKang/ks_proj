local Skill20122 = {}

Skill20122.__index = Skill20122

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20122:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20122)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.baozhaDelay = 1.083
        self.showFindDelay = 1.5
        self.hideFindDelay = 3.75
        self.moveLaohuDelay = 2.75
        self.moveSpd = 6
        self.laohu_stayTime = 0.2

        self.go_laohu = self.skill_base:FindChildObject("Act/laohu")
        self.go_find = self.skill_base:FindChildObject("Act/find")
        self.go_baozha = self.skill_base:FindChildObject("Act/1")

    end)
    return self
end

function Skill20122:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20122:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform

    skillbase:doFinalSkill()

    coroutine.wait(1.35)

    skillbase:Play()

    local u2 = nil
    local hitTarget = skillbase:getHitTarget()
    u2 = hitTarget[1]:getCurrent().view
    skillbase:SetHeroDirc()

    self.go_laohu:SetActive(false)

    transform:DOScaleZ(1, 0):SetDelay(self.baozhaDelay):OnComplete(
        funcToTweenAction(
            function()
                self.go_baozha:SetActive(true)
            end
        )
    )

    transform:DOScaleZ(1, 0):SetDelay(self.showFindDelay):OnComplete(
        funcToTweenAction(
            function()
                self.go_find:SetActive(true)
                skillbase.hero:showAvatar(false)
            end
        )
    )

    transform:DOScaleZ(1, 0):SetDelay(self.hideFindDelay):OnComplete(
        funcToTweenAction(
            function()
                self.go_find:SetActive(false)
                skillbase.hero:showAvatar(true)
            end
        )
    )

    local FinishMove = false
    transform:DOScaleZ(1, 0):SetDelay(self.moveLaohuDelay):OnComplete(
        funcToTweenAction(
            function()
                self.go_laohu.transform.localPosition = Vector3.zero
                self.go_laohu:SetActive(true)
                local sp_laohu = self.go_laohu:GetComponent("SkeletonAnimation")
                sp_laohu.state:SetAnimation(0, "run", true)
                self.go_laohu.transform:DOMove(u2.transform.position, self.moveSpd):SetEase(Ease.Linear):SetSpeedBased(
                    true
                ):OnComplete(
                    funcToTweenAction(
                        function()
                            self.onhurt()

                            transform:DOScaleZ(1, self.laohu_stayTime):OnComplete(
                                funcToTweenAction(
                                    function()
                                        FinishMove = true
                                        self.go_laohu:SetActive(false)
                                    end
                                )
                            )
                        end
                    )
                )
            end
        )
    )

    coroutine.waitWhile(
        function()
            return FinishMove == false
        end
    )
    self.go_baozha:SetActive(false)
    self.go_laohu:SetActive(false)
    self:onPlayEnd()
end

function Skill20122:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20122

local Skill20106 = {}

Skill20106.__index = Skill20106

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20106:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20106)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.enemyFlyDelay = 0.4
    self.enemyFlyTime = 0.4

    self.enemyFlyDownDelay = 1.2
    self.enemyFlyDownTime = 0.25

    self.moveSpd = 5
    self.moveDelay = 0

    self.backDelay = 0.5

    return self
end

function Skill20106:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20106:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:doFinalSkill(
        function()
            skillbase:ShowBuff({prefab = "zhuanzhi", autoDestroy = -1})
        end
    )

    coroutine.wait(1.35)

    -- local hitTarget = skillbase:getHitTarget()
    local tar = skillbase:getSkillReleaseTile()
    local u2 = tar:getCurrent().view
    local u1 = skillbase.hero
    skillbase:SetHeroDirc()

    local FinishMove = false
    transform:DOScaleZ(1, 0):SetDelay(self.moveDelay):OnComplete(
        funcToTweenAction(
            function()
                local dir = -1

                --skillbase:doSpineAnim("run", true)


                --走到敌人面前
                --翻脸
                skillbase:SetHeroDirc(u2.bhlogic);

                local oldpos=u1.gameObject.transform.position;
                local dest = u2.gameObject.transform.position;
                --在敌人右边
                local isRight = nil
                local sameX = false
                if u1.bhlogic.x == u2.bhlogic.x then
                    sameX = true
                elseif u1.bhlogic.x > u2.bhlogic.x then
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

                -- if u1.bhlogic.x > u2.bhlogic.x then
                if isRight then
					dest = dest+Vector3(1.4, 0, 0);
					dir = -1;
					u1:SetDir(-1);
				    --在敌人左边
				else
				
					dest= dest-Vector3(1.4, 0, 0);
					dir = 1;
					u1:SetDir(1);
                end

                u1:moveToPos(dest,function (  )
                    skillbase:Play()

                    skillbase:delayDo(
                        0,
                        self.enemyFlyDelay,
                        function()
                            u2.spin_anim.state:SetAnimation(0, "hit2", false)
                        end
                    )
    
                    skillbase:MakeUnitMove(u2, Vector3(0, 3.6, 0), self.enemyFlyTime, self.enemyFlyDelay)
    
                    skillbase:MakeUnitMove(
                        u2,
                        Vector3(0, 0, 0),
                        self.enemyFlyDownTime,
                        self.enemyFlyDownDelay,
                        function()
                            skillbase:ShowBusts(self.onhurt)
    
                            skillbase:delayDo(
                                0,
                                self.backDelay,
                                function()

                                    --走回去
                                    --在敌人右边
                                    if dest.x < oldpos.x then
                                        dir = 1;
                                        u1:SetDir(1);
                                    --在敌人左边
                                    else
                                        dir = -1;
                                        u1:SetDir(-1);
                                    end
                                    u1:moveToPos(oldpos,function (  )
                                        u1:BackToIdle()
                                        FinishMove = true
                                    end)


                                end
                            )
                        end
                    )
                end)




				

                
            end
        )
    )

    coroutine.waitWhile(
        function()
            return FinishMove == false
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20106:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20106

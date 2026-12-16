local Skill20203 = {}

Skill20203.__index = Skill20203

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

--瞬移
function Skill20203:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20203)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, onhurt, onend, self)

    self.SkillId = 20203
    self.SkillId2 = 202031

    self.hideDelay = 0.74
    self.showDelay = 1

    return self
end

function Skill20203:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20203:Play()
    local skillbase = self.skill_base


    skillbase:doFinalSkill()

    coroutine.wait(1.35)
    skillbase:Play()
    


    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.hideDelay):OnComplete(
        funcToTweenAction(
            function()
                skillbase.hero.spin_anim.gameObject:SetActive(false)

                for i=1,#skillbase.targets do
                    if skillbase.targets[i].current==nil then
                        local newPos = {x=skillbase.targets[i].x,y=skillbase.targets[i].y}
                        skillbase.hero:tpToTarget(nil, newPos)
                    end
                end
            end
        )
    )



    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.showDelay):OnComplete(
        funcToTweenAction(
            function(  )
                skillbase.hero.spin_anim.gameObject:SetActive(true)
                skillbase:doSpineAnim(tostring(self.SkillId2))
            end
        )
    )

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    self:onPlayEnd()
end

function Skill20203:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20203

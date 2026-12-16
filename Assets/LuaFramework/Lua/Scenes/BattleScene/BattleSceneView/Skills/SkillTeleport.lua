local SkillTeleport = {}

SkillTeleport.__index = SkillTeleport

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

--瞬移
function SkillTeleport:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillTeleport)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, onhurt, onend, self)

    self.skill_base:WhenReady(function()
        self.SkillId = 20088
        self.SkillId2 = 200882

        self.hideDelay = -0.4
        self.showDelay = 0.8

        self.go_shunyi1 = self.skill_base.effectTransform:Find("go1")
        self.go_shunyi2 = self.skill_base.effectTransform:Find("go2")

    end)
    return self
end

function SkillTeleport:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillTeleport:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    local tr_go1 = newObject(self.go_shunyi1).transform
    tr_go1.localScale = Vector3(1, 1, 1)
    local tr_go2 = newObject(self.go_shunyi2).transform
    tr_go2.localScale = Vector3(1, 1, 1)

    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.hideDelay + 0.4):OnComplete(
        funcToTweenAction(
            function()
                --skillbase.hero.spin_anim.gameObject:SetActive(false)
                skillbase.hero.spin_anim.transform.localScale=Vector3(0,0.35,1)
                tr_go1.gameObject:SetActive(true)
                tr_go1.position = skillbase.hero.transform.position
            end
        )
    )

    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.showDelay - 0.15):OnComplete(
        funcToTweenAction(
            function()
                local newPos = skillbase.hero.bhlogic:getPos()
                skillbase.hero:tpToTarget(nil, newPos)
            end
        )
    )

    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.showDelay):OnComplete(
        funcToTweenAction(
            function(  )
                skillbase:doSpineAnim(tostring(self.SkillId2))
                --skillbase.hero.spin_anim.gameObject:SetActive(true)
                skillbase.hero.spin_anim.transform.localScale=Vector3(0.35,0.35,1)
                tr_go2.gameObject:SetActive(true)
                tr_go2.transform.position = skillbase.hero.bhlogic:getMyTile():getUnitPos()
            end
        )
    )

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    destroy(tr_go1.gameObject)
    destroy(tr_go2.gameObject)

    self:onPlayEnd()
end

function SkillTeleport:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return SkillTeleport

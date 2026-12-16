local Skill20229 = {}

Skill20229.__index = Skill20229

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

--瞬移
function Skill20229:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20229)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, onhurt, onend, self)

    self.skill_base:WhenReady(function()
        self.SkillId = 20229

        self.moveDelay = 0.5

        self.go_shunyi = self.skill_base.effectTransform:Find("Act/shunyi")

    end)
    return self
end

function Skill20229:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20229:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    local tr_go = newObject(self.go_shunyi).transform
    tr_go.localScale = Vector3(1, 1, 1)
    tr_go.gameObject:SetActive(true)
    tr_go.position = skillbase.hero.transform.position

    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.moveDelay):OnComplete(
        funcToTweenAction(
            function()
                local destile = skillbase:getNewPosTile()
                skillbase.hero:tpToTarget(nil,destile)
            end
        )
    )

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    destroy(tr_go.gameObject)

    self:onPlayEnd()
end

function Skill20229:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20229

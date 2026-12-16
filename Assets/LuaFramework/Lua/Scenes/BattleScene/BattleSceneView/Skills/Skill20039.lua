local Skill20039 = {}

Skill20039.__index = Skill20039

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20039:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20039)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)
    self.skill_base:WhenReady(function()
        self.go_skillItem = self.skill_base:FindChildObject("Act/buff_qi")
        self.tr_qi = self.go_skillItem.transform:Find("go_qizi")

    end)
    return self
end

function Skill20039:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20039:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    for k, v in ipairs(skillbase.targets) do
        skillbase:SetHeroDirc(v)
    end

    local dest = skillbase:getSkillReleaseUnitPos()
    self.go_skillItem:SetActive(true)
    self.go_skillItem.transform.position = dest

    self.tr_qi:DOLocalMoveY(0.51, 0.2):SetDelay(0.5):OnComplete(
        funcToTweenAction(
            function()
                self.onhurt()
            end
        )
    )

    skillbase.transform:DOScaleX(1, 1.2):SetDelay(0.5):OnComplete(
        funcToTweenAction(
            function()
                self.go_skillItem:SetActive(false)
            end
        )
    )

    skillbase:ShowBusts()

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20039:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20039

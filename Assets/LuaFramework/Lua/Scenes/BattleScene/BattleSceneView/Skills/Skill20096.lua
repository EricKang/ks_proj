local Skill20096 = {}

Skill20096.__index = Skill20096

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20096:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20096)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_SkillWorld = self.skill_base:FindTransform("Skill20045").gameObject

        self.RushDelay = 0.3
        self.RushTime = 0.3

    end)
    return self
end

function Skill20096:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20096:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    local go_item = newObject(self.go_SkillWorld)
    go_item:SetActive(true)
    go_item.transform:SetParent(skillbase:getFxRoot())
    go_item.transform.localScale = Vector3(1, 1, 1)
    go_item.transform.position = skillbase.transform.parent.position

    --我方角色tween到目标点
    local des_target = skillbase:getNewPosTile()

    local newPos = {x = des_target.x, y = des_target.y}
    local dest = des_target:getUnitPos()
    local dirc = 1
    if skillbase.hero.transform.position.x <= dest.x then
        dirc = 1
    else
        dirc = -1
    end
    skillbase.hero:SetDir(dirc)

    local aimPos = skillbase.hero.transform.position
    if (dirc == 1) then
        go_item.transform.localEulerAngles = Vector3(0, 0, 0)
        aimPos = aimPos + Vector3(5, 0, 0)
    else
        go_item.transform.localEulerAngles = Vector3(0, 180, 0)
        aimPos = aimPos - Vector3(5, 0, 0)
    end

    skillbase.transform:DOScaleZ(1, 0):SetDelay(self.RushDelay):OnComplete(
        funcToTweenAction(
            function()
                skillbase.hero:tpToTarget(nil, newPos)
                self.onhurt()
            end
        )
    )

    skillbase:ShowBusts()

    coroutine.wait(self.RushDelay + self.RushTime + 0.4)
    skillbase.hero.transform.position = dest
    destroy(go_item)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20096:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:onPlayEnd()
end

return Skill20096

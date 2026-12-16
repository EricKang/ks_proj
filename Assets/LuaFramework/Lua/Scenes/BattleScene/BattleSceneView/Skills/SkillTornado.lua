local SkillTornado = {}

SkillTornado.__index = SkillTornado

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillTornado:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillTornado)

    self.onhurt = onhurt
    self.onend = onend
    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.flyDelay = 0.45
        self.flyTime = 0.3

        self.tornado = self.skill_base.effectTransform:Find("buff_jufeng")

    end)
    return self
end

function SkillTornado:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillTornado:ShowBust(target, ii)
    self.skill_base.transform:DOScaleZ(1, 0):SetDelay(self.flyDelay - 0.1 + (ii - 1) * 0.1):OnComplete(
        funcToTweenAction(
            function()
                coroutine.start(
                    function()
                        self.skill_base.skill_fx:ShowBusts(self.skill_base.hero, target)
                        if ii == #self.skill_base.targets then
                        end
                    end, self.skill_base.transform
                )
            end
        )
    )
end

function SkillTornado:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    -- skillbase:SetHeroDirc(di)
    local skillPos = skillbase:getSkillReleasePos()
    local skill_x = skillPos.x
    local skill_y = skillPos.y
    local skillUnitPos = skillbase:getSkillReleaseUnitPos()
    local dir = 1
    if skillbase.hero.now_x > skill_x then
        dir = -1
    end
    skillbase.hero:SetDir(dir)
    coroutine.wait(self.flyDelay)

    -- 设置飓风移动
    self.tornado.gameObject:SetActive(true)
    self.tornado.position = skillbase.skill_fx.ActGO.transform.position
    self.tornado:DOMove(skillUnitPos, self.flyDelay):OnComplete(
        funcToTweenAction(
            function()
                self.tornado.gameObject:SetActive(false)
                self.onhurt()
                self.onend()
            end
        )
    )

    local hitTarget = skillbase:getHitTarget()
    for i, v in ipairs(hitTarget) do
        coroutine.wait(self.flyTime / 2)
        coroutine.wait(0.15)
        self:ShowBust(v, i)
    end
    

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    -- 刷新buff

    --destroy
    self:onPlayEnd()
end

function SkillTornado:onPlayEnd()
    local skillbase = self.skill_base
    

    skillbase:onPlayEnd()
end

return SkillTornado

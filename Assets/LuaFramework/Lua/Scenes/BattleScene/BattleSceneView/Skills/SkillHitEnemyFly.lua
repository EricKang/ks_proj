local SkillHitEnemyFly = {}

SkillHitEnemyFly.__index = SkillHitEnemyFly

local SkillBase = import(".SkillBase")
local LuaResManager = require("Utils.LuaResManager")

function SkillHitEnemyFly:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillHitEnemyFly)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.delays = {0.45, 0.7, 1.3}
    self.offs = {
        Vector3(0, 1, 0),
        Vector3(0, 2, 0),
        Vector3(0, 0, 0)
    }
    self.times = {
        0.025,
        0.025,
        0.15
    }

    return self
end

function SkillHitEnemyFly:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillHitEnemyFly:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    local dirc = 1

    local hitTargets = skillbase:getHitTarget()
    local hitTile = hitTargets[1]
    local u2 = hitTile:getCurrent().view

    skillbase:SetHeroDirc(hitTile)
    skillbase:ShowBusts(
        self.onhurt,
        function()
            -- skillbase:delayDo(
            --     0,
            --     0.4,
            --     function()
            --         coroutine.start(function()
            --             skillbase.skill_fx:makeFps(0.6)
            --         end)
            --     end
            -- )
            for j = 1, #self.delays do
                self:MakeEnemyFly(u2, j)
            end
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillHitEnemyFly:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:onPlayEnd()
end

function SkillHitEnemyFly:MakeEnemyFly(enemy, i)
    self.skill_base:MakeUnitMove(enemy, self.offs[i], self.times[i], self.delays[i])
end

return SkillHitEnemyFly

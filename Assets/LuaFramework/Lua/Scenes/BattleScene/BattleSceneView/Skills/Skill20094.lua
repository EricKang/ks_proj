local Skill20094 = {}

Skill20094.__index = Skill20094

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20094:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20094)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.showNewHero = 0.4

    return self
end

function Skill20094:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20094:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local summon = skillbase:getSummon()

    if summon ~= nil then
        summon.view:showAvatar(false)
        coroutine.wait(self.showNewHero)
        self.onhurt()
        summon.view:showAvatar(true)
        skillbase:summonForcePlaySkill(summon, {skillid = 200942,heroid = 40001}, NOP, self.onend)
    else
        coroutine.wait(self.showNewHero)
        self.onhurt()
        summon = skillbase:getSummon()
        if summon ~= nil then --有可能放在黑洞上
            skillbase:summonForcePlaySkill(summon, {skillid = 20094,heroid = 40001}, NOP, self.onend)
        else
            
            coroutine.start(function()
                coroutine.wait(0.1)
                self.onend()
            end,self.skill_base.transform)
        end
        
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20094:onPlayEnd()
    local skillbase = self.skill_base

    skillbase:onPlayEnd()
end

return Skill20094

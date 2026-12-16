local Skill20145 = {}

Skill20145.__index = Skill20145

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20145:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20145)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)


    self.skill_base:WhenReady(function()
        self.tr_dir = {}
        local temp_tr = nil
        for i = 1, 3 do
            temp_tr = self.skill_base:FindTransform("Act/" .. tostring(i))
            table.insert(self.tr_dir, temp_tr)
        end


    end)
    return self
end

function Skill20145:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20145:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    skillbase:Play()

    local u1 = skillbase.hero
    for i, v in ipairs(self.tr_dir) do
        v.gameObject:SetActive(false)
    end

    local skillPos = skillbase:getSkillReleasePos()
    skillbase:SetHeroDirc(skillPos)

    skillbase:ShowBusts(self.onhurt)


    local isUp = false

    if skillPos.x == u1.now_x then
        isUp = true
        if skillPos.y > u1.now_y then
            self.tr_dir[2].gameObject:SetActive(true)
        else
            self.tr_dir[3].gameObject:SetActive(true)
        end
    end

    if (skillPos.y == u1.now_y) then
        self.tr_dir[1].gameObject:SetActive(true)
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20145:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    if skillbase.hero.FanjiGo then
        skillbase.hero.FanjiGo:SetActive(false)
    end

    if skillbase.hero.CommonGo then
        skillbase.hero.CommonGo:SetActive(false)
    end

    for i, v in ipairs(self.tr_dir) do
        v.gameObject:SetActive(false)
    end
    
    skillbase:onPlayEnd()
end

return Skill20145

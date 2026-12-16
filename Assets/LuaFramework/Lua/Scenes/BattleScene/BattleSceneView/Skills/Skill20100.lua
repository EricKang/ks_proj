local Skill20100 = {}

Skill20100.__index = Skill20100

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20100:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20100)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)
    self.skill_base:WhenReady(function()
        self.atkDir = {}
        local pathes = {"shang", "xia", "zuo", "you"}
        local temp_go = nil
        for i, v in ipairs(pathes) do
            temp_go = self.skill_base:FindChildObject("Act/" .. v)
            table.insert(self.atkDir, temp_go)
        end

    end)
    return self
end

function Skill20100:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20100:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    for i, v in ipairs(self.atkDir) do
        v:SetActive(false)
    end

    local skillPos = skillbase:getSkillReleasePos()
    local u1 = skillbase.hero
    if (skillPos.x == u1.bhlogic.x) then
        if (skillPos.y > u1.bhlogic.y) then
            self.atkDir[1]:SetActive(true)
        else
            self.atkDir[2]:SetActive(true)
        end
    elseif skillPos.y == u1.bhlogic.y then
        local isLeft = true
        if skillbase:curIsPlayer1() then
            if skillPos.x < u1.bhlogic.x then
                isLeft = true
            else
                isLeft = false
            end
        else
            if skillPos.x > u1.bhlogic.x then
                isLeft = true
            else
                isLeft = false
            end
        end

        if not skillbase:curIsPlayer1() then
            isLeft = not isLeft
        end

        if isLeft then
            self.atkDir[3]:SetActive(true)
        else
            self.atkDir[4]:SetActive(true)
        end
    end

    skillbase:SetHeroDirc(skillPos)

    skillbase:ShowBusts(
        self.onhurt
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20100:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill20100

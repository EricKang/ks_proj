local Skill20182 = {}

Skill20182.__index = Skill20182

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20182:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20182)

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

        self.back_time=0.2
        self.moveDelay = 0.4

    end)
    return self
end

function Skill20182:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20182:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    skillbase:Play()

    local u1 = skillbase.hero

    for i, v in ipairs(self.tr_dir) do
        v.gameObject:SetActive(false)
    end

    local skillPos = skillbase:getSkillReleasePos()
    skillbase:SetHeroDirc(skillPos)

    skillbase:ShowBusts(function()
        self.onhurt()
        self.onend()
    end)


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

    skillbase:delayDo(
        0,
        self.moveDelay,
        function()
            --位移
            local hitTargets = skillbase:getHitTarget()
            for i=1,#hitTargets do
                local hit_t = hitTargets[i];
                local u2 = hit_t:getCurrent().view
                local mytile=u2.bhlogic:getMyTile();
                local dest = skillbase.tileManager:getUnitPosWithXY(mytile.x, mytile.y)
                u2.transform:DOMove(dest, self.back_time):OnUpdate(handler(u2, u2.SyncHPPos))
            end
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20182:onPlayEnd()
    local skillbase = self.skill_base
    -- self.onend()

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

return Skill20182

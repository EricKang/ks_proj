local Skill20069 = {}

Skill20069.__index = Skill20069

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20069:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20069)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.ling_spine = nil
        self.tr_dir = {}
        local temp_tr = nil
        for i = 1, 3 do
            temp_tr = self.skill_base:FindTransform("Act/" .. tostring(i))
            table.insert(self.tr_dir, temp_tr)
        end

        self.delay = 0
        self.moveDelay = 0.4
        self.atkTime = 0.1

    end)
    return self
end

function Skill20069:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20069:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    skillbase:Play()

    local u1 = skillbase.hero
    if self.ling_spine == nil then
        self.ling_spine = u1.spine_go.transform:Find("ling"):GetComponent("SkeletonAnimation")
    end

    for i, v in ipairs(self.tr_dir) do
        v.gameObject:SetActive(false)
    end

    local skillPos = skillbase:getSkillReleasePos()
    skillbase:SetHeroDirc(skillPos)

    skillbase:ShowBusts(self.onhurt)

    transform:DOScaleZ(1, 0):SetDelay(self.delay):OnComplete(
        funcToTweenAction(
            function()
                self.ling_spine.transform.localPosition = Vector3(0, 0.2, 0)
                self.ling_spine.state:SetAnimation(0, "20069", false)
            end
        )
    )

    local isUp = false

    if skillPos.x == u1.now_x then
        isUp = true
        if skillPos.y > u1.now_y then
            transform:DOScaleZ(1, 0):SetDelay(self.moveDelay):OnComplete(
                funcToTweenAction(
                    function()
                        self.ling_spine.transform:DOLocalMove(Vector3(0.75, 8, 0), self.atkTime)
                    end
                )
            )
            self.tr_dir[2].gameObject:SetActive(true)
        else
            transform:DOScaleZ(1, 0):SetDelay(self.moveDelay):OnComplete(
                funcToTweenAction(
                    function()
                        self.ling_spine.transform:DOLocalMove(Vector3(0, -12, 0), self.atkTime)
                    end
                )
            )
            self.tr_dir[3].gameObject:SetActive(true)
        end
    end

    if (skillPos.y == u1.now_y) then
        transform:DOScaleZ(1, 0):SetDelay(self.moveDelay):OnComplete(
            funcToTweenAction(
                function()
                    self.ling_spine.transform:DOLocalMove(Vector3(11.27, -1.9, 0), self.atkTime)
                end
            )
        )
        self.tr_dir[1].gameObject:SetActive(true)
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20069:onPlayEnd()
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
    self.ling_spine.transform.localPosition = Vector3(0, 0.2, 0)
    skillbase:onPlayEnd()
end

return Skill20069

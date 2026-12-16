local Skill20231 = {}

Skill20231.__index = Skill20231

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20231:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20231)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    
    self.skill_base:WhenReady(function()
        self.go_run = self.skill_base:FindChildObject("run")
        self.go_act = self.skill_base:FindChildObject("skill")
        self.go_run:SetActive(false);
        self.go_act:SetActive(false);

    end)
    return self
end

function Skill20231:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20231:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    skillbase:doFinalSkill()

    coroutine.wait(1.35)


    --线跑到目标点
    local desTile = skillbase:getNewPosTile()
    local des = desTile:getUnitPos()
    skillbase:doSpineAnim("20231_1", true)
    self.go_run:SetActive(true);


    local FinishMove = false
    skillbase.hero:tpToTarget(nil,desTile,true,function (  )
        FinishMove = true
    end);
    --[[
    skillbase.hero.transform:DOMove(Vector3(des.x, des.y, 0), 6):SetSpeedBased(true):OnUpdate(
        funcToTweenAction(
            function()
                skillbase.hero:SyncHPPos();
            end
        )
    ):OnComplete(
            funcToTweenAction(
                function()
                    
                    FinishMove = true
                 
                end
            )
        )
    ]]


    coroutine.waitWhile(
        function()
            return FinishMove == false
        end
    )

    self.go_run:SetActive(false);
    self.go_act:SetActive(true);
    skillbase:Play({animname = "20231_2"})

    skillbase:ShowBusts(self.onhurt)


    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    self:onPlayEnd()

end

function Skill20231:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:doFinalEnd()
    skillbase:onPlayEnd()
end

return Skill20231

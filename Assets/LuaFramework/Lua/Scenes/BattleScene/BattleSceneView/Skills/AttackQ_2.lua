local AttackQ_2 = {}
--秦始皇普攻
AttackQ_2.__index = AttackQ_2

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function AttackQ_2:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, AttackQ_2)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.gou_spine =  self.skill_base:FindChildObject("Act/gou"):GetComponent("SkeletonAnimation")
        self.go_pao =  self.skill_base:FindChildObject("Act/gou/GameObject/pao").gameObject;
        self.go_atk =  self.skill_base:FindChildObject("Act/gou/GameObject/atk").gameObject;

        self.delay1 = 0.55;

    end)
    return self
end

function AttackQ_2:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function AttackQ_2:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go

    local str_atk = "attack"

    skillbase:CheckCounterAndAssist()

    skillbase:Play({animname = str_atk})

    local dir=skillbase:SetHeroDirc()

    skillbase:ShowBusts(self.onhurt)

    self.gou_spine.gameObject:SetActive(false);
    self.go_pao.gameObject:SetActive(false);
    self.go_atk.gameObject:SetActive(false);

    self.gou_spine.transform.localPosition = Vector3(-0.24, -0.24);
    local u2 = skillbase.targets[1].view
    local pos = u2.transform.position;
    local pos2 = self.gou_spine.transform.position;
    self.runtime = Vector3.Distance(pos, pos2)/20;

    skillbase:delayDo(
        0,
        self.delay1,
        function()
			self.gou_spine.gameObject:SetActive(true);
			self.go_pao:SetActive(true);


			--狗旋转跑过去
            self.gou_spine.state:ClearTracks()
            self.gou_spine.state:SetAnimation(0, "run", true)
            self.gou_spine.transform:DOMove(Vector3(pos.x- dir*0.8, pos.y+0.3), self.runtime):SetEase(Ease.Linear);
        end
    )

    skillbase:delayDo(
        0,
        self.delay1+self.runtime,
        function()
            self.go_pao:SetActive(false);
			self.go_atk.gameObject:SetActive(true);
			self.gou_spine.state:ClearTracks();
			self.gou_spine.state:SetAnimation(0, "attack", false);
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(self.delay1+self.runtime+t)
    self:onPlayEnd()
end

function AttackQ_2:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return AttackQ_2

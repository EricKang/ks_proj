local Skill20178 = {}

Skill20178.__index = Skill20178

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20178:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20178)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)


    self.skill_base:WhenReady(function()
        self.go_weiyi = self.skill_base:FindChildObject("Act/enemy")
        self.go_shenshang = self.skill_base:FindChildObject("Act/1duan")
        self.go_weiyi:SetActive(false);
        self.go_shenshang:SetActive(false);


        self.hide_delay = 0.48
        self.show_delay = 0.8
        self.fly_delay = 1.5
        self.back_time=0.2

    end)
    return self
end

function Skill20178:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20178:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local go = newObject(self.go_shenshang)
    go.transform:SetParent(skillbase:getFxRoot())
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.position = skillbase.hero.transform.position
    go:SetActive(true)

    local go2 = nil
    local hitTarget = skillbase:getHitTarget()
    for i, v in ipairs(hitTarget) do
        go2 = newObject(self.go_weiyi)
        go2.transform:SetParent(skillbase:getFxRoot())
        go2.transform.localScale = Vector3(1, 1, 1)
        go2.transform.position = v:getUnitPos()
        go2:SetActive(true)
    end

    local skillPos = skillbase:getSkillReleasePos()
    skillbase:SetHeroDirc(skillPos)
    

    local u1=skillbase.hero;
    local bh=skillbase.hero.bhlogic;
    self.onhurt()

    local ready_charge_pullback=bh.ready_charge_pullback;
    local info=bh:getChargeBackPms(ready_charge_pullback);

    local enemy=info.enemy;
    if enemy==nil then
        --敌人不位移
    else
        --敌人的原始位置
        local x=enemy.x;
        local y=enemy.y;
    end

    --敌人新位置
    local newenemyx=info.tgtx;
    --我方新位置
    local newmyx=info.mposx;

    skillbase:ShowBusts(
        function()
        end
    )

    --我方隐藏
    skillbase:delayDo(
        0,
        self.hide_delay,
        function()
            --skillbase.hero.gameObject:SetActive(false)
            --我方位移到新位置
            local dest = skillbase.tileManager:getUnitPosWithXY(newmyx, bh.y)
            u1.transform.position=dest;
        end
    )

    --我方出现
    skillbase:delayDo(
        0,
        self.show_delay,
        function()
            --skillbase.hero.gameObject:SetActive(true)
        end
    )


    local hitTargets = skillbase:getHitTarget();
    local u2=hitTargets[1]:getCurrent().view
    --敌人位移到新位置
    skillbase:delayDo(
        0,
        self.fly_delay,
        function()
            local dest2 = skillbase.tileManager:getUnitPosWithXY(newenemyx, u2.bhlogic.y)
            if enemy~=nil then
                u2.transform:DOMoveX(dest2.x, 0.6):OnUpdate(handler(u2, u2.SyncHPPos))
            end
            
            u2.transform:DOMoveY(dest2.y+1.5, 0.4):OnUpdate(handler(u2, u2.SyncHPPos))
            u2.transform:DOMoveY(dest2.y, 0.2):SetDelay(0.4):OnUpdate(handler(u2, u2.SyncHPPos))
        end
    )


    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    destroy(go)
    destroy(go2)
    go = nil
    go2 = nil
    self:onPlayEnd()
end

function Skill20178:onPlayEnd()
    self.onend()
    local skillbase = self.skill_base
    skillbase:onPlayEnd()
end

return Skill20178

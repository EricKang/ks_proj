local Skill20069_2 = {}

Skill20069_2.__index = Skill20069_2

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20069_2:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20069_2)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_zuo= self.skill_base:FindChildObject("Act/you")
        self.go_shang= self.skill_base:FindChildObject("Act/shang")
        self.go_xia= self.skill_base:FindChildObject("Act/xia")

    end)
    return self
end

function Skill20069_2:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20069_2:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play({animname = "20069"})


    local skillPos = skillbase:getSkillReleasePos()
    skillbase:SetHeroDirc(skillPos)

    skillbase:ShowBusts(self.onhurt)

    
    local isUp = false;
    
    local u1 = skillbase.hero
    --判断点击的方向
    if (skillPos.x == u1.now_x) then
    
        isUp = true;
        --上
        if (skillPos.y > u1.now_y) then
        
            self.go_shang:SetActive(true);
        
        else
        --下
        
            self.go_xia:SetActive(true);

        end
    end

    if (skillPos.y == u1.now_y) then
    
        --左右
        self.go_zuo:SetActive(true);

    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function Skill20069_2:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    if skillbase.hero.FanjiGo then
        skillbase.hero.FanjiGo:SetActive(false)
    end

    if skillbase.hero.CommonGo then
        skillbase.hero.CommonGo:SetActive(false)
    end


    skillbase:onPlayEnd()
end

return Skill20069_2

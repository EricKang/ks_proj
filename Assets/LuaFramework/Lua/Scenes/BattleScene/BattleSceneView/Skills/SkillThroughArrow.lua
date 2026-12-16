--[[
    luaide  模板位置位于 Template/FunTemplate/NewFileTemplate.lua 其中 Template 为配置路径 与luaide.luaTemplatesDir
    luaide.luaTemplatesDir 配置 https://www.showdoc.cc/web/#/luaide?page_id=713062580213505
    author:{author}
    time:2019-01-22 14:49:04
    贯通箭
    ]]
local SkillThroughArrow = {}

SkillThroughArrow.__index = SkillThroughArrow

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")

function SkillThroughArrow:New(pms, onhurt, onend)
    print("SkillThroughArrow create")
    local self = {}
    setmetatable(self, SkillThroughArrow)

    self.onhurt = onhurt
    self.onend = onend

    self.arrowSpd = 25
    self.arrowDealy = 1.25

    self.skill_base = SkillBase:New(pms, self)

    Util.FixABSpineShaderBug(self.skill_base._go)
    self.tr_fly = Util.FindChild(self.skill_base._go.transform, "fly")

    return self
end

function SkillThroughArrow:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillThroughArrow:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    local dirc = 1
    for key, di in pairs(skillbase.targets) do
        dirc = skillbase:SetHeroDirc(di)
        coroutine.start(
            function()
                skillbase.skill_fx:ShowBullets(skillbase.hero, di)
                if (key == #skillbase.targets) then
                    self.onhurt()
                end
            end, self.skill_base.transform
        )
    end

    local hero=skillbase.hero.bhlogic;

    --赵月皮肤改时间
    if hero.cfg_id==10001 and hero.skinid==1013 then 
        self.arrowDealy=0.6;
    end
    if hero.cfg_id==10001 and hero.skinid==1001 then 
        self.arrowDealy=0.6;
    end


    skillbase._go.transform:DOScaleZ(1, 0):SetDelay(self.arrowDealy):OnComplete(
        funcToTweenAction(
            function()
                print("arrow adjust")
                self.tr_fly.gameObject:SetActive(true)
                self.tr_fly.position = skillbase.hero.gameObject.transform.position + Vector3(0, 0.5, 0)
                self.tr_fly:DOMoveX(self.arrowSpd * dirc, 30):SetSpeedBased(true):SetEase(Ease.Linear)
            end
        )
    )

    coroutine.wait(0.6)

    local ad = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive")
    local t = ad.LifeTime

    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillThroughArrow:onPlayEnd( )
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return SkillThroughArrow

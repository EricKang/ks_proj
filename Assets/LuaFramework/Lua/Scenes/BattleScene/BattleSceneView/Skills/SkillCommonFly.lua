local SkillCommonFly = {}

SkillCommonFly.__index = SkillCommonFly

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function SkillCommonFly:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillCommonFly)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skillid = self.skill_base.SkillId

    return self
end

function SkillCommonFly:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillCommonFly:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    skillbase:SetHeroDirc()

    if 20113 == self.skillid then
        for k,v in ipairs(skillbase.targets) do
            coroutine.start( 
                function (  )
                    skillbase.skill_fx:ShowBullets(skillbase.hero, v)
                    if k == #skillbase.targets then
                        if self.onhurt ~= nil then
                            self.onhurt()
                        end
                    end
                end, self.skill_base.transform
            )
        end
    else
        skillbase:ShowBullets(self.onhurt)
    end
    
    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function SkillCommonFly:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)

    skillbase:onPlayEnd()
end

return SkillCommonFly

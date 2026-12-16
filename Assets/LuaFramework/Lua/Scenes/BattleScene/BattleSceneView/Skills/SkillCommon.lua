local SkillCommon = {}

SkillCommon.__index = SkillCommon

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")

function SkillCommon:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, SkillCommon)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function SkillCommon:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function SkillCommon:Play()
    local skillbase = self.skill_base
    local skillid = skillbase.SkillId
    local anim_str = tostring(skillid)
    if skillid == 30003 or skillid == 30209 then
        anim_str = "attack"
    elseif 30011 == skillid then
        anim_str = "skill"
    elseif 30017 == skillid or  30071 == skillid  then
        anim_str = "idle"
    end
    skillbase:Play({animname = anim_str})
    
    skillbase:SetHeroDirc()
    if 20011 ~= skillid and 30031 ~= skillid then
        skillbase:ShowBusts(self.onhurt)
    else
        skillbase:ShowBusts()
    end

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    if 20011 == skillid or 30031 == skillid then
        self.onhurt()
    end
    self:onPlayEnd()
end

function SkillCommon:onPlayEnd()
    local skillbase = self.skill_base
    
    self.onend()

    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)

    skillbase:onPlayEnd()
end

return SkillCommon

local {moduleName} = {}

{moduleName}.__index = {moduleName}

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function {moduleName}:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, {moduleName})

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    return self
end

function {moduleName}:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end
    )
end

function {moduleName}:Play()
    local skillbase = self.skill_base
    local transform = skillbase._transform
    local gameObject = skillbase._go
    skillbase:Play()

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    self:onPlayEnd()
end

function {moduleName}:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return {moduleName}

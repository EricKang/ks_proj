local Skill30010 = {}

Skill30010.__index = Skill30010

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill30010:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill30010)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.go_dixing = self.skill_base:FindChildObject("dixing_30014")

    end)
    return self
end

function Skill30010:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill30010:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    skillbase:Play()

    local go_item = nil

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(self.onhurt)

    go_item = newObject(self.go_dixing)
    go_item:SetActive(true)
    go_item.transform:SetParent(skillbase:getFxRoot())
    go_item.transform.localScale = Vector3(1,1,1)
    go_item.transform.position = skillbase.tileManager:getUnitPosWithXY(skillbase.hero.now_x, skillbase.hero.now_y)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)
    destroy(go_item)
    self:onPlayEnd()
end

function Skill30010:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()

    skillbase:onPlayEnd()
end

return Skill30010

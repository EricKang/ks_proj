local Skill20093 = {}

Skill20093.__index = Skill20093

local SkillBase = import(".SkillBase")
local LuaResManager = require("Utils.LuaResManager")
local GameManager = import ".....Common.GameManager"

function Skill20093:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20093)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.feng = self.skill_base.effectTransform:Find("feng").gameObject
    end)
    return self
end

function Skill20093:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20093:Play()
    local skillbase = self.skill_base
    skillbase:Play()

    local feng_tiles = {}

    for i, tile in pairs(skillbase.hero.tileManager.tiles) do
        if tile.jufeng_list ~= nil and #tile.jufeng_list > 0 then
            local feng = newObject(self.feng)
            feng.transform.localScale = Vector3(1, 1, 1)
            feng.transform:SetParent(skillbase:getFxRoot())
            feng.transform.position = tile:getUnitPos()

            feng:SetActive(true)

            -- tile:execuBuff({type = "CallWind"})
            table.insert(feng_tiles, feng)
        end
    end

    skillbase:ShowBusts(self.onhurt)

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    for i, v in ipairs(feng_tiles) do
        destroy(v)
    end
    feng_tiles = nil
    self:onPlayEnd()
end

function Skill20093:onPlayEnd()
    local skillbase = self.skill_base
    self.onend()
    skillbase:onPlayEnd()
end

return Skill20093

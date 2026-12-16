local Skill20049 = {}

Skill20049.__index = Skill20049

local LuaResManager = require("Utils.LuaResManager")
local SkillBase = import(".SkillBase")
local GameManager = import ".....Common.GameManager"

function Skill20049:New(pms, onhurt, onend)
    local self = {}
    setmetatable(self, Skill20049)

    self.onhurt = onhurt
    self.onend = onend

    self.skill_base = SkillBase:New(pms, self)

    self.skill_base:WhenReady(function()
        self.ShowJiqirenDelay = 1.1

        self.go_enemy = self.skill_base:FindChildObject("Act/enemy")
        self.go_up = self.skill_base:FindChildObject("Act/enemy/bust_shang")
        self.go_down = self.skill_base:FindChildObject("Act/enemy/bust_xia")

    end)
    return self
end

function Skill20049:StartPlay()
    coroutine.start(
        function()
            self:Play()
        end, self.skill_base.transform
    )
end

function Skill20049:Play()
    local skillbase = self.skill_base
    local transform = skillbase.transform
    local gameObject = skillbase._go
    self.go_enemy:SetActive(false)

    skillbase:CheckCounterAndAssist()

    skillbase:Play()

    self.go_up:SetActive(false)
    self.go_down:SetActive(false)

    skillbase:SetHeroDirc()
    skillbase:ShowBusts(
        self.onhurt,
        function(target)
            local heroY = skillbase.hero.now_y
            if target.y == heroY then
                skillbase:delayDo(
                    0,
                    self.ShowJiqirenDelay,
                    function()
                        self.go_enemy:SetActive(true)
                        self.go_enemy.transform.position = target:getCurrent().view.transform.position
                    end
                )
            elseif target.y == heroY - 1 then
                self.go_down:SetActive(true)
            elseif target.y == heroY + 1 then
                self.go_up:SetActive(true)
            end
        end
    )

    local t = skillbase.skill_fx.ActGO:GetComponent("AutoDeactive").LifeTime
    coroutine.wait(t)

    self:onPlayEnd()
end

function Skill20049:onPlayEnd()
    local skillbase = self.skill_base
    
    self.onend()

    self.go_enemy:SetActive(false)
    skillbase:setFanjiGo(false)
    skillbase:setCommonGo(false)
    skillbase:onPlayEnd()
end

return Skill20049

local ModuleSkill = {}

ModuleSkill.__index = ModuleSkill

local User = require "Entity.User"

local SkillConfig = import("Config.SkillConfig")
local UnitJoConfig = require "Config.UnitConfig"
local CommonSkillConfig = import("Config.CommonSkillConfig")

function ModuleSkill:Init()
    self.go_canUse = self.transform:Find("down").gameObject
    self.go_select = self.transform:Find("down/select").gameObject
    self.go_select:SetActive(false)
    self.go_lock = self.transform:Find("cantUse").gameObject
    self.go_lock:SetActive(false)

    self.tex_name = self.transform:Find("down/name"):GetComponent("Text")
    self.tex_cost = self.transform:Find("down/cost"):GetComponent("Text")
    self.img_icon = self.transform:Find("down/icon"):GetComponent("Image")

    if self.gameObject:GetComponent("JButton") ~= nil then
        self.ShowBtn = self.gameObject:GetComponent("JButton")
        self.ShowBtn:SetOnClickLuaCallback(
            function(_jb)
                self:PressDown()
            end
        )

        self.ShowBtn:SetOnLongPressDownLuaCallback(handler(self, self.onLongPressDown))
        self.ShowBtn:SetOnLongPressUpCallback(handler(self, self.onLongPressUp))
    end
end

function ModuleSkill:onLongPressDown()
    if self.SID then
        SkillInfoBox:Show(nil, self.SID)
    end
end

function ModuleSkill:onLongPressUp()
    -- SkillInfoBox:hideSelf()
end

function ModuleSkill:SetItem(Transform, _Team, _SJO, onClick, checkFunc)
    local self = {}
    setmetatable(self, ModuleSkill)
    logError("discard")
    -- self.transform = Transform
    -- self.gameObject = Transform.gameObject
    -- self.onClick = onClick
    -- self.checkUnlockFunc = checkFunc
    -- self.SID = _SJO.id
    -- self.SJO = _SJO
    -- self.Team = _Team
    -- self:Init()

    -- self:SetCard()

    return self
end

function ModuleSkill:New(tr, onClick, checkFunc)
    local self = {}
    setmetatable(self, ModuleSkill)
    self.transform = tr
    self.gameObject = tr.gameObject
    self.onClick = onClick

    self:Init()

    return self
end

function ModuleSkill:refreshMe(_MJO)
    self.mid = _MJO.id

    self.MJO = _MJO
    local userM = GBIns:getModule(self.mid)
    if userM then
        self.SID = CommonSkillConfig.instance():getSkillByLv(self.mid, userM.lv)
        if self.SID then
            self.SJO = SkillConfig.instance():getConfigWithId(self.SID)
        end
    else
        self.SID = nil
        self.SJO = nil
    end
    self:SetCard()
end

function ModuleSkill:SetCard()
    if self.MJO == nil then
        self.gameObject:SetActive(false)
        return
    end

    local userM = GBIns:getModule(self.mid)
    if userM and self.SJO then
        self:MakeLock(false)

        self:setSkill(self.SJO.id)
    else
        self:MakeLock(true)
    end

    self.gameObject:SetActive(true)
    self:MakeSelect(false)
end

function ModuleSkill:setSkill(skillId)
    local sjo = SkillConfig.instance():getConfigWithId(skillId)
    if sjo then
        self.img_icon.sprite = DD.SkillAtlas[sjo.icon]

        self.tex_name.text = sjo.name
        self.tex_cost.text = sjo.cost
    end
end

--点击
function ModuleSkill:PressDown()
    self.onClick(self)
end

function ModuleSkill:MakeSelect(bool)
    self.go_select:SetActive(bool)
end

function ModuleSkill:MakeLock(bool)
    self.go_lock:SetActive(bool)
    self.go_canUse:SetActive(not bool)
    self.IsLock = bool
end

return ModuleSkill

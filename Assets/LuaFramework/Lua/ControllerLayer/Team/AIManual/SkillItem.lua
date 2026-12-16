local SkillItem = {}

SkillItem.__index = SkillItem

local SkillConfig = import("Config.SkillConfig")
local UnitConfig = import("Config.UnitConfig")

function SkillItem:New(tr, parent, onClick)
    local self = {}
    setmetatable(self, SkillItem)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.parentTr = parent

    self.orgScale = tr.localScale

    self.onClick = onClick

    self.inUseGo = self.transform:Find("inUse").gameObject
    self.emptyGo = self.transform:Find("null").gameObject
    self.emptyGo:SetActive(false)

    self.normalGo = self.inUseGo.transform:Find("normal").gameObject --角色普通技能、通用技能
    self.ultGo = self.inUseGo.transform:Find("ult").gameObject --角色大招，角色普通攻击

    self.icon = self.normalGo.transform:Find("mask/icon"):GetComponent("Image")
    self.head = self.ultGo.transform:Find("mask/icon"):GetComponent("Image")
    self.element = self.inUseGo.transform:Find("element"):GetComponent("Image")
    self.name = self.inUseGo.transform:Find("name"):GetComponent("Text")
    self.cost = self.inUseGo.transform:Find("costbg/t"):GetComponent("Text")
    self.atkIcon = self.ultGo.transform:Find("atkIcon").gameObject

    local btn = self.transform:GetComponent("JButton")
    if btn then
        btn:SetOnLongPressDownLuaCallback(handler(self, self.onLongPress))
        btn:SetOnClickLuaCallback(
            function()
                self.onClick(self)
            end
        )
    end
    
    return self
end

function SkillItem:refreshMe(data)
    self.data = data
    self.isAttack = data.skillId == -1000
    self.skillId = data.skillId
    self.hid = data.hid
    self.atkIcon:SetActive(self.isAttack)
    if not self.isAttack then
        local skillCfg = SkillConfig.instance():getConfigWithId(self.skillId)
        local isFinal = SkillConfig.instance():isUTSkill(self.skillId)
        self.name.text = skillCfg.name
        self.normalGo:SetActive(not isFinal)
        self.ultGo:SetActive(isFinal)
        if isFinal then
            local hero = GBIns:getHeroWithHeroId(self.hid)
            local skinid = ""
            if hero ~= nil and hero.skin > 0 then
                skinid = "_" .. hero.skin
            end
            local id = "sb_" .. self.hid .. skinid
            self.head.sprite = DD.HeroAtlas[id]
        else
            self.icon.sprite = DD.SkillAtlas[skillCfg.icon]
        end

        self.cost.text = skillCfg.cost
        self.element.sprite = DD.SkillAtlas["attr_" .. skillCfg.element]
    else
        self.normalGo:SetActive(false)
        self.ultGo:SetActive(true)
        local hero = GBIns:getHeroWithHeroId(self.hid)
        local skinid = ""
        if hero ~= nil and hero.skin > 0 then
            skinid = "_" .. hero.skin
        end
        local id = "sb_" .. self.hid .. skinid
        self.head.sprite = DD.HeroAtlas[id]
        self.name.text = GetUITransTex(11290)

        self.cost.text = 0
        local heroCfg = UnitConfig.instance():getHeroCfgById(self.hid)
        self.element.sprite = DD.SkillAtlas["attr_" .. heroCfg.element]
    end

    -- self.emptyGo:SetActive(data.isEmpty)
end

function SkillItem:onLongPress()
    if not self.isAttack then
        SkillInfoBox:Show(self.hid, self.skillId)
    end
end

function SkillItem:Clone()
    local go = newObject(self.gameObject)
    go.transform:SetParent(self.parentTr)
    go.transform.localScale = self.orgScale
    go.transform.localPosition = Vector3(0, 0, 0)
    return SkillItem:New(go.transform, self.parentTr, self.onClick)
end

function SkillItem:onuse()
    self.gameObject:SetActive(true)
end

function SkillItem:unuse()
    self.gameObject:SetActive(false)
    self.transform:SetParent(self.parentTr)
end

function SkillItem:onDestroy()
end

return SkillItem

local TowerHeroItem = {}

TowerHeroItem.__index = TowerHeroItem

local UnitConfig = import("Config.UnitConfig")

function TowerHeroItem:New(transform, towerController)
    local self = {}
    setmetatable(self, TowerHeroItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.towerController = towerController

    self.go_info = transform:Find("new").gameObject
    self.go_null = transform:Find("null").gameObject

    self.head = transform:Find("new/img"):GetComponent("Image")
    self.lv = transform:Find("new/t"):GetComponent("Text")
    self.job = transform:Find("new/job"):GetComponent("Image")
    self.img_element = transform:Find("new/element"):GetComponent("Image")
    self.btn_info = transform:GetComponent("JButton")
    self.btn_info:SetOnClickLuaCallback(handler(self, self.ClickHero))
    self.name = transform:Find("new/namebg/t"):GetComponent("Text")

    if transform:Find("new/del") ~= nil then
        self.btn_del = transform:Find("new/del"):GetComponent("JButton")
        self.btn_del:SetOnClickLuaCallback(handler(self, self.DelHero))
    end

    self.img_hp = transform:Find("new/hpcover/cover"):GetComponent("Image")
    self.img_sp = transform:Find("new/pwcover/cover"):GetComponent("Image")

    return self
end

function TowerHeroItem:ClickHero()
    self.towerController:OnHeroClick(self.HItem)
end

function TowerHeroItem:DelHero()
    self.towerController:OnHeroClick(self.HItem)
end

function TowerHeroItem:Refesh(thero)
    self.HItem = thero
    if thero == nil or thero.HInfo == nil then
        self.HInfo = nil
        self.go_info:SetActive(false)
        self.go_null:SetActive(true)
    else
        self.HInfo = self.HItem.HInfo
        local hero = self.HInfo

        local heroJo = UnitConfig.instance():getCfgWithId(hero.hid)

        self.go_info:SetActive(true)
        self.go_null:SetActive(false)
        self.name.text = heroJo.name
        self.lv.text = "LV-" .. hero.lv
        self.job.sprite = DD.Atlas["b" .. heroJo.job]
        self.img_element.sprite = DD.SkillAtlas["attr_" .. heroJo.element]
        local skin = ""
        if hero.skin > 0 then
            skin = "_" .. hero.skin
        end

        local sID = "min_" .. heroJo.sid .. skin
        self.head.sprite = DD.HeroAtlas[sID]

        self.img_hp.fillAmount = 1
        self.img_sp.fillAmount = 0
    end
end

return TowerHeroItem

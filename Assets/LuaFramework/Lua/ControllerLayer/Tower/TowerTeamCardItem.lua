local TowerTeamCardItem = {}

TowerTeamCardItem.__index = TowerTeamCardItem

local UnitConfig = import("Config.UnitConfig")
local DressConfig = import("Config.DressConfig")
local StarUpConfig = import("Config.StarUpConfig")

function TowerTeamCardItem:New(transform, index, onclick, ondressclick)
    local self = {}
    setmetatable(self, TowerTeamCardItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onClick = onclick
    self.onDressClick = ondressclick

    self.Index = index
    self.isHaveHero = false

    self.tr_null = transform:Find("null")
    self.tr_content = transform:Find("new")

    local btn = self.transform:GetComponent("JButton")
    btn:SetOnClickLuaCallback(handler(self, self.OnClickMe))

    self.btnDress = self.tr_content:Find("Dress"):GetComponent("JButton")
    self.btnDress:SetOnClickLuaCallback(handler(self, self.ClickDress))

    self.img_hero = self.tr_content:Find("Hero/content/mask/hero"):GetComponent("Image")

    self.tr_lizhuang_info = self.tr_content:Find("Dress/mask/new")
    self.name_lizhuang = self.tr_lizhuang_info:Find("title"):GetComponent("Text")
    self.img_lizhuang = self.tr_lizhuang_info:Find("mask/img"):GetComponent("Image")
    self.tr_lizhuang_info.gameObject:SetActive(false)

    self.img_hp = self.tr_content:Find("Hero/content/hpcover/cover"):GetComponent("Image")
    self.img_up = self.tr_content:Find("Hero/content/pwcover/cover"):GetComponent("Image")

    self.img_stars = {}
    self.oldStar = self.tr_content:Find("Hero/content/down/rate").gameObject
    for i = 0, 6 - 1 do
        local star = self.tr_content:Find(string.format("Hero/content/down/rate/star (%d)", i)):GetComponent("Image")
        table.insert(self.img_stars, star)
    end

    self.newStar = self.tr_content:Find("Hero/content/down/newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.name = self.tr_content:Find("Hero/content/down/nameBg/name"):GetComponent("Text")
    self.lv = self.tr_content:Find("Hero/content/down/nameBg/lv"):GetComponent("Text")

    self.img_job = self.tr_content:Find("Hero/content/job"):GetComponent("Image")
    self.img_element = self.tr_content:Find("Hero/content/element"):GetComponent("Image")
    self.img_rarity = self.tr_content:Find("Hero/content/rarity"):GetComponent("Image")

    return self
end

function TowerTeamCardItem:OnClickMe()
    if self.onClick then
        self.onClick(self)
    end
end

function TowerTeamCardItem:SetHp(per)
    self.img_hp.fillAmount = per
end

function TowerTeamCardItem:SetUp(per)
    self.img_up.fillAmount = per
end

function TowerTeamCardItem:ClickDress()
    if self.onDressClick then
        self.onDressClick(self)
    end
end

function TowerTeamCardItem:HideCard()
    self.HInfo = nil

    self.isHaveHero = false
    self.tr_null.gameObject:SetActive(true)
    self.tr_content.gameObject:SetActive(false)
end

function TowerTeamCardItem:GetLizhuangBd(type, skillID, val)
end

function TowerTeamCardItem:ShowCard(hInfo)
    self.HInfo = hInfo
    self.isHaveHero = true
    self.tr_null.gameObject:SetActive(false)
    self.tr_content.gameObject:SetActive(true)

    local heroJo = UnitConfig.instance():getCfgWithId(hInfo.hid)
    local EDressID = hInfo.towerUdid or 0

    if EDressID > 0 then
        self.tr_lizhuang_info.gameObject:SetActive(true)
        local cDress = GBIns:getDressById(EDressID)

        local spID = string.format("%d_min", cDress.did)
        if (DD.HeroAtlas:ContainsKey(spID)) then
            self.img_lizhuang.sprite = DD.HeroAtlas[spID]
        else
            self.img_lizhuang.sprite = nil
        end

        self.CDress = cDress

        local dressJo = DressConfig.instance():getDressById(cDress.did)

        self.name_lizhuang.text = dressJo.name
    else
        self.CDress = nil
        self.tr_lizhuang_info.gameObject:SetActive(false)
    end

    self.img_job.sprite = DD.Atlas["b" .. heroJo.job]
    self.img_element.sprite = DD.SkillAtlas["attr_" .. heroJo.element]
    self.lv.text = "LV-" .. hInfo.lv

    if heroJo.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas["rare1"]
    elseif heroJo.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas["rare2"]
    elseif heroJo.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas["rare3"]
    elseif heroJo.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas["rare4"]
    end

    local skin = ""
    if hInfo.skin > 0 then
        skin = "_" .. hInfo.skin
    end
    local sID = "s_" .. heroJo.sid .. skin
    self.img_hero.sprite = DD.HeroAtlas[sID]

    
    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, hInfo.star2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = hInfo.star2+ 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end


    self.name.text = heroJo.name
end

return TowerTeamCardItem

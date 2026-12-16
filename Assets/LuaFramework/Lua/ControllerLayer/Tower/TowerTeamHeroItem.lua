local TowerTeamHeroItem = {
    Hp_Per = 1,
    Up_Per = 0
}

TowerTeamHeroItem.__index = TowerTeamHeroItem

local UnitConfig = import("Config.UnitConfig")

function TowerTeamHeroItem:New(transform, onclick)
    local self = {}
    setmetatable(self, TowerTeamHeroItem)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.onclick = onclick

    self.go_info = transform:Find("new").gameObject
    self.go_null = transform:Find("null").gameObject

    self.go_cantBattle = transform:Find("new/cantBattle").gameObject
    self.go_cantBattle:SetActive(false)

    self.name = transform:Find("new/name"):GetComponent("Text")

    self.head = transform:Find("new/img"):GetComponent("Image")
    self.lv = transform:Find("new/t"):GetComponent("Text")
    self.job = transform:Find("new/job"):GetComponent("Image")
    self.img_element = transform:Find("new/element"):GetComponent("Image")
    self.btn_info = self.gameObject:GetComponent("JButton")
    self.btn_info:SetOnClickLuaCallback(handler(self, self.OnClick))

    self.go_select = transform:Find("new/team").gameObject

    self.img_stars = {}
    self.oldStar = transform:Find("new/rate").gameObject
    for i = 1, 6 do
        local star =  transform:Find(string.format("new/rate/star_%d", i)):GetComponent("Image")
        table.insert(self.img_stars, star)
    end

    self.newStar = transform:Find("new/newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.img_rarity = transform:Find("new/rarity"):GetComponent("Image")
    self.img_hp = transform:Find("new/hpcover/cover"):GetComponent("Image")
    self.img_up = transform:Find("new/pwcover/cover"):GetComponent("Image")
    return self
end

function TowerTeamHeroItem:OnClick()
    if self.onclick ~= nil then
        self.onclick(self)
    end
end

function TowerTeamHeroItem:MakeSelected(b)
    self.go_select:SetActive(b)
end

function TowerTeamHeroItem:Refesh(thero)
    self.HInfo = thero

    if self.HInfo == nil then
        self.HInfo = nil
        self.go_info:SetActive(false)
        self.go_null:SetActive(true)
    else
        local hero = self.HInfo
        self:MakeSelected(false)

        local heroJo = UnitConfig.instance():getCfgWithId(hero.hid)

        self.go_info:SetActive(true)
        self.go_null:SetActive(false)

        self.lv.text = "LV-" .. hero.lv
        self.job.sprite = DD.Atlas["b" .. heroJo.job]
        self.img_element.sprite = DD.SkillAtlas["attr_" .. heroJo.element]
        local skin = ""
        if hero.skin > 0 then
            skin = "_" .. hero.skin
        end

        local ss = "s_" .. heroJo.sid .. skin
        self.head.sprite = DD.HeroAtlas[ss]

        if heroJo.rarity == 3 then
            self.img_rarity.sprite = DD.Atlas["rare1"]
        elseif heroJo.rarity == 4 then
            self.img_rarity.sprite = DD.Atlas["rare2"]
        elseif heroJo.rarity == 5 then
            self.img_rarity.sprite = DD.Atlas["rare3"]
        elseif heroJo.rarity == 6 then
            self.img_rarity.sprite = DD.Atlas["rare4"]
        end

        self.name.text= heroJo.name

        self.newStar:SetActive(false)
        self.oldStar:SetActive(true)


        for i = 1, hero.star2 do
            self.img_stars[i].sprite = DD.Atlas["star2"]
        end
        for i = hero.star2+ 1, 6 do
            self.img_stars[i].sprite = DD.Atlas["star1"]
        end

        self.img_hp.fillAmount = 1.0
        self.img_up.fillAmount = 0
    end
end

function TowerTeamHeroItem:SetHp(per)
    self.Hp_Per = per
    self.img_hp.fillAmount = per
    self.go_cantBattle:SetActive(per <= 0)
end

function TowerTeamHeroItem:SetUp(per)
    self.Up_Per = per
    self.img_up.fillAmount = per
end

return TowerTeamHeroItem

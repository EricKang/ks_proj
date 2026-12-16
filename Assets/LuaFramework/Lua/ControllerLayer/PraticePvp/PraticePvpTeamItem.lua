local PraticePvpTeamItem = {}

PraticePvpTeamItem.__index = PraticePvpTeamItem

local DressJoConfig = require "Config.DressConfig"
local UnitJoConfig = require "Config.UnitConfig"
local StarUpConfig = import("Config.StarUpConfig")

function PraticePvpTeamItem:New(Transform)
    local self = {}
    setmetatable(self, PraticePvpTeamItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject

    self.go_content = self.transform:Find("new").gameObject
    self.go_null = self.transform:Find("null").gameObject

    --角色
    self.hlv = self.transform:Find("new/Hero/content/down/nameBg/lv"):GetComponent("Text")
    self.hname = self.transform:Find("new/Hero/content/down/nameBg/name"):GetComponent("Text")
    self.hjob = self.transform:Find("new/Hero/content/job"):GetComponent("Image")
    self.img_element = self.transform:Find("new/Hero/content/element"):GetComponent("Image")
    self.oldStar = self.transform:Find("new/Hero/content/down/rate").gameObject
    self.img_stars = {}
    for i = 1, 6 do
        local is = self.transform:Find("new/Hero/content/down/rate/star_" .. i):GetComponent("Image")
        table.insert(self.img_stars, is)
    end

    self.newStar = self.transform:Find("new/Hero/content/down/newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.himg = self.transform:Find("new/Hero/content/mask/hero"):GetComponent("Image")
    self.hraritybg = self.transform:Find("new/Hero/content/raritybg"):GetComponent("Image")

    --礼装
    self.dlv = self.transform:Find("new/Dress/mask/new/lv"):GetComponent("Text")
    self.dname = self.transform:Find("new/Dress/mask/new/title"):GetComponent("Text")
    self.drarity = self.transform:Find("new/Dress/mask/new/rarity"):GetComponent("Image")
    self.dstars = {}
    for i = 1, 6 do
        local is = self.transform:Find("new/Dress/mask/new/rate/star_" .. i):GetComponent("Image")
        table.insert(self.dstars, is)
    end
    self.dimg = self.transform:Find("new/Dress/mask/new/mask/img"):GetComponent("Image")
    --礼装
    self.go_lizhuang = self.transform:Find("new/Dress/mask/new").gameObject

    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()

    return self
end

function PraticePvpTeamItem:SetEnemyTeam(info)
    self.go_content:SetActive(true)
    self.go_null:SetActive(false)

    --角色
    local hid = info.sid
    local hlv = info.lv
    local hstar = info.star
    local hstar2 = info.star2 or 1
    local hskin = info.skin
    if hskin == nil then
        hskin = 0
    end
    if hstar == nil then
        hstar = 1
    end

    self.HJO = self.UnitJoDic:getCfgWithId(hid)
    self.hname.text = self.HJO.name
    self.hlv.text = "LV-" .. hlv

    local skin = ""
    if hskin > 0 then
        skin = "_" .. hskin
    end
    local spID = "s_" .. self.HJO.sid .. skin
    self.himg.sprite = DD.HeroAtlas[spID]



    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, hstar2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = hstar2+ 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end


    self.hjob.sprite = DD.Atlas["b" .. self.HJO.job]
    self.img_element.sprite = DD.SkillAtlas["attr_" .. (self.HJO.element or 0)]
    --self.HJO.rarity;稀有度
    self.hraritybg.sprite = DD.SkillAtlas["crare" .. self.HJO.rarity]

    --礼装
    local did = info.dress

    if did == nil then
        self.go_lizhuang:SetActive(false)
    else
        self.go_lizhuang:SetActive(true)
        local dlv = info.dlv
        local dstar = info.dstar
        if dstar == nil then
            dstar = 1
        end

        self.DJO = self.DressJoDic:getDressById(did)
        self.Rarity = self.DJO.rarity
        self.dname.text = self.DJO.name
        self.dlv.text = "Lv " .. dlv
        self.drarity.sprite = DD.Atlas["rrare" .. (self.DJO.rarity - 2)]

        local spID = "" .. did .. "_min"
        self.dimg.sprite = DD.HeroAtlas[spID]

        for i = 1, 6 do
            self.dstars[i].sprite = DD.Atlas["star1"]
        end
        for i = 1, dstar do
            self.dstars[i].sprite = DD.Atlas["star2"]
        end
    end
end

function PraticePvpTeamItem:SetMyTeam(info)
    self.go_content:SetActive(true)
    self.go_null:SetActive(false)

    --角色
    local hid = info.hid
    local hlv = info.lv
    local hstar = info.star
    local hstar2 = info.star2 or 1
    local hskin = info.skin
    if hskin == nil then
        hskin = 0
    end
    if hstar == nil then
        hstar = 1
    end

    self.HJO = self.UnitJoDic:getCfgWithId(hid)
    self.hname.text = self.HJO.name
    self.hlv.text = "LV-" .. hlv

    local skin = ""
    if hskin > 0 then
        skin = "_" .. hskin
    end
    local spID = "s_" .. self.HJO.sid .. skin
    self.himg.sprite = DD.HeroAtlas[spID]

    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, hstar2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = hstar2+ 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end


    self.hjob.sprite = DD.Atlas["b" .. self.HJO.job]
    self.img_element.sprite = DD.SkillAtlas["attr_" .. self.HJO.element]
    --self.HJO.rarity;稀有度
    self.hraritybg.sprite = DD.SkillAtlas["crare" .. self.HJO.rarity]

    local teamId = GBIns.cur_team

    local ud_id = info["did" .. teamId]
    if ud_id == nil then
        self.go_lizhuang:SetActive(false)
    else
        self.go_lizhuang:SetActive(true)
        local dress = GBIns:getDressById(ud_id)
        --礼装
        local did = dress.did
        local dlv = dress.lv
        local dstar = dress.star
        if dstar == nil then
            dstar = 1
        end

        self.DJO = self.DressJoDic:getDressById(did)
        self.Rarity = self.DJO.rarity
        self.dname.text = self.DJO.name
        self.dlv.text = "Lv " .. dlv
        self.drarity.sprite = DD.Atlas["rrare" .. (self.DJO.rarity - 2)]

        local spID = "" .. did .. "_min"
        self.dimg.sprite = DD.HeroAtlas[spID]

        for i = 1, 6 do
            self.dstars[i].sprite = DD.Atlas["star1"]
        end
        for i = 1, dstar do
            self.dstars[i].sprite = DD.Atlas["star2"]
        end
    end
end

function PraticePvpTeamItem:SetNull()
    self.go_content:SetActive(false)
    self.go_null:SetActive(true)
end

return PraticePvpTeamItem

local PuppetTeamItem = {}

PuppetTeamItem.__index = PuppetTeamItem

local DressJoConfig = require "Config.DressConfig"
local UnitJoConfig = require "Config.UnitConfig"
local StarUpConfig = import("Config.StarUpConfig")

function PuppetTeamItem:New(Transform, changeHero, changeDress, idx, onHeroDragStart, onHeroDraging, onHeroDragEnd, onDressDragStart, onDressDraging, onDressDragEnd)
    local self = {}
    setmetatable(self, PuppetTeamItem)

    self.transform = Transform
    self.gameObject = Transform.gameObject

    self.onHeroDragStart = onHeroDragStart
    self.onHeroDraging = onHeroDraging
    self.onHeroDragEnd = onHeroDragEnd

    self.onDressDragStart = onDressDragStart
    self.onDressDraging = onDressDraging
    self.onDressDragEnd = onDressDragEnd

    self.idx = idx
    self.go_content = self.transform:Find("new").gameObject
    self.go_null = self.transform:Find("null").gameObject

    self.heroNode = self.transform:Find("new/Hero/content").gameObject
    self.dressNode = self.transform:Find("new/Dress/mask/new").gameObject
    local hCanvas = self.heroNode:GetComponent("Canvas")
    if hCanvas then
        self.heroOrder = hCanvas.sortingOrder
    end
    local dCanvas = self.dressNode:GetComponent("Canvas")
    if dCanvas then
        self.dressOrder = dCanvas.sortingOrder
    end

    local nullSelect = self.transform:Find("null/select")
    if nullSelect then
        self.nullSelect = nullSelect.gameObject
    end
    local heroSelect = self.transform:Find("new/Hero/select")
    if heroSelect then
        self.heroSelect = heroSelect.gameObject
    end
    local dressSelect = self.transform:Find("new/Dress/select")
    if dressSelect then
        self.dressSelect = dressSelect.gameObject
    end

    self.orgHeroPos = self.heroNode.transform.position
    self.orgDressPos = self.dressNode.transform.position

    --角色
    self.hlv = self.transform:Find("new/Hero/content/down/nameBg/lv"):GetComponent("Text")
    self.hname = self.transform:Find("new/Hero/content/down/nameBg/name"):GetComponent("Text")
    self.hjob = self.transform:Find("new/Hero/content/job"):GetComponent("Image")
    self.elementImg = self.transform:Find("new/Hero/content/element"):GetComponent("Image")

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

    local heroBtn = self.transform:Find("new/Hero"):GetComponent("JButton")
    local dressBtn = self.transform:Find("new/Dress"):GetComponent("JButton")
    local nullBtn = self.transform:Find("null"):GetComponent("JButton")

    if heroBtn then
        self.isMe = true
        heroBtn:SetOnClickLuaCallback(
            function()
                if changeHero then
                    changeHero(self)
                end
            end
        )

        heroBtn:SetOnDragStartLuaCallback(
            function()
                if onHeroDragStart ~= nil then
                    onHeroDragStart(self)
                end
            end
        )

        heroBtn:SetOnDragingLuaCallback(
            function()
                if onHeroDraging ~= nil then
                    onHeroDraging(self)
                end
            end
        )

        heroBtn:SeOnTouchUpActionLuaCallback(
            function()
                if onHeroDragEnd ~= nil then
                    onHeroDragEnd(self)
                end
            end
        )
    end

    if dressBtn then
        dressBtn:SetOnClickLuaCallback(
            function()
                if changeDress then
                    changeDress(self)
                end
            end
        )

        dressBtn:SetOnDragStartLuaCallback(
            function()
                if self.dressId and onDressDragStart ~= nil then
                    onDressDragStart(self)
                end
            end
        )

        dressBtn:SetOnDragingLuaCallback(
            function()
                if self.dressId and onDressDraging ~= nil then
                    onDressDraging(self)
                end
            end
        )

        dressBtn:SetOnDragEndLuaCallback(
            function()
                if self.dressId and onDressDragEnd ~= nil then
                    onDressDragEnd(self)
                end
            end
        )
    end

    if nullBtn then
        nullBtn:SetOnClickLuaCallback(
            function()
                if changeHero then
                    changeHero(self)
                end
            end
        )
    end

    self:makeSelect(nil)
    return self
end

function PuppetTeamItem:SetHero(info)
    if info == nil then
        self:SetNull()
        return
    end
    self.go_content:SetActive(true)
    self.go_null:SetActive(false)

    --角色
    self.info = info
    self.hid = info.sid
    local hid = info.sid
    local hlv = info.lv
    local hstar = info.star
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

    -- for k, v in pairs(self.starItems) do
    --     v:SetActive(false)
    -- end

    -- local cfg = StarUpConfig.instance():getCfgById(hstar)
    -- local subStarCount = StarUpConfig.instance():getStarSubCount(cfg.star)
    -- local subStar = cfg.sub_star
    -- for i = 1, subStarCount do
    --     local go = self.starItems[i]
    --     go:SetActive(true)
    --     local img = go.transform:Find("img"):GetComponent("Image")
    --     if i <= subStar then
    --         img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_1"]
    --     else
    --         img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_0"]
    --     end
    --     img:SetNativeSize()
    -- end

    for i = 1, hstar do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = hstar + 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end

    self.hjob.sprite = DD.Atlas["b" .. self.HJO.job]
    self.elementImg.sprite = DD.SkillAtlas["attr_" .. self.HJO.element]

    --self.HJO.rarity;稀有度
    self.hraritybg.sprite = DD.SkillAtlas["crare" .. self.HJO.rarity]

    self:SetDress(info)
end

function PuppetTeamItem:SetDress(info)
    if info == nil then
        self.dressId = nil
        self.go_lizhuang:SetActive(false)
        return
    end

    self.dressId = info.dressId
    local did = info.dress
    if did == nil or did == 0 then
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
        self.dlv.text = "Lv " .. (dlv or 1)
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

function PuppetTeamItem:SetNull()
    self.dressId = nil
    self.hid = nil
    self.info = nil
    self.go_content:SetActive(false)
    self.go_null:SetActive(true)
end

function PuppetTeamItem:makeSelect(type)
    if self.isMe then
        self.nullSelect:SetActive(false)
        self.heroSelect:SetActive(false)
        self.dressSelect:SetActive(false)
        if type ~= nil then
            if self.info == nil then
                self.nullSelect:SetActive(true)
            else
                if type == 1 then
                    self.heroSelect:SetActive(true)
                else
                    self.dressSelect:SetActive(true)
                end
            end
        end
    end
end

return PuppetTeamItem

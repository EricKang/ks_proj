local AsyncUI = require("Utils.AsyncUI")
local HeroAndDressItem = {}

HeroAndDressItem.__index = HeroAndDressItem
local DressConfig = require "Config.DressConfig"
local UnitConfig = import("Config.UnitConfig")
local StarUpConfig = import("Config.StarUpConfig")
local DressInfoBox = import("ControllerLayer.TwoStageBox.DressInfoBox")

function HeroAndDressItem:New(tr, func)
    local self = {}
    setmetatable(self, HeroAndDressItem)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.func = func

    local content = self.transform:Find("content")

    self.heroNode = content:Find("heroNode").gameObject
    self.dressNode = content:Find("dressNode").gameObject

    --common
    self.img = content:Find("img"):GetComponent("Image")
    self.lv = content:Find("lvBg/lv"):GetComponent("Text")
    self.rarity = content:Find("rarity"):GetComponent("Image")
    self.inTeam = content:Find("team").gameObject
    --hero
    self.heroName = content:Find("heroNode/name"):GetComponent("Text")
    self.heroStarItems = {}
    for i = 1, 4 do
        table.insert(self.heroStarItems, content:Find("heroNode/newStar/starItem" .. i).gameObject)
    end
    self.newStar = content:Find("heroNode/newStar").gameObject
    self.oldStar = content:Find("heroNode/star").gameObject
    self.img_stars = {}
    for i = 1, 6 do
        local is = content:Find("heroNode/star/star_" .. i):GetComponent("Image")
        table.insert(self.img_stars, is)
    end
    self.jobImg = content:Find("heroNode/job"):GetComponent("Image")
    self.elementImg = content:Find("heroNode/element"):GetComponent("Image")
    --dress
    self.dressName = content:Find("dressNode/name"):GetComponent("Text")
    self.dressStarImgs = {}
    for i = 1, 6 do
        table.insert(self.dressStarImgs, content:Find("dressNode/star/star_" .. i):GetComponent("Image"))
    end

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onClick))
    self.transform:GetComponent("JButton"):SetOnLongPressDownLuaCallback(handler(self, self.onLongPress))

    return self
end

function HeroAndDressItem:refreshMe(data, inTeam)
    self.data = data
    self.inTeam:SetActive(inTeam ~= nil)

    if data.hid ~= nil then
        self.heroNode:SetActive(true)
        self.dressNode:SetActive(false)
        local heroId = data.hid
        local unitJo = UnitConfig.instance():getHeroCfgById(heroId)

        self.heroName.text = unitJo.name
        self.lv.text = "Lv." .. data.lv

        self.rarity.sprite = DD.Atlas["rrare" .. (unitJo.rarity - 2)]

        local skin = ""
        if data.skin ~= nil and data.skin > 0 then
            skin = "_" .. data.skin
        end

        local spID = "s_" .. heroId .. skin
        self.img.sprite = DD.HeroAtlas[spID]

        self.newStar:SetActive(false)
        self.oldStar:SetActive(true)

        local hstar2 = data.star2

        for i = 1, hstar2 do
            self.img_stars[i].sprite = DD.Atlas["star2"]
        end
        for i = hstar2 + 1, 6 do
            self.img_stars[i].sprite = DD.Atlas["star1"]
        end

        -- for k, v in pairs(self.heroStarItems) do
        --     v:SetActive(false)
        -- end

        -- local cfg = StarUpConfig.instance():getCfgById(data.star2)
        -- local subStarCount = StarUpConfig.instance():getStarSubCount(cfg.star)
        -- local subStar = cfg.sub_star
        -- for i = 1, subStarCount do
        --     local go = self.heroStarItems[i]
        --     go:SetActive(true)
        --     local img = go.transform:Find("img"):GetComponent("Image")
        --     if i <= subStar then
        --         img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_1"]
        --     else
        --         img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_0"]
        --     end
        --     img:SetNativeSize()
        -- end

        self.jobImg.sprite = DD.Atlas["b" .. unitJo.job]
        self.elementImg.sprite = DD.SkillAtlas["attr_".. unitJo.element];
    else
        self.heroNode:SetActive(false)
        self.dressNode:SetActive(true)
        local dressJo = DressConfig.instance():getDressById(data.did)

        self.dressName.text = dressJo.name
        self.lv.text = "Lv-" .. data.lv
        self.rarity.sprite = DD.Atlas["rrare" .. (dressJo.rarity - 2)]
        local spID = data.did .. "_min"
        self.img.sprite = DD.HeroAtlas[spID]

        for i = 1, data.star do
            self.dressStarImgs[i].sprite = DD.Atlas["star2"]
        end

        for i = data.star + 1, 6 do
            self.dressStarImgs[i].sprite = DD.Atlas["star1"]
        end
    end
end

function HeroAndDressItem:onClick()
    if self.func ~= nil then
        self.func(self.data)
    end
end

function HeroAndDressItem:onLongPress( )
    return AsyncUI.run(function()
    local dress = GBIns:getDressById(self.data.id)
    if dress then
        local pp = AsyncUI.new(DressInfoBox)
        pp:refreshMe(dress)
    end

    end)
end

return HeroAndDressItem

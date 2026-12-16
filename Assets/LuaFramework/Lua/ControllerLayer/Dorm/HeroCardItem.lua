local HeroCardItem = {}

HeroCardItem.__index = HeroCardItem

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"
local UnitConfig = import("Config.UnitConfig")
local StarUpConfig = import("Config.StarUpConfig")

function HeroCardItem:Init()
    self.lv = Util.FindChild(self.transform, "lv"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform, "name"):GetComponent("Text")
    self.HeroImg = Util.FindChild(self.transform, "hero"):GetComponent("Image")
    self.Rarity = Util.FindChild(self.transform, "Rarity"):GetComponent("Image")
    self.Heart= self.transform:Find("heart/tt"):GetComponent("Text")
    self.select = Util.FindChild(self.transform, "select").gameObject
    self.select:SetActive(false)

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self:OnClick()
            end
        )
    end

    self.Starts = {}
    self.oldStar = self.transform:Find("stars").gameObject
    for i = 1, 6 do
        table.insert(self.Starts, Util.FindChild(self.transform, "star" .. i):GetComponent("Image"))
    end

    self.newStar = self.transform:Find("newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end
end

function HeroCardItem:SetItem(Transform, _Hero, onClick, onLongPress)
    local self = {}
    setmetatable(self, HeroCardItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.transform.pivot = Vector2(0.5, 0.5)
    self.transform.localScale = Vector3.one

    self.onClick = onClick
    self.onLongPress = onLongPress
    self.Hero = _Hero
    self.HeroId = _Hero.hid

    self:Init()

    local heroJo = UnitConfig.instance():getCfgWithId(self.HeroId)
    if heroJo == nil then
        return
    end

    self.Name.text = heroJo.name
    self.lv.text = "LEVEL " .. _Hero.lv
    if _Hero.lv < 10 then
        self.lv.text = "LEVEL 0" .. _Hero.lv
    else
        self.lv.text = "LEVEL " .. _Hero.lv
    end
    
    self.Heart.text = _Hero.love_lv

    local spID = heroJo.sid

    self.HeroImg.sprite = LG.AssetMgr.LoadAbSprite("herolist_mid_" .. spID, "mid_" .. spID, "HeroList")



    self.Rarity.sprite = DD.Atlas:get_Item("rare" .. (heroJo.rarity - 2))

    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, _Hero.star2 do
        self.Starts[i].sprite = DD.Atlas["star2"]
    end
    for i = _Hero.star2+ 1, 6 do
        self.Starts[i].sprite = DD.Atlas["star1"]
    end


    return self
end

function HeroCardItem:OnClick()
    self.onClick(self)
end

function HeroCardItem:onLongPressClick()
    self.onLongPress(self)
end

function HeroCardItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

return HeroCardItem

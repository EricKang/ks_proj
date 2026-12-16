local GachaCardItem = {}

GachaCardItem.__index = GachaCardItem

local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local ItemDic = require "Config.ItemDic"

function GachaCardItem:Init()
    self.colors = {}
    self.colors[3] = Color(161 / 255, 164 / 255, 195 / 255, 1)
    self.colors[4] = Color(87 / 255, 151 / 255, 1, 1)
    self.colors[5] = Color(167 / 255, 105 / 255, 1, 1)
    self.colors[6] = Color(1, 231 / 255, 96 / 255, 1)

    self.tr_eff1 = Util.FindChild(self.transform, "GachaCardItem_1")
    self.tr_eff1.gameObject:SetActive(false)

    self.tr_eff2 = Util.FindChild(self.transform, "GachaCardItem_2")
    self.tr_eff2.gameObject:SetActive(false)

    self.go_new = Util.FindChild(self.transform, "new").gameObject
    self.go_new:SetActive(false)

    self.go_suipian = Util.FindChild(self.transform, "suipian").gameObject
    self.go_suipian:SetActive(false)

    self.img_suipian = Util.FindChild(self.go_suipian.transform, "img"):GetComponent("Image")
    self.tex_suipian = Util.FindChild(self.go_suipian.transform, "num"):GetComponent("Text")

    self.go_hero = Util.FindChild(self.transform, "Hero").gameObject
    self.go_lizhuang = Util.FindChild(self.transform, "Dress").gameObject
    self.go_frag = Util.FindChild(self.transform, "Frag").gameObject

    self.img_hero = Util.FindChild(self.transform, "lihui"):GetComponent("Image")
    self.img_lizhuang = Util.FindChild(self.transform, "lizhuang"):GetComponent("Image")
    self.img_icon = self.go_frag.transform:Find("icon"):GetComponent("Image")
    self.fragNum = self.go_frag.transform:Find("num"):GetComponent("Text")

    self.rect_rare = Util.FindChild(self.transform, "rare"):GetComponent("RectTransform")

    self.rare_line = Util.FindChild(self.rect_rare.transform, "l"):GetComponent("Image")
    self.rare_bg1 = Util.FindChild(self.rect_rare.transform, "bg1"):GetComponent("Image")
    self.rare_bg2 = Util.FindChild(self.rect_rare.transform, "bg2"):GetComponent("Image")
    self.rare_t1 = Util.FindChild(self.rect_rare.transform, "t1"):GetComponent("Image")
    self.rare_t = Util.FindChild(self.rect_rare.transform, "t"):GetComponent("Image")

    self.text_txt = Util.FindChild(self.transform, "name"):GetComponent("Text")
    self.img_hero_bg1 = Util.FindChild(self.go_hero.transform, "b1"):GetComponent("Image")
    self.img_hero_bg2 = Util.FindChild(self.go_hero.transform, "b2"):GetComponent("Image")

    self.img_dress_bg1 = Util.FindChild(self.go_lizhuang.transform, "b2"):GetComponent("Image")

    self.img_frag_bg1 = Util.FindChild(self.go_frag.transform, "b1"):GetComponent("Image")
    self.img_frag_bg2 = Util.FindChild(self.go_frag.transform, "b2"):GetComponent("Image")

    self.img_1 = Util.FindChild(self.transform, "h1"):GetComponent("Image")
    self.img_rect_1 = self.img_1:GetComponent("RectTransform")

    -- self.transform:GetComponent("JButton"):SetOnLongPressDownLuaCallback(function ()
    --     self:OnLongPressUpgrade()
    -- end);

    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()
    self.ItemJoDic = ItemDic.instance()
end

function GachaCardItem:SetItem(Transform, _ID, onClick)
    local self = {}
    setmetatable(self, GachaCardItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick
    self.ID = tonumber(_ID) or 0

    self:Init()

    if self.ID == 0 then
        return self
    end

    self.Gr = _ID

    local Rarity = 3

    self.tr_eff1.gameObject:SetActive(false)
    self.tr_eff2.gameObject:SetActive(false)

    self.go_new:SetActive(false)
    self.go_suipian:SetActive(false)
    self.go_frag:SetActive(false)
    self.go_hero:SetActive(false)
    self.go_lizhuang:SetActive(false)

    if self.Gr > 20000 then
        self.rect_rare.anchoredPosition = Vector2(-46.1, -64.4)
        self.img_rect_1.sizeDelta = Vector2(190, 35)

        self.isLizhuang = true

        self.DressID = self.Gr

        self.go_lizhuang:SetActive(true)
        local dress = GBIns:getDressById(self.Gr)
        local dJo = self.DressJoDic:getDressById(dress.did)
        self.text_txt.text = dJo.name
        self.Rarity = dJo.rarity

        self.img_dress_bg1.sprite = DD.Atlas["gc_dbg" .. self.Rarity]

        if self.Rarity == 5 then
            self.tr_eff2.gameObject:SetActive(true)
        elseif self.Rarity == 6 then
            self.tr_eff1.gameObject:SetActive(true)
        end

        local spID = dJo.id .. "_min"
        self.img_lizhuang.sprite = DD.HeroAtlas[spID]
    else
        local hJo = nil
        local isHero = false
        if self.Gr > 10000 and self.Gr < 20000 then
            self.HeroID = self.Gr
            hJo = self.UnitJoDic:getCfgWithId(self.Gr)
            self.text_txt.text = hJo.name
            self.go_new:SetActive(true)
            self.go_hero:SetActive(true)
            isHero = true
        else
            local itJo = self.ItemJoDic:getItemCfgWithId(self.Gr)

            if itJo.type == 5 then
                self.go_frag:SetActive(true)

                isHero = false
                local fragId = itJo.Inners[1].id
                local count = itJo.Inners[1].count
                itJo = self.ItemJoDic:getItemCfgWithId(fragId)
                hJo = self.UnitJoDic:getCfgWithId(itJo.value)
                -- self.text_txt.text = GetUITransTex(10492)
                self.text_txt.text = itJo.name .. "X " .. count
                self.fragNum.text = "X " .. count
                self.img_icon.sprite = DD.SkillAtlas[itJo.icon]
            else
                isHero = true
                hJo = self.UnitJoDic:getCfgWithId(itJo.value)
                self.go_hero:SetActive(true)
                self.go_suipian:SetActive(true)

                if DD.SkillAtlas[itJo.icon] then
                    self.img_suipian.sprite = DD.SkillAtlas[itJo.icon]

                    local its = itJo.Sale[1]
                    local itNum = its.count * hJo.Resolve[1].count
                    self.tex_suipian.text = "X" .. itNum
                end
                self.text_txt.text = hJo.name
                -- self.text_txt.text = GetUITransTex(10058)

                self.go_lizhuang:SetActive(false)
                self.go_frag:SetActive(false)
            end

            self.HeroID = hJo.id
        end

        self.rect_rare.anchoredPosition = Vector2(-49.9, -64.4)
        self.img_rect_1.sizeDelta = Vector2(180, 32)

        self.isLizhuang = false

        self.Rarity = hJo.rarity
        if isHero then
            self.img_hero_bg1.sprite = DD.Atlas["gc_hbg" .. self.Rarity]
            self.img_hero_bg2.sprite = DD.Atlas["gc_hhbg" .. self.Rarity]
            local spID = "s_" .. hJo.sid
            self.img_hero.sprite = DD.HeroAtlas[spID]
        else
            self.img_frag_bg1.sprite = DD.Atlas["gc_hbg" .. self.Rarity]
            self.img_frag_bg2.sprite = DD.Atlas["gc_hhbg" .. self.Rarity]
        end

        if self.Rarity == 5 then
            self.tr_eff2.gameObject:SetActive(true)
        elseif self.Rarity == 6 then
            self.tr_eff1.gameObject:SetActive(true)
        end
    end

    self.img_1.color = self.colors[self.Rarity]

    self.rare_line.sprite = DD.Atlas["rare_line" .. self.Rarity]
    self.rare_bg1.sprite = DD.Atlas["rare_bg" .. self.Rarity]
    self.rare_bg2.sprite = DD.Atlas["rare_bgs" .. self.Rarity]
    self.rare_t.sprite = DD.Atlas["rare_t" .. self.Rarity]
    self.rare_t1.sprite = DD.Atlas["rare_tt" .. self.Rarity]

    self.gameObject:SetActive(true)

    return self
end

function GachaCardItem:OnLongPressUpgrade()
    self.onClick(self)
    --logError("OnLongPressUpgrade")
end

return GachaCardItem

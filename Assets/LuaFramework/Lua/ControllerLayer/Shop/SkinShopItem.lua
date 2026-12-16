local SkinShopItem = {}

SkinShopItem.__index = SkinShopItem

local ItemDic = require "Config.ItemDic"
local SimpleItem = import ("..Bag.SimpleItem");
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")
local SkinConfig = import("Config.SkinConfig")
local UnitConfig = import("Config.UnitConfig")

function SkinShopItem:SetItem(transform, data) 
    local self = {};    
    setmetatable(self, SkinShopItem);

    self.transform = transform
    self.gameObject = transform.gameObject

    self:Init()

    self:refreshMe(data)

    return self;
end

function SkinShopItem:Init()
    self.hotGo = self.transform:Find("hot").gameObject
    self.skinName = self.transform:Find("skinName"):GetComponent("Text")
    self.roleName = self.transform:Find("roleName"):GetComponent("Text")
    self.onSaleGo = self.transform:Find("onSale").gameObject
    self.saleNum = self.onSaleGo.transform:Find("num"):GetComponent("Text")
    self.price = Util.FindChild(self.transform ,"price"):GetComponent("Text")
    self.priceIcon = Util.FindChild(self.transform ,"priceicon"):GetComponent("Image")
    self.clear = Util.FindChild(self.transform, "clear").gameObject
    self.clearTxt = self.clear.transform:Find("title"):GetComponent("Text")
    self.skinImg = self.transform:Find("mask/char"):GetComponent("Image")
    self.rarityImg = self.transform:Find("rarity"):GetComponent("Image")

    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.clickMe))
end

function SkinShopItem:refreshMe(data)
    self.data = data
    self.cid = data.stock_id;

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)

    local items = cfg.Items
    local skinItem = items[1]
    local skinCfg = SkinConfig.instance():getCfgByItemId(skinItem.id)
    if skinCfg ~= nil then
        self.heroId = skinCfg.hero_id
        self.skinId = skinCfg.id
        self.skinName.text = skinCfg.name
        local unitCfg = UnitConfig.instance():getCfgWithId(self.heroId)
        self.roleName.text = unitCfg.name
        local skin = ""
        if self.skinId > 1 then
            skin = "_" .. self.skinId
        end
        local sprite = LG.AssetMgr.LoadAbSprite("herolist_mid_" .. self.heroId .. skin, "mid_" .. self.heroId .. skin,"HeroList");
        self.skinImg.sprite = sprite
        self.rarityImg.sprite = DD.Atlas["rrare" .. (unitCfg.rarity - 2)];
        self.rarityImg:SetNativeSize()
    end

    if tonumber(skinCfg.id) == 1005 or (tonumber(skinCfg.id) == 1015 and isCnChannel()) then
        self.price.text = ""
        self.priceIcon.gameObject:SetActive(false);
    else
        if cfg.cost_pay ~= nil then
            self.priceIcon.gameObject:SetActive(false);
            self.price.text = CASHTAG .. cfg.cost_pay;
            -- self.ItemPrice = cfg.cost_pay;
        else
            self.priceIcon.gameObject:SetActive(true);
            local IJO = ItemDic.instance():getItemCfgWithId(cfg.Costs[1].id);
            self.priceIcon.sprite = DD.SkillAtlas[IJO.icon]
            self.price.text = cfg.Costs[1].count;
            -- self.ItemPriceID = cfg.Costs[1].id;
            -- self.ItemPrice = cfg.Costs[1].count;
        end
    end

    local itemCount = GBIns:getItemCountById(skinItem.id)
    if itemCount == 0 then
        --浅野皮肤特判
        if cfg.is_special==1 then
            self.clear:SetActive(true)
            self.clearTxt.text = skinCfg.source_desc
        else
            self.clear:SetActive(false)
        end
    else
        self.clear:SetActive(true)
        self.clearTxt.text = GetUITransTex(10026)
    end

    self.hotGo:SetActive(false)
    self.onSaleGo:SetActive(false)
end

function SkinShopItem:setOnClick(func)
    self.onClick = func
end

function SkinShopItem:clickMe()
    if self.onClick then
        self.onClick(self)
    end
end

return SkinShopItem
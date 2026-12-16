local BestSkinShopItem = {}

BestSkinShopItem.__index = BestSkinShopItem

local ItemDic = require "Config.ItemDic"
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")
local SkinConfig = import("Config.SkinConfig")
local UnitConfig = import("Config.UnitConfig")

function BestSkinShopItem:SetItem(transform, data) 
    local self = {};    
    setmetatable(self, BestSkinShopItem);

    self.transform = transform
    self.gameObject = transform.gameObject

    self.CanBuy=true;
    self:Init()

    self:refreshMe(data)

    return self;
end

function BestSkinShopItem:Init()
    
    self.skinName = self.transform:Find("content/name"):GetComponent("Text");
    self.skinImage = self.transform:Find("content/img"):GetComponent("Image");

    self.go_select = self.transform:Find("content/select").gameObject;
    self.go_select:SetActive(false);

    self.clear = self.transform:Find("content/clear").gameObject;
    self.clearTxt = self.transform:Find("content/clear/tt"):GetComponent("Text");

    self.time= self.transform:Find("content/times"):GetComponent("Text");
    self.time_rect = self.transform:Find("content/cover"):GetComponent("RectTransform");

    self.roleNameTxt = self.transform:Find("content/roleNameBg/roleName"):GetComponent("Text")
    
    self.go_sale= self.transform:Find("content/sale").gameObject;
    self.go_sale:SetActive(false);
    self.go_saleT= self.transform:Find("content/sale/tt"):GetComponent("Text");

    self.tr_content = self.transform:Find("content");

    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.clickMe))
end

function BestSkinShopItem:ShowTime(time)

    if time~= nil then
        self.time.text=time;
        self.time_rect.sizeDelta = Vector2(167 ,43);
    else
        self.time.text="";
        self.time_rect.sizeDelta = Vector2(167 ,23);
    end
end

function BestSkinShopItem:refreshMe(data)
    self.data = data
    self.cid = data.stock_id;

    self.go_sale:SetActive(false);
    

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
    self.Cfg=cfg


    local items = cfg.Items
    local skinItem = items[1]
    local skinCfg = SkinConfig.instance():getCfgByItemId(skinItem.id)
    if skinCfg ~= nil then
        self.heroId = skinCfg.hero_id
        self.skinId = skinCfg.id
        self.skinName.text = skinCfg.name
        local unitCfg = UnitConfig.instance():getCfgWithId(self.heroId)
        --self.roleName.text = unitCfg.name
        local skin = ""
        if self.skinId > 1 then
            skin = "_" .. self.skinId
        end
        local sprite = LG.AssetMgr.LoadAbSprite("herolist_mid_" .. self.heroId .. skin, "mid_" .. self.heroId .. skin,"HeroList");
        self.skinImage.sprite = sprite
        self.roleNameTxt.text = unitCfg.name
    end

    --限时信息（暂无）
    local opentime=nil;
    self.isClosed=false;
    if self.Cfg.open~= nil and self.Cfg.close~= nil then
        local openT=dateToTimeStamp(self.Cfg.open) - GBIns.timeZoneD
        local endT=dateToTimeStamp(self.Cfg.close) - GBIns.timeZoneD
        local nowT=GBIns:GetServerTime();
        if nowT>=openT and nowT<=endT then
            local left=endT-nowT;
            opentime=getTimeCommonStr2(left)
        else
            self.isClosed=true;
            self.gameObject:SetActive(false);
        end
    else
        self.gameObject:SetActive(true);
    end
    self:ShowTime(opentime);


    --打折
    self.discount=data.discount;
    if self.discount== nil or self.discount== 0 then
        self.discount=100;
    else
        local starTime=cfg.discount_start;
        local endTime=cfg.discount_end;
        local serverTime=GBIns:GetServerTime();
        if starTime==nil or endTime==nil or  starTime=="" or endTime=="" or   (serverTime>=starTime and serverTime<=endTime) then
            self.go_sale:SetActive(true);
            self.go_saleT.text=""..(10*(10-self.discount/10)).."%".."\n".."OFF";
        end
    end

    local itemCount = GBIns:getItemCountById(skinItem.id)
    if itemCount == 0 then
        --浅野皮肤特判
        if cfg.is_special==1 then
            self.CanBuy=false;
            self:ShowTime();--已购买隐藏
            self.clear:SetActive(true)
            self.clearTxt.text = skinCfg.source_desc
        else
            self.CanBuy=true;
            self.clear:SetActive(false)
        end
    else
        self.CanBuy=false;
        self:ShowTime();--已购买隐藏
        self.clear:SetActive(true)
        self.clearTxt.text = GetUITransTex(10026)
    end

    self:MakeSelect(false)


end

function BestSkinShopItem:MakeSelect(bool)
    self.go_select:SetActive(bool)
    if bool then
        self.tr_content.localScale=Vector3(1,1,1);
    else
        self.tr_content.localScale=Vector3(0.9,0.9,1);
    end
end

function BestSkinShopItem:setOnClick(func)
    self.onClick = func
end

function BestSkinShopItem:clickMe()
    if self.onClick then
        self.onClick(self)
    end
end

return BestSkinShopItem
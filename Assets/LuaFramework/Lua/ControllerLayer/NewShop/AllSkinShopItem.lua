local AllSkinShopItem = {}

AllSkinShopItem.__index = AllSkinShopItem

local ItemDic = require "Config.ItemDic"
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")
local SkinConfig = import("Config.SkinConfig")
local UnitConfig = import("Config.UnitConfig")

function AllSkinShopItem:SetItem(transform, data) 
    local self = {};    
    setmetatable(self, AllSkinShopItem);

    self.transform = transform
    self.gameObject = transform.gameObject

    self.CanBuy=true;
    self:Init()

    self:refreshMe(data)

    return self;
end

function AllSkinShopItem:Init()
    
    self.skinName = self.transform:Find("name"):GetComponent("Text");
    self.skinImage = self.transform:Find("mask/img"):GetComponent("Image");

    self.Price = self.transform:Find("price"):GetComponent("Text");
    self.Priceicon = self.transform:Find("icon"):GetComponent("Image");

    self.time= self.transform:Find("times"):GetComponent("Text");
    self.timeBg= self.transform:Find("timeBg").gameObject;

    self.clear = self.transform:Find("clear").gameObject;
    self.clearTxt = self.transform:Find("clear/tt"):GetComponent("Text");

    self.go_sale= self.transform:Find("sale").gameObject;
    self.go_sale:SetActive(false);
    self.go_saleT= self.transform:Find("sale/tt"):GetComponent("Text");

    self.tr_content = self.transform:Find("content");

    self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.clickMe))
end

function AllSkinShopItem:ShowTime(time)

    if time~= nil then
        self.timeBg:SetActive(true);
        self.time.text=time;
    else
        self.timeBg:SetActive(false);
        self.time.text="";
    end
end

function AllSkinShopItem:refreshMe(data)

    if data==nil then
        do return end
    end

    self.go_sale:SetActive(false);

    self.data = data
    self.cid = data.stock_id;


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

        self.SkinName=skinCfg.name;
        self.SkinInfo=skinCfg.skin_desc;
        self.CharName=unitCfg.name;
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



    if cfg.cost_pay ~= nil then

        local price= cfg.cost_pay;
        price= math.floor(price*self.discount/100);


        self.Priceicon.gameObject:SetActive(false)
        self.Price.text = CASHTAG .. price
    else
        local costItem = cfg.Costs[1]
        if costItem == nil then
            self.Priceicon.sprite = nil
            self.Price.text = "???"
        else
            local IJO = ItemDic.instance():getItemCfgWithId(costItem.id)
            if IJO then
                self.Priceicon.sprite = DD.SkillAtlas[IJO.icon]
            end

            local price= costItem.count;
            price= math.floor(price*self.discount/100);

            self.Price.text = price
        end
    end

    self.skinItemId=skinItem.id;
    local itemCount = GBIns:getItemCountById(skinItem.id)
    if itemCount == 0 then
        --浅野 唐律皮肤特判
        if cfg.is_special==1 then
            self.CanBuy=false;
            self.clear:SetActive(true)
            self.clearTxt.text = skinCfg.source_desc
        else
            self.CanBuy=true;
            self.clear:SetActive(false)
        end
    else
        self.CanBuy=false;
        self.clear:SetActive(true)
        self.clearTxt.text = GetUITransTex(10026)
    end


end


function AllSkinShopItem:setOnClick(func)
    self.onClick = func
end

function AllSkinShopItem:clickMe()
    if self.onClick then
        self.onClick(self)
    end
end

return AllSkinShopItem
local AllSkinShop = {
}

AllSkinShop.__index = AllSkinShop;

local SkinConfig = import("Config.SkinConfig")
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"

local PurchaseConfig = import("Config.PurchaseConfig")
local SkinConfig = import("Config.SkinConfig")
local AllSkinShopItem = import(".AllSkinShopItem")

local EventDispatcher = require("Common.EventDispatcher")

function AllSkinShop:New(go,onExit)
    local self = {}; 
    setmetatable(self, AllSkinShop); 
    self.transform =  go.transform;
    self.gameObject = go;



    self.SCView = self.transform:Find("All/List"):GetComponent("SuperScrollViewController");
    self.skinItem = self.transform:Find("All/List/Mask/List/SkinItem").gameObject
    self.skinItem:SetActive(false)
    self.SCView:NewScroll(self.skinItem, 0, function(Tr_item, _ItemId)
        self:onRefreshSkinItem(Tr_item, _ItemId + 1)
    end)
    self.showList = {}
    self.skinItems = {}

    --进入全推荐皮肤
    self.transform:Find("All/NewBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onExit();
            self:Show(false)
        end
    )

    --全部的弹框
    self.go_all=self.transform:Find("All").gameObject
    self.go_all:SetActive(true);


    --购买弹框
    self.go_pop=self.transform:Find("Pop").gameObject
    self.go_pop:SetActive(false);


    --可以购买
    self.go_canBuy=self.transform:Find("Pop/canBuy").gameObject;

    self.priceIcon=self.transform:Find("Pop/canBuy/icon"):GetComponent("Image");
    self.price=self.transform:Find("Pop/canBuy/price"):GetComponent("Text");
    --购买按钮
    self.transform:Find("Pop/canBuy/btnBuy"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnBuyClick))
    self.go_buyCover=self.transform:Find("Pop/canBuy/btnBuy/cover").gameObject;

    --已购买按钮
    self.go_cantBuy=self.transform:Find("Pop/cantBuy").gameObject;
    self.cant_tex=self.transform:Find("Pop/cantBuy/text"):GetComponent("Text");

    --剩余天数
    self.go_left=self.transform:Find("Pop/left").gameObject;
    self.leftDay=self.transform:Find("Pop/left/day"):GetComponent("Text");
    self.go_left:SetActive(false);

    --弹出的皮肤Icon
    self.showItem=AllSkinShopItem:SetItem(self.transform:Find("Pop/SkinItem"),nil);


    --角色名相关
    self.charName=self.transform:Find("Pop/charName"):GetComponent("Text");
    self.skinName=self.transform:Find("Pop/name"):GetComponent("Text");
    self.skinInfo=self.transform:Find("Pop/info"):GetComponent("Text");

    --返回
    local backBtn =
    self.transform:Find("Pop/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.go_all:SetActive(true);
            self.go_pop:SetActive(false);
        end
    )

    self.gameObject:SetActive(false);

    return self; 
end

function AllSkinShop:OnBuyClick()


    if not self.CanBuy then
        PopBox:ShowPopID(20055)
        return
    end

    if self.BuyCfg.cost_pay ~= nil then
        GBIns:buyRMBItem(
            self.BuyCfg.id,
            function()
                self.go_all:SetActive(true);
                self.go_pop:SetActive(false);
                self:RefreshShop()
            end
        )
        return
    end

    local itemid = self.BuyCfg.id
    local cfg = PurchaseConfig.instance():getItemCfgWithId(itemid)
    local ItemID = tonumber(cfg.Costs[1].id)
    local IJO = ItemDic.instance():getItemCfgWithId(ItemID)
    if IJO ~= nil then
        local count = GBIns:getItemCountById(ItemID)
        local CostNum = tonumber(cfg.Costs[1].count)

        CostNum= math.floor(CostNum*self.discount/100);
        
        if count >= CostNum then
            GBIns:buyShopItem(
                self.nowShopId,
                cfg.id,
                function()
                    EventDispatcher.instance():dispatchEvent("onPayRefeshUI");
                    self.go_all:SetActive(true);
                    self.go_pop:SetActive(false);
                    self:RefreshShop()
                end,
                function()
                    logError("购买失败")
                end
            )
        else
            --PopBox:ShowPopIDAddTex(20075, IJO.name)
            PopBox:ShowPopID(20241)
            return
        end
    else
        --PopBox:ShowPopIDAddTex(20075, IJO.name)
        PopBox:ShowPopID(20241)
        return
    end
end

function AllSkinShop:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self.skinItems={};
        self:InitShop(  );
    else

    end
end



function AllSkinShop:onRefreshSkinItem(tr, id)

    for k, v in pairs(self.skinItems) do
        if v.transform == tr then
            v:refreshMe(self.showList[id])
            return
        end
    end

    local si = AllSkinShopItem:SetItem(tr, self.showList[id])
    si:setOnClick(handler(self, self.onShopItemClick))
    
    table.insert( self.skinItems, si);

end

function AllSkinShop:onShopItemClick(si)

    self.CanBuy=si.CanBuy;
    self.BuyCfg=si.Cfg;
    self.discount=si.discount;
    
    self.go_buyCover:SetActive(not si.CanBuy);

    self.go_all:SetActive(false);
    self.go_pop:SetActive(true);


    --刷新限时的那个道具
    self.showItem:refreshMe(si.data)


    --显示相关信息
    self.charName.text=si.CharName;
    self.skinName.text=si.SkinName;
    self.skinInfo.text=si.SkinInfo;


    --购买
    local cfg=si.Cfg;
    if cfg.cost_pay ~= nil then
        self.priceIcon.gameObject:SetActive(false);

        local price= cfg.cost_pay;
        price= math.floor(price*self.discount/100);

        self.price.text = CASHTAG .. price;
    else
        self.priceIcon.gameObject:SetActive(true);
        local IJO = ItemDic.instance():getItemCfgWithId(cfg.Costs[1].id);
        self.priceIcon.sprite = DD.SkillAtlas[IJO.icon]
        
        
        local price= cfg.Costs[1].count;
        price= math.floor(price*self.discount/100);

        self.price.text = price;
        
    end


    
    local itemCount = GBIns:getItemCountById(si.skinItemId)
    if itemCount == 0 then
        --浅野皮肤特判
        if cfg.is_special==1  then
            self.go_canBuy:SetActive(false);
            self.go_cantBuy:SetActive(true);
            local skinCfg = SkinConfig.instance():getCfgByItemId(si.skinItemId)
            self.cant_tex.text = skinCfg.source_desc
        else
            self.go_canBuy:SetActive(true);
            self.go_cantBuy:SetActive(false);
        end
    else
        self.go_canBuy:SetActive(false);
        self.go_cantBuy:SetActive(true);
        self.cant_tex.text = GetUITransTex(10026)
    end

    local skinId=si.skinId;
    self:LoadHero(skinId);
end

function AllSkinShop:RefreshShop()
    self:getShopList()
    self.SCView:ContinueScroll(#self.showList)

end

function AllSkinShop:getShopList()
    table.Clear(self.showList)

    self.nowShopId=11;
    local showList = GBIns:getShop(11)

    for k, v in pairs(showList) do
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if PJO1 then
            local items = PJO1.Items
            local skinItem = items[1]
            local skinCfg = SkinConfig.instance():getCfgByItemId(skinItem.id)
            if skinCfg and (PJO1.status_switch == 1 or PJO1.status_switch == nil) then

                --开启时间
                if PJO1.open~= nil and PJO1.close~= nil then
                    local openT=dateToTimeStamp(PJO1.open) - GBIns.timeZoneD
                    local endT=dateToTimeStamp(PJO1.close) - GBIns.timeZoneD
                    local nowT=GBIns:GetServerTime();
                    if nowT>=openT and nowT<=endT then
                        table.insert(self.showList, v)
                    end
                else
                    table.insert(self.showList, v)
                end

               
            end
        end
    end

    table.sort(self.showList, function(a, b)
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(a.stock_id)
        local PJO2 = PurchaseConfig.instance():getItemCfgWithId(b.stock_id)
        return PJO1.sort_weight > PJO2.sort_weight
    end)

end


function AllSkinShop:InitShop(  )
    self:RefreshShop();
end


function AllSkinShop:LoadHero(skinId)

    local skJo = SkinConfig.instance():getCfgBySkinId(skinId);
    local hJo = UnitJoConfig.instance():getCfgWithId(skJo.hero_id)
    self:LoadHeroFg(hJo.id,skinId);
end

function AllSkinShop:LoadHeroFg(sid,skinid)

    --卸载spine
    self:UnLoadHeroFg();
    self.NowFg = sid;

    local fgName = ""..self.NowFg
    if skinid > 0 then
        fgName = fgName .. "_" .. skinid
    end

    local go=LG.AssetMgr.LoadHomeFg(fgName) 
    self.Spine =newObject(go) 
    self.Spine:SetActive(true)
    self.Spine.transform:SetParent(self.go_pop.transform);
    self.Spine.transform.localPosition = Vector3(98, 37, 0);
    self.Spine.transform.localScale = Vector3(0.66, 0.66, 1);
    self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation"):GetComponent("Renderer").sortingOrder =14;
    self.Spine.gameObject:SetActive(true)

    --坐标修正
    if skinid== 1014 then --沐子菲女仆
        self.Spine.transform.localPosition = Vector3(58, 37, 0);
        self.Spine.transform.localScale = Vector3(0.66, 0.66, 1);
    elseif skinid== 1013 then --赵月洛丽塔
        self.Spine.transform.localPosition = Vector3(32, 71, 0);
        self.Spine.transform.localScale = Vector3(0.593, 0.593, 1);
    elseif skinid== 1005 then --浅野特工
        self.Spine.transform.localPosition = Vector3(-8, 37, 0);
        self.Spine.transform.localScale = Vector3(0.66, 0.66, 1);
    elseif skinid== 1016 then --景云气泡
        self.Spine.transform.localPosition = Vector3(22, 37, 0);
        self.Spine.transform.localScale = Vector3(0.66, 0.66, 1);
    elseif skinid== 1019 then --龙骑斧泳装
        self.Spine.transform.localPosition = Vector3(18, -7, 0);
        self.Spine.transform.localScale = Vector3(0.74, 0.74, 1);
    end

    local go=LG.AssetMgr.LoadBattleHero(fgName) 
    self.SpineQ =newObject(go) 
    self.SpineQ:SetActive(true)
    self.SpineQ.transform:SetParent(self.go_pop.transform);
    self.SpineQ.transform.localPosition = Vector3(-466, -284, 0);
    self.SpineQ.transform.localScale = Vector3(111, 111, 1);
    self.SpineQ.transform:GetChild(0):GetComponent("SkeletonAnimation"):GetComponent("Renderer").sortingOrder =15;
    self.SpineQ.gameObject:SetActive(true)
end

--卸载spine
function AllSkinShop:UnLoadHeroFg(sid)
    self.NowFg = 0;

    if self.Spine ~= nil then
        destroy(self.Spine.gameObject);
    end
    self.Spine = nil; 
    
    if self.SpineQ ~= nil then
        destroy(self.SpineQ.gameObject);
    end
    self.SpineQ = nil; 
end

return AllSkinShop
local PackageShop = {
}

PackageShop.__index = PackageShop;

local ItemDic = require "Config.ItemDic"

local ActiveConfig = import("Config.ActiveConfig")

local PackageShopItem = import(".PackageShopItem")

local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = require "Config.ShopConfig"
local EventDispatcher = require("Common.EventDispatcher")


function PackageShop:New(go)
    local self = {}; 
    setmetatable(self, PackageShop); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.packageShowList={}
    self.packageContent = self.transform:Find("Mask/List")
    self.packageItems = {}
    self.gopackageItem = self.transform:Find("Mask/List/packageItem").gameObject
    local ci = PackageShopItem:New(self.gopackageItem.transform, handler(self, self.OnShopItemClick))
    self.gopackageItem:SetActive(false)
    table.insert(self.packageItems, ci)


    

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.refreshShop))
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    
    self.isShow=false;
    self.gameObject:SetActive(false);

    return self; 
end

function PackageShop:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
end

function PackageShop:refreshShop()

    if  self.isShow and self.gameObject~=nil and self.gameObject.activeSelf then
        self:refreshPackageShop(self.nowShopId)
    end
    
end



function PackageShop:Show(bool,shopId)
    self.isShow=bool;
    if bool then
        local shopCfg = ShopConfig.instance():getCfgWithId(shopId)
        self.gameObject:SetActive(true);
        self:InitShop(shopId);
    else
        self.gameObject:SetActive(false);
    end
end

function PackageShop:InitShop(shopid)
    self.nowShopId=shopid;
    self:refreshPackageShop(self.nowShopId)
end


function PackageShop:refreshPackageShop(shopId)
    self:getShopList(shopId)
    
    for k, v in pairs(self.packageItems) do
        v.gameObject:SetActive(false)
    end

    local nowItemCount = #self.packageItems
    for id = 1, #self.packageShowList do
        local ci = nil
        if id <= nowItemCount then
            ci = self.packageItems[id]
        else
            ci = self:getNewpackageItem()
        end
        ci.gameObject:SetActive(true)
        self:onRefreshPackageShop(ci, id)
    end


end

function PackageShop:getNewpackageItem()
    local go = newObject(self.gopackageItem)
    go.transform:SetParent(self.packageContent)
    go.transform.localScale = Vector3(1, 1, 1)
    local ci = PackageShopItem:New(go.transform, handler(self, self.OnShopItemClick))
    table.insert(self.packageItems, ci)
    return ci
end

function PackageShop:onRefreshPackageShop(ci, id)
    local unlockCond = nil--解锁关卡
    ci:refreshMe(self.packageShowList[id], unlockCond)
end

function PackageShop:OnShopItemClick(mi)
    self.ItemNow = mi


    ShopBox:ShowContent(
        self.ItemNow.ItemId,
        2,
        function()
            self:OnShopBuy(mi.discount)
        end,mi.discount
    )


end

function PackageShop:getShopList(shopid)
    table.Clear(self.packageShowList)

    local ShopList = GBIns:getShop(shopid) or {}

    --找到最小的未解锁关卡
    local maxStage=100000;
    for k, v in pairs(ShopList) do
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if PJO1.par~= nil and PJO1.par~= "" then
            local stageId=tonumber(PJO1.par);
            if stageId<maxStage and GBIns:IsStageDone(PJO1.par) then
                maxStage=stageId;
                --break;
            end
        end
    end

    for k, v in pairs(ShopList) do
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if PJO1.status_switch == 1 or PJO1.status_switch == nil then
            if PJO1.par~= nil and PJO1.par~= "" then
                --只保留一组未解锁的
                local stageId=tonumber(PJO1.par);
                if stageId<=maxStage then
                    table.insert(self.packageShowList, v)
                end
            else
                table.insert(self.packageShowList, v)
            end
        end
    end

    table.sort(
        self.packageShowList,
        function(a, b)

            if a.buy_cnt == b.buy_cnt then
                return a.stock_id < b.stock_id
            else
                return a.buy_cnt < b.buy_cnt
            end
        end
    )

    
    

end

function PackageShop:OnShopBuy(discount)
    if not self.ItemNow:checkCanBuy() then
        PopBox:ShowPopID(20055)
        return
    end

    if self.ItemNow.PJO.cost_pay ~= nil then

        --免费的
        if self.ItemNow.PJO.cost_pay==0 then
            local itemid = self.ItemNow.ItemId or self.ItemNow.itemId
            local cfg = PurchaseConfig.instance():getItemCfgWithId(itemid)
            GBIns:buyShopItem(
                self.nowShopId,
                cfg.id,
                function()
                    self.ItemNow = nil
                    self:refreshPackageShop(self.nowShopId)
                    EventDispatcher.instance():dispatchEvent("onPayRefeshUI");
                end,
                function()
                    self.ItemNow = nil
                    logError("购买失败")
                end
            )
        else
        --付费的
            GBIns:buyRMBItem(
                self.ItemNow.ItemId,
                function()
                end
            )
        end
        return
    end

    local itemid = self.ItemNow.ItemId or self.ItemNow.itemId
    local cfg = PurchaseConfig.instance():getItemCfgWithId(itemid)
    local ItemID = tonumber(cfg.Costs[1].id)
    local IJO = ItemDic.instance():getItemCfgWithId(ItemID)
    if IJO ~= nil then
        local count = GBIns:getItemCountById(ItemID)
        local CostNum = tonumber(cfg.Costs[1].count)


        --打折
        if discount== nil or discount==0 then
            discount=100;
        end
        local starTime=cfg.discount_start;
        local endTime=cfg.discount_end;
        local serverTime=GBIns:GetServerTime();
        if starTime==nil or endTime==nil or  starTime=="" or endTime=="" or   (serverTime>=starTime and serverTime<=endTime) then
            CostNum= math.floor(CostNum*discount/100);
        end

        if count >= CostNum then
            GBIns:buyShopItem(
                self.nowShopId,
                cfg.id,
                function()
                    self.ItemNow = nil
                    self:refreshPackageShop(self.nowShopId)
                    EventDispatcher.instance():dispatchEvent("onPayRefeshUI");
                end,
                function()
                    self.ItemNow = nil
                    logError("购买失败")
                end
            )
        else
            PopBox:ShowPopIDAddTex(20075, IJO.name)
            return
        end
    else
        PopBox:ShowPopIDAddTex(20075, IJO.name)
        return
    end
end


return PackageShop
local CommonShop = {
}

CommonShop.__index = CommonShop;

local ItemDic = require "Config.ItemDic"

local ActiveConfig = import("Config.ActiveConfig")

local CommonShopItem = import(".CommonShopItem")

local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = require "Config.ShopConfig"
local EventDispatcher = require("Common.EventDispatcher")


function CommonShop:New(go)
    local self = {}; 
    setmetatable(self, CommonShop); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.commonShowList={}
    self.commonContent = self.transform:Find("Mask/List")
    self.commonItems = {}
    self.goCommonItem = self.transform:Find("Mask/List/commonItem").gameObject
    local ci = CommonShopItem:New(self.goCommonItem.transform, handler(self, self.OnShopItemClick))
    self.goCommonItem:SetActive(false)
    table.insert(self.commonItems, ci)


    self.scrollRect = self.transform:GetComponent("ScrollRect")
    self.scrollRect.horizontalNormalizedPosition = 0

    --刷新状态
    self.isRefesh={}
    

    --黑市刷新
    self.TopTime = self.transform:Find("time"):GetComponent("Text")
    self.RefeshShopBtn = self.transform:Find("RefeshBtn")
    self.refreshJBtn = self.RefeshShopBtn:GetComponent("JButton")
    self.refreshJBtn:SetOnClickLuaCallback(
        function()
            self:OnRefeshShopClick()
        end
    )
    self.White = self.transform:Find("RefeshBtn/white").gameObject
    self.Img_refeshNum = self.transform:Find("RefeshBtn/t"):GetComponent("Text")
    self.Img_refeshIcon = self.transform:Find("RefeshBtn/icon"):GetComponent("Image")
    self.Tex_ShengYuNum = self.transform:Find("RefeshBtn/tt"):GetComponent("Text")

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.refreshShop))
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.isShow=false;
    self.gameObject:SetActive(false);

    return self; 
end

function CommonShop:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
end

function CommonShop:refreshShop()

    if self.isShow and self.gameObject~=nil and self.gameObject.activeSelf then
        self:refreshCommonShop(self.nowShopId)
    end
    
end



function CommonShop:Show(bool,shopId)
    self.isShow=bool
    if bool then
        local shopCfg = ShopConfig.instance():getCfgWithId(shopId)
        if shopCfg.reset_times>0 or #shopCfg.BeginHours > 0 then
            if  self.isRefesh[shopId]==nil then
                --无消耗重置
                GBIns:GetShopData(
                    shopId,
                    function()
                        self.isRefesh[shopId]=true
                        self.gameObject:SetActive(true);
                        self:InitShop(shopId);
                    end,
                    function()
                        -- logError("刷新失败")
                    end
                )
            else
                self.gameObject:SetActive(true);
                self:InitShop(shopId);
            end
        else
            self.gameObject:SetActive(true);
            self:InitShop(shopId);
        end

    else
        self.gameObject:SetActive(false);
    end
end

function CommonShop:InitShop(shopid)
    self.nowShopId=shopid;
    self.scrollRect.horizontalNormalizedPosition = 0
    self:refreshCommonShop(self.nowShopId)
end


function CommonShop:refreshCommonShop(shopId)
    self:getShopList(shopId)
    
    for k, v in pairs(self.commonItems) do
        v.gameObject:SetActive(false)
    end

    local nowItemCount = #self.commonItems
    for id = 1, #self.commonShowList do
        local ci = nil
        if id <= nowItemCount then
            ci = self.commonItems[id]
        else
            ci = self:getNewCommonItem()
        end
        ci.gameObject:SetActive(true)
        self:onRefreshCommonShop(ci, id)
    end

    --刷新重置
    self:refreshResetState(shopId)
end

function CommonShop:getNewCommonItem()
    local go = newObject(self.goCommonItem)
    go.transform:SetParent(self.commonContent)
    go.transform.localScale = Vector3(1, 1, 1)
    local ci = CommonShopItem:New(go.transform, handler(self, self.OnShopItemClick))
    table.insert(self.commonItems, ci)
    return ci
end

function CommonShop:onRefreshCommonShop(ci, id)
    local unlockCond = nil
    if self.nowShopId == 13 then
        local goldShopCfg = ShopConfig.instance():getCfgWithId(13)
        self.goldUnlockConds = goldShopCfg.UnlockCond
        unlockCond = self.goldUnlockConds[id]
    end
    if self.nowShopId < 20000 then
        if self.nowShopId == 17 then
            ci:refreshMeTower(self.commonShowList[id])
            return
            --[[
        elseif self.nowShopId == 16 then
            ci:refreshMePvp(self.commonShowList[id])
            return
            ]]

        end
        ci:refreshMe(self.commonShowList[id], unlockCond)

    end
end

function CommonShop:OnShopItemClick(mi)
    self.ItemNow = mi


    ShopBox:ShowContent(
        self.ItemNow.ItemId,
        2,
        function()
            self:OnShopBuy(mi.discount)
        end,mi.discount
    )


end

function CommonShop:getShopList(shopid)
    table.Clear(self.commonShowList)
    if shopid < 20000 then
        --爬塔商店
        if shopid == 17 then
            local items = GBIns.towerShop.list
            if items ~= nil then
                for i = 1, #items do
                    local StoreJo = items[i]
                    --过期的商品不显示
                    local ds = GBIns:GetServerTime()
                    if ds < tonumber(StoreJo.end_buytime) then
                        table.insert(self.commonShowList, items[i])
                    end
                end
            end
            return
        end
        -- pvp商店
        --[[
        if shopid == 16 then
            local items = GBIns.ansyPvpShop.list or {}
            for k, v in pairs(items) do
                table.insert(self.commonShowList, v)
            end
            return
        end

        ]]


        local ShopList = GBIns:getShop(shopid) or {}

        for k, v in pairs(ShopList) do
            local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
            if PJO1.status_switch == 1 or PJO1.status_switch == nil then

                if PJO1.open~= nil and PJO1.close~= nil and PJO1.open~= "" and PJO1.close~= "" then
                    --过期的商品不显示
                    local ds = GBIns:GetServerTime()
                    local close_time = dateToTimeStamp(PJO1.close) - GBIns.timeZoneD;
                    local open_time = dateToTimeStamp(PJO1.open) - GBIns.timeZoneD;
                    if ds <= close_time and ds >= open_time then
                        table.insert(self.commonShowList, v)
                    end
                else
                    table.insert(self.commonShowList, v)
                end

                
            end
        end

        if shopid == 6003 or  shopid == 18 then
            table.sort(self.commonShowList, function(a, b)
                local PJO1 = PurchaseConfig.instance():getItemCfgWithId(a.stock_id)
                local PJO2 = PurchaseConfig.instance():getItemCfgWithId(b.stock_id)
                return PJO1.sort_weight > PJO2.sort_weight
            end)        
        else
            table.sort(
                self.commonShowList,
                function(a, b)
                    return a.stock_id < b.stock_id
                end
            )
        end
    elseif shopid > 20000 then
        --self.commonShowList = clone(self.JLDatas["JL" .. shopid])
    end
end

function CommonShop:OnShopBuy(discount)
    if not self.ItemNow:checkCanBuy() then
        PopBox:ShowPopID(20055)
        return
    end

    if self.ItemNow.PJO.cost_pay ~= nil then
        GBIns:buyRMBItem(
            self.ItemNow.ItemId,
            function()
            end
        )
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
                    self:refreshCommonShop(self.nowShopId)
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


function CommonShop:OnRefeshShopClick()
    
    local resetLimit = GBIns:getShopResetLimit(self.nowShopId)
    local resetTime = GBIns:getShopResetState(self.nowShopId)
    --不能刷新了
    if resetTime >= resetLimit then
        PopBox:ShowPopID(20108)
        return
    end

    if self.nowShopId == 13 then
        if not self:canGoldShopRefresh() then
            PopBox:ShowPopID(10898)
            return
        end
    end
    ---钱不够
    local shopItem = ShopConfig.instance():getCfgWithId(self.nowShopId)
    local Item = shopItem.ResetCost[resetTime + 1]
    local IT = ItemDic.instance():getItemCfgWithId(Item.id)
    if IT then
        if not GBIns:isItemEnough(Item.id, Item.count) then
            return
        end
        PopTalkBox:ShowContentWithIdAndItemifno4(
            10022,
            Item.count,
            IT.name,
            "",
            "",
            function()
                GBIns:ResetShop(
                    self.nowShopId,
                    function()
                        self:refreshCommonShop(self.nowShopId)
                    end,
                    function()
                        -- logError("刷新失败")
                    end
                )
            end
        )
    end
end

function CommonShop:refreshResetState(id)

    local shopCfg = ShopConfig.instance():getCfgWithId(id)
    if shopCfg == nil or shopCfg.reset_times == 0 or shopCfg.reset_times == nil then
        self.RefeshShopBtn.gameObject:SetActive(false)
        self.TopTime.gameObject:SetActive(false)

        if #shopCfg.BeginHours > 0 then
            self.TopTime.gameObject:SetActive(true)
            self:SetLeftTime(shopCfg)
        else
            self:SetLeftTime(nil) 
        end

    else
        local active = true
        --金币商店特判
        if id == 13 then
            active = self:canGoldShopRefresh()
        end

        self.RefeshShopBtn.gameObject:SetActive(true)
        self.TopTime.gameObject:SetActive(true)
        local resetLimit = GBIns:getShopResetLimit(self.nowShopId)
        local resetTime = GBIns:getShopResetState(self.nowShopId)
        if resetLimit ~= nil and resetTime >= resetLimit then
            self.RefeshShopBtn.gameObject:SetActive(true)
            self.White.gameObject:SetActive(true)
            self.Tex_ShengYuNum.gameObject:SetActive(true)

            self.Img_refeshNum.text = "X ??"
            self.Tex_ShengYuNum.text = GetUITransTex(10194) .. "：<color=#f00>0</color>/" .. resetLimit
        else
            self.RefeshShopBtn.gameObject:SetActive(true)
            self.White.gameObject:SetActive(false or not active)
            self.Tex_ShengYuNum.gameObject:SetActive(true and active)

            local Item1 = shopCfg.ResetCost[resetTime + 1]
            if Item1 and Item1.id ~= nil then
                if (tonumber(Item1.count) or 0) < 10 then
                    self.Img_refeshNum.text = "X 0" .. tostring(Item1.count)
                else
                    self.Img_refeshNum.text = "X " .. tostring(Item1.count)
                end
            else
                self.Img_refeshNum.text = "X 0"
            end
            self.Tex_ShengYuNum.text = GetUITransTex(10194) .. "：<color=#f00>" .. resetLimit - resetTime .. "</color>/" .. resetLimit
        end

        local It = shopCfg.ResetCost[1]
        local It2 = ItemDic.instance():getItemCfgWithId(It.id)
        if It2 and DD.SkillAtlas:ContainsKey(It2.icon) then
            self.Img_refeshIcon.sprite = DD.SkillAtlas:get_Item(It2.icon)
        end

        self:SetLeftTime(shopCfg)
    end
end

function CommonShop:onUpdate()
    self:RefeshLeftTime()
end

function CommonShop:canGoldShopRefresh()
    local goods = GBIns:getShop(13)
    for k, data in pairs(goods) do
        local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
        local isUnlock = true
        if tonumber(cfg.unlock_type) == 2 then
            if GBIns:IsStageDone(self.goldUnlockConds[k]) then
                isUnlock = false
            end
        end
        if isUnlock then
            if cfg.times == nil or cfg.times == 0 then
                --无购买次数限制
                return true
            else
                local leftTime = cfg.times - data.buy_cnt
                if leftTime > 0 then
                    return true
                end
            end
        end
    end
    return false
end

function CommonShop:SetLeftTime(shopCfg)
    self.refeshshopCfg = shopCfg
end

function CommonShop:RefeshLeftTime()
    if self.refeshshopCfg ~= nil and not self.isRequesting then
        self.LeftTime = -1
        if #self.refeshshopCfg.BeginHours > 0 then
            for i = 1, #self.refeshshopCfg.BeginHours-1  do

                local fromHour=self.refeshshopCfg.BeginHours[i];
                local toHour=self.refeshshopCfg.BeginHours[i+1];

                local SeverTime = GBIns:getServerDateStamp()
                local HNow = tonumber(os.date("%H", SeverTime))

                if HNow>=fromHour and HNow<toHour then

                    local sTime = GBIns:GetServerTime()
                    local timeZoneD = GBIns.timeZoneD
                    local nextTime = os.time({day = os.date("%d", SeverTime), month = os.date("%m", SeverTime), year = os.date("%Y", SeverTime), hour = toHour, minute = 0, second = 0})  - timeZoneD
                    --最近的下一个刷新时间
                    local t = nextTime - sTime
                    if self.LeftTime ~= t then
                        self.LeftTime = t
                        if self.LeftTime > 0 then
                            local ts = timestampToDateTime(self.LeftTime)
                            if tonumber(ts.Hour) > 0 then
                                self.TopTime.text = string.format(GetUITransTex(10193), tostring(ts.Hour), tostring(ts.Min))
                            end
                            if tonumber(ts.Hour) == 0 and tonumber(ts.Min) > 0 then
                                self.TopTime.text = string.format(GetUITransTex(10489), tostring(ts.Min), tostring(ts.Sec))
                            end
                            if tonumber(ts.Hour) == 0 and tonumber(ts.Min) == 0 then
                                self.TopTime.text = string.format(GetUITransTex(10490), tostring(ts.Sec))
                            end
                        end
                    end


                    if self.LeftTime <= 1 then
                        self.TopTime.text = ""
                        self.isRequesting = true

                        --无消耗重置
                        GBIns:GetShopData(
                            self.nowShopId,
                            function()
                                self.isRequesting = false
                                self:refreshShop(self.nowShopId)
                                --其他商店都要跟着刷新
                                table.Clear(self.isRefesh);
                                self.isRefesh[self.nowShopId]=true;--当前商店刷新过了
                            end,
                            function()
                                self.isRequesting = false
                                -- logError("刷新失败")
                            end
                        )

                    end

                    
                    break

                end

            end
        end
    end
end

return CommonShop
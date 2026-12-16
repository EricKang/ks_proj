local CommonShopItem = {}

CommonShopItem.__index = CommonShopItem

local ItemDic = require "Config.ItemDic"
local SimpleItem = import("..Bag.SimpleItem")
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")
local JunlingPacket = import("ControllerLayer.Cash.JunlingPacket")
local ActiveConfig = import("Config.ActiveConfig")

function CommonShopItem:Init()
    if self.isInited then
        return
    end

    self.isInited = true

    self.Item = Util.FindChild(self.transform, "SmallItem")
    self.icon = self.transform:Find("SmallItem/img"):GetComponent("Image")
    self.num = self.transform:Find("SmallItem/num"):GetComponent("Text")
    self.name = self.transform:Find("SmallItem/name"):GetComponent("Text")

    self.Chance = Util.FindChild(self.transform, "times"):GetComponent("Text")

    self.OldPrice = Util.FindChild(self.transform, "oldPrice"):GetComponent("Text")
    self.Price = Util.FindChild(self.transform, "price"):GetComponent("Text")
    self.Priceicon = Util.FindChild(self.transform, "priceicon"):GetComponent("Image")

    self.new = self.transform:Find("new").gameObject
    self.off = self.transform:Find("off").gameObject
    self.offNum = self.transform:Find("off/t"):GetComponent("Text")
    self.clear = self.transform:Find("clear").gameObject
    self.lock = self.transform:Find("lock").gameObject
    self.lockTxt = self.transform:Find("lock/txt"):GetComponent("Text")

    if self.transform:Find("SmallItem/xianshi")~=nil then
        self.xianshiGo = self.transform:Find("SmallItem/xianshi").gameObject
    end
  

    self.noTimeLimitGo = self.transform:Find("null2").gameObject
    self.timeLimitGo = self.transform:Find("xiangou").gameObject
    self.timeLimitTxt = self.transform:Find("xiangou/time"):GetComponent("Text")

    if isENChannel() then
        self.PT = self.transform:Find("PT")
        self.PT_num = self.PT:Find("num"):GetComponent("Text")
    end


  
    self.cashTag  = self.transform:Find("CASHTAG"):GetComponent("Text")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            -- itype0: 通用礼包,  2:爬塔  3： pvp
            if self.itype == 0 then
                if self.onClick ~= nil then
                    if self:checkCanBuy() then
                        self.onClick(self)
                    else
                        print("You can't buy it" .. self.ItemId)
                    end
                end
            elseif self.itype == 2 then
                if self.clear.activeSelf then
                    return
                end
                self:onTowerBuyClick()
            elseif self.itype == 3 then
                if self.clear.activeSelf then
                    return
                end
                self:onPvpBuyClick()
            end
        end
    )

    self.gameObject:SetActive(true)
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
end

function CommonShopItem:New(tr, onclick)
    local self = {}
    setmetatable(self, CommonShopItem)
    self.transform = tr
    self.gameObject = tr.gameObject
    self:setClickEvent(onclick)

    self:Init()

    return self
end

function CommonShopItem:CheckDisCount(data)
    --打折
    self.OldPrice.gameObject:SetActive(false);
    self.off.gameObject:SetActive(false);
    if data.discount >0 then
        --向下取整


        --打折时间
        local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
        local starTime=cfg.discount_start;
        local endTime=cfg.discount_end;
        local serverTime=GBIns:GetServerTime();
        if starTime==nil or endTime==nil or starTime=="" or endTime=="" or  (serverTime>=starTime and serverTime<=endTime) then
            self.OldPrice.gameObject:SetActive(true);
            self.off.gameObject:SetActive(true);

            local dis=data.discount/10;
            self.offNum.text= ((10-dis)*10).."%".."\n".."OFF"
            --(10*(10-self.discount/10))

            if cfg.cost_pay ~= nil then

                self.OldPrice.text= cfg.cost_pay;
                if isENChannel() then
                    self.Price.text = math.floor(cfg.cost_pay *data.discount/100);
                    self.cashTag.text = ""
                else
                    self.Price.text = math.floor(cfg.cost_pay *data.discount/100);
                end
                
                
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
                    if isENChannel() then
                        self.Price.text = math.floor(costItem.count *data.discount/100);
                        self.cashTag.text = ""
                    else
                        self.Price.text = math.floor(costItem.count *data.discount/100);
                    end
                   
                    self.OldPrice.text= costItem.count;
                end
            end

        end
    end

    self.discount=data.discount;
end

function CommonShopItem:refreshMe(data, unlockCond)
    self:toInitState()

    self.data = data
    self.ItemId = data.stock_id
    self.itype = 0
    self.unlockCond = tonumber(unlockCond) or 0

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
    self.PJO = cfg
    if self.xianshiGo~=nil then
        self.xianshiGo:SetActive(false);
        if cfg.open ~=nil or  cfg.close ~=nil then
            self.xianshiGo:SetActive(true);
        end
    
    end
    if self.PT~=nil then
        self.PT.gameObject:SetActive(false);

        if cfg.open ~=nil or  cfg.close ~=nil then
            if  ActiveConfig:isActiveOpen( ActiveEnum.ALLCHARGE)  then
                self.PT.gameObject:SetActive(true);
                self.PT_num.text = cfg.cost_pay
            end
        end

   
       
     
    end

    if cfg.pack ~= 1 then
        local item = cfg.Items[1]
        local itemid = item.id
        --logError(itemid);
        local count = item.count
        self.num.gameObject:SetActive(true)
        local bi = SimpleItem:SetItem(self.Item, count, itemid)
    else
        self.icon.sprite = DD.SkillAtlas[cfg.icon]
        self.num.gameObject:SetActive(false)
        self.name.text = cfg.name
    end

    if cfg.cost_pay ~= nil then
        self.Priceicon.gameObject:SetActive(false)
        if isENChannel() then
            --self.Price.text = CASHTAG .."     ".. cfg.cost_pay
            self.Price.text = cfg.cost_pay
            self.cashTag.text = CASHTAG
        else
            self.Price.text = CASHTAG .. cfg.cost_pay
        end
      
    else
        local costItem = cfg.Costs[1]
        if costItem == nil then
            print("purchase id " .. cfg.id .. " costItem is nil")
            self.Priceicon.sprite = nil
            self.Price.text = "???"
        else
            local IJO = ItemDic.instance():getItemCfgWithId(costItem.id)
            if IJO then
                self.Priceicon.sprite = DD.SkillAtlas[IJO.icon]
            end


            if isENChannel() then
                --self.Price.text = "        ".. costItem.count
                self.Price.text = costItem.count
                self.cashTag.text = ""
            end
           
        end
    end

    self.lock:SetActive(false)
    self.clear:SetActive(false)
    self.off:SetActive(false)
    self.OldPrice.gameObject:SetActive(false)
    self.new:SetActive(false)

    --随关卡解锁
    local isUnlock = true
    if tonumber(cfg.unlock_type) == 2 then
        if GBIns:IsStageDone(self.unlockCond) then
            isUnlock = false
            self.lock:SetActive(true)
            local stageCfg = StageConfig.instance():getCfgWithId(self.unlockCond)
            local ch = math.floor(tonumber(self.unlockCond) / 100)
            local st = tonumber(self.unlockCond) % 100
            self.lockTxt.text = string.format(GetUITransTex(10744), ch .. "-" .. st)
        else
            isUnlock = true
            self.lock:SetActive(false)
        end
    end

    local leftTime = 0
    -- local shopStock = GBIns:getShop
    if cfg.times == nil or cfg.times == 0 then
        --无购买次数限制
    else
        leftTime = cfg.times - self.data.buy_cnt
        if isUnlock then
            if leftTime <= 0 then
                self.clear:SetActive(true)
            else
                self.clear:SetActive(false)
            end
        end
    end

    --logError(cfg.name.."_"..self.data.buy_cnt.."/"..cfg.times);

    if leftTime < 0 then
        leftTime = 0
    end

    local colorStr = "<color=#00ff00>"
    if leftTime == 0 then
        colorStr = "<color=#ff0000>"
    end

    if cfg.stock == 0 or cfg.stock == nil then
        -- self.tbg:SetActive(false)
        self.Chance.text = ""
    elseif cfg.stock == 1 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10145), tt)
    elseif cfg.stock == 2 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10146), tt)
    elseif cfg.stock == 3 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10147), tt)
    elseif cfg.stock == 4 then
        local tt = colorStr .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10148), tt)
    elseif cfg.stock == 5 then
        self.Chance.text = GetUITransTex(10191) .. ":" .. colorStr .. leftTime .. "</color>/" .. cfg.times
    end

    --打折信息
    self:CheckDisCount(data);
end

function CommonShopItem:setClickEvent(func)
    self.onClick = func
end

function CommonShopItem:checkCanBuy()

    local cfg = PurchaseConfig.instance():getItemCfgWithId(self.data.stock_id)
    if cfg then
        if tonumber(cfg.unlock_type) == 2 then
            if GBIns:IsStageDone(self.unlockCond) then
                return false
            end
        end

        if cfg.times == nil or cfg.times == 0 then
            return true
        else
            local leftTime = cfg.times - self.data.buy_cnt
            if leftTime <= 0 then
                return false
            else
                return true
            end
        end
    else
        return false
    end
end

function CommonShopItem:refreshMeTower(storeJo)
    self:toInitState()

    self.itype = 2
    self.storeJo = storeJo
    self.ItemId = storeJo.itemid
    self.id = storeJo.id
    self.itemPrice = storeJo.cost_count
    self.itemPriceItem = storeJo.cost_itemid
    local itemJo = ItemDic.instance():getItemCfgWithId(storeJo.itemid)

    self.leftTime = storeJo.buy_limit - GBIns:getTowerShopBuyCount(self.id)

    local colorStr = "<color=#00ff00>"
    if self.leftTime == 0 then
        colorStr = "<color=#ff0000>"
    end

    self.Price.text = self.itemPrice
    self.Chance.text = string.format(GetUITransTex(10149), colorStr .. self.leftTime .. "</color>/" .. storeJo.buy_limit)
    self.name.text = itemJo.name
    self.icon.sprite = DD.SkillAtlas[itemJo.icon]

    local priceJo = ItemDic.instance():getItemCfgWithId(self.itemPriceItem)
    self.Priceicon.sprite = DD.SkillAtlas[priceJo.icon]
    self.num.gameObject:SetActive(true)
    self.num.text = storeJo.count

    if self.leftTime <= 0 then
        self.clear:SetActive(true)
    else
        self.clear:SetActive(false)
    end

    if not self:checkTowerItemOpen() then
        self.lock:SetActive(true)
        self.lockTxt = GetUITransTex(10028)
    end

end

function CommonShopItem:checkTowerItemOpen()
    local isOpen = true
    local ds = GBIns:GetServerTime()
    if ds < tonumber(self.storeJo.start_buytime) then
        isOpen = false
    end
    return isOpen
end

function CommonShopItem:onTowerBuyClick()
    if not self:checkTowerItemOpen() then
        PopBox:ShowPopID(20066)
        return
    end

    if self.leftTime <= 0 then
        PopBox:ShowPopID(20057)
        return
    end

    local PJO = {
        reward = {
            id = self.ItemId,
            count = self.storeJo.count
        },
        cost = {
            id = self.itemPriceItem,
            count = self.itemPrice
        }
    }

    ShopBox:ShowContent(PJO, 4, handler(self, self.onTowerBuy))
    -- PopTalkBox:ShowContentWithIdAndItemifno(10004, self.num.text, self.name.text, handler(self, self.onTowerBuy))
end

function CommonShopItem:onTowerBuy()
    if not GBIns:isItemEnough(self.itemPriceItem, self.itemPrice) then
        return
    end

    local onsuccess = function(data)
        PopRewardBox:ShowPopItems(data)
        self:refreshMeTower(self.storeJo)
    end

    local onfaild = function()
    end

    GBIns:buyTowerShopItem(onsuccess, onfaild, self.id)
end

function CommonShopItem:refreshMePvp(info)
    self:toInitState()

    self.itype = 3
    self.Info = info
    self.num.gameObject:SetActive(true)
    self.num.text = info.count
    if isENChannel() then
        --self.Price.text ="             ".. info.cost
        self.Price.text = info.cost
        self.cashTag.text = ""
    else
        self.Price.text = info.cost
    end


    local itjo = ItemDic.instance():getItemCfgWithId(211)
    self.Priceicon.sprite = DD.SkillAtlas[itjo.icon]

    local itjo2 = ItemDic.instance():getItemCfgWithId(info.itemid)
    self.icon.sprite = DD.SkillAtlas[itjo2.icon]
    self.name.text = itjo2.name

   

    self:refreshPvpItemState()

end

function CommonShopItem:refreshPvpItemState()
    local buy_states = GBIns.ansyPvpShop.buy_state or {}
    for k, v in pairs(buy_states) do
        if k == tostring(self.Info.id) then
            self.clear:SetActive(true)
            return
        end
    end

    local buy_states_dis = GBIns.ansyPvpShop.buy_state_dis or {}
    for k, v in pairs(buy_states_dis) do
        if k == tostring(self.Info.id) then
            self.clear:SetActive(true)
            return
        end
    end

    self.Chance.text = string.format(GetUITransTex(10149), "1")
end

function CommonShopItem:onPvpBuyClick()
    local cost = self.Info.cost
    local name = ItemDic.instance():getItemCfgWithId(211).name

    ShopBox:ShowContent(
        self.Info,
        3,
        function()
            if not GBIns:isItemEnough(211, cost) then
                return
            end
            GBIns:asyPvpShopBuy(
                self.Info.id,
                function()
                    self:refreshPvpItemState()
                end,
                function()
                    logError("购买失败")
                end
            )
        end
    )
end

function CommonShopItem:toInitState()
    self.Priceicon.gameObject:SetActive(true)
    self.Price.gameObject:SetActive(true)

    self.icon.sprite = nil
    self.Chance.text = ""

    self.leftDay = 0
    self.lastCheck = 0

    self.lock:SetActive(false)
    self.clear:SetActive(false)
    self.off:SetActive(false)
    self.OldPrice.gameObject:SetActive(false)
    self.new:SetActive(false)

    self.noTimeLimitGo:SetActive(true)
    self.timeLimitGo:SetActive(false)
end

function CommonShopItem:onUpdate()
    if not self.gameObject.activeSelf then
        return
    end

    local now = GBIns:GetServerTime()
    if self.lastCheck == now then
        return
    end
    self.lastCheck = now
    if self.itype == 1 then
        if self.data.expireTime ~= nil then
            self.timeLimitGo:SetActive(true)
            self.noTimeLimitGo:SetActive(false)
            local left = self.data.expireTime - now

            if left <= 0 then
                self.gameObject:SetActive(false)
            end

            local rs = timestamp2Common(left)
            local str = ""
            if rs.day == self.leftDay and rs.day > 0 then
                return
            end

            self.leftDay = rs.day
            if rs.day < 1 then
                str = formatNum(rs.hour) .. ":" .. formatNum(rs.minute) .. ":" .. formatNum(rs.second)
            else
                str = string.format(GetUITransTex(10655), rs.day)
            end
            if str ~= self.timeLimitTxt.text then
                self.timeLimitTxt.text = str
            end
        else
            self.timeLimitGo:SetActive(false)
            self.noTimeLimitGo:SetActive(true)
        end
    else
        self.noTimeLimitGo:SetActive(true)
        self.timeLimitGo:SetActive(false)
    end
end

return CommonShopItem

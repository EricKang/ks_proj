local NewShopItem = {}

NewShopItem.__index = NewShopItem

local ItemDic = require "Config.ItemDic"
local SimpleItem = import("..Bag.SimpleItem")
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")
local JunlingPacket = import("ControllerLayer.Cash.JunlingPacket")

function NewShopItem:Init()
    if self.isInited then
        return
    end

    self.isInited = true

    self.Item = Util.FindChild(self.transform, "SmallItem")
    self.icon = self.transform:Find("SmallItem/img"):GetComponent("Image")
    self.num = self.transform:Find("SmallItem/num"):GetComponent("Text")
    self.name = self.transform:Find("SmallItem/name"):GetComponent("Text")

    self.Chance = Util.FindChild(self.transform, "times"):GetComponent("Text")

    self.Price = Util.FindChild(self.transform, "price"):GetComponent("Text")
    self.Priceicon = Util.FindChild(self.transform, "priceicon"):GetComponent("Image")

    self.new = self.transform:Find("new").gameObject
    self.off = self.transform:Find("off").gameObject
    self.offNum = self.transform:Find("off/t"):GetComponent("Text")
    self.clear = self.transform:Find("clear").gameObject
    self.lock = self.transform:Find("lock").gameObject
    self.lockTxt = self.transform:Find("lock/txt"):GetComponent("Text")

    self.noTimeLimitGo = self.transform:Find("null2").gameObject
    self.timeLimitGo = self.transform:Find("xiangou").gameObject
    self.timeLimitTxt = self.transform:Find("xiangou/time"):GetComponent("Text")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            -- itype0: 通用礼包， 1：君临  2:爬塔  3： pvp
            if self.itype == 0 then
                if self.onClick ~= nil then
                    if self:checkCanBuy() then
                        self.onClick(self)
                    else
                        print("You can't buy it" .. self.ItemId)
                    end
                end
            elseif self.itype == 1 then
                if self.JLP then
                    self.JLP:onBuyClick()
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

function NewShopItem:New(tr, onclick)
    local self = {}
    setmetatable(self, NewShopItem)
    self.transform = tr
    self.gameObject = tr.gameObject
    self:setClickEvent(onclick)

    self:Init()

    return self
end

function NewShopItem:refreshMe(data, unlockCond)
    self:toInitState()

    self.data = data
    self.ItemId = data.stock_id
    self.itype = 0
    self.unlockCond = tonumber(unlockCond) or 0

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
    self.PJO = cfg

    if cfg.pack ~= 1 then
        local item = cfg.Items[1]
        local itemid = item.id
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
        self.Price.text = CASHTAG .. cfg.cost_pay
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
            self.Price.text = costItem.count
        end
    end

    self.lock:SetActive(false)
    self.clear:SetActive(false)
    self.off:SetActive(false)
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
end

function NewShopItem:refreshMeJL(data)
    self:toInitState()

    self.itype = 1
    self.data = data

    self.name.text = data.name1 .. data.name2
    self.Price.text = CASHTAG .. data.money
    self.Priceicon.gameObject:SetActive(false)
    self.num.gameObject:SetActive(false)
    if self.data.buy_type == 3 then
        self.Price.text = GetUITransTex(10137)
    end

    self.icon.sprite = DD.SkillAtlas[data.icon]
    self.JLP =
        JunlingPacket:NewData(
        data,
        function()
            self:refreshMeJL(self.data)
        end
    )

    self:refreshJLState()
end

function NewShopItem:refreshJLState()
    local data = self.data
    if data then
        self.gameObject:SetActive(true)
        if data.expireTime ~= nil then
            local now = GBIns:GetServerTime()
            local left = data.expireTime - now

            self.gameObject:SetActive(left > 0)
        end

        local leftTime = data.times - GBIns:GetPayCount(data.stock, data.id)
        local str = ""

        local colorStr = "<color=#00ff00>"
        if leftTime == 0 then
            colorStr = "<color=#ff0000>"
        end

        if data.stock == 1 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10145), tt)
        elseif data.stock == 2 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10146), tt)
        elseif data.stock == 3 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10147), tt)
        elseif data.stock == 4 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10148), tt)
        end
        self.Chance.text = str
        if self.JLP:checkState() then
            self.clear:SetActive(false)
        else
            self.clear:SetActive(true)
        end
    end
end

function NewShopItem:setClickEvent(func)
    self.onClick = func
end

function NewShopItem:checkCanBuy()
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

function NewShopItem:refreshMeTower(storeJo)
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

function NewShopItem:checkTowerItemOpen()
    local isOpen = true
    local ds = GBIns:GetServerTime()
    if ds < tonumber(self.storeJo.start_buytime) then
        isOpen = false
    end
    return isOpen
end

function NewShopItem:onTowerBuyClick()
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

function NewShopItem:onTowerBuy()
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

function NewShopItem:refreshMePvp(info)
    self:toInitState()

    self.itype = 3
    self.Info = info
    self.num.gameObject:SetActive(true)
    self.num.text = info.count
    self.Price.text = info.cost

    local itjo = ItemDic.instance():getItemCfgWithId(211)
    self.Priceicon.sprite = DD.SkillAtlas[itjo.icon]

    local itjo2 = ItemDic.instance():getItemCfgWithId(info.itemid)
    self.icon.sprite = DD.SkillAtlas[itjo2.icon]
    self.name.text = itjo2.name

    self:refreshPvpItemState()
end

function NewShopItem:refreshPvpItemState()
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

function NewShopItem:onPvpBuyClick()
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

    do
        return
    end

    -- local goodsName = ItemDic.instance():getItemCfgWithId(self.Info.itemid).name
    -- PopTalkBox:ShowContentWithIdAndItemifno4(
    --     10037,
    --     cost .. " ",
    --     name .. " ",
    --     " " .. self.Info.count .. " ",
    --     goodsName .. " ",
    --     function()
    --         if not GBIns:isItemEnough(211, cost) then
    --             return
    --         end
    --         GBIns:asyPvpShopBuy(
    --             self.Info.id,
    --             function()
    --                 self:refreshPvpItemState()
    --             end,
    --             function()
    --                 logError("购买失败")
    --             end
    --         )
    --     end
    -- )
end

function NewShopItem:toInitState()
    self.Priceicon.gameObject:SetActive(true)
    self.Price.gameObject:SetActive(true)

    self.icon.sprite = nil
    self.Chance.text = ""

    self.leftDay = 0
    self.lastCheck = 0

    self.lock:SetActive(false)
    self.clear:SetActive(false)
    self.off:SetActive(false)
    self.new:SetActive(false)

    self.noTimeLimitGo:SetActive(true)
    self.timeLimitGo:SetActive(false)
end

function NewShopItem:onUpdate()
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

return NewShopItem

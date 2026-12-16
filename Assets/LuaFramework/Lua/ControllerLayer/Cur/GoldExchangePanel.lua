local GoldExchangePanel = {}

GoldExchangePanel.__index = GoldExchangePanel

local ItemDic = import("Config.ItemDic")
local PurchaseConfig = import("Config.PurchaseConfig")
local CommonItem = import("Common.CommonItem")
local EventDispatcher = import("Common.EventDispatcher")

function GoldExchangePanel:New(tr)
    local self = {}
    setmetatable(self, GoldExchangePanel)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.transform:Find("white"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.closeMe))

    self.costItem = CommonItem:New(self.transform:Find("costItem"))
    self.item = CommonItem:New(self.transform:Find("item"))

    self.infoTxt = self.transform:Find("info"):GetComponent("Text")
    self.buyCountTxt = self.transform:Find("buyCount"):GetComponent("Text")

    self.freeTip = self.transform:Find("freeTip").gameObject

    local shopData = GBIns:getShop(25)
    if shopData then
        self.itemData = shopData[1]
        if self.itemData then
            self.stockData = PurchaseConfig.instance():getItemCfgWithId(self.itemData.stock_id)
        end
    end

    self.confrimBtn = self.transform:Find("bot/confirmBtn"):GetComponent("JButton")
    self.confrimBtn:SetOnClickLuaCallback(function()
        if self.itemData then
            GBIns:buyShopItem(25, self.itemData.stock_id, function()
                if self.itemData.buy_cnt == 1 then
                    EventDispatcher.instance():dispatchEvent("removeGoldFreeTip")
                end
                self:refreshMe()
            end, NOP)
        end
    end)

    self.cancelBtn = self.transform:Find("bot/cancelBtn"):GetComponent("JButton")
    self.cancelBtn:SetOnClickLuaCallback(handler(self, self.closeMe))

    return self
end

function GoldExchangePanel:Show(b)
    self.gameObject:SetActive(b)
    if b then
        self:refreshMe()
    end
end

function GoldExchangePanel:refreshMe()
    if self.stockData then
        local itemData = self.itemData
        local stockData = self.stockData
        local item = JSToItem(stockData.item)
        self.item:refreshMe(item.id, item.count, "jinbi03")
        local buyCount = itemData.buy_cnt
        local costArr = JS2Items(stockData.cost)
        local index = buyCount + 1
        if index > #costArr then
            index = #costArr
        end
        local costItem = costArr[index]
        self.costItem:refreshMe(costItem.id, costItem.count, "zuanshi03_free")
        local itemJo1 = ItemDic.instance():getItemCfgWithId(costItem.id)
        local itemJo2 = ItemDic.instance():getItemCfgWithId(item.id)

        self.infoTxt.text = string.format(GetUITransTex(11205), costItem.count, itemJo1.name, item.count, itemJo2.name)
        self.buyCountTxt.text = string.format(GetUITransTex(11206), buyCount ,#costArr)

        self.confrimBtn.enabled = GBIns:isItemEnough(costItem.id, costItem.count) and (buyCount < #costArr)

        self.freeTip:SetActive(buyCount == 0)
    else
        self:closeMe()
    end
end

function GoldExchangePanel:closeMe()
    self:Show(false)
end

return GoldExchangePanel

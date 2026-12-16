local AsyncUI = require("Utils.AsyncUI")
local SkinShopPanel = {}


SkinShopPanel.__index = SkinShopPanel

local SkinShopItem = import(".SkinShopItem")
local PurchaseConfig = import("Config.PurchaseConfig")
local SkinConfig = import("Config.SkinConfig")
local SkinPreviewLayer = import("ControllerLayer.TwoStageBox.SkinPreviewLayer")

function SkinShopPanel:New(transform, parentLayer) 
    local self = {};    
    setmetatable(self, SkinShopPanel);

    self.transform = transform
    --copyBlackBorder(self.transform);
    self.gameObject = transform.gameObject
    self.parentLayer = parentLayer

    self.showList = {}

    self.SCView = self.transform:Find("Shop"):GetComponent("SuperScrollViewController");

    self.skinShopItem = self.transform:Find("Shop/Mask/List/SkinShopItem").gameObject
    self.skinShopItem:SetActive(false)

    self.SCView:NewScroll(self.skinShopItem, 0, function(Tr_item, _ItemId)
        self:onRefreshShopItem(Tr_item, _ItemId + 1)
    end)

    return self
end

function SkinShopPanel:onRefreshShopItem(tr, id)
    local si = SkinShopItem:SetItem(tr, self.showList[id])
    si:setOnClick(handler(self, self.onShopItemClick))
end

function SkinShopPanel:onShopItemClick(si)
    return AsyncUI.run(function()
    if si.heroId ~= nil then

        AsyncUI.new(SkinPreviewLayer, getRootPos(), si.heroId, si.skinId, function()
            self.parentLayer:Show(true)
            self:refreshShop()
        end)
    self.parentLayer:Show(false)
    end

    end)
end

function SkinShopPanel:refreshShop()
    self:getShopList()
    self.SCView:ContinueScroll(#self.showList)
end

function SkinShopPanel:getShopList()
    table.Clear(self.showList)
    local showList = GBIns:getShop(11)

    for k, v in pairs(showList) do
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if PJO1 then
            local items = PJO1.Items
            local skinItem = items[1]
            local skinCfg = SkinConfig.instance():getCfgByItemId(skinItem.id)
            if skinCfg and (PJO1.status_switch == 1 or PJO1.status_switch == nil) then
                table.insert(self.showList, v)
            end
        end
    end

    table.sort(self.showList, function(a, b)
        return a.stock_id < b.stock_id
    end)
end

return SkinShopPanel
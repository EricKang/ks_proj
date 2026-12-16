local FundItem = {}

FundItem.__index = FundItem

local GBLua = import("Entity.GBLua")
local ItemDic = require "Config.ItemDic"

function FundItem:New(go, count, itemid, isFree, unlockLv, fundId,onclick)
    local self = {}
    setmetatable(self, FundItem)

    self.gameObject = go
    self.transform = go.transform

    self.itemId = itemid
    self.onClick = onclick
    self.isFree = isFree
    self.fundId = fundId
    self.unlockLv = unlockLv

    local itemJo = ItemDic.instance():getItemCfgWithId(itemid)

    self.icon = self.transform:Find("img"):GetComponent("Image")
    self.num = self.transform:Find("num"):GetComponent("Text")
    self.lock = self.transform:Find("lock").gameObject
    self.got = self.transform:Find("get").gameObject

    if itemJo then
        self.icon.sprite = DD.SkillAtlas[itemJo.icon]
    end

    self.num.text = count

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function()
        InfoBox:ShowContentBig(self.itemId)
    end)

    self:refreshState()
    return self
end

function FundItem:refreshState()
    self.lock:SetActive(false)
    self.got:SetActive(false)

    if GBIns:getLv() < self.unlockLv then
        self.lock:SetActive(true)
        self.got:SetActive(false)
    else
        if self.isFree then
            if GBIns:isFreeFundGot(self.fundId) then
                self.got:SetActive(true)
            end
        else
            local Shop = GBIns:getShop(7)
            local stock_id = tonumber(Shop[1].stock_id) 
            if not GBIns:hadBought(stock_id) then
                self.lock:SetActive(true)
            else
                if GBIns:IsGetFundLv(self.fundId) then
                    self.got:SetActive(true)
                end
            end
        end
    end
end

return FundItem

local AsyncUI = require("Utils.AsyncUI")
local EventShopItem = {}

EventShopItem.__index = EventShopItem

local SimpleItem = import("..Bag.SimpleItem")
local ItemDic = import("Config.ItemDic")
local MultShopBoxLayer=import("..TwoStageBox.MultShopBoxLayer")


function EventShopItem:New(go, afterbuy)
    local self = {}
    setmetatable(self, EventShopItem)

    self.AfterBuy = afterbuy
    self.gameObject = go
    self.transform = self.gameObject.transform
    local tr = self.transform

    self.go_redpoint = tr:Find("redpoint").gameObject
    self.go_redpoint:SetActive(false)

    self.go_clear = tr:Find("clear").gameObject
    self.go_clear:SetActive(false)

    self.Chance = tr:Find("content/times"):GetComponent("Text")
    self.Name = tr:Find("content/name"):GetComponent("Text")
    self.Num = tr:Find("content/num"):GetComponent("Text")
    self.Price = tr:Find("content/price"):GetComponent("Text")

    self.go_recom = tr:Find("content/recom").gameObject;
    self.go_recom:SetActive(false)

    self.Icon = tr:Find("content/img"):GetComponent("Image")
    self.PriceIcon = tr:Find("content/priceicon"):GetComponent("Image")

    local buyBtn =
        tr:Find("BuyBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBuyBtnClick()
        end
    )
    self.ItemPriceID = 0
    self.ItemPrice = 0

    self.shopStokId = 0
    self.shopId = 0
    self.purchaseId = 0
    self.purchaseCount = 0
    return self
end

--[[
    PJ:商店配置
    PJ: {
        cost:[id:count,```]
        id:int
        limit_num:int
        limit_type: int
        reward: [id:count, ```]
        title: string
    },
]]
function EventShopItem:SetItem(PJ)
    self.PJ = PJ
    self.Name.text = PJ.title
    local reward = {}
    for k, v in pairs(PJ.reward) do
        reward.id = tonumber(k)
        reward.count = tonumber(v)
    end

    local cost = {}
    for k, v in pairs(PJ.cost) do
        cost.id = tonumber(k)
        cost.count = tonumber(v)
    end

    local itJo = ItemDic.instance():getItemCfgWithId(reward.id)
    if DD.SkillAtlas:ContainsKey(itJo.icon) then
        self.Icon.sprite = DD.SkillAtlas:get_Item(itJo.icon)
    --self.Icon:SetNativeSize() ;
    end
    self.purchaseId = PJ.id
    local limit = PJ.limit_num
    local buyCnt = GBIns:getInvCntByIdAndLimitType(PJ.id, PJ.limit_type)
    local leftTime = PJ.limit_num - buyCnt

    if PJ.limit_type == 0 then
        self.Chance.text = ""
    elseif PJ.limit_type == 1 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. limit
        self.Chance.text = string.format(GetUITransTex(10145), tt)
    elseif PJ.limit_type == 2 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. limit
        self.Chance.text = string.format(GetUITransTex(10146), tt)
    elseif PJ.limit_type == 3 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. limit
        self.Chance.text = string.format(GetUITransTex(10147), tt)
    elseif PJ.limit_type == 4 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. limit
        self.Chance.text = string.format(GetUITransTex(10146), tt)
    elseif PJ.limit_type == 5 then
        self.Chance.text = GetUITransTex(10191) .. ":<color=#00ff00>" .. leftTime .. "</color>/" .. limit
    end

    self.leftNum=leftTime;--剩余数量

    self.Num.text = "x  " .. reward.count --获得几个
    self.purchaseCount = reward.count
    --无限购买次数
    self.go_redpoint:SetActive(false)
    if limit == 0 then
        self.go_clear:SetActive(false)
    else
        if (leftTime <= 0) then
            self.go_clear:SetActive(true)
        else
            self.go_clear:SetActive(false)
            if cost.count==0 then
                self.go_redpoint:SetActive(true)
            end
        end
    end

    if self.PJ.sort~= nil then
        self.go_recom:SetActive(self.PJ.sort>0)
    else
        self.go_recom:SetActive(false)
    end

    --价格
    --print(PJ.Cost)

    local iconT = ItemDic.instance():getItemCfgWithId(cost.id)
    local icon = iconT.icon
    if DD.SkillAtlas:ContainsKey(icon) then
        self.PriceIcon.sprite = DD.SkillAtlas:get_Item(icon)
    --self.PriceIcon:SetNativeSize() ;
    end

    self.Price.text = cost.count

    self.ItemPriceID = cost.id
    self.ItemPrice = cost.count
end

function EventShopItem:onBuyBtnClick()
    return AsyncUI.run(function()
    if self.go_clear.activeSelf then
        return
    end

    local reward = {}
    for k, v in pairs(self.PJ.reward) do
        reward.id = tonumber(k)
        reward.count = tonumber(v)
    end

    local cost = {}
    for k, v in pairs(self.PJ.cost) do
        cost.id = tonumber(k)
        cost.count = tonumber(v)
    end

    local MultShopBox= AsyncUI.new(MultShopBoxLayer);
    MultShopBox:ShowContent({reward = reward, cost = cost},self.leftNum, function(buycount)
        if not GBIns:isItemEnough(cost.id, cost.count) then
            return
        end

        GBIns:buyInvestigateItem(
            self.purchaseId,buycount,
            function(data)
                if data~= nil then
                    PopRewardBox:ShowPopItems(data)
                end
                self.AfterBuy()
            end,
            function()
            end
        )
    end)

    end)
end

return EventShopItem

local BossShopItem = {}

BossShopItem.__index = BossShopItem

local PurchaseConfig = import("Config.PurchaseConfig")
local ItemDic = require "Config.ItemDic"
local SimpleItem = import("..Bag.SimpleItem")

function BossShopItem:New(transform, onClick)
    local self = {}
    setmetatable(self, BossShopItem)

    self.onClick = onClick

    self.transform = transform
    self.gameObject = transform.gameObject

    self.Item = Util.FindChild(self.transform, "SmallItem")

    self.BuyCover = Util.FindChild(self.transform, "BuyCover").gameObject
    self.BuyCover:SetActive(false)

    self.coverTxt = self.transform:Find("BuyCover/b/t1"):GetComponent("Text")

    self.Chance = Util.FindChild(self.transform, "times"):GetComponent("Text")

    self.Price = Util.FindChild(self.transform, "price"):GetComponent("Text")
    self.Priceicon = Util.FindChild(self.transform, "priceicon"):GetComponent("Image")

    self.limit = self.transform:Find("limit").gameObject

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onClick ~= nil then
                if self:checkCanBuy() then
                    self.onClick(self)
                end
            end
        end
    )
    return self
end

function BossShopItem:refreshMe(data)
    self.data = data

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)

    --总积分
    local myGLv =GBIns.boss_score or 0


    local limitLv = tonumber(cfg.par) or 0

    self.itemId = data.stock_id

    local item = cfg.Items[1]
    local itemid = item.id
    local count = item.count
    local bi = SimpleItem:SetItem(self.Item, count, itemid)

    --logError(itemid);
    local IJO = ItemDic.instance():getItemCfgWithId(cfg.Costs[1].id)
    if IJO then
        self.Priceicon.gameObject:SetActive(true)
        self.Priceicon.sprite = DD.SkillAtlas[IJO.icon]
        self.Price.text = cfg.Costs[1].count
    else
        self.Priceicon.gameObject:SetActive(false)
        self.Priceicon.sprite = nil
        self.Price.text = ""
    end

    --随关卡解锁
    local isUnlock = myGLv >= limitLv
    self.BuyCover:SetActive(not isUnlock)
    self.coverTxt.text =string.format( GetUITransTex(11026),limitLv );

    local leftTime = 0
    -- local shopStock = GBIns:getShop
    if cfg.times == nil or cfg.times == 0 then
        --无购买次数限制
        self.limit:SetActive(false)
    else
        self.limit:SetActive(true)
        leftTime = cfg.times - self.data.buy_cnt
        if isUnlock then
            if leftTime <= 0 then
                self.BuyCover:SetActive(true)
                self.coverTxt.text = GetUITransTex(10727)
            else
                self.BuyCover:SetActive(false)
            end
        end
    end

    if leftTime < 0 then
        leftTime = 0
    end

    if cfg.stock == 0 or cfg.stock == nil then
        self.Chance.text = ""
    elseif cfg.stock == 1 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10145), tt)
    elseif cfg.stock == 2 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10146), tt)
    elseif cfg.stock == 3 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10147), tt)
    elseif cfg.stock == 4 then
        local tt = "<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times
        self.Chance.text = string.format(GetUITransTex(10148), tt)
    elseif cfg.stock == 5 then
        self.Chance.text = GetUITransTex(10191) .. ":<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times
    end
end

function BossShopItem:checkCanBuy()
    local cfg = PurchaseConfig.instance():getItemCfgWithId(self.data.stock_id)
    if cfg then
        local myGLv = GBIns.boss_score or 0
        local limitLv = tonumber(cfg.par) or 0

        if myGLv < limitLv then
            return false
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

return BossShopItem

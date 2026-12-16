local GoldItem = {}


GoldItem.__index = GoldItem

local ItemDic = require "Config.ItemDic"
local SimpleItem = import ("..Bag.SimpleItem");
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")

function GoldItem:init( )
    if self.isInited then
        return
    end

    self.Item = Util.FindChild(self.transform ,"SmallItem")
    
    -- self.select = Util.FindChild(self.transform ,"selected").gameObject
    -- self.select:SetActive(false)

    self.BuyCover = Util.FindChild(self.transform ,"BuyCover").gameObject
    self.BuyCover:SetActive(false)

    self.coverTxt = self.transform:Find("BuyCover/b/t1"):GetComponent("Text")

    self.Chance = Util.FindChild(self.transform ,"times"):GetComponent("Text")

    self.Price = Util.FindChild(self.transform ,"price"):GetComponent("Text")
    self.Priceicon = Util.FindChild(self.transform ,"priceicon"):GetComponent("Image")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        if self.onClick ~= nil then
            if self:checkCanBuy() then
                self.onClick(self)
            else
                print("You can't buy it" .. self.itemId)
            end
        end
    end);

    self.isInited = true
end

function GoldItem:SetItem(tr, data, unlockCond)
    local self = {};    
    setmetatable(self, GoldItem);
    self.transform = tr;
    self.gameObject = tr.gameObject
    self.unlockCond = tonumber(unlockCond)

    self:init()

    self:refreshMe(data)

    return self;
end

function GoldItem:setClickEvent(func)
    self.onClick = func
end

function GoldItem:refreshMe(data)
    self.data = data
    self.itemId = data.stock_id;

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
    
    local item = cfg.Items[1]
    local itemid = item.id
    local count = item.count
    local bi = SimpleItem:SetItem(self.Item, count, itemid);  


    local IJO = ItemDic.instance():getItemCfgWithId(cfg.Costs[1].id);
    self.Priceicon.sprite = DD.SkillAtlas[IJO.icon]
    self.Price.text = cfg.Costs[1].count;

    --随关卡解锁
    local isUnlock = true
    if tonumber(cfg.unlock_type) == 2 then
        if GBIns:IsStageDone(self.unlockCond) then
            isUnlock = false
            self.BuyCover:SetActive(true)
            local stageCfg = StageConfig.instance():getCfgWithId(self.unlockCond)
            local ch = math.floor(tonumber(self.unlockCond)/100)
            local st = tonumber(self.unlockCond)%100
            self.coverTxt.text = string.format(GetUITransTex(10744), ch .."-" .. st) 
        else
            isUnlock = true
            self.BuyCover:SetActive(false)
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
        self.Chance.text = "";
    elseif cfg.stock == 1 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times;
        self.Chance.text =string.format( GetUITransTex(10145),tt) ;
    elseif cfg.stock == 2 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times;
        self.Chance.text = string.format( GetUITransTex(10146),tt) ;
    elseif cfg.stock == 3 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times;
        self.Chance.text = string.format( GetUITransTex(10147),tt) ;
    elseif cfg.stock == 4 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times;
        self.Chance.text = string.format( GetUITransTex(10148),tt) ;
    elseif cfg.stock == 5 then
        self.Chance.text = GetUITransTex(10191)..":<color=#00ff00>" .. leftTime .. "</color>/" .. cfg.times;
    end
end

function GoldItem:MakeSelect(b)
    -- self.select:SetActive(b)
end

function GoldItem:checkCanBuy()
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

return GoldItem
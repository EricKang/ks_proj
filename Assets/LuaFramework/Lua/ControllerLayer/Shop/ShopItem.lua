local ShopItem = {
}

ShopItem.__index = ShopItem;

local User = require "Entity.User"

local ItemDic = require "Config.ItemDic"
local PurchaseDic = require "Config.PurchaseConfig"
local QuestJoDic = require "Config.QuestConfig"

function ShopItem:Init() 
    self.Icon = Util.FindChild(self.transform ,"img"):GetComponent("Image")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.Newbuy = Util.FindChild(self.transform ,"new").gameObject;
    self.Newbuy:SetActive(false);
    self.Num = Util.FindChild(self.transform ,"num"):GetComponent("Text")
    self.Price = Util.FindChild(self.transform ,"price"):GetComponent("Text")
    self.Chance = Util.FindChild(self.transform ,"times"):GetComponent("Text")
    self.Priceicon = Util.FindChild(self.transform ,"priceicon"):GetComponent("Image")

    self.go_select = Util.FindChild(self.transform ,"select").gameObject;
    self.go_null = Util.FindChild(self.transform ,"clear").gameObject;

    -- self.tbg = Util.FindChild(self.transform ,"tbg").gameObject;

    self.Count =Util.FindChild(self.transform ,"num"):GetComponent("Text")
    self.Name =Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.Icon =Util.FindChild(self.transform ,"img"):GetComponent("Image")

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end);
    end
end

function ShopItem:SetItem(Transform, _ShopStock, onClick, onLongPress)
    local self = {}; 
    setmetatable(self, ShopItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.onLongPress = onLongPress;
    self.ItemId = _ShopStock.stock_id;
    self.ShopStock = _ShopStock

    self:Init();
    
    if self.ItemId == 0 then
        return self;
    end

    self.PJO = PurchaseDic.instance():getItemCfgWithId(self.ItemId);

    self.go_select:SetActive(false);
    self.go_null:SetActive(false);

    self.Name.text = self.PJO.name;
    
    self.IJo = ItemDic.instance():getItemCfgWithId(self.PJO.Items[1].id);
    self.Desc = "<color=#ff0>" .. self.IJo.name .. ":</color>" .. self.IJo.desc;

    self.Icon.sprite = DD.SkillAtlas[self.PJO.icon]

    local leftTime = 0
     --无限购买次数
     if self.PJO.times == nil or self.PJO.times == 0 then
        self.go_select:SetActive(true);
        self.go_null:SetActive(false);
    else
        leftTime = self.PJO.times - self.ShopStock.buy_cnt;
        if leftTime <= 0 then
            self.go_select:SetActive(false);
            self.go_null:SetActive(true);
        else 
            self.go_select:SetActive(true);
            self.go_null:SetActive(false);
        end
    end
    
    if leftTime<0 then
        leftTime=0;
    end


    -- self.tbg:SetActive(true)
    if self.PJO.stock == 0 or self.PJO.stock == nil then
        self.Chance.text = "";
        -- self.tbg:SetActive(false)
    elseif self.PJO.stock == 1 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. self.PJO.times;
        self.Chance.text =string.format( GetUITransTex(10145),tt) ;
    elseif self.PJO.stock == 2 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. self.PJO.times;
        self.Chance.text = string.format( GetUITransTex(10146),tt) ;
    elseif self.PJO.stock == 3 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. self.PJO.times;
        self.Chance.text = string.format( GetUITransTex(10147),tt) ;
    elseif self.PJO.stock == 4 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. self.PJO.times;
        self.Chance.text = string.format( GetUITransTex(10148),tt) ;
    elseif self.PJO.stock == 5 then
        self.Chance.text = GetUITransTex(10191)..":<color=#00ff00>" .. leftTime .. "</color>/" .. self.PJO.times;
    end

    if self.PJO.show_unit ~= nil then
        self.Num.text = "x  " .. self.PJO.show_unit;--获得几个
    end

    --人名币
    if self.PJO.cost_pay ~= nil then
        self.IsRmb = true;
        self.Priceicon.gameObject:SetActive(false);
        self.Price.text = CASHTAG .. self.PJO.cost_pay;
        self.ItemPrice = self.PJO.cost_pay;

        --local Pdic = PurchaseDic.instance()

        --for k,v in pairs(Pdic.cfgs) do
            if self.PJO.shop_id == 2 then
                if not GBIns:IsFirstBuy(self.PJO.id) then
                    self.Chance.text = "";
                    self.Newbuy:SetActive(false);
                    -- self.tbg:SetActive(false)
                else
                    self.Chance.text = GetUITransTex(10196);
                    self.Newbuy:SetActive(true);
                    -- self.tbg:SetActive(true)
                end
            end
        --end
    else
        self.IsRmb = false;
        self.Priceicon.gameObject:SetActive(true);
        local IJO = ItemDic.instance():getItemCfgWithId(self.PJO.Costs[1].id);
        self.Priceicon.sprite = DD.SkillAtlas[IJO.icon]
        self.Price.text = self.PJO.Costs[1].count;
        self.ItemPriceID = self.PJO.Costs[1].id;
        self.ItemPrice = self.PJO.Costs[1].count;
    end

    self.go_select.gameObject:SetActive(false)

    self.gameObject:SetActive(true)

    return self; 
end

function ShopItem:setClickEvent(func)
    self.onClick = func;
end

function ShopItem:checkCanBuy()
    local cfg = PurchaseDic.instance():getItemCfgWithId(self.ItemId)
    if cfg then
        if tonumber(cfg.unlock_type) == 2 then
            if GBIns:IsStageDone(cfg.unlock_cond) then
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

function ShopItem:MakeSelect(_bool)
    self.go_select.gameObject:SetActive(_bool)
end

return ShopItem
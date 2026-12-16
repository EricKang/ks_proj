local NewLvUpFundItem = {
}

NewLvUpFundItem.__index = NewLvUpFundItem;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local SimpleItem = import ("..Bag.SimpleItem");
local FundItem = import(".FundItem")

function NewLvUpFundItem:Init()
    self.Title = Util.FindChild(self.transform ,"title"):GetComponent("Text")

    self.Item = Util.FindChild(self.transform ,"item")
    self.Item.gameObject:SetActive(false)

    self.lvTxt = Util.FindChild(self.transform, "lv"):GetComponent("Text")
    
    self.select = Util.FindChild(self.transform ,"selected").gameObject
    self.select:SetActive(false)

    self.BuyCover = Util.FindChild(self.transform ,"BuyCover").gameObject
    self.BuyCover:SetActive(false)

    self.payItemRoot = self.transform:Find("itemroot")

    self.btnBuy = self.transform:Find("btnBuy").gameObject
    self.btnCant = self.transform:Find("btnCant").gameObject
    self.btnGet = self.transform:Find("btnGet").gameObject
    self.cantTxt = self.btnCant.transform:Find("Text"):GetComponent("Text")

    self.btnGet:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.onClick(self)
    end);

    self.btnBuy:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.onBuyClick(self)
    end);
end

function NewLvUpFundItem:SetItem(Transform, _JiJin, onClick, onBuyClick)
    local self = {}; 
    setmetatable(self, NewLvUpFundItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.onBuyClick = onBuyClick
    self.JiJin = _JiJin;
    self.ItemId = _JiJin.id;

    self:Init();

    self.Title.text = self.JiJin.name;

    local freeItems = self.JiJin.free_rewards or {};
    local payItems = self.JiJin.rewards or {}

    self.lvTxt.text = self.JiJin.lv

    self.rewardItems = {}
    for k,v in pairs(freeItems) do
        local fd = FundItem:New(self.Item.gameObject, v, tonumber(k), true, self.JiJin.lv, self.ItemId)
        self.Item.gameObject:SetActive(true)
        table.insert(self.rewardItems, fd)
        -- local bi = SimpleItem:SetItem(self.Item, v, tonumber(k),function (_bi)
        --     self.onClick(self)
        -- end,function (_bi)
        --     local itemJo = ItemDic.instance():getItemCfgWithId(tonumber(k));
        --     local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
        --     InfoBox:ShowContent(txt, _bi.transform.position)
        -- end);  
    end

    for i = 1, self.payItemRoot.childCount do
        destroy(self.payItemRoot:GetChild(i - 1).gameObject)
    end

    for k, v in pairs(payItems) do
        local go = newObject(self.Item.gameObject)
        go:SetActive(true)
        go.transform:SetParent(self.payItemRoot)
        go.transform.localPosition = Vector3(0, 0, 0)
        go.transform.localScale = Vector3(1, 1, 1)
        local fd = FundItem:New(go, v, tonumber(k), false, self.JiJin.lv, self.ItemId)
        table.insert(self.rewardItems, fd)
    end

    self:refreshState();

    return self; 
end

function NewLvUpFundItem:refreshState()
    for k, v in pairs(self.rewardItems) do
        v:refreshState()
    end

    self.btnGet:SetActive(false)
    self.btnCant:SetActive(false)
    self.btnBuy:SetActive(false)
    self.BuyCover:SetActive(false)

    local Shop = GBIns:getShop(7)
    local stock_id = tonumber(Shop[1].stock_id) 

    local isBuy = GBIns:hadBought(stock_id)
    local unlockLv = self.JiJin.lv

    self.CanGet = false

    if GBIns.lv < unlockLv then
        self.btnCant:SetActive(true)
        self.cantTxt.text = GetUITransTex(10028)
    else
        if isBuy then
            if GBIns:isFreeFundGot(self.ItemId) and GBIns:IsGetFundLv(self.ItemId) then
                self.btnCant:SetActive(true)
                self.cantTxt.text = GetUITransTex(10027)
            else
                self.btnGet:SetActive(true)
                self.CanGet = true
            end
        else
            if GBIns:isFreeFundGot(self.ItemId) then
                self.btnBuy:SetActive(true)
            else
                self.btnGet:SetActive(true)
                self.CanGet = true
            end
        end
    end
end

function NewLvUpFundItem:MakeSelect(_bool)
    -- self.select.gameObject:SetActive(_bool)
end


return NewLvUpFundItem
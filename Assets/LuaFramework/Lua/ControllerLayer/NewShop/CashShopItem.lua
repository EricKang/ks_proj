local CashShopItem = {}

CashShopItem.__index = CashShopItem

local ItemDic = require "Config.ItemDic"
local SimpleItem = import("..Bag.SimpleItem")
local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = import("Config.ShopConfig")
local StageConfig = import("Config.StageConfig")
local JunlingPacket = import("ControllerLayer.Cash.JunlingPacket")
local ActiveConfig = import("Config.ActiveConfig")

function CashShopItem:Init()
    if self.isInited then
        return
    end

    self.isInited = true

    self.icon = self.transform:Find("img"):GetComponent("Image")
    self.name = self.transform:Find("name"):GetComponent("Text")

    self.Price = Util.FindChild(self.transform, "price"):GetComponent("Text")

    self.Newbuy = self.transform:Find("new").gameObject
    self.Chance= self.transform:Find("new/t"):GetComponent("Text")
    self.moneyTag = self.transform:Find("money"):GetComponent("Text")   
    self.moneyTag.text = CASHTAG
 
    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.onClick(self)
        end
    )

    if isENChannel() then
        self.tr_price =  Util.FindChild(self.transform, "price")
        self.tr_price.transform.localPosition = Vector3(36.3,-106.6,0)
        self.tr_money = self.transform:Find("money")
        self.tr_money.transform.localPosition = Vector3(-50.7,-107,0)
        self.moneyTag.fontSize = 22
   
        self.PT = self.transform:Find("PT")
        self.PT_num = self.PT:Find("num"):GetComponent("Text")
      
    end

    self.gameObject:SetActive(true)
end

function CashShopItem:New(tr, onclick)
    local self = {}
    setmetatable(self, CashShopItem)
    self.transform = tr
    self.gameObject = tr.gameObject
    self:setClickEvent(onclick)

    self:Init()

    return self
end

function CashShopItem:refreshMe(data)

    self.data = data
    self.ItemId = data.stock_id
    self.itype = 0

    local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
    self.PJO = cfg

    self.icon.sprite = DD.SkillAtlas[cfg.icon]
    self.name.text = cfg.name
    self.Price.text =  cfg.cost_pay

    if self.PT~=nil then
        self.PT.gameObject:SetActive(false);
        if cfg.open ~=nil or  cfg.close ~=nil then
            if  ActiveConfig:isActiveOpen(ActiveEnum.ALLCHARGE)  then
                self.PT.gameObject:SetActive(true);
                self.PT_num.text = cfg.cost_pay
             end
        end
  
    end


    if not GBIns:IsFirstBuy(self.PJO.id) then
        self.Chance.text = "";
        self.Newbuy:SetActive(false);
        -- self.tbg:SetActive(false)
    else
        self.Chance.text = GetUITransTex(10195);
        self.Newbuy:SetActive(true);
        -- self.tbg:SetActive(true)
    end
end

function CashShopItem:setClickEvent(func)
    self.onClick = func
end

return CashShopItem

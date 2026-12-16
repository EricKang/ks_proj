local LvupFundPanel = {}

local LuaResManager = require("Utils.LuaResManager");
local PurchaseConfig = require "Config.PurchaseConfig"
local ActiveConfig = import("Config.ActiveConfig")
local NewLvUpFundItem = import (".NewLvUpFundItem");
local LvUpFundItem = import (".LvUpFundItem");
local LvFundBuyBox = import("ControllerLayer.TwoStageBox.LvFundBuyBox")

LvupFundPanel.__index = LvupFundPanel

function LvupFundPanel:New(transform) 
    local self = {};    
    setmetatable(self, LvupFundPanel);

    self.transform = transform
    self.gameObject = transform.gameObject

    self.LvUpFundItems = {};
    self.tr_LvUpFundRoot = Util.FindChild(self.transform,"LvUpFundList")
    local tr = Util.FindChild(self.transform,"LvUpFundItem")
    if tr then
        self.LvUpFund_Item = tr.gameObject;
    end
    if self.LvUpFund_Item == nil then
        LuaResManager:loadRes("Cash",'LvUpFundItem'  ,function ( _prefab )
            self.LvUpFund_Item = newObject(_prefab);
        end);
    end
    self.LvUpFund_Item.transform:SetParent(self.tr_LvUpFundRoot.transform);
    self.LvUpFund_Item:SetActive(false);

    self.BuyLvUpFund = Util.FindChild(self.transform,"LvUpFundBuyBtn")
    self.BuyLvUpFund:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnLvUpFundBuy()
    end);

    self.CantLvUpFundBtn = Util.FindChild(self.transform,"CantLvUpFundBtn")
    self.CantLvUpFundBtn:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        PopBox:ShowPopID(20084)
    end);
    self.CantLvUpFundBtn.gameObject:SetActive(false)

    self.LvUpFundText =  Util.FindChild(self.BuyLvUpFund.transform,"t"):GetComponent("Text")
    self.LvUpFundDescText =  Util.FindChild(self.transform,"botInfo/info"):GetComponent("Text")

    self.SCView_LvUpFund = self.tr_LvUpFundRoot:GetComponent("SuperScrollViewController");

    self.LvUpFundText.text = GetUITransTex(10136)

    return self;
end

function LvupFundPanel:Show(b)
    self.gameObject:SetActive(b)
end

--刷新基金
function LvupFundPanel:RefeshLvUpFund()
    -- self.BuyLvUpFund.gameObject:SetActive(false);
    -- self.CantLvUpFundBtn.gameObject:SetActive(false);
    self:GetLvUpFundList();

    self.SCView_LvUpFund:NewScroll(self.LvUpFund_Item,#self.ShowList_LvUpFund , function (Tr_item , _ItemId)
        self:OnRefeshLvUpFund(Tr_item, _ItemId + 1)
    end);
end

--刷新基金(不删除原有基金,切Tag的时候用)
function LvupFundPanel:ContiRefeshLvUpFund()
    self:GetLvUpFundList();
    self.SCView_LvUpFund:ContinueScroll(#self.ShowList_LvUpFund);
end

--刷新单个基金
function LvupFundPanel:OnRefeshLvUpFund(_transform, ID)
    local mi = NewLvUpFundItem:SetItem(_transform, self.ShowList_LvUpFund[ID],function (_mi)
            self:OnLvUpFundItemClick(_mi);
        end, handler(self, self.OnLvUpFundBuy));

    table.insert(self.LvUpFundItems, mi);
end

--从表里拿基金
function LvupFundPanel:GetLvUpFundList()
    self.ShowList_LvUpFund = {};
    self.LvUpFundItems = {};

    local JinjinInfo = ActiveConfig:getJiJinCfg()

    for k,v in pairs(JinjinInfo.cfgs) do
        table.insert(self.ShowList_LvUpFund,v);
    end

    self.LvUpFundDescText.text = JinjinInfo.desc

    --按ID排序
    table.sort(self.ShowList_LvUpFund, function(a,b)
        return a.lv < b.lv
    end)

    --判断背包是否有基金
    local Shop = GBIns:getShop(7)
    local stock_id = tonumber(Shop[1].stock_id) 
    if not GBIns:hadBought(stock_id) then
        self.MJO =  PurchaseConfig.instance():getItemCfgWithId(stock_id)
        if self.MJO then
            --self.LvUpFundText.text = GetUITransTex(10136).." "..CASHTAG..(self.MJO.cost_pay or 0);

            self.LvUpFundText.text = ""..CASHTAG..(self.MJO.cost_pay or 0);
        end
        self.BuyLvUpFund:GetComponent("JButton").enabled = true
        -- self.BuyLvUpFund.gameObject:SetActive(true);
    else
        self.LvUpFundText.text = GetUITransTex(10653)
        self.BuyLvUpFund:GetComponent("JButton").enabled = false
        -- self.BuyLvUpFund.gameObject:SetActive(false);
    end


end

--点击单个基金
function LvupFundPanel:OnLvUpFundItemClick(_bi)
    -- for i,v in ipairs(self.LvUpFundItems) do
    --     v:MakeSelect(false)
    -- end
    -- _bi:MakeSelect(true)

    -- self.SelectLvUpFundNow = _bi

    if _bi.CanGet then
        GBIns:GetFundLv(_bi.ItemId , function (  )
            self:ContiRefeshLvUpFund()
        end,function (  )
            
        end)
    end
end

--基金购买/领取
function LvupFundPanel:OnLvUpFundBuy()
    local Shop = GBIns:getShop(7)
    local stock_id = tonumber(Shop[1].stock_id)
    if not GBIns:hadBought(stock_id) then
        LvFundBuyBox:New(function()
            GBIns:buyRMBItem(stock_id ,function (  )
                self:BuyFail()  
            end)
        end)
    end
end

function LvupFundPanel:onPayServerMsg()
    self:ContiRefeshLvUpFund()
    -- if self.SelectLvUpFundNow == nil then
    --     self.SelectLvUpFundNow = self.LvUpFundItems[1]
    -- end
    -- self:OnLvUpFundItemClick(self.SelectLvUpFundNow)
end

--购买失败
function LvupFundPanel:BuyFail()
    PopBox:ShowPopID(20120)
end

return LvupFundPanel
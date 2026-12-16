local GrowUpPanel = {}


GrowUpPanel.__index = GrowUpPanel

local ChengzhangItem = import (".ChengzhangItem");
local PurchaseConfig = require "Config.PurchaseConfig"
local ActiveConfig = import("Config.ActiveConfig")
local ItemDic = require "Config.ItemDic"

function GrowUpPanel:New(transform) 
    local self = {};    
    setmetatable(self, GrowUpPanel);
    self.gameObject = transform.gameObject
    self.transform = transform

    self.ChengzhangItems = {};
    self.tr_ChengzhangRoot = Util.FindChild(self.transform,"Mask/List");
    self.go_chengzhangItem = self.tr_ChengzhangRoot:Find("ChengzhangItem").gameObject;
    self.go_chengzhangItem:SetActive(false);
    self.SCView_Chengzhang = self.gameObject:GetComponent("SuperScrollViewController");

    return self;
end

function GrowUpPanel:RefeshChengzhang()
    self:GetChengzhangList();
    self.SCView_Chengzhang:NewScroll(self.go_chengzhangItem,#self.ShowList_Chengzhang , function (Tr_item , _ItemId)
        self:OnRefeshChengzhang(Tr_item, _ItemId + 1)
    end);
end

--刷新成长礼包(不删除原有大礼包,切Tag的时候用)
function GrowUpPanel:ContiRefeshChengzhang()
    self:GetChengzhangList();
    self.SCView_Chengzhang:ContinueScroll(#self.ShowList_Chengzhang);
end

--刷新单个成长礼包
function GrowUpPanel:OnRefeshChengzhang(_transform, ID)
    local mi = ChengzhangItem:SetItem(_transform, self.ShowList_Chengzhang[ID],function (_mi)
        self:OnChengzhangItemClick(_mi);
    end);
    table.insert(self.ChengzhangItems, mi);
end

--从表里拿成长礼包
function GrowUpPanel:GetChengzhangList()

    self.ShowList_Chengzhang = {};
    self.ChengzhangItems = {};

    
    local cfgs =  PurchaseConfig.instance().cfgs;
    for k,v in pairs(cfgs) do
        if v.shop_id == 12 then
            table.insert( self.ShowList_Chengzhang, v) 
        end
    end


    --按ID排序
    table.sort(self.ShowList_Chengzhang, function(a,b)
        return a.id < b.id
    end)
end

--点击单个成长礼包
function GrowUpPanel:OnChengzhangItemClick(_bi)
    self.SelectChengzhangNow = _bi
    
    ShopBox:ShowContent(self.SelectChengzhangNow.ItemId, 2, function ()
        self:OnChengzhangBuy()
    end)
end

--成长礼包购买
function GrowUpPanel:OnChengzhangBuy()
    if self.SelectChengzhangNow == nil then
        return;
    end
    local buy_state=self.SelectChengzhangNow:CheckState();
    if  buy_state==2 then
        PopBox:ShowPopID(20159)--礼包已购买
        return
    elseif buy_state==3 then
        PopBox:ShowPopTex(GetUITransTex(10654))--等级未达到
        return
    else
        GBIns:buyRMBItem(self.SelectChengzhangNow.ItemId,function (  )
            self:BuyFail()  
        end)
    end
end


--购买失败
function GrowUpPanel:BuyFail()
    PopBox:ShowPopID(20120)
end

return GrowUpPanel
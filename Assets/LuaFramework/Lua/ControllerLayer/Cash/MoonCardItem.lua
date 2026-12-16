local MoonCardItem = {
}

MoonCardItem.__index = MoonCardItem;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local PurchaseConfig = require "Config.PurchaseConfig"
local SimpleItem = import ("..Bag.SimpleItem");
local ActiveConfig = import("Config.ActiveConfig")
function MoonCardItem:Init()
    -- self.content = self.transform:Find("content").gameObject
    -- self.null = self.transform:Find("null").gameObject


    self.MonCard = Util.FindChild(self.transform ,"MonCard").gameObject
    self.ExMonCard = Util.FindChild(self.transform ,"ExMonCard").gameObject

    self.Day = Util.FindChild(self.transform ,"day"):GetComponent("Text")
    self.DayT = Util.FindChild(self.transform ,"dd"):GetComponent("Text")
    self.Day2 = Util.FindChild(self.transform ,"day2"):GetComponent("Text")
    self.DayT2 = Util.FindChild(self.transform ,"dd2"):GetComponent("Text")

    self.Icon = Util.FindChild(self.transform ,"icon"):GetComponent("Image")
    self.BG = Util.FindChild(self.transform ,"bg"):GetComponent("Image")
    self.BG2 = Util.FindChild(self.transform ,"bg2"):GetComponent("Image")

    self.Cost = Util.FindChild(self.transform ,"Cost"):GetComponent("Text")
    self.Title = Util.FindChild(self.transform ,"desc"):GetComponent("Text")
    self.Info = Util.FindChild(self.transform ,"info"):GetComponent("Text")
    self.GetText = Util.FindChild(self.transform ,"GetText"):GetComponent("Text")

    local offTr = Util.FindChild(self.transform ,"off")
    if offTr then
        self.offGo = offTr.gameObject
        self.offNum = offTr:Find("t"):GetComponent("Text")
    end

    
    self.select = Util.FindChild(self.transform ,"selected").gameObject
    self.select:SetActive(false)

    Util.FindChild(self.transform ,"GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnBuyClick(self)
    end);

    self.redPoint= Util.FindChild(self.transform ,"GetBtn/redPoint").gameObject
    

    self.ShowInfoBtn = Util.FindChild(self.transform ,"ShowInfoBtn").gameObject




end

--普通月卡
function MoonCardItem:SetItem(Transform, _MoonCard, onClick, OnBuyClick)
    local self = {}; 
    setmetatable(self, MoonCardItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnBuyClick = OnBuyClick;
    self.ItemID = _MoonCard.stock_id;

    self:Init();

    self.MonCard.gameObject:SetActive(true)
    self.ExMonCard.gameObject:SetActive(false)
    self.BG.gameObject:SetActive(false)
    self.BG2.gameObject:SetActive(true)

    self.MJO =  PurchaseConfig.instance():getItemCfgWithId(self.ItemID)

    self.Title.text = self.MJO.desc;
    self.Info.text = ActiveConfig.monthCfg.descr;

    

    self.IsGet = false

    if GBIns:IsBuyMoonCard(self.ItemID) then

        local leftDays=GBIns:GetMoonCardTime(self.ItemID);
        if leftDays>=1 then

            self.DayT.text = string.format( GetUITransTex(10655),tostring(GBIns:GetMoonCardTime(self.ItemID)) );
            --self.Day.text = GBIns:GetMoonCardTime(self.ItemID)
            self.Day.text = ""
            self.IsGet = true
    
            if GBIns:IsRewMoonCard(self.ItemID) then
                self.GetText.text = GetUITransTex(10027)
                self.redPoint:SetActive(false);
            else
                self.GetText.text = GetUITransTex(10137)
                self.redPoint:SetActive(true);
            end
        else
            self.DayT.text = string.format( GetUITransTex(10656),"30");
            --self.Day.text = 30
            self.Day.text = "";
    
            self.redPoint:SetActive(false);
            self.GetText.text = GetUITransTex(10136)
        end



    else
        self.DayT.text = string.format( GetUITransTex(10656),"30");
        --self.Day.text = 30
        self.Day.text = "";

        self.redPoint:SetActive(false);
        self.GetText.text = GetUITransTex(10136)
    end
    

    for i=1,#self.MJO.Items do


        --更新图标
        local itemJo =ItemDic.instance():getItemCfgWithId(tonumber(self.MJO.Items[i].id));
        self.Icon.sprite= DD.SkillAtlas:get_Item(itemJo.icon)
    end
	

    self.Cost.text = CASHTAG .. self.MJO.cost_pay;
    self.ShowInfoBtn:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onClick(self)
    end);

    if self.offGo ~= nil then
        if self.MJO.originalId ~= nil then
            local orgCfg = PurchaseConfig.instance():getItemCfgWithId(self.MJO.originalId)
            local orgPrice = orgCfg.cost_pay
            local offCount = 1 - self.MJO.cost_pay/orgPrice
            self.offNum.text = math.ceil(offCount * 100) .. "%"
            self.offGo:SetActive(true)
        else
            self.offGo:SetActive(false)
        end
    end


    return self; 
end




--特权月卡
function MoonCardItem:SetExItem(Transform, _ItemID, onClick, OnBuyClick)
    local self = {}; 
    setmetatable(self, MoonCardItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnBuyClick = OnBuyClick;
    self.Item = _ItemID;
    self.ItemID = _ItemID.stock_id;

    self:Init();

    self.MonCard.gameObject:SetActive(false)
    self.ExMonCard.gameObject:SetActive(true)
    self.BG.gameObject:SetActive(true)
    self.BG2.gameObject:SetActive(false)

    self.MJO =  PurchaseConfig.instance():getItemCfgWithId(self.ItemID)
    
    -- self.Name.text = self.MJO.name

    self.IsGet = false
    if GBIns:IsBuyMoonCard(self.ItemID) then
        self.GetText.text = GetUITransTex(10653)
        self.DayT2.text = string.format( GetUITransTex(10655),tostring(GBIns:GetMoonCardTime(self.ItemID)) );
        

        --self.Day2.text = GBIns:GetMoonCardTime(self.ItemID)
        self.Day2.text ="";

        self.IsGet = true 
    else
        self.GetText.text = GetUITransTex(10136)

        self.DayT2.text = string.format( GetUITransTex(10655),"30");
        
        --self.Day2.text = "30";
        self.Day2.text ="";
    end

    self.BG.sprite = DD.Atlas:get_Item("ExMoon" .. _ItemID.stock_id);
    self.BG:SetNativeSize() 

    self.ShowInfoBtn:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onClick(self)
    end);
    
    return self; 
end

function MoonCardItem:MakeSelect(_bool)
    
end

return MoonCardItem
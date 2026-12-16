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

    self.Icon1 = Util.FindChild(self.transform ,"icon1"):GetComponent("Image")
    self.Icon2 = Util.FindChild(self.transform ,"icon2"):GetComponent("Image")
    self.Num1 = Util.FindChild(self.transform ,"num1"):GetComponent("Text")
    self.Num2 = Util.FindChild(self.transform ,"num2"):GetComponent("Text")
    self.T1 = Util.FindChild(self.transform ,"ttt1").gameObject
    self.T2 = Util.FindChild(self.transform ,"ttt2").gameObject

    self.BG = Util.FindChild(self.transform ,"bg"):GetComponent("Image")
    self.BG2 = Util.FindChild(self.transform ,"bg2"):GetComponent("Image")

    self.Cost = Util.FindChild(self.transform ,"Cost"):GetComponent("Text")
    self.Cost1 = Util.FindChild(self.transform ,"Cost1"):GetComponent("Text")
    self.Cost2 = Util.FindChild(self.transform ,"Cost2"):GetComponent("Text")
    self.Title = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.GetText = Util.FindChild(self.transform ,"GetText"):GetComponent("Text")


    local offTr = Util.FindChild(self.transform ,"off")
    self.offGo = offTr.gameObject


    
    self.select = Util.FindChild(self.transform ,"selected").gameObject
    self.select:SetActive(false)

    Util.FindChild(self.transform ,"GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnBuyClick(self)
    end);

    self.redPoint= Util.FindChild(self.transform ,"GetBtn/redPoint").gameObject
    
    self.go_GetBtn=Util.FindChild(self.transform ,"GetBtn").gameObject;


    self.ShowInfoBtn = Util.FindChild(self.transform ,"ShowInfoBtn").gameObject

    --英文版适配
    if isENChannel() then
        self.tr_Cost =  Util.FindChild(self.transform ,"Cost")
        self.tr_Cost.transform.localPosition = Vector3(-16.1,22.5,0)
        self.Cost.fontSize = 30
        if getCurrentLan() == "English" then
            self.rect_buyBtn = self.transform:Find("content/ShowInfoBtn/Buybtnbg"):GetComponent("RectTransform")
            self.rect_buyBtn.sizeDelta = Vector2(self.rect_buyBtn.sizeDelta.x+10,self.rect_buyBtn.sizeDelta.y)
        end
        self.xianshi = Util.FindChild(self.transform ,"xianshi")
        self.pt_num = self.xianshi:Find("num"):GetComponent("Text")
    end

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

    self.Title.text = self.MJO.name;
    --self.Info.text = ActiveConfig.monthCfg.descr;

    

    self.IsGet = false
    if self.xianshi~=nil then
        self.xianshi.gameObject:SetActive(false);
        if self.MJO.open ~=nil or  self.MJO.close ~=nil then
            if ActiveConfig:isActiveOpen( ActiveEnum.ALLCHARGE)    then
                self.xianshi.gameObject:SetActive(true);
                self.pt_num.text = self.MJO.cost_pay
            end

        end
    
    end
    if GBIns:IsBuyMoonCard(self.ItemID) then

        self.go_GetBtn:SetActive(true);

        local leftDays=GBIns:GetMoonCardTime(self.ItemID);
        if leftDays>=1 then

            self.DayT.text = string.format( GetUITransTex(10655),tostring(GBIns:GetMoonCardTime(self.ItemID)) );
            self.Day.text = ""
            self.IsGet = true
    

            --[[领取不要了
            if GBIns:IsRewMoonCard(self.ItemID) then
                self.GetText.text = GetUITransTex(10027)
                self.redPoint:SetActive(false);
            else
                self.GetText.text = GetUITransTex(10137)
                self.redPoint:SetActive(true);
            end
            ]]

            self.redPoint:SetActive(false);
            self.GetText.text = GetUITransTex(10653)--已购买
        else
            self.DayT.text = string.format( GetUITransTex(10656),"30");
            --self.Day.text = 30
            self.Day.text = "";
    
            self.redPoint:SetActive(false);
            self.GetText.text = GetUITransTex(10136)
        end

        
        
        

    else
        self.go_GetBtn:SetActive(true);

        self.DayT.text = string.format( GetUITransTex(10656),"30");
        --self.Day.text = 30
        self.Day.text = "";

        self.redPoint:SetActive(false);
        self.GetText.text = GetUITransTex(10136)
    end

    for i=1,#self.MJO.Items do
        --更新图标
        local itemJo =ItemDic.instance():getItemCfgWithId(tonumber(self.MJO.Items[i].id));
        self["Icon"..i].sprite= DD.SkillAtlas:get_Item(itemJo.icon)
        self["Num" .. i].text="x"..self.MJO.Items[i].count
        
        self["Icon"..i].gameObject:SetActive(true)
        self["Num" .. i].gameObject:SetActive(true)
        self["T" .. i]:SetActive(true)
    end
    
    for i = #self.MJO.Items + 1 , 2 do
        self["Icon"..i].gameObject:SetActive(false)
        self["Num" .. i].gameObject:SetActive(false)
        self["T" .. i]:SetActive(false)
    end

    
    self.ShowInfoBtn:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onClick(self)
    end);


    if self.MJO.originalId ~= nil then
        local orgCfg = PurchaseConfig.instance():getItemCfgWithId(self.MJO.originalId)
        local orgPrice = orgCfg.cost_pay
        --local offCount = 1 - self.MJO.cost_pay/orgPrice
        --self.offNum.text = math.ceil(offCount * 100) .. "%"
        self.offGo:SetActive(true)
        self.Cost.text = "";
        self.Cost1.text = CASHTAG .. orgPrice;
        self.Cost2.text = CASHTAG .. self.MJO.cost_pay;
    else
        self.offGo:SetActive(false)
        if isENChannel() then
            if getCurrentLan()=="Thai" then
                self.Cost.text = CASHTAG .." ".. self.MJO.cost_pay;
            elseif getCurrentLan() == "English" then
               self.Cost.text = CASHTAG .."   ".. self.MJO.cost_pay;
            else
                self.Cost.text = CASHTAG .." ".. self.MJO.cost_pay;
            end
            
        else
            self.Cost.text = CASHTAG .. self.MJO.cost_pay;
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
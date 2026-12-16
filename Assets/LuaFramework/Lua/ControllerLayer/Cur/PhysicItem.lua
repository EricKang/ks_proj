local PhysicItem = {
}

PhysicItem.__index = PhysicItem;

local User = require "Entity.User"

local ItemDic = require "Config.ItemDic"
local UnitJoConfig = require "Config.UnitConfig"
local PurchaseDic = require "Config.PurchaseConfig"

local ItemPress = import("ControllerLayer.Common.ItemPress")

function PhysicItem:New(transform, onUseClick, onGetClick)
    local self = {}; 
    setmetatable(self, PhysicItem);

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onUseClick = onUseClick
    self.onGetClick = onGetClick

    self:Init()

    return self
end

function PhysicItem:Init() 
    self.Name =self.transform:Find("name"):GetComponent("Text")
    self.Info =self.transform:Find("info"):GetComponent("Text")
    self.Num =self.transform:Find("nums/num"):GetComponent("Text")
    self.Left =self.transform:Find("nums/left"):GetComponent("Text")
    self.Left.gameObject:SetActive(false)
    self.Icon =self.transform:Find("img"):GetComponent("Image")

    self.UseBtn = self.transform:Find("useBtn"):GetComponent("JButton")
    self.UseBtn:SetOnClickLuaCallback(function (_jb)
        self.onUseClick(self)
    end);

    self.GetBtn = self.transform:Find("getBtn"):GetComponent("JButton")
    self.GetBtn:SetOnClickLuaCallback(function (_jb)
        self.onGetClick(self)
    end);
    self.NullBtn = self.transform:Find("nullBtn"):GetComponent("JButton")
    self.NullBtn:SetOnClickLuaCallback(function (_jb)
        self.onNullClick(self)
    end);

    self.ShowGet = true

    self.useText =self.transform:Find("useBtn/tt"):GetComponent("Text")

    self.limitNode = self.transform:Find("limit").gameObject
    self.timeTxt = self.transform:Find("limit/time"):GetComponent("Text")

    self.gameObject:SetActive(true)
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
end

function PhysicItem:SetItem(_ItemID)
    self.ItemID = _ItemID
    
    local count = 0
    if _ItemID == 5001 then
        self.Left.gameObject:SetActive(true)
        self.PJO = PurchaseDic.instance():getItemCfgWithId(5001);
        self.Shop  = GBIns:getShop(self.PJO.shop_id)
        count = GBIns:getGem()
        self.ItemJO = ItemDic.instance():getItemCfgWithId(2);
        
        if self.Shop[1].buy_cnt < self.PJO.times then
            self.Info.text =string.format( GetUITransTex(10508),tostring(self.PJO.Costs[self.Shop[1].buy_cnt + 1].count) )
            self.Cost = self.PJO.Costs[self.Shop[1].buy_cnt + 1].count
        else
            self.Info.text = string.format( GetUITransTex(10508),tostring(self.PJO.Costs[6].count) )
            self.Cost = 0
        end
        self.Left.text =GetUITransTex(10506).. self.PJO.times - self.Shop[1].buy_cnt .. "/" .. self.PJO.times
        
        self.useText.text=GetUITransTex(10136);

        self.Num.text = ""
    else
        self.Left.gameObject:SetActive(false)
        count = GBIns:getItemCountById(_ItemID)
        self.ItemJO = ItemDic.instance():getItemCfgWithId(_ItemID);
        self.Info.text = self.ItemJO.desc

        self.useText.text=GetUITransTex(10038);

        self.Num.text = GetUITransTex(10025).."：" .. count
    end
     
    self.Icon.sprite= DD.SkillAtlas[self.ItemJO.icon];

    self.Name.text = self.ItemJO.name
    
    self.UseBtn.gameObject:SetActive(count ~= 0)
    self.GetBtn.gameObject:SetActive(count == 0)
    self.NullBtn.gameObject:SetActive(false)

    if _ItemID == 5001 then
        if self.Shop[1].buy_cnt >= self.PJO.times then
            self.UseBtn.gameObject:SetActive(false)
            self.GetBtn.gameObject:SetActive(false)
            self.NullBtn.gameObject:SetActive(true)
        end
    end

    self.limitNode:SetActive(false)
    if self.ItemID and self.ItemID >= 51 and self.ItemID <= 53 and GBIns:GetItemExpireDate(self.ItemID) then
        self.limitNode:SetActive(true)
        local time = GBIns:GetItemExpireDate(self.ItemID)
        self.timeTxt.text = string.format(GetUITransTex(10669), timeStampToHourMin(time))
    end
end

function PhysicItem:onNullClick( )
    PopBox:ShowPopID(20057)
end

function PhysicItem:onUpdate()
    if self.ItemID and self.ItemID >= 51 and self.ItemID <= 53 and GBIns:GetItemExpireDate(self.ItemID) then
        local time = GBIns:GetItemExpireDate(self.ItemID)
        local now = GBIns:GetServerTime()
        local dif = time - now
        if dif < 0 then
            dif = 0
        end
        local rs = timestamp2Common(dif)
        local str = ""
        if rs.day < 1 then
            str = formatNum(rs.hour) .. ":" .. formatNum(rs.second)
        else
            str = string.format(GetUITransTex(10655), rs.day)
        end
        self.timeTxt.text = str
    end
end

return PhysicItem
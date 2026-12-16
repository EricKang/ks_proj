local SimpleItem = {
}

SimpleItem.__index = SimpleItem;

local User = require "Entity.User"
local GBLua = import("Entity.GBLua")

local ItemDic = require "Config.ItemDic"

function SimpleItem:Init() 
    if self.isInited then
        return
    end

    self.isInited = true

    self.Count =Util.FindChild(self.transform ,"num"):GetComponent("Text")
    self.Name =Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.Icon =Util.FindChild(self.transform ,"img"):GetComponent("Image")

    local curCount = Util.FindChild(self.transform, "currency")
    if curCount then
        self.CurCount = curCount:GetComponent("Text")
        self.CurCount.gameObject:SetActive(false)
    end

    self.Icon.gameObject:SetActive(true);

    if Util.FindChild(self.transform ,"rarity") ~= nil then
        self.Rarity = Util.FindChild(self.transform ,"rarity"):GetComponent("Image")
        self.Rarity.gameObject:SetActive(false)
    end

    if Util.FindChild(self.transform ,"select") ~= nil then
        self.select = Util.FindChild(self.transform ,"select").gameObject
        self.select:SetActive(false)
    end

    if Util.FindChild(self.transform ,"OtherImg") ~= nil then
        self.OtherImg = Util.FindChild(self.transform ,"OtherImg").gameObject
        self.OtherImg:SetActive(false)
    end
    
    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:ShowInfo(false)
        end);
    end

    
    if self.Icon:GetComponent("JButton") ~= nil then
        self.Icon:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:ShowInfo(false)
        end);
        self.Icon:GetComponent("JButton"):SetOnLongPressDownLuaCallback(function ()
            self:ShowInfo(true)
        end);
    else
        if self.transform:GetComponent("JButton") ~= nil then
            self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
                self:OnItemClick();
            end);
        end
    end
    


    if self.transform:Find("get")~= nil then
        self.go_get=self.transform:Find("get").gameObject;
        self.go_get:SetActive(false);
    end

    if self.transform:Find("dropRate") then
        local dropRate = self.transform:Find("dropRate")
        self.dropRate = dropRate.gameObject
        self.dropRateImg = dropRate:GetComponent("Image")
        for i = 1, 5 do
            self["dropRateSprite" .. i] = dropRate:Find("bg" .. i):GetComponent("Image").sprite
        end
        self.dropRateTxt = dropRate:Find("txt"):GetComponent("Text")
       --英文版适配
       if isENChannel() then
        if getCurrentLan() == "English" then
            self.rect_dropRate = self.transform:Find("dropRate"):GetComponent("RectTransform")
            self.rect_dropRate.sizeDelta = Vector2(136.32,self.rect_dropRate.sizeDelta.y)
        end
    end
    end
    
    self.ItemDic = ItemDic.instance()
end

function SimpleItem:setRate(rateNum)
    if self.dropRate == nil then
        return
    end

    local index = 1
    if rateNum == "extra" then
        index = 5
        self.dropRateTxt.text = GetUITransTex(10899)
    else
        if rateNum >= 100 then
        elseif rateNum >= 75 then
            index = 2
        elseif rateNum >= 50 then
            index = 3
        else
            index = 4
        end
        self.dropRateTxt.text = GetUITransTex(10839 + index)
    end


    self.dropRateImg.sprite = self["dropRateSprite" .. index]
end

--显示道具信息
function SimpleItem:OnItemClick() 
    InfoBox:ShowContentBig(self.ItemId);
end

--[[
	--@ShowInfoType: 1：带获取按钮的信息框 2：不带获取按钮的信息框  0: 不显示默认效果，按传入函数来
	--@onfinish: 点击效果
	--@onAllfinished: 长按效果
    @return:
]]
function SimpleItem:SetItem(Transform, Count , _ItemID, ShowInfoType, onfinish, onAllfinished,isfromcash)
    local self = {}; 
    setmetatable(self, SimpleItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onfinish = onfinish;
    self.onAllfinished = onAllfinished;
    self.ShowInfoType = ShowInfoType;
    self.ItemId = _ItemID;
    self.isFromCash = isfromcash

    self:Init();
    
    if _ItemID == 0 or _ItemID == nil then
        return self;
    end

    self.Item = {
        itemId = _ItemID,
        count = GBIns:getItemCountById(_ItemID)
    }
    
    self.ItemJO = self.ItemDic:getItemCfgWithId(_ItemID)

    self.Icon.gameObject:SetActive(true)
    self.Count.gameObject:SetActive(true)
    if self.CurCount then
        self.CurCount.gameObject:SetActive(false)
    end
    
    self.Name.text = self.ItemJO.name;
    self.Count.text ="x"..Count;
    if self.gameObject.name == "RefeshCost" and Count == 0 then
        self.Count.text = GetUITransTex(10314)
    end

    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
    if not self.isFromCash then
        self.Icon:SetNativeSize() 
    end

    if self.Rarity ~= nil then
        if self.ItemJO.rarity == 0 then
            self.Rarity.gameObject:SetActive(false)
        else
            self.Rarity.gameObject:SetActive(true)
            self.Rarity.sprite = DD.SkillAtlas["Item_rarity" .. self.ItemJO.rarity]
        end
    end
    
    return self; 
end

function SimpleItem:setClickFunc(func)
    self.onfinish = func
end

function SimpleItem:setLongPressFunc(func)
    self.onAllfinished = func
end

function SimpleItem:RefeshItem(Count , _ItemID)
    self.ItemId = _ItemID

    self.Item = GBLua.Instance().items[_ItemID]

    self.ItemJO = self.ItemDic:getItemCfgWithId(_ItemID)

    self.Icon.gameObject:SetActive(true)
    self.Count.gameObject:SetActive(true)
    if self.CurCount then
        self.CurCount.gameObject:SetActive(false)
    end
    
    self.Name.text = self.ItemJO.name;
    self.Count.text = "x"..Count;
    if self.gameObject.name == "RefeshCost" and Count == 0 then
        self.Count.text = GetUITransTex(10314)
    end

  
    if DD.SkillAtlas[self.ItemJO.icon] then
        self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
        self.Icon:SetNativeSize() 
    else
        self.Icon.gameObject:SetActive(false)
    end

    if self.Rarity ~= nil then
        if self.ItemJO.rarity == 0 then
            self.Rarity.gameObject:SetActive(false)
        else
            self.Rarity.gameObject:SetActive(true)
            self.Rarity.sprite = DD.SkillAtlas["Item_rarity" .. self.ItemJO.rarity]
        end
    end
end

function SimpleItem:refreshCount(count, color)
    self.Count.text = ""..count
    if color then
        self.Count.color = color
    end
end

function SimpleItem:refreshCurrencyCount(ctype, count)
    self.Icon.gameObject:SetActive(false)
    self.Count.gameObject:SetActive(false)
    if self.CurCount then
        self.CurCount.gameObject:SetActive(true)
        if ctype == "JPY" or ctype == "RMB" then
            self.CurCount.text = CASHTAG .. count
        elseif ctype == "PAIED" then
            self.CurCount.text = count
        end
    end
end

function SimpleItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

function SimpleItem:SetOtherImg(_bool)
    self.OtherImg.gameObject:SetActive(_bool)
end

function SimpleItem:ShowInfo(isLongPress)
    if self.ShowInfoType == 1 or self.ShowInfoType == 2 then
        local IsShow = (self.ShowInfoType == 2)
        if IsShow then
            local count = GBIns:getItemCountById(self.ItemId)
            ItemGetBoxD:RefeshInfo(
                self.ItemId,
                count,
                function()
                    if self.onfinish ~= nil then
                        self:onfinish()
                    end
                end,
                function()
                    if self.onAllfinished ~= nil then
                        self:onAllfinished()
                    end
                end,
                function()
                    
                end
            )
        else
            InfoBox:ShowContentBig(self.ItemId);
        end

    else
        if isLongPress then
            if self.onAllfinished ~= nil then
                self.onAllfinished(self)
            end
        else
            if self.onfinish ~= nil then
                self.onfinish(self)
            end
        end
    end    
end

function SimpleItem:SetGet(b)
    if self.go_get~=nil then
        self.go_get:SetActive(b);
    end
end

function SimpleItem:function_name( )
    
end

return SimpleItem
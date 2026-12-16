local BigGiftItem = {
}

BigGiftItem.__index = BigGiftItem;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local SimpleItem = import ("..Bag.SimpleItem");

function BigGiftItem:Init()
    if self.isInited then
        return
    end

    self.isInited = true
    self.Cost = Util.FindChild(self.transform ,"price"):GetComponent("Text")
    self.Title = Util.FindChild(self.transform ,"title"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.limit = Util.FindChild(self.transform ,"limit"):GetComponent("Text")
    self.Icon = Util.FindChild(self.transform ,"icon"):GetComponent("Image")

    local tr_item = Util.FindChild(self.transform ,"items")
    self.items = {};
    for i=1,tr_item.childCount do
        table.insert(self.items , tr_item:GetChild(i - 1))
    end
    
    self.select = Util.FindChild(self.transform ,"selected").gameObject
    self.select:SetActive(false)

    self.BuyCover = Util.FindChild(self.transform ,"BuyCover").gameObject
    self.BuyCover:SetActive(false)
end

function BigGiftItem:SetOnClick(onClick)
    if self.onClick == nil then
        self.onClick = onClick
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            if self.onClick then
                self.onClick(self)
            end
        end);
    end
end

function BigGiftItem:SetItem(Transform, _Junlin)
    local self = {}; 
    setmetatable(self, BigGiftItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.ItemId = _Junlin.id;
    self.Junlin = _Junlin;

    self:Init();


    local leftTime=GBIns:GetPayCount(self.Junlin.stock,self.ItemId);
    if _Junlin.stock == 1 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. _Junlin.times;
        self.limit.text =string.format( GetUITransTex(10145),tt) ;
    elseif _Junlin.stock == 2 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. _Junlin.times;
        self.limit.text = string.format( GetUITransTex(10146),tt) ;
    elseif _Junlin.stock == 3 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. _Junlin.times;
        self.limit.text = string.format( GetUITransTex(10147),tt) ;
    elseif _Junlin.stock == 4 then
        local tt="<color=#00ff00>" .. leftTime .. "</color>/" .. _Junlin.times;
        self.limit.text = string.format( GetUITransTex(10148),tt) ;
    end

    self.Cost.text = GetUITransTex(10136).. " " .. CASHTAG .. _Junlin.money;
    self.Title.text = _Junlin.name1
    self.Name.text = _Junlin.name2

    self.Icon.sprite = DD.SkillAtlas:get_Item(_Junlin.icon);
    self.Icon:SetNativeSize() 

    for i,v in ipairs(self.items) do
        v.gameObject:SetActive(false)
    end

    local index = 1
    for k,v in pairs(_Junlin.rewards) do
        self:RefeshItems(self.items[index + 1],k,v)
        self.items[index + 1].gameObject:SetActive(true)
        index = index + 1
    end

    self:CheckIsGet();
    return self; 
end

function BigGiftItem:RefeshItems(Tr, ID, Count)
    if ID ~= 0 then
        local bi = SimpleItem:SetItem(Tr, Count, ID,function (_bi)
            self.onClick(self)
        end,function (_bi)
            local itemJo = ItemDic.instance():getItemCfgWithId(tonumber(ID));
            local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
            InfoBox:ShowContent(txt, _bi.transform.position)
        end);
    end
end

function BigGiftItem:IsGet()
    if GBIns:GetPayCount(self.Junlin.stock,self.ItemId)<self.Junlin.times then
        return false;
    else
        return true;
    end
end


function BigGiftItem:CheckIsGet()
    if GBIns:GetPayCount(self.Junlin.stock,self.ItemId)<self.Junlin.times then
        self.BuyCover:SetActive(false)
    else
        self.BuyCover:SetActive(true)
    end
end

function BigGiftItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

return BigGiftItem
local PopItem = {
}

PopItem.__index = PopItem;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"

function PopItem:Init() 
    self.Count =self.transform:Find("content/num"):GetComponent("Text")
    self.Name =self.transform:Find("content/name"):GetComponent("Text")
    self.Icon =self.transform:Find("content/img"):GetComponent("Image")

    if self.transform:GetComponent("JButton") ~= nil then
        self.clickBtn=self.transform:GetComponent("JButton")
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:OnItemClick();
        end);
    end

    if Util.FindChild(self.transform ,"rarity") ~= nil then
        self.Rarity = Util.FindChild(self.transform ,"rarity"):GetComponent("Image")
        self.Rarity.gameObject:SetActive(false)
    end

    local trGet=self.transform:Find("get");
    if trGet~= nil then
        self.goGet=trGet.gameObject;
        self.goGet:SetActive(false);
    end

    self.type=1;

end

--显示道具信息
function PopItem:SetGet(b) 
    if self.goGet~= nil then
        self.goGet:SetActive(b);
    end
end

--显示道具信息
function PopItem:OnItemClick() 
    InfoBox:ShowContentBig(self.ItemId);
end

function PopItem:New(Transform)
    local self = {}; 
    setmetatable(self, PopItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self:Init();

    return self;
end

function PopItem:SetItem(_ItemID, itemCount)

    self.ItemId = _ItemID;

    --[[logError(_ItemID);--]]
    if _ItemID == 0 then
        return;
    end
    local itemJO = ItemDic.instance():getItemCfgWithId(_ItemID);
    
    self.Name.text = itemJO.name;
    self.Count.text = itemCount;
    self.ItemCount = itemCount;

    
    self.Icon.sprite= DD.SkillAtlas:get_Item(itemJO.icon);


    if self.Rarity ~= nil then
        if itemJO.rarity == 0 then
            self.Rarity.gameObject:SetActive(false)
        else
            self.Rarity.gameObject:SetActive(true)
            self.Rarity.sprite = DD.SkillAtlas["Item_rarity" .. itemJO.rarity]
        end
    end

end



return PopItem
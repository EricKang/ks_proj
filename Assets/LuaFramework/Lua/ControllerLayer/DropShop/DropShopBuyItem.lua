local DropShopBuyItem = {
}

DropShopBuyItem.__index = DropShopBuyItem;
local ItemDic = require "Config.ItemDic"

function DropShopBuyItem:New(Transform) 
    local self = {}; 
    setmetatable(self, DropShopBuyItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;


    self.icon=self.transform:Find("icon"):GetComponent("Image");
    self.num=self.transform:Find("num"):GetComponent("Text");
    return self
end


function DropShopBuyItem:SetItem(data)

    self.Data=data;

    local it=ItemDic.instance():getItemCfgWithId(data.id)
    self.icon.sprite=DD.SkillAtlas:get_Item(it.icon)

    self.haveNum=GBIns:getItemCountById(data.id)

    self.num.text=data.num.."/".. self.haveNum;
end


function DropShopBuyItem:UpdateItem(useNum)
    self.num.text=(self.Data.num*useNum).."/".. self.haveNum;
end


return DropShopBuyItem
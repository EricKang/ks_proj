local DropShopCostItem = {
}

DropShopCostItem.__index = DropShopCostItem;
local ItemDic = require "Config.ItemDic"

function DropShopCostItem:New(Transform) 
    local self = {}; 
    setmetatable(self, DropShopCostItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;


    self.icon=self.transform:Find("icon"):GetComponent("Image");
    self.num=self.transform:Find("num"):GetComponent("Text");


    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:ShowInfo(false)
        end);
    end



    return self
end


function DropShopCostItem:ShowInfo()

    if false then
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
  
end

function DropShopCostItem:SetItem(data)
    self.ItemId=data.id;
    self.Data=data;
    local it=ItemDic.instance():getItemCfgWithId(data.id)
    self.icon.sprite=DD.SkillAtlas:get_Item(it.icon)
    self.num.text=data.num

end



function DropShopCostItem:RefeshItem()
    local id=self.Data.id;
    self.num.text=GBIns:getItemCountById(id)
end


return DropShopCostItem
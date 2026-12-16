local PopStone = {
}

PopStone.__index = PopStone;

local LuaResManager = require("Utils.LuaResManager");
local ItemDic = require "Config.ItemDic"

function PopStone:Init() 
    self.Count =self.transform:Find("content/num"):GetComponent("Text")
    self.Name =self.transform:Find("content/name"):GetComponent("Text")
    self.Icon =self.transform:Find("content/img"):GetComponent("Image")

    self.type=4;
end

function PopStone:New(Transform)
    local self = {}; 
    setmetatable(self, PopStone); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self:Init();

    return self; 
end

function PopStone:SetItem( _ItemID, itemCount)

    self.ItemId = _ItemID;

    

    --[[logError(_ItemID);--]]
    if _ItemID == 0 then
        return;
    end
    local itemJO = ItemDic.instance():getItemCfgWithId(_ItemID);
    
    self.Name.text = itemJO.name;
    self.Count.text ="X".. itemCount;
    self.ItemCount = itemCount;

    
    self.Icon.sprite= DD.SkillAtlas[itemJO.icon];



    
end


return PopStone
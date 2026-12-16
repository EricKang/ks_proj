local FenJieItem = {
    Icon = nil,--图标
    num = nil,--增加总数
    AddNum = 0, --增加的数量
}

FenJieItem.__index = FenJieItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"

function FenJieItem:Init() 
    self.num =Util.FindChild(self.transform ,"tex"):GetComponent("Text")
    self.Icon =Util.FindChild(self.transform ,"icon"):GetComponent("Image")
end

function FenJieItem:SetItem(_ItemID,_go)
    local self = {}; 
    setmetatable(self, FenJieItem); 
    self.gameObject = _go;
    self.transform = _go.transform;
    self:Init();

    local item = User.Me().ItemList["item_".._ItemID];
    local itemJO = ItemDic.instance():getItemCfgWithId(_ItemID);
    
    if _ItemID ~= 0 then
        if itemJO ~= null then
            self.ItemID = itemJO.Id;
            if DD.SkillAtlas:ContainsKey(itemJO.icon) then
                self.Icon.sprite = DD.SkillAtlas:get_Item(itemJO.icon)
                --self.Icon:SetNativeSize() 
            end
            self.AddNum = 0;
            self.num.text = self.AddNum;
            self.gameObject:SetActive(true);
        else
            self.AddNum = 0;
            self.num.text = self.AddNum;
            self.gameObject:SetActive(false);
        end
    end
    
    return self;
end

function FenJieItem:SetAddNum(Num)
    self.AddNum = self.AddNum + Num;
    
    self.num.text = self.AddNum;
end

return FenJieItem
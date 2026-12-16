local CostItem = {
}

CostItem.__index = CostItem;

local User = require "Entity.User"

local ItemDic = import("Config.ItemDic")

function CostItem:Init() 
    self.Cost = Util.FindChild(self.transform ,"Cost"):GetComponent("Text")
    self.Num = Util.FindChild(self.transform ,"Num"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.Icon = Util.FindChild(self.transform ,"img"):GetComponent("Image")

    if Util.FindChild(self.transform ,"select") ~= nil then
        self.select = Util.FindChild(self.transform ,"select").gameObject
        self.select:SetActive(false)
    end
    
    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end);
    end

    if self.Icon:GetComponent("JButton") ~= nil then
        self.Icon:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end);
        self.Icon:GetComponent("JButton"):SetOnLongPressDownLuaCallback(function ()
            self.onLongPress(self)
        end);
        self.Icon:GetComponent("JButton"):SetOnLongPressUpCallback(function ()
            if self.CloseFunction then
                self:CloseFunction()
            end
        end);
    end
end

function CostItem:SetItem(Transform, _Cost , _ItemID, onClick, onLongPress)
    local self = {}; 
    setmetatable(self, CostItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.onLongPress = onLongPress;
    self.ItemId = _ItemID;
    self.needCount = _Cost

    self:Init();
    
    if _ItemID == 0 then
        return;
    end

    local itemCount = GBIns:getItemCountById(_ItemID)
    
    local itemJO = ItemDic.instance():getItemCfgWithId(_ItemID);

    self.Name.text = itemJO.name;
    self.Cost.text = "/" .. _Cost;

    if itemCount >= _Cost then
        self.Num.text = "<color=#ff0>" .. itemCount .. "</color>"
    else
        self.Num.text = "<color=#f00>" .. itemCount .. "</color>"
    end
    

    self.Icon.sprite = DD.SkillAtlas:get_Item(itemJO.icon);
    self.Icon:SetNativeSize()

    return self; 
end

function CostItem:refreshCount(count)
    if count >= self.needCount then
        self.Num.text = "<color=#ff0>" .. count .. "</color>"
    else
        self.Num.text = "<color=#f00>" .. count .. "</color>"
    end
end

function CostItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

function CostItem:CloseInfo(Function)
    self.CloseFunction = Function
end


return CostItem
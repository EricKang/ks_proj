local UIDropDownLayer = {
}

UIDropDownLayer.__index = UIDropDownLayer;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UIDropDownItem = import (".UIDropDownItem");

function UIDropDownLayer:Init(selects, Transform, onAdd) 
    local self = {}; 
    setmetatable(self, UIDropDownLayer); 
    self.onAdd = onAdd;

    self.transform = Transform
    
    self.tr_items = Util.FindChild(self.transform,"sortBtnBg")
    self.go_item = Util.FindChild(self.transform,"item").gameObject
    self.go_item:SetActive(false);


    self.items = {};
    for i=1,#selects do
        local UDI = UIDropDownItem:Init(self.go_item, self.tr_items, selects[i], i, function (index)
            self.onAdd(index);
        end)
        table.insert( self.items, UDI )
    end

    if self.transform.name == "DropUpDown" then
        local arr = Util.FindChild(self.items[2].transform,"arr")
        arr.rotation = Quaternion(0, 0, 90,0);
    end

    return self;  
end

function UIDropDownLayer:RefeshLayer(_Index)
    for i=1,#self.items do
        self.items[i]:SetItem(false);
        if self.items[i].Index == _Index then
            self.items[i]:SetItem(true);
        end
    end
end

return UIDropDownLayer
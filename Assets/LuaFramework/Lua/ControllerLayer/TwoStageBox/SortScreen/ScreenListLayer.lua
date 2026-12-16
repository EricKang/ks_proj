local ScreenListLayer = {
}

ScreenListLayer.__index = ScreenListLayer;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local ScreenDownItem = import (".ScreenDownItem");

function ScreenListLayer:Init(Transform, onAdd) 
    local self = {}; 
    setmetatable(self, ScreenListLayer); 
    self.onAdd = onAdd;

    self.transform = Transform
    -- self.gamobject = Transform.gamobject

    self.items = {};
    for i=0,self.transform.childCount - 1 do
        local SDI = ScreenDownItem:Init(self.transform:GetChild(i), function (index)
            self.onAdd(index);
        end)
        table.insert( self.items, SDI )
    end

    self.ConScreenList = {};

    return self;  
end

function ScreenListLayer:RefeshLayer(_ShowList)
    self.ShowList = _ShowList
    for i,v in ipairs(self.items) do
        v:SetItem(self.ShowList);
    end

    self:SetItemImg();
end

function ScreenListLayer:SetItemImg()
    for i,v in ipairs(self.items) do
        if v.Check == true then
            if i == 1 then
                if self.items[i + 1].Check == true then
                    self.items[i]:SetPinImg(4)
                else    
                    self.items[i]:SetPinImg(1)
                end
            elseif i == #self.items then
                if self.items[#self.items - 1].Check == true then
                    self.items[i]:SetPinImg(3)
                else    
                    self.items[i]:SetPinImg(1)
                end
            else
                if self.items[i + 1].Check == true and self.items[i - 1].Check == true then
                    self.items[i]:SetPinImg(2)
                elseif self.items[i + 1].Check == true and self.items[i - 1].Check == false then    
                    self.items[i]:SetPinImg(4)
                elseif self.items[i + 1].Check == false and self.items[i - 1].Check == true then    
                    self.items[i]:SetPinImg(3)
                else
                    self.items[i]:SetPinImg(1)
                end
            end
        end
    end
end

return ScreenListLayer
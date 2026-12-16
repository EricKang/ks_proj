local ScreenDownItem = {
}

ScreenDownItem.__index = ScreenDownItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

function ScreenDownItem:Init(Transform, onAdd) 
    local self = {}; 
    setmetatable(self, ScreenDownItem); 
    self.onAdd = onAdd;

    self.transform = Transform;

    self.Check = false;
    self.Index = tonumber(self.transform.name)

    self.img = Util.FindChild(self.transform,"img"):GetComponent("Image")
    self.img.gameObject:SetActive(false);

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:check()
        end);
    end

    return self;  
end

function ScreenDownItem:SetItem(_ShowList)
    self.ShowList = _ShowList
    for i=0,#_ShowList do
        if self.Index == self.ShowList[i] then
            self.Check = true;
            self.img.gameObject:SetActive(true);
        end
    end
end

function ScreenDownItem:check()
    if self.Check == false then
        self.Check = true;
        self.img.gameObject:SetActive(true);
    else
        self.Check = false;
        self.img.gameObject:SetActive(false);
    end
    self.onAdd(self.Index)
end

function ScreenDownItem:Open()
    self.Check = true;
    self.img.gameObject:SetActive(true);
end

function ScreenDownItem:SetPinImg(index)
    self.img.sprite = DD.Atlas:get_Item("chosebtn" .. index);
end


return ScreenDownItem
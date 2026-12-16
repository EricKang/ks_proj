local GuideHeroItem = {
    
}

GuideHeroItem.__index = GuideHeroItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local DressJoConfig = require "Config.DressConfig"

function GuideHeroItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.Name =Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.go_select = self.transform:Find("content");
    self.go_select.gameObject:SetActive(false);
    self.go_null = self.transform:Find("null");
    self.go_null.gameObject:SetActive(false);

    self.icon = self.go_select:Find("hero"):GetComponent("Image")
    self.icon2 = self.go_null:Find("hero"):GetComponent("Image")

    self.name = self.go_select:Find("name"):GetComponent("Text")
    self.name2 = self.go_null:Find("name"):GetComponent("Text")

    self.rarity = self.go_select:Find("rarity"):GetComponent("Image")
    self.rarity2 = self.go_null:Find("rarity"):GetComponent("Image")

    self.ShowBtn = self.gameObject:GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnGuideHeroItemClick()
    end);
    self.ShowBtn:SetOnLongPressDownLuaCallback(function (_jb)
        self:OnGuideHeroItemLongPress()
    end);

    self.IsInit = true
end

function GuideHeroItem:SetItem_Hero(Transform, _MJO, onClick)
    local self = {}; 
    setmetatable(self, GuideHeroItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.DressID = _MJO.id;
    self.MJO = _MJO;
    self.DJO = DressJoConfig.instance():getDressById(self.DressID)

    self:Init();

    if self.MJO == nil then
        return self
    end

    --设置是否拥有该纪年
    self:SetOpen(GBIns:isDressUnlock(self.DressID))
    
    self.name.text =  self.DJO.name;
    self.name2.text =  self.DJO.name;

    local spID = self.DressID .. "_min"
    self.icon.sprite = DD.HeroAtlas[spID];
    self.icon2.sprite = DD.HeroAtlas[spID];

    self.rarity.sprite = DD.Atlas["rrare" .. (self.DJO.rarity - 2)];
    self.rarity2.sprite = DD.Atlas["rrare" .. (self.DJO.rarity - 2)];

    return self; 
end

function GuideHeroItem:OnGuideHeroItemClick()
    self.onClick(self);
end

function GuideHeroItem:OnGuideHeroItemLongPress()
    self.OnLongPress(self);
end

function GuideHeroItem:SetOpen(_bool)
    self.go_select.gameObject:SetActive(_bool);
    self.go_null.gameObject:SetActive(not(_bool))

    if _bool then
        self.IsOpen = true;
    else 
        self.IsOpen = false;
        return self
    end
end

return GuideHeroItem
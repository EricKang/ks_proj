local BoardHeroItem = {
}

BoardHeroItem.__index = BoardHeroItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"

function BoardHeroItem:Init() 
    if self.inited == true then
        return
    end

    self.inited = true

    self.go_select = Util.FindChild(self.transform ,"select")
    self.go_select.gameObject:SetActive(false);
    self.go_null = Util.FindChild(self.transform ,"not")
    self.go_null.gameObject:SetActive(false);

    self.icon = Util.FindChild(self.go_select ,"img"):GetComponent("Image")
    self.icon2 = Util.FindChild(self.go_null ,"img"):GetComponent("Image")
    self.name = Util.FindChild(self.go_select ,"t"):GetComponent("Text")
    self.name2 = Util.FindChild(self.go_null ,"t"):GetComponent("Text")

    self.ShowBtn = self.gameObject:GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnBoardHeroItemClick()
    end);
end

function BoardHeroItem:SetItem(Transform, Hero, onClick)
    local self = {}; 
    setmetatable(self, BoardHeroItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;

    self:Init();

    self:refreshMe(Hero)
    
    return self; 
end

function BoardHeroItem:refreshMe(Hero)
    self.HeroID = Hero.hid;
    self.Hero = Hero;

    self.HJO = UnitJoConfig.instance():getHeroCfgById(self.HeroID)
    
    self.name.text = self.HJO.name;
    self.name2.text = self.HJO.name;

    self.go_select.gameObject:SetActive(true);
    self.go_null.gameObject:SetActive(false);


    local skin = "";
    if self.Hero.skin > 0 then
        skin = "_" .. self.Hero.skin;
    end
    local spID = "s_" .. self.HJO.sid .. skin;
    self.icon.sprite = DD.HeroAtlas[spID];
    self.icon2.sprite = DD.HeroAtlas[spID];

    self:MakeSelect(false)

end

function BoardHeroItem:OnBoardHeroItemClick()
    self.onClick(self);
end

function BoardHeroItem:MakeSelect(_bool)
    self.go_select.gameObject:SetActive(_bool);
    self.go_null.gameObject:SetActive(not _bool);
end
return BoardHeroItem
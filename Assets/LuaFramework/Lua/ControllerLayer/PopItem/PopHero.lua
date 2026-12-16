local PopHero = {
}

PopHero.__index = PopHero;

local LuaResManager = require("Utils.LuaResManager");
local UnitDic = require "Config.UnitConfig"

function PopHero:Init() 
    self.tr_content =self.transform:Find("content");

    self.img_hero = Util.FindChild(self.tr_content ,"hero"):GetComponent("Image")

    self.img_rarity = Util.FindChild(self.tr_content ,"rarity"):GetComponent("Image")


    self.img_stars = {};
    for i=0,5 do
        local star = Util.FindChild(self.tr_content ,"star (".. i..")"):GetComponent("Image")    
        table.insert(self.img_stars, star);
    end

    self.Lv = Util.FindChild(self.transform ,"lv"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")

    self.img_job =  Util.FindChild(self.tr_content ,"job"):GetComponent("Image")

    self.type=2;
end

function PopHero:New(Transform)
    local self = {}; 
    setmetatable(self, PopHero); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self:Init();

    return self; 
end

function PopHero:SetItem( data)

    self.HeroID = data.hid;

    
    local UnitDic = UnitDic.instance()
    local HJO = UnitDic:getCfgWithId(self.HeroID);
    self.Name.text = HJO.name;

    local spID="s_"..data.hid;
    self.img_hero.sprite= DD.HeroAtlas[spID];
    self.img_job.sprite = DD.Atlas["b" .. HJO.job];
    self.img_rarity.sprite = DD.Atlas["rrare"..(HJO.rarity-2)];
    self.Lv.text = "LV-"..data.lv;

    
    for i=1,6 do
        self.img_stars[i].sprite = DD.Atlas["star1"];
    end

    for i=1,data.star do
        self.img_stars[i].sprite = DD.Atlas["star2"];
    end
    
end


return PopHero
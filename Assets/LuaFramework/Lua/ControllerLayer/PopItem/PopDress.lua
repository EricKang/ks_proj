local PopDress = {
}

PopDress.__index = PopDress;

local LuaResManager = require("Utils.LuaResManager");
local DressDic = require "Config.DressConfig"

function PopDress:Init() 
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


    self.type=3;
end

function PopDress:New(Transform)
    local self = {}; 
    setmetatable(self, PopDress); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self:Init();

    return self; 
end


function PopDress:SetItem(data)

    self.DressId = data.did;


    local DJO =  DressDic.instance():getDressById(data.did);
    self.Name.text = DJO.name;

    local spID=data.did.."_min";
    self.img_hero.sprite= DD.HeroAtlas[spID];
    self.img_rarity.sprite = DD.Atlas["rrare"..(DJO.rarity-2)];
    self.Lv.text = "LV-"..data.lv;

    
    for i=1,6 do
        self.img_stars[i].sprite = DD.Atlas["star1"];
    end

    for i=1,data.star do
        self.img_stars[i].sprite = DD.Atlas["star2"];
    end

    
end


return PopDress
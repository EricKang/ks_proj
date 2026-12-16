local ResaurentSelectHero = {
}

ResaurentSelectHero.__index = ResaurentSelectHero;
local UnitJoConfig = require "Config.UnitConfig"

function ResaurentSelectHero:New(go,onclick)
    local self = {}; 
    setmetatable(self, ResaurentSelectHero); 



    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;


    self.img=tr:Find("img"):GetComponent("Image");
    --self.job=tr:Find("job"):GetComponent("Image");
    self.lv=tr:Find("t"):GetComponent("Text");
    self.element=tr:Find("element"):GetComponent("Image");
    self.Jid=0;

    self.selfBtn=tr:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onclick(self.Jid);
    end);
    self.UnitJoDic = UnitJoConfig.instance()
    return self;
end


function ResaurentSelectHero:SetItem(hero)

    self.Jid=hero.hid;
    self.lv.text="LV-"..hero.lv;
    local hjo=self.UnitJoDic:getCfgWithId(self.Jid);
    local spID="s_"..tostring(self.Jid);
    if DD.HeroAtlas:ContainsKey(spID) then
        self.img.sprite = DD.HeroAtlas:get_Item(spID);
    else
        self.img.sprite = nil;
    end
    --self.job.sprite = DD.Atlas:get_Item("b" .. hjo.job);
    self.element.sprite = DD.SkillAtlas["attr_"..hero.Element]
end




return ResaurentSelectHero
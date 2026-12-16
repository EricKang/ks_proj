local SelectBathHero = {
}

SelectBathHero.__index = SelectBathHero;
local UnitJoConfig = require "Config.UnitConfig"

function SelectBathHero:New(go,btc)
    local self = {}; 
    setmetatable(self, SelectBathHero); 

    self.bathroom=btc;

    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;


    self.img=tr:Find("img"):GetComponent("Image");
    self.element=tr:Find("element"):GetComponent("Image");
    --self.job=tr:Find("job"):GetComponent("Image")
    self.lv=tr:Find("t"):GetComponent("Text");
    self.Jid=0;

    self.selfBtn=tr:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onSelectBtnClick()
    end);
    self.UnitJoDic = UnitJoConfig.instance()
    return self;
end

--选中
function SelectBathHero:onSelectBtnClick()
    self.bathroom:MakeGirlInBath(self);
end


function SelectBathHero:SetItem(hero)

    self.Jid=hero.hid;
    self.lv.text=""..hero.love_lv;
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




return SelectBathHero
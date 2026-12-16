local SelectHeroInfo = {
}

SelectHeroInfo.__index = SelectHeroInfo;

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local SkillItem = import (".SkillItem");
local AttrItem = import ("..Char.AttrItemSimple");

local UnitJoConfig = require "Config.UnitConfig"

function SelectHeroInfo:Init() 
    if self.isInited then
        return
    end
    self.skills = {};
    self.ms = SkillItem:SetItem(Util.FindChild(self.transform,"finalskill"),nil);
    self.s1 = SkillItem:SetItem(Util.FindChild(self.transform,"skill1"),nil);
    self.s2 = SkillItem:SetItem(Util.FindChild(self.transform,"skill2"),nil);
    table.insert(self.skills, self.s1);
    table.insert(self.skills, self.s2);
    table.insert(self.skills, self.ms);

    self.go_info = Util.FindChild(self.transform,"info").gameObject
    self.go_null = Util.FindChild(self.transform,"empty").gameObject

    self.go_selected = Util.FindChild(self.transform,"bg2").gameObject
    self.go_selected:SetActive(false);

    self.img_element = self.transform:Find("info/element"):GetComponent("Image")
    self.img_head = self.transform:Find("info/hero/img"):GetComponent("Image")
    self.attrs = {};
    for i=1,5 do
        local ai = AttrItem:New(Util.FindChild(self.transform,"attr"..i).gameObject)
        table.insert(self.attrs, ai);
    end
    
    self.tex_name = Util.FindChild(self.gameObject.transform,"name"):GetComponent("Text");
    self.tex_lv = Util.FindChild(self.gameObject.transform,"lv"):GetComponent("Text");

    self.UnitJoDic = UnitJoConfig.instance()

    self.isInited = true
end

function SelectHeroInfo:SetItem(Transform)
    local self = {}; 
    setmetatable(self, SelectHeroInfo); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self:Init();
    return self; 
end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              

function SelectHeroInfo:RefeshHero()
    self:SetHero(self.Hero)
end

function SelectHeroInfo:SetHero(_Hero)
    self.Hero = _Hero;
    if self.Hero == nil then
        self.HeroID = 0
        self.go_selected:SetActive(false);

        self.go_info:SetActive(false);
        self.go_null:SetActive(true);
    else
        self.HeroID = self.Hero.hid
        self.go_info:SetActive(true);
        self.go_null:SetActive(false);

        self.HJO = self.UnitJoDic:getCfgWithId(self.Hero.hid)

        self.skills[3]:SetSkill(self.HJO.ult, self.HJO.sid,self.Hero, true);
        self.skills[1]:SetSkill(self.HJO.Skills[1],self.HJO.sid, self.Hero, false);
        self.skills[2]:SetSkill(self.HJO.Skills[2],self.HJO.sid, self.Hero, false);

        self.img_element.sprite=DD.SkillAtlas:get_Item("attr_"..self.HJO.element);

        self.tex_name.text = self.HJO.name;

        local skin = "";
        if self.Hero.skin > 0 then
            skin = "_" .. self.Hero.skin;
        end
        local headStr = "min_" .. self.HJO.sid .. skin;
        self.img_head.sprite= DD.HeroAtlas[headStr];
        self.tex_lv.text ="LV-" .. self.Hero.lv;

        self.attrs[1]:SetAttr("atk", self.Hero:CalcHeroProp("atk"), self.HJO.attr);
        self.attrs[2]:SetAttr("def1", self.Hero:CalcHeroProp("def1"));
        self.attrs[3]:SetAttr("def2", self.Hero:CalcHeroProp("def2"));
        self.attrs[4]:SetAttr("luk", self.Hero:CalcHeroProp("luk"));
        self.attrs[5]:SetAttr("hp", self.Hero:CalcHeroProp("hp"));
    end
end

function SelectHeroInfo:CheckUp(_sli)
    if self.Hero == nil then
        for i,v in ipairs(self.attrs) do
            _sli.attrs[i]:SetUp(_sli.attrs[i].Num);
        end
        return;
    end
    
    for i,v in ipairs(self.attrs) do
        _sli.attrs[i]:SetUp(self.attrs[i].Num);
    end
end

function SelectHeroInfo:MakeSelect(bool)
    self.go_selected:SetActive(bool);
end

return SelectHeroInfo
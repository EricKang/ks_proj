local TeamHeroItem = {
}

TeamHeroItem.__index = TeamHeroItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"
local SkillJoDic= require "Config.SkillLvConfig"
local StarUpConfig = import("Config.StarUpConfig")
local ActiveConfig = import("Config.ActiveConfig")
function TeamHeroItem:New(transform, onClick , onLongPress)
    local self = {}; 
    setmetatable(self, TeamHeroItem); 

    self.gameObject = transform.gameObject;
    self.transform = transform
    self.onClick = onClick;
    self.OnLongPress = onLongPress;

    self:Init()

    return self; 
end

function TeamHeroItem:Init() 
    self.tr_content = Util.FindChild(self.transform,"content")

    if Util.FindChild(self.tr_content,"Get") ~= nil then
        self.go_get = Util.FindChild(self.tr_content,"Get").gameObject
    end

    self.go_select = Util.FindChild(self.tr_content,"makeSelset").gameObject
    self.img_element = Util.FindChild(self.tr_content ,"element"):GetComponent("Image")


    self.go_inTeam = Util.FindChild(self.tr_content,"team").gameObject;
    self.go_inTeam:SetActive(false);
    self.tex_inTeam = Util.FindChild(self.go_inTeam.transform,"t"):GetComponent("Text")

    self.img_hero = Util.FindChild(self.tr_content ,"hero"):GetComponent("Image")

    self.img_rarity = Util.FindChild(self.tr_content ,"rarity"):GetComponent("Image")

    if Util.FindChild(self.transform,"lvUpBg") ~= nil then
        self.go_lvUp = Util.FindChild(self.tr_content ,"lvUpBg").gameObject;
        self.go_lvUp:SetActive(false);
    end

    self.img_stars = {};
    self.oldStar = self.transform:Find("content/rate").gameObject
    for i=1,6 do
        local star = Util.FindChild(self.tr_content ,"star_".. i):GetComponent("Image")    
        table.insert(self.img_stars, star);
    end

    self.newStar = self.tr_content:Find("newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.Lv = Util.FindChild(self.transform ,"lv"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")

    self.rect_exp = Util.FindChild(self.tr_content ,"cover"):GetComponent("RectTransform")
    self.exp_maxW = self.rect_exp.sizeDelta.x;

    self.img_job =  Util.FindChild(self.tr_content ,"job"):GetComponent("Image")

    self.skills = {};
    --锁定栏，技能解锁栏
    self.Sps = Util.FindChild(self.transform ,"skills").gameObject
    for i=1,4 do
        local skill = Util.FindChild(self.tr_content ,"skill_".. i):GetComponent("Image") 
        table.insert(self.skills, skill);
    end
    self.lockimg = Util.FindChild(self.tr_content ,"lock").gameObject
    self.lockimg:SetActive(false);
    self.unlockimg = Util.FindChild(self.tr_content ,"unlock").gameObject
    self.unlockimg:SetActive(false);

    if self.gameObject:GetComponent("JButton") ~= nil then
        self.ShowBtn = self.gameObject:GetComponent("JButton");
        self.ShowBtn:SetOnClickLuaCallback(function (_jb)
            self:OnTeamHeroItemClick()
        end);
        self.ShowBtn:SetOnLongPressDownLuaCallback(function (_jb)
            self:OnTeamHeroItemLongPress()
        end);
    end

    self.hraritybg=self.transform:Find("content/raritybg"):GetComponent("Image") ;


    if self.transform:Find("content/bossUp")~= nil then
        self.go_bossUp=self.transform:Find("content/bossUp").gameObject;
        self.go_bossUp:SetActive(false);
        self.tex_bossUp=self.transform:Find("content/bossUp/num"):GetComponent("Text") ;
        self.go_ups={};
        for i=1,4 do
            local _go=self.transform:Find("content/bossUp/arr"..i).gameObject;
            _go:SetActive(false);
            table.insert( self.go_ups,_go);
        end
    end


    self.UnitJoDic = UnitJoConfig.instance()
    self.SkillJoDic = SkillJoDic.instance()
end

function TeamHeroItem:SetItem(Transform, _Hero, onClick, onLongPress,isFromBoss)
    local self = {}; 
    setmetatable(self, TeamHeroItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onLongPress;


    self.isFromBoss=isFromBoss;

    self:Init()
    
    self:refreshItem(_Hero)
    return self; 
end

function TeamHeroItem:refreshItem(_Hero)
    self.HeroID = _Hero.hid;




    self.isUsed = true;
    self.Hero = _Hero;

    self.HJO = self.UnitJoDic:getCfgWithId(self.HeroID)


    if self.isFromBoss then
        local bossCfg= ActiveConfig.Cfgs.boss_cfg;
        if bossCfg~= nil then
           
            local UpHeros=bossCfg.heros;
            for i=1,#UpHeros do
                if self.HeroID==UpHeros[i].hero_id then
                    self.go_bossUp:SetActive(true);

                    local colors={};
                    colors[1]="<color=#49E7B1>%s</color>";
                    colors[2]="<color=#41C7FF>%s</color>";
                    colors[3]="<color=#CB5DFE>%s</color>";
                    colors[4]="<color=#FF3F72>%s</color>";

                    local tex=GetUITransTex(11021).." +"..UpHeros[i].add_value.."%";

                    self.tex_bossUp.text=string.format(colors[self.HJO.rarity-2],tex);
                    
                    for j=1,4 do 
                        self.go_ups[j]:SetActive(false);
                    end
                    self.go_ups[self.HJO.rarity-2]:SetActive(true);       

                end
            end
        end
    end
    
    self.Name.text = self.HJO.name;
    self.Lv.text = "LV-" .. self.Hero.lv;

    for i=1,3 do
        self.skills[i].sprite = DD.Atlas["sp3"];
    end
    self.skills[4].sprite = DD.Atlas["sp4"];

    self.lockimg:SetActive(false);
    self.unlockimg:SetActive(false);

    --是否有君临
    --[[
    local unlockCostJo = self.SkillJoDic:getCfgWithId(self.HeroID).contents
    if #unlockCostJo < 6 then
        self.skills[4].gameObject:SetActive(false);
    end
    ]]
    if self.Hero.skill_level ~= 0 then
        for i=1,self.Hero.skill_level do
            self.skills[i].sprite = DD.Atlas["sp1"];
        end
    end

    local skin = "";
    if self.Hero.skin > 0 then
        skin = "_" .. self.Hero.skin;
    end
    
    local spID = "s_" .. self.HJO.sid .. skin;
    self.img_hero.sprite = DD.HeroAtlas[spID];

    self.img_element.sprite = DD.SkillAtlas["attr_".. self.HJO.element];

    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, self.Hero.star2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = self.Hero.star2+ 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end


    self.JobID = self.HJO.job;
    self.CName = self.HJO.name;
    self.Rarity = self.HJO.rarity;
    self.img_job.sprite = DD.Atlas["b" .. self.HJO.job];

    
    if self.HJO.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas["rrare1"];
    elseif self.HJO.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas["rrare2"];
    elseif self.HJO.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas["rrare3"];
    elseif self.HJO.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas["rrare4"];
    end
    
    --self.HJO.rarity;稀有度
    self.hraritybg.sprite=DD.SkillAtlas["crare"..self.HJO.rarity]

    self:MakeLineSelect(false);
    self:SetInTeam(false)
end

function TeamHeroItem:ShowGet(b)
    self.go_get:SetActive(b)
    -- self.go_get_ps:SetActive(false)
end

function TeamHeroItem:ShowPs( )
    -- return self.go_get_ps
end

function TeamHeroItem:SetGetHero(JID)
    
end

function TeamHeroItem:SetInTeam(_bool)
    self.go_inTeam:SetActive(_bool);
end

function TeamHeroItem:OnTeamHeroItemClick()
    self.onClick(self);
end

function TeamHeroItem:OnTeamHeroItemLongPress()
    self.OnLongPress(self);
end

function TeamHeroItem:MakeLineSelect(_bool)
    self.go_select:SetActive(_bool);
end

return TeamHeroItem
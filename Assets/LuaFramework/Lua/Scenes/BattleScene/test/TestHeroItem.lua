local TestHeroItem = {}


TestHeroItem.__index = TestHeroItem

local UnitConfig = require "Config.UnitConfig"
local SkillLvConfig= require "Config.SkillLvConfig"
local StarUpConfig = import("Config.StarUpConfig")

function TestHeroItem:New(tr, onClick, onLongPress) 
    local self = {};    
    setmetatable(self, TestHeroItem);

    self.transform = tr
    self.gameObject = tr.gameObject

    self.onClick = onClick or NOP
    self.onLongPress = onLongPress or NOP

    self:init()

    return self;
end

function TestHeroItem:init( )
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
end

function TestHeroItem:refreshMe(heroCfg)
    self.HJO = heroCfg
    self.hid = heroCfg.hid
    self.Name.text = self.HJO.name;
    self.Lv.text = ""

    -- for i=1,3 do
    --     self.skills[i].sprite = DD.Atlas["sp3"];
    -- end
    -- self.skills[4].sprite = DD.Atlas["sp4"];

    self.lockimg:SetActive(false);
    self.unlockimg:SetActive(false);
    -- if self.Hero.skill_level ~= 0 then
    --     for i=1,self.Hero.skill_level do
    --         self.skills[i].sprite = DD.Atlas["sp1"];
    --     end
    -- end
    local spID = "s_" .. self.HJO.sid
    self.img_hero.sprite = DD.HeroAtlas[spID];
    self.img_element.sprite = DD.SkillAtlas["attr_".. self.HJO.element];

    self.newStar:SetActive(false)
    self.oldStar:SetActive(false)

    -- for i = 1, self.Hero.star2 do
    --     self.img_stars[i].sprite = DD.Atlas["star2"]
    -- end
    -- for i = self.Hero.star2+ 1, 6 do
    --     self.img_stars[i].sprite = DD.Atlas["star1"]
    -- end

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

function TestHeroItem:MakeLineSelect(_bool)
    self.go_select:SetActive(_bool);
end

function TestHeroItem:SetInTeam(_bool)
    self.go_inTeam:SetActive(_bool);
end

function TestHeroItem:OnTeamHeroItemClick()
    self.onClick(self);
end

function TestHeroItem:OnTeamHeroItemLongPress()
    self.onLongPress(self);
end

return TestHeroItem
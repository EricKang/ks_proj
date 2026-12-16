local HeroItem = {
    isInTeam = false
}

HeroItem.__index = HeroItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"
local SkillJoDic= require "Config.SkillLvConfig"
local StarUpConfig = import("Config.StarUpConfig")

function HeroItem:Init() 
    self.tr_content = Util.FindChild(self.transform,"content")

    if Util.FindChild(self.tr_content,"Get") ~= nil then
        self.go_get = Util.FindChild(self.tr_content,"Get").gameObject
        self.go_get_ps = Util.FindChild(self.tr_content,"qiandao_eff").gameObject
        self.go_get_ps:SetActive(false);
    end

    if Util.FindChild(self.tr_content,"makeSelset") ~= nil then
        self.go_select = Util.FindChild(self.tr_content,"makeSelset").gameObject
        if Util.FindChild(self.tr_content,"num") ~= nil then
            self.selectNum = Util.FindChild(self.tr_content,"num"):GetComponent("Text")
            self.selectNum.gameObject:SetActive(self.IsNeedSelectNum);
        end
    end

    if Util.FindChild(self.tr_content,"self") ~= nil then
        self.go_self = Util.FindChild(self.tr_content,"self"):GetComponent("Text")
    end

    self.go_inTeam = Util.FindChild(self.tr_content,"team").gameObject;
    self.go_inTeam:SetActive(false);
    self.tex_inTeam = Util.FindChild(self.go_inTeam.transform,"t"):GetComponent("Text")

    self.img_hero = Util.FindChild(self.tr_content ,"hero"):GetComponent("Image")

    self.img_rarity = Util.FindChild(self.tr_content ,"rarity"):GetComponent("Image")
    self.img_element = Util.FindChild(self.tr_content ,"element"):GetComponent("Image")

    if Util.FindChild(self.transform,"lvUpBg") ~= nil then
        self.go_lvUp = Util.FindChild(self.tr_content ,"lvUpBg").gameObject;
        self.go_lvUp:SetActive(false);
    end

    self.img_stars = {};
    self.oldStar = self.tr_content:Find("rate").gameObject
    for i=1,6 do
        local star = Util.FindChild(self.tr_content ,"star_".. i):GetComponent("Image")    
        table.insert(self.img_stars, star);
    end

    self.newStar = self.tr_content:Find("newStar").gameObject
    self.starItems = {}
    for i= 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.Lv = Util.FindChild(self.transform ,"lv"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")

    self.rect_exp = Util.FindChild(self.tr_content ,"cover"):GetComponent("RectTransform")
    self.exp_maxW = self.rect_exp.sizeDelta.x;

    --self.img_job =  Util.FindChild(self.tr_content ,"job"):GetComponent("Image")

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
            self:OnHeroItemClick()
        end);
        self.ShowBtn:SetOnLongPressDownLuaCallback(function (_jb)
            self:OnHeroItemLongPress()
        end);
    end
    self.hraritybg=self.transform:Find("content/raritybg"):GetComponent("Image") ;

    self.UnitJoDic = UnitJoConfig.instance()
    self.SkillJoDic = SkillJoDic.instance()
end

function HeroItem:SetItem(Transform, _Hero, onClick)
    local self = {}; 
    setmetatable(self, HeroItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;

    self:Init();
    self:refreshMe(_Hero)
    

    return self; 
end

function HeroItem:refreshMe(data)
    self.HeroID = data.hid;

    self.isUsed = true;
    self.Hero = data;

    self.HJO = self.UnitJoDic:getCfgWithId(self.HeroID)
    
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
    --self.img_job.sprite = DD.Atlas["b" .. self.HJO.job];

    
    if self.HJO.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas["rrare1"];
    elseif self.HJO.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas["rrare2"];
    elseif self.HJO.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas["rrare3"];
    elseif self.HJO.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas["rrare4"];
    end
    self.img_element.sprite = DD.SkillAtlas["attr_".. self.HJO.element];
    self.hraritybg.sprite=DD.SkillAtlas["crare"..self.HJO.rarity]

    self:CheckInTeam();
end

function HeroItem:CheckInTeam()
    self.go_inTeam:SetActive(false);
    self.isInTeam = false
    for i = 1, 7 do
        local team = GBIns:GetTeam(i) or {}
        for k, v in ipairs(team) do
            if v == self.HeroID then
                self.go_inTeam:SetActive(true);
                self.isInTeam = true
                return
            end
        end
    end
end

function HeroItem:OnHeroItemClick()
    self.onClick(self);
    -- logError("OnClick   " .. self.HeroID);
end

function HeroItem:OnHeroItemLongPress()
    self.OnLongPress(self);
    -- logError("OnLongPress   " .. self.HeroID);
end

function HeroItem:MakeLineSelect(_bool)
    if self.go_select ~= nil then
        self.go_select:SetActive(_bool);
        if Util.FindChild(self.tr_content ,"num") ~= nil then
            if self.transform.parent.parent.name == "EventHero" then
                Util.FindChild(self.tr_content ,"num").gameObject:SetActive(true);
            else
                Util.FindChild(self.tr_content ,"num").gameObject:SetActive(false);
            end
        end
    end
end

return HeroItem
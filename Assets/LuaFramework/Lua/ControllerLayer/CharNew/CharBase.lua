local CharBase = {}


CharBase.__index = CharBase
local RoleExpDic = import("Config.data.RoleExp")
local StarLevelDic = import("Config.data.StarLevel")
local UnitJoConfig = require "Config.UnitConfig"
local AttrItemSimple = import("..Char.AttrItemSimple")
local TeamSelectSkill = import("..Char.TeamSelectSkill")
local StarUpConfig = import("Config.StarUpConfig")

function CharBase:New(go,onskinCliclk,onViewClick,onCharmClick) 
    local self = {};    
    setmetatable(self, CharBase);

    self.gameObject = go;
    self.transform = go.transform;

    self.onskinCliclk=onskinCliclk;
    self.onViewClick=onViewClick;
    self.oncharmCliclk=onCharmClick;

    self:InitUI();


    self:Show(false);

    return self;
end

function CharBase:InitUI()
     --预览按钮
     self.btn_viewBtn = self.transform:Find("viewBtn"):GetComponent("JButton")
     self.btn_viewBtn:SetOnClickLuaCallback(
         function()
             if not CANCLICK then
                 return
             end
             self.onViewClick(self.HInfo.hid)
         end
     )
    --皮肤感按钮
    self.skinBtn = self.transform:Find("skinBtn"):GetComponent("JButton")
    self.skinBtn:SetOnClickLuaCallback(
        function()
            if not CANCLICK then
                return
            end
            
            self.onskinCliclk(self.HInfo)
        end
    )

    --好感度按钮
    self.charmBtn = self.transform:Find("charmBtn"):GetComponent("JButton")

    self.charmBtn:SetOnClickLuaCallback(
        function()
            if not CANCLICK then
                return
            end


            local dormBase=GBIns:getBuildingByBid(103);
            --未开放
            if dormBase==nil then
                PopBox:ShowPopID(20233);
                return
            end

            
            self.oncharmCliclk(self.HInfo.hid)
        end
    )

    self.moveGo = self.transform:Find("Move").gameObject
    self.atkGo = self.transform:Find("Atk").gameObject
    self.skillGo = self.transform:Find("skill").gameObject
    self.commonGo = self.transform:Find("Common").gameObject

    --职业
    self.img_job = self.transform:Find("name/jobIconbg/jobIcon"):GetComponent("Image")
    self.tex_job = self.transform:Find("name/job"):GetComponent("Text")

    self.img_element= self.transform:Find("name/element"):GetComponent("Image")

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.name2 = self.transform:Find("name/lockBtn/name"):GetComponent("Text")
    self.lv = self.transform:Find("Common/exp/lvBg/Lv"):GetComponent("Text")


    self.maxlv = self.transform:Find("Common/exp/maxLv"):GetComponent("Text")
    self.img_rarity = self.transform:Find("Common/rates/Rarity"):GetComponent("Image")

    self.img_exp_cover = self.transform:Find("Common/exp/expBg/expBgCover"):GetComponent("Image")
    self.img_exp_cover.fillAmount = 0

    self.tex_attrs = {}
    for i = 1, 5 do
        local go_attr_num2 = self.transform:Find("Common/attrs/attr" .. i).gameObject
        local attr_num2 = AttrItemSimple:New(go_attr_num2)
        table.insert(self.tex_attrs, attr_num2)
    end

    self.img_stars = {}
    self.oldStar = self.transform:Find("Common/rates/rate").gameObject
    for i = 0, 5 do
        local star2 = self.transform:Find("Common/rates/rate/star (" .. i .. ")"):GetComponent("Image")
        table.insert(self.img_stars, star2)
    end

    self.newStar = self.transform:Find("Common/rates/newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.img_move = self.transform:Find("Move/img"):GetComponent("Image")
    self.img_move2 = self.transform:Find("Move/img2"):GetComponent("Image")
    self.img_atk = self.transform:Find("Atk/img"):GetComponent("Image")
    self.img_atk2 = self.transform:Find("Atk/img2"):GetComponent("Image")

    self.skills = {}
    local go_ms = self.transform:Find("skill/finalskill").gameObject
    local ms = TeamSelectSkill:New(go_ms, true)
    table.insert(self.skills, ms)
    local go_s1 = self.transform:Find("skill/skill1").gameObject
    local s1 = TeamSelectSkill:New(go_s1, false)
    table.insert(self.skills, s1)
    local go_s2 = self.transform:Find("skill/skill2").gameObject
    local s2 = TeamSelectSkill:New(go_s2, false)
    table.insert(self.skills, s2)

    --记录位置
    self.InitPos = {}

end

function CharBase:leftmove(x)

end

function CharBase:returninit()

end

function CharBase:RefeshInfo()
    if self.HInfo == nil then
        return
    end

    self.UnitJoDic = UnitJoConfig.instance()
    
    local hInfo = self.HInfo


    local heroJo = self.UnitJoDic:getCfgWithId(hInfo.hid)

    self.img_element.sprite = DD.SkillAtlas["attr_".. heroJo.element];
    self.img_job.sprite = DD.Atlas["b" .. heroJo.job]
    self.tex_job.text = " - " .. heroJo.job_name

    --长按职业信息
    --img_job.gameObject.GetComponent<JobPress>().ItemType = (int)heroJo.Job;

    self.lv.text = "" .. hInfo.lv
    self.maxlv.text = "    " .. StarLevelDic[hInfo.star].lv

    local e_now = hInfo.exp
    local e_max = RoleExpDic[hInfo.lv].exp

    self.img_exp_cover.fillAmount = 1 - (e_now / e_max)

    self.img_rarity.sprite = DD.Atlas["rare" .. (heroJo.rarity - 2)]

    self.tex_attrs[1]:SetAttr("atk", hInfo:CalcHeroProp("atk"), heroJo.attr)
    self.tex_attrs[2]:SetAttr("def1", hInfo:CalcHeroProp("def1"))
    self.tex_attrs[3]:SetAttr("def2", hInfo:CalcHeroProp("def2"))
    self.tex_attrs[4]:SetAttr("luk", hInfo:CalcHeroProp("luk"))
    self.tex_attrs[5]:SetAttr("hp", hInfo:CalcHeroProp("hp"))

    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, hInfo.star2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = hInfo.star2+ 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end


    self.name.text = heroJo.name
    self.name2.text = heroJo.name

    self.skills[1]:SetSkill(heroJo.ult, heroJo.sid, hInfo)
    local ss = string.split(heroJo.active, "|")
    self.skills[2]:SetSkill(ss[1], heroJo.sid, hInfo)
    self.skills[3]:SetSkill(ss[2], heroJo.sid, hInfo)

    self.img_move.sprite = DD.Atlas["mov_" .. heroJo.move]
    self.img_move2.sprite = DD.Atlas["mov_" .. heroJo.move]
    self.img_atk.sprite = DD.Atlas["atk_" .. heroJo.job]
    self.img_atk2.sprite = DD.Atlas["atk_" .. heroJo.job]
    self.img_move:SetNativeSize()
    self.img_move2:SetNativeSize()
    self.img_atk:SetNativeSize()
    self.img_atk2:SetNativeSize()
end


function CharBase:SetHeroInfo(info)
    self.HInfo=info;
    self:RefeshInfo();
end

function CharBase:Show(bool)
    self.gameObject:SetActive(bool);
end

function CharBase:ShowElement(b)
    self.btn_viewBtn.gameObject:SetActive(b)
    self.skinBtn.gameObject:SetActive(b)
    self.charmBtn.gameObject:SetActive(b)
    self.moveGo:SetActive(b)
    self.atkGo:SetActive(b)
    self.skillGo:SetActive(b)
    self.commonGo:SetActive(b)
end

return CharBase
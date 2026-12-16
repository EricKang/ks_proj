local AsyncUI = require("Utils.AsyncUI")
local GuideControllerLayer = {
    archiveType = nil,
    onlyone = false
}

GuideControllerLayer.__index = GuideControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local StoryControllerLayer = require "ControllerLayer.StoryControllerLayer"

local MenuTagItem = import(".MenuTag.MenuTagItem")
local GuideHeroItem = import("ControllerLayer.Guide.GuideHeroItem")
local GuideDressItem = import("ControllerLayer.Guide.GuideDressItem")
local GuideMonsterItem = import("ControllerLayer.Guide.GuideMonsterItem")
local GuideFetterItem = import("ControllerLayer.Guide.GuideFetterItem")
local GuidePowerItem = import("ControllerLayer.Guide.GuidePowerItem")
local GuideCvItemItem = import("ControllerLayer.Guide.GuideCvItemItem")
local GuideActItem = import("ControllerLayer.Guide.GuideActItem")
local GuidePreviewItem = import("ControllerLayer.Guide.GuidePreviewItem")
local GuideStageItem = import("ControllerLayer.Guide.GuideStageItem")
local GuideStageTypeItem = import("ControllerLayer.Guide.GuideStageTypeItem")
local skillSimpleInfo = import("ControllerLayer.NewBase.skillSimpleInfo")
local BdItemSimple = import("ControllerLayer.Dress.BdItemSimple")
local DiaryControllerLayer = import("ControllerLayer.NewBase.DiaryControllerLayer")

local ManualJoConfig = require "Config.ManualConfig"
local DressJoConfig = require "Config.DressConfig"
local UnitConfig = require "Config.UnitConfig"
local RoleCvJoDic = require "Config.RoleCvConfig"
local StageDic = require "Config.StageConfig"
local ChapterDic = require "Config.ChapterConfig"
local StoryConfig = import("Config.StoryConfig")
local Relation2Config = import("Config.Relation2Config")
local StageConfig = import("Config.StageConfig")

function GuideControllerLayer:New(tr, onfinished, onAllfinish, showParentFunc, onloadcomplete)
    local self = {}
    setmetatable(self, GuideControllerLayer)
    self.tr = tr
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.showParentFunc = showParentFunc
    self._uiClass = GuideControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.GuideControllerLayer", AsyncUI.pack(tr, onfinished, onAllfinish, showParentFunc), onloadcomplete)
end

function GuideControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Guide/GuideDressItem",
        "UI/Guide/GuideFetterItem",
        "UI/Guide/GuideHeroItem",
        "UI/Guide/GuidePowerItem"
    }, oncomplete)
end

function GuideControllerLayer:afterpreload(tr, onfinished, onAllfinish, showParentFunc)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    self.transform = tr
    self.gameObject = tr.gameObject
    -- copyBlackBorder(self.transform)

    self.showParentFunc = showParentFunc

    self.rootBg = self.transform:Find("bg").gameObject
    self.rootTitle = self.transform:Find("title").gameObject
    self.rootMenus = self.transform:Find("menu").gameObject

    --根目录
    self.go_Hero = Util.FindChild(self.transform, "Hero").gameObject
    self.go_Dress = Util.FindChild(self.transform, "Dress").gameObject
    self.go_Monster = Util.FindChild(self.transform, "Monster").gameObject
    self.go_Diary = Util.FindChild(self.transform, "Diary").gameObject
    self.go_Power = Util.FindChild(self.transform, "Power").gameObject
    self.go_Type = Util.FindChild(self.transform, "Types").gameObject
    self.go_HeroType = Util.FindChild(self.go_Type.transform, "HeroType").gameObject
    self.go_HeroType:SetActive(false)
    self.go_DressType = Util.FindChild(self.go_Type.transform, "DressType").gameObject
    self.go_DressType:SetActive(false)
    self.go_MonsterType = Util.FindChild(self.go_Type.transform, "MonsterType").gameObject
    self.go_MonsterType:SetActive(false)

    self.Code = Util.FindChild(self.transform, "Code"):GetComponent("Text")
    self.go_Painter = Util.FindChild(self.transform, "Painter").gameObject
    self.go_CCV = Util.FindChild(self.transform, "CCV").gameObject
    self.go_JCV = Util.FindChild(self.transform, "JCV").gameObject

    --英文版适配
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_maint = self.go_Diary.transform:Find("btnMain/t")
            self.tr_maint.transform.localPosition = Vector3(self.tr_maint.transform.localPosition.x-18,self.tr_maint.transform.localPosition.y,0)
            self.tr_eventt = self.go_Diary.transform:Find("btnEvent/t")
            self.tr_eventt.transform.localPosition = Vector3(self.tr_eventt.transform.localPosition.x-16,self.tr_eventt.transform.localPosition.y,0)
            --self.tr_eventt_en = self.go_Diary.transform:Find("btnEvent/engt")
            --self.tr_eventt_en.transform.localPosition = Vector3(self.tr_eventt_en.transform.localPosition.x,self.tr_eventt_en.transform.localPosition.y,0)
            self.tr_favort = self.go_Diary.transform:Find("btnFavor/t")
            self.tr_favort.transform.localPosition = Vector3(self.tr_favort.transform.localPosition.x-16,self.tr_favort.transform.localPosition.y,0)
            self.tr_cluebg = self.go_Diary.transform:Find("btnClue/bg")
            self.tr_cluebg.sizeDelta = Vector2(180,36)
            self.tr_cluebg.transform.localPosition = Vector3(self.tr_cluebg.transform.localPosition.x-16.8,self.tr_cluebg.transform.localPosition.y,0)
            self.tr_cluearr = self.go_Diary.transform:Find("btnClue/bg/arrow")
            self.tr_cluearr.transform.localPosition = Vector3(self.tr_cluearr.transform.localPosition.x-19,self.tr_cluearr.transform.localPosition.y,0)
            

            self.fettertag_t1 = self.go_Power.transform:Find("Type/Hero_FetterTag/notselect/t"):GetComponent("Text")
            self.fettertag_t2 = self.go_Power.transform:Find("Type/Hero_FetterTag/select/t"):GetComponent("Text")
            self.powertag_t1 = self.go_Power.transform:Find("Type/Power_FetterTag/notselect/t"):GetComponent("Text")
            self.powertag_t2 = self.go_Power.transform:Find("Type/Power_FetterTag/select/t"):GetComponent("Text")
            self.fettertag_t1.fontSize = 26
            self.fettertag_t2.fontSize = 26
            self.powertag_t1.fontSize = 26
            self.powertag_t2.fontSize = 26


            self.tr_event_ent = self.go_Diary.transform:Find("btnEvent/engt")
            self.tr_favor_ent = self.go_Diary.transform:Find("btnFavor/engt")
            self.tr_clue_ent= self.go_Diary.transform:Find("btnClue/engt")
            self.tr_branch_ent = self.go_Diary.transform:Find("btnBranch/engt")

            self.tr_event_ent.gameObject:SetActive(false)
            self.tr_favor_ent.gameObject:SetActive(false)
            self.tr_clue_ent.gameObject:SetActive(false)
            self.tr_branch_ent.gameObject:SetActive(false)
            

            --self.tr_favort_en = self.go_Diary.transform:Find("btnFavor/engt")
            --self.tr_favort_en.transform.localPosition = Vector3(self.tr_favort_en.transform.localPosition.x,self.tr_favort_en.transform.localPosition.y,0)
            
        end
        if getCurrentLan() == "Thai" then
           self.hero_tex =  self.go_Hero.transform:Find("num/numtex"):GetComponent("RectTransform")
           self.hero_tex.sizeDelta = Vector2(292.8,50)
           self.dress_tex =  self.go_Dress.transform:Find("num/numtex"):GetComponent("RectTransform")
           self.dress_tex.sizeDelta = Vector2(292.8,50)
           self.monster_tex =  self.go_Monster.transform:Find("num/numtex"):GetComponent("RectTransform")
           self.monster_tex.sizeDelta = Vector2(292.8,50)
        end
    end


    self.go_Diary.transform:Find("btnMain"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDiaryClick(1)
        end, true, false)
    )
    self.go_Diary.transform:Find("btnFavor"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDiaryClick(2)
        end, true, false)
    )
    self.go_Diary.transform:Find("btnBranch"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDiaryClick(3)
        end, true, false)
    )
    self.go_Diary.transform:Find("btnClue"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDiaryClick(4)
        end, true, false)
    )
    self.go_Diary.transform:Find("btnEvent"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDiaryClick(5)
        end, true, false)
    )

    --总Tag页
    local Tag_Hero = MenuTagItem:SetItem(Util.FindChild(self.transform, "MenuTag_Hero").gameObject)
    local Tag_Dress = MenuTagItem:SetItem(Util.FindChild(self.transform, "MenuTag_Dress").gameObject)
    local Tag_Monster = MenuTagItem:SetItem(Util.FindChild(self.transform, "MenuTag_Monster").gameObject)
    local Tag_Story = MenuTagItem:SetItem(Util.FindChild(self.transform, "MenuTag_Story").gameObject)
    local Tag_Power = MenuTagItem:SetItem(Util.FindChild(self.transform, "MenuTag_Power").gameObject)
    Tag_Hero.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    Tag_Dress.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    Tag_Monster.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    Tag_Story.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(4)
        end, true, false)
    )
    Tag_Power.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(5)
        end, true, false)
    )
    -- 当前版本   关闭羁绊
    -- Tag_Power.gameObject:SetActive(false)
    self.MenuTags = {}
    SystemLock:New(Tag_Power.transform:Find("sysLock"), "fetter", Tag_Power.gameObject:GetComponent("JButton"))
    table.insert(self.MenuTags, Tag_Hero)
    table.insert(self.MenuTags, Tag_Dress)
    table.insert(self.MenuTags, Tag_Monster)
    table.insert(self.MenuTags, Tag_Story)
    table.insert(self.MenuTags, Tag_Power)

    --返回
    local backBtn =
        Util.FindChild(self.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    local backBtn_HeroDressType =
        Util.FindChild(self.transform, "backBtn_Type"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCloseTypeClick()
        end, true, false)
    )

    --左下角预览
    self.NowIndex = self.go_Type.transform:Find("HeroListInfo/nowindex"):GetComponent("Text")
    self.IndexNum = self.go_Type.transform:Find("HeroListInfo/num"):GetComponent("Text")
    self.PreviewList = {}
    for i = 1, 3 do
        local go = GuidePreviewItem:SetItem(self.go_Type.transform:Find("HeroListInfo/heros/heroItem" .. i))
        table.insert(self.PreviewList, go)
    end

    --------角色
    self.HeroItems = {}
    self.tr_HeroRoot = self.go_Hero.transform
    LuaResManager:loadRes(
        "Guide",
        "GuideHeroItem",
        AsyncUI.action(function(_prefab)
            self.Hero_item = newObject(_prefab)
            self.Hero_item.transform:SetParent(self.transform)
            self.Hero_item:SetActive(false)
        end, true, false)
    )
    --CV
    self.CVItems = {}
    self.tr_HeroVoice = self.go_HeroType.transform:Find("Voice/CV/Mask/List")
    self.go_cvS = self.tr_HeroVoice:Find("cvselectitem").gameObject
    self.go_cvS:SetActive(false)
    for i = 1, 30 do
        local go = GameObject.Instantiate(self.go_cvS)
        go.transform:SetParent(self.tr_HeroVoice)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        table.insert(self.CVItems, go)
    end

    self.ActItems = {}
    self.tr_heroActRoot = self.go_HeroType.transform:Find("Action/btns")
    self.go_heroActItem = self.tr_heroActRoot:Find("actionbtn").gameObject
    self.go_heroActItem:SetActive(false)
    for i = 1, 8 do
        local go = GameObject.Instantiate(self.go_heroActItem)
        go.transform:SetParent(self.tr_heroActRoot)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        table.insert(self.ActItems, go)
    end

    --角色Tag页
    self.heroNull = self.go_HeroType.transform:Find("null").gameObject

    self.go_HeroInfo = Util.FindChild(self.go_HeroType.transform, "Info").gameObject
    self.go_HeroVoice = Util.FindChild(self.go_HeroType.transform, "Voice").gameObject
    self.go_HeroAction = Util.FindChild(self.go_HeroType.transform, "Action").gameObject
    self.go_HeroSkill = Util.FindChild(self.go_HeroType.transform, "Skill").gameObject
    local HeroInfoBtn = MenuTagItem:SetItem(Util.FindChild(self.transform, "Hero_InfoTag").gameObject)
    local HeroVoiceBtn = MenuTagItem:SetItem(Util.FindChild(self.transform, "Hero_VoiceTag").gameObject)
    local HeroActonBtn = MenuTagItem:SetItem(Util.FindChild(self.transform, "Hero_ActionTag").gameObject)
    local HeroSkillBtn = MenuTagItem:SetItem(Util.FindChild(self.transform, "Hero_SkillTag").gameObject)
    HeroInfoBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_HeroMenu(1)
        end, true, false)
    )
    HeroVoiceBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_HeroMenu(2)
        end, true, false)
    )
    HeroActonBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_HeroMenu(3)
        end, true, false)
    )
    HeroSkillBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_HeroMenu(4)
        end, true, false)
    )

    self.heroCVBtn = HeroVoiceBtn.transform:GetComponent("JButton")
    self.heroActionBtn = HeroActonBtn.transform:GetComponent("JButton")

    self.heroActionLock = HeroActonBtn.transform:Find("lock").gameObject
    self.heroCVLock = HeroVoiceBtn.transform:Find("lock").gameObject

    self.HeroMenuTags = {}
    table.insert(self.HeroMenuTags, HeroInfoBtn)
    table.insert(self.HeroMenuTags, HeroVoiceBtn)
    table.insert(self.HeroMenuTags, HeroActonBtn)
    table.insert(self.HeroMenuTags, HeroSkillBtn)

    self.name = Util.FindChild(self.go_HeroInfo.transform, "name"):GetComponent("Text")
    self.sex = Util.FindChild(self.go_HeroInfo.transform, "sex"):GetComponent("Text")
    self.h = Util.FindChild(self.go_HeroInfo.transform, "h"):GetComponent("Text")
    self.w = Util.FindChild(self.go_HeroInfo.transform, "w"):GetComponent("Text")
    self.age = Util.FindChild(self.go_HeroInfo.transform, "age"):GetComponent("Text")
    self.birth = Util.FindChild(self.go_HeroInfo.transform, "birth"):GetComponent("Text")
    self.like = Util.FindChild(self.go_HeroInfo.transform, "like"):GetComponent("Text")
    self.dislike = Util.FindChild(self.go_HeroInfo.transform, "dislike"):GetComponent("Text")
    self.camp = Util.FindChild(self.go_HeroInfo.transform, "camp"):GetComponent("Text")
    self.bginfo = Util.FindChild(self.go_HeroInfo.transform, "bginfo"):GetComponent("Text")
    self.bgInfoLock = Util.FindChild(self.go_HeroInfo.transform, "bgInfoLock").gameObject

    local skillContent = self.go_HeroSkill.transform:Find("List/Mask/List")

    self.img_move = skillContent:Find("range/Move/img"):GetComponent("Image")
    self.img_move2 = skillContent:Find("range/Move/img2"):GetComponent("Image")
    self.img_atk = skillContent:Find("range/Atk/img"):GetComponent("Image")
    self.img_atk2 = skillContent:Find("range/Atk/img2"):GetComponent("Image")

    for i = 1, 3 do
        self["skillItem" .. i] = skillSimpleInfo:New(skillContent:Find("skill/skill" .. i), i == 3)
    end

    self.num_hero = Util.FindChild(self.go_Hero.transform, "numtex"):GetComponent("Text")
    self.ShowCountHero = 0

    --------纪年
    self.DressItems = {}
    self.tr_DressRoot = self.go_Dress.transform
    LuaResManager:loadRes(
        "Guide",
        "GuideDressItem",
        AsyncUI.action(function(_prefab)
            self.Dress_item = newObject(_prefab)
            self.Dress_item.transform:SetParent(self.transform)
            self.Dress_item:SetActive(false)
        end, true, false)
    )

    self.dressid = Util.FindChild(self.go_DressType.transform, "id"):GetComponent("Text")
    self.dressinfo = Util.FindChild(self.go_DressType.transform, "bginfo"):GetComponent("Text")
    self.dressInfoLock = Util.FindChild(self.go_DressType.transform, "dressInfoLock").gameObject
    self.tr_lizhuang = Util.FindChild(self.go_DressType.transform, "lzbg")
    self.lizhuang = Util.FindChild(self.go_DressType.transform, "lizhuang"):GetComponent("Image")
    self.dressname = Util.FindChild(self.go_DressType.transform, "name"):GetComponent("Text")
    self.dressBDItem = BdItemSimple:New(Util.FindChild(self.go_DressType.transform, "BdItem"))

    self.num_dress = Util.FindChild(self.go_Dress.transform, "numtex"):GetComponent("Text")

    self.dressNull = self.go_DressType.transform:Find("null").gameObject
    self.ShowCountDress = 0
    --------怪物
    self.MonsterItems = {}
    self.tr_MonsterRoot = self.go_Monster.transform
    LuaResManager:loadRes(
        "Guide",
        "GuideHeroItem",
        AsyncUI.action(function(_prefab)
            self.Monster_item = newObject(_prefab)
            self.Monster_item.transform:SetParent(self.transform)
            self.Monster_item:SetActive(false)
        end, true, false)
    )

    self.monsterid = Util.FindChild(self.go_MonsterType.transform, "id"):GetComponent("Text")
    self.monstername = Util.FindChild(self.go_MonsterType.transform, "name"):GetComponent("Text")
    self.monsterinfo = Util.FindChild(self.go_MonsterType.transform, "bginfo"):GetComponent("Text")
    self.monsterinfo2 = Util.FindChild(self.go_MonsterType.transform, "bginfo2"):GetComponent("Text")

    self.monsterInfoGo1 = Util.FindChild(self.go_MonsterType.transform, "info").gameObject
    self.monsterInfoGo2 = Util.FindChild(self.go_MonsterType.transform, "info2").gameObject
    self.monsterInfoLock = Util.FindChild(self.go_MonsterType.transform, "infoLock").gameObject

    local monsterContent = self.go_MonsterType.transform:Find("Info/List/Mask/List")

    self.monsterRangeGo = monsterContent:Find("range").gameObject
    self.monsterRangeLine = monsterContent:Find("line2").gameObject

    self.monsterMove1 = monsterContent:Find("range/Move/img"):GetComponent("Image")
    self.monsterMove2 = monsterContent:Find("range/Move/img2"):GetComponent("Image")
    self.monsterAtk1 = monsterContent:Find("range/Atk/img"):GetComponent("Image")
    self.monsterAtk2 = monsterContent:Find("range/Atk/img2"):GetComponent("Image")

    self.num_monster = Util.FindChild(self.go_Monster.transform, "numtex"):GetComponent("Text")
    self.ShowCountMonster = 0

    --------剧情

    --------势力羁绊
    self.IsPowerInit = false
    self.IsFetterInit = false
    self.go_FetterType = self.go_Power.transform:Find("HeroList").gameObject
    self.go_PowerType = self.go_Power.transform:Find("PowerList").gameObject
    self.tr_fetteritem_root = self.go_Power.transform:Find("HeroList/Mask/List")
    self.tr_poweritem_root = self.go_Power.transform:Find("PowerList/Mask/List")
    --隐藏羁绊
    -- self.go_Power.transform:Find("Type").gameObject:SetActive(false)
    local Hero_FetterTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "Hero_FetterTag").gameObject)
    local Power_FetterTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "Power_FetterTag").gameObject)
    Hero_FetterTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_FetterMenuTags(1)
        end, true, false)
    )
    Power_FetterTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_FetterMenuTags(2)
        end, true, false)
    )
    self.FetterMenuTags = {}
    table.insert(self.FetterMenuTags, Hero_FetterTag)
    table.insert(self.FetterMenuTags, Power_FetterTag)

    LuaResManager:loadRes(
        "Guide",
        "GuidePowerItem",
        AsyncUI.action(function(_prefab)
            self.Power_item = newObject(_prefab)
            self.Power_item.transform:SetParent(self.transform)
            self.Power_item:SetActive(false)
        end, true, false)
    )
    LuaResManager:loadRes(
        "Guide",
        "GuideFetterItem",
        AsyncUI.action(function(_prefab)
            self.Fetter_item = newObject(_prefab)
            self.Fetter_item.transform:SetParent(self.transform)
            self.Fetter_item:SetActive(false)
        end, true, false)
    )

    --ScrollView表
    self.ShowList_Hero = {}
    self.ShowList_Dress = {}
    self.ShowList_Monster = {}
    self.SCView_Hero = self.tr_HeroRoot:GetComponent("SuperScrollViewController")
    self.SCView_Dress = self.tr_DressRoot:GetComponent("SuperScrollViewController")
    self.SCView_Monster = self.tr_MonsterRoot:GetComponent("SuperScrollViewController")
    --self.SCView_Story = self.tr_StoryRoot:GetComponent("SuperScrollViewController");

    self.ManualJoDic = ManualJoConfig.instance()

    self.LoopShowold = Vector3(0, 0, 0)
    self.mouseMove = 0
    self.mouseDownPosX = 0

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.SelectIndex = 1
    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    if not GBIns:isTutoEnd("Guilde") then
    -- TutoInfoBox:ShowMultiTutoImg2({49, 50, 51, 52, 53, 54, 55, 56, 57}, nil)
    -- GBIns:saveTuto(
    --     "Guilde",
    --     function()
    --     end,
    --     function()
    --     end,
    --     true
    -- )
    end

    return self

end

--显示系统规则
function GuideControllerLayer:onRuleBtnClick()
    if self.SelectIndex == 1 then
        TutoInfoBox:ShowMultiTutoImg2({"data_hero1", "data_hero2", "data_hero3", "data_hero4", "data_hero5"}, nil)
    end
    if self.SelectIndex == 2 then
        TutoInfoBox:ShowMultiTutoImg2({"data_dress1", "data_dress2"}, nil)
    end
    if self.SelectIndex == 3 then
        TutoInfoBox:ShowMultiTutoImg2({"data_target1", "data_target2"}, nil)
    end
    if self.SelectIndex == 4 then
        TutoInfoBox:ShowMultiTutoImg2({"data_note", "data_story1", "data_story2", "data_dream", "data_love"}, nil)
    end
    if self.SelectIndex == 5 then
        TutoInfoBox:ShowMultiTutoImg2({"data_support1", "data_support2"}, nil)
    end
end

function GuideControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self:MakeSelect(1)
    end
    if not (bool) then
        self:StopRefeshGuideStageType()
        self:StopFetterPowerCon()
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--Tag页切换
function GuideControllerLayer:MakeSelect(index)
    self.SelectIndex = index

    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self.go_Hero:SetActive(false)
    self.go_Dress:SetActive(false)
    self.go_Monster:SetActive(false)
    self.go_Diary:SetActive(false)
    self.go_Power:SetActive(false)
    self.go_Type:SetActive(false)

    self:StopRefeshGuideStageType()
    self:StopFetterPowerCon()

    if index == 1 then
        --角色
        self.go_Hero:SetActive(true)
        if #self.HeroItems ~= 0 then
            self:ContiRefesh(1)
        else
            self:RefeshUnit(1)
        end
    elseif index == 2 then
        --纪年
        self.go_Dress:SetActive(true)
        if #self.DressItems ~= 0 then
            self:ContiRefesh(2)
        else
            self:RefeshUnit(2)
        end
    elseif index == 3 then
        --怪物
        self.go_Monster:SetActive(true)
        if #self.MonsterItems ~= 0 then
            self:ContiRefesh(3)
        else
            self:RefeshUnit(3)
        end
    elseif index == 4 then
        --剧情
        self.go_Diary:SetActive(true)
    elseif index == 5 then
        --势力羁绊
        self.go_Power:SetActive(true)
        self:MakeSelect_FetterMenuTags(1)
    end

    self.NowSelectTagIndex = index
end

function GuideControllerLayer:onBackBtnClick()
    self:Show(false)
    self:onfinished()
end

function GuideControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

function GuideControllerLayer:onCloseTypeClick()
    if self.archiveType == 1 then
        self:UnLoadHeroFg()
    end
    self.NowSpine = nil
    self.go_Type:SetActive(false)

    self.rootBg:SetActive(true)
    self.rootTitle:SetActive(true)
    self.rootMenus:SetActive(true)
    self.go_Hero:SetActive(self.archiveType == 1)
    self.go_Dress:SetActive(self.archiveType == 2)
    self.go_Monster:SetActive(self.archiveType == 3)

    self.archiveType = nil

    --删除一个返回键
    DD:DelOneBackBtn()
end

---------------------------------------------------------------------------人物部分
---------------------------------------------------------------------------人物部分
---------------------------------------------------------------------------人物部分

--刷新人物
function GuideControllerLayer:RefeshUnit(index)
    self:GetUnitList(index)

    if index == 1 then
        --角色
        self.SCView_Hero:NewScroll(
            self.Hero_item,
            #self.ShowList_Hero,
            AsyncUI.action(function(Tr_item, _ItemId)
                self:OnRefeshUnit(index, Tr_item, _ItemId + 1)
            end, true, false)
        )

        self.num_hero.text = self.ShowCountHero .. "/" .. self.ManualJoDic.HeroCount
    elseif index == 2 then
        --纪年
        self.SCView_Dress:NewScroll(
            self.Dress_item,
            #self.ShowList_Dress,
            AsyncUI.action(function(Tr_item, _ItemId)
                self:OnRefeshUnit(index, Tr_item, _ItemId + 1)
            end, true, false)
        )

        self.num_dress.text = self.ShowCountDress .. "/" .. self.ManualJoDic.DressCount
    elseif index == 3 then
        --怪物
        self.SCView_Monster:NewScroll(
            self.Monster_item,
            #self.ShowList_Monster,
            AsyncUI.action(function(Tr_item, _ItemId)
                self:OnRefeshUnit(index, Tr_item, _ItemId + 1)
            end, true, false)
        )

        self.num_monster.text = self.ShowCountMonster .. "/" .. self.ManualJoDic.MonsterCount
    end
end

--刷新人物(不删除原有人物,切Tag的时候用)
function GuideControllerLayer:ContiRefesh()
    local index = self.NowSelectTagIndex
    if index == 1 then
        --角色
        self:GetUnitList(index)
        self.SCView_Hero:ContinueScroll(#self.ShowList_Hero)
    elseif index == 2 then
        --纪年
        self:GetUnitList(index)
        self.SCView_Dress:ContinueScroll(#self.ShowList_Dress)
    elseif index == 3 then
        --怪物
        self:GetUnitList(index)
        self.SCView_Monster:ContinueScroll(#self.ShowList_Monster)
    elseif index == 4 then
        --
        -- self:GetUnitList(index);
        -- self.SCView_Power:ContinueScroll(#self.ShowList_Power);
    elseif index == 5 then

    --怪物
    -- self:GetUnitList(index);
    -- self.SCView_Fetter:ContinueScroll(#self.ShowList_Fetter);
    end
end

--创建单个人物、纪年、怪物
function GuideControllerLayer:OnRefeshUnit(index, _transform, ID)
    if index == 1 then
        local hi =
            GuideHeroItem:SetItem_Hero(
            _transform,
            self.ShowList_Hero[ID],
            AsyncUI.action(function(_ui)
                self:OnUnitItemCkick(index, _ui)
            end, true, false)
        )
        table.insert(self.HeroItems, hi)
    elseif index == 2 then
        local hi =
            GuideDressItem:SetItem_Hero(
            _transform,
            self.ShowList_Dress[ID],
            AsyncUI.action(function(_ui)
                self:OnUnitItemCkick(index, _ui)
            end, true, false)
        )
        table.insert(self.DressItems, hi)
    elseif index == 3 then
        local hi =
            GuideMonsterItem:SetItem_Hero(
            _transform,
            self.ShowList_Monster[ID],
            AsyncUI.action(function(_ui)
                self:OnUnitItemCkick(index, _ui)
            end, true, false)
        )
        table.insert(self.MonsterItems, hi)
    end
end

--从表里拿人物
function GuideControllerLayer:GetUnitList(index)
    self.ShowList_Hero = {}
    self.ShowList_Dress = {}
    self.ShowList_Monster = {}
    self.HeroItems = {}
    self.DressItems = {}
    self.MonsterItems = {}
    self.ShowCountHero = 0
    self.ShowCountDress = 0
    self.ShowCountMonster = 0

    if index == 1 then
        local ManualList = self.ManualJoDic:getHeroList()
        for k, v in pairs(ManualList) do
            table.insert(self.ShowList_Hero, v)
            if GBIns:getHeroById(v.id) ~= nil then
                self.ShowCountHero = self.ShowCountHero + 1
            end
        end
    elseif index == 2 then
        local ManualList = self.ManualJoDic:getDressList()
        for k, v in pairs(ManualList) do
            table.insert(self.ShowList_Dress, v)
            if GBIns:isDressUnlock(v.id) then
                self.ShowCountDress = self.ShowCountDress + 1
            end
        end
    elseif index == 3 then
        local ManualList = self.ManualJoDic:getMonsterList()
        for k, v in pairs(ManualList) do
            table.insert(self.ShowList_Monster, v)
            if GBIns:isStageUnlock(v.unlock) then
                self.ShowCountMonster = self.ShowCountMonster + 1
            end
        end
    end

    if index == 1 then --角色
        self:SortList(1, self.ShowList_Hero)
    elseif index == 2 then --纪年
        self:SortList(2, self.ShowList_Dress)
    elseif index == 3 then --怪物
        self:SortList(3, self.ShowList_Monster)
    end
end

function GuideControllerLayer:SortList(index, ShowList)
    table.sort(
        ShowList,
        AsyncUI.action(function(a, b)
            local havea = a.id
            local haveb = b.id

            if index == 1 then
                if GBIns:getHeroWithHeroId(a.id) ~= nil then
                    havea = havea - 100000
                end
                if GBIns:getHeroWithHeroId(b.id) ~= nil then
                    haveb = haveb - 100000
                end
            elseif index == 2 then
                if GBIns:isDressUnlock(a.id) then
                    havea = havea - 100000
                end
                if GBIns:isDressUnlock(b.id) then
                    haveb = haveb - 100000
                end
            elseif index == 3 then
                if GBIns:isStageUnlock(a.unlock) then
                    havea = havea - 100000
                end
                if GBIns:isStageUnlock(b.unlock) then
                    haveb = haveb - 100000
                end
            end

            return havea < haveb
        end, true, false)
    )
end

--点击头像显示详情
function GuideControllerLayer:OnUnitItemCkick(Type, _hi)
    if not (_hi.IsOpen) then
        if Type == 1 then
            -- PopBox:ShowPopID(20005)
        elseif Type == 2 then
            -- PopBox:ShowPopID(20006)
        elseif Type == 3 then
            PopBox:ShowPopID(20007)
            return
        end
    end

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onCloseTypeClick()
        end, true, false)
    )

    self.go_Type:SetActive(true)

    self.go_HeroType:SetActive(false)
    self.go_DressType:SetActive(false)
    self.go_MonsterType:SetActive(false)
    self.go_CCV:SetActive(false)
    self.go_JCV:SetActive(false)
    self.go_Painter:SetActive(false)
    self.Code.gameObject:SetActive(false)

    self.archiveType = Type

    self.rootBg:SetActive(false)
    self.rootTitle:SetActive(false)
    self.rootMenus:SetActive(false)
    self.go_Hero:SetActive(false)
    self.go_Dress:SetActive(false)
    self.go_Monster:SetActive(false)

    if Type == 1 then
        --角色信息
        self.HeroNow = _hi
        self.go_HeroType:SetActive(true)
        self:RefeshHeroInfo(_hi)
        self:MakeSelect_HeroMenu(1)
    elseif Type == 2 then
        --纪年信息
        self.go_DressType:SetActive(true)
        self:RefeshDressInfo(_hi)
    elseif Type == 3 then
        --怪物信息
        self.go_MonsterType:SetActive(true)
        self:RefeshMonsterInfo(_hi)
    end
end

function GuideControllerLayer:RefeshHeroInfo(_hi)
    if _hi == nil then
        return
    end

    self.HeroNow = _hi
    self:LoadHeroFg(_hi.HJO.sid)
    self:RefeshAllCvItems(_hi.HeroID)
    local heroJo = _hi.HJO
    local MJO = _hi.MJO

    for i = 1, 8 do
        self.ActItems[i] =
            GuideActItem:SetAct(
            self.ActItems[i].transform,
            i,
            nil,
            AsyncUI.action(function(_ai)
                self:OnGuideActItemClick(_ai)
            end, true, false)
        )
    end

    self.ActItems[3] =
        GuideActItem:SetAct(
        self.ActItems[3].transform,
        3,
        heroJo.Skills[1],
        AsyncUI.action(function(_ai)
            self:OnGuideActItemClick(_ai)
        end, true, false)
    )
    self.ActItems[4] =
        GuideActItem:SetAct(
        self.ActItems[4].transform,
        4,
        heroJo.Skills[2],
        AsyncUI.action(function(_ai)
            self:OnGuideActItemClick(_ai)
        end, true, false)
    )
    self.ActItems[5] =
        GuideActItem:SetAct(
        self.ActItems[5].transform,
        5,
        heroJo.ult,
        AsyncUI.action(function(_ai)
            self:OnGuideActItemClick(_ai)
        end, true, false)
    )

    local userHero = GBIns:getHeroWithHeroId(_hi.HeroID)
    if userHero then
        self.heroActionLock:SetActive(false)
        self.heroCVLock:SetActive(false)
        self.heroActionBtn.enabled = true
        self.heroCVBtn.enabled = true
        self.heroNull:SetActive(false)

        self.name.text = GetUITransTex(10777) .. "：" .. heroJo.name
        self.sex.text = GetUITransTex(10289) .. "：" .. heroJo.sex
        self.h.text = GetUITransTex(10290) .. "：" .. heroJo.height
        self.w.text = GetUITransTex(10291) .. "：" .. heroJo.weight
        self.age.text = GetUITransTex(10292) .. "：" .. heroJo.age
        self.birth.text = GetUITransTex(10778) .. "：" .. (heroJo.birthday or "")
        self.like.text = GetUITransTex(10293) .. "：" .. heroJo.like
        self.dislike.text = GetUITransTex(10294) .. "：" .. heroJo.disgusting
        self.camp.text = GetUITransTex(10295) .. "：" .. heroJo.influence
        self.bginfo.gameObject:SetActive(false)
        self.bginfo.gameObject:SetActive(true)
        self.bginfo.text = heroJo.role_desc
        self.bgInfoLock:SetActive(false)
    else
        if self.heroTag == 2 or self.heroTag == 3 then
            self:MakeSelect_HeroMenu(1)
        end
        self.heroActionLock:SetActive(true)
        self.heroCVLock:SetActive(true)
        self.heroActionBtn.enabled = false
        self.heroCVBtn.enabled = false
        self.heroNull:SetActive(true)

        self.name.text = GetUITransTex(10777) .. "：" .. heroJo.name
        self.sex.text = GetUITransTex(10289) .. "：" .. heroJo.sex
        self.h.text = "???"
        self.w.text = "???"
        self.age.text = "???"
        self.birth.text = "???"
        self.like.text = "???"
        self.dislike.text = "???"
        self.camp.text = "???"
        self.bginfo.gameObject:SetActive(false)
        self.bgInfoLock:SetActive(true)
    end

    self.img_move.sprite = DD.Atlas["mov_" .. heroJo.move]
    self.img_move2.sprite = DD.Atlas["mov_" .. heroJo.move]
    self.img_atk.sprite = DD.Atlas["atk_" .. heroJo.job]
    self.img_atk2.sprite = DD.Atlas["atk_" .. heroJo.job]

    local ss = string.split(heroJo.active, "|")
    for i = 1, 2 do
        self["skillItem" .. i]:setSkill(ss[i], _hi.HeroID)
    end

    self.skillItem3:setSkill(heroJo.ult, _hi.HeroID)

    self.Code.text = MJO.file_no
    self.go_Painter:GetComponent("Text").text = heroJo.painter
    self.go_CCV:GetComponent("Text").text = heroJo.role_cv
    self.go_JCV:GetComponent("Text").text = heroJo.role_jcv

    local ver = self.go_HeroType.transform:Find("Info/List/Mask/List"):GetComponent("VerticalLayoutGroup")
    ver.enabled = false
    self.transform:DOLocalMoveZ(0, 0.1):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                ver.enabled = true
            end, true, false)
        )
    )

    for k, v in pairs(self.PreviewList) do
        v:SetNull()
    end

    local hindex = 1
    for k, v in pairs(self.ShowList_Hero) do
        if _hi.HeroID == v.id then
            self.NowIndex.text = k
            hindex = k
            self.PreviewList[2]:SetIcon(1, _hi.HeroID)
            self.PreviewList[2]:MakeSelect(true)
            break
        end
    end

    -- if self.ShowCountHero >= 3 then
    local ujo1 = 0
    local ujo2 = 0
    local mjo1 = nil
    local mjo2 = nil
    -- if hindex == self.ShowCountHero then
    local max = #self.ShowList_Hero
    if hindex == max then
        mjo2 = self.ShowList_Hero[hindex - 1]
        mjo1 = self.ShowList_Hero[1]
    elseif hindex == 1 then
        mjo2 = self.ShowList_Hero[max]
        mjo1 = self.ShowList_Hero[hindex + 1]
    else
        mjo2 = self.ShowList_Hero[hindex - 1]
        mjo1 = self.ShowList_Hero[hindex + 1]
    end
    ujo1 = mjo1.id
    ujo2 = mjo2.id
    self.PreviewList[3]:SetIcon(1, ujo1)
    self.PreviewList[1]:SetIcon(1, ujo2)
    self.preHeroItem = {HeroID = ujo2, MJO = mjo2, HJO = UnitConfig.instance():getHeroCfgById(ujo2)}
    self.nextHeroItem = {HeroID = ujo1, MJO = mjo1, HJO = UnitConfig.instance():getHeroCfgById(ujo1)}

    -- elseif self.ShowCountHero == 2 then
    --     local nextindex = 1
    --     if hindex == 1 then
    --         nextindex = 2
    --     end
    --     local mjo = self.ShowList_Hero[nextindex]
    --     local id = mjo.id
    --     self.PreviewList[1]:SetIcon(1, id)
    --     self.PreviewList[3]:SetIcon(1, id)
    --     self.preHeroItem = {HeroID = id, MJO = mjo, HJO = UnitConfig.instance():getHeroCfgById(id)}
    --     self.nextHeroItem = {HeroID = id, MJO = mjo, HJO = UnitConfig.instance():getHeroCfgById(id)}
    -- end

    self.IndexNum.text = "/" .. #self.ShowList_Hero
end
--加载spine
function GuideControllerLayer:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    --加载spine
    resMgr:LoadFgHeroSelectAysn(
        self.NowFg,
        AsyncUI.action(function(go)
            self.NowSpine = go.transform
            self.NowSpine.gameObject:SetActive(true)
            self.NowSpine:SetParent(self.go_HeroType.transform)
            self.NowSpine:SetAsFirstSibling()
            self.NowSpine.localPosition = Vector3(-295, -186, 0)
            self.NowSpine.localScale = Vector3(1, 1, 1)
            self.NowSpine:GetComponent("Image").material = nil
            self.LoopShowold = self.NowSpine.localPosition
        end, true, false)
    )

    local go = newSpine("battle", self.NowFg)
    go.transform:SetParent(self.go_HeroType.transform, false)
    go.transform:SetAsFirstSibling()
    go.transform.localPosition = Vector3(208, -7, 0)
    go.transform.localScale = Vector3(100, 100, 1)
    self.go_hero = go
    self.go_hero:SetActive(false)
    if self.heroTag == 3 then
        self.go_hero:SetActive(true)
    end

    self.Spine = self.go_hero.transform:Find("Spine"):GetComponent("SkeletonAnimation")
    self.Spine:GetComponent("Renderer").sortingOrder = 12
    self.go_hero.transform:Find("Shadow"):GetComponent("SpriteRenderer").sortingOrder = 12
end

--卸载spine
function GuideControllerLayer:UnLoadHeroFg()
    self.NowFg = 0

    if self.NowSpine ~= nil then
        if self.archiveType == 1 then
            destroy(self.NowSpine.gameObject)
            self.NowSpine = nil
        end
    end

    if self.go_hero ~= nil then
        destroy(self.go_hero.gameObject)
        self.go_hero = nil
    end
end

--刷新角色CV
function GuideControllerLayer:RefeshAllCvItems(hid)
    for k, v in pairs(self.CVItems) do
        v.gameObject:SetActive(false)
    end

    local index = 1
    if RoleCvJoDic.instance():getOnHeroCfgWithId(hid) ~= nil then
        for k, v in pairs(RoleCvJoDic.instance():getOnHeroCfgWithId(hid)) do
            self.CVItems[index] =
                GuideCvItemItem:SetCv(
                self.CVItems[index].transform,
                v,
                AsyncUI.action(function(_ci)
                    self:OnCvItemClick(_ci)
                end, true, false)
            )
            index = index + 1
        end
    end
end

--点击播放CV
function GuideControllerLayer:OnCvItemClick(_ci)
    for k, v in pairs(self.CVItems) do
        if v.gameObject.activeSelf then
            v:SetSelect(false)
        end
    end
    _ci:SetSelect(true)

    local CV = self.HeroNow.HeroID .. "_" .. _ci.CJO.type
    LuaResManager:PlayVoice(CV)
end

--点击角色动作
function GuideControllerLayer:OnGuideActItemClick(_ai)
    for k, v in pairs(self.ActItems) do
        v:MakeSelect(false)
    end
    _ai:MakeSelect(true)

    if _ai.AnimName ~= "idle" and _ai.AnimName ~= "run" then
        local anim = _ai.AnimName
        if anim == "20013" then
            anim = "200132"
        elseif anim == "20070" then
            anim = "200701"
        elseif anim == "20056" then
            anim = "200561"
        elseif anim == "20146" then
            anim = "20146_1"
        end

        local te2 = self.Spine.AnimationState:SetAnimation(0, anim, false)
        te2:ClearComplete()
        te2.Complete =
            te2.Complete +
            Util.ToSpineEntryDelegate(
                AsyncUI.action(function(_te)
                    local te3 = self.Spine.state:SetAnimation(0, "idle", true)
                    te3:ClearComplete()
                end, true, false)
            )
    else
        self.Spine.AnimationState:SetAnimation(0, _ai.AnimName, true)
    end
end

function GuideControllerLayer:RefeshDressInfo(_hi)
    if _hi == nil then
        return
    end

    self.dressname.text = _hi.DJO.name
    self.dressinfo.text = _hi.DJO.desc

    local had = GBIns:isDressUnlock(_hi.DJO.id)
    self.dressinfo.gameObject:SetActive(false)
    self.dressInfoLock:SetActive(false)
    self.dressNull:SetActive(not had)
    if had then
        coroutine.start(
            AsyncUI.action(function()
                self.dressinfo.gameObject:SetActive(true)
                if not AsyncUI.step(1) then return end
                self.dressinfo.gameObject:SetActive(false)
                self.dressinfo.gameObject:SetActive(true)
            end, true, false),
            self.transform
        )
    else
        coroutine.start(
            AsyncUI.action(function()
                self.dressInfoLock:SetActive(true)
                if not AsyncUI.step(1) then return end
                self.dressInfoLock:SetActive(false)
                self.dressInfoLock:SetActive(true)
            end, true, false),
            self.transform
        )
    end
    self.dressid.text = "No." .. _hi.DJO.id

    self.dressBDItem:SetBd(1, _hi.DJO.p1)

    loadSprite(self.lizhuang, "dress_" .. _hi.DJO.id, _hi.DJO.id, "Dress")
    self.tr_lizhuang.transform.localPosition = Vector3(-293, -15)

    self.NowSpine = self.tr_lizhuang.transform
    self.LoopShowold = self.NowSpine.transform.localPosition
    self.OldSpinePos = self.tr_lizhuang.transform.localPosition

    for k, v in pairs(self.PreviewList) do
        v:SetNull()
    end

    local hindex = 1
    for k, v in pairs(self.ShowList_Dress) do
        if _hi.DressID == v.id then
            self.NowIndex.text = k
            hindex = k
            self.PreviewList[2]:SetIcon(2, _hi.DressID)
            self.PreviewList[2]:MakeSelect(true)
            break
        end
    end

    local max = #self.ShowList_Dress

    -- if self.ShowCountDress >= 3 then
    local ujo1 = 0
    local ujo2 = 0
    local djo1 = nil
    local djo2 = nil
    -- if hindex == self.ShowCountDress then
    if hindex == max then
        djo2 = self.ShowList_Dress[hindex - 1]
        djo1 = self.ShowList_Dress[1]
    elseif hindex == 1 then
        djo1 = self.ShowList_Dress[hindex + 1]
        djo2 = self.ShowList_Dress[max]
    else
        djo2 = self.ShowList_Dress[hindex - 1]
        djo1 = self.ShowList_Dress[hindex + 1]
    end
    ujo1 = djo1.id
    ujo2 = djo2.id
    self.PreviewList[3]:SetIcon(2, ujo1)
    self.PreviewList[1]:SetIcon(2, ujo2)
    self.nextDressItem = {DressID = ujo1, MJO = djo1, DJO = DressJoConfig.instance():getDressById(ujo1)}
    self.preDressItem = {DressID = ujo2, MJO = djo2, DJO = DressJoConfig.instance():getDressById(ujo2)}
    -- elseif self.ShowCountDress == 2 then
    --     local nextindex = 1
    --     if hindex == 1 then
    --         nextindex = 2
    --     end
    --     local djo = self.ShowList_Dress[nextindex]
    --     local id = djo.id
    --     self.PreviewList[1]:SetIcon(2, id)
    --     self.PreviewList[3]:SetIcon(2, id)
    --     self.nextDressItem = {DressID = id, MJO = djo, DJO = DressJoConfig.instance():getDressById(id)}
    --     self.preDressItem = {DressID = id, MJO = djo, DJO = DressJoConfig.instance():getDressById(id)}
    -- end

    self.IndexNum.text = "/" .. #self.ShowList_Dress
end

function GuideControllerLayer:RefeshMonsterInfo(_hi)
    if _hi == nil then
        return
    end

    self.monstername.text = _hi.HJO.name

    self.monsterid.text = "No." .. _hi.MJO.id

    -- if GBIns:isStageUnlock(_hi.HJO.unlock) then
    self.monsterInfoGo1:SetActive(true)
    self.monsterInfoGo2:SetActive(true)
    self.monsterInfoLock:SetActive(false)

    self.monsterinfo.text = _hi.HJO.npc_desc
    self.monsterinfo2.text = _hi.HJO.npc_info

    local heroJo = _hi.HJO

    self.monsterRangeLine:SetActive(true)
    self.monsterRangeGo:SetActive(true)
    self.monsterMove1.sprite = DD.Atlas["mov_" .. heroJo.move]
    self.monsterMove2.sprite = DD.Atlas["mov_" .. heroJo.move]
    self.monsterAtk1.sprite = DD.Atlas["atk_" .. heroJo.rng]
    self.monsterAtk2.sprite = DD.Atlas["atk_" .. heroJo.rng]

    -- local unlockStage = _hi.HJO.unlock
    -- local stageCfg = StageConfig.instance():getCfgWithId(unlockStage)

    -- if stageCfg then
    --     local npcStr = stageCfg.npc
    --     local npcArr = string.split(npcStr, "|")
    --     local got = false
    --     for k, v in pairs(npcArr) do
    --         local heroJo = UnitConfig.instance():getCfgWithId(v)
    --         if heroJo then
    --             got = true

    --             break
    --         end
    --     end

    --     if got == false then
    --         self.monsterRangeLine:SetActive(false)
    --         self.monsterRangeGo:SetActive(false)
    --     end
    -- end

    -- else
    --     self.monsterInfoGo1:SetActive(false)
    --     self.monsterInfoGo2:SetActive(false)
    --     self.monsterInfoLock:SetActive(true)
    --     self.monsterRangeLine:SetActive(false)
    --     self.monsterRangeGo:SetActive(false)
    -- end

    if self.go_monster ~= nil then
        destroy(self.go_monster)
        self.go_monster = nil
    end
    local go = newSpine("battle", _hi.HJO.sid)
    go.transform:SetParent(self.go_MonsterType.transform, false)
    go.transform:SetAsFirstSibling()
    go.transform.localPosition = Vector3(-302, -139, 0)
    go.transform.localScale = Vector3(180, 180, 1)
    self.go_monster = go

    if tonumber(_hi.HJO.sid) == 30020 then
        self.go_monster.transform.localPosition = Vector3(-295, -177, 0)
        self.go_monster.transform.localScale = Vector3(160, 160, 1)
    end

    self.NowSpine = self.go_monster.transform
    self.LoopShowold = self.NowSpine.transform.localPosition
    self.OldSpinePos = self.go_monster.transform.localPosition

    for k, v in pairs(self.PreviewList) do
        v:SetNull()
    end

    local hindex = 1
    for k, v in pairs(self.ShowList_Monster) do
        if _hi.HeroID == v.id then
            self.NowIndex.text = k
            hindex = k
            self.PreviewList[2]:SetIcon(3, _hi.HJO.sid)
            self.PreviewList[2]:MakeSelect(true)
            local unlocked = hindex > self.ShowCountMonster
            self.PreviewList[2]:setGrey(unlocked)
            break
        end
    end

    -- local max = #self.ShowList_Monster
    local max = self.ShowCountMonster

    if self.ShowCountMonster >= 3 then
        local ujo1 = 0
        local ujo2 = 0
        local mjo1 = nil
        local mjo2 = nil
        local hjo1 = nil
        local hjo2 = nil
        local preIndex = nil
        local nextIndex = nil
        if hindex == max then
            mjo2 = self.ShowList_Monster[hindex - 1]
            mjo1 = self.ShowList_Monster[1]
            preIndex = hindex - 1
            nextIndex = 1
        elseif hindex == 1 then
            mjo1 = self.ShowList_Monster[hindex + 1]
            mjo2 = self.ShowList_Monster[max]
            preIndex = max
            nextIndex = hindex + 1
        else
            mjo2 = self.ShowList_Monster[hindex - 1]
            mjo1 = self.ShowList_Monster[hindex + 1]
            preIndex = hindex - 1
            nextIndex = hindex + 1
        end
        ujo1 = mjo1.id
        hjo1 = UnitConfig.instance():getCfgWithId(mjo1.sid)
        ujo2 = mjo2.id
        hjo2 = UnitConfig.instance():getCfgWithId(mjo2.sid)

        self.PreviewList[3]:SetIcon(3, hjo1.sid)
        self.PreviewList[1]:SetIcon(3, hjo2.sid)
        self.PreviewList[3]:setGrey(nextIndex > self.ShowCountMonster)
        self.PreviewList[1]:setGrey(preIndex > self.ShowCountMonster)

        self.nextMonsterItem = {HeroID = ujo1, MJO = mjo1, HJO = hjo1}
        self.preMonsterItem = {HeroID = ujo2, MJO = mjo2, HJO = hjo2}
    elseif self.ShowCountMonster == 2 then
        local nextindex = 1
        if hindex == 1 then
            nextindex = 2
        end
        local mjo = self.ShowList_Monster[nextindex]
        local hjo = UnitConfig.instance():getCfgWithId(mjo.sid)
        local id = mjo.id
        self.PreviewList[1]:SetIcon(3, hjo.sid)
        self.PreviewList[3]:SetIcon(3, hjo.sid)
        self.nextMonsterItem = {HeroID = id, MJO = mjo, HJO = hjo}
        self.preMonsterItem = {HeroID = id, MJO = mjo, HJO = hjo}
    end

    self.IndexNum.text = "/" .. #self.ShowList_Monster
end

--角色Tag页切换
function GuideControllerLayer:MakeSelect_HeroMenu(index)
    for k, v in pairs(self.HeroMenuTags) do
        v:MakeSelected(false)
    end
    self.heroTag = index
    self.HeroMenuTags[index]:MakeSelected(true)

    self.go_HeroInfo:SetActive(false)
    self.go_HeroVoice:SetActive(false)
    self.go_HeroAction:SetActive(false)
    self.go_HeroSkill:SetActive(false)
    self.go_CCV:SetActive(false)
    self.go_JCV:SetActive(false)
    self.go_Painter:SetActive(false)
    self.Code.gameObject:SetActive(true)
    self.go_hero:SetActive(false)

    if index == 1 then
        -- if isBiliBiliChannel() then
        --self.go_Painter:SetActive(false)
        -- end
        --角色信息
        self.go_HeroInfo:SetActive(true)
        self.go_Painter:SetActive(true)
    elseif index == 2 then
        -- self.go_CCV:SetActive(true);
        --角色CV
        self.go_HeroVoice:SetActive(true)
    elseif index == 3 then
        -- self.go_JCV:SetActive(true);
        --角色动作
        self.go_hero:SetActive(true)
        self.go_HeroAction:SetActive(true)
    elseif index == 4 then
        self.go_HeroSkill:SetActive(true)
    end

    if index == 1 or index == 2 then
        if LG.LocalInfoMgr.Info.VoiceLanguage == 1 then
            self.go_CCV:SetActive(true)
            self.go_JCV:SetActive(false)
        elseif LG.LocalInfoMgr.Info.VoiceLanguage == 2 then
            self.go_CCV:SetActive(false)
            self.go_JCV:SetActive(true)
        end
        if isJP() then
            self.go_CCV:SetActive(false)
            self.go_JCV:SetActive(true)
        end
    end
end

---------------------------------------------------------------------------剧情
---------------------------------------------------------------------------剧情
---------------------------------------------------------------------------剧情
--刷新章节
function GuideControllerLayer:RefeshStory()
    local Chapts = ChapterDic.instance():getCfg()
    local ChapterList = {}
    for k, v in pairs(Chapts) do
        if v.id < 100 and v.id > 0 then
            table.insert(ChapterList, v)
        end
    end
    table.sort(
        ChapterList,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )

    local index = 1
    for k, v in ipairs(ChapterList) do
        if v.id < 100 then
            self.chaptlist[index].gameObject:SetActive(true)
            self.chaptlist[index]:SetGuideChapterItem(
                v,
                AsyncUI.action(function(_ci)
                    self:RefeshStoryState(_ci)
                end, true, false)
            )
            index = index + 1
        end
    end
end

function GuideControllerLayer:RefeshStoryState(_si)
    self.StoryScroll.horizontalNormalizedPosition = 0
    --刷新关卡列表
    local stageIds = ChapterDic.instance():getCfgWithId(_si.ChapterID).StageIds

    if stageIds == nil or not GBIns:isStageUnlock(stageIds[1]) then
        PopBox:ShowPopID(20008)

        return
    end
    for k, v in pairs(self.chaptlist) do
        v:MakeSelected(false)
    end
    _si:MakeSelected(true)

    local n = 1
    self.StageShowList = {}

    --刷新关卡地图Item
    for i = 1, #stageIds do
        local psi = self.stagelist[i]
        local sJO = StageDic.instance():getCfgWithId(stageIds[i])

        local tp = 0

        local locked = false
        if GBIns:isStageUnlock(stageIds[i]) then
            if GBIns:getStageWithSId(sJO.id) ~= nil then
                local st = GBIns:getStageWithSId(sJO.id)
                if st.cond1 > 0 then
                    tp = 1
                end
            end
            if tp == 1 then
                local HaveStory = false
                local t_info = "pve_begin_" .. sJO.id
                local t_info2 = "pve_after_" .. sJO.id

                local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
                local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)
                if story1 or story2 then
                    HaveStory = true
                end

                if HaveStory then
                    psi =
                        GuideStageItem:SetItem(
                        psi,
                        sJO,
                        AsyncUI.action(function(_gsi)
                            self:OnGuideStageClick(_gsi)
                        end, true, false)
                    )

                    table.insert(self.StageShowList, psi)
                    n = n + 1
                end

                if #self.StageShowList < 2 then
                    self.StoryScroll.enabled = false

                    self.isNumAdd = false
                else
                    self.StoryScroll.enabled = true
                    self.isNumAdd = true
                end
            else
                psi.gameObject:SetActive(false)
            end
        else
            psi.gameObject:SetActive(false)
        end
    end

    self.num.text = "1/" .. n - 1
    self.NowStageIndex = 1
    self.StageNum = n - 1
    self.NowStage = self.stagelist[1]

    local SJO = StageDic.instance():getCfgWithId(stageIds[1])
    self:refeshStageType(SJO)
end

function GuideControllerLayer:refeshStageType(_sJO)
    self.storyA =
        GuideStageTypeItem:SetItem(
        self.storyA.gameObject,
        1,
        _sJO,
        AsyncUI.action(function()
            self:ChangeStageType(self.storyA)
        end, true, false)
    )
    self.storyB =
        GuideStageTypeItem:SetItem(
        self.storyB.gameObject,
        2,
        _sJO,
        AsyncUI.action(function()
            self:ChangeStageType(self.storyB)
        end, true, false)
    )

    local t_info = "pve_begin_" .. _sJO.id
    local t_info2 = "pve_after_" .. _sJO.id

    local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
    local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)

    local Type1 = 0
    local Type2 = 0
    if story1 then
        Type1 = 1
    end

    if story2 then
        Type2 = 1
    end

    if Type2 == 1 then
        self.storyB:SetType(1)
        self.stageType = 2
        self.storyB:MakeSelect(true)
        self.storyA:MakeSelect(false)
    end
    if Type1 == 1 then
        self.storyA:SetType(1)
        self.stageType = 1
        self.storyA:MakeSelect(true)
        self.storyB:MakeSelect(false)
    end
end

function GuideControllerLayer:ChangeStageType(_sti)
    if _sti.canvas.alpha == 1 then
        self.stageType = _sti.Index
        if _sti.Index == 1 then
            self.storyA:MakeSelect(true)
            self.storyB:MakeSelect(false)
        elseif _sti.Index == 2 then
            self.storyB:MakeSelect(true)
            self.storyA:MakeSelect(false)
        end
    else
        PopBox:ShowPopID(20009)
        return
    end
end

--点击播放剧情
function GuideControllerLayer:OnGuideStageClick(_si)
    return AsyncUI.run(function()
    self.NowStage = _si.stageId

    local t_info = "pve_begin_" .. _si.stageId
    local t_info2 = "pve_after_" .. _si.stageId

    local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
    local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)

    local storyid = 0
    if self.stageType == 1 then
        if story1 then
            storyid = story1.id
        end
    elseif self.stageType == 2 then
        if story2 then
            storyid = story2.id
        end
    end


    local storyConroller =
        AsyncUI.new(StoryControllerLayer, getRootPos(), AsyncUI.action(function()
        end, true, false), AsyncUI.action(function()
            -- self:SetBGM();
        end, true, false))
    self.gameObject:SetActive(false)
    storyConroller:PlayStory(
        tonumber(storyid),
        AsyncUI.action(function()
            self.gameObject:SetActive(true)
        end, true, false)
    )

    end)
end

function GuideControllerLayer:RefeshGuideStageType()
    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.continue = nil
    end
    self.continue =
        coroutine.start(
        AsyncUI.action(function()
            local stageIndex = 1
            while self.IsOpen == true do
                if not AsyncUI.wait(1) then return end
                local pos = self.tr_stageRoot.localPosition.x
                if self.lastPos == pos then
                else
                    self.lastPos = pos
                    local index = (pos - 715) / -720
                    -- if pos then
                    if index > 10 then
                        index = 10
                    end
                    if math.floor(index) + 1 ~= stageIndex and self.isNumAdd then
                        stageIndex = math.floor(index) + 1
                        self.num.text = math.floor(index) + 1 .. "/" .. self.StageNum
                    end
                    if self.StageShowList[math.floor(index) + 1] then
                        self:refeshStageType(self.StageShowList[math.floor(index) + 1].SJO)
                    end
                end
            end
        end, true, false),
        self.transform
    )
end

function GuideControllerLayer:StopRefeshGuideStageType()
    self.IsOpen = false
    if self.continue ~= nil then
        coroutine.stop(self.continue)
        self.continue = nil
    end
end

---------------------------------------------------------------------------羁绊势力
---------------------------------------------------------------------------羁绊势力
---------------------------------------------------------------------------羁绊势力

--势力、羁绊Tag页切换
function GuideControllerLayer:MakeSelect_FetterMenuTags(index)
    for k, v in pairs(self.FetterMenuTags) do
        v:MakeSelected(false)
    end
    self.FetterMenuTags[index]:MakeSelected(true)

    self.go_FetterType:SetActive(false)
    self.go_PowerType:SetActive(false)

    if index == 1 then
        --势力信息
        self.go_PowerType:SetActive(true)
        self:RefeshFetter(index)
    elseif index == 2 then
        --羁绊信息
        self.go_FetterType:SetActive(true)
        self:RefeshFetter(index)
    end
end

--刷新势力羁绊
function GuideControllerLayer:RefeshFetter(index)
    self.PowerItems = {}
    self.FetterItems = {}

    local PowerList = {}
    local FetterList = {}

    local cfgs = Relation2Config.instance():getConfigs()
    for k, v in pairs(cfgs) do
        if v.type == 1 then
            table.insert(PowerList, v)
        elseif v.type == 2 then
            table.insert(FetterList, v)
        end
    end

    table.sort(
        PowerList,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )

    local fetterUnlock = AsyncUI.action(function(rjo)
        local fetter = GBIns:getShiliWithId(rjo.id)
        if fetter then
            return true
        end
        return false
    end, true, false)

    table.sort(
        FetterList,
        AsyncUI.action(function(a, b)
            local aWeight = a.id
            local bWeight = b.id
            if fetterUnlock(a) then
                aWeight = a.id - 100
            end
            if fetterUnlock(b) then
                bWeight = b.id - 100
            end
            return aWeight < bWeight
        end, true, false)
    )

    if index == 1 then
        if self.IsPowerInit then
            return
        end
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.continue = nil
        end
        self.continue =
            coroutine.start(
            AsyncUI.action(function()
                self.IsPowerInit = true
                for k, v in pairs(PowerList) do
                    --创建新的对象
                    local _go = GameObject.Instantiate(self.Power_item)
                    _go:SetActive(true)
                    _go.transform:SetParent(self.tr_poweritem_root)
                    _go.transform.localPosition = Vector3(0, 0, 0)
                    _go.transform.localScale = Vector3(1, 1, 1)
                    local fi =
                        GuidePowerItem:SetItem(
                        _go,
                        v,
                        AsyncUI.action(function(_pi)
                            self:OnFetterItemCkick(_pi)
                        end, true, false)
                    )
                    table.insert(self.PowerItems, fi)
                    if not AsyncUI.wait(0.01) then return end
                end
            end, true, false),
            self.transform
        )
    else
        if self.IsFetterInit then
            return
        end
        if self.coroutine2 ~= nil then
            coroutine.stop(self.coroutine2)
            self.continue2 = nil
        end
        self.continue2 =
            coroutine.start(
            AsyncUI.action(function()
                self.IsFetterInit = true
                for k, v in pairs(FetterList) do
                    --创建新的对象
                    local _go = GameObject.Instantiate(self.Fetter_item)
                    _go:SetActive(true)
                    _go.transform:SetParent(self.tr_fetteritem_root)
                    _go.transform.localPosition = Vector3(0, 0, 0)
                    _go.transform.localScale = Vector3(1, 1, 1)
                    local fi =
                        GuideFetterItem:SetItem(
                        _go,
                        v,
                        AsyncUI.action(function(_pi)
                            self:OnFetterItemCkick(_pi)
                        end, true, false)
                    )
                    table.insert(self.FetterItems, fi)
                    if not AsyncUI.wait(0.01) then return end
                end

                -- for i,v in ipairs(self.FetterItems) do
                --     if v.gameObject.activeSelf and not v.white.gameObject.activeSelf then
                --           v.transform:SetAsFirstSibling()
                --     end
                -- end
            end, true, false),
            self.transform
        )
    end
end

function GuideControllerLayer:StopFetterPowerCon()
    if self.continue ~= nil then
        coroutine.stop(self.continue)
        self.continue = nil
    end
    if self.continue2 ~= nil then
        coroutine.stop(self.continue2)
        self.continue2 = nil
    end
end

--点击显示详情
function GuideControllerLayer:OnFetterItemCkick(_hi)
    _hi:Makeselect()
end

function GuideControllerLayer:onDestroy()
end

function GuideControllerLayer:onUpdate()
    if not (self.archiveType == 1 or self.archiveType == 2 or self.archiveType == 3) then
        return
    end

    if self.NowSpine == nil then
        return
    end

    local spineTransform = self.NowSpine
    if spineTransform == nil then
        return
    end

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.mouseDownPosX = UnityEngine.Input.mousePosition.x
        self.mouseMove = self.LoopShowold.x - self.mouseDownPosX
    end

    if self.mouseDownPosX > UnityEngine.Screen.width * 0.5 then
        return
    end
    --拖动
    if UnityEngine.Input.GetMouseButton(0) then
        local p = spineTransform.localPosition
        p.x = UnityEngine.Input.mousePosition.x + self.mouseMove
        spineTransform.localPosition = p
        local x = spineTransform.localPosition.x - self.LoopShowold.x
    end
    --松开
    if UnityEngine.Input.GetMouseButtonUp(0) then
        if Vector3.Distance(spineTransform.localPosition, self.LoopShowold) < UnityEngine.Screen.width * 0.08 then
            spineTransform.localPosition = self.LoopShowold
        elseif self.onlyone then
            spineTransform.localPosition = self.LoopShowold
            PopBox:ShowPopID(20021)
        elseif spineTransform.localPosition.x < self.LoopShowold.x then
            --下一个
            spineTransform.localPosition = self.LoopShowold
            self:OnRBtnClick()
        elseif spineTransform.localPosition.x > self.LoopShowold.x then
            --上一个
            spineTransform.localPosition = self.LoopShowold
            self:OnLBtnClick()
        end
    end
end

function GuideControllerLayer:OnRBtnClick()
    if self.archiveType == 1 then
        self:RefeshHeroInfo(self.nextHeroItem)
    elseif self.archiveType == 2 then
        self:RefeshDressInfo(self.nextDressItem)
    elseif self.archiveType == 3 then
        self:RefeshMonsterInfo(self.nextMonsterItem)
    end
end

function GuideControllerLayer:OnLBtnClick()
    if self.archiveType == 1 then
        self:RefeshHeroInfo(self.preHeroItem)
    elseif self.archiveType == 2 then
        self:RefeshDressInfo(self.preDressItem)
    elseif self.archiveType == 3 then
        self:RefeshMonsterInfo(self.preMonsterItem)
    end
end

function GuideControllerLayer:onDiaryClick(index)
    return AsyncUI.run(function()
    -- if index == 5 then
    --     PopBox:ShowPopID(20066)
    --     return
    -- end

    self.showParentFunc(false)
    AsyncUI.new(DiaryControllerLayer, getRootPos(), AsyncUI.action(function()
            self.showParentFunc(true)
        end, true, false), handler(self, self.onBackHomeBtnClick), index)

    end)
end


AsyncUI.install(GuideControllerLayer, "ControllerLayer.GuideControllerLayer", 5, true)
return GuideControllerLayer

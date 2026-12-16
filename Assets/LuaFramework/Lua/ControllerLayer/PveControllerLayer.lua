local AsyncUI = require("Utils.AsyncUI")
local PveControllerLayer = {
    StageId = 0, --选择的关卡id
    InfoBoardIsShow = false,
    chaptType = 0
}

PveControllerLayer.__index = PveControllerLayer

local LuaResManager = require("Utils.LuaResManager")

local GBLua = import("Entity.GBLua")


local UpgradeControllerLayer = require "ControllerLayer.UpgradeControllerLayer"
local InquiryControllerLayer = require "ControllerLayer.InquiryControllerLayer"
local RealtimePvpController = require "ControllerLayer.RealtimePvpController"
local PraticePvpController = require "ControllerLayer.PraticePvpController"
local PuppetPvpControllerLayer = import("ControllerLayer.PuppetPvpControllerLayer")
local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local TowerControllerLayer = import("ControllerLayer.TowerControllerLayer")
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
local PvpShopController = require "ControllerLayer.PvpShopController"
local StoryControllerLayer = import("ControllerLayer.StoryControllerLayer")
local RepeatBattleBox = import("ControllerLayer.TwoStageBox.RepeatBattleBox")
local NewShopControllerLayer = import("ControllerLayer.NewShopControllerLayer")
local ShopControllerLayer = import("ControllerLayer.ShopControllerLayer")
local MenuTagItem = import(".MenuTag.MenuTagItem")

local SystemInfoBoardLayer = import(".TwoStageBox.SystemInfoBoardLayer")

local StoryStageInfo= import(".Pve.StoryStageInfo")
local DailyStageInfo = import(".Pve.DailyStageInfo")
local ChaptReward = import(".Pve.ChaptReward")
local PveChaptItem = import(".Pve.PveChaptItem")
local DailyChaptItem = import(".Pve.DailyChaptItem")
local PveHeroItem = import(".Pve.PveHeroItem")
local StageItem = import(".Pve.StageItemNew")
local StageCondItem = import(".Pve.StageCondItem")

local SimpleItem = import(".Bag.SimpleItem")

local ConfigGame = require "Config.GameConfig"
local UnitDic = require "Config.UnitConfig"
local StageDic = require "Config.StageConfig"
local ChapterDic = require "Config.ChapterConfig"
local StageCondConfig = import("Config.StageCondConfig")
local FavorConfig = import("Config.FavorConfig")
local ActiveConfig = import("Config.ActiveConfig")

local BattleData = import("Scenes/BattleScene/BattleData")
local Rescue = import("Config.data.Rescue")

local PveMenu = require "ControllerLayer.Pve.PveMenu"
local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")
local BossBattleControllerLayer = require "ControllerLayer.BossBattleControllerLayer"


function PveControllerLayer:New(parentTransform, RetuenIndex, onfinished, onAllfinish, onLoadFinish, onloadcomplete)
    local self = {}
    setmetatable(self, PveControllerLayer)
    self.parentTransform = parentTransform
    self.RetuenIndex = RetuenIndex
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.onLoadFinish = onLoadFinish
    self._uiClass = PveControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.PveControllerLayer", AsyncUI.pack(parentTransform, RetuenIndex, onfinished, onAllfinish, onLoadFinish), onloadcomplete)
end

function PveControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Pve/DailyChaptItem",
        "UI/Pve/PveChaptItem",
        "UI/Pve/PveController"
    }, oncomplete)
end

function PveControllerLayer:afterpreload(parentTransform, RetuenIndex, onfinished, onAllfinish, onLoadFinish)


    self.RetuenIndex = RetuenIndex or 0
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    self.ShowList_Chapt = {}
    self.ChaptItems = {}

    self.DailyItems = {}
    self.ShowList_Daily = {}

    LuaResManager:loadRes(
        "Pve",
        "PveController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            self.parentTransform = parentTransform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

            self.red_point_pve = self.transform:Find("PveMenu/pveBtn1/TutoTalkHand")

            if type(onLoadFinish) == "function" then
                onLoadFinish()
            end
        end, true, false)
    )

    self.bgGo = self.transform:Find("bg").gameObject
    --标题栏货币
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        nil,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false)
    )

    --Tag页

    --返回
    self.backBtn = self.transform:Find("title/backBtn"):GetComponent("JButton")
    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.RuleBtnType = 1

    self.btn_info = self.transform:Find("title/RuleBtn2")
    self.btn_info:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnRuleClick()
        end, true, false)
    )

    self.storyStageInfo=StoryStageInfo:New( self.transform:Find("Up/StageInfo/StoryBoard"))

    --战斗类型
    self.BattleTypes = {}
    self.BattleTypeJButtons = {}
    self.goBattleTypes = self.transform:Find("BattleTypes").gameObject
    for i = 1, 3 do
        local btn = MenuTagItem:SetItem(self.transform:Find("BattleTypes/TypeItems" .. i))
        local _jbtn = btn.gameObject:GetComponent("JButton")
        table.insert(self.BattleTypeJButtons, _jbtn)
        _jbtn:SetOnClickLuaCallback(
            AsyncUI.action(function(_jb)
                self:MakeSelectBattleType(i)
            end, true, false)
        )
        table.insert(self.BattleTypes, btn)
        if i == 3 then
            SystemLock:New(btn.transform:Find("sysLock"), "tower", _jbtn)
        end
    end

    --pve信息
    local tr_pveMenu = self.transform:Find("PveMenu")
    self.pveMenu =
        PveMenu:New(
        tr_pveMenu,
        AsyncUI.action(function()
            --返回键注册
            DD:AddBackBtn(
                AsyncUI.action(function()
                    self:OnMainBackClick()
                end, true, false)
            )
            self:AfterShowMain()
        end, true, false),
        AsyncUI.action(function()
            --返回键注册
            DD:AddBackBtn(
                AsyncUI.action(function()
                    self:OnDaliyBackClick()
                end, true, false)
            )
            self:AfterShowDaily()
        end, true, false),
        AsyncUI.action(function()
            self:AfterShowInfinity() 
        end, true, false),
        AsyncUI.action(function()
            self:AfterShowTower()
        end, true, false)
    )
    SystemLock:New(self.transform:Find("PvpMenu/pvpBtn1/sysLock"), "RTA", self.transform:Find("PvpMenu/pvpBtn1"):GetComponent("JButton"))
    SystemLock:New(self.transform:Find("PvpMenu/pvpBtn2/sysLock"), "none", self.transform:Find("PvpMenu/pvpBtn2"):GetComponent("JButton"))
    SystemLock:New(self.transform:Find("PvpMenu/pvpBtn3/sysLock"), "NRTA", self.transform:Find("PvpMenu/pvpBtn3"):GetComponent("JButton"))

    --pvp信息
    local pvpBtn1 =
        self.transform:Find("PvpMenu/pvpBtn1"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnPvpClick()
        end, true, false)
    )
    self.pvpMenu = self.transform:Find("PvpMenu").gameObject
    self.pvpMenu:SetActive(false)

    local pvpBtn2 =
        self.transform:Find("PvpMenu/pvpBtn2"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnShopClick()
        end, true, false)
    )

    local pvpBtn3 =
        self.transform:Find("PvpMenu/pvpBtn3"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnPraticePvpClick()
        end, true, false)
    )




    --章节信息
    --章节列表
    self.chaptMenu = self.transform:Find("Chapt").gameObject
    self.chaptMenu:SetActive(false)
    self.chaptSr = self.chaptMenu:GetComponent("ScrollRect")

    self.tr_chaptRoot = self.chaptMenu.transform:Find("ChaptList")
    self.SCView_Chapt = self.tr_chaptRoot:GetComponent("SuperScrollViewController")
    LuaResManager:loadRes(
        "Pve",
        "PveChaptItem",
        AsyncUI.action(function(_prefab)
            self.go_chaptItem = newObject(_prefab)
            self.go_chaptItem.transform:SetParent(self.tr_chaptRoot)
            self.go_chaptItem:SetActive(false)
        end, true, false)
    )

    --日常本
    self.DailyMenu = self.transform:Find("Daliy").gameObject
    self.DailyMenu:SetActive(false)

    self.tr_dailyRoot = self.DailyMenu.transform:Find("DailyList")
    self.SCView_Daily = self.tr_dailyRoot:GetComponent("SuperScrollViewController")
    LuaResManager:loadRes(
        "Pve",
        "DailyChaptItem",
        AsyncUI.action(function(_prefab)
            self.go_dailyItem = newObject(_prefab)
            self.go_dailyItem.transform:SetParent(self.tr_dailyRoot)
            self.go_dailyItem:SetActive(false)
        end, true, false)
    )

    --关卡信息
    self.tr_stageInfo = self.transform:Find("Up/StageInfo")
    self.go_DailyLove = self.tr_stageInfo:Find("LoveStage").gameObject
    self.DailyLove = self.tr_stageInfo:Find("LoveStage/t"):GetComponent("Text")
    self.loveTip = self.tr_stageInfo:Find("LoveStage/tip"):GetComponent("Text")

    --新章节奖励
    self.chaptReward=ChaptReward:New(self.transform:Find("Up/StageInfo/ChaptReward"),handler(self,self.RefreshReward))

    --章节奖励
    local rewardsTr = self.tr_stageInfo:Find("rewards")

    self.rewardsGo = rewardsTr.gameObject
    self.fullBar = rewardsTr:Find("fullBar").gameObject
    self.normalBar = rewardsTr:Find("normalBar"):GetComponent("Image")
    self.normalBox = rewardsTr:Find("normal").gameObject
    local btn  = rewardsTr:Find("normal"):GetComponent("JButton")
    btn:SetOnLongPressDownLuaCallback(handler(self, self.obChapterReward))
    self.openBox = rewardsTr:Find("open").gameObject
    self.canGetBox = rewardsTr:Find("canGet").gameObject
    self.passNum = rewardsTr:Find("passNum"):GetComponent("Text")
    self.totalNum = rewardsTr:Find("totalNum"):GetComponent("Text")
    self.canGetBox:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.getChapterReward))
    

    self.anim_info = self.tr_stageInfo:GetComponent("Animator")

    self.goRightInfo = self.tr_stageInfo:Find("RightInfo").gameObject
    self.goRightInfo:SetActive(false)
    self.killTex = self.tr_stageInfo:Find("RightInfo/tt3"):GetComponent("Text")

    self.warningGo = self.tr_stageInfo:Find("PopInfo/warning").gameObject

    self.StageBgBtn = self.tr_stageInfo:Find("RightInfo/btn")
    self.StageBgBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:ShowInfoBoard(false)
        end, true, false)
    )

    self.BottomInfo = self.tr_stageInfo:Find("BottomInfo").gameObject
    self.Bottom_t = self.tr_stageInfo:Find("BottomInfo/title"):GetComponent("Text")

    self.BtnL = self.tr_stageInfo:Find("BottomInfo/BtnL")
    self.BtnL:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnBtnLRClick(1)
        end, true, false)
    )

    self.BtnR = self.tr_stageInfo:Find("BottomInfo/BtnR")
    self.BtnR:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnBtnLRClick(2)
        end, true, false)
    )

    self.BtnL_t = self.tr_stageInfo:Find("BottomInfo/BtnL/t"):GetComponent("Text")
    self.BtnR_t = self.tr_stageInfo:Find("BottomInfo/BtnR/t"):GetComponent("Text")

    self.img_map = self.tr_stageInfo:Find("bg0/bg"):GetComponent("Image")


    self.tw_bg = {}

    --关卡列表
    self.StageItems = {}
    for i = 1, 15 do
        local go = self.tr_stageInfo:Find("bg0/Stages/Scroll View/Viewport/Content/StageOver"..i)
        local Sgo = StageItem:SetItem(go.transform, nil, nil, nil, nil,nil)
        table.insert(self.StageItems, Sgo)
    end

    self.IsHard = false
    self.not_redpoint = self.tr_stageInfo:Find("BtnHard/notselect/redPoint")
    self.select_redpoint = self.tr_stageInfo:Find("BtnHard/select/redPoint")
    self.not_redpoint.gameObject:SetActive(false)
    self.select_redpoint.gameObject:SetActive(false)
    self.btnHard = MenuTagItem:SetItem(self.tr_stageInfo:Find("BtnHard").gameObject)
    self.btnHard.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnbtnHardClick(self.IsHard)
        end, true, false)
    )

    self.tr_area_mov=self.tr_stageInfo:Find("bg0/Stages/Scroll View/Viewport/Content"):GetComponent("RectTransform");
    self.tr_bg = self.tr_stageInfo:Find("bg0/bg"):GetComponent("RectTransform");

    self.bg = self.tr_stageInfo:Find("bg"):GetComponent("Image")
    self.go_stageInfo = self.transform:Find("Up").gameObject
    self.tex_cost = self.tr_stageInfo:Find("RightInfo/startBtn/tili"):GetComponent("Text")
    self.cond1 = StageCondItem:New(self.tr_stageInfo:Find("RightInfo/achieve1"))
    self.cond2 = StageCondItem:New(self.tr_stageInfo:Find("RightInfo/achieve2"))

    --清扫模式相关
    self.finishStage = self.tr_stageInfo:Find("RightInfo/finish")

    self.cleanArrow = {}
    for i = 0, 3 do
        self.cleanArrow[i] = self.tr_stageInfo:Find("RightInfo/teams/h" .. i .. "/buff")

        table.insert(self.cleanArrow, self.cleanArrow["arrow" .. i])
    end
    self.tr_clean = self.tr_stageInfo:Find("RightInfo/cleanBtn")
    self.cleanIcon = self.tr_stageInfo:Find("RightInfo/cleanBtn/clean")
    self.cleanBtn =
        self.tr_stageInfo:Find("RightInfo/cleanBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCleanModelClick()
        end, true, false)
    )

    self.tex_recomend = self.tr_stageInfo:Find("RightInfo/recomend"):GetComponent("Text")
    self.tex_stageInfo = self.tr_stageInfo:Find("RightInfo/info"):GetComponent("Text")
    self.tex_teamName = self.tr_stageInfo:Find("RightInfo/teamName"):GetComponent("Text")

    self.teamBtn = self.tr_stageInfo:Find("RightInfo/teamBtn"):GetComponent("JButton")
    self.teamBtn:SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnTeamClick()
        end, true, false)
    )
    self.startBtn =
        self.tr_stageInfo:Find("RightInfo/startBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnStartClick()
        end, true, false)
    )
    self.sdBtn = self.tr_stageInfo:Find("RightInfo/sdBtn")
    self.sdBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnSDClick()
        end, true, false)
    )
    self.repeatBtn = self.tr_stageInfo:Find("RightInfo/repeatBtn"):GetComponent("JButton")
    self.repeatLock = self.repeatBtn.transform:Find("lock").gameObject
    self.repeatBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            --[[
            if GBIns:IsStageDone(110) then
                PopBox:ShowPopTex(string.format(GetUITransTex(10744), "1-10"))
                return
            end
            ]]


            if not GBIns:canStageRepeat(self.StageId) then
                PopBox:ShowPopID(20198)
                return
            end

            local cost = GBIns:getStageCost(self.StageId)
            if not GBIns:isItemEnough(4, cost) then
                return
            end

            if GBIns:getStageLeftCount(self.StageId) == 0 then
                return
            end

            local stageJo=StageDic.instance():getCfgWithId(self.StageId);
            local chat=1;
            if stageJo~= nil then
                chat=stageJo.chapter
            end
            local rbb=AsyncUI.new(RepeatBattleBox, self.StageId, chat)
            rbb:OnFinish(AsyncUI.action(function (  )
                self:RefeshChapt(self.chaptType);--刷新章节
                self:ShowMapItems();--刷新关卡
                self:RefeshLoveChapt(  );--刷新好感度进度
                self.btnHard.gameObject:SetActive(false)
            end, true, false));
        end, true, false)
    )

    self.go_sStage = self.tr_stageInfo:Find("RightInfo/stage").gameObject
    self.tex_sTitle = self.tr_stageInfo:Find("PopInfo/title"):GetComponent("Text")
    self.tex_sId = self.tr_stageInfo:Find("PopInfo/id"):GetComponent("Text")
    
    --英文版适配s
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_enemytt = self.tr_stageInfo:Find("PopInfo/EnemyTitle")
            self.tr_enemytt.transform.localPosition = Vector3(-275,56.2, 0)
            self.tr_teamadd = self.tr_stageInfo:Find("RightInfo/teamadd")
            self.tr_teamadd.transform.localPosition = Vector3(601.2,-189.1,0)
            self.tr_teamadd = self.tr_stageInfo:Find("RightInfo/teamT")
            self.tr_teamadd.transform.localPosition = Vector3(563.3,-221,0)
        end
    end

    self.heros = {}
    self.enemys = {}
    self.items = {}
    self.items2 = {}

    for i = 0, 3 do
        table.insert(self.enemys, self.tr_stageInfo:Find("PopInfo/Enemys/e" .. i))
        table.insert(self.heros, self.tr_stageInfo:Find("RightInfo/teams/h" .. i))
    end

    self.enemys2Root = self.tr_stageInfo:Find("PopInfo/Enemys2").gameObject

    for i = 0, 3 do
        table.insert(self.enemys, self.tr_stageInfo:Find("PopInfo/Enemys2/e" .. i))
    end

    for i = 0, 9 do
        table.insert(self.items, self.tr_stageInfo:Find("RightInfo/scroll/Viewport/Items/i" .. i))
        table.insert(self.items2, self.tr_stageInfo:Find("RightInfo/Items2/i" .. i))
    end

    --活动提示
    self.stagePhyDecGo = self.tr_stageInfo:Find("RightInfo/bg2/phyDecGo").gameObject
    self.stagePhyDecGo_tex = self.tr_stageInfo:Find("RightInfo/bg2/phyDecGo/img/per"):GetComponent("Text")
    self.dropUpGo = self.tr_stageInfo:Find("RightInfo/bg2/dropUpGo").gameObject
    self.mainActGo = self.transform:Find("PveMenu/pveBtn1/inActive").gameObject
    self.dailyActGo = self.transform:Find("PveMenu/pveBtn2/inActive").gameObject

    self.mainActGo:SetActive(false)
    self.dailyActGo:SetActive(false)
    if ActiveConfig:isPveEventOpen(StageType.MAIN) or ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.EXTRADROP, StageType.MAIN) then
        self.mainActGo:SetActive(true)
    end

    local checkList = {StageType.GOLD, StageType.EXP, StageType.MAT, StageType.GIFT}

    if ActiveConfig:isPveEventOpen(checkList) or ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.EXTRADROP, checkList) then
        self.dailyActGo:SetActive(true)
    end

    self.go_stageInfo:SetActive(false)
    self.btnHard.gameObject:SetActive(true)

    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()
    self.ChapterDic = ChapterDic.instance()
    self.GameConfig = ConfigGame.instance()

    self:RefeshChapt(1)

    self.StoryHeroID = 0
    self.StoryStageID = 0

    self.event_redpoint=self.transform:Find("BattleTypes/TypeItems3/redpoint").gameObject;
    self.event_redpoint:SetActive(false);
    self.eventNotOpen=self.transform:Find("BattleTypes/TypeItems3/notOpen").gameObject;
    self.eventBtn=self.transform:Find("BattleTypes/TypeItems3"):GetComponent("JButton");
    self.eventName1=self.transform:Find("BattleTypes/TypeItems3/notselect/t"):GetComponent("Text");
    self.eventName2=self.transform:Find("BattleTypes/TypeItems3/select/t"):GetComponent("Text");

    self.eventTime=self.transform:Find("BattleTypes/TypeItems3/time"):GetComponent("Text");
    self.isOpenDiaocha=false;
    self.isOpenBoss=false;
    self.eventTime.gameObject:SetActive(true);
    local serverTime = GBIns:GetServerTime()
    if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        self.isOpenEvent=true;
        local eventCfg= ActiveConfig.investigate;
        local startTime = ActiveConfig:getStartTime(eventCfg)
        local endTime = ActiveConfig:getEndTime(eventCfg)
        if tonumber(startTime) == 0 or tonumber(endTime) == 0 then
            self.eventTime.text = ""
            self.eventTime.gameObject:SetActive(false);
        else
            local d2 = endTime-serverTime
            --self.eventTime.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2;
            self.eventTime.text =getTimeCommonStr2(d2);
        end
        self.eventName1.text = GetUITransTex(10250)
        self.eventName2.text = GetUITransTex(10250)
        SystemLock:New(self.eventBtn.transform:Find("sysLock"), "inv", self.eventBtn)
    end
    if ActiveConfig.checkBossOpen() then
        self.isOpenBoss=true;
        local bossCfg= ActiveConfig.Cfgs.boss_cfg;
        local startTime = ActiveConfig:getStartTime(bossCfg)
        local endTime = ActiveConfig:getEndTime(bossCfg)
        if tonumber(startTime) == 0 or tonumber(endTime) == 0 then
            self.eventTime.gameObject:SetActive(false);
            self.eventTime.text = ""
        else
            local d2 = endTime-serverTime
            --self.eventTime.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2;
            self.eventTime.text =getTimeCommonStr2(d2)
        end
        self.eventName1.text = GetUITransTex(11091)
        self.eventName2.text = GetUITransTex(11091)
        SystemLock:New(self.eventBtn.transform:Find("sysLock"), "boss", self.eventBtn)
    end

    self.eventNotOpen:SetActive(false);
    if not(self.isOpenBoss) and  not(self.isOpenEvent) then
        -- self.bossTime.text = ""
        self.eventName1.text = GetUITransTex(10566)
        self.eventName2.text = GetUITransTex(10566)
        self.eventNotOpen:SetActive(true);
        self.eventTime.gameObject:SetActive(false);
    end
    if ActiveConfig:isHaveRedPointEventShop() or GBIns:InquiryEventQuestRedpoint() then
        self.event_redpoint:SetActive(true);
    end

    --异质研究二级页面
    self.dStageInfo=DailyStageInfo:New(self.transform:Find("DailyStageInfo"));

    self.go_finishChapter=self.transform:Find("Up/StageInfo/guanqiawanchen").gameObject;
    self.go_finishChapter:SetActive(false);

    self:Show(true)

    self:checkJump()

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )

    return self

end

function PveControllerLayer:OnFinishPveChapter(  )
    self.go_finishChapter:SetActive(true);
    local tw =
    self.transform:DOScaleZ(1, 0):SetDelay(3):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.go_finishChapter:SetActive(false);
            end, true, false)
        )
    )
end
function PveControllerLayer:obChapterReward()
    local chapt = self.ChapterDic:getCfgWithId(self.ChapterId)
    local items = JS2Items(chapt.rewards)
    PopTalkBox:ShowItems(items,0)
end

function PveControllerLayer:getChapterReward()
    GBIns:getChapterReward(
        self.ChapterId,
        AsyncUI.action(function()
            self.openBox:SetActive(true)
            self.canGetBox:SetActive(false)
            self.fullBar:SetActive(false)
            self.normalBar.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function PveControllerLayer:onUpdate()
    if self.red_point_pve ~= nil and GBIns and GBIns:isShowingPveRedPoint() then
        self.red_point_pve.gameObject:SetActive(true)
    end

    local posx=-self.tr_area_mov.anchoredPosition.x ;
    local aimx=129- posx/6887*129*2;
    self.tr_bg.anchoredPosition = Vector2(aimx,self.tr_bg.anchoredPosition.y);

end

function PveControllerLayer:ResetBack()
    self.goBattleTypes:SetActive(true)
    self.RuleBtnType = 1
    self.pveMenu:Show(true)
    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
end

function PveControllerLayer:ResetJumpBack()
    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
end

function PveControllerLayer:OnMainBackClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self.chaptType = 0
    self.chaptMenu:SetActive(false)
    self:ResetBack()
end

function PveControllerLayer:OnDaliyBackClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self.chaptType = 0
    self.DailyMenu:SetActive(false)
    self:ResetBack()
end

function PveControllerLayer:AfterShowMain()
    self.chaptType = 1
    self.goBattleTypes:SetActive(false)
    self.chaptMenu:SetActive(true)
    self:RefeshChapt(1)
   
    self.RuleBtnType = 4

    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnMainBackClick()
        end, true, false)
    )
    self:RefreshPoint()
end

function PveControllerLayer:AfterShowDaily()
    self.chaptType = 2
    self.goBattleTypes:SetActive(false)
    self.DailyMenu:SetActive(true)

    self.RuleBtnType = 5
    self:RefeshChapt(2)


    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnDaliyBackClick()
        end, true, false)
    )
end

--营救行动
function PveControllerLayer:AfterShowTower()
    self.chaptType = 0
    self:OnTowerClick()
end

--营救行动
function PveControllerLayer:OnTowerClick()
    self:Show(false)
    --删除一个返回键
    DD:DelOneBackBtn()

    local rescue = UnityEngine.PlayerPrefs.GetInt("yingjiuxingdong")
    local func = AsyncUI.action(function()
        local Il =  AsyncUI.new(TowerControllerLayer, getRootPos(), AsyncUI.action(function()
            --返回键注册
            DD:AddBackBtn(
                AsyncUI.action(function()
                    self:onBackBtnClick()
                end, true, false)
            )
            self:Show(true);
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), AsyncUI.action(function()
            self:Show(false);
        end, true, false));
        Il:Show(true)
        Il:ShowDetail()
    end, true, false)
    if rescue > 0 then
        func()
    else

        --[[

        UnityEngine.PlayerPrefs.SetInt("yingjiuxingdong", 1)

        local storyController =
            StoryControllerLayer:New(
            getRootPos(),
            function()
            end,
            function()
            end
        )

        storyController:PlayStory(TOWERSTORYID, func)
        ]]


        func()
    end


end

--无尽关卡
function PveControllerLayer:AfterShowInfinity()
    self.chaptType = 0
    self:OnInfinityClick()
end

--无尽关卡
function PveControllerLayer:OnInfinityClick()

    self:Show(false)
    --删除一个返回键
    DD:DelOneBackBtn()

    local Il =  import("ControllerLayer.InfinityControllerLayer"):New(getRootPos(),AsyncUI.action(function()
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
        self.pveMenu:Show(true)
        self:Show(true);
    end, true, false),AsyncUI.action(function()
        self:onBackHomeBtnClick()
    end, true, false), AsyncUI.action(function()
        self:Show(false);
    end, true, false));

end



--活动-boss战
function PveControllerLayer:AfterShowBoss()
    self.chaptType = 0
    self:OnBossClick()
end

--活动-boss战斗
function PveControllerLayer:OnBossClick()
    GBIns:getInfo(
        AsyncUI.action(function(data)
            local info = data


            --删除一个返回键
            DD:DelOneBackBtn()

            local bcl =
                AsyncUI.new(BossBattleControllerLayer, getRootPos(), AsyncUI.action(function()
                    --返回键注册
                    DD:AddBackBtn(
                        AsyncUI.action(function()
                            self:onBackBtnClick()
                        end, true, false)
                    )
                    self:Show(true)
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false), info)
    self:Show(false)
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

--活动-调查任务
function PveControllerLayer:AfterShowDiaocha()
    self.chaptType = 0
    self:OnDiaochaClick()
end

--活动-调查任务
function PveControllerLayer:OnDiaochaClick(tag)
    return AsyncUI.run(function()
    local inv = UnityEngine.PlayerPrefs.GetInt("Investigation" .. INVSTORYID .. (GBIns.id or 0))
    AsyncUI.deferHide(function() self:Show(false) end)
    --删除一个返回键
    DD:DelOneBackBtn()

    local func = AsyncUI.action(function()
        local gl =
            AsyncUI.new(InquiryControllerLayer, self.parentTransform, AsyncUI.action(function()
                --返回键注册
                DD:AddBackBtn(
                    AsyncUI.action(function()
                        self:onBackBtnClick()
                    end, true, false)
                )
                if ActiveConfig:isHaveRedPointEventShop() or GBIns:InquiryEventQuestRedpoint() then
                    self.event_redpoint:SetActive(true);
                else
                    self.event_redpoint:SetActive(false);
                end
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), 1)
        if tag then
            gl:MakeSelect(tag)
        end
    end, true, false)

    if inv > 0 then
        func()
        func = nil
    else
        UnityEngine.PlayerPrefs.SetInt("Investigation" .. INVSTORYID .. (GBIns.id or 0), 1)

        local storyController =
            AsyncUI.new(StoryControllerLayer, getRootPos(), AsyncUI.action(function()
            end, true, false), AsyncUI.action(function()
            end, true, false))

        storyController:PlayStory(INVSTORYID, func)
    end

    end)
end


function PveControllerLayer:checkJump()
    return AsyncUI.run(function()
    if FavorFrom ~= nil then
        local arr = string.split(FavorFrom, "|")
        if #arr == 2 then
            self.StoryHeroID = tonumber(arr[1])
            self.StoryStageID = tonumber(arr[2])
        end
        if self.StoryHeroID ~= 0 and self.StoryStageID ~= 0 then
            self:OnChaptClick(self.StoryStageID)
        end
    elseif InfinityFrom ~= nil and InfinityFrom ~= "record" then
        self:ShowStageInfo(true, true)
        self.goBattleTypes:SetActive(false)
        self.pveMenu:Show(false)
        self:OnSamallStageClick(InfinityFrom)
        self.repeatBtn.gameObject:SetActive(false)
        self.BottomInfo:SetActive(false)
        self.btn_info.gameObject:SetActive(false)
        self.go_DailyLove:SetActive(false)
        self.StageBgBtn:GetComponent("JButton").enabled = false
    elseif BattleSceneFrom ~= nil then

        local arr = string.split(BattleSceneFrom, "|")
        if #arr >= 2 then
            if arr[1] == "bossbattle" then

                --删除一个返回键
                DD:DelOneBackBtn()
                local bcl = nil
                bcl =
                    AsyncUI.new(BossBattleControllerLayer, getRootPos(), AsyncUI.action(function()
                        --返回键注册
                        DD:AddBackBtn(
                            AsyncUI.action(function()
                                self:onBackBtnClick()
                            end, true, false)
                        )
                        self:Show(true)
                    end, true, false), AsyncUI.action(function()
                        self:onBackHomeBtnClick()
                    end, true, false), nil, tonumber(arr[2]))
    self:Show(false)


            --[[elseif arr[1] == "pvpcontroller" then
                if arr[2] =="1" or"5" then
                    self:Show(false);
                    local sl =RealtimePvpController:New(
                        self.parentTransform,
                        function()
                            self:Show(true)
                        end,
                        function()
                            self:onBackHomeBtnClick()
                        end,
                        function()
                            self:Show(false)
                        end
                    )
                end
                --]]
            else
                local stage = tonumber(arr[2])
                local sjo = self.StageDic:getCfgWithId(stage)
                local chapterid = 0
                if sjo.chapter ~= nil then
                    chapterid = sjo.chapter
                end
                local unlockNewChapter = false
                local clickChapterType = false
                local chapterJo = self.ChapterDic:getCfgWithId(chapterid)
                if sjo.stype == 1 or sjo.stype == 0 then
                    self:AfterShowMain()
                    if stage < 5000 then
                        if chapterJo then
                            if tonumber(stage) == chapterJo.StageIds[#chapterJo.StageIds] then
                                local st = GBIns:getStageWithSId(stage)
                                if st and st.played == 1 and st.cond1 > 0 and UnityEngine.PlayerPrefs.GetInt("ChapterClear" .. chapterJo.id .. "_" .. GBIns.id, 0) == 0 then
                                    unlockNewChapter = true
                                    UnityEngine.PlayerPrefs.SetInt("ChapterClear" .. chapterJo.id .. "_" .. GBIns.id, 1)
                                    --self.pveMenu:OnMainClick()
                                end
                            end
                        end
                        if not unlockNewChapter then
                            self:OnChaptClick(chapterid)
                            clickChapterType = true
                        else
                            self:OnChaptClick(chapterid)

                            self:OnFinishPveChapter(  );
                            self.transform:DOScaleZ(1, 0):SetDelay(3):OnComplete(
                                funcToTweenAction(
                                    AsyncUI.action(function()
                                        self:OnBackPveClick();
                                    end, true, false)
                                )
                            )

                        end
                    else

                        if chapterJo then
                            if tonumber(stage) == chapterJo.StageIds[#chapterJo.StageIds] then
                                local st = GBIns:getStageWithSId(stage)
                                if st and st.played == 1 and st.cond1 > 0 and UnityEngine.PlayerPrefs.GetInt("ChapterClear" .. chapterJo.id .. "_" .. GBIns.id, 0) == 0  then
                                    unlockNewChapter = true
                                    UnityEngine.PlayerPrefs.SetInt("ChapterClear" .. chapterJo.id .. "_" .. GBIns.id, 1)
                                    --self.pveMenu:OnMainClick()
                                end
                            end
                        end

                        --困难关卡
                        chapterid = chapterid - 200
                        --以下为新加

                        if not unlockNewChapter then
                            self:OnChaptClick(chapterid)
                            self:OnbtnHardClick(false)
                            clickChapterType = true
                        else
                            self:OnChaptClick(chapterid)
                            self:OnbtnHardClick(false)
                            self:OnFinishPveChapter(  );
                            self.transform:DOScaleZ(1, 0):SetDelay(3):OnComplete(
                                funcToTweenAction(
                                    AsyncUI.action(function()
                                        self:OnBackPveClick();
                                    end, true, false)
                                )
                            )

                        end

                        --以上为新加


                        --self:OnChaptClick(chapterid)
                        --self:OnbtnHardClick(false)
                        --clickChapterType = true
                    end
                    if not unlockNewChapter then
                        if clickChapterType then
                            local stageIds = chapterJo.StageIds
                            local stageId = stage
                            if not GBIns:IsStageDone(stage) and GBIns:IsStageDone(stageIds[#stageIds]) then
                                stageId = self:getNextStageId(stage)
                                if stageId == nil then
                                    stageId = stage
                                end
                            end

                            self:ShowMapItems();
                        end
                    end
                elseif sjo.stype == 2 then
                    --爬塔
                    self:MakeSelectBattleType(1)
                    self:AfterShowTower()
                elseif sjo.stype == 3 or sjo.stype == 4 or sjo.stype == 5 or sjo.stype == 6 then
                    self:MakeSelectBattleType(1)
                    self:AfterShowDaily()
                    self:BeforeOnChaptClick(chapterid)
                    self.dStageInfo:ClickChapter(tonumber(arr[3]))           
                    
                elseif sjo.stype == 7 then
                    self:OnChaptClick(chapterid)
                elseif sjo.stype == 100 then
                    if stage == 3 then
                    else
                        self:MakeSelectBattleType(2)
                        --self:OnPvpClick()
                    end
                elseif sjo.stype == 102 then
                    if stage == 4 then
                        self:MakeSelectBattleType(2)
                        self:OnPraticePvpClick()
                    end
                end
            end
        end

        -- if GBIns:isRunning15Tuto() then
        -- if GBIns.repeatReward and table.length(GBIns.repeatReward) > 0 then
        --     local rewards = CloneTable(GBIns.repeatReward)
        --     GBIns.repeatReward = nil
        --     PopRewardBox:ShowPopItems({items = rewards}, nil, GetUITransTex(11123)) 
        -- end

        if false then
            TutoInfoBox:ShowMultiTutoImg(
                {14},
                AsyncUI.action(function()
                    GBIns:saveTuto(
                        "stg15",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        true
                    )
                end, true, false)
            )
        end
    else
    end

    end)
end



function PveControllerLayer:getNextStageId(stageId)
    local nowStageJo = StageDic.instance():getCfgWithId(stageId)
    local nowChapter = nowStageJo.chapter
    local nowType = nowStageJo.stype
    local unlockDic = StageDic.instance():getUnlockIds(stageId)
    local nextStageId = nil
    if nowType ~= 1 then
        return nil
    end
    if unlockDic ~= nil then
        for k, v in pairs(unlockDic) do
            local cfg = StageDic.instance():getCfgWithId(v)
            if cfg and cfg.stype == nowType and cfg.chapter == nowChapter and cfg.chapter % 100 <= MAXCHAPTER then
                return v
            end
        end
    end
    return nil
end

function PveControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)

    if not self.isFirstShow then
        self.isFirstShow = true
        self:MakeSelectBattleType(1)
    end
    if not (bool) then
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.continue = nil
        end
    end
end

--战斗类型切换
function PveControllerLayer:MakeSelectBattleType(index, onend)


    if index == 3 then
        --boss战活动 和 调查任务活动
        if not(self.isOpenBoss) and  not(self.isOpenEvent) then
            PopBox:ShowPopTex(GetUITransTex(10566));
        end

        if self.isOpenBoss then
            self:AfterShowBoss();
        end

        if self.isOpenEvent then
            self:AfterShowDiaocha();
        end

        do return end
    end

    self.RuleBtnType = 3
    if index == 5 then
        PopBox:ShowPopID(20070)
        do
            return
        end
    end

    for k, v in pairs(self.BattleTypes) do
        v:MakeSelected(false)
    end
    self.BattleTypes[index]:MakeSelected(true)

    self:RefeshTitle()

    self.pveMenu:Show(false)
    self.pvpMenu:SetActive(false)

    if index == 1 then
        --pve
        self.pveMenu:Show(true)
        self.RuleBtnType = 1
    elseif index == 2 then
        --pvp
        self.pvpMenu:SetActive(true)
        self.RuleBtnType = 2
    
    end

    self.NowBattleType = index
end

function PveControllerLayer:switchChoosePage(b)
    self.goBattleTypes:SetActive(b)
    if self.NowBattleType == 1 then
        self.pveMenu:Show(b)
    elseif self.NowBattleType == 2 then
        self.pvpMenu:SetActive(b)
    elseif self.NowBattleType == 4 then
        --self.Tower_Menu:Show(b)
    end
end


function PveControllerLayer:onBackBtnClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function PveControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    self:onAllfinish()
    destroy(self.gameObject)
end

--返回战斗类型选择页面
function PveControllerLayer:OnBackPveClick()

    DD:DelOneBackBtn()
    --设置返回逻辑
    if self.InfoBoardIsShow then
        --删除一个返回键
        self:ShowInfoBoard(false)
        return
    end

    if self.RetuenIndex ~= 0 then
        --删除一个返回键

        self:Show(false)
        destroy(self.gameObject)
        self:onfinished()
        return
    end

    --删除一个返回键
    self:ShowStageInfo(false)
end

--pvp商店
function PveControllerLayer:OnShopClick()
    return AsyncUI.run(function()
    --判断商店是否开启
    if not ActiveConfig:checkPvpShopOpen() then
        PopBox:ShowPopID(20066)
        do
            return
        end
    end

    local gl =
    --NewShopControllerLayer:New(
    AsyncUI.new(ShopControllerLayer, self.parentTransform, AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), AsyncUI.action(function()
            self:Show(false)
        end, true, false), 16)

    end)
end

function PveControllerLayer:OnPvpClick()
    return AsyncUI.run(function()

    --暂时先不开
    PopBox:ShowPopID(20066);
    do return end

    local userLv = GBIns.lv
    local pvpUnlock = ActiveConfig:getPvpUnlockLevel()
    if userLv >= pvpUnlock then
        local gl =
            AsyncUI.new(RealtimePvpController, self.parentTransform, AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self:Show(false)
            end, true, false))
    else
       -- PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(pvpUnlock)))
    end

    end)
end

function PveControllerLayer:OnPraticePvpClick()
    -- local userLv = GBIns.lv
    -- local pvpUnlock = ActiveConfig:getPvpUnlockLevel()
    -- if userLv >= pvpUnlock then
        local layer = PuppetPvpControllerLayer
        -- if isCnChannel() then
        --     layer = PuppetPvpControllerLayer
        -- end
        local gl =
            AsyncUI.new(layer,
            self.parentTransform,
            AsyncUI.action(function()
                self:Show(true)
            end, true, false),
            AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false),
            AsyncUI.action(function()
                self:Show(false)
            end, true, false)
        )
    -- else
    --     PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(pvpUnlock)))
    -- end
end


---------------------------------------------------------------------------章节部分
---------------------------------------------------------------------------章节部分
---------------------------------------------------------------------------章节部分

--刷新章节
function PveControllerLayer:RefeshChapt(index)
    if index == 1 then
        self:GetChaptList(1)
        self.SCView_Chapt:NewScroll(
            self.go_chaptItem,
            #self.ShowList_Chapt,
            AsyncUI.action(function(Tr_item, _ItemId)
                self:OnRefeshChapt(Tr_item, _ItemId + 1)
           
            end, true, false)
        )
    elseif index == 2 then
        self:GetChaptList(2)
        self.SCView_Daily:NewScroll(
            self.go_dailyItem,
            #self.ShowList_Daily,
            AsyncUI.action(function(Tr_item, _ItemId)
                self:OnRefeshDaily(Tr_item, _ItemId + 1)
            end, true, false)
        )
    end
end

--刷新章节(不删除原有章节,切Tag的时候用)
function PveControllerLayer:ContiRefeshChapt(index)
    if index == 1 then
        self:GetChaptList(1)
        self.SCView_Chapt:ContinueScroll(#self.ShowList_Chapt)
        print(#self.ShowList_Chapt)
    elseif index == 2 then
        self:GetChaptList(2)
        self.SCView_Chapt:ContinueScroll(#self.ShowList_Daily)
    end
end

--刷新单个章节
function PveControllerLayer:OnRefeshChapt(_transform, ID)
    for k, v in pairs(self.ChaptItems) do
        if v.transform == _transform then
            v:refreshMe(self.ShowList_Chapt[ID])
            return
        end
    end

    local qi =
        PveChaptItem:SetItem(
        _transform,
        self.ShowList_Chapt[ID],
        AsyncUI.action(function(_qi)
            self:OnChaptClick(_qi.ChapterId)
        end, true, false),
        AsyncUI.action(function(_qi)
            self:OnChapterBotStageClick(_qi.newsStageId)
        end, true, false)
    )
    table.insert(self.ChaptItems, qi)
    self:RefreshPoint()
end
function PveControllerLayer:RefreshPoint()
    for k, v in pairs(self.ChaptItems) do
        v:IsHaveReward()
    end
end

function PveControllerLayer:BeforeOnChaptClick(ChapterId )
    
    local CJO = self.ChapterDic:getCfgWithId(ChapterId)
    --异质研究 特判
    if CJO.type == 4 or CJO.type == 9999 then

        self.backBtn:SetOnClickLuaCallback(
            AsyncUI.action(function()
                DD:DelOneBackBtn();
                self.dStageInfo:Show(false)
                self.backBtn:SetOnClickLuaCallback(
                    AsyncUI.action(function()
                        logError(11)
                        self:OnDaliyBackClick()
                    end, true, false)
                )
            end, true, false)
        )
        DD:AddBackBtn(
            AsyncUI.action(function()
                DD:DelOneBackBtn();
                self.dStageInfo:Show(false)
                self.backBtn:SetOnClickLuaCallback(
                    AsyncUI.action(function()
                        self:OnDaliyBackClick()
                    end, true, false)
                )
            end, true, false)
        )

        self.dStageInfo:Show(true,ChapterId,AsyncUI.action(function ( cId )
            self.dStageInfo:Show(false)
            self:OnChaptClick(cId);
            self.backBtn:SetOnClickLuaCallback(
                AsyncUI.action(function()
                    DD:DelOneBackBtn();
                    self.go_stageInfo:SetActive(false)
                    self.bgGo:SetActive(true)
                    self.dStageInfo:Show(true)
                    self.backBtn:SetOnClickLuaCallback(
                        AsyncUI.action(function()
                            self.dStageInfo:Show(false)
                            self:AfterShowDaily()
                        end, true, false)
                    )
                end, true, false)
            )
            DD:AddBackBtn(
                AsyncUI.action(function()
                    DD:DelOneBackBtn();
                    self.go_stageInfo:SetActive(false)
                    self.bgGo:SetActive(true)
                    self.dStageInfo:Show(true)
                    self.backBtn:SetOnClickLuaCallback(
                        AsyncUI.action(function()
                            self.dStageInfo:Show(false)
                            self:AfterShowDaily()
                        end, true, false)
                    )
                end, true, false)
            )

        end, true, false))
    else
        self:OnChaptClick(ChapterId)
    end


end

--刷新单个每日
function PveControllerLayer:OnRefeshDaily(_transform, ID)
    for k, v in pairs(self.DailyItems) do
        if v.transform == _transform then
            v:refreshMe(self.ShowList_Daily[ID])
            return
        end
    end

    local qi =
        DailyChaptItem:SetItem(
        _transform,
        self.ShowList_Daily[ID],
        AsyncUI.action(function(_qi)

            self:BeforeOnChaptClick(_qi.ChapterId) 
 
        end, true, false)
    )
    table.insert(self.DailyItems, qi)
end

--从表里拿章节
function PveControllerLayer:GetChaptList(index)
    if index == 1 then
        table.Clear(self.ShowList_Chapt)

        local Chapts = self.ChapterDic.cfgs
        for k, v in pairs(Chapts) do
            if v.id < 100 then
                table.insert(self.ShowList_Chapt, v)
            end
        end

        table.sort(
            self.ShowList_Chapt,
            AsyncUI.action(function(a, b)
                return a.id < b.id
            end, true, false)
        )
    elseif index == 2 then
        table.Clear(self.ShowList_Daily)

        local Chapts = self.ChapterDic.cfgs
        for k, v in pairs(Chapts) do
            if v.type == 2 or v.type == 3 or v.type == 4 or v.type == 6 then
                table.insert(self.ShowList_Daily, v)
            end
        end

        table.sort(
            self.ShowList_Daily,
            AsyncUI.action(function(a, b)
                return a.id < b.id
            end, true, false)
        )
    end
end

function PveControllerLayer:RefeshLoveChapt(  )
    
    if self.StoryHeroID ~= 0 then
        self.DailyLove.text = GetUITransTex(10354) .. ":" .. self.GameConfig.favorable_stage - GBIns.daily_love .. "/" .. self.GameConfig.favorable_stage
        if GBIns.daily_love ~= 0 then
            self.DailyLove.text = GetUITransTex(10354) .. ":<color=#F00>" .. (self.GameConfig.favorable_stage - GBIns.daily_love) .. "</color>/" .. self.GameConfig.favorable_stage
        end
        local hero = GBIns:getHeroWithHeroId(self.StoryHeroID)
        local nextLv = FavorConfig.instance():getNextUnlockLv(hero.love_lv)
        if nextLv == nil then
            self.loveTip.gameObject:SetActive(false)
        else
            self.loveTip.gameObject:SetActive(true)
            self.loveTip.text = string.format(GetUITransTex(10707), nextLv)
        end
        self.go_DailyLove.gameObject:SetActive(true)


        --好感度奖励
        local rewardStr = self.ChapterJO.rewards
        if not string.IsNullOrEmpty(rewardStr) then
            self.rewardsGo:SetActive(true)
            local stageIds = self.ChapterJO.StageIds
            local passCnt = 0
            local full = #stageIds
            for k, v in pairs(stageIds) do
                local st = GBIns:getStageWithSId(v)
                if st ~= nil then
                    if st.dplayed >= 1 then
                        passCnt = passCnt + 1
                    end
                end
            end
            local isFull = passCnt >= full
            self.normalBar.gameObject:SetActive(not isFull)
            self.fullBar:SetActive(isFull)
            self.normalBar.fillAmount = passCnt / full
    
            self.normalBox:SetActive(not isFull)
            local got = GBIns:checkChapterReward(self.ChapterId)
            self.canGetBox:SetActive(isFull and not got)
            self.openBox:SetActive(isFull and got)
    
            self.passNum.text = passCnt
            self.totalNum.text = full
        end

    end

end

--点击章节
function PveControllerLayer:OnChaptClick(_chapterId)


    self.ChapterId = _chapterId
    self.ChapterJO = self.ChapterDic:getCfgWithId(self.ChapterId)





    if self.ChapterJO.type == 1 or self.ChapterJO.type == 5 then
        self.IsPve = true
    else
        self.IsPve = false
    end




    self.go_DailyLove.gameObject:SetActive(false)
    self.rewardsGo:SetActive(false)


    self:RefeshLoveChapt(  )


    self.IsHard = false
    self.btnHard:MakeSelected(self.IsHard)
    self.btnHard.gameObject:SetActive(true)
    if self.btnHard.gameObject.activeSelf and  self.ChapterJO.type == 1 then
        if ActiveConfig.checkIsHaveHardChaptRewardRedPoint(self.ChapterId+200,ActiveConfig.getChapterStarCount(self.ChapterId+200)) then
            self.not_redpoint.gameObject:SetActive(true)
        else
            self.not_redpoint.gameObject:SetActive(false)
        end
    end


    --刷新右侧关卡信息
    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:OnBackPveClick()
        end, true, false)
    )
    self:ShowStageInfo(true)

    self:CheckIsPve()

    --刷新关卡等信息
    self:switchChoosePage(false)
    self:ShowMapItems();
end
function PveControllerLayer:RefreshReward()
     if self.ChapterId <100 then
        if ActiveConfig.checkIsHaveHardChaptRewardRedPoint(self.ChapterId,ActiveConfig.getChapterStarCount(self.ChapterId)) then
            self.select_redpoint.gameObject:SetActive(true)
        else
            self.select_redpoint.gameObject:SetActive(false)
        end
     elseif self.ChapterId >100 and self.ChapterId<300 then
        if ActiveConfig.checkIsHaveChaptRewardRedPoint(self.ChapterId,ActiveConfig.getChapterStarCount(self.ChapterId)) then
            self.not_redpoint.gameObject:SetActive(true)
        else
            self.not_redpoint.gameObject:SetActive(false)
        end
     else

     end
end

function PveControllerLayer:CheckIsPve()

    if self.ChapterJO.type == 1 or self.ChapterJO.type == 5 then
        self.IsPve = true
    else
        self.IsPve = false
    end
end

--章节下面最新关卡小按钮
function PveControllerLayer:OnChapterBotStageClick(_StageID)
    local Chapterid = math.floor(_StageID / 100)
    self:OnChaptClick(Chapterid)
    self:ShowMapItems();
    for k, v in pairs(self.StageItems) do
        if v.SJO ~= nil and v.SJO.id == _StageID then
            self:OnSamallStageClick(v)
            return
        end
    end
end


--点击故事
function PveControllerLayer:OnStroyStageClick(stageIt,_si)

    self.storyStageInfo:Show(_si.Cfg,AsyncUI.action(function (  )
        self.transform.position=Vector3(100000,0,0)
        local storyConroller=AsyncUI.new(StoryControllerLayer, getRootPos(), AsyncUI.action(function()
            
        end, true, false), AsyncUI.action(function()
            -- self:SetBGM();
        end, true, false))
        storyConroller:PlayStory(tonumber(_si.Cfg.story_id), AsyncUI.action(function()
            self.transform.position=Vector3(0,0,0)
            --解锁当前关卡
            if not _si.isOpen then
                GBIns:watchStageSubfieldStory(_si.Cfg.id, _si.Cfg.stage_id,AsyncUI.action(function (  )
                    stageIt:refeshSubStages();
                end, true, false) , AsyncUI.action(function (  )
                    
                end, true, false) )
            end
        end, true, false))
    end, true, false))



end

--点击关卡
function PveControllerLayer:OnSamallStageClick(_si)
    local sjo = nil
    local isStageItem = false
    if type(_si) == "number" then
        for k, v in pairs(self.StageItems) do
            if v.SJO ~= nil and v.SJO.id == _si then
                _si = v
            end
        end
        if type(_si) == "number" then
            sjo = StageDic.instance():getCfgWithId(_si)
        else
            isStageItem = true
            sjo = _si.SJO
        end
    else
        isStageItem = true
        sjo = _si.SJO
    end
    if sjo.clear_times ~= nil then
        local playCount = sjo.clear_times
        local Stage = GBIns:getStageWithSId(sjo.id)
        if playCount > 0 and Stage ~= nil then
            local playLeftCount = playCount - Stage.dplayed
            if playLeftCount <= 0 then
                if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
                    PopBox:ShowPopID(20103)
                end
                return
            end
        end
    end

    self.StageId = sjo.id

    --返回键注册
    --[[
    DD:AddBackBtn(
        function()
            self:OnBackPveClick()
        end
    )
    self.backBtn:SetOnClickLuaCallback(
        function()
            self:OnBackPveClick()
        end
    )
    ]]

    self:ShowInfoBoard(true)
    self:RefeshStageInfo(sjo)

end

--显示右侧关卡信息
function PveControllerLayer:ShowStageInfo(_bool, notChangeBackFunc)
    self.go_stageInfo:SetActive(_bool)
    if _bool then
        if self.chaptType == 1 then
            self.chaptMenu:SetActive(false)
        elseif self.chaptType == 2 then
            self.DailyMenu:SetActive(false)
        end
        self.bgGo:SetActive(false)
        self.anim_info:SetInteger("state", 1)
        self.anim_info.enabled = false
        self.anim_info:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.anim_info.enabled = true
                end, true, false)
            )
        ):Play()
        self.IsShowStageDetial = false
        self.StageBgBtn.gameObject:SetActive(false)
        if not notChangeBackFunc then
            self.backBtn:SetOnClickLuaCallback(
                AsyncUI.action(function()
                    self:OnBackPveClick()
                end, true, false)
            )

            DD:AddBackBtn(
                AsyncUI.action(function()
                    self:OnBackPveClick()
                end, true, false)
            )
        end
    else
        if self.chaptType == 1 then
            self.chaptMenu:SetActive(true)
            self:RefreshPoint()
        elseif self.chaptType == 2 then
            self.DailyMenu:SetActive(true)
        end
        self.bgGo:SetActive(true)
        self.tr_chaptRoot.gameObject:SetActive(true)
        self.backBtn:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self.chaptMenu:SetActive(false)
                self.DailyMenu:SetActive(false)
                self:ResetBack()
            end, true, false)
        )
    end
end
--清扫模式开启
function PveControllerLayer:onCleanModelClick()
    self.isOpenClean = false
    for i = 0, #self.cleanArrow do
        self.cleanArrow[i].gameObject:SetActive(false)
    end

    if self.cleanIcon.gameObject.activeSelf then
        self.cleanIcon.gameObject:SetActive(false)
        --self.clean_Start.gameObject:SetActive(false)
        --self.clean_Repeat.gameObject:SetActive(false)
        for i = 0, #self.cleanArrow do
            self.cleanArrow[i].gameObject:SetActive(false)
        end

        UnityEngine.PlayerPrefs.SetInt("CleanModel" .. self.StageId .. (GBIns.id or 0), 1)
        GBIns:isCleanRepeat(self.cleanIcon.gameObject.activeSelf)
    else
        self.cleanIcon.gameObject:SetActive(true)
        --self.clean_Start.gameObject:SetActive(true)
        --self.clean_Repeat.gameObject:SetActive(true)
        for i = 0, #self.cleanArrow do
            self.cleanArrow[i].gameObject:SetActive(true)
        end

        UnityEngine.PlayerPrefs.SetInt("CleanModel" .. self.StageId .. (GBIns.id or 0), 0)
        GBIns:isCleanRepeat(self.cleanIcon.gameObject.activeSelf)
    end
end

--刷新右侧关卡信息
function PveControllerLayer:RefeshStageInfo(SJO)
    self.SJO = SJO
    local stageId = SJO.id
    local stage = StageDic.instance():getCfgWithId(stageId)
    self.tex_sTitle.text = SJO.name
    self.tex_sId.text = SJO.title
    self.tex_stageInfo.text = SJO.desc
    local cost = SJO.cost
    self.stagePhyDecGo:SetActive(false)
    self.dropUpGo:SetActive(false)
    self.warningGo:SetActive(SJO.first == 2)

    if ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.PHYDEC, SJO.stype) then
        local phyDec = ActiveConfig:getActCfgByAEnum(ActiveEnum.PHYDEC)
        cost = math.floor(cost * phyDec.usePer)
        self.stagePhyDecGo:SetActive(true)
        self.stagePhyDecGo_tex.text = (1 - phyDec.usePer) * 100
    end

    local upPer = 1
    if ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.REWARDUP, SJO.stype) then
        local act = ActiveConfig:getActCfgByAEnum(ActiveEnum.REWARDUP)
        upPer = act.per
        self.dropUpGo:SetActive(true)
    end

    self.tex_cost.text = cost

    local finish1, finish2 = false, false
    if stage.stype == 9 then
        if GBIns.infinityInfo then
            local nowInfinityLevelSid = (GBIns.infinityInfo.level or 0) + 20000
            if stageId < nowInfinityLevelSid then
                finish1 = true
            end
        end
    else
        local st = GBIns:getStageWithSId(stageId)
        if st then
            finish1 = st.cond1 > 0
            finish2 = st.cond2 > 0
        end
    end
    self.cond1:SetCond(finish1, stage.WinRewards, StageCondConfig.instance():getCfgWithID(stage.win_cond))
    self.cond2:SetCond(finish2, stage.Cond1Rewards, StageCondConfig.instance():getCfgWithID(stage.cond1))
    --右侧的清扫者相关的显示

    if finish1 and finish2 then
        local isclean = UnityEngine.PlayerPrefs.GetInt("CleanModel" .. self.StageId .. (GBIns.id or 0))
        self.tr_clean.gameObject:SetActive(true)
        self.cleanIcon.gameObject:SetActive(true)
        if isclean == 0 or nil then
            self.cleanIcon.gameObject:SetActive(true)
            for i = 0, #self.cleanArrow do
                self.cleanArrow[i].gameObject:SetActive(true)
            end
        else
            self.cleanIcon.gameObject:SetActive(false)
            for i = 0, #self.cleanArrow do
                self.cleanArrow[i].gameObject:SetActive(false)
            end
        end
        self.finishStage.gameObject:SetActive(false)
        self.transform:DOScaleZ(1, 0):SetDelay(0.5):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.finishStage.gameObject:SetActive(true)
                end, true, false)
            )
        )

        --self.clean_Repeat.gameObject:SetActive(true)
        --self.clean_Start.gameObject:SetActive(true)
        GBIns:isCleanRepeat(self.cleanIcon.gameObject.activeSelf)
    else
        --self.clean_Repeat.gameObject:SetActive(false)
        --self.clean_Start.gameObject:SetActive(false)
        self.finishStage.gameObject:SetActive(false)
        self.tr_clean.gameObject:SetActive(false)
        self.cleanIcon.gameObject:SetActive(false)
        for i = 0, #self.cleanArrow do
            self.cleanArrow[i].gameObject:SetActive(false)
        end
        GBIns:isCleanRepeat(self.cleanIcon.gameObject.activeSelf)
    end
    if SJO.stype == 0 then
        self:refreshTutoTeam()
    else
        self:refreshTeamInfo()
    end

    --敌人
    for i, v in ipairs(self.enemys) do
        v.gameObject:SetActive(false)
    end
    local count = 0
    local npcs = {}
    for k, v in pairs(SJO.Npc) do
        local hjo = self.UnitDic:getCfgWithId(v)
        if hjo.isBlock == 0 or hjo.isBlock == nil then
            count = count + 1
            table.insert(npcs, v)
        end
    end

    if count <= 4 then
        self.enemys2Root:SetActive(false)
        self.warningGo.transform.localPosition = Vector3(-227, -128, 0)
    else
        self.enemys2Root:SetActive(true)
        self.warningGo.transform.localPosition = Vector3(-227, -229, 0)
    end

    if count > 8 then
        count = 8
    end

    for i = 1, count do
        self.enemys[i].gameObject:SetActive(true)
        local hjo = self.UnitDic:getCfgWithId(npcs[i])
        if SJO.npc_lv == 255 then
            PveHeroItem:SetItem(self.enemys[i], hjo, GBLua.Instance().lv, hjo.skin, true)
        else
            PveHeroItem:SetItem(self.enemys[i], hjo, SJO.npc_lv, hjo.skin, true)
        end
    end

    --掉落道具
    for i = 1, #self.items do
        self.items[i].gameObject:SetActive(false)
        self.items2[i].gameObject:SetActive(false)
    end

    local n = 1

    if ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.EXTRADROP, SJO.id, true) then
        local eventCfg = ActiveConfig:getActCfgByAEnum(ActiveEnum.EXTRADROP)
        local extraDrop = {}
        for _, cfg in pairs(eventCfg) do
            local stageInfo = cfg.stageInfo or {}
            for _, v in pairs(stageInfo) do
                if tonumber(v.sid) == stageId then
                    local drop = v.drop
                    for _, item in pairs(drop) do
                        self.items[n].gameObject:SetActive(true)
                        local si = SimpleItem:SetItem(self.items[n], item.count, item.id, nil, nil)
                        si:setRate("extra")
                        n = n + 1
                    end
                end
            end
        end
    end

    for i, v in ipairs(SJO.Drops) do
        local drop = SJO.Drops[i]
        local si = SimpleItem:SetItem(self.items[n], drop.count, drop.id, nil, nil)
        si:setRate(drop.rate)
        if upPer > 1 then
            local upDrop = CeilNum(drop.count * upPer)
            if upDrop > drop.count then
                si:refreshCount(upDrop, Color(0.235, 0.914, 0.478))
            else
                si:refreshCount(drop.count, Color(1, 1, 1))
            end
        end
        self.items[n].gameObject:SetActive(true)
        --只显示10个
        n = n + 1
        if n > 10 then
            break
        end
    end

    n = 1
    for i, drop in ipairs(SJO.KillDrops) do
        local si = SimpleItem:SetItem(self.items2[i], drop.count, drop.id, nil, nil)
        si:setRate(100)
        if upPer > 1 then
            local upDrop = CeilNum(drop.count * upPer)
            if upDrop > drop.count then
                si:refreshCount(upDrop, Color(0.235, 0.914, 0.478))
            else
                si:refreshCount(drop.count, Color(1, 1, 1))
            end
        end
        self.items2[n].gameObject:SetActive(true)
        n = n + 1
    end
    self.killTex.gameObject:SetActive(#SJO.KillDrops ~= 0)

    if SJO.npc_lv == 255 then
        self.tex_recomend.text = GetUITransTex(10368) .. " LV-" .. GBLua.Instance().lv
    else
        self.tex_recomend.text = GetUITransTex(10368) .. " LV-" .. SJO.npc_lv

        self:checkRecomend()
    end

    -- if GB.LvInfo.Lv >= stage.NpcLv + AssetMgr.GConfig.Mopup || GB.Instance.Setting.Saodang then
    -- if true then
    --     self.sdBtn.gameObject:SetActive(true)
    -- else
    self.sdBtn.gameObject:SetActive(false)
    -- end

    self.repeatLock:SetActive(not GBIns:canStageRepeat(stageId))
    self.repeatBtn.gameObject:SetActive(InfinityFrom == nil and self.ChapterId ~= 0)
    -- self.repeatBtn.enabled = GBIns:canStageRepeat(stageId)
end

function PveControllerLayer:checkRecomend()
    local team = GBIns:getCurTeam()
    local maxLv = 0
    local sumLv = 0
    local maxTeamNum = 2
    if GBIns.lv >= SYSLOCK.team4 then
        maxTeamNum = 4
    elseif GBIns.lv >= SYSLOCK.team3 then
        maxTeamNum = 3
    end

    for k, v in pairs(team) do
        local hero = GBIns:getHeroWithHeroId(v)
        if hero then
            sumLv = sumLv + hero.lv
            if hero.lv > maxLv then
                maxLv = hero.lv
            end
        end
    end
    local average = sumLv / maxTeamNum

    local recomendLv = self.SJO.npc_lv or 255
    local recommend = false
    local superLv = 15
    if maxLv >= (recomendLv + superLv) then
        recommend = true
    else
        recommend = average >= recomendLv
    end

    if not recommend then
        self.tex_recomend.color = Color(1, 0, 0, 1)
    else
        self.tex_recomend.color = Color(1, 1, 1, 1)
    end
end

function PveControllerLayer:refreshTutoTeam( )
    self.teamBtn.enabled = false
    self.tex_teamName.text = ""
    local team = {10001, 10006}
    for i = 1, 4 do
        local unitjo = UnitDic.instance():getCfgWithId(team[i])
        local LV = 0
        if unitjo ~= nil then
            LV = 1
        end
        PveHeroItem:SetItem(self.heros[i], unitjo, LV)
    end
end

function PveControllerLayer:refreshTeamInfo()
    --队伍
    self.teamBtn.enabled = true
    --队伍
    local team = GBIns.cur_team
    self.tex_teamName.text = GBIns.teamnames[team]

    local team = GBIns:getCurTeam()

    for i = 1, 4 do
        local unitjo = UnitDic.instance():getCfgWithId(team[i])
        local LV = 0
        if unitjo ~= nil then
            local Hero = GBIns:getHeroById(unitjo.id)
            LV = Hero.lv
        end
        PveHeroItem:SetItem(self.heros[i], unitjo, LV)
    end
end

--显示/关闭 右边详情
function PveControllerLayer:ShowInfoBoard(_bool)
    -- if self.RetuenIndex ~= 0 and not _bool then
    --     self:Show(false)
    --     destroy(self.gameObject)
    --     self:onfinished()
    --     return
    -- end
    if self.StoryHeroID ~= 0 then
        self.go_DailyLove.gameObject:SetActive(not _bool)

        if self.ChapterJO then
            local rewardStr = self.ChapterJO.rewards
            if not string.IsNullOrEmpty(rewardStr) then
                self.rewardsGo:SetActive(not _bool)
            end
        else
            self.rewardsGo:SetActive(false)
        end
    end



    self.goRightInfo:SetActive(_bool)

    self.InfoBoardIsShow = _bool


    self.btnHard.gameObject:SetActive(not (_bool))
    if not (self.IsPve) then
        self.btnHard.gameObject:SetActive(false)
    end

    if self.ChapterId == 0 then
        self.btnHard.gameObject:SetActive(false)
    end

    self.IsShowStageDetial = _bool
    self.StageBgBtn.gameObject:SetActive(_bool)
    if _bool then
        self.anim_info:SetInteger("state", 3)
        self.anim_info.enabled = false
        self.anim_info:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.anim_info.enabled = true
                end, true, false)
            )
        ):Play()
    else
        self.anim_info:SetInteger("state", 2)
        self.anim_info.enabled = false
        self.anim_info:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.anim_info.enabled = true
                end, true, false)
            )
        ):Play()
    end
end

--切换普通/困难模式
function PveControllerLayer:OnbtnHardClick(_bool)
    --检查是否开启困难
    if not self.IsHard then
        local stageIds = self.ChapterDic:getCfgWithId(self.ChapterId).StageIds
        if GBIns:IsStageDone(stageIds[15]) then
            PopBox:ShowPopID(20170)
            return
        end
    end

    self.IsHard = not (_bool)
    self.btnHard:MakeSelected(not (_bool))

    if self.IsPve then
        self.btnHard.gameObject:SetActive(true)
    
        self.btnHard:MakeSelected(self.IsHard)
        --[[if ActiveConfig.checkIsHaveChaptRewardRedPoint(self.ChapterId,ActiveConfig.getChapterStarCount(self.ChapterId)) then
            self.not_redpoint.gameObject:SetActive(true)
        else
            self.not_redpoint.gameObject:SetActive(false)
        end
        -]]
        if self.ChapterId < 100 then
            local stageIds = self.ChapterDic:getCfgWithId(self.ChapterId).StageIds
            if GBIns:IsStageDone(stageIds[15]) then
                self.IsHard = false
                self.btnHard:MakeSelected(self.IsHard)
            end
            self.ChapterJO = self.ChapterDic:getCfgWithId(self.ChapterId)
         
        end
        if self.IsHard and self.ChapterId < 100 then
            self.ChapterId = self.ChapterId + 200
            self.ChapterJO = self.ChapterDic:getCfgWithId(self.ChapterId)
            if ActiveConfig.checkIsHaveChaptRewardRedPoint(self.ChapterId,ActiveConfig.getChapterStarCount(self.ChapterId)) then
                self.not_redpoint.gameObject:SetActive(true)
            else
                self.not_redpoint.gameObject:SetActive(false)
            end
        end
        if not (self.IsHard) and self.ChapterId > 200 then
            self.ChapterId = self.ChapterId - 200
            self.ChapterJO = self.ChapterDic:getCfgWithId(self.ChapterId)
            if ActiveConfig.checkIsHaveChaptRewardRedPoint(self.ChapterId,ActiveConfig.getChapterStarCount(self.ChapterId)) then
                self.select_redpoint.gameObject:SetActive(true)
            else
                self.select_redpoint.gameObject:SetActive(false)
            end
        end
    else
        self.btnHard.gameObject:SetActive(false)
    end

    self:CheckIsPve()
    self:ShowMapItems()
end

--刷新关卡地图信息
function PveControllerLayer:ShowMapItems()

    for i, v in ipairs(self.StageItems) do
        v.gameObject:SetActive(false)
        v.IsNew = false
    end

    -- 刷新关卡列表
    self.Bottom_t.text = self.ChapterJO.name


    self.BtnL.gameObject:SetActive(false)
    self.BtnR.gameObject:SetActive(false)
    if self.ChapterId < 100 then
        -- 普通关
        self.BtnL.gameObject:SetActive(true)
        self.BtnR.gameObject:SetActive(true)

        self.IsHard = false

        local maxChaptId = 0
        local Chapters = self.ChapterDic.cfgs
        for k, v in pairs(Chapters) do
            local id = tonumber(tostring(v.id))
            if id > 200 and id < 300 then
                if id > maxChaptId then
                    maxChaptId = v.id
                end
            end
        end
        maxChaptId = maxChaptId - 200

        if self.ChapterId - 1 == 0 then
            self.BtnL_t.text = GetUITransTex(11225)
            self.BtnL.gameObject:SetActive(true)
        elseif self.ChapterId - 1 > 0 then
            self.BtnL_t.text = string.format(GetUITransTex(10509), tostring(self.ChapterId - 1))
            self.BtnL.gameObject:SetActive(true)
        else
            self.BtnL.gameObject:SetActive(false)
        end
        if self.ChapterId < maxChaptId then
            self.BtnR_t.text = string.format(GetUITransTex(10509), tostring(self.ChapterId + 1))
            self.BtnR.gameObject:SetActive(true)
        else
            self.BtnR.gameObject:SetActive(false)
        end
    elseif self.ChapterId >= 200 and self.ChapterId < 300 then
        self.BtnL.gameObject:SetActive(false)
        self.BtnR.gameObject:SetActive(false)

        self.IsHard = true
    elseif self.ChapterId >= 100 and self.ChapterId < 200 then

        self.IsHard = false

        self.BtnL.gameObject:SetActive(false)
        self.BtnR.gameObject:SetActive(false)
    elseif self.ChapterId > 3000 and self.ChapterId < 4000 then
        --好感度副本
        self.IsHard = false
        self.BtnL.gameObject:SetActive(false)
        self.BtnR.gameObject:SetActive(false)
    end

    --引导关
    if self.ChapterId == 0 then
        self.IsHard = false
    end

    if #self.tw_bg ~= 0 then
        for i, v in ipairs(self.tw_bg) do
            v:Kill()
        end
        self.tw_bg = {}
    end

    if self.IsPve then
        if not (self.IsHard) then
            self.bg.color = Color32(35 / 255, 47 / 255, 63 / 255, 1)
            local tw = self.img_map:DOColor(Color(1, 1, 1, 1), 0.6)
            table.insert(self.tw_bg, tw)
        else
            self.bg.color = Color32(40 / 255, 27 / 255, 24 / 255, 1)
            local tw = self.img_map:DOColor(Color(1, 143 / 255, 103 / 255, 1), 0.6)
            table.insert(self.tw_bg, tw)
        end


        self.btnHard.gameObject:SetActive(self.ChapterId ~= 0)

        if self.ChapterId==0 then
            self.chaptReward:Show(false);
        else
            if self.StoryHeroID ~= 0 then
                self.chaptReward:Show(false);
            else

                self.chaptReward:Show(true);
                self.chaptReward:InitRewards(self.ChapterJO)
            end
        end
    else
        self.chaptReward:Show(false);

        self.btnHard.gameObject:SetActive(false)
        self.bg.color = Color32(35 / 255, 47 / 255, 63 / 255, 1)

        local tw = self.img_map:DOColor(Color(1, 1, 1, 1), 0.6)
        table.insert(self.tw_bg, tw)

    end

    local HeroStageList = {}
    --获取角色已解锁列表
    if self.StoryHeroID ~= 0 then
        local hero = GBIns:getHeroWithHeroId(self.StoryHeroID)

        for i = 1, FavorConfig.instance().lvMax do
            local loveJo = FavorConfig.instance():getCfgById(i)
            if loveJo.hero_stage ~= nil and loveJo.id <= hero.love_lv then
                table.insert(HeroStageList, self.ChapterJO.StageIds[loveJo.hero_stage])
            end
        end
    end

    

    self.showCount = 0
    --刷新关卡地图Item
    for i = 1, #self.ChapterJO.StageIds do
        if self.ChapterId == 0 then
            local sJO = self.StageDic:getCfgWithId(self.ChapterJO.StageIds[i])
            local si = self.StageItems[i]
            si.gameObject:SetActive(true)
            si:refreshItem(1, sJO, false, handler(self, self.OnSamallStageClick), handler(self, self.OnStroyStageClick))
        else
            local sJO = self.StageDic:getCfgWithId(self.ChapterJO.StageIds[i])

            if sJO ~= nil then
                local si = self.StageItems[i]
                si.gameObject:SetActive(true)

                local tp = 0

                local locked = false
                --角色剧情锁定
                if self.StoryHeroID ~= 0 then
                    if not TableContains(HeroStageList, self.ChapterJO.StageIds[i]) then
                        locked = true
                    end
                end

                if not GBIns:isStageUnlock(sJO.id) then
                    locked = true
                end

                if locked then
                    tp = 0
                else
                    tp = 2

                    local st = GBIns:getStageWithSId(sJO.id)
                    if st then
                        if st.cond1 > 0 then
                            tp = 1
                        end
                    end
                    self.showCount = self.showCount + 1
                end

                si:refreshItem(tp, sJO, self.IsHard, handler(self, self.OnSamallStageClick), handler(self, self.OnStroyStageClick))
            end
        end
    end

    if self.ChapterId == 0 then
        self.showCount = #self.ChapterJO.StageIds
    end

    self.StageItems[self.showCount]:EndLine();

    self.tw = self.transform:DOScaleZ(0, 0):SetDelay(0.03):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:SetMovePos( );
            end, true, false)));

    local ishavenew = false
    for i, v in ipairs(self.StageItems) do
        if v.IsNew then
            ishavenew = true
        end
    end

    if not (ishavenew) then
        for i, v in ipairs(self.StageItems) do
            v:SetAnim(1)
        end
    end
end


function PveControllerLayer:SetMovePos( )

    if  self.showCount<=3 then
        self.tr_area_mov.anchoredPosition=Vector2(0,0);
    elseif self.showCount==4 then
        self.tr_area_mov.anchoredPosition=Vector2(-600,0);
    elseif self.showCount==5 then
        self.tr_area_mov.anchoredPosition=Vector2(-1178,0);
    elseif self.showCount==6 then
        self.tr_area_mov.anchoredPosition=Vector2(-1709,0);
    elseif self.showCount==7 then
        self.tr_area_mov.anchoredPosition=Vector2(-2267,0);
    elseif self.showCount==8 then
        self.tr_area_mov.anchoredPosition=Vector2(-2819,0);
    elseif self.showCount==9 then
        self.tr_area_mov.anchoredPosition=Vector2(-3328,0);
    elseif self.showCount==10 then
        self.tr_area_mov.anchoredPosition=Vector2(-3953,0);
    elseif self.showCount==11 then
        self.tr_area_mov.anchoredPosition=Vector2(-4440,0);
    elseif self.showCount==12 then
        self.tr_area_mov.anchoredPosition=Vector2(-5049,0);
    elseif self.showCount==13 then
        self.tr_area_mov.anchoredPosition=Vector2(-5642,0);
    elseif self.showCount==14 then
        self.tr_area_mov.anchoredPosition=Vector2(-6281,0);
    elseif self.showCount==15 then
        self.tr_area_mov.anchoredPosition=Vector2(-6887,0);
    end
end


--左右划
function PveControllerLayer:OnBtnLRClick(_type)
    local ChapterId = self.ChapterId
    if _type == 1 then
        ChapterId = ChapterId - 1
    else
        ChapterId = ChapterId + 1
        local stageIds = self.ChapterDic:getCfgWithId(ChapterId).StageIds
        if not GBIns:isStageUnlock(stageIds[1]) then
            PopBox:ShowPopID(20008)
            return
        end
    end
    self:OnChaptClick(ChapterId)
end

function PveControllerLayer:onDestroy()
    
end
--刷新标题栏
function PveControllerLayer:RefeshTitle()
    self.Cur:RefeshTitle()
end

function PveControllerLayer:OnTeamClick()
    return AsyncUI.run(function()

    local tl =
        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
            self:refreshTeamInfo()
            self:checkRecomend()
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), true)
    self:Show(false)

    end)
end

--开始战斗
function PveControllerLayer:OnStartClick()
    if self.StageId == 0 then
        return
    end
    local tutoStage = {
        s10 = 1,
        s11 = 3,
        s12 = 4
    }
    if tutoStage["s" .. self.StageId] ~= nil then
        BattleData.pms = {}
        BattleData.pms.isTuto = true;--教程关卡
        BattleData.pms.seed = 222
        BattleData.pms.tuto_stage = tutoStage["s" .. self.StageId];--移动教学 
        BattleData.pms.from_forcetuto = false
        BattleSceneFrom = "pvecontroller" .. "|" .. self.StageId.. "|" .. self.ChapterId
        SwitchToScene("BattleScene")
        return
    end

    if self.cleanIcon.gameObject.activeSelf then
        GBIns:startBattle(
            GBIns.cur_team,
            self.StageId,
            AsyncUI.action(function(data)
                -- body
                BattleSceneFrom = "pvecontroller" .. "|" .. self.StageId.. "|" .. self.ChapterId
                BattleData.pms = data
                SwitchToScene("BattleScene") --跳转到战斗场景
            end, true, false),
            AsyncUI.action(function()
                -- body
            end, true, false),
            nil,
            nil,
            1
        )
        return
    else
        local sjo = self.StageDic:getCfgWithId(self.StageId)
        --[[
        if sjo.mirror ~= nil then
            return
        end
        ]]

        GBIns:startBattle(
            GBIns.cur_team,
            self.StageId,
            AsyncUI.action(function(data)
                -- body

                BattleSceneFrom = "pvecontroller" .. "|" .. self.StageId.. "|" .. self.ChapterId
                BattleData.pms = data
                SwitchToScene("BattleScene") --跳转到战斗场景
            end, true, false),
            AsyncUI.action(function()
                -- body
            end, true, false),
            nil,
            nil,
            0
        )
    end
end

function PveControllerLayer:OnRuleClick()
    return AsyncUI.run(function()
    if self.RuleBtnType == 1 then
        --pve
        TutoInfoBox:ShowMultiTutoImg({19}, nil)
    elseif self.RuleBtnType == 2 then
        --pvp
        TutoInfoBox:ShowMultiTutoImg({15}, nil)
    elseif self.RuleBtnType == 3 then
        --爬塔
        local RuleBox = AsyncUI.new(RuleBoxLayer, getRootPos())
        RuleBox.gameObject.layer = 5
        RuleBox:showInfoByText(Rescue.rule_desc)
    elseif self.RuleBtnType == 4 then
        --章节
        TutoInfoBox:ShowMultiTutoImg2({"img13", "img14", "saodang1", "saodang2"}, nil)
    elseif self.RuleBtnType == 5 then
        --每日
        TutoInfoBox:ShowMultiTutoImg({20, 21}, nil)
    elseif self.RuleBtnType == 6 then
    elseif self.RuleBtnType == 7 then
        --好感度剧情
        TutoInfoBox:ShowMultiTutoImg({45, 44}, nil)
    end

    end)
end


AsyncUI.install(PveControllerLayer, "ControllerLayer.PveControllerLayer", 6, true)
return PveControllerLayer

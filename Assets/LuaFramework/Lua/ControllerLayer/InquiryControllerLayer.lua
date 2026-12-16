local AsyncUI = require("Utils.AsyncUI")
local InquiryControllerLayer = {}

InquiryControllerLayer.__index = InquiryControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local InquiryItem = import(".Inquiry.InquiryItem")
local SecretItem = import(".Inquiry.SecretItem")
local TeamHeroItem = import(".Inquiry.TeamHeroItem")
local EventShopItem = import(".Inquiry.EventShopItem")
local QuestItem = import(".Inquiry.QuestItem")
local InfoBox = import(".Inquiry.InfoBox")
local json = require "cjson"
local SimpleItem = import(".Bag.SimpleItem")
local ActiveConfig = import("Config.ActiveConfig")
local StageConfig = import("Config.StageConfig")
local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local BattleData = import("Scenes/BattleScene/BattleData")
local CurControllerLayer = import("ControllerLayer.CurControllerLayer")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local UnitConfig = import("Config.UnitConfig")
local SystemNoteConfig = import("Config.SystemNoteConfig")
local RuleBoxLayer = import("ControllerLayer.TwoStageBox.RuleBoxLayer")
local EventDispatcher = import("Common.EventDispatcher")
local RepeatBattleBox = import("ControllerLayer.TwoStageBox.RepeatBattleBox")
local InquiryEventDropInfo = import("ControllerLayer.TwoStageBox.InquiryEventDropInfo")
local InquiryEventDropDress = import("ControllerLayer.TwoStageBox.InquiryEventDropDress")
local DressJoConfig = require "Config.DressConfig"
local ItemDic = import("Config.ItemDic")
function InquiryControllerLayer:New(parentTransform, onfinished, onAllfinish, defaultIndex, onloadcomplete)
    local self = {}
    setmetatable(self, InquiryControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.defaultIndex = defaultIndex
    self._uiClass = InquiryControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.InquiryControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, defaultIndex), onloadcomplete)
end

function InquiryControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Inquiry/InquiryController"
    }, oncomplete)
end

function InquiryControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, defaultIndex)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    if defaultIndex == nil then
        defaultIndex = 1
    end

    self.eventHandlers = {}

    LuaResManager:loadRes(
        "Inquiry",
        "InquiryController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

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

    --二级页面
    self.tr_main = self.transform:Find("MainPanel")

    self.roleRoot = self.tr_main:Find("roleRoot")

    --规则
    local ruleBtn = self.transform:Find("title/RuleBtn"):GetComponent("JButton")
    ruleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    --选中箭头
    self.selectArr = {}
    -- local arr1 = self.tr_main:Find("BtnDiaocha/select").gameObject
    -- table.insert(self.selectArr, arr1)
    -- local arr2 = self.tr_main:Find("BtnJimi/select").gameObject
    -- table.insert(self.selectArr, arr2)
    -- local arr3 = self.tr_main:Find("BtnDangan/select").gameObject
    -- table.insert(self.selectArr, arr3)
    -- local arr4 = self.tr_main:Find("BtnBuji/select").gameObject
    -- table.insert(self.selectArr, arr4)

    --左边的页签
    self.go_task = self.tr_main:Find("TaskList").gameObject
    self.go_secret = self.tr_main:Find("Secret").gameObject
    self.go_shop = self.tr_main:Find("Shop").gameObject
    self.go_quest = self.tr_main:Find("Quest").gameObject
    self.go_task:SetActive(true)
    self.go_secret:SetActive(false)
    self.go_shop:SetActive(false)
    self.go_quest:SetActive(false)

    --编队和开始
    self.go_team = self.tr_main:Find("Team").gameObject
    self.go_team:SetActive(true)
    --调查任务
    self.go_inquiryItem = self.tr_main:Find("TaskList/Mask/List/TaskItem").gameObject
    self.go_inquiryItem:SetActive(false)
    self.inquiryItems = {}
    self.MenuTags = {}
    local btnRoot = self.tr_main:Find("btns/Mask/List")
    self.DiaochaBtn = btnRoot:Find("BtnDiaocha")
    local tag1 = MenuTagItem:SetItem(self.DiaochaBtn.gameObject)
    table.insert(self.MenuTags, tag1)
    self.DiaochaBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )

    --创建3个
    self.uplist={};
    self.tr_uplist= self.tr_main:Find("TaskList/uplist");
    self.go_uplistItem= self.tr_main:Find("TaskList/uplist/upitem").gameObject;
    self.go_uplistItem:SetActive(false);
    for i=1,3 do
        local go=newObject(self.go_uplistItem);
        go:SetActive(false);
        go.transform:SetParent(self.tr_uplist)
        go.transform.localPosition = Vector3(0,0,0)
        go.transform.localScale = Vector3(0.58,0.58,1)
        local it={};
        it.go=go;
        it.img=go.transform:Find("content/hero"):GetComponent("Image");
        it.rarity=go.transform:Find("content/rarity"):GetComponent("Image");
        it.name=go.transform:Find("content/name"):GetComponent("Text");
        table.insert( self.uplist,it);
    end

    --掉落加成详情
    local infoBtn =
        self.tr_main:Find("Team/buffBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            --InquiryEventDropInfo:New()
            AsyncUI.new(InquiryEventDropDress)
        end, true, false)
    )

    


    --极密任务
    self.go_secretItem = self.tr_main:Find("Secret/SecretList/Mask/List/SecretItem").gameObject
    self.go_secretItem:SetActive(false)
    self.secretItems = {}
    self.JimiBtn = btnRoot:Find("BtnJimi")
    local tag2 = MenuTagItem:SetItem(self.JimiBtn.gameObject)
    table.insert(self.MenuTags, tag2)
    self.JimiBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )

    --调查任务
    self.go_questItem = self.tr_main:Find("Quest/QuestList/Mask/List/QuestItem").gameObject
    self.go_questItem:SetActive(false)
    self.questItems = {}
    self.questBtn = btnRoot:Find("BtnDangan")
    local tag3 = MenuTagItem:SetItem(self.questBtn.gameObject)
    table.insert(self.MenuTags, tag3)
    self.questBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    self.gainAllBtn = self.tr_main:Find("Quest/btnGetAll")
    self.gainAllBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onGainAllBtnClick()
        end, true, false)
    )

    --调查补给
    self.go_eventShopItem = self.tr_main:Find("Shop/ShopList/Mask/List/EventShopItem").gameObject
    self.go_eventShopItem:SetActive(false)
    self.eventShopItems = {}
    self.ShopBtn = btnRoot:Find("BtnBuji")
    local tag4 = MenuTagItem:SetItem(self.ShopBtn.gameObject)
    table.insert(self.MenuTags, tag4)
    self.ShopBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(4)
        end, true, false)
    )
    self.shopid = 0

    self.redPoint=self.tr_main:Find("btns/Mask/List/BtnBuji/redpoint").gameObject

    self.redPoint_quest=self.tr_main:Find("btns/Mask/List/BtnDangan/redpoint").gameObject

    --编队
    local teamBtn =
        self.tr_main:Find("Team/teamBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnTeamClick()
        end, true, false)
    )

    self.team = {}
    self.teamName = self.tr_main:Find("Team/teamName"):GetComponent("Text")
    for i = 0, 3 do
        local _go = self.tr_main:Find("Team/teams/h" .. i).gameObject
        local t = TeamHeroItem:New(_go)
        table.insert(self.team, t)
    end


    --准备战斗的一系列按钮
    self.ReadyGo= self.tr_main:Find("ReadyGo").gameObject;
    self.ReadyGo:SetActive(false)
    --开始战斗
    self.startBtn = self.tr_main:Find("ReadyGo/BtnStart")
    self.startBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onStartBtnClick()
        end, true, false)
    )
    self.cost = self.tr_main:Find("ReadyGo/cost"):GetComponent("Text")
    
    --重复战斗
    self.repeatBtn = self.tr_main:Find("ReadyGo/BtnRepeat")
    self.repeatBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            --[[
            if GBIns:IsStageDone(110) then
                PopBox:ShowPopTex(string.format(GetUITransTex(10744), "1-10"))
                return
            end
            ]]

        
            if not GBIns:canStageRepeat(self.selectStageId) then
                PopBox:ShowPopID(20198)
                return
            end
        
            local cost = GBIns:getStageCost(self.selectStageId)
            if not GBIns:isItemEnough(4, cost) then
                return
            end
        
            if GBIns:getStageLeftCount(self.selectStageId) == 0 then
                return
            end
        
            AsyncUI.new(RepeatBattleBox, self.selectStageId, 1)
            
        end, true, false)
    )
    self.LockRepeat1=self.tr_main:Find("ReadyGo/BtnRepeat/lock");
    self.LockRepeat2=self.tr_main:Find("ReadyGo/RepeatLock");



    --信息面板
    local go_info = self.transform:Find("InfoBox").gameObject
    self.infoBox = InfoBox:New(go_info)
    self.infoBox.gameObject:SetActive(false)

    --可以肝到的代币
    -- self.go_iconItem = self.tr_main:Find("Grids/Icon").gameObject
    -- self.go_iconItem:SetActive(false)
    self.icons = {}

    self.continue = nil
    self.continue2 = nil

    self.selectStageId = 0

    self.finishedQuests = {}

    self.selectedIndex = 1
    self.selectedTag = 1

    self:InitInquiry()

    

    table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onSigleQuestChange", handler(self, self.onSigleQuestChange)))

    self:Show(true)
    self:MakeSelect(defaultIndex)

    return self

end

function InquiryControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg2({"diaocha1", "diaocha2", "diaocha3", "diaocha4", "diaocha5", "diaocha6", "diaocha7"}, nil)
end


--刷新所有的掉落加成
function InquiryControllerLayer:CalculateDrop()
    for i=1,#self.inquiryItems do
        local subs=self.inquiryItems[i].subs;
        for j=1,#subs do
            subs[j]:CalculateDrop()
        end
    end

end

--计算加成的纪年
function InquiryControllerLayer:CalculateEventDress(stageid)
    
    for i=1,#self.uplist do
        self.uplist[i].go:SetActive(false);
    end
    local alldress=ActiveConfig.investigate.dress;

    local dressids={}

    if stageid~=nil then
        local stageCfg = StageConfig.instance():getCfgWithId(stageid)
        if stageCfg then 
            local drop = stageCfg.Drops
            for _, item in pairs(drop) do

                local itid=item.id;
                for k, v in pairs(alldress) do

                    local itemid=string.split(v.add_value,"|")[1] 
                    if itemid == tostring(itid)  then
                        dressids[v.dress_id]=1;
                    end
                end

            end
        end
    end

    local idx=1;
    for k, v in pairs(dressids) do
        local DJO = DressJoConfig.instance():getDressById(k);
        self.uplist[idx].go:SetActive(true);
        self.uplist[idx].img.sprite=DD.HeroAtlas[""..k .. "_min"];
        self.uplist[idx].rarity.sprite=DD.Atlas["rrare"..(DJO.rarity-2)];
        self.uplist[idx].name.text=DJO.name;
        idx=idx+1;
    end


end



function InquiryControllerLayer:onSigleQuestChange()
    self:RefeshDangan()
end

function InquiryControllerLayer:MakeSelect(index)
    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end

    self.selectedIndex = index

    self.MenuTags[index]:MakeSelected(true)

    if index == 1 then
        self:onDiaochaBtnClick()
        self:LoadHeroFg(10034)
    elseif index == 2 then
        self:onJimiBtnClick()
        self:LoadHeroFg(10035)
    elseif index == 3 then
        self:onDanganBtnClick()
        self:LoadHeroFg(10034)
    elseif index == 4 then
        self:onBujiBtnClick()
        self:LoadHeroFg(10035)
    end
    self.repeatBtn.gameObject:SetActive(self.selectedIndex==1);
end

--点击调查任务
function InquiryControllerLayer:onDiaochaBtnClick()
    self.go_task:SetActive(true)
    self.go_secret:SetActive(false)
    self.go_quest:SetActive(false)
    self.go_shop:SetActive(false)
    self.go_team:SetActive(true)
    self:ClearAllSecretSelect(0)
    self:ClearAllSelect(0)
    self:showBattleBtn(false)
end

--点击极密任务
function InquiryControllerLayer:onJimiBtnClick()
    self.go_task:SetActive(false)
    self.go_secret:SetActive(true)
    self.go_quest:SetActive(false)
    self.go_shop:SetActive(false)
    self.go_team:SetActive(true)
    self:ClearAllSecretSelect(0)
    self:ClearAllSelect(0)

    self:showBattleBtn(false)
end

--点击调查档案
function InquiryControllerLayer:onDanganBtnClick()
    self.go_task:SetActive(false)
    self.go_secret:SetActive(false)
    self.go_quest:SetActive(true)
    self.go_shop:SetActive(false)
    self.go_team:SetActive(false)
    self:ClearAllSecretSelect(0)
    self:ClearAllSelect(0)
    
    self:showBattleBtn(false)
end

--点击调查补给
function InquiryControllerLayer:onBujiBtnClick()
    self.go_task:SetActive(false)
    self.go_secret:SetActive(false)
    self.go_quest:SetActive(false)
    self.go_shop:SetActive(true)
    self.go_team:SetActive(false)
    self:ClearAllSecretSelect(0)
    self:ClearAllSelect(0)

    self:showBattleBtn(false)
end

--点击一键领取
function InquiryControllerLayer:onGainAllBtnClick()
    local canComplete = false
    local list = self:getQuestList()
    for k, v in pairs(list) do
        if v.gbQuest.state == 1 then
            canComplete = true
            break
        end
    end

    if not canComplete then
        PopBox:ShowPopID(20185)
        return
    end

    GBIns:completeAllQuest(
        13,
        AsyncUI.action(function(obj)
            self:RefeshDangan()
            PopRewardBox:ShowPopItems(
                obj,
                AsyncUI.action(function()
                end, true, false)
            )
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function InquiryControllerLayer:onStartBtnClick()
    if self.selectStageId ~= 0 then
        --判断体力
        -- LG.GB.SetCurrentScene(2)
        -- Game.onStartPve(self.selectStageId, "pvecontroller")
        local stageCfg = StageConfig.instance():getCfgWithId(self.selectStageId)
        if stageCfg and stageCfg.force_hero then 
            local team = GBIns:getCurTeam() or {}
            local memberCnt = 0
            for k, v in pairs(team) do
                if tonumber(v) > 0 then
                    memberCnt = memberCnt + 1
                end
            end
            if memberCnt < (stageCfg.force_hero or 0) then
                PopBox:ShowPopTex(string.format(GetUITransTex(11242), stageCfg.force_hero))
                return
            end
        end

        GBIns:startBattle(
            GBIns.cur_team,
            self.selectStageId,
            AsyncUI.action(function(data)
                -- body
                BattleSceneFrom = "inquiry" .. "|" .. self.selectedIndex .. "|" .. self.selectedTag
                BattleData.pms = data
                SwitchToScene("BattleScene") --跳转到战斗场景
            end, true, false),
            AsyncUI.action(function()
                -- body
            end, true, false)
            ,0
        )
    end
end

function InquiryControllerLayer:ClearAllSelect(stage)
    for i = 1, #self.inquiryItems do
        self.inquiryItems[i]:ClearAllSelect()
    end
    if type(stage) == "number" then
        self.selectStageId = stage
    else
        self.selectStageId = stage.id
        self.cost.text = tostring(stage.cost)
    end
    self:showBattleBtn(true)
    -- print(self.selectStageId)
end

function InquiryControllerLayer:ClearAllSecretSelect(stage)
    for i = 1, #self.secretItems do
        self.secretItems[i]:MakeSelected(false)
    end
    if type(stage) == "number" then
        self.selectStageId = stage
    else
        self.selectStageId = stage.id
        self.cost.text = tostring(stage.cost)
    end

    self:showBattleBtn(true)
end

function InquiryControllerLayer:showBattleBtn(b)
    self.ReadyGo:SetActive(b)
    if b then
        self.LockRepeat1.gameObject:SetActive(not GBIns:canStageRepeat(self.selectStageId))
        self.LockRepeat2.gameObject:SetActive(not GBIns:canStageRepeat(self.selectStageId))
        self:CalculateEventDress(self.selectStageId)

        if self.selectedIndex==2 then
            self.LockRepeat1.gameObject:SetActive(false);
            self.LockRepeat2.gameObject:SetActive(false);
        end
    else
        self:CalculateEventDress(nil)
    end
end

--显示信息
function InquiryControllerLayer:ShowInfo(data)
    -- body
    self.infoBox:SetContent(data)
end

function InquiryControllerLayer:InitInquiry()
    local huodong = ActiveConfig.investigate
    self.NowHuoDong = huodong
    --活动表

    --@region
    --代币
    local show_items = {4}
    for k, v in pairs(huodong.currency) do
        table.insert(show_items, v)
    end
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self.Cur:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        show_items,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false)
    )
    self.Cur:setScale(Vector3(0.9, 0.9, 1))
    -- self.Cur:ShowAddBtn(false)
    --@endregion

    --调查任务
    local normalStages = huodong.normalStage
    local idx = 1
    for i, v in pairs(normalStages) do
        --章节名字
        local name = v.title
        --章节关卡
        local stages = v.zone_stages
        --开始日期
        local zoneStart = v.start_time

        --创建一个章节
        local _go = newObject(self.go_inquiryItem)
        _go:SetActive(true)
        _go.transform:SetParent(self.go_inquiryItem.transform.parent)
        _go.transform.localPosition = Vector3(0, 0, 0)
        _go.transform.localScale = Vector3(1, 1, 1)
        local inquiryItem =
            InquiryItem:New(
            _go,
            handler(self, self.ClearAllSelect),
            idx,
            AsyncUI.action(function(index)
                self.selectedTag = index
            end, true, false)
        )
        inquiryItem:SetItem(name, zoneStart)
        table.insert(self.inquiryItems, inquiryItem)
        local allPass = true
        idx = idx + 1

        table.sort(
            stages,
            AsyncUI.action(function(a, b)
                return a.id < b.id
            end, true, false)
        )

        for j, stage in ipairs(stages) do
            local st = GBIns:getStageWithSId(stage.id)
            if st == nil or st.cond1 == 0 then
                allPass = false
            end

            local sJO = StageConfig.instance():getCfgWithId(stage.id)

            local locked = false
            for _, unlock in ipairs(sJO.Unlocks) do
                local usjo = StageConfig.instance():getCfgWithId(unlock)
                if usjo then
                    if usjo.cond1 == 0 then
                        locked = true
                    end
                end
            end

            if not locked then
                --创建一个关卡
                inquiryItem:AddStage(stage)
            end
        end
        inquiryItem:SetCompleted(allPass)
    end

    --极密任务
    local secretStages = huodong.secretStage
    for i, chapter in ipairs(secretStages) do
        local stage = chapter.zone_stages[1]
        --章节名字
        local name = stage.name
        --开始日期
        local zoneStart = chapter.start_time
        --任务信息
        local infoData = chapter.binfo

        local stageId = stage.id
        local sJO = StageConfig.instance():getCfgWithId(stageId)


        --查看是否解锁
        --if GBIns:isStageUnlock(sJO.unlock) then
            --创建一个章节
            local _go = newObject(self.go_secretItem)
            _go:SetActive(true)
            _go.transform:SetParent(self.go_secretItem.transform.parent)
            _go.transform.localPosition = Vector3(0, 0, 0)
            _go.transform.localScale = Vector3(1, 1, 1)
            local secretItem = SecretItem:New(_go, handler(self, self.ClearAllSecretSelect), handler(self, self.ShowInfo))
            secretItem:SetItem(stage, zoneStart, infoData)
            table.insert(self.secretItems, secretItem)
        --end

    end

    self.finishedQuests = {}
    --调查档案
    --@region
    local list = self:getQuestList()
    for i, item in ipairs(list) do
        local cfg = item.cfg
        local gbQuest = item.gbQuest
        local _go = newObject(self.go_questItem)
        _go:SetActive(true)
        _go.transform:SetParent(self.go_questItem.transform.parent)
        _go.transform.localPosition = Vector3(0, 0, 0)
        _go.transform.localScale = Vector3(1, 1, 1)
        local questItem = QuestItem:New(_go, handler(self, self.RefeshDangan))
        questItem:SetItem(gbQuest, cfg)
        table.insert(self.questItems, questItem)

        -- if gbQuest.num >= cfg.goal_val and gbQuest.state == 0 then
        --     table.insert(self.finishedQuests, gbQuest.qid)
        -- end
    end
    --@endregion

    --调查补给##
    local shop = huodong.shop


    table.sort(
        shop,
        AsyncUI.action(function(a, b)

            if a.sort == b.sort then
                return a.id < b.id
            else
                return a.sort > b.sort
            end
        end, true, false)
    )


    for k, v in pairs(shop) do
        local pj = v
        --创建一个物品
        local _go = newObject(self.go_eventShopItem)
        _go:SetActive(true)
        _go.transform:SetParent(self.go_eventShopItem.transform.parent)
        _go.transform.localPosition = Vector3(0, 0, 0)
        _go.transform.localScale = Vector3(1, 1, 1)
        local shopItem = EventShopItem:New(_go, handler(self, self.RefeshBuji))
        shopItem:SetItem(pj, nil)
        table.insert(self.eventShopItems, shopItem)
    end

    self:RefeshBuji()
    self:RefeshDangan()
end

function InquiryControllerLayer:getQuestList()
    local list = {}
    local questCfgs = self.NowHuoDong.quests
    for i, cfg in ipairs(questCfgs) do
        local item = {}
        local gbQuest = GBIns:getQuestWithQid(cfg.cid)
        if gbQuest == nil then
            if GBIns:isQuestFinished(cfg.cid) then
                gbQuest = {
                    id = cfg.cid,
                    qid = cfg.cid,
                    num = 1,
                    state = 2
                }
            else
                gbQuest = {
                    id = cfg.cid,
                    qid = cfg.cid,
                    num = 0,
                    state = 0
                }
            end
        end
        item.cfg = cfg
        item.gbQuest = gbQuest
        table.insert(list, item)
    end

    table.sort(
        list,
        AsyncUI.action(function(a, b)
            local getPriority = AsyncUI.action(function(state)
                if state == 0 then
                    return 1
                elseif state == 1 then
                    return 0
                else
                    return 2
                end
            end, true, false)

            local aPrio = getPriority(a.gbQuest.state)
            local bPrio = getPriority(b.gbQuest.state)
            return aPrio < bPrio
        end, true, false)
    )

    return list
end

function InquiryControllerLayer:ClickTag(index)
    --代币
    if self.selectedIndex == 1 then
        self.inquiryItems[index]:SetOpen(true)
    end
end

function InquiryControllerLayer:SetDaiBi()
    --代币
    self.Cur:RefeshTitle()
    -- local show_items = self.NowHuoDong.currency
    -- for i = 1, #show_items do
    --     local id = show_items[i]
    --     if id > 0 then
    --         local num = GBIns:getItemCountById(id)

    --         self.icons[i]:SetItem(self.icons[i].transform, num, id, nil, nil)
    --     end
    -- end
end

--刷新成就
function InquiryControllerLayer:RefeshDangan()
    self.finishedQuests = {}
    local list = self:getQuestList()
    for i, qi in ipairs(self.questItems) do
        local item = list[i]
        if item then
            local questJo = item.cfg
            local gbQuest = item.gbQuest
            local qi = self.questItems[i]

            -- if gbQuest and gbQuest.num >= questJo.goal_val and gbQuest.state == 0 then
            --     table.insert(self.finishedQuests, gbQuest.id)
            -- end
            qi:SetItem(gbQuest, questJo)
        else
            qi.gameObject:SetActive(false)
        end
    end

    self.redPoint_quest:SetActive(GBIns:InquiryEventQuestRedpoint());
    self:SetDaiBi()
end

--刷新补给
function InquiryControllerLayer:RefeshBuji()
    for i = 1, #self.eventShopItems do
        local esi = self.eventShopItems[i]
        local PJ = esi.PJ
        esi:SetItem(PJ)
    end
    for i = 1, #self.eventShopItems do
        local esi = self.eventShopItems[i]
        if esi.go_clear.activeSelf then
            esi.transform:SetAsLastSibling();
        end
    end

    self.redPoint:SetActive(ActiveConfig:isHaveRedPointEventShop());
    self:SetDaiBi()
end

--刷新队伍
function InquiryControllerLayer:OnTeamClick()
    return AsyncUI.run(function()
    -- LG.TeamController.Instance:SetLuaFunction(
    --     function()
    --
    --         self:RefeshTeam()
    --     end
    -- )
    -- LG.TeamController.Instance:Show(true, 3)

    DD.isFromEvent=true;--是否是从调查活动进来的
    AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
            DD.isFromEvent=false;--是否是从调查活动进来的
            self:Show(true)
            -- LG.GB.PveFrom = 99
            self:RefeshTeam()
        end, true, false), AsyncUI.action(function()
            DD.isFromEvent=false;--是否是从调查活动进来的
            self:onBackHomeBtnClick()
        end, true, false), true)
    self:Show(false)

    end)
end

--刷新队伍
function InquiryControllerLayer:RefeshTeam()
    local idx = GBIns.cur_team

    self.teamName.text =GBIns.teamnames[idx]
    --清空所有的角色
    for i = 1, #self.team do
        self.team[i]:Hide()
    end
    local team = GBIns:GetTeam(idx)
    for i, v in ipairs(team) do
        if v ~= nil and v ~= 0 and v ~= -1 then
            self.team[i]:SetItem(v)
        end
    end

    --刷新所有的掉落加成
    self:CalculateDrop()
end

function InquiryControllerLayer:Show(bool)
    if bool and not ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        print("活动暂未开放")
        return
    end

    self.gameObject:SetActive(bool)
    if bool then
        self:RefeshTeam()
        local invRule = UnityEngine.PlayerPrefs.GetInt("InvestigationRule")
        if invRule == 0 then
            self:onRuleBtnClick()
            UnityEngine.PlayerPrefs.SetInt("InvestigationRule", 1)
        end
    end
    if not (bool) then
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

function InquiryControllerLayer:onBackBtnClick()
    coroutine.stop(self.continue)
    coroutine.stop(self.continue2)
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self:onfinished()
end

function InquiryControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    coroutine.stop(self.continue)
    coroutine.stop(self.continue2)
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self:onAllfinish()
end

function InquiryControllerLayer:ClearGC()
end

--加载spine
function InquiryControllerLayer:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = self.NowFg

    --加载spine
    resMgr:LoadFgHeroSelectAysn(
        fgName,
        AsyncUI.action(function(go)
            self.Spine = go
            self.Spine:SetActive(true)
            self.Spine.transform:SetParent(self.roleRoot)
            self.Spine.transform:SetAsFirstSibling()
            -- local Pos3 = UnitConfig.instance():getCfgWithId(self.NowFg).Pos3
            -- local addPos = Vector3(Pos3.x, Pos3.y, 0)
            self.Spine.transform.localPosition = Vector3(0, 0, 0)
            self.Spine.transform.localScale = Vector3(1, 1, 1) * 0.8
            local a = self.Spine:GetComponent("Image")
            self.Spine:GetComponent("Image").raycastTarget = false
        end, true, false)
    )
end

function InquiryControllerLayer:onDestroy()
    for i, v in pairs(self.eventHandlers) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end

--卸载spine
function InquiryControllerLayer:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine)
    end

    self.Spine = nil
end


AsyncUI.install(InquiryControllerLayer, "ControllerLayer.InquiryControllerLayer", 5, true)
return InquiryControllerLayer

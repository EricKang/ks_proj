local AsyncUI = require("Utils.AsyncUI")
local LvUpTaskControllerLayer = {}

LvUpTaskControllerLayer.__index = LvUpTaskControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local UpgradeControllerLayer = require "ControllerLayer.UpgradeControllerLayer"
local PveControllerLayer = require "ControllerLayer.PveControllerLayer"
local GachaControllerLayer = require "ControllerLayer.GachaControllerLayer"
local FriendControllerLayer = require "ControllerLayer.FriendControllerLayer"
local GuideControllerLayer = require "ControllerLayer.GuideControllerLayer"
local BagControllerLayer = require "ControllerLayer.BagControllerLayer"
local StoneControllerLayer = require "ControllerLayer.StoneControllerLayer"
local DormControllerLayer = import("ControllerLayer.DormControllerLayer")
local CommandCenter = import("ControllerLayer.NewBase.CommandCenter")
local FetterControllerLayer = import("ControllerLayer.FetterControllerLayer")
local BathroomControllerLayer = import("ControllerLayer.BathroomControllerLayer")
local GuideControllerLayer = import("ControllerLayer.GuideControllerLayer")

local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local GBLua = import("Entity.GBLua")

local MenuTagItem = import(".MenuTag.MenuTagItem")
local QuestItem = import(".Quest.QuestItem")
local ChapterConfig = import("Config.ChapterConfig")

local QuestJODic = require "Config.QuestConfig"
local TeamLvupAnimLayer = require("ControllerLayer.TeamLvupAnimLayer")
local EventDispatcher = require("Common.EventDispatcher")
local StageDic = require "Config.StageConfig"

local ProgressConfig = import("Config.ProgressConfig")
local LvUpQuestBox = import(".Event.LvUpQuestBox")

function LvUpTaskControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, LvUpTaskControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = LvUpTaskControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.LvUpTaskControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function LvUpTaskControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Event/LvUpTaskController"
    }, oncomplete)
end

function LvUpTaskControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    LuaResManager:loadRes(
        "Event",
        "LvUpTaskController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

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

    --进度
    self.setp1 = self.transform:Find("step1"):GetComponent("Text")
    self.setp2 = self.transform:Find("step2"):GetComponent("Text")
    self.Per = self.transform:Find("progress"):GetComponent("Text")

    --返回
    local backBtn =
        Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.gameObject.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    --任务
    self.QuestItems = {}
    self.tr_questRoot = Util.FindChild(self.gameObject.transform, "ShowList")
    self.quest_item = self.transform:Find("QuestListItem").gameObject
    self.quest_item:SetActive(false)

    self.SCView_Quest = self.tr_questRoot:GetComponent("SuperScrollViewController")

    self.QuestJODic = QuestJODic.instance()

    --Tag页
    self:CreateTags()

    --初始化奖励
    self:InitRewards()

    self.eventHandlers = {}

    table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onSigleQuestChange", handler(self, self.onSigleQuestChange)))

    --英文版适配
    if getCurrentLan() == "English" then
        self.tt = self.transform:Find("tt"):GetComponent("Text")
        self.tt.fontSize = 21
    end

    self:Show(true)

    return self

end

function LvUpTaskControllerLayer:InitRewards()
    local rewardsTr = self.transform:Find("Rewards")
    self.rewSlider = rewardsTr:Find("Background/Time"):GetComponent("Slider")
    local rewardBack = rewardsTr:Find("Background")
    local boxTr = rewardsTr:Find("Background/NumRewardItem")
    boxTr.gameObject:SetActive(false)
    self.dailyPtNum = rewardBack:Find("num1"):GetComponent("Text")
    self.dailyPtNum.gameObject:SetActive(false)
    self.dailyBoxes = {}
    self.pts = {}
    self.startX = 0
    self.dailyLength = 940
    local cfg = ProgressConfig.instance():getCfgWithId(1001).progress
    local maxPt = cfg[#cfg].goal_val
    self.maxDailyPt = maxPt
    for i, v in ipairs(cfg) do
        local go = newObject(boxTr.gameObject)
        local box = LvUpQuestBox:New(go.transform, handler(self, self.refreshReward))
        box:setItem(v)
        box.transform:SetParent(rewardBack)
        box.gameObject:SetActive(true)
        box.transform.localPosition = Vector3(self.startX + self.dailyLength * (v.goal_val / maxPt), 0, 0)
        box.transform.localScale = Vector3(1, 1, 1)
        table.insert(self.dailyBoxes, box)
        table.insert(self.pts, v.goal_val)
    end
end

function LvUpTaskControllerLayer:refreshReward()
    local dailyPt = GBIns.quest_growup
    if dailyPt > self.maxDailyPt then
        dailyPt = self.maxDailyPt
    end
    local per = dailyPt / self.maxDailyPt
    if table.indexOf(self.pts, dailyPt) then
        -- self.dailyPtNum.gameObject:SetActive(false)
    else
        --local pos = self.dailyPtNum.transform.localPosition
        --self.dailyPtNum.transform.localPosition = Vector3(self.startX + self.dailyLength * per, pos.y, 0)
        -- self.dailyPtNum.gameObject:SetActive(true)
        -- self.dailyPtNum.text = dailyPt
    end
    self.rewSlider.value = per

    for i = 1, #self.dailyBoxes do
        self.dailyBoxes[i]:refreshState()
    end

    self.Per.text = dailyPt .. "/" .. self.maxDailyPt
end

--创建tag页面
function LvUpTaskControllerLayer:CreateTags()
    self.MenuTags = {}

    local tagId = {}
    --等级5 10 15 20 25 30 35
    for k, v in pairs(self.QuestJODic.cfgs) do
        local QJO = v
        if QJO.type == 14 then
            local isNew = true
            for i = 1, #tagId do
                if tagId[i] == QJO.level then
                    isNew = false
                    break
                end
            end
            if isNew then
                table.insert(tagId, QJO.level)
            end
        end
    end

    table.sort(tagId)

    --创建tag
    for i = 1, #tagId do
        local _go = self.transform:Find("menu/btns/Mask/List/MenuTag" .. i).gameObject
        _go:SetActive(true)
        local Tag = MenuTagItem:SetItem(_go)
        Tag.Lv = tagId[i]
        Tag.Idx = i
        Tag.New = _go.transform:Find("notselect/new").gameObject
        _go.transform:Find("lock/t"):GetComponent("Text").text = "LV " .. tagId[i]
        Tag.Go_lock = _go.transform:Find("lock").gameObject
        Tag.Go_finish = _go.transform:Find("notselect/finished").gameObject
        _go.transform:Find("notselect/num"):GetComponent("Text").text = "0" .. i
        _go.transform:Find("select/num"):GetComponent("Text").text = "0" .. i

        local id = 10000 + i
        local spID = "s_" .. id

        if i == 1 then
            spID = "s_10008_1016"
        elseif i == 2 then
            spID = "s_10004"
        elseif i == 3 then
            spID = "s_10011_1017"
        elseif i == 4 then
            spID = "s_10005"
        elseif i == 5 then
            spID = "s_10019"
        elseif i == 6 then
            spID = "s_10003"
        end

        _go.transform:Find("notselect/char"):GetComponent("Image").sprite = DD.HeroAtlas:get_Item(spID)
        _go.transform:Find("select/char"):GetComponent("Image").sprite = DD.HeroAtlas:get_Item(spID)

        Tag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:MakeSelect(Tag.Idx)
            end, true, false)
        )
        table.insert(self.MenuTags, Tag)
    end

    self:RefeshTags()
end

--刷新tag
function LvUpTaskControllerLayer:RefeshTags()
    for i = 1, #self.MenuTags do
        local Tag = self.MenuTags[i]

        if GBIns.lv >= Tag.Lv then
            Tag.Go_lock:SetActive(false)
            Tag.IsOpen = true
        else
            Tag.Go_lock:SetActive(true)
            Tag.IsOpen = false
        end
    end
end

--任务状态改变
function LvUpTaskControllerLayer:onSigleQuestChange(id)
    --logError("onSigleQuestChange")
    self:ContiRefeshQuest()
end

function LvUpTaskControllerLayer:MakeShow()
    self.gameObject:SetActive(true)
    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
end

function LvUpTaskControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self:refreshReward()

        self:AutoSelect()
    end
    if not (bool) then
    end

    if bool then
        self:MakeShow()
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--跳过所有完成任务的tag
function LvUpTaskControllerLayer:AutoSelect()
    local maxTag = #self.MenuTags
    for i = 1, #self.MenuTags do
        local Tag = self.MenuTags[i]
        Tag.Go_finish:SetActive(false)
        if GBIns.lv >= Tag.Lv then
            maxTag = i
        else
            break
        end
    end

    local index = maxTag

    local isFindTags = false

    local QuestDic = GBLua.Instance():GetShowLvUpQuests()
    for i = 1, maxTag do
        local isFind = false
        for k, v in pairs(QuestDic) do
            local QJO = self.QuestJODic:getCfgWithId(v.qid)
            if QJO ~= nil then
                local Tag = self.MenuTags[i]
                if v.state < 2 and QJO.level == Tag.Lv then
                    index = i
                    isFind = true
                    isFindTags = true
                    break
                end
            end
        end
        if isFind then
            break
        end
    end

    --给Tag打上已完成的标签
    if isFindTags then
        for i = 1, index - 1 do
            --打标签
            local Tag = self.MenuTags[i]
            Tag.Go_finish:SetActive(true)
        end
    else
        for i = 1, index do
            --打标签
            local Tag = self.MenuTags[i]
            Tag.Go_finish:SetActive(true)
        end
    end

    self:MakeSelect(index)
end

--Tag页切换
function LvUpTaskControllerLayer:MakeSelect(index)
    if self.NowSelectTagIndex == index then
        return
    end

    --[[
    if GBIns.lv < 10 then
        for k, v in pairs(self.MenuTags) do
            v:MakeAllClose()
        end
        return
    end

    ]]
    if not self.MenuTags[index].IsOpen then
        PopBox:ShowPopIDAddTex(20199, self.MenuTags[index].Lv)
        do
            return
        end
    end

    for k, v in pairs(self.MenuTags) do
        if v.IsOpen then
            v:MakeSelected(false)
        else
            v:MakeAllClose()
        end
    end
    self.MenuTags[index]:MakeSelected(true)

    self.setp1.text = GetUITransTex(10732) .. index
    self.setp2.text = "STAGE " .. index

    self:RefeshTitle()

    self:RefeshQuest(index, true)

    self.NowSelectTagIndex = index

    self:CheckNew()
end

function LvUpTaskControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function LvUpTaskControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

---------------------------------------------------------------------------任务部分
---------------------------------------------------------------------------任务部分
---------------------------------------------------------------------------任务部分

--刷新任务
function LvUpTaskControllerLayer:RefeshQuest(index, doAnim)
    self:GetQuestList(index)

    --logError("任务")
    self.tr_questRoot.gameObject:SetActive(true)

    self.TrueShowList = self.ShowList

    self.SCView_Quest:NewScroll(
        self.quest_item,
        #self.TrueShowList,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshQuest(Tr_item, _ItemId + 1)
        end, true, false)
    )

    if doAnim then
        for i = 1, #self.QuestItems do
            self.QuestItems[i].gameObject:SetActive(false)
        end

        for i = 1, #self.QuestItems do
            self.QuestItems[i].gameObject:SetActive(true)
        end
    end
end

--刷新任务(不删除原有任务,切Tag的时候用)
function LvUpTaskControllerLayer:ContiRefeshQuest()
    self:GetQuestList(self.NowSelectTagIndex)

    self.TrueShowList = self.ShowList
    self.SCView_Quest:ContinueScroll(#self.TrueShowList)
end

function LvUpTaskControllerLayer:GetQuest(_qi)
    GBIns:completeQuest(
        _qi.Quest.id,
        AsyncUI.action(function(obj)
            -- logError("领取成功")
            -- _qi:SetAnim(function()
            -- end)
            self:OnRefeshRemoveItems(_qi)
            self:refreshReward()
            PopRewardBox:ShowPopItems(
                obj,
                AsyncUI.action(function()
                    if obj.lvup ~= nil then
                        local info = obj.lvup
                        local team_lvupdata = {
                            lv = info.lvupinfo.data.data.lv,
                            exp = info.lvupinfo.data.data.exp,
                            oldlv = info.lvupinfo.data.orginfo.oldlv,
                            oldexp = info.lvupinfo.data.orginfo.oldexp,
                            physic_old = info.org_physic,
                            physic = info.new_physic
                        }

                        if team_lvupdata.lv > team_lvupdata.oldlv then --升级了
                            AsyncUI.new(TeamLvupAnimLayer, self.parentTransform, team_lvupdata, AsyncUI.action(function()
                                    if GBIns:isRunningAnyLvupTuto() then --如果升级了，到了教程，跳转场景
                                        SwitchToScene("MainScene")
                                    end
                                end, true, false))
                        end
                    else
                        EventDispatcher.instance():dispatchEvent("OnQuestCompleteUIEnd")
                    end
                end, true, false)
            )

            --TeamLvupAnimLayer
        end, true, false),
        AsyncUI.action(function()
            -- logError("领取失败")
        end, true, false)
    )
end

function LvUpTaskControllerLayer:OnRefeshRemoveItems(_go)
    local trGroup = Util.FindChild(self.tr_questRoot, "List")
    self:RefeshQuest(self.NowSelectTagIndex)
end

function LvUpTaskControllerLayer:RefeshiUI()
    self:ContiRefeshQuest()
    self:CheckNew()
    self:RefeshTitle()
end

function LvUpTaskControllerLayer:CheckNew()
    for i = 1, #self.MenuTags do
        local Tag = self.MenuTags[i]
        Tag.New:SetActive(false)
    end

    local QuestDic = GBLua.Instance():GetShowLvUpQuests()
    for k, v in pairs(QuestDic) do
        if v.state == 1 then
            for i = 1, #self.MenuTags do
                local Tag = self.MenuTags[i]
                local QJO = self.QuestJODic:getCfgWithId(v.qid)
                if QJO ~= nil then
                    if QJO.level == Tag.Lv then
                        Tag.New:SetActive(true)
                    end
                end
            end
        end
    end
end

function LvUpTaskControllerLayer:JumpTo(_qi)
    return AsyncUI.run(function()
    local JumpInfo = _qi.QJO.SkipTo

    local data = {
        source_type = JumpInfo[1],
        source_par = JumpInfo[2]
    }
    local ItemGet = import("ControllerLayer/TwoStageBox/ItemGet/ItemGet")
    ItemGet.onJumpClick(
        data,
        AsyncUI.action(function()
            self:Show(false)
        end, true, false),
        AsyncUI.action(function()
            self:MakeShow()
            self:RefeshiUI()
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    do
        return
    end

    --具体的主线关卡
    if JumpInfo[1] == 1 then
        --每日行动

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        if JumpInfo[2] == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            local stageId = JumpInfo[2]
            local locked = false
            if not GBIns:isStageUnlock(stageId) then
                locked = true
            end
            local isOpen = true
            --每日任务关卡
            if stageId < 100 then
                if SYSLOCK.dailyAct > GBIns:getLv() then
                    isOpen = false
                else
                    local chapters = ChapterConfig.instance():getCfg()
                    local serverStamp = GBIns:getServerDateStamp()
                    local weekNow = tonumber(os.date("%w", serverStamp))

                    for k, chapter in pairs(chapters) do
                        local stages = chapter.StageIds
                        if table.indexOf(stages, self.stageId) then
                            if #chapter.OpenDays > 0 then
                                if table.indexOf(chapter.OpenDays, weekNow) == nil then
                                    isOpen = false
                                end
                            end
                            break
                        end
                    end
                end
            end
            if locked == true or not isOpen then
                PopBox:ShowPopID(20066)
                return
            end

            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            local chapterid = StageDic.instance():getCfgWithId(JumpInfo[2]).chapter
            --local chapterid = tonumber(string.sub(tostring(JumpInfo[2]),1,1))
            pcl:OnChaptClick(chapterid)
            pcl:OnSamallStageClick(JumpInfo[2])
            pcl:ResetJumpBack()
        end
    elseif JumpInfo[1] == 2 then
        --日常本
        if GBIns:getLv() >= SYSLOCK["dailyAct"] then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            if JumpInfo[2] == 0 then
                pcl:MakeSelectBattleType(1)
                pcl.pveMenu:OnDailyClick()
                pcl:ResetJumpBack()
            else
                pcl:MakeSelectBattleType(1)
                pcl.pveMenu:OnDailyClick()
                pcl:OnChaptClick(JumpInfo[2])
                pcl:ResetJumpBack()
            end
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["dailyAct"])))
        end
    elseif JumpInfo[1] == 3 then
        --爬塔
        if GBIns:getLv() >= SYSLOCK["tower"] then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            pcl:AfterShowTower()
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["tower"])))
        end
    elseif JumpInfo[1] == 4 then
        --pvp
        -- if GBIns:getLv() >= SYSLOCK["NRTA"] then
        if GBIns:doesPuppetOpen() then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            pcl:MakeSelectBattleType(2)
        else
            -- PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["NRTA"])))
            local StageConfig = import("Config.StageConfig")
            local stageCfg = StageConfig.instance():getCfgWithId(215)
            PopBox:ShowPopTex(string.format(GetUITransTex(11068), stageCfg.title .. " " .. stageCfg.name))
        end
    elseif JumpInfo[1] == 5 then
        --通感者者页签

        local pcl =
            AsyncUI.new(GachaControllerLayer, getRootPos(), AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
    elseif JumpInfo[1] == 6 then
        --商城
        AsyncUI.new(UpgradeControllerLayer, getRootPos(), AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), nil, AsyncUI.action(function(layer)
                self:Show(false)
                layer:MakeSelect(JumpInfo[2])
            end, true, false))
    elseif JumpInfo[1] == 7 then
        --好友

        --local layer = import("ControllerLayer.NewShopControllerLayer")
        local layer = import("ControllerLayer.ShopControllerLayer")
        local pcl =
            AsyncUI.new(layer, getRootPos(), AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        pcl:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 8 then
        --任务
        if GBIns:getLv() >= SYSLOCK["friend"] then
            local pcl =
                AsyncUI.new(FriendControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false), AsyncUI.action(function()
                    self:Show(false)
                end, true, false))
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["friend"])))
        end
    elseif JumpInfo[1] == 9 then
        --图鉴
        self:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 10 then
        --背包
        if GBIns:getLv() >= SYSLOCK["guide"] then

            local pcl =
                AsyncUI.new(GuideControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            pcl:MakeSelect(JumpInfo[2])
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["guide"])))
        end
    elseif JumpInfo[1] == 11 then
        --活动页面

        local pcl =
            AsyncUI.new(BagControllerLayer, getRootPos(), AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        pcl:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 12 then
        --主线章节选择(普通)
        AsyncUI.deferHide(function() self:Show(false) end)
        local EventControllerLayer = require "ControllerLayer.EventControllerLayer"
        if EventControllerLayer.checkActive(JumpInfo[2]) then
            local pcl =
                AsyncUI.new(EventControllerLayer, getRootPos(), JumpInfo[2], AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
        else
            self:Show(true)
        end
    elseif JumpInfo[1] == 13 then
        --子程式

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        if JumpInfo[2] == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:OnChaptClick(JumpInfo[2])
            pcl:ShowHard(false)
            pcl:ResetJumpBack()
        end
    elseif JumpInfo[1] == 14 then
        --主线章节选择(困难)

        local pcl =
            AsyncUI.new(StoneControllerLayer, getRootPos(), AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
    elseif JumpInfo[1] == 15 then
        --基地跳转

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self:MakeShow()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        if JumpInfo[2] == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:OnChaptClick(JumpInfo[2])
            pcl:ShowHard(true)
            pcl:ResetJumpBack()
        end
    elseif JumpInfo[1] == 16 then
        local info2 = JumpInfo[2]

        if info2 == 1 then
            --宿舍

            local dcl =
                AsyncUI.new(DormControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
        elseif info2 == 2 then
            --浴室
            GBIns:getRoomList(
                AsyncUI.action(function()

                    local dl =
                        AsyncUI.new(BathroomControllerLayer, getRootPos(), AsyncUI.action(function()
                            self:MakeShow()
                            self:RefeshiUI()
                        end, true, false), AsyncUI.action(function()
                            self:onBackHomeBtnClick()
                        end, true, false))
    self:Show(false)
                end, true, false),
                AsyncUI.action(function()
                    -- logError("拉取浴室信息失败");
                end, true, false)
            )
        elseif info2 == 3 then
            --委托中心
            local func = AsyncUI.action(function()

                local EntrustControllerLayer = import("ControllerLayer.EntrustControllerLayer")
                local ecl =
                    AsyncUI.new(EntrustControllerLayer, getRootPos(), AsyncUI.action(function()
                        self:MakeShow()
                        self:RefeshiUI()
                    end, true, false), AsyncUI.action(function()
                        self:onBackHomeBtnClick()
                    end, true, false))
    self:Show(false)
            end, true, false)
            if GBIns.entrustList == nil then
                GBIns:getEntrustData(
                    func,
                    AsyncUI.action(function()
                    end, true, false)
                )
            else
                func()
            end
        elseif info2 == 4 then
            --资料库


            local el =
                AsyncUI.new(GuideControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
        elseif info2 == 5 then
            --会客室

            local cl =
                AsyncUI.new(CommandCenter, GBIns.id, getRootPos(), AsyncUI.action(function()
                    self:MakeShow()
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
        elseif info2 == 6 then
        --基地商城
        end
    elseif JumpInfo[1] == 17 then

        local cl =
            AsyncUI.new(FetterControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        local info2 = JumpInfo[2]
        if info2 == 1 then
            cl:ShowFetter()
        elseif info2 == 2 then
            cl:ShowPower()
        end
    end

    end)
end

--刷新单个任务
function LvUpTaskControllerLayer:OnRefeshQuest(_transform, ID)
    local qi = QuestItem:SetItem_Quest(_transform, self.TrueShowList[ID])

    qi:setFunc(
        AsyncUI.action(function(qi)
            self:JumpTo(qi)
        end, true, false),
        AsyncUI.action(function(_qi)
            self:GetQuest(_qi)
        end, true, false)
    )
    table.insert(self.QuestItems, qi)
    qi:SetIndex(ID)
end

--从表里拿任务
function LvUpTaskControllerLayer:GetQuestList(index)
    self:RefeshTags()

    local Tag = self.MenuTags[index]

    self.ShowList = {}
    self.QuestItems = {}

    local QuestDic = GBLua.Instance():GetShowLvUpQuests()
    for k, v in pairs(QuestDic) do
        local QJO = self.QuestJODic:getCfgWithId(v.qid)
        if QJO ~= nil then
            if QJO.level == Tag.Lv then
                table.insert(self.ShowList, v)
            end
        end
    end

    --刷新已经完成的任务
    for k, v in pairs(GBIns.finished_quest) do
        local QJO = self.QuestJODic:getCfgWithId(v)
        if QJO ~= nil then
            if QJO.type == 14 and QJO.level == Tag.Lv then
                local quest = {}
                quest["id"] = v
                quest["qid"] = v
                quest["num"] = QJO.goal_val
                quest["state"] = 2
                table.insert(self.ShowList, quest)
            end
        end
    end

    self.NowQuestType = 14
    self:SortQuestAchi(self.ShowList)
end

--排序任务
function LvUpTaskControllerLayer:SortQuestAchi(list)
    table.sort(
        list,
        AsyncUI.action(function(a, b)
            local idxa = a.qid
            local idxb = b.qid
            local QJOa = self.QuestJODic:getCfgWithId(a.qid)
            local QJOb = self.QuestJODic:getCfgWithId(b.qid)

            if a.state == 1 then
                idxa = idxa - 100000
            elseif a.state == 2 then
                idxa = idxa + 100000
            -- else
            -- if a.num ~= 0 then
            --     idxa = idxa - (a.num / QJOa.goal_val) * 10000
            -- end
            end

            if b.state == 1 then
                idxb = idxb - 100000
            elseif b.state == 2 then
                idxb = idxb + 100000
            -- else
            --     if b.num ~= 0 then
            --         idxb = idxb - (b.num / QJOb.goal_val) * 10000
            --     end
            end

            return idxa < idxb
        end, true, false)
    )
end

--刷新标题栏
function LvUpTaskControllerLayer:RefeshTitle()
    self.Cur:RefeshTitle()
end

function LvUpTaskControllerLayer:onDestroy()
    for i, v in ipairs(self.eventHandlers) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end


AsyncUI.install(LvUpTaskControllerLayer, "ControllerLayer.LvUpTaskControllerLayer", 4, true)
return LvUpTaskControllerLayer

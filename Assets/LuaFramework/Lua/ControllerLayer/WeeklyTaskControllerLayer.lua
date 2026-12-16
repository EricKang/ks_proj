local AsyncUI = require("Utils.AsyncUI")
local WeeklyTaskControllerLayer = {}

WeeklyTaskControllerLayer.__index = WeeklyTaskControllerLayer

local CurControllerLayer = import("ControllerLayer.CurControllerLayer")
local MoudleLineItem = import(".NoviceEvent.MoudleLineItem")
local WeeklyQuestItem = import(".Weekly.WeeklyQuestItem")
local ActiveConfig = import("Config.ActiveConfig")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local ItemDic = import("Config.ItemDic")
local LuaResManager = require("Utils.LuaResManager")
local WeeklyDayItem = import(".Weekly.WeeklyDayItem")
local EventDispatcher = require("Common.EventDispatcher")
local ObjectPool = import("Utils.ObjectPool")

function WeeklyTaskControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, WeeklyTaskControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = WeeklyTaskControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.WeeklyTaskControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function WeeklyTaskControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Event/WeeklyTaskController"
    }, oncomplete)
end

function WeeklyTaskControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)



    local expCfg = ActiveConfig.expWeekQuestCfg
    local goldCfg = ActiveConfig.goldWeekQuestCfg
    self.eventCfgs = {}
    self.taskItems = {}
    self.taskList = {}
    if expCfg ~= nil then
        table.insert(self.eventCfgs, expCfg)
    end
    if goldCfg ~= nil then
        table.insert(self.eventCfgs, goldCfg)
    end

    if #self.eventCfgs == 0 then
        onfinished()
        return nil
    end

    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform

    LuaResManager:loadRes(
        "Event",
        "WeeklyTaskController",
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
    --title
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self:refreshTitle()
            self:Show(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        nil,
        5,
        AsyncUI.action(function()
            self:Show(false)
        end, true, false)
    )
    Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    Util.FindChild(self.gameObject.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.roleRoot = self.transform:Find("role")

    self.roles = {10011, 10005}
    self.words = {"exp", "coin"}

    self.tags = {}
    for i = 1, 2 do
        local go = self.transform:Find("tags/tag" .. i).gameObject
        if (i == 1 and expCfg ~= nil) or (i == 2 and goldCfg ~= nil) then
            local tag =
                MenuTagItem:setSubShopItem(
                go,
                nil,
                AsyncUI.action(function()
                    self:makeSelect(i)
                end, true, false)
            )
            tag.index = i
            if i >= #self.eventCfgs then
                tag:showCutLine(false)
            else
                tag:showCutLine(true)
            end
            table.insert(self.tags, tag)
        else
            go:SetActive(false)
        end
    end

    self.dayItems = {}
    for i = 1, 7 do
        local wd = WeeklyDayItem:New(self.transform:Find("dayGo/dayItemList/dayItem" .. i), i, handler(self, self.onDayClick), handler(self, self.checkDailyRewrd))
        table.insert(self.dayItems, wd)
    end

    self.quest_item = self.transform:Find("QuestListItem").gameObject
    self.quest_item:SetActive(false)

    self.taskSCView = self.transform:Find("ShowList"):GetComponent("SuperScrollViewController")
    self.taskSCView:NewScroll(
        self.quest_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:onRefreshTask(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.wordImg = self.transform:Find("wordImg"):GetComponent("Image")
    self.taskImg = self.transform:Find("taskImg"):GetComponent("Image")

    self.starX = -139
    self.lineLength = 540
    self.lineItem = self.transform:Find("lines/line")
    self.lineY = self.lineItem.localPosition.y
    self.linePool = ObjectPool:New(self.lineItem.gameObject, 10, self.transform:Find("lines"), 4)

    self.Slider = self.transform:Find("Time"):GetComponent("Slider")

    local dailyReward = self.transform:Find("dailyReward")
    self.dailyRewardGot = dailyReward:Find("got").gameObject
    self.dailyRewardIcon = dailyReward:Find("icon"):GetComponent("Image")
    self.dailyRewardNum = dailyReward:Find("num"):GetComponent("Text")
    self.dailyRewardCanget = dailyReward:Find("canget").gameObject
    dailyReward:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onDailyRewardClick))

    local weekReward = self.transform:Find("weekReward")
    self.weekRewardIcon = weekReward:Find("item/icon"):GetComponent("Image")
    self.weekRewardNum = weekReward:Find("item/num"):GetComponent("Text")

    self.weekGot = weekReward:Find("item/got").gameObject
    self.weekDayTxt = weekReward:Find("day"):GetComponent("Text")
    self.weekGetBtn = weekReward:Find("btnGet").gameObject
    self.weekGotBtn = weekReward:Find("btnGot").gameObject
    self.weekLock = self.weekGetBtn.transform:Find("lock").gameObject
    self.weekPs = self.weekGetBtn.transform:Find("ui_renwu2").gameObject
    self.weekGetBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onGetWeekRewardClick))

    self.eventHandlers = {}
    table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onSigleQuestChange", handler(self, self.refreshMe)))

    self:Show(true)

    local serverStamp = GBIns:getServerDateStamp()
    local weekNow = tonumber(os.date("%w", serverStamp))
    if weekNow == 0 then
        weekNow = 7
    end

    self.day = weekNow
    self.cfg = nil
    self:makeSelect(self.tags[1].index)

    return self

end

function WeeklyTaskControllerLayer:refreshTitle()
    self.Cur:RefeshTitle()
end

function WeeklyTaskControllerLayer:refreshMe()
    self:refreshTaskList()
    self:refreshDailyProgress()
    self:refreshWeeklyProgress()
end

function WeeklyTaskControllerLayer:getTaskList()
    table.Clear(self.taskList)
    if self.cfg ~= nil then
        for k, v in pairs(self.cfg.quests) do
            if tonumber(v.begin) == self.day then
                table.insert(self.taskList, v)
            end
        end
    end
end

function WeeklyTaskControllerLayer:getTaskListByDay(day)
    local task = {}
    if self.cfg ~= nil then
        for k, v in pairs(self.cfg.quests) do
            if tonumber(v.begin) == day then
                table.insert(task, v)
            end
        end
    end
    return task
end

function WeeklyTaskControllerLayer:refreshTaskList()
    self:getTaskList()
    self.taskSCView:ContinueScroll(#self.taskList)
end

function WeeklyTaskControllerLayer:onRefreshTask(tr, id)
    for k, v in pairs(self.taskItems) do
        if v.transform == tr then
            v:refreshMe(self.taskList[id])
            return
        end
    end

    local mi = WeeklyQuestItem:New(tr, handler(self, self.onJumpClick))
    mi:refreshMe(self.taskList[id])
    table.insert(self.taskItems, mi)
end

function WeeklyTaskControllerLayer:onJumpClick(data)
    if not string.IsNullOrEmpty(data.skip_to) then
        local SkipInfo = {}
        local src_arr = string.split(data.skip_to, "|")
        for k2, v2 in pairs(src_arr) do
            table.insert(SkipInfo, tonumber(v2))
        end

        local ItemGet = import("ControllerLayer/TwoStageBox/ItemGet/ItemGet")
        local skipData = {
            source_type = SkipInfo[1],
            source_par = SkipInfo[2]
        }
        ItemGet.onJumpClick(
            skipData,
            AsyncUI.action(function()
                self:Show(false)
            end, true, false),
            AsyncUI.action(function()
                self:Show(true)
                self:refreshMe()
            end, true, false),
            AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false)
        )
    end
end

function WeeklyTaskControllerLayer:makeSelect(index)
    self.tagIndex = index

    for k, v in pairs(self.tags) do
        v:MakeSelected(v.index == index)
        v:showRedPoint(self:checkWeekRedPoint(v.index))
    end

    self:LoadHeroFg(self.roles[index])
    
    local str = self.words[index]
    local filename1 = "weeklyLeft_" .. str
    local filename2 = "weeklyWord_" .. str
    loadSprite(self.taskImg, "eventbanner_"..filename1, filename1, "EventBanner")
    loadSprite(self.wordImg, "eventbanner_"..filename2, filename2, "EventBanner", AsyncUI.action(function(image, sprite)
        image:SetNativeSize()
    end, true, false))
    self.cfg = nil
    if index == 1 then
        self.cfg = ActiveConfig.expWeekQuestCfg
    elseif index == 2 then
        self.cfg = ActiveConfig.goldWeekQuestCfg
    end

    if self.cfg then
        local reward = JSToItem(self.cfg.qq_rewards)
        local itemJo = ItemDic.instance():getItemCfgWithId(reward.id)
        self.weekRewardIcon.sprite = DD.SkillAtlas[itemJo.icon]
        self.weekRewardNum.text = reward.count

        self.dayRewards = JS2Items(self.cfg.rewards)
        for k, v in pairs(self.dayItems) do
            v:refreshMe(self.dayRewards[k])
        end
    end

    self:onDayClick(self.day)
end

function WeeklyTaskControllerLayer:checkWeekRedPoint(index)
    local serverStamp = GBIns:getServerDateStamp()
    local weekNow = tonumber(os.date("%w", serverStamp))
    if weekNow == 0 then
        weekNow = 7
    end

    for i = 1, weekNow do
        if self:checkDailyRewrd(index, i) == 1 then
            return true
        end
    end

    return false
end

function WeeklyTaskControllerLayer:onDayClick(day)
    local serverStamp = GBIns:getServerDateStamp()
    local weekNow = tonumber(os.date("%w", serverStamp))
    if weekNow == 0 then
        weekNow = 7
    end

    if day > weekNow then
        --天数未到
        PopBox:ShowPopID(20200)
        return
    end

    self.day = day

    for k, v in pairs(self.dayItems) do
        v:makeSelect(k == day)
    end

    local reward = self.dayRewards[day]
    local itemJo = ItemDic.instance():getItemCfgWithId(reward.id)
    self.dailyRewardIcon.sprite = DD.SkillAtlas[itemJo.icon]
    self.dailyRewardNum.text = reward.count

    self:refreshMe()
end

function WeeklyTaskControllerLayer:LoadHeroFg(sid)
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

function WeeklyTaskControllerLayer:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine)
    end

    self.Spine = nil
end

function WeeklyTaskControllerLayer:onGetWeekRewardClick()
    if not GBIns:canGetWeekTaskReward(self.tagIndex + 300) then
        --每日奖励未全部领取
        PopBox:ShowPopID(20205)
        return
    end
    GBIns:getWeekQuestReward(
        self.tagIndex + 300,
        AsyncUI.action(function()
            self:refreshWeeklyProgress()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function WeeklyTaskControllerLayer:onDailyRewardClick()
    local state = self:checkDailyRewrd(self.tagIndex, self.day)
    if state == 2 then
        --奖励已领取
        PopBox:ShowPopID(20083)
        return
    end

    if state == 0 then
        --任务尚未完成
        PopBox:ShowPopID(20204)
        return
    end

    GBIns:getWeekTaskDailyReward(
        self.tagIndex + 300,
        self.day,
        AsyncUI.action(function()
            self:refreshDailyProgress()
            self:refreshWeeklyProgress()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function WeeklyTaskControllerLayer:refreshWeeklyProgress()
    local canGet = GBIns:canGetWeekTaskReward(300 + self.tagIndex)
    local count = GBIns:getWeekTaskProgress(300 + self.tagIndex)

    self.weekGot:SetActive(false)
    self.weekGotBtn:SetActive(false)
    self.weekGetBtn:SetActive(false)
    self.weekDayTxt.text = count .. "/" .. self.cfg.qq_days
    if count >= tonumber(self.cfg.qq_days) then
        if canGet then
            self.weekGetBtn:SetActive(true)
            self.weekLock:SetActive(false)
            self.weekPs:SetActive(true)
        else
            self.weekGot:SetActive(true)
            self.weekGotBtn:SetActive(true)
        end
    else
        self.weekGetBtn:SetActive(true)
        self.weekLock:SetActive(true)
        self.weekPs:SetActive(false)
    end
end

function WeeklyTaskControllerLayer:refreshDailyProgress()
    local max = #self.taskList
    local finished = 0
    for k, v in pairs(self.taskList) do
        local gbq = GBIns:getQuestWithQid(v.cid)
        if gbq and gbq.num >= v.goal_val then
            finished = finished + 1
        end
    end

    self.Slider.value = finished / max

    self.linePool:RecycleAll()

    local offset = 540 / max
    for i = 1, finished do
        local go = self.linePool:Get()
        go:SetActive(true)
        go.transform.localPosition = Vector3(self.starX + offset * i, self.lineY, 0)
        go.transform.localScale = Vector3.one
        local ml = MoudleLineItem:New(go)
        ml:SetExp(i)
        ml:SetNoviceLineColor(0)
    end

    for i = finished + 1, max do
        local go = self.linePool:Get()
        go:SetActive(true)
        go.transform.localPosition = Vector3(self.starX + offset * i, self.lineY, 0)
        go.transform.localScale = Vector3.one
        local ml = MoudleLineItem:New(go)
        ml:SetExp(i)
        ml:SetNoviceLineColor(1)
    end

    local state = self:checkDailyRewrd(self.tagIndex, self.day)
    self.dailyRewardGot:SetActive(state == 2)
    self.dailyRewardCanget:SetActive(state == 1)

    for k, v in pairs(self.dayItems) do
        v:refreshState()
    end
end

function WeeklyTaskControllerLayer:refreshLines()
end

--0:not finish 1:finished 2:got
function WeeklyTaskControllerLayer:checkDailyRewrd(tag, day)
    if tag == nil then
        tag = self.tagIndex
    end

    return GBIns:checkWeekDailyRewrd(300 + tag, day)
end

function WeeklyTaskControllerLayer:onDestroy()
    for i, v in ipairs(self.eventHandlers) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end

function WeeklyTaskControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function WeeklyTaskControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

function WeeklyTaskControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)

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


AsyncUI.install(WeeklyTaskControllerLayer, "ControllerLayer.WeeklyTaskControllerLayer", 4, true)
return WeeklyTaskControllerLayer

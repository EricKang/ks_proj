local AsyncUI = require("Utils.AsyncUI")
local NoviceEventControllerLayer = {}

NoviceEventControllerLayer.__index = NoviceEventControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local EventQuestItem = import(".NoviceEvent.EventQuestItem")
local NoviceGiftItem = import(".NoviceEvent.NoviceGiftItem")
local MoudleLineItem = import(".NoviceEvent.MoudleLineItem")
local UIMenuCon = import(".NoviceEvent.UIMenuCon")
local ActiveConfig = import("Config.ActiveConfig")
local EventDispatcher = require("Common.EventDispatcher")

local UpgradeControllerLayer = require "ControllerLayer.UpgradeControllerLayer"
local PveControllerLayer = require "ControllerLayer.PveControllerLayer"
local GachaControllerLayer = require "ControllerLayer.GachaControllerLayer"
local QuestControllerLayer = require "ControllerLayer.QuestControllerLayer"
local FriendControllerLayer = require "ControllerLayer.FriendControllerLayer"
local GuideControllerLayer = require "ControllerLayer.GuideControllerLayer"
local BagControllerLayer = require "ControllerLayer.BagControllerLayer"
local StoneControllerLayer = require "ControllerLayer.StoneControllerLayer"
local GachaCharInfo = import("ControllerLayer.Gacha.GachaCharInfo")
--local EventControllerLayer = require "ControllerLayer.EventControllerLayer"
local StageDic = require "Config.StageConfig"
local ItemDic = import("Config.ItemDic")

function NoviceEventControllerLayer:New(parentTransform, onfinished, onAllfinish, thirdcallback, xingbing_type, img_name, onGet, onloadcomplete)
    local self = {}
    setmetatable(self, NoviceEventControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.thirdcallback = thirdcallback
    self.xingbing_type = xingbing_type
    self.img_name = img_name
    self.onGet = onGet
    self._uiClass = NoviceEventControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.NoviceEventControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, thirdcallback, xingbing_type, img_name, onGet), onloadcomplete)
end

function NoviceEventControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Event/NoviceEventController"
    }, oncomplete)
end

function NoviceEventControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, thirdcallback, xingbing_type, img_name, onGet)


    self.xingbing_type = xingbing_type --新兵考核类型
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    self.onGet = onGet

    LuaResManager:loadRes(
        "Event",
        "NoviceEventController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    local tr = self.transform

    self.BtnInfo = self.transform:Find("title/RuleBtn"):GetComponent("JButton")
    self.BtnInfo:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnClickInfo()
        end, true, false)
    )
    self.go_info = self.transform:Find("title/Info").gameObject
    --go_info = transform.Find("title/Info").GetComponent<SystemInfoBoard>();
    --go_info.Init();
    self.go_info.gameObject:SetActive(false)

    self.tr_qiu = self.transform:Find("jinyanqiu")
    self.tr_qiu.gameObject:SetActive(false)

    --menu
    local _go = self.transform:Find("menu").gameObject
    self.MenuCon =
        UIMenuCon:New(
        _go,
        AsyncUI.action(function(go)
            self:OnMenuClick(go)
        end, true, false)
    )
    self.MenuCon:RefeshMenu()
    self.newNoti = {}
    for k, v in pairs(self.MenuCon.items) do
        table.insert(self.newNoti, v.goNew)
    end

    --进度条线
    self.tr_Line = self.transform:Find("lines")
    self.go_Line = self.tr_Line:Find("line").gameObject
    self.go_Line:SetActive(false)
    self.LineList = {}
    for i = 1, 9 do
        local go_q = newObject(self.go_Line)
        go_q.transform:SetParent(self.tr_Line, false)
        local qli = MoudleLineItem:New(go_q)
        table.insert(self.LineList, qli)
    end

    self.slider_num = self.transform:Find("Time/progress"):GetComponent("Text")
    self.Slider = self.transform:Find("Time"):GetComponent("Slider")

    --任务列表
    self.QuestItemList = {}
    local tr_QuestItem = self.transform:Find("List/Mask/List")
    self.go_QuestItem = tr_QuestItem:Find("EventListItem").gameObject

    --拼图奖励
    self.EventGetItemList = {}
    self.EventGetItemGroup1 = self.transform:Find("items1")
    self.EventGetItemGroup2 = self.transform:Find("items2")
    for i = 1, self.EventGetItemGroup1.childCount do
        local go = self.EventGetItemGroup1:GetChild(i - 1).gameObject
        local item =
            NoviceGiftItem:New(
            go,
            AsyncUI.action(function(g)
                self:GetGiftItem(g)
            end, true, false)
        )
        table.insert(self.EventGetItemList, item)
    end
    for i = 1, self.EventGetItemGroup2.childCount do
        local go = self.EventGetItemGroup2:GetChild(self.EventGetItemGroup2.childCount - i).gameObject
        local item =
            NoviceGiftItem:New(
            go,
            AsyncUI.action(function(g)
                self:GetGiftItem(g)
            end, true, false)
        )
        table.insert(self.EventGetItemList, item)
    end

    --拼图碎片
    self.JigsawsList = {}
    for i = 1, 9 do
        local go = self.transform:Find("jigsaw"):GetChild(i - 1).gameObject

        loadSprite(go:GetComponent("Image"), "eventbanner_" .. img_name .. "_" .. (i + 1), img_name .. "_" .. (i + 1), "EventBanner")
        go:SetActive(false)
        table.insert(self.JigsawsList, go)
    end

    loadSprite(self.transform:Find("pbg"):GetComponent("Image"), "eventbanner_" .. img_name .. "_1", img_name .. "_1", "EventBanner")

    --返回
    local backBtn =
        tr:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        tr:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    self.SCView_Quest = tr:Find("List"):GetComponent("SuperScrollViewController")

    self.left_day = tr:Find("LeftTime"):GetComponent("Text")

    self.transform:Find("btnCharInfo"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCharInfoClick))

    self:Show(true)

    local huodong = ActiveConfig:getXinbingCfg(self.xingbing_type)

    local pingtuRewards = huodong.puzzle_award --可以领取的奖励
    self.hid = 0
    for k, v in pairs(pingtuRewards) do
        local it = JSToItem(v.award)
        local itemCfg = ItemDic.instance():getItemCfgWithId(it.id)
        if itemCfg and itemCfg.type == 12 then
            self.hid = itemCfg.value
            break
        end
    end

    self.eventHandlers = {}

    table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onSigleQuestChange", handler(self, self.RefeshEvent)))

    return self

end

function NoviceEventControllerLayer:onCharInfoClick()
    return AsyncUI.run(function()

    local charInfo =
        AsyncUI.new(GachaCharInfo, getRootPos(), nil, AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)
    charInfo:show(true, {self.hid})

    end)
end

function NoviceEventControllerLayer:onDestroy()
    for i, v in ipairs(self.eventHandlers) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end

function NoviceEventControllerLayer:CheckOpen()
    local leftDay = ActiveConfig:getXingbingLeftDay(self.xingbing_type)

    if leftDay ~= nil then
        if leftDay >= 0 then
            --开启中
            self.left_day.text = string.format(GetUITransTex(10706), (leftDay + 1))
        else
            --已结束
            self.left_day.text = ""
        end
    else
        --已结束
        self.left_day.text = ""
    end
end

--显示系统规则
function NoviceEventControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg({72,73}, nil)
end

--全部刷新
function NoviceEventControllerLayer:RefeshEvent()
    --奖励列表
    self:RefeshEventGifts()
    --任务列表
    self:RefeshQuestItems()
    --进度线
    self:RefeshLine()
    if self.onGet ~= nil then
        self.onGet()
    end
end

--是否可以领取
function NoviceEventControllerLayer:CheckCanGet(tb, it)
    local its = json.decode(it)
    if tb[its[1]] == 1 and tb[its[2]] == 1 and tb[its[3]] == 1 then
        return 1
    end
    return 0
end

--角色碎片奖励列表
function NoviceEventControllerLayer:RefeshEventGifts()
    local timer = 0

    local huodong = ActiveConfig:getXinbingCfg(self.xingbing_type)

    self.puzzle_num = huodong.puzzle_num --拼图数量
    self.finish_interval = huodong.finish_interval --几个任务解锁一个拼图
    local pingtuRewards = huodong.puzzle_award --可以领取的奖励

    local got_puzzle = GBIns:getXb(self.xingbing_type).got_puzzle or {}
    local got_award = GBIns:getXb(self.xingbing_type).got_award or {}

    for i = 1, #self.JigsawsList do
        --self.JigsawsList[i]:SetActive(false)
    end
    --碎片

    --移动光球
    if self.isFirst ~= nil then
        for k, v in pairs(got_puzzle) do
            if not self.JigsawsList[tonumber(v)].activeSelf then
                self.tr_qiu.gameObject:SetActive(true)
                local maxi = 1
                for i = 1, #self.LineList do
                    if self.LineList[i].img_line.gameObject.activeSelf then
                        maxi = i
                    end
                end
                self.tr_qiu.position = self.LineList[maxi].transform.position
                self.tr_qiu:DOMove(self.JigsawsList[tonumber(v)].transform.position, 0.55):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self.tr_qiu.gameObject:SetActive(false)
                            self.JigsawsList[tonumber(v)]:SetActive(true)
                        end, true, false)
                    )
                )
            end
        end
    else
        self.isFirst = ""
        for k, v in pairs(got_puzzle) do
            self.JigsawsList[tonumber(v)]:SetActive(true)
        end
    end

    --碎片获得情况
    --全部碎片未获得
    local sqs = {0, 0, 0, 0, 0, 0, 0, 0, 0}
    --部分碎片获得
    for k, v in pairs(got_puzzle) do
        sqs[tonumber(v)] = 1
    end
    --奖励领取情况
    --奖励未获得
    local rws = {0, 0, 0, 0, 0, 0, 0}
    --可以领取的奖励列表
    for k, v in pairs(pingtuRewards) do
        local kn = tonumber(k)
        local it = v.puzzles
        rws[kn] = self:CheckCanGet(sqs, it)
    end

    --已经领取的奖励列表
    for k, v in pairs(got_award) do
        rws[tonumber(v + 1)] = 2
    end
    --奖励显示
    for k, v in pairs(pingtuRewards) do
        local eli = self.EventGetItemList[tonumber(k)]
        local it = JSToItem(v.award)
        eli:SetItem(tonumber(k), it, rws[tonumber(k)]) --七个的版本
    end
end

--领取角色碎片奖励
function NoviceEventControllerLayer:GetGiftItem(item)
    if not item.CanGet then
        PopBox:ShowPopID(20102)
        return
    end

    if item.IsGet then
        PopBox:ShowPopID(20101)
        return
    end

    GBIns:getXinbingPuzzleAward(
        (item.Index - 1),
        self.xingbing_type,
        AsyncUI.action(function()
            -- logError("领取成功")
            --_qi:SetAnim(function()
            --   self:OnRefeshRemoveItems(_qi)
            --end)
            self:RefeshEvent()
        end, true, false),
        AsyncUI.action(function()
            logError("领取失败")
        end, true, false)
    )
end

--刷新任务列表
function NoviceEventControllerLayer:RefeshQuestItems()
    self.RefeshType = self.MenuCon.IndexNow

    local huodong = ActiveConfig:getXinbingCfg(self.xingbing_type)

    local start_time = huodong.start
    local now_time = GBIns:GetServerTime()
    --活动过去了多少天
    local pass_days = getDaysBetweenDate(start_time, now_time) + 1

    local questCfgs = ActiveConfig:getXinbingQuestCfg(self.xingbing_type)
    --活动任务配置
    local EventNum = 0
    local FinishendEventNum = 0

    self.ShowQuestList = {}
    local finishArr = {0, 0, 0, 0, 0}
    --tag页天数
    local tagDay = self.MenuCon.IndexNow
    for k, v in pairs(questCfgs) do
        EventNum = EventNum + 1
        --天数解析
        local regStr = v.begin
        local regTb = CovertStrToTable(regStr)

        local quest = GBIns:getQuestWithQid(k)
        if quest == nil then
            --是否在完成列表里
            if GBIns:isQuestFinished(k) then
                quest = {}
                quest["id"] = k
                quest["qid"] = k
                quest["num"] = 1
                quest["state"] = 2
            else
                quest = {}
                quest["id"] = k
                quest["qid"] = k
                quest["num"] = 0
                quest["state"] = 0
            end
        end

        if quest.state == 1 then
            if (regTb.k == "reg" and tonumber(regTb.v) and tonumber(regTb.v) <= GBIns.reg_days) or (regTb.k == "days" and tonumber(regTb.v) and tonumber(regTb.v) <= pass_days) then
                finishArr[tonumber(regTb.v)] = finishArr[tonumber(regTb.v)] + 1
            end
        end

        if quest.state == 2 then
            FinishendEventNum = FinishendEventNum + 1
        end

        if (regTb.k == "reg" and tonumber(regTb.v) == tagDay) or (regTb.k == "days" and tonumber(regTb.v) == (tagDay)) then
            table.insert(self.ShowQuestList, quest)
        end
    end

    table.sort(
        self.ShowQuestList,
        AsyncUI.action(function(a, b)
            local aState = a.state
            if aState >= 2 then
                aState = -1
            end
            local bState = b.state
            if bState >= 2 then
                bState = -1
            end

            if aState == bState then
                return a.id < b.id
            else
                return aState > bState
            end
        end, true, false)
    )

    for k, v in pairs(finishArr) do
        if v > 0 then
            self.newNoti[k]:SetActive(true)
        else
            self.newNoti[k]:SetActive(false)
        end
    end

    self.SCView_Quest:NewScroll(
        self.go_QuestItem,
        #self.ShowQuestList,
        AsyncUI.action(function(Tr_item, Index)
            self:OnRefeshQuest(Tr_item, Index + 1)
        end, true, false)
    )

    --一共显示27个
    if EventNum > huodong.puzzle_num * huodong.finish_interval then
        EventNum = huodong.puzzle_num * huodong.finish_interval
    end

    self.slider_num.text = "" .. FinishendEventNum .. "/" .. EventNum
    self.Slider.maxValue = EventNum
    self.Slider.value = FinishendEventNum
end

--刷新单个任务
function NoviceEventControllerLayer:OnRefeshQuest(_transform, Index)
    local qi =
        EventQuestItem:SetItem_Quest(
        _transform,
        self.ShowQuestList[Index],
        AsyncUI.action(function(qi)
            self:JumpTo(qi)
        end, true, false),
        AsyncUI.action(function(_qi)
            self:GetQuest(_qi)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
    table.insert(self.QuestItemList, qi)
end

--跳转
function NoviceEventControllerLayer:JumpTo(_qi)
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
            local chapterid = StageDic.instance():getCfgWithId(JumpInfo[2]).chapter
            --local chapterid = tonumber(string.sub(tostring(JumpInfo[2]),1,1))
            pcl:OnChaptClick(chapterid)
            pcl:OnSamallStageClick(JumpInfo[2])
            pcl:ResetJumpBack()
        end
    elseif JumpInfo[1] == 2 then
        --营救行动
        if GBIns:getLv() >= SYSLOCK["dailyAct"] then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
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
        --虚拟演习
        if GBIns:getLv() >= SYSLOCK["tower"] then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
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
        --扭蛋
        -- if GBIns:getLv() >= SYSLOCK["NRTA"] then
        if GBIns:doesPuppetOpen() then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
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
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
    elseif JumpInfo[1] == 6 then
        --商城
        AsyncUI.new(UpgradeControllerLayer, getRootPos(), AsyncUI.action(function()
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

        local pcl =
            AsyncUI.new(QuestControllerLayer, getRootPos(), AsyncUI.action(function()
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        self:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 10 then
        --背包
        if GBIns:getLv() >= SYSLOCK["guide"] then

            local pcl =
                AsyncUI.new(GuideControllerLayer, getRootPos(), AsyncUI.action(function()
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
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
        else
            self:RefeshiUI()
        end
    elseif JumpInfo[1] == 13 then
        --子程式

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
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
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
    elseif JumpInfo[1] == 15 then

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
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
    end

    end)
end

--领取任务
function NoviceEventControllerLayer:GetQuest(_qi)
    GBIns:completeQuest(
        _qi.Quest.id,
        AsyncUI.action(function(obj)
            --发送消息， 显示ui
            --延迟一些
            --[[self.transform:DOScaleZ(1, 0):SetDelay(1):OnComplete(
                funcToTweenAction(
                    function()
                        EventDispatcher.instance():dispatchEvent("ShowRewards",obj);
                    end
                )
            )]]
            PopRewardBox:ShowPopItems(
                obj,
                AsyncUI.action(function()
                    self:RefeshEvent()
                end, true, false)
            )

            -- logError("领取成功")
            --_qi:SetAnim(function()
            --   self:OnRefeshRemoveItems(_qi)
            --end)
        end, true, false),
        AsyncUI.action(function()
            logError("领取失败")
        end, true, false)
    )
end

--刻度线
function NoviceEventControllerLayer:RefeshLine()
    for i = 1, #self.LineList do
        local qli = self.LineList[i]

        qli:SetExp(i * self.finish_interval)

        local slideenow = self.Slider.value

        if (i * self.finish_interval > slideenow) then
            qli:SetNoviceLineColor(1)
        else
            qli:SetNoviceLineColor(0)
        end

        local x = -35
        if (i > 1) then
            x = -35 + (105 * (i - 1))
        end

        self.LineList[i].transform.localPosition = Vector3(x, -15.9, 0)
        self.LineList[i].transform.localScale = Vector3(1, 1, 1)
    end
end

function NoviceEventControllerLayer:OnMenuClick(go)
    --tag页天数
    local tagDay = go.Index

    --注册天数
    local reg_days = GBIns.reg_days

    local huodong = ActiveConfig:getXinbingCfg(self.xingbing_type)

    local start_time = huodong.start + GBIns.timeZoneD

    local tmp = true

    if huodong.limit_type == "act_time" then
        local now_time = GBIns:GetServerTime()
        --活动过去了多少天
        local pass_days = getDaysBetweenDate(start_time, now_time)
        tmp = (tagDay - 1) > pass_days
    else
        tmp = tagDay > reg_days
    end

    --if tagDay > reg_days then

    if tmp then
        PopBox:ShowPopID(20200)
        return
    end

    self.MenuCon.NowcheckBtn = go
    self.MenuCon:SetMenuChange()
    self:RefeshEvent()
end

function NoviceEventControllerLayer:RefeshTitle()
end

function NoviceEventControllerLayer:RefeshiUI()
    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )

    self.gameObject:SetActive(true)
    --self.MenuCon:RefeshMenu()
    --点开一个
    self:OnMenuClick(self.MenuCon.NowcheckBtn)
    self:RefeshTitle()
end

function NoviceEventControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        --点开一个
        self.MenuCon:RefeshMenu()
        self:OnMenuClick(self.MenuCon.items[1])

        --self.go_info:RefeshInfo(6);

        self:RefeshTitle()
        self:CheckOpen()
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

function NoviceEventControllerLayer:OnClickInfo()
    self.go_info.gameObject:SetActive(true)
end

function NoviceEventControllerLayer:onBackBtnClick()
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self.onfinished()

    EventDispatcher.instance():dispatchEvent("OnNoviceEnd")
end

function NoviceEventControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self.onAllfinish()
    EventDispatcher.instance():dispatchEvent("OnNoviceEnd")
end

function NoviceEventControllerLayer:ClearGC()
end

function NoviceEventControllerLayer.checkActive()
    if not ActiveConfig:isActiveOpen(ActiveEnum.XB) then
        PopBox:ShowPopID(20070)
        return false
    end

    return true
end


AsyncUI.install(NoviceEventControllerLayer, "ControllerLayer.NoviceEventControllerLayer", 8, true)
return NoviceEventControllerLayer

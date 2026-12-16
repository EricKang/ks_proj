local AsyncUI = require("Utils.AsyncUI")
local EventControllerLayer = {}

EventControllerLayer.__index = EventControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local MenuTagItem = import(".MenuTag.MenuTagItem")

local NoviceEventControllerLayer = import(".NoviceEventControllerLayer")
local SignControllerLayer = require "ControllerLayer.SignControllerLayer"
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
local InquiryControllerLayer = import("ControllerLayer.InquiryControllerLayer")
local StoryControllerLayer = import("ControllerLayer.StoryControllerLayer")

local DropShopControllerLayer = import("ControllerLayer.DropShopControllerLayer")
local CashControllerLayer = import("ControllerLayer.CashControllerLayer")
local TowerControllerLayer = import("ControllerLayer.TowerControllerLayer")
local StoneControllerLayer = import("ControllerLayer.StoneControllerLayer")
local RealtimePvpController = require "ControllerLayer.RealtimePvpController"
local ShopControllerLayer = require "ControllerLayer.ShopControllerLayer"
local GameConfig = require "Config.GameConfig"
local QuestJODic = require "Config.QuestConfig"
local ItemDic = import("Config.ItemDic")
local ActiveConfig = import("Config.ActiveConfig")

local SimpleItem = import("ControllerLayer.Bag.SimpleItem")
local ConsumeEvent = import("ControllerLayer.Event.ConsumeEvent")

--签到板子
local SignEvent = import(".Event.SignEvent")

--苏苏酱，行动力补给板子
local DailyItemGetEvent = import(".Event.DailyItemGetEvent")

--内部跳转板子
local InnerJumpEvent = import(".Event.InnerJumpEvent")
local PhysicGetEvent = import(".Event.PhysicGetEvent")
local BossBattleControllerLayer = require "ControllerLayer.BossBattleControllerLayer"

function EventControllerLayer:New(parentTransform, eventId, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, EventControllerLayer)
    self.parentTransform = parentTransform
    self.eventId = eventId
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = EventControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.EventControllerLayer", AsyncUI.pack(parentTransform, eventId, onfinished, onAllfinish), onloadcomplete)
end

function EventControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Event/EventController"
    }, oncomplete)
end

function EventControllerLayer:afterpreload(parentTransform, eventId, onfinished, onAllfinish)



    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Event",
        "EventController",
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

    local tr = self.transform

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

    --标题栏货币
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
        nil,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false)
    )

    --Tag页
    self.MenuTags = {}
    local go_tag = tr:Find("EventTypes/btns/Mask/TypeItem").gameObject

    self.goTag = go_tag

    self.tags = {}
    self.NowSelectTagIndex = 0
    local idx = self:refreshEvent(eventId)
    go_tag:SetActive(false)

    --签到活动
    self.SignCon = SignEvent:New(tr:Find("SignEvent"))

    --每日领取活动
    self.dailyItemGetEvent = DailyItemGetEvent:New(self.transform:Find("DailyItemGetEvent"))

    --内部跳转活动
    self.innerJumpEvent = InnerJumpEvent:New(self.transform:Find("InnerJumpEvent"))

    --内部跳转活动
    self.physicGetEvent =
        PhysicGetEvent:New(
        self.transform:Find("PhysicGetEvent"),
        AsyncUI.action(function()
            self:CheckNew()
        end, true, false)
    )

    -- 累计消费
    self.consumeEvent = ConsumeEvent:New(self.transform:Find("consumeEvent"))
    self.consumeEvent:Show(false)

    --调查任务
    self.go_Search = tr:Find("SearchEvent").gameObject
    self.tex_Diaocha_time = tr:Find("SearchEvent/BasePanel/EventTime"):GetComponent("Text")
    self.tex_Diaocha_tex = tr:Find("SearchEvent/BasePanel/EventStartBtn/cant/Text"):GetComponent("Text")
    self.tex_Diaocha_title = tr:Find("SearchEvent/BasePanel/EventE"):GetComponent("Text")
    self.tex_Diaocha_desc = tr:Find("SearchEvent/BasePanel/EventContent"):GetComponent("Text")
    self.tex_Diaocha_desc.gameObject:SetActive(true)
    self.go_DiaochaCant = tr:Find("SearchEvent/BasePanel/EventStartBtn/cant").gameObject
    self.go_DiaochaCant:SetActive(false)

    self.GameConfig = GameConfig.instance()

    self.BtnInfo = self.transform:Find("title/RuleBtn")
    self.BtnInfo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnRuleClick()
        end, true, false)
    )

    self.RuleType = -1

    --提示红点（其实是蓝色的）
    --self.new_Action = tr:Find("EventTypes/TypeItems1/new").gameObject;
    --self.new_Resource = tr:Find("EventTypes/TypeItems2/new").gameObject;

    self:Show(true, idx)

    return self

end

function EventControllerLayer:refreshEvent(eventId)
    --已经开启的活动
    self.openEvent = ActiveConfig:getAllOpenBanner()

    if #self.openEvent == #self.MenuTags then
        return nil
    end

    for k, v in pairs(self.MenuTags) do
        destroy(v.gameObject)
    end

    table.Clear(self.MenuTags)

    local idx = 1
    for i = 1, #self.openEvent do
        local bannerE = self.openEvent[i]
        if eventId ~= nil and bannerE.id == eventId then
            idx = i
        end
        local go = newObject(self.goTag)
        go:SetActive(true)
        go.transform:SetParent(self.goTag.transform.parent)
        go.transform.localPosition = Vector3(0, 0, 0)
        go.transform.localScale = Vector3(1, 1, 1)
        local tagItem = MenuTagItem:SetItem(go)
        tagItem.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:MakeSelect(i)
            end, true, false)
        )
        tagItem:setTitle(bannerE.tag_tex)
        tagItem.bannerE = bannerE
        tagItem.redPoint = tagItem.transform:Find("new").gameObject
        table.insert(self.MenuTags, tagItem)

        --
        if bannerE.act_type == 6 then
            go:SetActive(false)
        end
    end

    return idx
end

--点击红点
function EventControllerLayer:OnRuleClick()
    --每日领取类
    if self.RuleType == 1 then
        TutoInfoBox:ShowMultiTutoImg({5}, nil)
    end
    --拼图类
    if self.RuleType == 2 then
        TutoInfoBox:ShowMultiTutoImg({72, 73}, nil)
    end
end

function EventControllerLayer:getEventIndexByEventId(eid)
    for k, v in pairs(self.openEvent) do
        if v.id == eid then
            return k
        end
    end

    return nil
end

function EventControllerLayer:onInvClick(bannerE)
    return AsyncUI.run(function()
    local idx = 1
    if bannerE then
        self:getEventIndexByEventId(bannerE.id)
    end

    local inv = UnityEngine.PlayerPrefs.GetInt("Investigation" .. INVSTORYID .. (GBIns.id or 0))
    AsyncUI.deferHide(function() self:Show(false, idx) end)

    local func = AsyncUI.action(function()
        local dl =
            AsyncUI.new(InquiryControllerLayer, getRootPos(), AsyncUI.action(function()
                self:CheckNew()
                self:Show(true, idx)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), 1)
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

function EventControllerLayer:NoviceStartBtnClick(bannerE)
    return AsyncUI.run(function()
    --if NoviceEventControllerLayer.checkActive() then
    local idx = self:getEventIndexByEventId(bannerE.id)


    local type = nil
    local img_name = string.gsub(bannerE.big_img, "Event", "Novice")
    local act_key = bannerE.act_key
    if act_key == "xinbingCfg2" then
        type = 102
    end

    AsyncUI.new(NoviceEventControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true, idx)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), nil, type, img_name, AsyncUI.action(function()
            self:CheckNew()
        end, true, false))
    self:Show(false, idx)
    --end

    end)
end

--Tag页切换
function EventControllerLayer:MakeSelect(index)
    if not self.checkActive(index) then
        return
    end

    if self.NowSelectTagIndex == index then
        return
    end

    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end

    if index == nil then
        return
    end

    self.MenuTags[index]:MakeSelected(true)

    self.Cur:RefeshTitle()

    self.dailyItemGetEvent:Show(false)
    self.SignCon:Show(false)
    self.innerJumpEvent:Show(false)
    self.go_Search:SetActive(false)
    self.physicGetEvent:Show(false)

    self.BtnInfo.gameObject:SetActive(false)

    local bannerE = self.openEvent[index]
    local act_cfg = ActiveConfig:getActCfg(bannerE.act_key)

    if bannerE.act_type == 1 then
        --每日领取类型
        --self.BtnInfo.gameObject:SetActive(true)
        self.RuleType = 1
        self.dailyItemGetEvent:SetEvent(
            bannerE,
            GBIns:getActivity()[bannerE.act_key],
            AsyncUI.action(function()
                self:OnGetDailyRewardsBtnClick(bannerE.act_key)
            end, true, false)
        )
    elseif bannerE.act_type == 2 then
        --拼图类型
        self.BtnInfo.gameObject:SetActive(true)
        self.RuleType = 2
        self.innerJumpEvent:Show(
            true,
            bannerE,
            AsyncUI.action(function()
                self:NoviceStartBtnClick(bannerE)
            end, true, false)
        )
    elseif bannerE.act_type == 3 then
        --活动签到类型
        self.SignCon:Show(true, bannerE)
    elseif bannerE.act_type == 4 then
        --大型活动类型
        self.innerJumpEvent:Show(
            true,
            bannerE,
            AsyncUI.action(function()
                self:onInvClick(bannerE)
            end, true, false)
        )
    elseif bannerE.act_type == 5 then
        --内部跳转类型
        self.innerJumpEvent:Show(
            true,
            bannerE,
            AsyncUI.action(function(act)
                self:onJumpClick(act)
            end, true, false)
        )
    elseif bannerE.act_type == 7 then
        --Boss战类型
        self.innerJumpEvent:Show(
            true,
            bannerE,
            AsyncUI.action(function()
                self:onBossClick(bannerE)
            end, true, false)
        )
    elseif bannerE.act_type == 8 then
        --新版的行动力补给
        self.physicGetEvent:Show(
            true,
            bannerE,
            AsyncUI.action(function()
            end, true, false)
        )
    elseif bannerE.act_type == 0 then
        --通用类型
        self.innerJumpEvent:Show(
            true,
            bannerE,
            AsyncUI.action(function(act)
                self:onJumpClick(act)
            end, true, false)
        )
    elseif bannerE.act_type == 10 then
        self.innerJumpEvent:Show(
            true,
            bannerE,
            AsyncUI.action(function(act)
                self:onJumpClick(act)
            end, true, false)
        )
    end

    self.NowSelectTagIndex = index

    --检查红点（其实是蓝点）
    self:CheckNew()
end

--跳转
function EventControllerLayer:onJumpClick(bannerE)
    return AsyncUI.run(function()
    if not string.IsNullOrEmpty(bannerE.act_id) then
        if bannerE.act_key == "junlinCfg" then
            local JLArr = ActiveConfig:getJunlinCfg()
            local tagId = 0
            if JLArr ~= nil then
                for k, tagData in pairs(JLArr) do
                    for _k, pv in pairs(tagData.list) do
                        if pv.id == tonumber(bannerE.act_id) then
                            if not GBIns:hadBought(pv.id) then
                                tagId = tagData.id
                            end
                        end
                    end
                end
            end
            if tagId > 0 then
                --local layer = import("ControllerLayer.NewShopControllerLayer")
                local layer = import("ControllerLayer.ShopControllerLayer")
                local pcl =
                    AsyncUI.new(layer, getRootPos(), AsyncUI.action(function()
                        self.gameObject:SetActive(true)
                        self:RefeshiUI()
                    end, true, false), AsyncUI.action(function()
                        self:onBackHomeBtnClick()
                    end, true, false), AsyncUI.action(function()
                        self.gameObject:SetActive(false)
                    end, true, false))
                pcl:MakeSelect(tagId + 20000)
            end
        end

        if bannerE.act_key == "dropShopCfg" then

            local bcl =
                AsyncUI.new(DropShopControllerLayer, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self.gameObject:SetActive(false)
        end
    else
        if bannerE.act_key == "dropShopCfg" then

            local bcl =
                AsyncUI.new(DropShopControllerLayer, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self.gameObject:SetActive(false)
        end

        local act_cfg = ActiveConfig:getActCfg(bannerE.act_key)

        if act_cfg.link_url ~= nil and act_cfg.link_url ~= "" then
            UnityEngine.Application.OpenURL(act_cfg.link_url)
        else
            local skip_par = act_cfg.skip_par
            local src_arr = string.split(skip_par, "|")
            local SkipTo = {}
            for k2, v2 in pairs(src_arr) do
                table.insert(SkipTo, tonumber(v2))
            end
            self:JumpTo(SkipTo)
        end

        if bannerE.act_key == "totalRechargeCfg" then

            local bcl =
                AsyncUI.new(ShopControllerLayer, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self.gameObject:SetActive(false)
        end
    end

    end)
end

--
function EventControllerLayer:RefeshiUI()
    local event = self.openEvent[self.NowSelectTagIndex]
    local eventId = nil
    if event then
        eventId = event.id
    end
    local index = self:refreshEvent(eventId)
    if index ~= nil then
        self:MakeSelect(index)
    end
end

local PveControllerLayer = require "ControllerLayer.PveControllerLayer"
local GachaControllerLayer = require "ControllerLayer.GachaControllerLayer"
local QuestControllerLayer = require "ControllerLayer.QuestControllerLayer"
function EventControllerLayer:JumpTo(JumpInfo)
    return AsyncUI.run(function()
    if JumpInfo[1] == 2 then
        --每日行动
        if GBIns:getLv() >= SYSLOCK["dailyAct"] then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self.gameObject:SetActive(false)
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
        --营救行动
        if GBIns:getLv() >= SYSLOCK["tower"] then
            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false), AsyncUI.action(function()
                    self.gameObject:SetActive(false)
                end, true, false))
            pcl:AfterShowTower()
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["tower"])))
        end
    elseif JumpInfo[1] == 4 then
        --虚拟演习
        -- if GBIns:getLv() >= SYSLOCK["NRTA"] then
        if JumpInfo[2] == 1 then
            --pcl:MakeSelectBattleType(2)
            local pcl =
                AsyncUI.new(RealtimePvpController, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false), AsyncUI.action(function()
                    self.gameObject:SetActive(false)
                end, true, false))
        else
            if GBIns:doesPuppetOpen() then
                local pcl =
                    AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                        self.gameObject:SetActive(true)
                        self:RefeshiUI()
                    end, true, false), AsyncUI.action(function()
                        self:onBackHomeBtnClick()
                    end, true, false), AsyncUI.action(function()
                        self.gameObject:SetActive(false)
                    end, true, false))
                pcl:MakeSelectBattleType(2)
            else
                -- PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["NRTA"])))
                local StageConfig = import("Config.StageConfig")
                local stageCfg = StageConfig.instance():getCfgWithId(215)
                PopBox:ShowPopTex(string.format(GetUITransTex(11068), stageCfg.title .. " " .. stageCfg.name))
            end
        end
    elseif JumpInfo[1] == 5 then
        --扭蛋
        local pcl =
            AsyncUI.new(GachaControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self.gameObject:SetActive(false)
            end, true, false))
    elseif JumpInfo[1] == 7 then
        --商城
        --local layer = import("ControllerLayer.NewShopControllerLayer")
        local layer = import("ControllerLayer.ShopControllerLayer")
        local pcl =
            AsyncUI.new(layer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self.gameObject:SetActive(false)
            end, true, false))
        pcl:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 9 then
        --任务
        local pcl =
            AsyncUI.new(QuestControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self.gameObject:SetActive(false)
            end, true, false))
        pcl:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 13 then
        --[[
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

        ]]
        --主线章节选择(普通)
        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self.gameObject:SetActive(false)
            end, true, false))

        pcl:MakeSelectBattleType(1)
        pcl.pveMenu:OnMainClick()
        pcl:ResetJumpBack()
    elseif JumpInfo[1] == 14 then
        --子程式
        local pcl =
            AsyncUI.new(StoneControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self.gameObject:SetActive(false)
            end, true, false))
    elseif JumpInfo[1] == 15 then
        --主线章节选择(困难)

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self.gameObject:SetActive(false)
            end, true, false))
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
        --爬塔商店
        if GBIns:getLv() >= SYSLOCK["tower"] then
            if self.towerController == nil then
                self.towerController =
                    AsyncUI.new(TowerControllerLayer, getRootPos(), AsyncUI.action(function()
                        self.gameObject:SetActive(true)
                        self:RefeshiUI()
                    end, true, false), AsyncUI.action(function()
                        self:onBackHomeBtnClick()
                    end, true, false), nil)
            end

            self.towerController:ShowGift(
                true,
                AsyncUI.action(function()
                    self.gameObject:SetActive(false)
                end, true, false)
            )
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["tower"])))
        end
    elseif JumpInfo[1] == 17 then
        --君临福利

        local cl =
            AsyncUI.new(CashControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), AsyncUI.action(function()
                self.gameObject:SetActive(false)
            end, true, false))
        if JumpInfo[2] == 0 then
            cl:MakeSelect(1)
        else
            cl:MakeSelect(JumpInfo[2])
        end
    elseif JumpInfo[1] == 18 then
        --pve入口

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self.gameObject:SetActive(false)
    elseif JumpInfo[1] == 19 then
        --基地
        local unlockLv = SYSLOCK.base
        local myLv = GBIns:getLv()
        local par = JumpInfo[2]
        local strArr = {"dorm", "bath", "entrust", "guide", "livingroom", "goldshop"}
        if strArr[par] ~= nil then
            if GBIns:getLv() > SYSLOCK[strArr[par]] then
                AsyncUI.deferHide(function() self.gameObject:SetActive(false) end)
                local onBackClick = AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false)
                local onBackHomeClick = AsyncUI.action(function()
                    self:OnBackHome()
                end, true, false)
                if par == 1 then
                    --宿舍
                    local DormControllerLayer = import("ControllerLayer.DormControllerLayer")
                    AsyncUI.new(DormControllerLayer, getRootPos(), onBackClick, onBackHomeClick)
                elseif par == 2 then
                    --浴室
                    self.gameObject:SetActive(true)
                    local BathroomControllerLayer = import("ControllerLayer.BathroomControllerLayer")
                    GBIns:getRoomList(
                        AsyncUI.action(function()

                            AsyncUI.new(BathroomControllerLayer, getRootPos(), onBackClick, onBackHomeClick)
    self.gameObject:SetActive(false)
                        end, true, false),
                        AsyncUI.action(function()
                            self.gameObject:SetActive(false)
                        end, true, false)
                    )
                elseif par == 3 then
                    --委托中心
                    local func = AsyncUI.action(function()

                        local EntrustControllerLayer = import("ControllerLayer.EntrustControllerLayer")
                        AsyncUI.new(EntrustControllerLayer, getRootPos(), onBackClick, onBackHomeClick)
    self.gameObject:SetActive(false)
                    end, true, false)
                    if GBIns.entrustList == nil then
                        self.gameObject:SetActive(true)
                        GBIns:getEntrustData(func, onBackClick)
                    else
                        func()
                    end
                elseif par == 4 then
                    local GuideControllerLayer = import("ControllerLayer.GuideControllerLayer")
                    AsyncUI.new(GuideControllerLayer, getRootPos(), onBackClick, onBackHomeClick)
                elseif par == 5 then
                    local CommandCenter = import("ControllerLayer.NewBase.CommandCenter")
                    AsyncUI.new(CommandCenter, GBIns.id, getRootPos(), onBackClick, onBackHomeClick)
                elseif par == 6 then
                    self.gameObject:SetActive(true)
                end
            else
                PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK[strArr[par]])))
            end
        end
    end

    end)
end

--每日领取类
function EventControllerLayer:OnGetDailyRewardsBtnClick(key)
    GBIns:getDailyRewards(
        key,
        AsyncUI.action(function(_obj)
            PopRewardBox:ShowPopItems(_obj)
            self.dailyItemGetEvent:Refesh(GBIns:getActivity()[key])
            self:CheckNew()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function EventControllerLayer:CheckNew()
    for i = 1, #self.MenuTags do
        local tagItem = self.MenuTags[i]
        tagItem.redPoint:SetActive(false)

        local bannerE = tagItem.bannerE

        --伴随掉落红点
        if bannerE.act_key == "dropShopCfg" then
            tagItem.redPoint:SetActive(ActiveConfig.checkIsHaveDropShopOpenRedPoint())
        end

        --领取类的红点
        if bannerE.act_type == 1 then
            local lastTime = GBIns:getActivity()[bannerE.act_key]
            local sTime = GBIns:GetServerTime()
            local SeverTime = GBIns:getServerDateStamp()
            local timeZoneD = GBIns.timeZoneD

            local startgetTime = 0
            local endgetTime = 0

            local HNow = tonumber(os.date("%H", SeverTime))
            local isin = false
            local timeArr = {6, 12, 12, 18, 18, 24}

            if HNow >= timeArr[1] and HNow < timeArr[2] then
                isin = true
                startgetTime =
                    os.time(
                    {
                        day = os.date("%d", SeverTime),
                        month = os.date("%m", SeverTime),
                        year = os.date("%Y", SeverTime),
                        hour = timeArr[1],
                        minute = 0,
                        second = 0
                    }
                ) - timeZoneD
                endgetTime =
                    os.time(
                    {
                        day = os.date("%d", SeverTime),
                        month = os.date("%m", SeverTime),
                        year = os.date("%Y", SeverTime),
                        hour = timeArr[2],
                        minute = 0,
                        second = 0
                    }
                ) - timeZoneD
            elseif HNow >= timeArr[3] and HNow < timeArr[4] then
                isin = true
                startgetTime =
                    os.time(
                    {
                        day = os.date("%d", SeverTime),
                        month = os.date("%m", SeverTime),
                        year = os.date("%Y", SeverTime),
                        hour = timeArr[3],
                        minute = 0,
                        second = 0
                    }
                ) - timeZoneD
                endgetTime =
                    os.time(
                    {
                        day = os.date("%d", SeverTime),
                        month = os.date("%m", SeverTime),
                        year = os.date("%Y", SeverTime),
                        hour = timeArr[4],
                        minute = 0,
                        second = 0
                    }
                ) - timeZoneD
            elseif HNow >= timeArr[5] and HNow < timeArr[6] then
                isin = true
                startgetTime =
                    os.time(
                    {
                        day = os.date("%d", SeverTime),
                        month = os.date("%m", SeverTime),
                        year = os.date("%Y", SeverTime),
                        hour = timeArr[5],
                        minute = 0,
                        second = 0
                    }
                ) - timeZoneD
                endgetTime =
                    os.time(
                    {
                        day = os.date("%d", SeverTime),
                        month = os.date("%m", SeverTime),
                        year = os.date("%Y", SeverTime),
                        hour = timeArr[6],
                        minute = 0,
                        second = 0
                    }
                ) - timeZoneD
            end

            --未领取
            if isin then
                if lastTime < startgetTime then
                    tagItem.redPoint:SetActive(true)
                end
            end
        end

        --拼图类红点
        if bannerE.act_type == 2 then
            --新兵考核
            local type = nil
            if bannerE.act_key == "xinbingCfg2" then
                type = 102
            end
            local noviceQuests = ActiveConfig:getXinbingQuestCfg(type)

            local huodong = ActiveConfig:getXinbingCfg(type)
            local start_time = huodong.start
            local now_time = GBIns:GetServerTime()
            --活动过去了多少天
            local pass_days = getDaysBetweenDate(start_time, now_time)

            for k, v in pairs(noviceQuests) do
                local regStr = v.begin
                local regTb = CovertStrToTable(regStr)
                if (regTb.k == "reg" and tonumber(regTb.v) and tonumber(regTb.v) <= GBIns.reg_days) or (regTb.k == "days" and tonumber(regTb.v) and tonumber(regTb.v) <= pass_days) then
                    local quest = GBIns:getQuestWithQid(k)
                    if quest and quest.state == 1 then
                        tagItem.redPoint:SetActive(true)
                        break
                    end
                end
            end
        end

        if bannerE.act_type == 8 then
            --新版的行动力补给
            tagItem.redPoint:SetActive(GBIns:CheckPhysicEventRedpoint())
        end

        if bannerE.act_type == 4 then
            --调查任务
            tagItem.redPoint:SetActive(ActiveConfig:isHaveRedPointEventShop() or GBIns:InquiryEventQuestRedpoint())
        end
    end
end

function EventControllerLayer:Show(bool, idx)
    self.gameObject:SetActive(bool)
    if bool then
        self.Cur:RefeshTitle()
        self:MakeSelect(idx)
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

function EventControllerLayer:RefeshSearch()
    self.go_DiaochaCant:SetActive(GBIns.lv < self.GameConfig.event_unlock)
    self.tex_Diaocha_tex.text = string.format(GetUITransTex(10551), tostring(self.GameConfig.event_unlock))

    self.huodongNow = ActiveConfig:getInvestigateCfg()

    self.tex_Diaocha_time.text = ""
    if self.huodongNow ~= nil then
        -- self.tex_Diaocha_desc.text = self.huodongNow.desc;
        -- self.tex_Diaocha_time.text = "{0}~{1}", huodongNow.BeginDateTime.ToString("yyyy.MM.dd-HH:mm"), huodongNow.ExpireDateTime.ToString("yyyy.MM.dd-HH:mm"));
        self.tex_Diaocha_title.text = self.huodongNow.name
    else
        self.tex_Diaocha_tex.text = GetUITransTex(10028)
    end
end

function EventControllerLayer:onDestroy()
end

function EventControllerLayer:onBackBtnClick()
    self:Show(false, 1)
    self:ClearGC()
    destroy(self.gameObject)
    if self.towerController ~= nil then
        destroy(self.towerController.gameObject)
    end
    self:onfinished()
end

function EventControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false, 1)
    self:ClearGC()
    destroy(self.gameObject)
    if self.towerController ~= nil then
        destroy(self.towerController.gameObject)
    end
    self:onAllfinish()
end

function EventControllerLayer:ClearGC()
end

function EventControllerLayer.checkActive(idx)
    if idx == nil then
        return true
    end

    local openEvent2 = ActiveConfig:getAllOpenBanner()
    local bannerE = openEvent2[idx]

    if bannerE == nil then
        return false
    end
    if not ActiveConfig:checkIsActCfgOpen(bannerE) then
        PopBox:ShowPopID(20070)
        return false
    end

    return true
end

function EventControllerLayer:onBossClick(bannerE)
    if GBIns:getLv() < SYSLOCK.boss then
        return
    end

    local idx = 1
    if bannerE then
        local idx = self:getEventIndexByEventId(bannerE.id)
    end

    GBIns:getInfo(
        AsyncUI.action(function(data)
            local info = data


            --删除一个返回键
            DD:DelOneBackBtn()

            local bcl =
                AsyncUI.new(BossBattleControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:Show(true, idx)
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false), info)
    self:Show(false, idx)
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end


AsyncUI.install(EventControllerLayer, "ControllerLayer.EventControllerLayer", 5, true)
return EventControllerLayer

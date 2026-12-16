local AsyncUI = require("Utils.AsyncUI")
local RealtimePvpController = {}

RealtimePvpController.__index = RealtimePvpController

local LuaResManager = require("Utils.LuaResManager")

local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local UnitDic = require "Config.UnitConfig"
local CurControllerLayer = import("ControllerLayer.CurControllerLayer")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local PortraitConfig = require "Config.PortraitConfig"

local RealtimePvpRankList = import(".RealtimePvp.RealtimePvpRankList")
--local PraticePvpRecord = import(".PraticePvp.PraticePvpRecord")
local RealtimePvpRewardList = import(".RealtimePvp.RealtimePvpRewardList")
local PvpPlayerItem = import(".RealtimePvp.PvpPlayerItem")
local RecordItem = import(".RealtimePvp.RecordItem")
local PvpCreateRoomBox = import(".RealtimePvp.PvpCreateRoomBox")
--local PvpWaitRoom = import(".RealtimePvp.PvpWaitRoom")

local ItemDic = require "Config.ItemDic"
local GameConfig = import("Config.data.GameConfig")

local PveHeroItem2 = import(".Pve.PveHeroItem2")
local ActiveConfig = import("Config.ActiveConfig")

local PVPRankConfig = import("Config.data.PVPRank")
local EventDispatcher = require("Common.EventDispatcher")

function RealtimePvpController:New(parentTransform, onfinished, onAllfinish, beforeInit, isFromWait, onloadcomplete)
    local self = {}
    setmetatable(self, RealtimePvpController)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.beforeInit = beforeInit
    self.isFromWait = isFromWait
    self._uiClass = RealtimePvpController
    return AsyncUI.begin(self, "ControllerLayer.RealtimePvpController", AsyncUI.pack(parentTransform, onfinished, onAllfinish, beforeInit, isFromWait), onloadcomplete)
end

function RealtimePvpController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Pvp/RealtimePvpController"
    }, oncomplete)
end

function RealtimePvpController:afterpreload(parentTransform, onfinished, onAllfinish, beforeInit, isFromWait)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    self.beforeInit = beforeInit
    self.isFromWait = isFromWait

    --[[GBIns:pullPvpRank(
        function()
            self:Init()
        end,
        function()
            logError("拉取排行榜失败")
            self.onfinished()
        end
    )
    --]]
    BattleSceneFrom = nil
    self:Init()

    return self

end

function RealtimePvpController:Init()
    return AsyncUI.run(function()
    if self.beforeInit ~= nil then
        self.beforeInit()
    end

    LuaResManager:loadRes(
        "Pvp",
        "RealtimePvpController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(self.parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    --Info
    self.info_name = self.transform:Find("Info/Head/Name"):GetComponent("Text")
    self.info_mylv = self.transform:Find("Info/Head/lv"):GetComponent("Text")
    self.info_title = self.transform:Find("Info/Title"):GetComponent("Text")

    self.info_lv = self.transform:Find("Info/Lv/lv"):GetComponent("Text")
     --玩家段位
    self.info_rank = self.transform:Find("Info/Rank/score"):GetComponent("Text")
     --玩家排名
    self.info_score = self.transform:Find("Info/Score/lv"):GetComponent("Text")
     --玩家积分

    self.HandblankIcon = self.transform:Find("Info/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Info/Head/handicon"):GetComponent("Image")
    self.HandLv = self.transform:Find("Info/Head/lv"):GetComponent("Text")

    self.go_score = self.transform:Find("Info/Score").gameObject
    self.go_star = {}
    self.go_stars = self.transform:Find("Info/Stars").gameObject
    self.go_stars:SetActive(false)
    for i = 0, 4 do
        local img = self.transform:Find("Info/Stars/star (" .. i .. ")"):GetComponent("Image")
        table.insert(self.go_star, img)
    end

    --Tag页
    --[[local trTag = self.transform:Find("menu/btns/Mask/List")
    local infoTags1 = MenuTagItem:SetItem(trTag:Find("TypeItems1").gameObject)
    local infoTags2 = MenuTagItem:SetItem(trTag:Find("TypeItems2").gameObject)
    local infoTags3 = MenuTagItem:SetItem(trTag:Find("TypeItems3").gameObject)
    local infoTags4 = MenuTagItem:SetItem(trTag:Find("TypeItems4").gameObject)
    infoTags1.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeSelect(1)
        end
    )
    infoTags2.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeSelect(2)
        end
    )
    infoTags3.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeSelect(3)
        end
    )
    infoTags4.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeSelect(4)
        end
    )
    --]]
    --[[self.MenuTags = {}
    table.insert(self.MenuTags, infoTags1)
    table.insert(self.MenuTags, infoTags2)
    table.insert(self.MenuTags, infoTags3)
    table.insert(self.MenuTags, infoTags4)
    self.NowSelectTagIndex = 0
    -]]
    --战斗
    self.go_battle = self.transform:Find("Battle").gameObject

    --匹配中
    self.tr_matchUI = self.transform:Find("PvpSearch")
    self.txt_matching = self.tr_matchUI:Find("t"):GetComponent("Text")
    self.BtnCancelMatch = self.tr_matchUI:Find("cancelBtn"):GetComponent("JButton")
    self.BtnCancelMatch:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnClickCancelMatch()
        end, true, false)
    )
    self.Matching = false
    self.line = self.transform:Find("PvpSearch/linebg/line"):GetComponent("RectTransform")

    --编队
    self.teamBtn = self.transform:Find("Battle/teamBtn"):GetComponent("JButton")
    self.teamBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnTeamClick()
        end, true, false)
    )
    --编队
    self.heros = {}
    for i = 0, 3 do
        table.insert(self.heros, self.transform:Find("Battle/teams/h" .. i))
    end

    --[[self.btn_march1 = self.transform:Find("Battle/StartBtn1"):GetComponent("JButton")
    self.goCant1 = self.btn_march1.transform:Find("cant").gameObject
    self.cantText1 = self.goCant1.transform:Find("t"):GetComponent("Text")
    self.btn_march1:SetOnClickLuaCallback(
        function()
            local canMatch = self:checkMatchPeriod()
            if canMatch then
                self.type=2;
                self:OnMarchClick()
            else
                PopBox:ShowPopID(20194)
            end
        end
    )
    --]]
    --self.openTimes = self.transform:Find("Battle/L/tt4"):GetComponent("Text");
    --self.openTimes.text="";

    local inMatchPeriod, nextOpenIndex = self:checkMatchPeriod()
    local pvpMatchPeriods = ActiveConfig:getPvpMatchPeriods()

    local zoneDif = math.floor(GBIns.timeZoneD / 3600)
    for i, v in ipairs(pvpMatchPeriods) do
        --self.openTimes.text=self.openTimes.text..(v.startHour - zoneDif) .. ":" .. v.startMinute .. " - " .. (v.endHour - zoneDif) ..":" .. v.endMinute.."\n";
    end

    --[[ self.goCant1:SetActive(not inMatchPeriod)
    if not inMatchPeriod then
        local nextPeriod = pvpMatchPeriods[nextOpenIndex]
        self.cantText1.text = (nextPeriod.startHour - zoneDif) .. ":" .. nextPeriod.startMinute .. " - " .. (nextPeriod.endHour - zoneDif) ..":" .. nextPeriod.endMinute
    end

    ]]
    self.btn_march2 = self.transform:Find("Battle/StartBtn2"):GetComponent("JButton")
    self.btn_march2:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.type = 1
            self:OnMarchClick()
        end, true, false)
    )
    self.goCant2 = self.btn_march2.transform:Find("cant").gameObject
    self.cantText2 = self.goCant2.transform:Find("t"):GetComponent("Text")

    self.Duanwei = self.transform:Find("Info/Duanwei"):GetComponent("Image")

    --记录
    -- self.go_record = self.transform:Find("Record").gameObject
    --[[
    self.PvpRecord =
        PraticePvpRecord:New(
        self.go_record.transform,
        function(enemy)
            self:OnRevengeClick(enemy)
        end
    )
    ]]
    --排名
    --[[self.go_rank = self.transform:Find("Rank").gameObject
    self.RankList = RealtimePvpRankList:New(self.go_rank.transform)
    self.RankList:SetItems();
    --]]
    --奖励
    --[[self.go_reward = self.transform:Find("Reward").gameObject
    self.RewardList = RealtimePvpRewardList:New(self.go_reward.transform)
    self.RewardList:SetItems();
     --]]
    --返回
    local backBtn =
        self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    self.go_backhomeBtn = self.transform:Find("title/backHome").gameObject
    self.go_backhomeBtn:SetActive(false)
    local backHomeBtn =
        self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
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

    self.playeritems = {}
    self.showlist_player = {}
    self.tr_Battle = self.transform:Find("Battle")
    self.panel_hero = self.tr_Battle:Find("Panel_Hero")
    --    self.tt_myRoomId = self.tr_Battle:Find("create/myId"):GetComponent("Text")
    self.playeritem = self.tr_Battle:Find("create/PlayerList/Mask/List/PlayerItem").gameObject
    self.playeritem:SetActive(false)
    self.SCView = self.tr_Battle:Find("create/PlayerList"):GetComponent("SuperScrollViewController")
    self.go_create = self.tr_Battle:Find("create").gameObject
    self.createRoomBtn =
        self.tr_Battle:Find("create/createRoomBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCreateRoomClick()
        end, true, false)
    )
    self.refeshBtn_com = self.tr_Battle:Find("create/refeshBtn"):GetComponent("JButton")
    self.refeshBtn =
        self.tr_Battle:Find("create/refeshBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRefreshClick()
        end, true, false)
    )
    self.refeshBtnText = self.tr_Battle:Find("create/refeshBtn/t"):GetComponent("Text")
    self.go_create:SetActive(true)

    self.searchInput = self.tr_Battle:Find("create/search/searchInput"):GetComponent("InputField")
    self.searchBtn =
        self.tr_Battle:Find("create/search/searchBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onSeaserchClick()
        end, true, false)
    )
    self.tr_Record = self.transform:Find("Record")
    self.go_Record = self.transform:Find("Record").gameObject
    self.go_Record:SetActive(false)
    self.obRecordBtn =
        self.tr_Battle:Find("obRecordBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showRecord(true)
        end, true, false)
    )
    self.recorditems = {}
    self.showlist_record = {}
    self.SCView_Record = self.tr_Record:Find("Scroll"):GetComponent("SuperScrollViewController")
    self.recorditem = self.tr_Record:Find("recordItem").gameObject
    self.recorditem:SetActive(false)

    --[[self.createRoomBtn = self.tr_Battle:Find("Wait/exitRoomBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onExitRoomClick()
        end
    )--]]
    -- self.waitt = self.tr_Battle:Find("Wait/waitt"):GetComponent("Text")
    --self.room_name = self.tr_Battle:Find("Wait/roomName"):GetComponent("Text")
    --self.go_waitroom = self.tr_Battle:Find("Wait").gameObject

    --self.go_waitroom:SetActive(false)
    self:Show(true)
    local phero = GBIns.panel_hero
    self:LoadHeroFg(phero)

    EventDispatcher.instance():dispatchEvent("OnRealPVPUIShow")

    self.onCreateRoom_handler = EventDispatcher.instance():addEvent("ShowCreate", handler(self, self.ShowCreate))
    self.onBack_handler = EventDispatcher.instance():addEvent("onBackPvp", handler(self, self.onBackBtnClick))

    if self.isFromWait ~= nil then
        self.go_create:SetActive(false)
    else
        self.go_create:SetActive(false)
        if GBIns.myroomid ~= nil then
            WaitRoom:Show(true)
            WaitRoom:isShowContent()

            self.go_create:SetActive(false)
        else
            self.go_create:SetActive(true)
            WaitRoom:Show(false)
            self:refreshScroll()
            self:GetPlayerList()
        end
    end

    end)
end

function RealtimePvpController:ContiRefeshRecordList()
    self.SCView_Record:ContinueScroll(#self.showlist_record)
end

function RealtimePvpController:GetRecordList()
    self.showlist_record = {}
    GBIns:getPvpRecordList(
        1,
        AsyncUI.action(function(data)
            self.showlist_record = data
            self:ContiRefeshRecordList()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function RealtimePvpController:refreshRecordScroll()
    self.SCView_Record:NewScroll(
        self.recorditem,
        #self.showlist_record,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefreshRecordItem(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

function RealtimePvpController:OnRefreshRecordItem(_transform, ID)
    for k, v in pairs(self.recorditems) do
        if v.transform == _transform then
            v:refreshMe(self.showlist_record[ID])
            return
        end
    end

    local qi = RecordItem:SetItem(_transform, self.showlist_record[ID])
    table.insert(self.recorditems, qi)
end

function RealtimePvpController:showRecord(b)
    self.go_Record:SetActive(b)
    if b then
        self.go_battle:SetActive(false)
        if GBIns.myroomid ~= nil then
            WaitRoom:Show(false)
        end
        self:refreshRecordScroll()
        self:GetRecordList()
    else
        self.go_battle:SetActive(true)
        if GBIns.myroomid ~= nil then
            WaitRoom:Show(true)

            self.go_create:SetActive(false)
        else
            WaitRoom:Show(false)
            self.go_create:SetActive(true)
        end
    end
end

function RealtimePvpController:onRefreshClick()
    self:refreshScroll()
    self:GetPlayerList()
    --self:ContiRefeshList()
    self.refeshBtn_com.enabled = false
    self.nextCanRefreshTime = GBIns:GetServerTime() + 5
end
function RealtimePvpController:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end
    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid
    local hero = GBIns:getHeroWithHeroId(sid)
    local fgName = self.NowFg
    if hero ~= nil and hero.skin > 0 then
        fgName = fgName .. "_" .. hero.skin
    end
    --加载spine
    resMgr:LoadFgHeroSelectAysn(
        fgName,
        AsyncUI.action(function(go)
            self.Spine = go
            self.Spine:SetActive(true)
            self.Spine.transform:SetParent(self.panel_hero)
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

--卸载spine
function RealtimePvpController:UnLoadHeroFg()
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine)
    end

    self.Spine = nil
end

function RealtimePvpController:onSeaserchClick()
    if self:isHavepeople() then
        local content = string.trim(self.searchInput.text)

        --self.showlist_player = {}
        if string.IsNullOrEmpty(content) then
            PopBox:ShowPopID(30001)
            return
        end
        GBIns:searchRoom(
            content,
            AsyncUI.action(function(data)
                --[[ for k,v in pairs(data) do
                    table.insert(self.showlist_player,v)
                end
                self:refreshScroll()
                self:ContiRefeshList()
                --]]
                GBIns:invitePvp(
                    content,
                    AsyncUI.action(function(data)
                        RealPvpBox:Show(true, 3, nil, data, content)
                    end, true, false),
                    AsyncUI.action(function()
                    end, true, false)
                )
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )
    else
        PopBox:ShowPopID(20242)
    end
end

function RealtimePvpController:isHavepeople()
    local teams = GBIns:GetTeam(8)
    local ishave = false
    for k, v in pairs(teams) do
        if v ~= (-1) then
            return true
        end
    end
    return false
end

function RealtimePvpController:onCreateRoomClick()
    return AsyncUI.run(function()
    if self:isHavepeople() then
        AsyncUI.new(PvpCreateRoomBox, self.transform, self.tr_Battle, AsyncUI.action(function(a)
                self:CreateWait(a)
            end, true, false))
    else
        PopBox:ShowPopID(20242)
    end

    end)
end

function RealtimePvpController:onExitRoomClick()
    self:ShowCreate()
end
function RealtimePvpController:refreshScroll()
    self.SCView:NewScroll(
        self.playeritem,
        #self.showlist_player,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefreshPlayerItem(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

function RealtimePvpController:ContiRefeshList()
    self.SCView:ContinueScroll(#self.showlist_player)
end

function RealtimePvpController:GetPlayerList()
    self.showlist_player = {}
    self.roomindex = 0
    GBIns:searchRoom(
        nil,
        AsyncUI.action(function(data)
            if data ~= nil then
                --[[for k,v in pairs(data) do
                  table.insert(self.showlist_player,v)
              end
              --]]
                self.showlist_player = data
                self.roomindex = #self.showlist_player
            end
            self:ContiRefeshList()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
    --self.showlist_player={10,11,12,13,14}
end

function RealtimePvpController:OnRefreshPlayerItem(_transform, ID)

    for k, v in pairs(self.playeritems) do
        if v.transform == _transform then
            v:refreshMe(self.showlist_player[ID],ID)
            return
        end
    end

    local qi = PvpPlayerItem:SetItem(_transform, self.showlist_player[ID]
    )
    qi:refreshMe(self.showlist_player[ID],ID)
    table.insert(self.playeritems, qi)
end

function RealtimePvpController:OnRefreshPlayerIndex()


end

function RealtimePvpController:CreateWait(state)
    GBIns:createRoom(
        state,
        1,
        AsyncUI.action(function(data)
            self:ShowWait(data, state)
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function RealtimePvpController:ShowWait(data, state)
    -- self.go_waitroom:SetActive(true)
    --local waitRoom = PvpWaitRoom:New(function ()
    --  self:ShowCreate()
    --end)
    self.go_create:SetActive(false)
    --self.tt_myRoomId.text = data.id
    WaitRoom:getData(data, state)
    WaitRoom:Show(true)

    WaitRoom:isShowContent()
    --[[if self.tw_waitt~= nil then
        self.tw_waitt:Kill()
    end
    self.waitt.text = GetUITransTex(10373)
    self.tw_waitt = self.waitt:DOText(GetUITransTex(10373) .. "...", 1.8):SetLoops(-1)
    self.room_name.text = "myRoom"
    --]]
end

function RealtimePvpController:ShowCreate()
    --self.go_waitroom:SetActive(false)
    self.go_create:SetActive(true)
end

function RealtimePvpController:checkMatchPeriod()
    return ActiveConfig:checkIsRealPvpOpen()
end

--显示系统规则
function RealtimePvpController:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg2({"PVP1", "PVP2", "PVP3", "PVP4", "PVP5", "PVP6", "PVP7", "PVP8", "PVP9", "PVP10"}, nil)
end

function RealtimePvpController:OnMaketeamClick()
    return AsyncUI.run(function()

    local tl =
        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
            --self.PvpReady:RefeshMyTeam()
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), false, false, false, false, true)
    self:Show(false)

    end)
end

function RealtimePvpController:RefeshInfo()
    --Info
    self.info_name.text = GBIns.nickname
    self.info_mylv = "Lv." .. GBIns.lv

    --获取当前称号
    local hid = GBIns.title
    if hid == 0 then
        self.info_title.text = GetUITransTex(10086)
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.info_title.text = questJo.name
    end

    --获取当前头像框
    self.HandBlankID = GBIns.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    self.HandID = GBIns.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandLv.text = "Lv." .. GBIns.lv

    if GBIns.myPvpRank == nil or GBIns.myPvpRank == 0 then
        self.info_rank.text = ""
    else
        self.info_rank.text = GBIns.myPvpRank
    end

    local info = GBIns.pvp
    if info == nil then
        --段位
        self.info_lv.text = ""
        self.go_score:SetActive(false)
        self.go_stars:SetActive(false)
        for i = 1, #self.go_star do
            self.go_star[i].sprite = DD.SkillAtlas["pvpstar1"]
        end
        self.Duanwei.sprite = DD.SkillAtlas["pvprank_04"]
        self.Duanwei:SetNativeSize()
    else
        for k, v in pairs(PVPRankConfig) do
            if v.id == info.rank then
                self.info_lv.text = v.name
            end
        end

        --霸主段位
        if info.rank == 1 then
            self.go_stars:SetActive(false)
            self.go_score:SetActive(true)
            self.info_score.text = info.bscore
        else
            self.go_score:SetActive(false)
            self.go_stars:SetActive(false)
            for i = 1, #self.go_star do
                self.go_star[i].sprite = DD.SkillAtlas["pvpstar1"]
            end
            for i = 1, info.rstar do
                self.go_star[i].sprite = DD.SkillAtlas["pvpstar2"]
            end
        end

        if GBIns.myPvpRank == nil or GBIns.myPvpRank == 0 then
            self.Duanwei.sprite = DD.SkillAtlas["pvprank_04"]
            self.Duanwei:SetNativeSize()
        else
            --段位图标
            --前10名
            local idx = GBIns.myPvpRank
            if idx > 0 and idx <= 1 then
                self.Duanwei.sprite = DD.SkillAtlas["pvptop_1"]
            elseif idx <= 5 then
                self.Duanwei.sprite = DD.SkillAtlas["pvptop_5"]
            elseif idx <= 10 then
                self.Duanwei.sprite = DD.SkillAtlas["pvptop_10"]
            else
                --10名以后的段位
                local rankid = info.rank
                self.Duanwei.sprite = DD.SkillAtlas["pvprank_0" .. rankid]
            end
            self.Duanwei:SetNativeSize()
        end
    end
end

function RealtimePvpController:Show(bool, doUpdate)
    self.gameObject:SetActive(bool)
    if bool then
        self:ShowMatch(false)
        self:RefeshTitle()
        self:RefeshInfo()
        self:RefeshTeamInfo()
        if self.isFromWait then
            self.go_create:SetActive(false)
        else
            self.go_create:SetActive(true)
        end

        if WaitRoom:isShow() then
            self.go_create:SetActive(true)
        else
            self.go_create:SetActive(false)
        end

    --self.go_waitroom:SetActive(false)
    --[[if not doUpdate then
            self:MakeSelect(1)
        end
        --]]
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

function RealtimePvpController:ShowSearch()
    if not self.Matching then
        self.Matching = true
        self:ShowMatch(true)
    end
end

function RealtimePvpController:ShowMatch(b)
    self.tr_matchUI.gameObject:SetActive(b)
    if self.tw_matchTxt ~= nil then
        self.tw_matchTxt:Kill()
    end
    if self.tw_matchLine ~= nil then
        self.tw_matchLine:Kill()
    end
    if b then
        self.txt_matching.text = GetUITransTex(10373)
        self.tw_matchTxt = self.txt_matching:DOText(GetUITransTex(10373) .. "...", 1.8):SetLoops(-1)

        self.line.sizeDelta = Vector2(862, 183)
        self.tw_matchLine =
            self.line:DOSizeDelta(Vector2(159, 183), 80):SetEase(Ease.Linear):OnComplete(
            AsyncUI.action(function()
                PopBox:ShowPopID(20072)
                self:ShowMatch(false)
            end, true, false)
        )
    else
        self.Matching = false
    end
end

--[[function RealtimePvpController:OnMarchClick()
    local teamId = GBIns.cur_team
    GBIns:PVPMatch(
        teamId,
        self.type,
        function()
            self:ShowSearch()
        end,
        function()
            print("开始匹配错误")
        end
    )
end
--]]
--[[function RealtimePvpController:OnClickCancelMatch()
    GBIns:PVPMatchCancel(
        function()
            self:ShowMatch(false)
        end,
        function()
            print("取消匹配错误")
        end
    )
end
--]]
function RealtimePvpController:RefeshTeamInfo()
    --队伍
    --local team = GBIns.cur_team
    --self.tex_teamName.text = GBIns.teamnames[team]

    --队伍
    local team = GBIns:GetTeam(8)
    for i = 1, 4 do
        local unitjo = UnitDic.instance():getCfgWithId(team[i])
        local hero = GBIns:getHeroById(team[i])
        local lv = 0
        if hero ~= nil then
            lv = hero.lv
        end
        PveHeroItem2:SetItem(self.heros[i], unitjo, lv)
    end
end

function RealtimePvpController:CheckPvpOpen()
    self.btn_tex.text = GetUITransTex(10372)
end

function RealtimePvpController:OnTeamClick()
    return AsyncUI.run(function()


    local tl =
        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
            --self.PvpReady:RefeshMyTeam()
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), false, false, false, false, true)
    self:Show(false)
    WaitRoom:Show(false)

    end)
end

function RealtimePvpController:onBackBtnClick()
    if self.go_Record.activeSelf then
        self:showRecord(false)
    else
        self:Show(false)
        if self.tw_matchTxt ~= nil then
            self.tw_matchTxt:Kill()
        end
        if self.tw_matchLine ~= nil then
            self.tw_matchLine:Kill()
        end
        --[[if self.tw_waitt~= nil then
            self.tw_waitt:Kill()
        end
        --]]
        WaitRoom:FromBackClick()
        destroy(self.gameObject)
        if self.isFromWait then
            --self:onBackBtnClick()
            self.onfinished()
        else
            self:onfinished()
        end
    end
end

function RealtimePvpController:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    if self.tw_matchTxt ~= nil then
        self.tw_matchTxt:Kill()
    end
    if self.tw_matchLine ~= nil then
        self.tw_matchLine:Kill()
    end
    --[[if self.tw_waitt~= nil then
        self.tw_waitt:Kill()
    end
    --]]
    WaitRoom:FromBackClick()
    destroy(self.gameObject)

    if self.isFromWait then
    else
        self:onAllfinish()
    end
end

--[[
function RealtimePvpController:MakeSelect(index)
    if self.NowSelectTagIndex == index then
        return
    end

    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self.Cur:RefeshTitle()

    self.go_battle:SetActive(false)
    elf.go_record:SetActive(false)
    self.go_rank:SetActive(false)
    self.go_reward:SetActive(false)

    if index == 1 then
        self.go_battle:SetActive(true)
    elseif index == 2 then
        
        if not self.recordInited then
            --历史记录
            GBIns:getAsyncPVPRecord(
                function(data)
                    self.recordInited = true
                    self.PvpRecord:SetItems(data)
                    self.go_record:SetActive(true)
                end,
                function()
                    logError("获取录像失败")
                end
            )
        else
            self.go_record:SetActive(true)
        end
        
    elseif index == 3 then
        if not self.rankInited then
         
        
            GBIns:getAsyncPVPRank(
                1,
                function(data)
                    self.rankInited = true
                    self.RankList:SetItems(data)
                    self.go_rank:SetActive(true)
                end,
                function()
                    logError("获取排行失败")
                end
            )
            

        else
            self.go_rank:SetActive(true)
        end
        self.go_rank:SetActive(true)
    elseif index == 4 then
        self.go_reward:SetActive(true)
    end

    self.NowSelectTagIndex = index
end
]]
--刷新标题栏
function RealtimePvpController:RefeshTitle()
    -- self.title:refreshTitle()
end

function RealtimePvpController:onUpdate()
    if self.nextCanRefreshTime ~= nil then
        local now = GBIns:GetServerTime()
        local left = self.nextCanRefreshTime - now

        if left < 0 then
            --self.refreshBtnText.color = Color(255,255,255,255)
            self.refeshBtn_com.enabled = true
            self.refeshBtnText.text = "刷新"
        else
            --self.refeshBtnText.color = Color(255,255,255,128)
            self.refeshBtnText.text = left
        end
    end
end

function RealtimePvpController:onDestroy()
    if self.tw_matchTxt ~= nil then
        self.tw_matchTxt:Kill()
    end
    if self.tw_matchLine ~= nil then
        self.tw_matchLine:Kill()
    end
    if self.tw_waitt ~= nil then
        self.tw_waitt:Kill()
    end
    EventDispatcher.instance():removeEvent(self.onBack_handler.ename, self.onBack_handler.el)
    EventDispatcher.instance():removeEvent(self.onCreateRoom_handler.ename, self.onCreateRoom_handler.el)
    self.onCreateRoom_handler = nil
    self.onBack_handler = nil
end


AsyncUI.install(RealtimePvpController, "ControllerLayer.RealtimePvpController", 6, true)
return RealtimePvpController

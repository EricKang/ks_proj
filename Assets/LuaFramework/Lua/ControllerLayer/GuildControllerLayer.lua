local AsyncUI = require("Utils.AsyncUI")
local GuildControllerLayer = {}

local LuaResManager = require("Utils.LuaResManager")
local GuildRankPage = import(".Guild.GuildRankPage")
local GuildSearchPage = import(".Guild.GuildSearchPage")
local GuildMissionPage = import(".Guild.GuildMissionPage")
local GuildMemberPage = import(".Guild.GuildMemberPage")
local MemberSearchPage = import(".Guild.MemberSearchPage")
local GuildCreateBox = import(".Guild.GuildCreateBox")
local LevelInfoPanel = import(".Guild.LevelInfoPanel")
local GuildShopPage = import(".Guild.GuildShopPage")
local GuildLogPanel = import(".Guild.GuildLogPanel")
local EventDispatcher = import("Common.EventDispatcher")
local GuildUpdateIconBox = import(".Guild.GuildUpdateIconBox")
local QuestConfig = import("Config.QuestConfig")
local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")

GuildControllerLayer.__index = GuildControllerLayer

function GuildControllerLayer:New(parent, onBack, onHomeBack, afterRequest, onloadcomplete)
    local self = {}
    setmetatable(self, GuildControllerLayer)
    self.parent = parent
    self.onBack = onBack
    self.onHomeBack = onHomeBack
    self.afterRequest = afterRequest
    self._uiClass = GuildControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.GuildControllerLayer", AsyncUI.pack(parent, onBack, onHomeBack, afterRequest), onloadcomplete)
end

function GuildControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/guild/GuildController"
    }, oncomplete)
end

function GuildControllerLayer:afterpreload(parent, onBack, onHomeBack, afterRequest)



    self.onBack = onBack
    self.onHomeBack = onHomeBack
    self.parent = parent

    GBIns:getGuildInfo(
        AsyncUI.action(function()
            if afterRequest ~= nil then
                afterRequest()
            end

            self:Init()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )

    return self

end

function GuildControllerLayer:Init()
    return AsyncUI.run(function()
    LuaResManager:loadRes(
        "guild",
        "GuildController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(self.parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))

            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    self.bg = self.transform:Find("bg").gameObject

    self.event_handlers = {}
    table.insert(self.event_handlers, EventDispatcher.instance():addEvent("refreshGuildUI", handler(self, self.onRefreshMsg)))
    table.insert(self.event_handlers, EventDispatcher.instance():addEvent("newGuildMsg", handler(self, self.checkRedPoint)))

    local title = self.transform:Find("title")
    title:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackClick))
    title:Find("backHome"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onHomeBackClick))
    title:Find("RuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onRuleClick))

    self.mark = self.transform:Find("mark").gameObject

    self.homePage = self.transform:Find("homePage").gameObject

    self.showUIBtn = self.transform:Find("btnShowUI").gameObject
    self.showUIBtn:SetActive(false)
    self.showUIBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showUI(true)
        end, true, false)
    )

    self.guildSearchPage = GuildSearchPage:New(self.transform:Find("guildSearchPage"), self)
    self.rankPage = GuildRankPage:New(self.transform:Find("guildRankPage"), self)
    self.missionPage = GuildMissionPage:New(self.transform:Find("missionPage"), self)
    self.memberPage = GuildMemberPage:New(self.transform:Find("MemberPage"), self)
    -- self.memberSearchPage = MemberSearchPage:New(self.transform:Find("memberSearchPage"), self)
    self.shopPage = GuildShopPage:New(self.transform:Find("shopPage"), self)

    self.pages = {self.homePage, self.guildSearchPage, self.rankPage, self.missionPage, self.memberPage, self.shopPage}
    self.pageStack = {}

    self.inGuildGo = self.homePage.transform:Find("haveGuild").gameObject
    self.noGuildGo = self.homePage.transform:Find("noGuild").gameObject
    local btnMission = self.inGuildGo.transform:Find("btnMission"):GetComponent("JButton")
    btnMission:SetOnClickLuaCallback(handler(self, self.openMissionPage))
    self.missionNew = btnMission.transform:Find("new").gameObject

    local btnRank = self.inGuildGo.transform:Find("btnRank"):GetComponent("JButton")
    btnRank:SetOnClickLuaCallback(handler(self, self.openRankPage))

    local btnMember = self.inGuildGo.transform:Find("btnMember"):GetComponent("JButton")
    btnMember:SetOnClickLuaCallback(handler(self, self.openMemberPage))
    self.memberNew = btnMember.transform:Find("new").gameObject

    local btnSearch = self.noGuildGo.transform:Find("btnInvitedInfo"):GetComponent("JButton")
    btnSearch:SetOnClickLuaCallback(handler(self, self.checkInvitedInfo))
    self.invitationNew = btnSearch.transform:Find("new").gameObject

    local btnCreate = self.noGuildGo.transform:Find("btnCreate"):GetComponent("JButton")
    btnCreate:SetOnClickLuaCallback(handler(self, self.openCreatePage))

    local btnRankNo = self.noGuildGo.transform:Find("btnRank"):GetComponent("JButton")
    btnRankNo:SetOnClickLuaCallback(handler(self, self.openRankPage))

    local btnShop = self.inGuildGo.transform:Find("btnShop"):GetComponent("JButton")
    btnShop:SetOnClickLuaCallback(handler(self, self.openShopPage))

    local btnLog = self.inGuildGo.transform:Find("btnLog"):GetComponent("JButton")
    btnLog:SetOnClickLuaCallback(handler(self, self.openLog))

    local btnHideUI = self.inGuildGo.transform:Find("btnHideUI"):GetComponent("JButton")
    btnHideUI:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showUI(false)
        end, true, false)
    )

    self.exitBtn = self.inGuildGo.transform:Find("exitBtn"):GetComponent("JButton")
    self.exitBtn:SetOnClickLuaCallback(handler(self, self.onExitClick))

    self.flagBtn = self.inGuildGo.transform:Find("flag"):GetComponent("JButton")
    self.flagImg = self.flagBtn.transform:Find("img"):GetComponent("Image")
    self.guildName = self.inGuildGo.transform:Find("name/t"):GetComponent("Text")
    self.flagBtn:SetOnClickLuaCallback(handler(self, self.editFlag))

    self.logPanel = GuildLogPanel:New(self.homePage.transform:Find("logInfo"))
    self.logPanel.gameObject:SetActive(false)

    self.lvInfoPanel = LevelInfoPanel:New(self.homePage.transform:Find("levelInfo"))
    self.lvInfoPanel.gameObject:SetActive(false)

    local levelTr = self.inGuildGo.transform:Find("level")
    self.lvTxt = levelTr:Find("t"):GetComponent("Text")
    local infoBtn = levelTr:GetComponent("JButton")
    infoBtn:SetOnClickLuaCallback(handler(self, self.onLevelInfoClick))

    local introTr = self.inGuildGo.transform:Find("intro")
    self.introTxt = introTr:Find("t"):GetComponent("Text")
    self.introBtn = introTr:Find("btn").gameObject
    self.introBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showIntroPanel(true)
        end, true, false)
    )

    local introPanelTr = self.homePage.transform:Find("IntroPanel")
    self.introPanel = introPanelTr.gameObject
    self.introInput = introPanelTr:Find("introInput"):GetComponent("InputField")
    introPanelTr:Find("bot/confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.submitIntro))
    introPanelTr:Find("bot/cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showIntroPanel(false)
        end, true, false)
    )
    introPanelTr:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showIntroPanel(false)
        end, true, false)
    )
    self.introPanel:SetActive(false)

    -- 1:homePage, 2:guildSearchPage 3:guildRank 4:mission  5.member  6.memberSearch
    self:openPage(1)

    end)
end

function GuildControllerLayer:showUI(b)
    self.homePage:SetActive(b)
    self.showUIBtn:SetActive(not b)
end

function GuildControllerLayer:checkRedPoint()
    self.missionNew:SetActive(false)
    self.invitationNew:SetActive(false)
    self.memberNew:SetActive(false)

    if GBIns:inGuild() then
        self.memberNew:SetActive(GBIns.guildRed)
        if GBIns:canGuildSign() or GBIns:canGuildDailyBoxGet() or GBIns:canGuildPersonalBoxGet() then
            self.missionNew:SetActive(true)
            return
        end

        local list = GBIns:getQuestListByType(16)
        for k, v in pairs(list) do
            local qCfg = QuestConfig.instance():getCfgWithId(v.qid)
            if v.state == 1 and v.num >= qCfg.goal_val then
                self.missionNew:SetActive(true)
                return
            end
        end

        local list2 = GBIns:getQuestListByType(17)
        for k, v in pairs(list2) do
            local qCfg = QuestConfig.instance():getCfgWithId(v.qid)
            if v.state == 1 and v.num >= qCfg.goal_val then
                self.missionNew:SetActive(true)
                return
            end
        end
    else
        self.invitationNew:SetActive(GBIns.guildRed)
    end
end

function GuildControllerLayer:onRefreshMsg(msg)
    if msg.isChange == true then
        self:openPage(1)
    else
        self:refreshMe()
    end
end

function GuildControllerLayer:openLog()
    self.logPanel:openMe()
end

function GuildControllerLayer:onBackClick()
    local pageIndex = table.remove(self.pageStack)
    DD:DelOneBackBtn()
    if pageIndex == 1 then
        if self.onBack ~= nil then
            self.onBack()
        end
        destroy(self.gameObject)
    else
        self:openPage()
    end
end

function GuildControllerLayer:openMissionPage()
    self:openPage(4)
end

function GuildControllerLayer:openRankPage()
    self.rankPage.needRequest = true
    self:openPage(3)
end

function GuildControllerLayer:checkInvitedInfo()
    GBIns:checkInvitation(
        AsyncUI.action(function(data)
            self:openSearchPage(1, data)
        end, true, false),
        NOP
    )
end

function GuildControllerLayer:openSearchPage(uiType, list)
    self:openPage(2)
    self.guildSearchPage:openMe(uiType, list)
end

function GuildControllerLayer:openMemberPage()
    self.memberPage.needRequest = true
    self:openPage(5)
end

function GuildControllerLayer:openMemberSearchpage(uiType, list)
    -- self:openPage(6)
    -- self.memberSearchPage:openMe(uiType, list)
end

function GuildControllerLayer:openShopPage()
    self:openPage(6)
end

function GuildControllerLayer:openPage(index)
    if index ~= nil then
        if table.indexOf(self.pageStack, index) == nil then
            table.insert(self.pageStack, index)
            DD:AddBackBtn(
                AsyncUI.action(function()
                    self:onBackClick()
                end, true, false)
            )
        else
            local idx = table.indexOf(self.pageStack, index)
            local last = #self.pageStack
            for i = last, idx + 1, -1 do
                table.remove(self.pageStack)
            end
        end
    end

    local nowPageIdx = self.pageStack[#self.pageStack]

    local afterRequest = AsyncUI.action(function()
        for k, v in pairs(self.pages) do
            v:SetActive(k == nowPageIdx)
        end
    end, true, false)

    self.mark:SetActive(nowPageIdx == 1)
    if nowPageIdx == 1 then
        afterRequest()
        self:refreshMe()
    elseif nowPageIdx == 3 then
        self.rankPage:openMe(
            afterRequest,
            AsyncUI.action(function()
                self:onBackClick()
            end, true, false)
        )
    elseif nowPageIdx == 5 then
        self.memberPage:openMe(
            afterRequest,
            AsyncUI.action(function()
                self:onBackClick()
            end, true, false)
        )
    else
        afterRequest()
    end
end

function GuildControllerLayer:showIntroPanel(b)
    self.introPanel:SetActive(b)
    if b then
        self.introInput.text = ""
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:showIntroPanel(false)
            end, true, false)
        )
    else
        DD:DelOneBackBtn()
    end
end

function GuildControllerLayer:refreshMe()
    local inGuild = GBIns:inGuild()
    self.inGuildGo:SetActive(inGuild)
    self.noGuildGo:SetActive(not inGuild)

    if inGuild then
        --job: 0-成员   3-副会长   4-会长
        local job = GBIns:getMyGuildJob()
        local guildInfo = GBIns.guildInfo
        self.flagBtn.enabled = job >= 4
        self.flagImg.sprite = nil
        self.guildName.text = guildInfo.name
        self.lvTxt.text = GetUITransTex(10928) .. " " .. guildInfo.lv
        self.introTxt.text = guildInfo.descr or ""
        local iconId = guildInfo.icon or 0
        if tonumber(iconId) == 0 then
            iconId = 1
        end
        local img_name = "flag_" .. (25000 + iconId)
        loadSprite(self.flagImg, "eventbanner_" .. img_name, img_name, "EventBanner")

        self.introBtn:SetActive(job >= 3)
    else
        self.flagBtn.enabled = false
        self.flagImg.sprite = nil
        self.guildName.text = GetUITransTex(10909)
        self.lvTxt.text = GetUITransTex(10909)
        self.introTxt.text = GetUITransTex(10909)
        self.introBtn:SetActive(false)
    end

    self:checkRedPoint()
end

function GuildControllerLayer:onLevelInfoClick()
    self.lvInfoPanel:Show(true)
end

function GuildControllerLayer:submitIntro()
    local content = string.trim(self.introInput.text)
    if not string.IsNullOrEmpty(content) then
        GBIns:submitGuildIntro(
            content,
            AsyncUI.action(function()
                self:showIntroPanel(false)
                self.introTxt.text = content
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )
    end
end

function GuildControllerLayer:editFlag()
    return AsyncUI.run(function()
    if GBIns:inGuild() then
        AsyncUI.new(GuildUpdateIconBox, handler(self, self.refreshMe))
    end

    end)
end

function GuildControllerLayer:onExitClick()
    local onYesClick = AsyncUI.action(function()
        GBIns:exitGuild(
            AsyncUI.action(function()
                self:refreshMe()
            end, true, false),
            NOP
        )
    end, true, false)

    PopTalkBox:ShowContent(10054, onYesClick)
end

function GuildControllerLayer:openCreatePage()
    return AsyncUI.run(function()
    if not GBIns:inGuild() then
        AsyncUI.new(GuildCreateBox, handler(self, self.onCreateSuccess))
    end

    end)
end

function GuildControllerLayer:onCreateSuccess()
    self:refreshMe()
end

function GuildControllerLayer:onHomeBackClick()
    if self.onHomeBack ~= nil then
        self.onHomeBack()
    end
    DD:EmptyBackBtn()
    destroy(self.gameObject)
end

function GuildControllerLayer:onDestroy()
    if self.event_handlers then
        for i, v in ipairs(self.event_handlers) do
            EventDispatcher.instance():removeEvent(v.ename, v.el)
        end
    end
end

function GuildControllerLayer:onRuleClick()
    return AsyncUI.run(function()
    local RuleBox = AsyncUI.new(RuleBoxLayer, getRootPos(), 18)
    RuleBox.gameObject.layer = 5

    end)
end


AsyncUI.install(GuildControllerLayer, "ControllerLayer.GuildControllerLayer", 5, true)
return GuildControllerLayer

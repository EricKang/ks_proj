local AsyncUI = require("Utils.AsyncUI")
local InfinityRecordPanel = {}

local InfinityRecordItem = import(".InfinityRecordItem")
local PveHeroItem = import("..Pve.PveHeroItem")
local UnitConfig = import("Config.UnitConfig")
local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local BattleData = require "Scenes.BattleScene.BattleData"

InfinityRecordPanel.__index = InfinityRecordPanel

function InfinityRecordPanel:New(transform, onBack, onHomeBack, onBattleClick, afterRequest, infinityControl)
    local self = {}
    setmetatable(self, InfinityRecordPanel)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.infinityControl = infinityControl

    self.onBack = onBack
    self.onHomeBack = onHomeBack
    self.afterRequest = afterRequest
    self.onBattleClick = onBattleClick

    self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackClick))
    self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackHomeClick))

    self.recordItems = {}

    self.recordItem = self.transform:Find("recordItem").gameObject

    self.recordSC = self.transform:Find("recordList"):GetComponent("SuperScrollViewController")
    self.recordSC:NewScroll(
        self.recordItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshLevelItem(Tr_item, _ItemId + 1)
        end
    )

    self.recordItem:SetActive(false)

    local mineTr = self.transform:Find("myInfo")

    self.teamHeros = {}
    for i = 1, 4 do
        local ti = PveHeroItem:New(mineTr:Find("team/h" .. i))
        table.insert(self.teamHeros, ti)
    end

    self.curStageTxt = mineTr:Find("bg/curlv"):GetComponent("Text")

    self.jbtnStart = mineTr:Find("btnStart"):GetComponent("JButton")
    self.jbtnStart:SetOnClickLuaCallback(
        function()
            self:startBattle()
        end
    )

    mineTr:Find("team"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onTeamClick))

    self.teamName = mineTr:Find("teamName"):GetComponent("Text")

    self.gameObject:SetActive(false)

    return self
end

function InfinityRecordPanel:startBattle( )
    if self.stageId == nil then
        return
    end

    InfinityFrom = self.stageId

    GBIns:startBattle(
        GBIns.cur_team,
        self.stageId,
        function(data)
            -- body
            BattleData.pms = data
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function()
            -- body
        end
    )
end

function InfinityRecordPanel:Show(b, stageId)
    if b then
        GBIns:getInfinityStageRecord(
            stageId,
            function(data)
                self.gameObject:SetActive(true)
                DD:AddBackBtn(handler(self, self.onBackClick))
                if self.afterRequest then
                    self.afterRequest()
                end
                self.stageId = stageId
                self.dataList = data
                self:refreshMe()
            end,
            function()
            end
        )
    else
        self.gameObject:SetActive(false)
        DD:DelOneBackBtn()
    end
end

function InfinityRecordPanel:refreshMe()
    self.recordSC:ContinueScroll(#self.dataList)

    self.curStageTxt.text = self.stageId - 20000
    local nowInfinityLevelSid = 20000
    if GBIns.infinityInfo then
        nowInfinityLevelSid = (GBIns.infinityInfo.level or 0) + 20000
    end
    self.jbtnStart.enabled = self.stageId <= nowInfinityLevelSid

    self:refreshTeam()
end

function InfinityRecordPanel:refreshTeam( )
    local teamIdx = GBIns:getInfinityTeamIndex()

    self.teamName.text = GBIns.teamnames[teamIdx]

    local team = GBIns:GetTeam(teamIdx)
    local index = 1
    for k, v in pairs(team) do
        if v > 0 then
            local ujo = UnitConfig.instance():getCfgWithId(v)
            local hero = GBIns:getHeroWithHeroId(v)
            self.teamHeros[k]:Refesh(ujo, hero.lv, hero.skin)
        else
            self.teamHeros[k]:Refesh(nil)
        end
        index = index + 1
    end

    for i = index, 4 do
        self.teamHeros[i]:Refesh(nil)
    end
end

function InfinityRecordPanel:onRefreshLevelItem(tr, ID)
    for k, v in pairs(self.recordItems) do
        if v.transform == tr then
            v:refreshMe(self.dataList[ID])
            return
        end
    end

    local ili = InfinityRecordItem:New(tr)
    ili:refreshMe(self.dataList[ID])
    table.insert(self.recordItems, ili)
end

function InfinityRecordPanel:onBackClick()
    self:Show(false)
    if self.onBack ~= nil then
        self.onBack()
    end
end

function InfinityRecordPanel:onBackHomeClick()
    if self.onHomeBack ~= nil then
        self.onHomeBack()
    end
end

function InfinityRecordPanel:onTeamClick( )
    return AsyncUI.run(function()


    AsyncUI.new(TeamControllerLayer, getRootPos(), function()
            self.infinityControl.gameObject:SetActive(true)
            self.gameObject:SetActive(true)
            self:refreshTeam()
        end, function()
            self:onBackHomeClick()
        end, true)
    self.gameObject:SetActive(false)
    self.infinityControl.gameObject:SetActive(false)

    end)
end

return InfinityRecordPanel

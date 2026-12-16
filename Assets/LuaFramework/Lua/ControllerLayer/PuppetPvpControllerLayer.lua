local AsyncUI = require("Utils.AsyncUI")
local PuppetPvpControllerLayer = {}

PuppetPvpControllerLayer.__index = PuppetPvpControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local EventDispatcher = require("Common.EventDispatcher")
local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local UnitConfig = require "Config.UnitConfig"
local CurControllerLayer = import("ControllerLayer.CurControllerLayer")
local ActiveConfig = import("Config.ActiveConfig")
local ItemDic = require "Config.ItemDic"
local MenuTagItem = import(".MenuTag.MenuTagItem")
local PortraitConfig = require "Config.PortraitConfig"
local PuppetEnemy = import(".PuppetPvp.PuppetEnemy")
local PuppetRewardConfig = import("Config.PuppetRewardConfig")
local PuppetReadyPage = import(".PuppetPvp.PuppetReadyPage")
local PuppetRankPage = import(".PuppetPvp.PuppetRankPage")
local PuppetRecordPage = import(".PuppetPvp.PuppetRecordPage")
local GameConfig = import("Config.data.GameConfig")

function PuppetPvpControllerLayer:New(parentTransform, onfinished, onAllfinish, beforeInit, onloadcomplete)
    local self = {}
    setmetatable(self, PuppetPvpControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.beforeInit = beforeInit
    self._uiClass = PuppetPvpControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.PuppetPvpControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, beforeInit), onloadcomplete)
end

function PuppetPvpControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Pvp/PuppetPvpController"
    }, oncomplete)
end

function PuppetPvpControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, beforeInit)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    self.beforeInit = beforeInit
    self.frameCounter = 0

    self.inRequest = true
    GBIns:getPuppetInfo(
        AsyncUI.action(function(data)
            self.AsynPVPInfo = data
            self:Init()
            self:refreshInfo()
            -- self:AfertPullPvpRank()
        end, true, false),
        AsyncUI.action(function()
            logError("拉取匹配的敌人失败")
            self.onfinished()
        end, true, false)
    )

    return self

end

function PuppetPvpControllerLayer:Init()
    return AsyncUI.run(function()
    if self.beforeInit ~= nil then
        self.beforeInit()
    end

    LuaResManager:loadRes(
        "Pvp",
        "PuppetPvpController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(self.parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
            -- copyBlackBorder(self.transform)
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    --Info
    self.info_name = self.transform:Find("Info/Name/t"):GetComponent("Text")
    self.info_title = self.transform:Find("Info/Title/t"):GetComponent("Text")
    self.info_lv = self.transform:Find("homeNode/Lv/lv"):GetComponent("Text")
    self.HandblankIcon = self.transform:Find("Info/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Info/Head/handicon"):GetComponent("Image")
    self.info_rank = self.transform:Find("Info/rankNum"):GetComponent("Text")
    self.cdTimeTxt = self.transform:Find("homeNode/cdTime/time"):GetComponent("Text")
    self.hourRewardNum = self.transform:Find("homeNode/hourReward/num"):GetComponent("Text")
    self.hourRewardIcon = self.transform:Find("homeNode/hourReward/icon"):GetComponent("Image")
    self.hourRewardNum2 = self.transform:Find("homeNode/hourReward/num2"):GetComponent("Text")
    self.hourRewardIcon2 = self.transform:Find("homeNode/hourReward/icon2"):GetComponent("Image")
    local hourGetBtn = self.transform:Find("homeNode/hourReward/btnGet"):GetComponent("JButton")
    self.hourGetBtn = hourGetBtn
    hourGetBtn:SetOnClickLuaCallback(handler(self, self.getHourReward))

    self.infoNode = self.transform:Find("Info").gameObject
    self.homeNode = self.transform:Find("homeNode").gameObject

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_info_t = self.transform:Find("Info/t")
            self.tr_info_t.transform.localPosition = Vector3(-176.2,571.6,0)
        end
    end

    --Tag页
    local trTag = self.homeNode.transform:Find("menu/btns/Mask/List")
    local infoTags1 = MenuTagItem:SetItem(trTag:Find("TypeItems1").gameObject)
    local infoTags2 = MenuTagItem:SetItem(trTag:Find("TypeItems2").gameObject)
    local infoTags3 = MenuTagItem:SetItem(trTag:Find("TypeItems3").gameObject)

    infoTags1.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRecordClick()
        end, true, false)
    )
    infoTags2.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRankClick()
        end, true, false)
    )
    infoTags3.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onReformationClick()
        end, true, false)
    )

    --战斗
    self.go_battle = self.homeNode.transform:Find("Battle").gameObject

    self.Cur = CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.go_battle.transform,
        AsyncUI.action(function()
            self.Cur:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        {211, 2},
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false),
        nil,
        nil,
        nil,
        Vector3(-265, 0, 0)
    )

    self.pvpItems = {}
    for i = 1, 4 do
        local tr = self.homeNode.transform:Find("Battle/PvpEnemyItem" .. i)
        local pi =
            PuppetEnemy:New(
            tr,
            AsyncUI.action(function(data)
                self:showReady(data)
            end, true, false)
        )
        table.insert(self.pvpItems, pi)
    end

    --挑战次数
    self.textRefreshTime = self.go_battle.transform:Find("refeshTex"):GetComponent("Text")
    local addBtn = self.go_battle.transform:Find("addBtn"):GetComponent("JButton")
    addBtn:SetOnClickLuaCallback(handler(self, self.onAddCountClick))

    self.chanllengeNum = addBtn.transform:Find("num"):GetComponent("Text")

    local refreshBtn = self.go_battle.transform:Find("refreshBtn"):GetComponent("JButton")
    refreshBtn:SetOnClickLuaCallback(handler(self, self.onRefreshClick))

    self.refreshBtnText = refreshBtn.transform:Find("tt"):GetComponent("Text")
    self.refreshBtn = refreshBtn

    --返回
    local backBtn =
        self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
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

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    self.readyPage =
        PuppetReadyPage:New(
        self.transform:Find("Ready"),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
    self.rankPage = PuppetRankPage:New(self.transform:Find("Rank"))
    self.recordPage = PuppetRecordPage:New(self.transform:Find("Record"))

    self.pages = {self.homeNode, self.readyPage, self.rankPage, self.recordPage}
    self.pageStack = {}

    self:openPage(1)

    EventDispatcher.instance():dispatchEvent("OnAsynPVPUIShow")

    end)
end

function PuppetPvpControllerLayer:getHourReward()
    GBIns:getPuppetHourReward(
        AsyncUI.action(function()
            self.lastRewardRefeshStamp = GBIns:GetServerTime()
            self.keepRewardCount = 0
            self.hourRewardNum2.text = 0
        end, true, false),
        NOP
    )
end

function PuppetPvpControllerLayer:refreshInfo()
    self.frameCounter = 30
    self.inRequest = false
    self.lastRewardRefeshStamp = GBIns:GetServerTime()
    self.info_name.text = GBIns.nickname

    self.refreshBtn.enabled = false
    self.nextCanRefreshTime = GBIns:GetServerTime() + 5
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

    self.info_lv.text = GBIns.lv

    local rank = self.AsynPVPInfo.rank or 900
    self.info_rank.text = rank
    local cfg = PuppetRewardConfig.instance():getCfgByRank(rank)
    local count = 0
    if cfg then
        count = cfg.hourReward.count
    end
    self.hourRewardNum.text = count .. "/" .. GetUITransTex(10736)
    local itemJo = ItemDic.instance():getItemCfgWithId(211)
    self.hourRewardIcon.sprite = DD.SkillAtlas[itemJo.icon]
    self.hourRewardIcon2.sprite = DD.SkillAtlas[itemJo.icon]
    local keepRewardCount = self.AsynPVPInfo.keep_rewards or 0
    self.keepRewardCount = keepRewardCount
    self.hourRewardNum2.text = "x " .. keepRewardCount

    self:refreshChanllengeNum()

    self:refreshEnemies()
end

function PuppetPvpControllerLayer:refreshEnemies()
    if self.AsynPVPInfo then
        local enemys = self.AsynPVPInfo.enemys
        table.sort(
            enemys,
            AsyncUI.action(function(a, b)
                return tonumber(a.rank) < tonumber(b.rank)
            end, true, false)
        )
        for i = 1, 4 do
            self.pvpItems[i]:refreshMe(enemys[i])
        end
    end
end

function PuppetPvpControllerLayer:onReformationClick()
    return AsyncUI.run(function()

    local tl =
        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
            self.gameObject:SetActive(true)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), false, true)
    self.gameObject:SetActive(false)

    end)
end

--显示系统规则
function PuppetPvpControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg({81, 82, 83}, nil)
end

function PuppetPvpControllerLayer:onDestroy()
end

function PuppetPvpControllerLayer:onUpdate()
    if GBIns and self.frameCounter >= 30 then
        self.frameCounter = 0

        local nextTimeStamp = GBIns.puppetNextChallenge
        local now = GBIns:GetServerTime()
        local left1 = nextTimeStamp - now
        local left3 = self.nextCanRefreshTime - now
        if left1 <= 0 then
            self.cdTimeTxt.text = "00:00"          
        else
            local rs = timestamp2Common(left1)
            self.cdTimeTxt.text = formatNum(rs.minute) .. ":" .. formatNum(rs.second)
            
        end

        if left3 < 0 then
            self.refreshBtn.enabled = true
            self.refreshBtnText.text = GetUITransTex(11048)
        else
            self.refreshBtnText.text = string.format(GetUITransTex(11095), left3)
        end

        local elaspe = now - self.lastRewardRefeshStamp
        local rankNum = self.AsynPVPInfo.rank
        local rankCfg = PuppetRewardConfig.instance():getCfgByRank(rankNum)

        local addCount = 0
        if rankCfg then
            addCount = elaspe * rankCfg.hourReward.count / 3600
        end
        local rewardCount = math.floor(self.keepRewardCount + addCount)
        self.hourRewardNum2.text = rewardCount
        self.hourGetBtn.enabled = rewardCount > 0

        local left = GBIns.nextPuppetRefreshStamp - now
        if left > 0 then
            local rs = timestamp2Common(left)
            self.textRefreshTime.text = string.format(GetUITransTex(10592), formatNum(rs.minute) .. ":" .. formatNum(rs.second))
        else
            if self.gameObject.activeSelf and self.nowPageIdx == 1 and not self.inRequest then
                self.inRequest = true
                GBIns:getPuppetInfo(
                    AsyncUI.action(function(data)
                        self.AsynPVPInfo = data
                        self:refreshInfo()
                    end, true, false),
                    AsyncUI.action(function()
                    end, true, false)
                )
            end
        end
    else
        self.frameCounter = self.frameCounter + 1
    end
end

function PuppetPvpControllerLayer:onAddCountClick()
    -- if GBIns.asyncBuyCount >= GameConfig.AsyncPVP_Buy then
    --     PopBox:ShowPopID(20057)
    --     return
    -- end

    local costs = JS2Items(GameConfig.AsyncPVP_Cost)
    local cost = costs[1]
    local onYesClick = AsyncUI.action(function()
        GBIns:buyPuppetChallenge(
            AsyncUI.action(function()
                self:refreshChanllengeNum()
            end, true, false),
            NOP
        )
    end, true, false)

    local itemJo = ItemDic.instance():getItemCfgWithId(cost.id)
    if GBIns:isItemEnough(cost.id, cost.count) then
        PopTalkBox:ShowContentWithIdAndItemifno(10038, cost.count, itemJo.name, onYesClick)
    end
end

function PuppetPvpControllerLayer:refreshChanllengeNum()
    self.chanllengeNum.text = GBIns.chanllengeCount .. "/5"
end

function PuppetPvpControllerLayer:onRefreshClick()
    self.inRequest = true
    GBIns:getPuppetInfo(
        AsyncUI.action(function(data)
            self.AsynPVPInfo = data
            self:refreshInfo()
        end, true, false),
        NOP,
        1
    )
end

function PuppetPvpControllerLayer:onRankClick()
    if not self.rankInited then
        GBIns:getPuppetRank(
            AsyncUI.action(function(data)
                self.rankInited = true
                self.rankPage:SetItems(data)
                self:openPage(3)
            end, true, false),
            NOP
        )
    else
        self:openPage(3)
    end
end

function PuppetPvpControllerLayer:onRecordClick()
    if not self.recordInited then
        GBIns:getPuppetRecord(
            AsyncUI.action(function(data)
                self.recordInited = true
                self.recordPage:setItems(data)
                self:openPage(4)
            end, true, false)
        )
    else
        self:openPage(4)
    end
end

function PuppetPvpControllerLayer:openPage(index)
    if index ~= nil then
        if table.indexOf(self.pageStack, index) == nil then
            table.insert(self.pageStack, index)
            DD:AddBackBtn(
                AsyncUI.action(function()
                    self:onBackBtnClick()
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

    for k, v in pairs(self.pages) do
        v:SetActive(k == nowPageIdx)
    end

    self.nowPageIdx = nowPageIdx

    self.infoNode:SetActive(nowPageIdx == 1 or nowPageIdx == 3)
end

function PuppetPvpControllerLayer:onBackBtnClick()
    local pageIndex = self.pageStack[#self.pageStack]
    local popFunc = AsyncUI.action(function()
        table.remove(self.pageStack)
        DD:DelOneBackBtn()
    end, true, false)

    if pageIndex == 1 then
        popFunc()
        if self.onfinished ~= nil then
            self.onfinished()
        end
        destroy(self.gameObject)
    else
        local func = AsyncUI.action(function()
            popFunc()
            self:openPage()
        end, true, false)
        if pageIndex == 2 then
            self.readyPage:onLeave(func)
        else
            func()
        end
    end
end

function PuppetPvpControllerLayer:onBackHomeBtnClick()
    local pageIndex = self.pageStack[#self.pageStack]
    local func = AsyncUI.action(function()
        DD:EmptyBackBtn()
        destroy(self.gameObject)
        self:onAllfinish()
    end, true, false)

    if pageIndex == 2 then
        self.readyPage:onLeave(func)
    else
        func()
    end
    
end

function PuppetPvpControllerLayer:showReady(enemy)
    if GBIns.chanllengeCount > 0 then
        local func = AsyncUI.action(function()
            self.readyPage:refreshMe(enemy)
            self:openPage(2)
        end, true, false)

        local nextTimeStamp = GBIns.puppetNextChallenge
        local now = GBIns:GetServerTime()
        local left = nextTimeStamp - now

        if left > 0 then
            local globalData = import("Config.data.GameConfig")
            local cost = JSToItem(globalData.newPVP_cdcost)
            local itemJo = ItemDic.instance():getItemCfgWithId(cost.id)
            local str = " " .. itemJo.name .. cost.count .. " "
            PopTalkBox:ShowContentWithIdAndItemifno(
                10057,
                "",
                cost.count,
                AsyncUI.action(function()
                    self:resetBattleCD(func)
                end, true, false)
            )
        else
            func()
        end
    else
        PopBox:ShowPopID(20042)
    end
end

function PuppetPvpControllerLayer:resetBattleCD(onsuccess)
    GBIns:resetPuppetCD(onsuccess, NOP)
end


AsyncUI.install(PuppetPvpControllerLayer, "ControllerLayer.PuppetPvpControllerLayer", 5, true)
return PuppetPvpControllerLayer

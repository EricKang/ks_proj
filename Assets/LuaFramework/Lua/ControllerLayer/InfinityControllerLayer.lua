local InfinityControllerLayer = {}

local LuaResManager = require("Utils.LuaResManager")
local InfinityLevelItem = import(".Infinity.InfinityLevelItem")

local PveControllerLayer = require("ControllerLayer.PveControllerLayer")
local ServerRecordItem = require("ControllerLayer.Infinity.ServerRecordItem")
local InfinityRecordPanel = import(".Infinity.InfinityRecordPanel")
local InfinityRankPanel = import(".Infinity.InfinityRankPanel")
local InfinityLogPanel = import(".Infinity.InfinityLogPanel")
local StageConfig = import("Config.StageConfig")
local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")
local LevelChooseItem = import(".Infinity.LevelChooseItem")
local StageCondConfig = import("Config.StageCondConfig")
local PveHeroItem = import("ControllerLayer.Pve.PveHeroItem")
local UnitConfig = import("Config.UnitConfig")
local StageCondItem = import("ControllerLayer.Pve.StageCondItem")
local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local BattleData = import("Scenes.BattleScene.BattleData")

InfinityControllerLayer.__index = InfinityControllerLayer

-- minStageIndex = 101

function InfinityControllerLayer:New(parent, onfinish, onAllFinish, onRequestEnd)
    local self = {}
    setmetatable(self, InfinityControllerLayer)

    self.onfinish = onfinish
    self.onAllFinish = onAllFinish
    self.parent = parent

    local func = function()
        if onRequestEnd then
            onRequestEnd()
        end

        self:Init()
    end

    if GBIns.infinityInfo == nil then
        -- if true then
        GBIns:getInfinityData(
            function()
                func()

                func = nil
            end,
            function()
            end
        )
    else
        func()
        func = nil
    end

    return self
end

function InfinityControllerLayer:Init()
    LuaResManager:loadRes(
        "infinity",
        "InfinityLevelController",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(self.parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        end
    )

    --返回
    self.transform:Find("InfCpt/title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBackClick()
        end
    )
    self.transform:Find("InfCpt/title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBackHomeClick()
        end
    )
    self.titleGo = self.transform:Find("InfCpt/title").gameObject
    self.transform:Find("InfCpt/title/RuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onRuleClick))
    self.InfCpt = self.transform:Find("InfCpt").gameObject
    --[[     
    self.levelItem = self.transform:Find("InfCpt/levelItem").gameObject
    self.levelItem:SetActive(false)
    self.levelScrollRect = self.transform:Find("InfCpt/levelList"):GetComponent("ScrollRect")
    self.levelScrollContent = self.transform:Find("InfCpt/levelList/Mask/List"):GetComponent("RectTransform")
    self.levelScroll = self.transform:Find("InfCpt/levelList"):GetComponent("SuperScrollViewController")
    self.levelScroll:NewScroll(
        self.levelItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshLevelItem(Tr_item, _ItemId + 1)
        end
    )

    self.levelItems = {}
    ]]
    local stageTr = self.transform:Find("InfCpt/stageItem")
    self.staegItem = InfinityLevelItem:New(stageTr, handler(self, self.onBattleClick), handler(self, self.checkRecord))

    local nowStageIndex = GBIns:getCurInfinityLevel()
    local minStageIndex = 1

    local maxStageIndex = nowStageIndex

    -- minStageIndex = minStageIndex - 1

    -- if maxStageIndex == 1 then
    --     maxStageIndex = 2
    -- end

    self.nowIndex = 1
    self.levelData = {}
    for id = maxStageIndex, minStageIndex, -1 do
        local cfg = StageConfig.instance():getCfgWithId(id + 20000)
        if cfg then
            table.insert(self.levelData, cfg)
        end
    end

    self.btnUp = self.transform:Find("InfCpt/btnUp").gameObject
    self.btnDown = self.transform:Find("InfCpt/btnDown").gameObject
    self.btnUp:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            local index = self.nowIndex - 1
            if index < 1 then
                index = 1
            end
            self:skipToIndex(index)
        end
    )

    self.btnDown:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            local index = self.nowIndex + 1
            if index > #self.levelData then
                index = #self.levelData
            end
            self:skipToIndex(index)
        end
    )

    -- [[
    self.chooseItems = {}
    local chooseItem = self.transform:Find("InfCpt/chooseItem").gameObject
    chooseItem:SetActive(false)
    self.dropUpList = self.transform:Find("InfCpt/title/chooseCover/chooseList"):GetComponent("SuperScrollViewController")
    self.dropUpList.gameObject:SetActive(true)
    self.dropUpList:NewScroll(
        chooseItem,
        #self.levelData,
        function(Tr_item, _ItemId)
            self:onRefreshChooseItem(Tr_item, _ItemId + 1)
        end
    )
    -- ]]

    local maskRect = self.transform:Find("InfCpt/title/chooseCover/xialaBg/Mask"):GetComponent("RectTransform")
    local sizeDelta = maskRect.sizeDelta
    local showCount = #self.levelData
    if showCount > 10 then
        showCount = 10
    end

    maskRect.sizeDelta = Vector2(sizeDelta.x, 40 * showCount + 9)

    local scrollRect = self.dropUpList.transform:GetComponent("RectTransform")
    scrollRect.sizeDelta = Vector2(194, 40 * showCount)
    local content = self.dropUpList.transform:GetComponent("ScrollRect").content
    local contentRect = content:GetComponent("RectTransform")
    local contentOrgSize = contentRect.sizeDelta
    contentRect.sizeDelta = Vector2(contentOrgSize.x, contentOrgSize.y - 50)


    --[[
    self.options = {}
    for i = 1, 5 do
        local opt = LevelChooseItem:New2(self.transform:Find("InfCpt/title/chooseCover/Mask/choiceBot/opt" .. i), handler(self, self.skipToIndex))
        table.insert(self.options, opt)
    end

    

    for i = 1, #self.levelData do
        self.options[i].gameObject:SetActive(true)
        self.options[i]:refreshMe2(self.levelData[i], i)
    end

    for i = #self.levelData + 1, 5 do
        self.options[i].gameObject:SetActive(false)
    end
    ]]
    self.dropUpGo = self.transform:Find("InfCpt/title/chooseCover").gameObject
    self.dropUpGo:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:showLevelChooseDrop(false)
        end
    )

    self.chooseArrow = self.transform:Find("InfCpt/title/levelChoose/arrow")

    self.topLevelTxt = self.transform:Find("InfCpt/title/levelChoose/t"):GetComponent("Text")
    self.transform:Find("InfCpt/title/levelChoose"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:showLevelChooseDrop(not self.dropState)
        end
    )
    --[[
    self.levelScroll:ContinueScroll(#self.levelData)
    self.levelScrollContent.sizeDelta = Vector2(1280, 360 * #self.levelData)
    ]]
    --境界排名
    self.rankPanel =
        InfinityRankPanel:New(
        self.transform:Find("LevelRank"),
        function()
            self:showHomePage(true)
        end,
        handler(self, self.onBackHomeClick),
        function()
            self:showHomePage(false)
        end
    )

    self.rankBtn = self.transform:Find("InfCpt/title/rankBtn")
    self.rankBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:openRankPanel()
        end
    )

    self.LogBtn = self.transform:Find("InfCpt/title/levelRewardBtn")

    self.redPointReward = self.LogBtn:Find("redPoint").gameObject
    self.redPointReward:SetActive(false)

    self.LogBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onLogBtnClick()
        end
    )

    self.recordPanel =
        InfinityRecordPanel:New(
        self.transform:Find("RecordGo"),
        function()
            self:showHomePage(true)
        end,
        handler(self, self.onBackHomeClick),
        handler(self, self.battleStart),
        function()
            self:showHomePage(false)
        end,
        self
    )

    self.logPanel =
        InfinityLogPanel:New(
        self.transform:Find("LogPanel"),
        function()
            self:showHomePage(true)
        end,
        handler(self, self.onBackHomeClick),
        function()
            self:showHomePage(false)
        end
    )

    self.recordPanel.gameObject:SetActive(false)
    self.rankPanel.gameObject:SetActive(false)
    self.logPanel.gameObject:SetActive(false)

    self.tr_stageInfo = self.transform:Find("InfCpt/stageInfo")
    local coverBtn = self.tr_stageInfo:Find("cover"):GetComponent("JButton")
    coverBtn:SetOnClickLuaCallback(
        function()
            self:showStageInfo(false)
        end
    )
    self.go_stageInfo = self.tr_stageInfo.gameObject
    self.tex_cost = self.tr_stageInfo:Find("RightInfo/startBtn/tili"):GetComponent("Text")
    self.cond1 = StageCondItem:New(self.tr_stageInfo:Find("RightInfo/achieve1"))
    self.cond2 = StageCondItem:New(self.tr_stageInfo:Find("RightInfo/achieve2"))
    self.tex_sTitle = self.tr_stageInfo:Find("PopInfo/title"):GetComponent("Text")
    self.tex_sId = self.tr_stageInfo:Find("PopInfo/id"):GetComponent("Text")
    self.tr_stageInfo:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:showStageInfo(false)
        end
    )
    self.tr_stageInfo:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackHomeClick))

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

    self.tex_recomend = self.tr_stageInfo:Find("RightInfo/recomend"):GetComponent("Text")
    self.tex_stageInfo = self.tr_stageInfo:Find("RightInfo/info"):GetComponent("Text")
    self.tex_teamName = self.tr_stageInfo:Find("RightInfo/teamName"):GetComponent("Text")

    self.tr_stageInfo:Find("RightInfo/teamBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:onTeamClick()
        end
    )
    self.tr_stageInfo:Find("RightInfo/startBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnStartClick()
        end
    )

    self:skipToIndex(1)

    self:showHomePage(true)
    self:showStageInfo(false)

    self.tr_levelChoose = self.transform:Find("InfCpt/title/levelChoose")
    self.tr_btnRecord = self.transform:Find("InfCpt/stageItem/cvs/btnRecord")

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.LogBtn.transform.localPosition = Vector3(-137,-7,0)
            self.rankBtn.transform.localPosition = Vector3(16,-9,0)
            self.tr_levelChoose.transform.localPosition = Vector3(258.5,-9,0)
            self.tr_btnRecord.transform.localPosition = Vector3(371,320.6,0) 

            self.log_ent = self.LogBtn:Find("ent")
            self.rank_ent = self.rankBtn:Find("ent")
            self.level_ent = self.tr_levelChoose:Find("ent")
            self.record_ent = self.tr_btnRecord:Find("ent")
            self.log_ent.gameObject:SetActive(false)
            self.rank_ent.gameObject:SetActive(false)
            self.level_ent.gameObject:SetActive(false)
            self.record_ent.gameObject:SetActive(false)
            

        end
    end

    self:Show(true)
end

function InfinityControllerLayer:showHomePage(b)
    self.InfCpt:SetActive(b)
    if b then
        self:checkRedPoint()
    end
end

function InfinityControllerLayer:checkRedPoint()
    self.redPointReward:SetActive(GBIns:checkInfinityPersonalReward() or GBIns:checkInfinityServerReward())
end

function InfinityControllerLayer:showLevelChooseDrop(b)
    self.dropState = b

    if b then
        --[[
        self.dropUpGo:SetActive(false)
        coroutine.start(function()
            coroutine.step(1)
            self.dropUpGo:SetActive(true)
            self.dropUpList:ContinueScroll(#self.levelData)
        end)
        ]]
        self.chooseArrow.localEulerAngles = Vector3(0, 0, 180)
        self.dropUpGo:SetActive(true)
    else
        self.chooseArrow.localEulerAngles = Vector3(0, 0, 0)
        self.dropUpGo:SetActive(b)
    end
end

function InfinityControllerLayer:onRefreshChooseItem(tr, ID)
    for k, v in pairs(self.chooseItems) do
        if v.transform == tr then
            v:refreshMe2(self.levelData[ID], ID)
            v:makeSelected(self.levelData[ID].id == self.nowStageId)
            return
        end
    end

    local ili = LevelChooseItem:New2(tr, handler(self, self.skipToIndex))
    ili:refreshMe2(self.levelData[ID], ID)
    ili:makeSelected(self.levelData[ID].id == self.nowStageId)
    table.insert(self.chooseItems, ili)
end

function InfinityControllerLayer:skipToIndex(index)
    self.nowIndex = index
    self:showLevelChooseDrop(false)
    local data = self.levelData[index]
    self.topLevelTxt.text = string.format(GetUITransTex(10867), data.id - 20000)

    self.staegItem:refreshMe(data)
    self.nowStageId = data.id

    for k, v in pairs(self.chooseItems) do
        v:makeSelected(v.data.id == self.nowStageId)
    end

    self:showUpAndDown(true)
    --[[
    local total = #self.levelData
    if total - 2 <= 0 then
        return
    end

    local target = total - index + 1
    if target == 1 then
        target = 2
    end

    self.levelScrollRect.verticalNormalizedPosition = (target - 2) / (total - 2)
    ]]
end

function InfinityControllerLayer:showUpAndDown(b)
    if b then
        self.btnUp:SetActive(true)
        self.btnDown:SetActive(true)
        if self.nowIndex == 1 then
            self.btnUp:SetActive(false)
        elseif self.nowIndex == #self.levelData then
            self.btnDown:SetActive(false)
        end
    else
        self.btnUp:SetActive(false)
        self.btnDown:SetActive(false)
    end
end

function InfinityControllerLayer:openRankPanel()
    self.rankPanel:Show(true)
end

function InfinityControllerLayer:onRefreshLevelItem(tr, ID)
    for k, v in pairs(self.levelItems) do
        if v.transform == tr then
            v:refreshMe(self.levelData[ID])
            return
        end
    end

    local ili = InfinityLevelItem:New(tr, handler(self, self.onBattleClick), handler(self, self.checkRecord))
    ili:refreshMe(self.levelData[ID])
    table.insert(self.levelItems, ili)
end

function InfinityControllerLayer:checkRecord(stageId)
    self.recordPanel:Show(true, stageId)
end

function InfinityControllerLayer:onBattleClick(levelItem)
    local stageId = levelItem.data.id
    self:showStageInfo(true, stageId)
end

function InfinityControllerLayer:battleStart(stageId)
    InfinityFrom = stageId
    self.gameObject:SetActive(false)
    local pcl =
        PveControllerLayer:New(
        getRootPos(),
        1,
        function()
            InfinityFrom = nil
            self.gameObject:SetActive(true)
        end,
        function()
            InfinityFrom = nil
            self:onBackHomeClick()
        end
    )
end

function InfinityControllerLayer:showStageInfo(b, stageId)
    self.go_stageInfo:SetActive(b)
    self.titleGo:SetActive(not b)
    self:showUpAndDown(not b)
    if b then
        InfinityFrom = stageId
        self:refreshStageInfo(stageId)
    else
        InfinityFrom = nil
    end
end

function InfinityControllerLayer:refreshStageInfo(stageId)
    local SJO = StageConfig.instance():getCfgWithId(stageId)
    self.tex_sTitle.text = SJO.name
    self.tex_sId.text = SJO.title
    self.tex_stageInfo.text = SJO.desc
    local cost = SJO.cost
    self.tex_cost.text = cost

    local finish1, finish2 = false, false

    if GBIns.infinityInfo then
        local nowInfinityLevelSid = (GBIns.infinityInfo.level or 0) + 20000
        if stageId < nowInfinityLevelSid then
            finish1 = true
        end
    end

    local st = GBIns:getStageWithSId(stageId)
    if st then
        finish2 = st.cond2 > 0
    end

    self.cond1:SetCond(finish1, SJO.WinRewards, StageCondConfig.instance():getCfgWithID(SJO.win_cond))
    self.cond2:SetCond(finish2, SJO.Cond1Rewards, StageCondConfig.instance():getCfgWithID(SJO.cond1))

    --敌人
    for i, v in ipairs(self.enemys) do
        v.gameObject:SetActive(false)
    end
    local count = #SJO.Npc
    if #SJO.Npc <= 4 then
        self.enemys2Root:SetActive(false)
    else
        self.enemys2Root:SetActive(true)
    end
    if count > 8 then
        count = 8
    end
    for i = 1, count do
        self.enemys[i].gameObject:SetActive(true)
        local hjo = UnitConfig.instance():getCfgWithId(SJO.Npc[i])
        if SJO.npc_lv == 255 then
            PveHeroItem:SetItem(self.enemys[i], hjo, GBLua.Instance().lv, hjo.skin, true)
        else
            PveHeroItem:SetItem(self.enemys[i], hjo, SJO.npc_lv, hjo.skin, true)
        end
    end

    --自己队伍
    self:refreshTeamInfo()

    for i = 1, #self.items do
        self.items[i].gameObject:SetActive(false)
        self.items2[i].gameObject:SetActive(false)
    end
end

function InfinityControllerLayer:refreshTeamInfo()
    local team = GBIns.cur_team
    self.tex_teamName.text = GBIns.teamnames[team]

    local team = GBIns:getCurTeam()

    for i = 1, 4 do
        local unitjo = UnitConfig.instance():getCfgWithId(team[i])
        local LV = 0
        if unitjo ~= nil then
            local Hero = GBIns:getHeroById(unitjo.id)
            LV = Hero.lv
        end
        PveHeroItem:SetItem(self.heros[i], unitjo, LV)
    end
end

function InfinityControllerLayer:Show(b)
    self.gameObject:SetActive(b)
    if b then
        --返回键注册
        DD:AddBackBtn(
            function()
                self:onBackClick()
            end
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function InfinityControllerLayer:onBackClick()
    destroy(self.gameObject)
    --删除一个返回键
    DD:DelOneBackBtn()
    self:onfinish()
end

function InfinityControllerLayer:onBackHomeClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    destroy(self.gameObject)
    self:onAllFinish()
end

function InfinityControllerLayer:onRuleClick()
    local RuleBox = RuleBoxLayer:New(getRootPos(), 16)
end

function InfinityControllerLayer:onLogBtnClick()
    self.logPanel:Show(true)
end

function InfinityControllerLayer:InfCptShow(b)
    self.InfCpt:SetActive(b)
end

function InfinityControllerLayer:onTeamClick()
    self:Show(false)
    local tl =
        TeamControllerLayer:New(
        getRootPos(),
        function()
            self:Show(true)
            self:refreshTeamInfo()
        end,
        function()
            self:onBackHomeClick()
        end,
        true
    )
end

function InfinityControllerLayer:OnStartClick()
    GBIns:startBattle(
        GBIns.cur_team,
        InfinityFrom,
        function(data)
            BattleData.pms = data
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function()
            -- body
        end,
        nil,
        nil,
        0
    )
end

return InfinityControllerLayer

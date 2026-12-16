local AsyncUI = require("Utils.AsyncUI")
local PraticePvpController = {
    frameCounter = 1800,
    lastMin = 61
}

PraticePvpController.__index = PraticePvpController

local LuaResManager = require("Utils.LuaResManager")

local PveHeroItem = import(".Pve.PveHeroItem")
local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local UnitDic = require "Config.UnitConfig"
local CurControllerLayer = import("ControllerLayer.CurControllerLayer")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local PortraitConfig = require "Config.PortraitConfig"

local WinPtRew = import("Config.data.WinPtRew")
local PvpShopController= require "ControllerLayer.PvpShopController"
local PvpEnemyItem = import(".PraticePvp.PvpEnemyItem")
local PraticePvpReady = import(".PraticePvp.PraticePvpReady")
local PraticePvpRecord = import(".PraticePvp.PraticePvpRecord")
local PraticePvpRankList = import(".PraticePvp.PraticePvpRankList")
local PraDailyBox = import(".PraticePvp.PraDailyBox")
local PraticePvpRewardList = import(".PraticePvp.PraticePvpRewardList")

local ItemDic = require "Config.ItemDic"
local GameConfig = import("Config.data.GameConfig")
local EventDispatcher = require("Common.EventDispatcher")
local ActiveConfig = import("Config.ActiveConfig")

function PraticePvpController:New(parentTransform, onfinished, onAllfinish, beforeInit, onloadcomplete)
    local self = {}
    setmetatable(self, PraticePvpController)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.beforeInit = beforeInit
    self._uiClass = PraticePvpController
    return AsyncUI.begin(self, "ControllerLayer.PraticePvpController", AsyncUI.pack(parentTransform, onfinished, onAllfinish, beforeInit), onloadcomplete)
end

function PraticePvpController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Pvp/PraticePvpController"
    }, oncomplete)
end

function PraticePvpController:afterpreload(parentTransform, onfinished, onAllfinish, beforeInit)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    self.beforeInit = beforeInit

    GBIns:getAsynPVPInfo(
        AsyncUI.action(function(data)
            self.AsynPVPInfo = data
            self:Init()
            -- self:AfertPullPvpRank()
        end, true, false),
        AsyncUI.action(function()
            logError("拉取匹配的敌人失败")
            self.onfinished()
        end, true, false)
    )

    return self

end

function PraticePvpController:Init()
    return AsyncUI.run(function()
    if self.beforeInit ~= nil then
        self.beforeInit()
    end

    LuaResManager:loadRes(
        "Pvp",
        "PraticePvpController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(self.parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
            copyBlackBorder(self.transform);
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    --Info
    self.info_name = self.transform:Find("Info/Name"):GetComponent("Text")
    self.info_title = self.transform:Find("Info/Title"):GetComponent("Text")

    self.info_lv = self.transform:Find("Info/Lv/lv"):GetComponent("Text")
    self.info_teamlv = self.transform:Find("Info/TeamLv/lv"):GetComponent("Text")
    self.info_score = self.transform:Find("Info/Score/score"):GetComponent("Text")

    self.HandblankIcon = self.transform:Find("Info/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Info/Head/handicon"):GetComponent("Image")



    --Tag页
    local trTag = self.transform:Find("menu/btns/Mask/List")
    local infoTags1 = MenuTagItem:SetItem(trTag:Find("TypeItems1").gameObject)
    local infoTags2 = MenuTagItem:SetItem(trTag:Find("TypeItems2").gameObject)
    local infoTags3 = MenuTagItem:SetItem(trTag:Find("TypeItems3").gameObject)
    local infoTags4 = MenuTagItem:SetItem(trTag:Find("TypeItems4").gameObject)
    infoTags1.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    infoTags2.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    infoTags3.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    infoTags4.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(4)
        end, true, false)
    )
    self.MenuTags = {}
    table.insert(self.MenuTags, infoTags1)
    table.insert(self.MenuTags, infoTags2)
    table.insert(self.MenuTags, infoTags3)
    table.insert(self.MenuTags, infoTags4)
    self.NowSelectTagIndex = 0

    --代币
    self.DaibiIcon = self.transform:Find("Battle/Items/icon"):GetComponent("Image")
    self.DaibiNum = self.transform:Find("Battle/Items/num"):GetComponent("Text")

    --战斗
    self.go_battle = self.transform:Find("Battle").gameObject

    self.pvpItems = {}
    for i = 1, 4 do
        local tr = self.transform:Find("Battle/PvpEnemyItem" .. i)
        local pi =
            PvpEnemyItem:New(
            tr,
            AsyncUI.action(function(item)
                self:ShowReady(true, item)
            end, true, false)
        )
        table.insert(self.pvpItems, pi)
    end

    local rewardsTr = self.go_battle.transform:Find("Rewards")
    self.rewSlider = rewardsTr:Find("Background/Time"):GetComponent("Slider")
    local rewardBack = rewardsTr:Find("Background")
    local boxTr = rewardsTr:Find("Background/NumRewardItem")
    boxTr.gameObject:SetActive(false)
    self.dailyPtNum = rewardBack:Find("num1"):GetComponent("Text")
    self.dailyBoxes = {}
    self.pts = {}
    self.startX = 4
    self.dailyLength = 640
    local maxPt = WinPtRew[#WinPtRew].cond
    self.maxDailyPt = maxPt
    for i, v in ipairs(WinPtRew) do
        local go = newObject(boxTr.gameObject)
        local box = PraDailyBox:New(go.transform, handler(self, self.refreshDailyReward))
        box:setItem(v)
        box.transform:SetParent(rewardBack)
        box.gameObject:SetActive(true)
        box.transform.localPosition = Vector3(self.startX + self.dailyLength * (v.cond / maxPt), 0, 0)
        box.transform.localScale = Vector3(1, 1, 1)
        table.insert(self.dailyBoxes, box)
        table.insert(self.pts, v.cond)
    end

    --挑战次数
    local leftCountTr = self.go_battle.transform:Find("LeftTimes")
    self.chanllengeNum = leftCountTr:Find("num"):GetComponent("Text")

    self.textRefreshTime = self.go_battle.transform:Find("refeshTex"):GetComponent("Text")
    local addBtn = leftCountTr:Find("addBtn"):GetComponent("JButton")
    addBtn:SetOnClickLuaCallback(handler(self, self.onAddCountClick))

    --记录
    self.go_record = self.transform:Find("Record").gameObject
    self.PvpRecord =
        PraticePvpRecord:New(
        self.go_record.transform,
        AsyncUI.action(function(enemy)
            self:OnRevengeClick(enemy)
        end, true, false)
    )

    --排名
    self.go_rank = self.transform:Find("Rank").gameObject
    self.RankList = PraticePvpRankList:New(self.go_rank.transform)

    --奖励
    self.go_reward = self.transform:Find("Reward").gameObject
    self.RewardList = PraticePvpRewardList:New(self.go_reward.transform)

    --准备
    self.go_ready = self.transform:Find("Ready").gameObject
    self.PvpReady =
        PraticePvpReady:New(
        self.go_ready.transform,
        AsyncUI.action(function()
            self:OnMaketeamClick()
        end, true, false)
    )
    self.go_ready:SetActive(false)

    --商店
    local shopBtn =
        self.transform:Find("Battle/shopBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            -- self:onShopBtnClick()
            self:onReformationClick()
        end, true, false)
    )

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
    self.RuleBtn = Util.FindChild(self.gameObject.transform,"RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onRuleBtnClick()
    end, true, false));
    

    self:Show(true)

    EventDispatcher.instance():dispatchEvent("OnAsynPVPUIShow");

    end)
end

function PraticePvpController:onReformationClick()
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
function PraticePvpController:onRuleBtnClick()

    TutoInfoBox:ShowMultiTutoImg({17,18,70},nil);

end


function PraticePvpController:onAddCountClick()
    if GBIns.asyncBuyCount >= GameConfig.AsyncPVP_Buy then
        PopBox:ShowPopID(20057)
        return
    end

    local costs = JS2Items(GameConfig.AsyncPVP_Cost)
    local cost = costs[GBIns.asyncBuyCount + 1]
    local onYesClick = AsyncUI.action(function()
        GBIns:buyChallengeCount(
            AsyncUI.action(function()
                self:refreshChanllengeNum()
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )
    end, true, false)

    local itemJo = ItemDic.instance():getItemCfgWithId(cost.id)
    if GBIns:isItemEnough(cost.id, cost.count) then
        PopTalkBox:ShowContentWithIdAndItemifno(10038, cost.count, itemJo.name, onYesClick)
    end
end

function PraticePvpController:onShopBtnClick( )
    return AsyncUI.run(function()

    --判断商店是否开启
    if not ActiveConfig:checkPvpShopOpen() then
        PopBox:ShowPopID(20066);
        do return end
    end


    local gl =
    AsyncUI.new(PvpShopController, self.parentTransform, AsyncUI.action(function()
        self:Show(true)
    end, true, false), AsyncUI.action(function()
        self:onBackHomeBtnClick()
    end, true, false), AsyncUI.action(function()
        self:Show(false)
    end, true, false));

    end)
end


function PraticePvpController:refreshDailyReward()
    local dailyPt = GBIns.dailyPt
    if dailyPt>self.maxDailyPt then
        dailyPt=self.maxDailyPt;
    end
    local per = dailyPt / self.maxDailyPt
    if table.indexOf(self.pts, dailyPt) then
        self.dailyPtNum.gameObject:SetActive(false)
    else
        self.dailyPtNum.gameObject:SetActive(true)
        self.dailyPtNum.text = dailyPt
        local pos = self.dailyPtNum.transform.localPosition
        self.dailyPtNum.transform.localPosition = Vector3(self.startX + self.dailyLength * per, pos.y, 0)
    end
    self.rewSlider.value = per
end

function PraticePvpController:refreshChanllengeNum()
    self.chanllengeNum.text = GBIns.chanllengeCount .. "/5"
end

function PraticePvpController:OnMaketeamClick()
    return AsyncUI.run(function()

    local tl =
        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
            self:MakeShow()
            self.PvpReady:RefeshMyTeam()
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), true)
    self:Show(false)

    end)
end

function PraticePvpController:OnRevengeClick(enemy)
    self.PvpReady:Show(true, true, enemy, self.AsynPVPInfo.score)
end

function PraticePvpController:ShowReady(b, item)
    if GBIns.chanllengeCount > 0 then
        self.PvpReady:Show(b, false, item, self.AsynPVPInfo.score)
    else
        PopBox:ShowPopID(20042)
    end
end

function PraticePvpController:RefeshInfo()
    --Info
    self.info_name.text = GBIns.nickname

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
    self.info_teamlv.text = GBIns.lv
    self.info_score.text = self.AsynPVPInfo.score




    --队伍等级
    self:RefeshTeamInfo()

    --当前可以挑战的人
    local enemy = self.AsynPVPInfo.enemys
    for i = 1, 4 do
        self.pvpItems[i]:SetItem(enemy[i])
    end

    --奖励
    self.RewardList:SetItems()

    --代币

    local itjo = ItemDic.instance():getItemCfgWithId(211)
    self.DaibiIcon.sprite = DD.SkillAtlas[itjo.icon]
    local num2 = 0
    local it = GBIns.items["211"]
    if it ~= nil then
        num2 = it
    end
    self.DaibiNum.text = num2
end

function PraticePvpController:MakeShow()
    self.gameObject:SetActive(true)
    --队伍等级
    self:RefeshTeamInfo()
    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:onBackBtnClick()
    end, true, false));
end
function PraticePvpController:Show(bool, doUpdate)
    self.gameObject:SetActive(bool)
    if bool then
        self:RefeshTitle()
        self:RefeshInfo()
        self:refreshDailyReward()
        self:refreshChanllengeNum()
        if not doUpdate then
            self:MakeSelect(1)
        end
    end
    if not (bool) then
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onBackBtnClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function PraticePvpController:RefeshTeamInfo()
    --队伍等级
    --礼装
    local totalDressLv = 0
    --队伍
    local totalTeamLv = 0
    local teamid = GBIns.cur_team
    local team = GBIns:getCurTeam()
    for i = 1, 4 do
        local unitjo = UnitDic.instance():getCfgWithId(team[i])
        local hero = GBIns:getHeroById(team[i])
        local lv = 0
        if hero ~= nil then
            lv = hero.lv
            local EDressID = hero["did" .. teamid]
            if EDressID ~= nil then
                local dress = GBIns:getDressById(EDressID)
                totalDressLv = totalDressLv + dress.lv
            end
        end
        totalTeamLv = totalTeamLv + lv
    end
    local tlv = math.ceil((totalDressLv * 0.3 + totalTeamLv * 0.7) * 0.25)
    self.info_teamlv.text = tlv
end

function PraticePvpController:onBackBtnClick()
    self:Show(false)
    if self.tw_matchTxt ~= nil then
        self.tw_matchTxt:Kill()
    end
    if self.tw_matchLine ~= nil then
        self.tw_matchLine:Kill()
    end
    destroy(self.gameObject)
    self:onfinished()
end

function PraticePvpController:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    if self.tw_matchTxt ~= nil then
        self.tw_matchTxt:Kill()
    end
    if self.tw_matchLine ~= nil then
        self.tw_matchLine:Kill()
    end
    destroy(self.gameObject)
    self:onAllfinish()
end

--Tag页切换
function PraticePvpController:MakeSelect(index)
    if self.NowSelectTagIndex == index then
        return
    end

    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    --self.Cur:RefeshTitle()

    self.go_battle:SetActive(false)
    self.go_record:SetActive(false)
    self.go_rank:SetActive(false)
    self.go_reward:SetActive(false)

    if index == 1 then
        self.go_battle:SetActive(true)
    elseif index == 2 then
        if not self.recordInited then
            --历史记录
            GBIns:getAsyncPVPRecord(
                AsyncUI.action(function(data)
                    self.recordInited = true
                    self.PvpRecord:SetItems(data)
                    self.go_record:SetActive(true)
                end, true, false),
                AsyncUI.action(function()
                    logError("获取录像失败")
                end, true, false)
            )
        else
            self.go_record:SetActive(true)
        end
    elseif index == 3 then
        if not self.rankInited then
            --排行榜
            GBIns:getAsyncPVPRank(
                1,
                AsyncUI.action(function(data)
                    self.rankInited = true
                    self.RankList:SetItems(data)
                    self.go_rank:SetActive(true)
                end, true, false),
                AsyncUI.action(function()
                    logError("获取排行失败")
                end, true, false)
            )
        else
            self.go_rank:SetActive(true)
        end
    elseif index == 4 then
        self.go_reward:SetActive(true)
    end

    self.NowSelectTagIndex = index
end

--刷新标题栏
function PraticePvpController:RefeshTitle()
    -- self.title:refreshTitle()
end

function PraticePvpController:onDestroy()
end

function PraticePvpController:onUpdate()
    if GBIns and self.frameCounter >= 500 then
        self.frameCounter = 0
        local now = GBIns:GetServerTime()
        local left = GBIns.nextAsyRefreshStamp - now
        if left > 0 then
            local minute = math.floor((left % 3600) / 60)
            if minute ~= self.lastMin then
                self.lastMin = minute
                self.textRefreshTime.text =string.format( GetUITransTex(10667),tostring(minute) )
            end
        else
            GBIns:getAsynPVPInfo(
                AsyncUI.action(function(data)
                    self.AsynPVPInfo = data
                    self:Show(true, true)
                    -- self:AfertPullPvpRank()
                end, true, false),
                AsyncUI.action(function()
                end, true, false)
            )
        end
    else
        self.frameCounter = self.frameCounter + 1
    end
end


AsyncUI.install(PraticePvpController, "ControllerLayer.PraticePvpController", 5, true)
return PraticePvpController

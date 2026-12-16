local AsyncUI = require("Utils.AsyncUI")
local MainScene = {}
local GBLua = require("Entity.GBLua")

local StoryScene = require "RetimeEngine.StoryScene"

local LetterBox = import("ControllerLayer.TwoStageBox.LetterBox")
local LoadingViewLayer = require "Common.LoadingViewLayer"
local EventControllerLayer = require "ControllerLayer.EventControllerLayer"
local BagControllerLayer = require "ControllerLayer.BagControllerLayer"
local DropShopControllerLayer = require "ControllerLayer.DropShopControllerLayer"
local PveControllerLayer = require "ControllerLayer.PveControllerLayer"
local UpgradeControllerLayer = require "ControllerLayer.UpgradeControllerLayer"
local QuestControllerLayer = require "ControllerLayer.QuestControllerLayer"
local LvUpTaskControllerLayer = require "ControllerLayer.LvUpTaskControllerLayer"
local EmailControllerLayer = require "ControllerLayer.EmailControllerLayer"
local GuideControllerLayer = require "ControllerLayer.GuideControllerLayer"
local FriendControllerLayer = require "ControllerLayer.FriendControllerLayer"
local NewShopControllerLayer = require "ControllerLayer.NewShopControllerLayer"
local ShopControllerLayer = require "ControllerLayer.ShopControllerLayer"
local TeamControllerLayer = require "ControllerLayer.TeamControllerLayer"
local GachaControllerLayer = require "ControllerLayer.GachaControllerLayer"
local GachaController2Layer = require "ControllerLayer.GachaController2Layer"
local InfoControllerLayer = require "ControllerLayer.InfoControllerLayer"
local DormControllerLayer = require "ControllerLayer.DormControllerLayer"
local CashControllerLayer = require "ControllerLayer.CashControllerLayer"
local SpecialCommandLayer = require "ControllerLayer.SpecialCommandLayer"
local FetterControllerLayer = require "ControllerLayer.FetterControllerLayer"
local StoneControllerLayer = require "ControllerLayer.StoneControllerLayer"
local BathroomControllerLayer = require "ControllerLayer.BathroomControllerLayer"
local BaseControllerLayer = require "ControllerLayer.BaseControllerLayer"
local InquiryControllerLayer = require "ControllerLayer.InquiryControllerLayer"
local SignControllerLayer = require "ControllerLayer.SignControllerLayer"
local NewSignControllerLayer = require "ControllerLayer.NewSignControllerLayer"
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
local NoviceEventControllerLayer = require "ControllerLayer.NoviceEventControllerLayer"
local ReformationControlleLayer = import("ControllerLayer.ReformationControlleLayer")
local WeeklyTaskControllerLayer = import("ControllerLayer.WeeklyTaskControllerLayer")
local InfinityControllerLayer = import("ControllerLayer.InfinityControllerLayer")
local GuildControllerLayer = import("ControllerLayer.GuildControllerLayer")
local RealtimePvpController = require "ControllerLayer.RealtimePvpController"
local SignBox = require "ControllerLayer.SignBox"
local GameConfig = require("Common.GameConfig")
local DontDestroy = import(".DontDestroy")
local EventDispatcher = require("Common.EventDispatcher")
local CommonListener = require("Common.CommonListener")
local BattleData = require "Scenes.BattleScene.BattleData"
local TeamExpConfig = require "Config.TeamExpConfig"
local QuestConfig = require "Config.QuestConfig"
local RoleCvDic = require "Config.RoleCvConfig"
local PortraitConfig = require "Config.PortraitConfig"
local GGameConfig = require "Config.data.GameConfig"
local StoryControllerLayer = require("ControllerLayer.StoryControllerLayer")
local QuestJODic = require "Config.QuestConfig"
local ActiveConfig = import("Config.ActiveConfig")
local TutoConfig = require "Config.TutoConfig"
local WebSocket = require("Utils.WebSocket")
local StoryScene = require("RetimeEngine.StoryScene")
local AppointmentBox = import("ControllerLayer.TwoStageBox.AppointmentBox")
local ConditionGiftBox = import("ControllerLayer.TwoStageBox.ConditionGiftBox")
local PageView = import("ControllerLayer.Common.PageView")
--local NextPvpBox  = import("ControllerLayer.RealtimePvp.PvpPlayerItem")
MainScene.__index = MainScene

local BossBattleControllerLayer = require "ControllerLayer.BossBattleControllerLayer"
local LuaResManager = require("Utils.LuaResManager")
local SDKManager = require("Utils.SDKManager")

local TutoLayer = import("ControllerLayer.TutoLayer")
local SoundUtil = import("Utils.SoundUtil")

function MainScene:New(onloadcomplete)
    local self = {}
    setmetatable(self, MainScene)

    self._uiClass = MainScene
    return AsyncUI.begin(self, "Scenes.MainScene", AsyncUI.pack(), onloadcomplete)
end

function MainScene:preload(oncomplete)
    AsyncUI.preload(self, {
        AsyncUI.atlas("atlas"),
        AsyncUI.atlas("heroatlas"),
        AsyncUI.atlas("skillatlas"),
        "UI/Base/BaseController",
        "UI/Cover/blankborder",
        "UI/Cur/CurController",
        "UI/Gacha/GachaController",
        "UI/Pve/PveController",
        "UI/TwoStage/BlackUI",
        "UI/TwoStage/BulletinBox",
        "UI/TwoStage/FinishBox",
        "UI/TwoStage/FriendPvpPopBox",
        "UI/TwoStage/InfoBox",
        "UI/TwoStage/PopBox",
        "UI/TwoStage/PopRewardBox",
        "UI/TwoStage/PopTalkBox",
        "UI/TwoStage/PvpWaitRoom",
        "UI/TwoStage/RealPvpBox",
        "UI/TwoStage/ShopBox",
        "UI/TwoStage/SkillInfo",
        "UI/TwoStage/TutoInfoBox",
        "UI/TwoStage/TutoInfoBoxNew",
        "UI/click/dianji",
        "UI/home/HomeController",
        "UI/home/eventBanner",
        "UI/loadingview/LoadingView",
        "UI/tuto_c/Tuto",
        "UI/tuto_handcamera/tuto_handcamera"
    }, oncomplete)
end

function MainScene:afterpreload()
    --[[if GameObject.Find("HomeController(Clone)") ~= nil then
        return;
    end]]
    LOCK_SCROLL_NUM = 0

    self.commonListener = CommonListener:New(self.transform)

    UnityEngine.Time.timeScale = 1
    LG.GB.LockUINum = 0
    self.LOCK_UIBUTTON = 0
    AsyncUI.instance(TutoLayer, "instance", false, GameObject.Find("CVS").transform)
    TutoBox:setCurrentScene("MainScene")


    AsyncUI.instance(DontDestroy, "instance", false):resetUICam()
    self.CVS3D = GameObject.Find("3DCVS").transform
    local ld = self.CVS3D.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onMainSceneUpdate))
    self.root = self.CVS3D
    self.uiroot = getRootPos()
    self.frameCount = 59
    self.inRequest = false

    self.isHaveTuto = false
    
    self.clickTime = os.time()
    -- if TO_MAIN_COUNT > 1 then
        -- local extraStr = {"Before", "After"}
        -- local index = TO_MAIN_COUNT + 1
        -- snapshotMemory(TO_MAIN_COUNT, "BattleScene")
    -- end

    -- if TO_MAIN_COUNT % 2 == 0 then
    --     compareSnapshot(TO_MAIN_COUNT)
    -- end
    -- TO_MAIN_COUNT = TO_MAIN_COUNT + 1

    AsyncUI.await(function(done)
        self:checkTotuBeforeInit(AsyncUI.action(function()
            self:init()
            self:checkTotuAfterInit()
            done()
        end, true, false))
    end)


    return self --返回自身

end

function MainScene:onMainSceneUpdate()
    if self.update_rect ~= nil then
        self.update_rect.horizontalNormalizedPosition = self.update_rect.horizontalNormalizedPosition + (1 - self.update_rect.horizontalNormalizedPosition) / 10
    end

    if self.red_point_fight ~= nil and GBIns and GBIns:isShowingPveRedPoint() then
        self.red_point_fight.gameObject:SetActive(true)
    end

    --[[ 第二页红点功能先隐藏
    if self.red_point_arrow2 ~= nil then

        if GBIns and GBIns:getLv() >= SYSLOCK["friend"]  then
            if GBIns and (GBIns.friend_apply) then
                self.red_point_arrow2.gameObject:SetActive(true);
            else    
                self.red_point_arrow2.gameObject:SetActive(false);
            end

            --友情点满了就不显示红点
            if GBIns.daily_fship_point~= nil and  GGameConfig.max_friendpt > GBIns.daily_fship_point then
                self.red_point_arrow2.gameObject:SetActive(false);
            end
            
        end
    end

    ]]
    if self.red_point_team ~= nil then
        if GBIns and GBIns:isShowingTeamRedPoint() then
            self.red_point_team.gameObject:SetActive(true)
        else
            self.red_point_team.gameObject:SetActive(false)
        end
    end
    if self.go_friendPoint ~= nil then
        if GBIns and GBIns:getLv() >= SYSLOCK["friend"] then
            if GBIns then
                self.go_friendPoint:SetActive(GBIns.friend_apply)
                if GGameConfig.max_friendpt <= GBIns.daily_fship_point then
                    self.go_friendPoint:SetActive(false)
                end
            end
        end
    end

    if self.condGiftId ~= nil then
        if GBIns then
            local endTime = GBIns:getCondGiftEndTime()
            local now = GBIns:GetServerTime()
            local left = endTime - now
            local rs = timestamp2Common(left)
            local str = ""
            str = formatNum(rs.hour) .. ":" .. formatNum(rs.minute) .. ":" .. formatNum(rs.second)
            if str ~= self.giftTimeTxt.text then
                self.giftTimeTxt.text = str
            end
        end
    end

    local now = GBIns:getServerDateStamp()

    if isENChannel() and now ~= self.lastServerTimeStamp and self.serverTimeTxt then
        self.lastServerTimeStamp = now
        self.serverTimeTxt.text = os.date("%H:%M:%S", self.lastServerTimeStamp)
    end

    if self.frameCount >= 10 then
        -- ]]
        self.frameCount = 0
        if not self.inRequest then
            -- [[
            local loginTime = GBIns.loginTime + GBIns.timeZoneD
            local nowDay = timeStampToDay(now)
            local loginDay = timeStampToDay(loginTime)
            if nowDay ~= loginDay then
                self.inRequest = true
                GBIns:offline()

                GBIns:login(
                    {account = GBIns.account, password = GBIns.password, pre_succ = 1},
                    AsyncUI.action(function()
                        self:checkScene()
                        if self.isHaveTuto == false and self.gameObject.activeSelf == true then
                            self:checkTotuAfterInit()
                        end
                        self.inRequest = false
                        EventDispatcher.instance():dispatchEvent("onSigleQuestChange")
                        EventDispatcher.instance():dispatchEvent("onPayRefeshUI")
                    end, true, false),
                    AsyncUI.action(function()
                    end, true, false),
                    GBIns.sdk_data
                )
            end
        end
    else
        self.frameCount = self.frameCount + 1
    end
end

function MainScene:checkTotuBeforeInit(onend)
    --关卡教程
    if GBIns:isRunningStartingBattle() then
        --if false then
        --CHECK POINT 71
        SDKManager.instance():TrackEvent({event = "gameevent_71"})
        self:startStartBattle()
    else
        onend()
    end
end

function MainScene:clearBattleJump()
    BattleSceneFrom = nil
    FavorFrom = nil
    InfinityFrom = nil
    GBIns.repeatReward = nil
end

function MainScene:checkTotuAfterInit()
    return AsyncUI.run(function()
    DD.IsHaveTuto = true
    if not GBIns:isTutoEnd("Chest") then
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startGachaTuto()
    elseif GBIns:isRunningTeamTutorial() then
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startTeamTutorial()
    elseif GBIns:isRunningBattleTuto() then
        self.isHaveTuto = true
        self:clearBattleJump()
        --print('开启战斗关卡');
        self:startBattleTuto()
    elseif GBIns:isRunningQuestTuto() then --任务教程
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startQuestTuto()
    elseif GBIns:isRunningMix() then --合成依依
        --3号位上阵
        self.isHaveTuto = true
        print("合成依依 教程")
        self:clearBattleJump()
        self:startMixHeroTuto()
    elseif GBIns:isRunningTeam3Edit() then
        --第二关
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startTeam3EditTuto()
    elseif GBIns:isRunningStage2() then
        --角色升级
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startBattleTutoStage2()
    elseif GBIns:isRunningRoleLvupTuto() then
        --新兵考核
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startRoleLvupTuto()
    elseif GBIns:isRunningXingbingTuto() then
        --纪年升级教程
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startXingbingTuto()
    elseif GBIns:isRunningDressLvup() then
        --天赋教程
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startDressLvupTuto()
    elseif GBIns:isRunningTalent() then
        --基地教程
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startTalentTuto()
    elseif GBIns:isRunningBase() then
        --基地教程
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startBaseTuto()
    elseif GBIns:isRunningBaseCommandCenter() then
        --浴室，宿舍教程
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startBaseTutoCommandCenter()
    elseif GBIns:isRunningRoom() then
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startRoomTuto()
    elseif GBIns:isRunningRestaurant() then
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startRestaurant()
    elseif GBIns:isRunningExplore() then
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startDCQuest()
    elseif GBIns:isRunningEndlessStage() then
        --会客室教程
        --[[
    elseif GBIns:isRunninParlorRoom() then
        BattleSceneFrom = nil
        self:startParlorTuto();
    ]]
        --每日行动
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startEndlessStageTuto()
    elseif GBIns:isRunningDailyAction() then
        --异步pvp
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startDailyTutoAction()
    elseif GBIns:isRunningAsyncPVP() then
        --同步pvp
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startAsyncTuto()
    elseif GBIns:isRunningRealPVP() then
        --爬塔教程
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startRealTuto()
    elseif GBIns:isRunningTower() then
        self.isHaveTuto = true
        self:clearBattleJump()
        self:startTowerTuto()
    elseif not GBIns:isCreateRoleSignToday() then
        self:clearBattleJump()
        AsyncUI.new(SignBox, getRootPos(), AsyncUI.action(function()
                self:refreshEventBanner()
                self:checkTotuAfterInit()
            end, true, false), true)
    elseif not GBIns:isEventSignToday() then
        self:clearBattleJump()
        AsyncUI.new(SignBox, getRootPos(), AsyncUI.action(function()
                self:checkTotuAfterInit()
            end, true, false))
    elseif GBIns:isMothSignEnable() then
        self:clearBattleJump()
        self:OpenSign(
            AsyncUI.action(function()
                self:checkTotuAfterInit()
            end, true, false)
        )
    elseif GBIns:isSpecialLetterEnable() then
        self:clearBattleJump()
        self:OpenSpecialLetter(
            AsyncUI.action(function()
                self:checkTotuAfterInit()
            end, true, false)
        )
    elseif GBIns:isRunningSubGift() then
        self:clearBattleJump()
        AsyncUI.new(AppointmentBox, getRootPos(), AsyncUI.action(function()
                --请求
                GBIns:getSubscribeGiftRewards(
                    AsyncUI.action(function()
                        self:checkTotuAfterInit()
                    end, true, false),
                    AsyncUI.action(function()
                        GBIns.subscribe_gift = 1
                    end, true, false)
                )
            end, true, false))
    --[[
    elseif GBIns:isRunningGuildTuto() then
        --教程问卷调查
        self.isHaveTuto = true
        self:clearBattleJump()

        self:startGuildTuto()
    elseif GBIns:isRunningSurveyTuto() then
        GBIns:saveTuto(
            "TutoSurvey1",
            function()
            end,
            1
        )
        SDKManager.instance():showServeyUrl("https://surveys.games.wanmei.com/survey/MnqaQr")
    elseif GBIns:isRunningSurveyCreate() then
        GBIns:saveTuto(
            "TutoSurvey2",
            function()
            end,
            1
        )
        SDKManager.instance():showServeyUrl("https://surveys.games.wanmei.com/survey/rAJbqy")
    elseif GBIns:isRunningSurveyCreate2() then
        GBIns:saveTuto(
            "TutoSurvey3",
            function()
            end,
            1
        )
        SDKManager.instance():showServeyUrl("https://surveys.games.wanmei.com/survey/Mfi6Jn")
    ]]
    else
        DD.IsHaveTuto = false
        --检测跳转
        FinishBox:openMe()
        self.isHaveTuto = false
        self:checkJump()
    end

    end)
end

--工会教程
function MainScene:startGuildTuto()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(301)
    TutoBox:ShowCfg(cfg)

    self:enableJButton("3DCVS/HomeController(Clone)/otherMenu/btns/Tag1/GuildBtn", handler(self, self.afterGuildClick))
end

function MainScene:afterGuildClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.2,
        AsyncUI.action(function()
            local cfg = TutoConfig.instance():getCfgWithId(302)
            TutoBox:ShowCfg(cfg)

            TutoBox:setBlankEvent(
                AsyncUI.action(function()
                    --self:enableAllJButton();
                    TutoBox:CloseAllTuto()

                    GBIns:saveTuto(
                        "guild",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        1
                    )
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:startTowerTuto()
    self:startBattleTuto()
end

function MainScene:startRealTuto()
    self:startBattleTuto()
end

function MainScene:startAsyncTuto()
    self:startBattleTuto()
end

--每日行动教程
function MainScene:startDailyTutoAction()
    self:startBattleTuto()
end

function MainScene:startBaseTuto()
    return AsyncUI.run(function()

    AsyncUI.new(StoryScene, getRootPos(), "tutorial/BaseTuto/BaseTuto", AsyncUI.action(function()
            self:Show(true)

            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(401)

            local obj_name = "3DCVS/HomeController(Clone)/btnBg/DormBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject

            TutoBox:ShowCfg(cfg, mask_obj, "MainScene")
            self:enableJButton(obj_name, handler(self, self.afterTutoBaseClick))
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:startBaseTutoCommandCenter()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(400)
    TutoBox:ShowCfg(cfg)

    TutoBox:setBlankEvent(
        AsyncUI.action(function()
            local cfg = TutoConfig.instance():getCfgWithId(401)

            local obj_name = "3DCVS/HomeController(Clone)/btnBg/DormBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject

            TutoBox:ShowCfg(cfg, mask_obj, "MainScene")
            self:enableJButton(obj_name, handler(self, self.startCommandCenterTuto))
        end, true, false)
    )
end

--点击基地
function MainScene:afterTutoBaseClick()
    self:enableAllJButton()

    self:delayRunNextTuto(
        0.01,
        AsyncUI.action(function()
            local scroll_name = "CVS/BaseController(Clone)/Panel"
            local scroll_obj = GameObject.Find(scroll_name).gameObject
            local scroll_rect = scroll_obj:GetComponent("ScrollRect")

            Util.SetMonoState(scroll_rect, false)
        end, true, false)
    )
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()

            local obj_name = "CVS/BaseController(Clone)/Panel/bg/ParlorBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject

            local cfg = TutoConfig.instance():getCfgWithId(402)
            TutoBox:ShowCfg(cfg, mask_obj)

            self:enableJButton(obj_name .. "/sysLock", handler(self, self.afterTutoBaseActiveClick))
        end, true, false)
    )
end

function MainScene:afterTutoBaseActiveClick()
    TutoBox:CloseAllTuto()

    local scroll_name = "CVS/BaseController(Clone)/Panel"
    local scroll_obj = GameObject.Find(scroll_name).gameObject
    if scroll_obj then
        local scroll_rect = scroll_obj:GetComponent("ScrollRect")

        Util.SetMonoState(scroll_rect, true)
    end

    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()

            local obj_name = "CVS/BaseController(Clone)/OpenFacilitiesBox(Clone)/confirmBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject

            local cfg = TutoConfig.instance():getCfgWithId(403)
            TutoBox:ShowCfg(cfg, mask_obj)

            --OnNewBuildMsg
            self.newbuild_handler = EventDispatcher.instance():addEvent("OnNewBuildMsg", handler(self, self.OnNewBuildTutoEnd))
            self:enableJButton(
                obj_name,
                AsyncUI.action(function()
                    TutoBox:CloseAllTuto()
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:OnNewBuildTutoEnd()
    EventDispatcher.instance():removeEvent("OnNewBuildMsg", self.newbuild_handler)
    self:startCommandCenterTuto()
end

function MainScene:startCommandCenterTuto()
    TutoBox:CloseAllTuto()
    self:enableAllJButton()
    self:delayRunNextTuto(
        0.01,
        AsyncUI.action(function()
            local scroll_name = "CVS/BaseController(Clone)/Panel"
            local scroll_obj = GameObject.Find(scroll_name).gameObject
            local scroll_rect = scroll_obj:GetComponent("ScrollRect")

            Util.SetMonoState(scroll_rect, false)
        end, true, false)
    )

    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()

            local obj_name = "CVS/BaseController(Clone)/Panel/bg/ParlorBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject

            local cfg = TutoConfig.instance():getCfgWithId(404)
            TutoBox:ShowCfg(cfg, mask_obj)

            self.OnParlorRoomInitedMsgHandler = EventDispatcher.instance():addEvent("OnParlorRoomInitedMsg", handler(self, self.startCommandCenterTutoAfterInited))

            self:enableJButton(obj_name, handler(self, self.startCommandCenterTutoClick))
        end, true, false)
    )
end

function MainScene:startCommandCenterTutoClick()
    TutoBox:CloseAllTuto()

    local scroll_name = "CVS/BaseController(Clone)/Panel"
    local scroll_obj = GameObject.Find(scroll_name).gameObject
    if scroll_obj then
        local scroll_rect = scroll_obj:GetComponent("ScrollRect")

        Util.SetMonoState(scroll_rect, true)
    end
end

function MainScene:startCommandCenterTutoAfterInited(obj)
    EventDispatcher.instance():removeEvent("OnParlorRoomInitedMsg", self.OnParlorRoomInitedMsgHandler)
    local room_info = json.decode(obj.room_info)

    self.parlor_tuto_root = GameObject.Find("ParlorControllerLayer(Clone)/PopCVS").transform
    self.parlor_tuto_rootcvs = GameObject.Find("ParlorControllerLayer(Clone)/CVS").transform

    if #room_info[1].heros > 0 then
        self:delayRunNextTuto(
            1,
            AsyncUI.action(function()
                self:disableAllJButton(self.parlor_tuto_root)
                self:disableAllJButton(self.parlor_tuto_rootcvs)

                local cfg = TutoConfig.instance():getCfgWithId(411)
                TutoBox:ShowCfg(cfg)

                self:enableJButton(
                    "ParlorControllerLayer(Clone)/CVS/title/backBtn",
                    AsyncUI.action(function()
                        TutoBox:CloseAllTuto()

                        self:onCommandCenterTutoEnd()
                    end, true, false)
                )
            end, true, false)
        )
    else
        self:delayRunNextTuto(
            0.5,
            AsyncUI.action(function()
                local obj_name = "ParlorControllerLayer(Clone)/CVS/btnbg/btnInfo"
                local mask_obj = GameObject.Find(obj_name).gameObject

                local cfg = TutoConfig.instance():getCfgWithId(405)
                --TutoBox:ShowCfg(cfg,mask_obj  );
                local uicamera = DD.UICam.enabled
                DD.UICam.enabled = true

                TutoBox:ShowCfg(cfg)

                TutoBox:setBlankEvent(
                    AsyncUI.action(function()
                        --self:enableAllJButton();
                        --TutoBox:CloseAllTuto();

                        cfg = TutoConfig.instance():getCfgWithId(406)
                        TutoBox:ShowCfg(cfg)

                        self:disableAllJButton(self.parlor_tuto_root)
                        self:disableAllJButton(self.parlor_tuto_rootcvs)

                        self:enableJButton(
                            "ParlorControllerLayer(Clone)/CVS/btnbg/btnMgr",
                            AsyncUI.action(function()
                                self:enableAllJButton(self.parlor_tuto_root)
                                self:enableAllJButton(self.parlor_tuto_rootcvs)

                                TutoBox:CloseAllTuto()
                                DD.UICam.enabled = uicamera
                                self:startHeroupTuto()
                            end, true, false)
                        )
                    end, true, false)
                )
            end, true, false)
        )
    end
end

function MainScene:startHeroupTuto()
    local uicameraenabled = DD.UICam.enabled
    local uicameradept = DD.UICam.depth
    DD.UICam.enabled = true
    DD.UICam.depth = 7

    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self.tuto_parlor_closebtn = GameObject.Find("ParlorControllerLayer(Clone)/PopCVS/manager/page1/cover").gameObject:GetComponent(typeof(LG.JButton))
            local cfg = TutoConfig.instance():getCfgWithId(407)
            TutoBox:ShowCfg(cfg)
            --ParlorControllerLayer(Clone)
            self:disableAllJButton(self.parlor_tuto_root)
            self:disableAllJButton(self.parlor_tuto_rootcvs)

            self:enableJButton(
                "ParlorControllerLayer(Clone)/PopCVS/manager/page1/Scroll/Mask/List/0",
                AsyncUI.action(function()
                    TutoBox:CloseAllTuto()

                    self:enableAllJButton(self.parlor_tuto_root)
                    self:enableAllJButton(self.parlor_tuto_rootcvs)

                    self:delayRunNextTuto(
                        0.5,
                        AsyncUI.action(function()
                            self:disableAllJButton(self.parlor_tuto_root)
                            self:disableAllJButton(self.parlor_tuto_rootcvs)

                            local cfg = TutoConfig.instance():getCfgWithId(408)
                            TutoBox:ShowCfg(cfg)

                            self:enableJButton(
                                "ParlorControllerLayer(Clone)/PopCVS/manager/page2/Scroll/Mask/List/0",
                                AsyncUI.action(function()
                                    --self:enableAllJButton(self.parlor_tuto_root)
                                    --self:enableAllJButton(self.parlor_tuto_rootcvs);
                                    local cfg = TutoConfig.instance():getCfgWithId(409)
                                    TutoBox:ShowCfg(cfg)

                                    self:enableJButton(
                                        "ParlorControllerLayer(Clone)/PopCVS/manager/page2/Scroll/Mask/List/1",
                                        AsyncUI.action(function()
                                            self:disableAllJButton(self.parlor_tuto_root)
                                            self:disableAllJButton(self.parlor_tuto_rootcvs)
                                            TutoBox:CloseAllTuto()

                                            self:delayRunNextTuto(
                                                0.5,
                                                AsyncUI.action(function()
                                                    local cfg = TutoConfig.instance():getCfgWithId(410)
                                                    TutoBox:ShowCfg(cfg)
                                                    self:enableJButton(
                                                        "ParlorControllerLayer(Clone)/PopCVS/manager/page2/btnconfirm",
                                                        AsyncUI.action(function()
                                                            TutoBox:CloseAllTuto()
                                                            self:enableAllJButton(self.parlor_tuto_root)
                                                            self:enableAllJButton(self.parlor_tuto_rootcvs)

                                                            self.OnPlaceBuildRoomHerosEndHandler =
                                                                EventDispatcher.instance():addEvent(
                                                                "OnPlaceBuildRoomHerosEnd",
                                                                AsyncUI.action(function()
                                                                    EventDispatcher.instance():removeEvent("OnPlaceBuildRoomHerosEnd", self.OnPlaceBuildRoomHerosEndHandler)
                                                                    self.tuto_parlor_closebtn:InvokeOnclick()

                                                                    --local uicameraenabled = DD.UICam.enabled
                                                                    --local uicameradept = DD.UICam.depth

                                                                    self:delayRunNextTuto(
                                                                        1,
                                                                        AsyncUI.action(function()
                                                                            self:disableAllJButton(self.parlor_tuto_root)
                                                                            self:disableAllJButton(self.parlor_tuto_rootcvs)

                                                                            local cfg = TutoConfig.instance():getCfgWithId(411)
                                                                            TutoBox:ShowCfg(cfg)

                                                                            self:enableJButton(
                                                                                "ParlorControllerLayer(Clone)/CVS/title/backBtn",
                                                                                AsyncUI.action(function()
                                                                                    TutoBox:CloseAllTuto()

                                                                                    self:onCommandCenterTutoEnd()
                                                                                end, true, false)
                                                                            )
                                                                        end, true, false)
                                                                    )
                                                                end, true, false)
                                                            )

                                                            --OnPlaceBuildRoomHerosEnd self.tuto_parlor_closebtn
                                                        end, true, false)
                                                    )
                                                end, true, false)
                                            )
                                        end, true, false)
                                    )
                                end, true, false)
                            )
                        end, true, false)
                    )
                    --DD.UICam.enabled = uicamera
                    --self:startHeroupTuto()
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:onCommandCenterTutoEnd()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            --self:enableAllJButton();

            local obj_name = "CVS/BaseController(Clone)/btnCVS/btnInfo"
            local mask_obj = GameObject.Find(obj_name).gameObject

            local cfg = TutoConfig.instance():getCfgWithId(412)
            TutoBox:ShowCfg(cfg, mask_obj)

            TutoBox:setBlankEvent(
                AsyncUI.action(function()
                    local obj_name = "CVS/BaseController(Clone)/btnCVS/btnFriend"
                    local mask_obj = GameObject.Find(obj_name).gameObject

                    local cfg = TutoConfig.instance():getCfgWithId(413)
                    TutoBox:ShowCfg(cfg, mask_obj)

                    TutoBox:setBlankEvent(
                        AsyncUI.action(function()
                            local cfg = TutoConfig.instance():getCfgWithId(417)
                            TutoBox:showTalkWithCfg(cfg)

                            TutoBox:setBlankEvent(
                                AsyncUI.action(function()
                                    --BathBtn EntrustBtn DormBtn GuideBtn TradeBtn
                                    local obj_name = "CVS/BaseController(Clone)/Panel/bg/ParlorBtn"
                                    local mask_obj = GameObject.Find(obj_name).gameObject

                                    local cfg = TutoConfig.instance():getCfgWithId(414)
                                    --TutoBox:ShowCfg(cfg,mask_obj );
                                    TutoBox:ShowCfg(cfg, mask_obj.gameObject)
                                    TutoBox:highLightMaskObj(cfg, GameObject.Find("CVS/BaseController(Clone)/Panel/bg/BathBtn").gameObject)
                                    TutoBox:highLightMaskObj(cfg, GameObject.Find("CVS/BaseController(Clone)/Panel/bg/EntrustBtn").gameObject)
                                    TutoBox:highLightMaskObj(cfg, GameObject.Find("CVS/BaseController(Clone)/Panel/bg/DormBtn").gameObject)
                                    TutoBox:highLightMaskObj(cfg, GameObject.Find("CVS/BaseController(Clone)/Panel/bg/GuideBtn").gameObject)
                                    TutoBox:highLightMaskObj(cfg, GameObject.Find("CVS/BaseController(Clone)/Panel/bg/TradeBtn").gameObject)

                                    self:disableAllJButton()
                                    --[[TutoBox:ShowCfg(cfg,GameObject.Find("CVS/BaseController(Clone)/Panel/bg/EntrustBtn").gameObject );
                    TutoBox:ShowCfg(cfg,GameObject.Find("CVS/BaseController(Clone)/Panel/bg/DormBtn").gameObject );
                    TutoBox:ShowCfg(cfg,GameObject.Find("CVS/BaseController(Clone)/Panel/bg/GuideBtn").gameObject );
                    TutoBox:ShowCfg(cfg,GameObject.Find("CVS/BaseController(Clone)/Panel/bg/TradeBtn").gameObject );]]
                                    self:delayRunNextTuto(
                                        5,
                                        AsyncUI.action(function()
                                            local obj_name = "CVS/BaseController(Clone)/title/RuleBtn"
                                            local mask_obj = GameObject.Find(obj_name).gameObject

                                            local cfg = TutoConfig.instance():getCfgWithId(415)
                                            TutoBox:ShowCfg(cfg, mask_obj)

                                            TutoBox:setBlankEvent(
                                                AsyncUI.action(function()
                                                    local cfg = TutoConfig.instance():getCfgWithId(416)
                                                    TutoBox:ShowCfg(cfg)
                                                    TutoBox:setBlankEvent(
                                                        AsyncUI.action(function()
                                                            TutoBox:CloseAllTuto()
                                                            self:enableAllJButton()

                                                            GBIns:saveTuto(
                                                                "Base",
                                                                AsyncUI.action(function()
                                                                end, true, false),
                                                                AsyncUI.action(function()
                                                                end, true, false),
                                                                1
                                                            )
                                                        end, true, false)
                                                    )
                                                end, true, false)
                                            )
                                        end, true, false)
                                    )
                                end, true, false)
                            )
                        end, true, false)
                    )
                end, true, false)
            )
        end, true, false)
    )
end

--开始浴室教程
function MainScene:startRoomTuto()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(89)
    TutoBox:ShowCfg(cfg)

    self:enableJButton("3DCVS/HomeController(Clone)/btnBg/DormBtn", handler(self, self.afterTutoRoomClick))
end

function MainScene:startEndlessStageTuto()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(207)

    local obj_name = "3DCVS/HomeController(Clone)/btnBg/pveBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject

    TutoBox:ShowCfg(cfg, mask_obj, "MainScene")

    self:enableJButton(obj_name, handler(self, self.afterTutoEndlessStage))
end

function MainScene:afterTutoEndlessStage()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.2,
        AsyncUI.action(function()
            --207
            self:disableAllJButton()

            self:delayRunNextTuto(
                0.2,
                AsyncUI.action(function()
                    local cfg = TutoConfig.instance():getCfgWithId(208)

                    local obj_name = "CVS/PveController(Clone)/PveMenu/pveBtn5"
                    local mask_obj = GameObject.Find(obj_name).gameObject

                    TutoBox:ShowCfg(cfg, mask_obj)

                    self:enableJButton(obj_name, handler(self, self.afterEndstageClick))
                end, true, false)
            )
            --rect.horizontalNormalizedPosition = 1;
        end, true, false)
    )
end

function MainScene:afterEndstageClick()
    self:enableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(209)
    TutoBox:ShowCfg(cfg)

    TutoBox:setBlankEvent(
        AsyncUI.action(function()
            --self:enableAllJButton();
            TutoBox:CloseAllTuto()

            GBIns:saveTuto(
                "EndlessStage",
                AsyncUI.action(function()
                end, true, false),
                AsyncUI.action(function()
                end, true, false),
                1
            )
        end, true, false)
    )
end

--开始餐厅教程
function MainScene:startRestaurant()
    local cfg = TutoConfig.instance():getCfgWithId(201)

    if cfg then
        self:disableAllJButton()
        TutoBox:ShowCfg(cfg)
        self:enableJButton("3DCVS/HomeController(Clone)/btnBg/DormBtn", handler(self, self.afterTutoRestaurant))
    end
end

--开始调查任务
function MainScene:startDCQuest()
    local cfg = TutoConfig.instance():getCfgWithId(203)
    if cfg then
        self:disableAllJButton()

        TutoBox:ShowCfg(cfg)

        self:enableJButton("3DCVS/HomeController(Clone)/btnBg/DormBtn", handler(self, self.afterTutoDCQuest))
    end
end

--点击调查任务
function MainScene:afterTutoDCQuest()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(204)

            local obj_name = "CVS/BaseController(Clone)/Panel/bg/EntrustBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject

            TutoBox:ShowCfg(cfg, mask_obj)

            self:enableJButton(obj_name, handler(self, self.afterDCQuestClick))
        end, true, false)
    )
end

--点击调查任务之后
function MainScene:afterDCQuestClick()
    print "afterDCQuestClick"
    self:enableAllJButton()
    --[[TutoBox:CloseAllTuto();]]
    local cfg = TutoConfig.instance():getCfgWithId(206)
    TutoBox:ShowCfg(cfg)

    TutoBox:setBlankEvent(
        AsyncUI.action(function()
            TutoBox:CloseAllTuto()
        end, true, false)
    )
end

--点击餐厅
function MainScene:afterTutoRestaurant()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(202)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("CVS/BaseController(Clone)/Panel/bg/ResaurentBtn", handler(self, self.afterRestaurantClick))
        end, true, false)
    )
end

function MainScene:afterRestaurantClick()
    print "afterSusheClick"
    --宿舍红点

    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self:delayRunNextTuto(
        0.3,
        AsyncUI.action(function()
            --[[local tg_btn = GameObject.Find("ResaurentControllerLayer(Clone)/CVS/title/RuleBtn");
        local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton));
        
        _jb:InvokeOnclick();
        ]]
            --
            --self:enableJButton("CVS/DormController(Clone)/Canvas/title/backHome",nil,handler(self,self.onTutoDormBack) );

            GBIns:saveTuto(
                "Restaurant",
                AsyncUI.action(function()
                end, true, false),
                AsyncUI.action(function()
                end, true, false),
                1
            )
            local cfg = TutoConfig.instance():getCfgWithId(205)
            TutoBox:ShowCfg(cfg)

            TutoBox:setBlankEvent(
                AsyncUI.action(function()
                    TutoBox:CloseAllTuto()

                    local tg_btn = GameObject.Find("ResaurentControllerLayer(Clone)/CVS/title/backHome")
                    local _jb_home = tg_btn.gameObject:GetComponent(typeof(LG.JButton))

                    _jb_home:ReplaceActionWithLuaFunc(
                        AsyncUI.action(function()
                            tg_btn = GameObject.Find("ResaurentControllerLayer(Clone)/CVS/title/backBtn")
                            local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton))
                            _jb:InvokeOnclick()
                        end, true, false),
                        true
                    )

                    self:enableJButton(
                        "ResaurentControllerLayer(Clone)/CVS/title/backBtn",
                        AsyncUI.action(function()
                            self:afterTutoDCQuest()
                        end, true, false)
                    )
                end, true, false)
            )
        end, true, false)
    )
    --[[]]
end

--开始会客室教程
function MainScene:startParlorTuto()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(89)
    TutoBox:ShowCfg(cfg)

    self:enableJButton("3DCVS/HomeController(Clone)/btnBg/DormBtn", handler(self, self.afterTutoParlorClick))
end

--点击客室教程
function MainScene:afterTutoParlorClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            --TutoInfoBox:ShowMultiTutoImg({39},function()

            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(901)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("CVS/BaseController(Clone)/Panel/bg/ParlorBtn", handler(self, self.afteroParlorClick))
            --end);
        end, true, false)
    )
end

function MainScene:afteroParlorClick()
    print "afterSusheClick"
    --宿舍红点

    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    --GBIns:saveTuto('parlor',function ()end,function()end,true);
end

--点击基地
function MainScene:afterTutoRoomClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {39},
                AsyncUI.action(function()
                    self:disableAllJButton()

                    local cfg = TutoConfig.instance():getCfgWithId(90)
                    TutoBox:ShowCfg(cfg)

                    self:enableJButton("CVS/BaseController(Clone)/Panel/bg/DormBtn", handler(self, self.afterSusheClick))
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:afterSusheClick()
    print "afterSusheClick"
    --宿舍红点

    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self:delayRunNextTuto(
        0.3,
        AsyncUI.action(function()
            --self:enableJButton("CVS/DormController(Clone)/Canvas/title/backBtn",handler(self,self.onTutoDormBack) );

            TutoInfoBox:ShowMultiTutoImg(
                {40},
                AsyncUI.action(function()
                    --GBIns:saveTuto('talent',function ()end,function()end,true);
                    --确保UI到教程里面来
                    self.OnDormUIEndHandler = EventDispatcher.instance():addEvent("OnDormUIEnd", handler(self, self.OnDormUIEnd))

                    local tg_btn = GameObject.Find("CVS/DormController(Clone)/Canvas/title/backHome")
                    local _jb_home = tg_btn.gameObject:GetComponent(typeof(LG.JButton))

                    _jb_home:ReplaceActionWithLuaFunc(
                        AsyncUI.action(function()
                            tg_btn = GameObject.Find("CVS/DormController(Clone)/Canvas/title/backBtn")
                            local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton))
                            _jb:InvokeOnclick()
                        end, true, false),
                        true
                    )
                end, true, false)
            )

            --self:enableJButton("CVS/DormController(Clone)/Canvas/title/backHome",nil,handler(self,self.onTutoDormBack) );
        end, true, false)
    )
end

function MainScene:OnDormUIEnd()
    EventDispatcher.instance():removeEvent("OnDormUIEnd", self.OnDormUIEndHandler)

    self:onTutoDormBack()
end

function MainScene:onTutoDormBack()
    print "onTutoDormBack"
    self:delayRunNextTuto(
        0.3,
        AsyncUI.action(function()
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(91)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("CVS/BaseController(Clone)/Panel/bg/BathBtn", handler(self, self.onTutoBathClick))
        end, true, false)
    )
end

function MainScene:onTutoBathClick()
    print "onTutoBathClick"
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    --浴室红点
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {46, 47},
                AsyncUI.action(function()
                    GBIns:saveTuto(
                        "room",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        true
                    )
                end, true, false)
            )
        end, true, false)
    )
end

--开始天赋教程
function MainScene:startTalentTuto()
    self:startRoleLvupTuto()
end

--开始纪年教程
function MainScene:startDressLvupTuto()
    --self:disableAllJButton()

    self:startRoleLvupTuto()
end

--开始新兵考核任务教程
function MainScene:startXingbingTuto()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(83)
    TutoBox:ShowCfg(cfg)

    self:enableJButton("3DCVS/HomeController(Clone)/otherMenu/right/NoviceBtn", handler(self, self.afterTutoXinbingClick))
end

function MainScene:afterTutoXinbingClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    TutoInfoBox:ShowMultiTutoImg(
        {72, 73},
        AsyncUI.action(function()
            --新兵存档
            GBIns:saveTuto(
                "xingbing",
                AsyncUI.action(function()
                end, true, false),
                AsyncUI.action(function()
                end, true, false),
                true
            )
        end, true, false)
    )

    --OnNoviceEnd
end

function MainScene:startQuestTuto()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(5801)

    local obj_name = "3DCVS/HomeController(Clone)/otherMenu/btns/Tag1/QuestBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject

    TutoBox:ShowCfg(cfg, mask_obj, "MainScene")

    self:enableJButton(obj_name, handler(self, self.afterTutoQuest))
    --self:enableJButton("3DCVS/HomeController(Clone)/btnBg/upBtn",handler(self,self.onTutoTongganClick) );
end

function MainScene:afterTutoQuest()
    self:enableAllJButton()

    TutoBox:CloseAllTuto()

    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(5802)

            local obj_name = "CVS/QuestController(Clone)/menu/btns/Mask/List/MenuTag_Main"
            local mask_obj = GameObject.Find(obj_name).gameObject
            TutoBox:ShowCfg(cfg, mask_obj)

            self:enableJButton(obj_name, handler(self, self.afterTutoQuestMainClick))
        end, true, false)
    )
end

function MainScene:afterTutoQuestMainClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            self:disableAllJButton()
            --CVS/QuestController(Clone)/ShowList_Quest
            local slq = GameObject.Find("CVS/QuestController(Clone)/ShowList_Quest").gameObject

            local sr = slq:GetComponent(typeof(UnityEngine.UI.ScrollRect))
            Util.SetMonoState(sr, false)
            local obj_name = "CVS/QuestController(Clone)/ShowList_Quest/Mask/List/0/content/getBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject
            local cfg = TutoConfig.instance():getCfgWithId(5803)
            TutoBox:ShowCfg(cfg, mask_obj)

            self:enableJButton(obj_name, handler(self, self.afterTutoQuestGetClick))
        end, true, false)
    )
end

function MainScene:afterTutoQuestGetClick()
    --print 'afterTutoQuestGetClick';
    --OnQuestCompleteUIEnd

    TutoBox:CloseAllTuto()
    self.questgethandler = EventDispatcher.instance():addEvent("OnQuestCompleteUIEnd", handler(self, self.afterTutoQuestGetEnd))
end

function MainScene:afterTutoQuestGetEnd()
    --print 'afterTutoQuestGetClick';
    --OnQuestCompleteUIEnd
    --self:enableAllJButton();
    EventDispatcher.instance():removeEvent("OnQuestCompleteUIEnd", self.questgethandler) --移除点击事件

    self:delayRunNextTuto(
        1.0,
        AsyncUI.action(function()
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(5804)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("CVS/QuestController(Clone)/title/backBtn", handler(self, self.afterTutoQuestBackClick))
        end, true, false)
    )
end

function MainScene:afterTutoQuestBackClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            self:checkTotuAfterInit() --递归执行新的教程
        end, true, false)
    )
end

function MainScene:startRoleLvupTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(77)
            local obj_name = "3DCVS/HomeController(Clone)/btnBg/upBtn"
            local mask_obj = GameObject.Find(obj_name).gameObject

            TutoBox:ShowCfg(cfg, mask_obj, "MainScene")
            self:enableJButton(obj_name, handler(self, self.onTutoTongganClick))
        end, true, false)
    )
end

function MainScene:onTutoTongganClick()
    local layer = self.upgradeLayer
    if layer and layer.isPreloading then
        local onloadcomplete = layer.onloadcomplete
        layer.onloadcomplete = AsyncUI.action(function(loadedLayer)
            if onloadcomplete then
                onloadcomplete(loadedLayer)
            end
            self:onTutoTongganClick()
        end, true, false)
        return
    end
    self:enableAllJButton()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            print("同感者 点击后")
            self:disableAllJButton()

            --纪年升级
            if GBIns and GBIns:isRunningDressLvup() then
                --天赋教程
                --elseif GBIns:isRunningTalent() then
                local cfg = TutoConfig.instance():getCfgWithId(84)

                local obj_name = "CVS/UpgradeController(Clone)/menu/DressTag"
                local mask_obj = GameObject.Find(obj_name).gameObject
                TutoBox:ShowCfg(cfg, mask_obj)
                self:enableJButton(obj_name, handler(self, self.onTutoDressLvupDressTagClick))
            else
                local cfg = TutoConfig.instance():getCfgWithId(78)
                --CVS/UpgradeController(Clone)/Hero/Mask/List/0
                local tg_btn = GameObject.Find("CVS/UpgradeController(Clone)/Hero/Mask/List/0")
                TutoBox:ShowCfg(cfg, tg_btn.gameObject)
                local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton))
                _jb:SetOnLongPressDownLuaCallback(
                    AsyncUI.action(function()
                    end, true, false)
                )
                self:enableJButton("CVS/UpgradeController(Clone)/Hero/Mask/List/0", handler(self, self.onTutoTongganClick2))
            end
        end, true, false)
    )
end

function MainScene:onTutoDressLvupDressTagClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            print("点击纪年页签")
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(85)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/UpgradeController(Clone)/Dress/Mask/List/0", handler(self, self.onTutoDressLvupDressClick))
        end, true, false)
    )
end

function MainScene:onTutoDressLvupDressClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(86)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/DressController(Clone)/Up/menu/btns/Mask/List/TypeItems3", handler(self, self.onTutoDressLvupDressExpClick))
        end, true, false)
    )
end

function MainScene:onTutoDressLvupDressExpClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    --  这里播放小红点动画

    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {33},
                AsyncUI.action(function()
                    self:delayRunNextTuto(
                        0.5,
                        AsyncUI.action(function()
                            self:disableAllJButton()
                            local cfg = TutoConfig.instance():getCfgWithId(87)
                            TutoBox:ShowCfg(cfg)
                            self:enableJButton("CVS/DressController(Clone)/Up/menu/btns/Mask/List/TypeItems4", handler(self, self.onTutoDressLvupStarClick))
                        end, true, false)
                    )
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:onTutoDressLvupStarClick()
    print "onTutoDressLvupStarClick"
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    --保存教程进度
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {34},
                AsyncUI.action(function()
                    GBIns:saveTuto(
                        "dresslvup",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        true
                    )
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:onTutoTongganClick2()
    --print '点击同感者角色';
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    LOCK_SCROLL_NUM = LOCK_SCROLL_NUM + 1 --锁定滑动
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            print("点击升级")
            self:disableAllJButton()
            if GBIns:isRunningTalent() then
                print("点击天赋")

                local cfg = TutoConfig.instance():getCfgWithId(88)
                TutoBox:ShowCfg(cfg)
                self:enableJButton("CVS/CharController(Clone)/menu/btns/Mask/List/TypeItems5", handler(self, self.onTutoTalentClick))
            else
                print("点击升级")
                local cfg = TutoConfig.instance():getCfgWithId(79)
                local obj_name = "CVS/CharController(Clone)/menu/btns/Mask/List/TypeItems3"
                local mask_obj = GameObject.Find(obj_name).gameObject
                TutoBox:ShowCfg(cfg, mask_obj)
                self:enableJButton(obj_name, handler(self, self.onTutoTongganClick3))
            end
        end, true, false)
    )
end

--点击天赋页签
function MainScene:onTutoTalentClick()
    print "点击天赋"
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    --显示页签红点

    LOCK_SCROLL_NUM = LOCK_SCROLL_NUM - 1 --解锁拖动

    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {31},
                AsyncUI.action(function()
                    GBIns:saveTuto(
                        "talent",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        true
                    )
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:onTutoTongganClick3()
    print "点击升级按钮"
    self:enableAllJButton()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            print("点击经验")
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(80)

            local obj_name = "CVS/CharController(Clone)/Up/Mask/INFO/LvUp/grid/LvUpItem(Clone)"
            local mask_obj = GameObject.Find(obj_name).gameObject

            TutoBox:ShowCfg(cfg, mask_obj)

            self.isLvupTouchUp = false --是否弹起来了
            self.isLvupAddExp = false --是否加了经验
            self.rolelvuphandler = EventDispatcher.instance():addEvent("OnLvupAddExpEvent", handler(self, self.onRoleLvupTutoEvent))
            self.rolelvuptouchuphandler = EventDispatcher.instance():addEvent("OnLvupTouchUp", handler(self, self.onRoleTouchupTutoEvent))
            --OnLvupTouchUp
            self:enableJButton(obj_name)
        end, true, false)
    )
end

function MainScene:onRoleTouchupTutoEvent()
    if not self.isLvupAddExp then
        return
    end

    EventDispatcher.instance():removeEvent("OnLvupAddExpEvent", self.rolelvuphandler) --移除点击事件
    EventDispatcher.instance():removeEvent("OnLvupTouchUp", self.rolelvuptouchuphandler) --移除点击事件

    self:enableAllJButton()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:onRoleLvupExpTutoLvupBtnClick()
        end, true, false)
    )
end

function MainScene:onRoleLvupTutoEvent()
    self.isLvupAddExp = true
end

function MainScene:onRoleLvupExpTutoLvupBtnClick()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(81)

    local obj_name = "CVS/CharController(Clone)/Up/Mask/INFO/LvUp/lvUpBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject

    TutoBox:ShowCfg(cfg, mask_obj)

    self:enableJButton(obj_name, handler(self, self.roleLvupBtnClick))
end

function MainScene:roleLvupBtnClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self.rolelvuphandler = EventDispatcher.instance():addEvent("OnLvupUIEnd", handler(self, self.OnLvupUITutoEnd))
end

function MainScene:OnLvupUITutoEnd()
    EventDispatcher.instance():removeEvent("OnLvupUIEnd", self.rolelvuphandler)

    --OnLvupUIEnd

    GBIns:saveTuto(
        "rolelv",
        AsyncUI.action(function()
            self:delayRunNextTuto(
                0.5,
                AsyncUI.action(function()
                    self:disableAllJButton()

                    self:delayRunNextTuto(
                        0.5,
                        AsyncUI.action(function()
                            TutoInfoBox:ShowMultiTutoImg(
                                {29},
                                AsyncUI.action(function()
                                    self:delayRunNextTuto(
                                        0.5,
                                        AsyncUI.action(function()
                                            self:onTutoTongganLvupStarClick()
                                        end, true, false)
                                    )
                                end, true, false)
                            )
                        end, true, false)
                    )

                    --[[
            local cfg = TutoConfig.instance():getCfgWithId(82)
            TutoBox:ShowCfg(cfg);
            
            self:enableJButton("CVS/CharController(Clone)/menu/btns/Mask/List/TypeItems4",handler(self,self.onTutoTongganLvupStarClick) );
            ]]
                end, true, false)
            )
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function MainScene:onTutoTongganLvupStarClick()
    LOCK_SCROLL_NUM = LOCK_SCROLL_NUM - 1 --解锁滑动
    TutoBox:CloseAllTuto()
    self:enableAllJButton() --结束

    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg({30}, nil)
        end, true, false)
    )
end

function MainScene:startBattleTutoStage2()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:startBattleTuto()
        end, true, false)
    )
end

--3号位上阵
function MainScene:startTeam3EditTuto()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(72)

    local obj_name = "3DCVS/HomeController(Clone)/btnBg/TeamBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject
    TutoBox:ShowCfg(cfg, mask_obj, "MainScene")

    self:enableJButton(obj_name, handler(self, self.startTeam3EditTuto2))
end

function MainScene:startTeam3EditTuto2()
    self:enableAllJButton()

    TutoBox:CloseAllTuto()
    --print("afterTutoTeamBtnClick");
    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(73)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/TeamController(Clone)/InTeam/cards/card_3", handler(self, self.afterTeam2Click))
        end, true, false)
    )
end

--点击3号位
function MainScene:afterTeam2Click()
    print "afterTeam2Click"

    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(74)

            local sslist = GameObject.Find("CVS/TeamController(Clone)/TeamList/bg/TeamListHeros/Mask/List")
            local cd = sslist.transform:GetChild(2)

            TutoBox:ShowCfg(cfg, cd.gameObject)
            local _jb = cd.gameObject:GetComponent(typeof(LG.JButton))
            _jb:TutoEnable()

            _jb:SetOnLongPressDownLuaCallback(
                AsyncUI.action(function()
                end, true, false)
            )

            _jb:SetTutoCallback(handler(self, self.afterTeam2Click2))
        end, true, false)
    )
end

function MainScene:afterTeam2Click2()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(51)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/TeamController(Clone)/TeamList/left/TeamConfirmBtn", handler(self, self.afterTeam2Click3))
        end, true, false)
    )
end

function MainScene:afterTeam2Click3()
    print("afterTeamRoleConfirmClick")
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()

            local tg_btn = GameObject.Find("CVS/TeamController(Clone)/InTeam/autoteamBtn")
            local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton))
            --_jb:SetTutoCallback(handler(self,self.onTeamTutoEnd))
            --onSaveAllTeamEnd
            self.onsaveAllequipDressHandler = EventDispatcher.instance():addEvent("saveAllequipDress", handler(self, self.afterTeam2Click4))
            _jb:InvokeOnclick()
        end, true, false)
    )
end

function MainScene:afterTeam2Click4()
    print("onSaveAllTeamEnd")

    if self.onsaveAllequipDressHandler ~= nil then
        EventDispatcher.instance():removeEvent("saveAllequipDress", self.onsaveAllequipDressHandler)
         --移除事件监听
        self.onsaveAllequipDressHandler = nil
    end

    GBIns:saveTuto(
        "team3edt",
        AsyncUI.action(function()
            SDKManager.instance():onTotuEnd() --新手引导结束

            self:delayRunNextTuto(
                0.5,
                AsyncUI.action(function()
                    local cfg = TutoConfig.instance():getCfgWithId(75)
                    TutoBox:ShowCfg(cfg)
                    self:enableJButton("CVS/TeamController(Clone)/Hometitle/backBtn", handler(self, self.onTeam3EdtEnd))
                end, true, false)
            )
        end, true, false),
        AsyncUI.action(function()
            self:afterTeam2Click4()
        end, true, false)
    )
    --[[
    self:delayRunNextTuto(2,function ()
        local cfg = TutoConfig.instance():getCfgWithId(56)
        TutoBox:ShowCfg(cfg);
        self:enableJButton("CVS/TeamController(Clone)/Hometitle/backBtn",handler(self,self.onTeamTutoEndBack) );
    end);
    ]]
end

function MainScene:onTeam3EdtEnd()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:checkTotuAfterInit()
        end, true, false)
    )
end

function MainScene:startMixHeroTuto()
    self:disableAllJButton()
    local cfg = TutoConfig.instance():getCfgWithId(68)
    TutoBox:ShowCfg(cfg)

    self:enableJButton("3DCVS/HomeController(Clone)/otherMenu/Arror2", handler(self, self.afterTutoClickMixArrow))
end

function MainScene:afterTutoClickMixArrow()
    --print('afterTutoClickMixArrow');
    self:enableAllJButton()
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.1) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(69)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("3DCVS/HomeController(Clone)/otherMenu/btns/Tag1/ItemBtn", handler(self, self.afterTutoClickMixItemBag))
        end, true, false),
        self.transform
    )
end

function MainScene:afterTutoClickMixItemBag()
    print "afterTutoClickMixItemBag"
    self:enableAllJButton()
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.1) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(70)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("CVS/BagController(Clone)/Bag/Mask/List/0/content/btnHecheng", handler(self, self.afterTutoClickMixHecheng))
            --[[]]
        end, true, false),
        self.transform
    )
end

function MainScene:afterTutoClickMixHecheng()
    --print('合成');
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    if self.after_hechenghandler ~= nil then
        EventDispatcher.instance():removeEvent("OnHechengSuccess", self.after_hechenghandler)
    end
    if self.after_hechengerrhandler ~= nil then
        EventDispatcher.instance():removeEvent("OnHechengError", self.after_hechengerrhandler)
    end

    EventDispatcher.instance():addEvent("OnHechengSuccess", handler(self, self.afterTutoHechengSuccess))
    EventDispatcher.instance():addEvent("OnHechengError", handler(self, self.afterTutoHechengFaild))
 --移除事件监听
end

function MainScene:afterTutoHechengSuccess()
    EventDispatcher.instance():removeEvent("OnHechengSuccess", self.after_hechenghandler)
    EventDispatcher.instance():removeEvent("OnHechengError", self.after_hechengerrhandler)

    --self:enableAllJButton();
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.1) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(71)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("CVS/BagController(Clone)/title/backBtn", handler(self, self.afterHechengBackClick))
            --[[]]
        end, true, false),
        self.transform
    )

    --print 'afterTutoHechengSuccessafterTutoHechengSuccessafterTutoHechengSuccessafterTutoHechengSuccess';
end

function MainScene:afterTutoHechengFaild()
    self:afterTutoClickMixItemBag()
end

function MainScene:afterHechengBackClick() --教程点击返回
    self:enableAllJButton()
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    TutoBox:CloseAllTuto()
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.3) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            self:checkTotuAfterInit()
         --递归检测教程
        end, true, false),
        self.transform
    )
end

function MainScene:startBattleTuto()
    --LG.HomeController.Instance:Show(true);
    BattleSceneFrom = nil
    self:disableAllJButton()
    local cfg = TutoConfig.instance():getCfgWithId(58)
    local obj_name = "3DCVS/HomeController(Clone)/btnBg/pveBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject
    TutoBox:ShowCfg(cfg, mask_obj, "MainScene")
    self:enableJButton(obj_name, handler(self, self.afterTutoClickPveMain))
end

function MainScene:afterTutoClickPveMain()
    --LG.HomeController.Instance:Show(true);
    self:enableAllJButton()

    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.1) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            self:disableAllJButton()

            --[[

        
    local obj_name = "3DCVS/HomeController(Clone)/btnBg/pveBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject
    TutoBox:ShowCfg(cfg,mask_obj,"MainScene");
        ]]
            --每日行动
            if GBIns:isRunningDailyAction() then
                local cfg = TutoConfig.instance():getCfgWithId(92)
                local obj_name = "CVS/PveController(Clone)/PveMenu/pveBtn2"
                local mask_obj = GameObject.Find(obj_name).gameObject
                TutoBox:ShowCfg(cfg, mask_obj)
                self:enableJButton(obj_name, handler(self, self.afterTutoDailyClick))
            elseif GBIns:isRunningAsyncPVP() or GBIns:isRunningRealPVP() then
                local cfg = TutoConfig.instance():getCfgWithId(93)
                local obj_name = "CVS/PveController(Clone)/BattleTypes/TypeItems2"
                local mask_obj = GameObject.Find(obj_name).gameObject
                TutoBox:ShowCfg(cfg, mask_obj)
                self:enableJButton(obj_name, handler(self, self.afterTutoPvpTypeClick))
            elseif GBIns:isRunningTower() then
                local cfg = TutoConfig.instance():getCfgWithId(96)
                local obj_name = "CVS/PveController(Clone)/PveMenu/pveBtn3"
                local mask_obj = GameObject.Find(obj_name).gameObject
                TutoBox:ShowCfg(cfg, mask_obj)
                self:enableJButton(obj_name, handler(self, self.afterTowerStartClick))
            else
                local cfg = TutoConfig.instance():getCfgWithId(67)
                local obj_name = "CVS/PveController(Clone)/PveMenu/pveBtn1"
                local mask_obj = GameObject.Find(obj_name).gameObject
                TutoBox:ShowCfg(cfg, mask_obj)
                self:enableJButton(obj_name, handler(self, self.afterTutoClickPve))
            end
        end, true, false),
        self.transform
    )
end

function MainScene:afterTutoTowerTypeClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(97)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/PveController(Clone)/Tower/EventStartBtn", handler(self, self.afterTowerStartClick))
        end, true, false)
    )
    --print 'afterTutoTowerTypeClick';
end

function MainScene:afterTowerStartClick()
    --print 'afterTowerStartClick';
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    --爬塔红点
    GBIns:saveTuto(
        "Tower",
        AsyncUI.action(function()
        end, true, false),
        AsyncUI.action(function()
        end, true, false),
        true
    )
    --[[
    self:delayRunNextTuto(1,function ( )
        
        TutoInfoBox:ShowMultiTutoImg({16},function()
        
        end)
    end);
    ]]
end

function MainScene:afterTutoPvpTypeClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()
            if GBIns:isRunningRealPVP() then
                local cfg = TutoConfig.instance():getCfgWithId(95)
                TutoBox:ShowCfg(cfg)

                self:enableJButton("CVS/PveController(Clone)/PvpMenu/pvpBtn1", handler(self, self.afterTutoRealPvpTypeClick2))
            else
                local cfg = TutoConfig.instance():getCfgWithId(94)
                TutoBox:ShowCfg(cfg)

                self:enableJButton("CVS/PveController(Clone)/PvpMenu/pvpBtn3", handler(self, self.afterTutoPvpTypeClick2))
            end
        end, true, false)
    )
    print "afterTutoPvpTypeClick"
end

function MainScene:afterTutoRealPvpTypeClick2()
    print "afterTutoRealPvpTypeClick2"
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self.onRealPVPTutoHandler = EventDispatcher.instance():addEvent("OnRealPVPUIShow", handler(self, self.OnRealPVPUITutoShow))
end

function MainScene:OnRealPVPUITutoShow()
    EventDispatcher.instance():removeEvent("OnRealPVPUIShow", self.onRealPVPTutoHandler)
     --移除事件监听

    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {16},
                AsyncUI.action(function()
                    GBIns:saveTuto(
                        "RealPVP",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        true
                    )
                end, true, false)
            )
        end, true, false)
    )
    --[[
    GBIns:saveTuto('RealPVP',function()
    end,function()
    end);]]
end

function MainScene:afterTutoPvpTypeClick2()
    print "afterTutoPvpTypeClick2"
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self.onAsynPVPTutoHandler = EventDispatcher.instance():addEvent("OnAsynPVPUIShow", handler(self, self.OnAsynPVPUITutoShow))
end

function MainScene:OnAsynPVPUITutoShow()
    EventDispatcher.instance():removeEvent("OnAsynPVPUIShow", self.onAsynPVPTutoHandler)
     --移除事件监听

    --异步pvp 红点
    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {81, 82, 83},
                AsyncUI.action(function()
                    GBIns:saveTuto(
                        "AsynPVP",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        true
                    )
                end, true, false)
            )
        end, true, false)
    )
end

--每日行动点击
function MainScene:afterTutoDailyClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    --每日行动红点
    --[[
    GBIns:saveTuto('DailyAction',function()

    end, function()
        
    end)
    ]]
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            TutoInfoBox:ShowMultiTutoImg(
                {20},
                AsyncUI.action(function()
                    GBIns:saveTuto(
                        "DailyAction",
                        AsyncUI.action(function()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false),
                        true
                    )
                end, true, false)
            )
        end, true, false)
    )
end

function MainScene:afterTutoClickPve()
    self:enableAllJButton()

    self:delayRunNextTuto(
        0.1,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(59)
            --[[
            
            local obj_name = "CVS/PveController(Clone)/PveMenu/pveBtn1"
            local mask_obj = GameObject.Find(obj_name).gameObject
        ]]
            local chapter_list = GameObject.Find("CVS/PveController(Clone)/Chapt/ChaptList")

            local sr = chapter_list:GetComponent(typeof(UnityEngine.UI.ScrollRect))
            Util.SetMonoState(sr, false)

            local sslist = GameObject.Find("CVS/PveController(Clone)/Chapt/ChaptList/Mask/List")
            local cd = sslist.transform:GetChild(1)
            local _new = cd:Find("New")
            local _jb = _new:GetComponent(typeof(LG.JButton))
            TutoBox:ShowCfg(cfg, cd.gameObject)
            _jb:TutoEnable()
            _jb:SetTutoCallback(handler(self, self.afterTutoPveChapterClick)) --[[]]
        end, true, false)
    )
end

function MainScene:afterTutoPveChapterClick()
    -- body
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()

            if GBIns:isRunningStage2() then --第二关
                local cfg = TutoConfig.instance():getCfgWithId(76)
                TutoBox:ShowCfg(cfg)
                self:enableJButton("CVS/PveController(Clone)/Up/StageInfo/bg0/Stages/Scroll View/Viewport/Content/StageOver2/StageItem/click", handler(self, self.afterTutoPveChapter1StageClick))
            else
                local cfg = TutoConfig.instance():getCfgWithId(60)
                TutoBox:ShowCfg(cfg, GameObject.Find("CVS/PveController(Clone)/Up/StageInfo/bg0/Stages/Scroll View/Viewport/Content/StageOver1"))
                local sslist = GameObject.Find("CVS/PveController(Clone)/Up/StageInfo/bg0/Stages/Scroll View/Viewport/Content")
                local cdcount = sslist.transform.childCount
                for i = 0, cdcount - 1 do
                    local cd = sslist.transform:GetChild(i)
                    if cd.gameObject.activeSelf then
                        local _jb = cd:Find("StageItem/click"):GetComponent(typeof(LG.JButton))
                        _jb:TutoEnable()
                        _jb:SetTutoCallback(handler(self, self.afterTutoPveChapter1StageClick))
                    end
                end
            end

            --self:enableJButton("CVS/PveController(Clone)/Up/StageInfo/bg0/Stages",handler(self,self.afterTutoPveChapter1Stage1Click) );
        end, true, false)
    )
end

function MainScene:afterTutoPveChapter1StageClick()
    -- body
    self:enableAllJButton()
    TutoBox:CloseAllTuto()

    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()

            local cfg = TutoConfig.instance():getCfgWithId(61)
            TutoBox:ShowCfg(cfg)

            self:enableJButton("CVS/PveController(Clone)/Up/StageInfo/RightInfo/startBtn", handler(self, self.afterTutoPveChapter1Stage1StartClick))
        end, true, false)
    )
end

function MainScene:afterTutoPveChapter1Stage1StartClick()
    self:enableAllJButton()

    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            --self:disableAllJButton()
            print("aaaaaaaa")
        end, true, false)
    )
end

function MainScene:startTeamTutorial()
    -- body
    self:disableAllJButton()
    local obj_name = "3DCVS/HomeController(Clone)/btnBg/TeamBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject
    local cfg = TutoConfig.instance():getCfgWithId(48)
    TutoBox:ShowCfg(cfg, mask_obj, "MainScene")
    self:enableJButton(obj_name, handler(self, self.afterTutoTeamBtnClick))
end

function MainScene:afterTutoTeamBtnClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    --print("afterTutoTeamBtnClick");
    self:delayRunNextTuto(
        1,
        AsyncUI.action(function()
            self:disableAllJButton()
            local obj_name = "CVS/TeamController(Clone)/InTeam/cards/card_1"
            local mask_obj = GameObject.Find(obj_name).gameObject
            local cfg = TutoConfig.instance():getCfgWithId(49)
            TutoBox:ShowCfg(cfg, mask_obj)
            self:enableJButton(obj_name, handler(self, self.afterTeam0Click))
        end, true, false)
    )
end

function MainScene:afterTeam0Click()
    --print("afterTeam0Click");
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()
            local sslist = GameObject.Find("CVS/TeamController(Clone)/TeamList/bg/TeamListHeros/Mask/List")
            local cd = sslist.transform:GetChild(1)

            local cfg = TutoConfig.instance():getCfgWithId(50)
            TutoBox:ShowCfg(cfg, cd.gameObject)

            local _jb = cd.gameObject:GetComponent(typeof(LG.JButton))
            _jb:TutoEnable()

            _jb:SetOnLongPressDownLuaCallback(
                AsyncUI.action(function()
                end, true, false)
            )

            _jb:SetTutoCallback(handler(self, self.afterTeammate2Click))
        end, true, false)
    )
end

function MainScene:afterTeammate2Click()
    --print("afterTeammate2Click");
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(51)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/TeamController(Clone)/TeamList/left/TeamConfirmBtn", handler(self, self.afterTeamRoleConfirmClick))
        end, true, false)
    )
end

function MainScene:afterTeamRoleConfirmClick()
    print("afterTeamRoleConfirmClick")
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.5,
        AsyncUI.action(function()
            self:disableAllJButton()
            local obj_name = "CVS/TeamController(Clone)/InTeam/cards/card_1/content/hide/equip2"
            local mask_obj = GameObject.Find(obj_name).gameObject
            local msk = mask_obj.transform:GetChild(0).gameObject:GetComponent(typeof(UnityEngine.UI.Mask))
            --msk.enable = false
            --GameObject.Destroy(msk)
            Util.SetMonoState(msk, false)
            local cfg = TutoConfig.instance():getCfgWithId(52)
            TutoBox:ShowCfg(cfg, mask_obj)
            self:enableJButton(
                obj_name,
                AsyncUI.action(function()
                    Util.SetMonoState(msk, true)
                    self:afterJinianEquipClick()
                end, true, false)
            )
            --self:enableJButton("CVS/TeamController(Clone)/InTeam/cards/card_1/content/equip",handler(self,self.afterJinianEquipClick) );
        end, true, false)
    )
end

function MainScene:afterJinianEquipClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.2,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(53)
            TutoBox:ShowCfg(cfg)

            local sslist = GameObject.Find("CVS/ChangeDressController(Clone)/bg/Dress/ListDresss/Mask/List")
            local cd = sslist.transform:GetChild(0)

            local _jb = cd.gameObject:GetComponent(typeof(LG.JButton))
            _jb:TutoEnable()

            _jb:SetTutoCallback(handler(self, self.onTutoJinianClick))
        end, true, false)
    )
end

function MainScene:onTutoJinianClick()
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.2,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(54)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/ChangeDressController(Clone)/left/confirmBtn", handler(self, self.onTutoJinianConfirm))
        end, true, false)
    )
end

function MainScene:onTutoJinianConfirm()
    -- body
    self:enableAllJButton()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto(
        0.8,
        AsyncUI.action(function()
            self:disableAllJButton()
            local cfg = TutoConfig.instance():getCfgWithId(55)
            TutoBox:ShowCfg(cfg)
            self:delayRunNextTuto(0.8, handler(self, self.tutoAutoTeam))
        end, true, false)
    )
end

function MainScene:tutoAutoTeam()
    local tg_btn = GameObject.Find("CVS/TeamController(Clone)/InTeam/autoteamBtn")
    local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton))
    --_jb:SetTutoCallback(handler(self,self.onTeamTutoEnd))
    --onSaveAllTeamEnd
    self.onsaveAllequipDressHandler = EventDispatcher.instance():addEvent("saveAllequipDress", handler(self, self.onTeamTutoEnd))
    _jb:InvokeOnclick()
end

function MainScene:onTeamTutoEnd()
    print("onSaveAllTeamEnd")

    EventDispatcher.instance():removeEvent("saveAllequipDress", self.onsaveAllequipDressHandler)
     --移除事件监听

    self:delayRunNextTuto(
        2,
        AsyncUI.action(function()
            local cfg = TutoConfig.instance():getCfgWithId(56)
            TutoBox:ShowCfg(cfg)
            self:enableJButton("CVS/TeamController(Clone)/Hometitle/backBtn", handler(self, self.onTeamTutoEndBack))
        end, true, false)
    )
end

function MainScene:onTeamTutoEndBack()
    self:enableAllJButton()

    --self.onSaveAllTeamEndHandler = EventDispatcher.instance():addEvent("onSaveAllTeamEnd", handler(self, self.onTeamTutoEnd))

    self:delayRunNextTuto(
        0.2,
        AsyncUI.action(function()
            --[[GBLua.Instance():saveTuto(57,function()
            --LG.GB.Instance:ReloadMain();
            --self:checkTutorial();
        end)]]
            TutoBox:CloseAllTuto()

            self:checkTotuAfterInit()
        end, true, false)
    )
end

function MainScene:function_name()
end

function MainScene:startGachaTuto()
    local cfg = TutoConfig.instance():getCfgWithId(44)

    local obj_name = "3DCVS/HomeController(Clone)/btnBg/tongganBtn"
    local mask_obj = GameObject.Find(obj_name).gameObject
    TutoBox:ShowCfg(cfg, mask_obj, "MainScene")

    self:disableAllJButton()

    self:enableJButton(obj_name, handler(self, self.afterTongganTutoClick))
end

function MainScene:afterTongganTutoClick()
    --print('afterTongganTutoClickafterTongganTutoClickafterTongganTutoClickafterTongganTutoClick')
    print("afterTongganTutoClick")
    self:enableAllJButton()

    TutoBox:CloseAllTuto()

    local cfg = TutoConfig.instance():getCfgWithId(45)

    self:delayRunNextTuto(
        1.0,
        AsyncUI.action(function()
            local obj_name = "CVS/GachaController(Clone)/gacha10Btn"
            local mask_obj = GameObject.Find(obj_name).gameObject
            TutoBox:ShowCfg(cfg, mask_obj)
            self:disableAllJButton()

            self:enableJButton(obj_name, handler(self, self.afterGacha10Btn))
        end, true, false)
    )
end

function MainScene:afterGacha10Btn()
    --print('afterGacha10Btn')
    self:enableAllJButton()

    TutoBox:CloseAllTuto()
    local cfg = TutoConfig.instance():getCfgWithId(46)

    self:delayRunNextTuto(
        (cfg.delay / 1000.0) + 0.2,
        AsyncUI.action(function()
            TutoBox:ShowCfg(cfg)
            self:disableAllJButton()

            --OnShowGachaListMsg

            self.gacha_handler = EventDispatcher.instance():addEvent("OnShowGachaList", handler(self, self.OnShowGachaListMsg))
            self:enableJButton("CVS/GachaMaskSearchPos(Clone)/SearchPos/UIObjs/gachaBtn", handler(self, self.beforeGachaTuto), nil)
        end, true, false)
    ) --[[]]
end

function MainScene:beforeGachaTuto()
    -- body
    self:enableAllJButton()

    TutoBox:CloseAllTuto()

    --print("Wait OnShowGachaListMsg")
end

function MainScene:OnShowGachaListMsg()
    -- body OnShowGachaList self.gacha_handler

    EventDispatcher.instance():removeEvent("OnShowGachaList", self.gacha_handler)
     --移除事件监听
    self:delayRunNextTuto(2.5, handler(self, self.afterGacha))
end

function MainScene:afterGacha()
    self:disableAllJButton()

    local cfg = TutoConfig.instance():getCfgWithId(4601)
    TutoBox:ShowCfg(cfg)

    self:enableJButton(
        "CVS/GachaCardList(Clone)/backBtn3",
        handler(self, self.onGachaBackClick),
        AsyncUI.action(function()
            --MakeSwitchLuaFunc

            --LG.GB.TutoInfo.Tuto = 47;

            --[[SwitchScene.Insatnce:MakeSwitchLuaFunc(
            handler(self,self.showMainScene)
        )

        self:delayRunNextTuto(0.5,function ()
            self:checkTutorial()
        end)]]
            EventDispatcher.instance():dispatchEvent("DestroyGachaList")
            self.glLayer:onBackHomeBtnClick()

            --DestroyGachaList
            self:checkTotuAfterInit()
        end, true, false)
    )
    --[[]]
end

function MainScene:onGachaBackClick()
    self:enableAllJButton()

    TutoBox:CloseAllTuto()
end

function MainScene:delayRunNextTuto(_sec, next_func)
    -- body
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(_sec) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            next_func()
        end, true, false),
        self.transform
    ) --锁定UI1秒钟
end
function MainScene:enableJButton(_name, _func, _repfunc)
    -- body ToGacha

    local tg_btn = GameObject.Find(_name)
    local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton))
    _jb:TutoEnable()
    if _func ~= nil then
        _jb:SetTutoCallback(_func)
    end
    if _repfunc ~= nil then
        --_repfunc
        _jb:ReplaceActionWithLuaFunc(_repfunc, false)
    end
end

function MainScene:enableAllJButton(_root)
    if _root == nil then
        _root = self.root
    end
    local jbs = _root:GetComponentsInChildren(typeof(LG.JButton))
    for i = 0, jbs.Length - 1 do
        local jb = jbs:GetValue(i)
        jb:TutoEnable()
    end
    jbs = self.uiroot:GetComponentsInChildren(typeof(LG.JButton))
    for i = 0, jbs.Length - 1 do
        local jb = jbs:GetValue(i)
        jb:TutoEnable()
    end
    self.LOCK_UIBUTTON = self.LOCK_UIBUTTON - 1
end

function MainScene:disableAllJButton(_root)
    if _root == nil then
        _root = self.root
    end
    local jbs = _root:GetComponentsInChildren(typeof(LG.JButton))
    for i = 0, jbs.Length - 1 do
        local jb = jbs:GetValue(i)
        jb:TutoDisable()
    end

    jbs = self.uiroot:GetComponentsInChildren(typeof(LG.JButton))
    for i = 0, jbs.Length - 1 do
        local jb = jbs:GetValue(i)
        jb:TutoDisable()
    end

    self.LOCK_UIBUTTON = self.LOCK_UIBUTTON + 1
end

function MainScene:onTestClick()
    EventDispatcher.instance():dispatchEvent("popMessage", {id = 20224})
end

function MainScene:onGuildClick()
    return AsyncUI.run(function()
    AsyncUI.new(GuildControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(false)
        end, true, false))

    end)
end

function MainScene:openWeeklyTask()
    return AsyncUI.run(function()

    AsyncUI.new(WeeklyTaskControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:startStartBattle()
    return AsyncUI.run(function()
    LuaResManager:loadRes(
        "TwoStage",
        "BlackUI",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(getRootPos())
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    --[[
    local cfg = TutoConfig.instance():getCfgWithId(1)
    local storyConroller = StoryControllerLayer:New(
        getRootPos(),
        function()
            print("on story end")
        end,
        function()
            print("on all story end")
        end
    )

    
    storyConroller:PlayStory(tonumber(cfg.var), handler(self,self.onTutoStoryEnd))
    storyConroller:forceBlack()
    ]]
    if not string.IsNullOrEmpty(GBIns:getUserName()) and GBIns:isTutoEnd("stg1") then
        --SceneManager.LoadScene("BattleScene");
        BattleData.pms = {}
        BattleData.pms.isTuto = true --教程关卡
        BattleData.pms.tuto_stage = 3 --
        BattleData.pms.from_forcetuto = true --是否是强制教程
        SwitchToScene("BattleScene")

        if GBIns:isTutoEnd("stg3") then
            BattleData.pms.tuto_stage = 4 --
        else
        end
    else
        -- ss:registerFuncWithName("Continue",function ( _onend )
        --     ss:EndStory()
        --     self:onTutoStoryEnd()
        -- end)
        -- ss:registerFuncWithName("Cancel",function ( _onend )
        --     ss:EndStory()
        --     GBIns:saveTuto("stg4",function () --保存教程状态
        --         SwitchToScene("MainScene")
        --     end,function ()
        --     end,true)
        -- end)
        local ss =
            AsyncUI.new(StoryScene, getRootPos(), "tutorial/StageTuto/Rename", AsyncUI.action(function()
                self:onTutoStoryEnd()
            end, true, false))
    end

    end)
end

function MainScene:onTutoStoryEnd()
    local cfg = TutoConfig.instance():getCfgWithId(2)

    self:runStartBattle(cfg)
end

function MainScene:runStartBattle(cfg)
    BattleData.pms = {}
    BattleData.pms.isTuto = true --教程关卡
    BattleData.pms.tuto_stage = 1 --移动教学
    BattleData.pms.from_forcetuto = true --是否是强制教程
    SwitchToScene("BattleScene")
    --SceneManager.LoadScene("BattleScene");
    --[[
    GBLua.Instance():startBattle(1 , tonumber(cfg.var) , function (data)
        -- body
        BattleData.pms = data
        
    end,function (msg) 
        self:runStartBattle(cfg);
    end)
    ]]
end

function MainScene:init()
    return AsyncUI.run(function()
    -- LoadingViewLayer:createNode()

    --加载场景预制
    LuaResManager:loadRes(
        "home",
        "HomeController",
        AsyncUI.action(function(_prefab)
            -- body
            -- LoadingViewLayer:removeNode();
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform,14);
            _go.transform:SetParent(self.CVS3D)
            _go.transform:SetAsFirstSibling()
            _go.transform.localScale = Vector3(0.09025322, 0.09025322, 0.16038)
            _go.transform.localPosition = Vector3(0.1463195, 0, 10)

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            -- ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

            self.eventHandlers = {}
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onMailsInit", handler(self, self.onMailsInit)))
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onNewMail", handler(self, self.onNewMail)))
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onQuestComplete", handler(self, self.checkQuestAndGuild)))
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("PVPReconnect", handler(self, self.OnPVPReconnectReq)))
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("newGuildMsg", handler(self, self.checkGuild)))

            --好友pvp邀请
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onFriendPvp", handler(self, self.onFriendPvp)))
            --好友邀请
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onFriend", handler(self, self.onFriend)))
            --实时pvp
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onInvitePvp", handler(self, self.onInvitePvp)))
            --问卷调查
            table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("OnSurverFinishLogic", handler(self, self.CheckWenJuan)))

            --CheckWenJuan
        end, true, false)
    )

    --红色点
    self.red_point_fight = self.transform:Find("btnBg/pveBtn/TutoTalkHand")

    self.red_point_arrow2 = self.transform:Find("otherMenu/Arror/redPoint")
    self.red_point_team = self.transform:Find("btnBg/TeamBtn/redPoint")

    --战役红点
    self.red_point_pve = self.transform:Find("btnBg/pveBtn/redPoint")
    --基地红点
    self.red_point_base = self.transform:Find("btnBg/DormBtn/redPoint").gameObject

    --预加载大的UI界面预制到内存
    LuaResManager:loadRes(
        "Gacha",
        "GachaController",
        AsyncUI.action(function()
        end, true, false)
    )
    LuaResManager:loadRes(
        "Pve",
        "PveController",
        AsyncUI.action(function()
        end, true, false)
    )
    --预加载基地
    LuaResManager:loadRes(
        "Base",
        "BaseController",
        AsyncUI.action(function()
        end, true, false)
    )

    local gblua = GBLua.Instance()
    if gblua.mails == nil then
        gblua:loadMails()
    end

    self.NowFg = 0
    self.Spine = nil
    self.SpineGo = nil

    self.dirt = self.transform:Find("btnBg/dirt")
    self.wenjuan = self.transform:Find("otherMenu/right/wenjuan")
    self.wenjuan:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onWenJuanClick()
        end, true, false)
    )
    self.wenjuan.gameObject:SetActive(false)

    self.anim = self.transform:Find("btnBg"):GetComponent("Animator")
    self.Arror = self.transform:Find("otherMenu/Arror").transform

    self.tex_lv = self.transform:Find("TeamInfo/lv"):GetComponent("Text")
    self.tex_ep = self.transform:Find("TeamInfo/ep"):GetComponent("Text")
    self.tex_exp = self.transform:Find("TeamInfo/exp/cover"):GetComponent("Image")
    self.tex_name = self.transform:Find("TeamInfo/t"):GetComponent("Text")
    self.TeamInfoBtn = self.transform:Find("TeamInfo/TeamInfoBtn")
    self.TeamInfoBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            -- self:OnTeamInfoClick()
        end, true, false)
    )
    self.HandIcon = self.transform:Find("TeamInfo/icon"):GetComponent("Image")
    self.HandblankIcon = self.transform:Find("TeamInfo/blank"):GetComponent("Image")
    self.tex_design = self.transform:Find("TeamInfo/designation"):GetComponent("Text")

    self.tex_pveProgress = self.transform:Find("btnBg/pveBtn/t2"):GetComponent("Text")
    self.go_pveProgress = {}
    for i = 1, 15 do
        local go = self.transform:Find("btnBg/pveBtn/progress/grid2/item (" .. (i - 1) .. ")").gameObject
        table.insert(self.go_pveProgress, go)
    end

    --标题栏货币
    -- local Items ={4,1,2}
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self:Show(true)
        end, true, false),
        AsyncUI.action(function()
            self:Show(true)
        end, true, false),
        nil,
        14,
        AsyncUI.action(function()
            self:Show(false)
        end, true, false)
    )

    local UpgradeBtn =
        self.transform:Find("btnBg/upBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onUpgradeBtnClick()
        end, true, false)
    )

    local PveBtn = self.transform:Find("btnBg/pveBtn"):GetComponent("JButton")
    PveBtn:SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            --SDKManager:pay( 20001  , "com.gg.test" ,{cost_pay = 120 , name = "test SDK"})
            self:onPveBtnClick()
            -- self:onTestClick()
        end, true, false)
    )

    self.PveBtn = PveBtn

    local BagBtn =
        self.transform:Find("otherMenu/btns/Tag1/ItemBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onBagBtnClick()
        end, true, false)
    )

    local SpecialCommandBtn =
        self.transform:Find("LeftMenu/SpecialBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnSpecialCommandClick()
        end, true, false)
    )
    self.specialCommandRedPoint = self.transform:Find("LeftMenu/SpecialBtn/redpoint").gameObject
    self.SpecialCommandGo = self.transform:Find("LeftMenu/SpecialBtn").gameObject
    self.SpecialCommandGo:SetActive(ActiveConfig:isActiveOpen(ActiveEnum.SC))

    --[[
    local DropShopBtn = self.transform:Find("otherMenu/btns/Tag1/ItemBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ( _jb )
        self:onDropShopBtnClick()
    end);
    ]]
    local TeamBtn =
        self.transform:Find("btnBg/TeamBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onTeamBtnClick()
            -- self:onTestClick()
        end, true, false)
    )

    local TongganBtn =
        self.transform:Find("btnBg/tongganBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            -- self:onTestClick()
            self:onTongganBtnClick()
        end, true, false)
    )

    local BaseBtn =
        self.transform:Find("btnBg/DormBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onBaseBtnClick()
        end, true, false)
    )
    local baseBtn = self.transform:Find("btnBg/DormBtn")
    SystemLock:New(baseBtn:Find("sysLock"), "base", baseBtn:GetComponent("JButton"))

    local FetterBtn =
        self.transform:Find("otherMenu/btns/Tag2/HomeFetterBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onFetterBtnClick()
            --self:onInquiryBtnClick()
        end, true, false)
    )
    SystemLock:New(self.transform:Find("otherMenu/btns/Tag2/HomeFetterBtn"):Find("sysLock"), "fetter", self.transform:Find("otherMenu/btns/Tag2/HomeFetterBtn"):GetComponent("JButton"))

    local FriendBtn = self.transform:Find("otherMenu/btns/Tag1/FriendBtn")
    FriendBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onFriendBtnClick()
            --self:onInquiryBtnClick()
        end, true, false)
    )
    SystemLock:New(self.transform:Find("otherMenu/btns/Tag1/FriendBtn"):Find("sysLock"), "friend", self.transform:Find("otherMenu/btns/Tag2/FriendBtn"):GetComponent("JButton"))

    self.go_friendPoint = self.transform:Find("otherMenu/btns/Tag1/FriendBtn/redPoint").gameObject

    local GuildBtn = self.transform:Find("otherMenu/btns/Tag1/GuildBtn")
    GuildBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onGuildClick))
    GuildBtn.gameObject:SetActive(true)
    self.redPoint_Guild = GuildBtn:Find("redPoint").gameObject
    self.redPoint_Guild:SetActive(false)
    SystemLock:New(GuildBtn:Find("sysLock"), "guild", GuildBtn:GetComponent("JButton"))
    GuildBtn.gameObject:SetActive(false)

    local ShopBtn =
        self.transform:Find("otherMenu/btns/Tag1/ShopBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onShopBtnClick()
        end, true, false)
    )

    local QuestBtn =
        self.transform:Find("otherMenu/btns/Tag1/QuestBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onQuestBtnClick()
        end, true, false)
    )

    local EmailBtn =
        self.transform:Find("otherMenu/btns/Tag1/EmailBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onEmailBtnClick()
        end, true, false)
    )

    local StoneBtn =
        self.transform:Find("otherMenu/btns/Tag1/StoneBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onStoneBtnClick()
        end, true, false)
    )

    local FristShopBtn =
        self.transform:Find("LeftMenu/btns/FristShopBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onCashBtnClick(1)
        end, true, false)
    )
    self.go_firstShopBtn = self.transform:Find("LeftMenu/btns/FristShopBtn").gameObject
    self.retpoint_firstShop = self.transform:Find("LeftMenu/btns/FristShopBtn/redPoint").gameObject

    if isENChannel() then
        self.dirt.gameObject:SetActive(false)
        if getCurrentLan() == "English" then
            local ent_Email = self.transform:Find("otherMenu/btns/Tag1/EmailBtn/engt")
            ent_Email.gameObject:SetActive(false)
            local ent_Quest = self.transform:Find("otherMenu/btns/Tag1/QuestBtn/engt")
            ent_Quest.gameObject:SetActive(false)
            local ent_Shop = self.transform:Find("otherMenu/btns/Tag1/ShopBtn/engt")
            ent_Shop.gameObject:SetActive(false)
            local ent_ItemBtn = self.transform:Find("otherMenu/btns/Tag1/ItemBtn/engt")
            ent_ItemBtn.gameObject:SetActive(false)
            local ent_Friend = self.transform:Find("otherMenu/btns/Tag1/FriendBtn/engt")
            ent_Friend.gameObject:SetActive(false)

            local engt_first = self.transform:Find("LeftMenu/btns/FristShopBtn/engt")
            engt_first.gameObject:SetActive(false)

            local engt_info = self.transform:Find("LeftMenu/btns/GonggaoBtn/engt")
            engt_info.gameObject:SetActive(false)

            local engt_sign = self.transform:Find("LeftMenu/btns/SignBtn/engt")
            engt_sign.gameObject:SetActive(false)
        end
    end

    self.goWeeklyBtn = self.transform:Find("LeftMenu/btns/WeeklyBtn")
    self.goWeeklyBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.openWeeklyTask))
    self.redPoint_weeklyTask = self.goWeeklyBtn:Find("redPoint").gameObject
    self.goWeeklyBtn.gameObject:SetActive(ActiveConfig.expWeekQuestCfg ~= nil or ActiveConfig.goldWeekQuestCfg ~= nil)

    --国服先隐藏
    self.goWeeklyBtn.gameObject:SetActive(false)

    local InfoBtn =
        self.transform:Find("TeamInfo/TeamInfoBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onInfoBtnClick()
        end, true, false)
    )

    --新兵考核
    local noviceGo = self.transform:Find("otherMenu/right/NoviceBtn").gameObject
    local NoviceBtn =
        self.transform:Find("otherMenu/right/NoviceBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onNoviceBtnClick()
        end, true, false)
    )
    self.go_newNovice = noviceGo.transform:Find("new").gameObject
    SystemLock:New2(noviceGo.transform, "novice")

    --成长任务
    local lvupQuestGo = self.transform:Find("otherMenu/right/LvUpQuestBtn").gameObject
    local LvupQuestBtn =
        self.transform:Find("otherMenu/right/LvUpQuestBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onLvupQuestBtnClick()
        end, true, false)
    )
    self.go_newLvupQuest = lvupQuestGo.transform:Find("new").gameObject
    SystemLock:New2(lvupQuestGo.transform, "lvupQuest")
    --lvupQuestGo:SetActive(false);

    --欧美faceBook社区
    local lvupQuestGo = self.transform:Find("otherMenu/right/ToFaceBookBtn").gameObject
    local LvupQuestBtn =
        self.transform:Find("otherMenu/right/ToFaceBookBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onToFaceBookBtnClick()
        end, true, false)
    )
    if isENChannel() then
        lvupQuestGo:SetActive(true)
    else
        lvupQuestGo:SetActive(false)
    end

    --pvp开启中
    local pvpOpenBtnGo = self.transform:Find("otherMenu/right/PvpOpenBtn").gameObject
    local PvpOpenBtn =
        self.transform:Find("otherMenu/right/PvpOpenBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:onPvpOpenBtnClick()
        end, true, false)
    )
    self.pvpOpenTimeGo = pvpOpenBtnGo
    self.pvpOpenTimeGo:SetActive(false)
    SystemLock:New2(pvpOpenBtnGo.transform, "RTA")

    --聊天框
    local BtnTalk =
        self.transform:Find("btnTalk"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnTalkClick()
        end, true, false)
    )
    self.anim_sayBox = self.transform:Find("talkBox"):GetComponent("Animation")
    self.anim_sayBox.gameObject:SetActive(false)
    self.anim_sayBox.clip.legacy = true
    self.tex_say = self.transform:Find("talkBox/Text"):GetComponent("Text")

    --轮播
    self.go_lunbo = self.transform:Find("Notice").gameObject
    self.tr_lunbo_txt = self.transform:Find("Notice/mask/t")
    self.tx_lunbo_txt = self.transform:Find("Notice/mask/t"):GetComponent("Text")
    self.go_lunbo:SetActive(false)

    --活动轮播按钮
    local events = ActiveConfig.events

    self.goEventLoop = self.transform:Find("eventloop").gameObject
    -- self.homeEvent = self.transform:Find("eventloop/event"):GetComponent("HomeEventScroll")
    -- local eventList = self.transform:Find("eventloop/event/Mask/List")
    -- self.eventList = eventList
    self.eventPage = PageView:New(self.goEventLoop.transform:Find("scroll"), NOP, true, true, 5)
    self.bannerGo = nil
    self.goEventLoop:SetActive(false)
    LuaResManager:loadRes(
        "home",
        "eventBanner",
        AsyncUI.action(function(_prefab)
            self.bannerGo = _prefab
        end, true, false)
    )
    self.Lunbo = {}
    self.eventBannerItems = {}
    self.eventLoop_redpoint = self.transform:Find("eventloop/redPoint").gameObject

    --公告按钮
    local GonggaoBtn = Util.FindChild(self.transform, "GonggaoBtn")
    if GonggaoBtn then
        GonggaoBtn:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function(_jb)
                self:OpenGonggao()
            end, true, false)
        )
    end

    --签到按钮
    local signBtn = Util.FindChild(self.transform, "SignBtn")
    if signBtn then
        signBtn:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function(_jb)
                self:OpenSign()
            end, true, false)
        )
    end

    local GiftBtn = Util.FindChild(self.transform, "GiftBtn")
    if GiftBtn then
        self.giftBtn = GiftBtn.gameObject
        self.giftNameTxt = GiftBtn:Find("name"):GetComponent("Text")
        self.giftTimeTxt = GiftBtn:Find("time"):GetComponent("Text")
        self.condGiftId = GBIns:getShowCondGiftId()
        GiftBtn:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:openCondGift(self.condGiftId)
            end, true, false)
        )
        self.giftBtn:SetActive(self.condGiftId ~= nil)
    end

    if GBIns.isMonthSignOpen == false then
        signBtn.gameObject:SetActive(false)
    end

    --切换底部按钮
    self.changeAnim = false
    self.otherBtn = self.transform:Find("otherMenu/Arror")
    self.otherBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnOtherClick()
        end, true, false)
    )
    self.otherBtn2 = self.transform:Find("otherMenu/Arror2")
    self.otherBtn2:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnOtherClick()
        end, true, false)
    )
    self.go_Tag1 = self.transform:Find("otherMenu/btns/Tag1").gameObject
    self.go_Tag2 = self.transform:Find("otherMenu/btns/Tag2").gameObject
    self.go_Tag1:SetActive(true)
    self.go_Tag2:SetActive(true)

    self.go_newMail = self.transform:Find("otherMenu/btns/Tag1/EmailBtn/redPoint").gameObject
    self.go_newMail:SetActive(false)

    self.go_newQuestAchi = self.transform:Find("otherMenu/btns/Tag1/QuestBtn/redPoint").gameObject
    self.go_newQuestAchi:SetActive(false)

    self.go_newShop = self.transform:Find("otherMenu/btns/Tag1/ShopBtn/redPoint").gameObject
    self.go_newShop:SetActive(false)

    self.go_new = self.transform:Find("otherMenu/Arror/redPoint").gameObject
    self.go_new:SetActive(false)

    self.go_new2 = self.transform:Find("otherMenu/Arror2/redPoint").gameObject
    self.go_new2:SetActive(false)

    --服务器时间
    local serverTimeTr = self.transform:Find("otherMenu/ServerTime")
    serverTimeTr.gameObject:SetActive(isENChannel())
    self.serverTimeTxt = serverTimeTr:Find("time"):GetComponent("Text")

    --地铁模式按钮
    self.ditieBtn = self.transform:Find("Ditie")
    self.ditieBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnDitieClick()
        end, true, false)
    )
    self.go_selectDitie = self.transform:Find("Ditie/Background/Checkmark").gameObject
    self.isSelectDitie = UnityEngine.PlayerPrefs.GetInt("Ditie", 0)
    if isBiliBiliChannel() then
        self.ditieBtn.gameObject:SetActive(true)
    else
        self.ditieBtn.gameObject:SetActive(false)
        self.isSelectDitie = 0
    end
    --首页暂时不显示
    self.ditieBtn.gameObject:SetActive(false)
    self:CheckDitie()

    --btn_Parlor
    --[[local btn_Parlor = Util.FindChild(self.transform,"btn_Parlor")
    btn_Parlor:GetComponent("JButton"):SetOnClickLuaCallback(function ( _jb )
        self:OnParlorControllerClick()
    end);]]
    self:ResetScreenCamera()

    -- GBIns:checkSpecialQuest()
    self:Show(true)
    -- snapshotLuaMemory()

    end)
end

function MainScene:refreshEventBanner()
    local openEvent = ActiveConfig:getAllOpenBanner()
    local count = 0
    for k, v in pairs(openEvent) do
        if v.isshow ~= 0 then
            if ActiveDic[v.act_key] == ActiveEnum.XB then
                local unlockLv = SYSLOCK["novice"]
                if GBIns:getLv() >= unlockLv and ActiveConfig:isActiveOpen(ActiveEnum.XB) then
                    count = count + 1
                end
            else
                count = count + 1
            end
        end
    end

    if count == #self.eventBannerItems then
        return
    end

    for k, v in pairs(self.eventBannerItems) do
        destroy(v)
    end

    table.Clear(self.eventBannerItems)
    table.Clear(self.Lunbo)

    local showBanner = false
    if self.bannerGo then
        --已经开启的活动
        self.openEvent = ActiveConfig:getAllOpenBanner()
        for i = 1, #self.openEvent do
            local bannerE = self.openEvent[i]
            if bannerE.isshow ~= 0 then
                local continue = true
                if ActiveDic[bannerE.act_key] == ActiveEnum.XB then
                    local unlockLv = SYSLOCK["novice"]
                    if GBIns:getLv() < unlockLv or not ActiveConfig:isActiveOpen(ActiveEnum.XB) then
                        continue = false
                    end
                end

                if continue then
                    local go = newObject(self.bannerGo)
                    self.eventPage:addPage(go)
                    local img = go:GetComponent("Image")
                    if not string.IsNullOrEmpty(bannerE.small_img) then
                        loadSprite(img, "eventbanner_" .. bannerE.small_img, bannerE.small_img, "EventBanner")
                    end
                    local evb = go:GetComponent("JButton")
                    evb:SetOnClickLuaCallback(
                        AsyncUI.action(function()
                            self:onEventBtnClick(i)
                        end, true, false)
                    )

                    showBanner = true
                    local lunbo = {}
                    lunbo.redPoint = go.transform:Find("redPoint").gameObject
                    lunbo.bannerE = bannerE
                    table.insert(self.Lunbo, lunbo)
                    table.insert(self.eventBannerItems, go)
                end
            end
        end
    end

    if showBanner then
        self.goEventLoop:SetActive(true)
    -- self.homeEvent:setItemList()
    end
end

function MainScene:getBulletinInfo(_pre_state, _channel_key, onsuccess, onfaild)
    -- body
    Util.CreateHttpDelegate(
        GameConfig.BG_API_ADDRESS .. "/getBulletinInfo",
        {pre_state = _pre_state, channel_key = _channel_key},
        nil,
        AsyncUI.action(function(req, resp)
            if resp == nil or resp.StatusCode ~= 200 then
                if onfaild ~= nil then
                    onfaild()
                end
            else
                local data_txt = resp.DataAsText
                --print("data_txt:"..data_txt)
                local data = json.decode(data_txt)

                if data.code == 0 then
                    local obj = data.obj

                    if onsuccess ~= nil then
                        onsuccess(obj.bulletin_list)
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox", data.code)
                    if onfaild ~= nil then
                        onfaild(data.code)
                    end
                end
            end
        end, true, false),
        nil
    )
end

function MainScene:OpenGonggao()
    self:getBulletinInfo(
        PRESTATE,
        CHANNELKEY,
        AsyncUI.action(function(gonggao)
            --CHECK POINT 46

            if #gonggao > 0 then
                --公告
                BulletinBox:SetTonggao(
                    gonggao,
                    AsyncUI.action(function()
                    end, true, false)
                )
            else
            end
        end, true, false),
        AsyncUI.action(function()
            self:onBulletEnd()
        end, true, false)
    )
end

function MainScene:CheckDitie()
    if isBiliBiliChannel() then
        self.go_selectDitie:SetActive(self.isSelectDitie == 1)
        if self.Spine ~= nil then
            if self.isSelectDitie == 1 then
                self.Spine.Skeleton:SetColor(Color(0, 0, 0, 1))
            else
                self.Spine.Skeleton:SetColor(Color(1, 1, 1, 1))
            end
        end
    end
end

function MainScene:OnDitieClick()
    if self.isSelectDitie == 1 then
        self.isSelectDitie = 0
    else
        self.isSelectDitie = 1
    end
    UnityEngine.PlayerPrefs.SetInt("Ditie", self.isSelectDitie)
    self:CheckDitie()
end

function MainScene:playTutoHand()
end

--接受/拒绝 好友pvp的监听
function MainScene:onFriendPvp(cmd)
    local data = cmd.data
    FriendPvpPopBox:Show(true, 2, data)
end

function MainScene:onInvitePvp(cmd)
    local data = cmd.data
    RealPvpBox:Show(true, 2, data, nil, nil)
end

function MainScene:checkJump()
    -- body
    -- BattleSceneFrom = "pvecontroller".."|101";

    --游戏内公告

    self.LOCK_UIBUTTON = 0 --解锁点击
    local ishaveGonggao = false
    if ishaveGonggao then
        --公告
    else
        self:onBulletEnd()
    end

    --[[
    GBIns:getBulletinInfo(PRESTATE,CHANNELKEY, function(gonggao) 
        if #gonggao>0 then
            --公告
            BulletinBox:SetTonggao(gonggao,function() 
                self:onBulletEnd();
            end);
        else
            self:onBulletEnd();
        end

    end,function() 
        self:onBulletEnd();
    end )
    ]]
end

function MainScene:onBulletEnd()
    self:onSignEnd()
end

function MainScene:OpenEventSign()
    return AsyncUI.run(function()
    AsyncUI.new(SignBox, getRootPos(), AsyncUI.action(function()
            self:onEventSignEnd()
        end, true, false))

    end)
end

function MainScene:onEventSignEnd()
    if GBIns.is_today_login then
        self:OpenSign(
            AsyncUI.action(function()
                GBIns.is_today_login = false
                self:onSignEnd()
            end, true, false)
        )
    else
        self:onSignEnd()
    end
end

function MainScene:OpenSpecialLetter(onend)
    return AsyncUI.run(function()
    AsyncUI.new(LetterBox, getRootPos(), AsyncUI.action(function()
            onend()
        end, true, false))

    end)
end

function MainScene:onSignEnd()
    return AsyncUI.run(function()
    if GBIns.repeatReward and table.length(GBIns.repeatReward) > 0 then
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.step(1) then return end
                PopRewardBox:ShowPopItems({items = GBIns.repeatReward}, nil, GetUITransTex(11123))
                GBIns.repeatReward = nil
            end, true, false)
        )
    end

    if TeamSkillFrom ~= nil then
        TeamSkillFrom = nil
        TeamFrom = nil
        DressUpFrom = nil
        UpgradeFrom = nil
        self:clearBattleJump()

        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false), nil, nil, nil, true)
        return
    end
    if TeamFrom ~= nil then
        TeamSkillFrom = nil
        TeamFrom = nil
        DressUpFrom = nil
        UpgradeFrom = nil

        self:clearBattleJump()
        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false), true)
        return
    end
    if DressUpFrom ~= nil then
        TeamSkillFrom = nil
        TeamFrom = nil
        DressUpFrom = nil
        UpgradeFrom = nil

        self:clearBattleJump()
        AsyncUI.new(UpgradeControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false), true, AsyncUI.action(function()
                self:Show(false)
            end, true, false))
        return
    end
    if UpgradeFrom ~= nil then
        TeamSkillFrom = nil
        TeamFrom = nil
        DressUpFrom = nil
        UpgradeFrom = nil

        local loadEnd = AsyncUI.action(function()
            self:Show(false)
        end, true, false)
        self:clearBattleJump()
        AsyncUI.new(UpgradeControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false), nil, loadEnd)
        return
    end

    if InfinityFrom ~= nil then
        TeamSkillFrom = nil
        TeamFrom = nil
        DressUpFrom = nil
        UpgradeFrom = nil
        InfinityFrom = nil
        FavorFrom = nil
        local loadEnd = AsyncUI.action(function()
            self:Show(false)
        end, true, false)

        AsyncUI.new(InfinityControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false), loadEnd)
        return
    end

    --宿舍
    if FavorFrom ~= nil then
        local funcAllFinish = AsyncUI.action(function()
            TeamSkillFrom = nil
            TeamFrom = nil
            DressUpFrom = nil
            UpgradeFrom = nil
            InfinityFrom = nil
            FavorFrom = nil
            self:Show(true)
        end, true, false)
        local returnIndex = 0

        local arr = string.split(FavorFrom, "|")
        if #arr == 2 then
            local heroid = tonumber(arr[1]) or 0
            if heroid ~= 0 then
                returnIndex = 1
                funcFinish = AsyncUI.action(function()
                    FavorFrom = nil
                    local dorm =
                        AsyncUI.new(DormControllerLayer, getRootPos(), AsyncUI.action(function()
                            self:onBaseBtnClick()
                        end, true, false), funcAllFinish)
                    dorm:JumpToHeroRoom(heroid)
                    return
                end, true, false)
            end
        end
    end

    --pvp
    if BattleSceneFrom ~= nil then
        --BattleSceneFrom = "pvecontroller".."|"..self.StageId;

        local _from = BattleSceneFrom
        --

        --_from
        local arr = string.split(_from, "|")

        if arr[1] == "pvecontroller" then
            self.PveBtn:InvokeOnclick()
        elseif arr[1] == "pvpcontroller" then
            if arr[2] == "3" then
                self:onFriendBtnClick()
            elseif arr[2] == "1" or "5" then
                --self:onRealPvpBtnClick()
                --self.PveBtn:InvokeOnclick()
                self:onPvpOpenBtnClick()
            else
                self.PveBtn:InvokeOnclick()
            end
        elseif arr[1] == "inquiry" then
            self:onInquiryBtnClick(arr[2], arr[3])
        elseif arr[1] == "teamcontroller" then
            self:onTeamBtnClick(arr[2])
        elseif arr[1] == "bossbattle" then
            self.PveBtn:InvokeOnclick() --临时

        --self:OnBossClick();
        end

        BattleSceneFrom = nil
    else
    end

    self:checkCondGift()

    --WebSocket.Instance():send({cmd = "CheckReconnect"})--断线重连检测

    --CheckReconnect

    end)
end

function MainScene:checkCondGift()
    self:setCondGiftBtn()

    if GBIns.condGiftFlag[tostring(self.condGiftId)] == true then
        self:openCondGift(self.condGiftId)
    end
    -- for k, v in pairs(GBIns.condGiftFlag) do
    --     if v == true then
    --         self:openCondGift(k)
    --         break
    --     end
    -- end
end

function MainScene:setCondGiftBtn()
    self.condGiftId = GBIns:getShowCondGiftId()
    self.giftBtn:SetActive(self.condGiftId ~= nil)
    if self.condGiftId ~= nil then
        local cfg = ActiveConfig:getCondGiftCfgById(self.condGiftId)
        if cfg ~= nil then
            self.giftNameTxt.text = cfg.title
        end
    end
end

function MainScene:openCondGift(gid)
    DD:openCondGiftBox(gid)
end

function MainScene:OnPVPReconnectReq(_data)
    PopTalkBox:ShowContentWc(
        10042,
        AsyncUI.action(function()
            --print 'reconnect';

            local data = _data.battledata

            local _isEnemy = false
            local _roomid = _data.roomid

            if data.p2 == GBIns.id then
                _isEnemy = true
            end
            --{cmd:"start_pvp", isEnemy:false, roomid:room_id, data:p1_msg_data}
            --EventDispatcher.instance():removeEvent(v.ename, v.el)
            EventDispatcher.instance():dispatchEvent("start_pvp", {isEnemy = _isEnemy, roomid = _roomid, data = data, cache_msg = _data.cache_msg})
        end, true, false),
        AsyncUI.action(function()
            --print 'cancel reconnect';
            WebSocket.Instance():send({cmd = "cancel_reconnect"})
             --取消断线重连
            --cancel_reconnect
        end, true, false)
    )
end

function MainScene:checkQuestAndGuild()
    self:CheckNewQuestAchi()
    self:checkGuild()
end

function MainScene:CheckNewQuestAchi()
    self.go_newQuestAchi:SetActive(false)
    self.go_newLvupQuest:SetActive(false)
    local isHameNew = false
    local QuestDic = GBLua.Instance():GetShowQuests()

    local types = {1, 2, 3, 4, 6}
    for k, v in pairs(QuestDic) do
        local QJO = QuestJODic.instance():getCfgWithId(v.qid)
        if QJO then
            if table.indexOf(types, QJO.type) ~= nil then
                if v.state == 1 then
                    isHameNew = true
                    self.go_newQuestAchi:SetActive(isHameNew)
                    break
                end
            end
        end
    end

    for k, v in pairs(QuestDic) do
        local QJO = QuestJODic.instance():getCfgWithId(v.qid)
        if QJO then
            if v.state == 1 and QJO.type == 14 and QJO.level <= GBIns.lv then
                self.go_newLvupQuest:SetActive(true)
                break
            end
        end
    end

    self.go_newNovice:SetActive(false)
    local noviceQuests = ActiveConfig:getXinbingQuestCfg()
    if noviceQuests then
        for k, v in pairs(noviceQuests) do
            local regStr = v.begin
            local regTb = CovertStrToTable(regStr)
            if regTb.k == "reg" and tonumber(regTb.v) <= GBIns.reg_days then
                local quest = GBIns:getQuestWithQid(k)
                if quest and quest.state == 1 then
                    self.go_newNovice:SetActive(true)
                    break
                end
            end
        end
    end

    if isHameNew then
        self:CheckOneTagNew(true)
        return true
    else
        return false
    end
end

function MainScene:CheckShop()
    self.go_newShop:SetActive(GBIns:checkAllShopRedPoint())
end

function MainScene:onMailsInit()
    self:CkeckMail()
end
function MainScene:onNewMail()
    self:CkeckMail()
end

function MainScene:CkeckMail()
    -- body

    local mails = GBLua.Instance().mails

    if mails == nil then
        return
    end

    local isHameNew = false

    for i = 1, #mails do
        local mail = mails[i]
        if mail.status == 0 or (mail.status == 1 and mail.rewards ~= nil) then
            isHameNew = true
        end
    end

    if self.go_newMail then
        self.go_newMail:SetActive(isHameNew)
    end
    if isHameNew then
        self:CheckOneTagNew(true)
        return true
    else
        return false
    end
end

function MainScene:CheckOneTagNew(isNew)
    self.go_new2:SetActive(isNew)
end

function MainScene:CheckOneTag()
    self:CheckOneTagNew(false)

    if GBIns:checkAllShopRedPoint() then
        self:CheckOneTagNew(true)
        return
    end

    if self:CheckNewQuestAchi() then
        self:CheckOneTagNew(true)
        return
    end

    if self:CkeckMail() then
        self:CheckOneTagNew(true)
        return
    end
end

function MainScene:LoadHeroFg(sid)
    --if  self.NowFg == sid then
    --    return;
    --end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local hero = GBIns:getHeroWithHeroId(sid)
    local fgName = self.NowFg
    if hero ~= nil and hero.skin > 0 then
        fgName = fgName .. "_" .. hero.skin
    end

    --同步加载
    local go = newSpine("home", fgName)
    self.SpineGo = go
    self.SpineGo:SetActive(true)
    self.SpineGo.transform:SetParent(self.gameObject.transform)
    self.SpineGo.transform.localScale = Vector3(0.85, 0.85, 1)
    self.SpineGo.transform.localPosition = Vector3(53, -57, 0)
    local t = self.SpineGo.transform:GetChild(0)
    if t ~= nil then
        self.Spine = t:GetComponent("SkeletonAnimation")
        t.gameObject.layer = 14
        -- self.Spine.OrderInLayer = 3

        self:CheckDitie()
    end

    --[[ 异步加载

    --加载spine
    resMgr:LoadHomeFgAnsy(self.NowFg, function(go)
        self.SpineGo = go
        self.SpineGo:SetActive(true)
        self.SpineGo.transform:SetParent(self.gameObject.transform);
        self.SpineGo.transform.localScale = Vector3(0.85,0.85,1)
        self.SpineGo.transform.localPosition = Vector3(53, -57, 0);
        local t = self.SpineGo.transform:GetChild(0);
        if t ~= nil then
            self.Spine = t:GetComponent("SkeletonAnimation");
            t.gameObject.layer = 14;
        end
    end) 

    ]]
end

--卸载spine
function MainScene:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.SpineGo ~= nil then
        destroy(self.SpineGo.gameObject)
    end

    self.SpineGo = nil
    --Resources.UnloadUnusedAssets();
end

function MainScene:Show(_bool)
    self.gameObject:SetActive(_bool)
    if _bool == true then
        forceDisableUICameraBlur()

        --[[
        self.anim:SetInteger("state",1);
        self.anim.enabled = false;
        self.anim:Update(0);
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                function()
                    self.anim.enabled = true;   
                    self.anim:SetInteger("state", 2);
                end
            )    
        ):Play();
        ]]
        self.anim.transform.localEulerAngles = Vector3(0, 0, 0)
        self.anim.transform:DORotate(Vector3(0, 15, 0), 0.3):SetDelay(0.66)

        self.dirt.transform.localEulerAngles = Vector3(0, 0, 0)
        self.dirt.transform:DORotate(Vector3(0, -15 / 2, 0), 0.3):SetDelay(0.66)

        if self.changeAnim then
            self.go_Tag1:SetActive(false)
            self.go_Tag2:SetActive(true)
        else
            self.go_Tag1:SetActive(true)
            self.go_Tag2:SetActive(false)
        end

        self.tex_lv.text = GBIns.lv
        self.tex_ep.text = GBIns.exp
        self.tex_name.text = GBIns.nickname

        if GBIns.exp == 0 or GBIns.exp == nil then
            self.tex_exp.fillAmount = 0
            self.tex_ep.text = 0 .. "/" .. TeamExpConfig.instance():getCfgWithId(GBIns.lv).exp
        else
            local expPer = GBIns.exp / TeamExpConfig.instance():getCfgWithId(GBIns.lv).exp
            self.tex_exp.fillAmount = expPer
            self.tex_ep.text = math.floor(GBIns.exp) .. "/" .. TeamExpConfig.instance():getCfgWithId(GBIns.lv).exp
        end

        -- SetBGM(GameConfig.main_bgm)
        SoundUtil.instance():playBGM(GGameConfig.main_bgm)

        -- local t_h = System.DateTime.Now.Hour;
        -- local t_min = System.DateTime.Now.Minute;
        -- if t_h < 10 then
        --     s_h = "0" .. s_h;
        -- end
        -- if t_min < 10 then
        --     s_min = "0" .. s_min;
        -- end

        --刷新看板娘
        self:RefeshBoardHero()

        --刷新章节进度
        local stageIndex = math.floor(GBIns.cur_stage % 100)
        local ChapterId = math.floor(GBIns.cur_stage / 100)
        self.tex_pveProgress.text = "" .. ChapterId .. "-" .. stageIndex
        for i, v in ipairs(self.go_pveProgress) do
            v:SetActive(false)
        end
        for i = 1, stageIndex do
            self.go_pveProgress[i]:SetActive(true)
        end

        --新好友
        --self.go_friendPoint:SetActive(GBIns.friend_apply);
        self:checkScene()
    elseif _bool == false then
    end

    if _bool then
        --删除所有返回键
        DD:EmptyBackBtn()
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onExitClick()
            end, true, false)
        )
    else
    end
end

function MainScene:checkScene()
    if GBIns:GetShouChongInfo() == 2 then
        self.go_firstShopBtn:SetActive(false)
    else
        self.go_firstShopBtn:SetActive(true)
    end

    --暂时先不开
    --self.go_firstShopBtn:SetActive(false);

    --[[ if isWHChannel() then
        self.go_firstShopBtn:SetActive(false);
    end
    --]]
    self.Cur:RefeshTitle()
    self:CkeckMail()
    self:CheckNewQuestAchi()
    self:checkCondGift()
    self:CheckShop()
    self:CheckOneTag()
    self:checkGuild()
    self:refreshEventBanner()

    self.retpoint_firstShop:SetActive(GBIns:redPoint_canGetShouchong())
    self.redPoint_weeklyTask:SetActive(GBIns:canWeekTaskGet())

    --实时pvp是否开启
    self:CheckPvpOpenTime()
    --基地红点
    self:CheckBaseRedPoint()
    --检查轮播图红点
    self:CheckEventBannerRedPoint()

    --pve章节箱子红点
    self:CheckPveReward()

    --欧美问卷
    self:CheckWenJuan()
    --检查特殊指令红点
    self.SpecialCommandGo:SetActive(ActiveConfig:isActiveOpen(ActiveEnum.SC))
    self.specialCommandRedPoint:SetActive(GBIns:SpecialCommandRewardRedpoint() or GBIns:SpecialCommandQuestRedpoint())
end

function MainScene:onWenJuanClick(  )
    print("点击问卷")
    local surver_id = GBIns:getCurrentSurver() 
    if surver_id == 1 then
        SDKManager.instance():showServeyUrl("https://surveys.games.wanmei.com/survey/MnqaQr")
    elseif surver_id == 2 then
        SDKManager.instance():showServeyUrl("https://surveys.games.wanmei.com/survey/rAJbqy")
    elseif surver_id == 3 then
        SDKManager.instance():showServeyUrl("https://surveys.games.wanmei.com/survey/Mfi6Jn")
    end
end

function MainScene:CheckWenJuan()
    local _surver = GBIns:getCurrentSurver()
    if _surver ~= 0  and not  GBIns:isSurverEnd() then
        self.wenjuan.gameObject:SetActive(true)
    else
        self.wenjuan.gameObject:SetActive(false)
    end
    --[[
    if GBIns.login_days >=1 and GBIns.lv>=1 then
        self.wenjuan.gameObject:SetActive(true)
    elseif GBIns.login_days >=1 and GBIns.lv>=2 then
        self.wenjuan.gameObject:SetActive(true)
    elseif GBIns.login_days >=1 and GBIns.lv>=3 then
        self.wenjuan.gameObject:SetActive(true)
    else
        self.wenjuan.gameObject:SetActive(false)
    end
    ]]
end

function MainScene:CheckPveReward()
    local isHave = ActiveConfig.getAllReward()
    self.red_point_pve.gameObject:SetActive(false)
    if isHave or GBIns:checkInfinityPersonalReward() or GBIns:checkInfinityServerReward() then
        self.red_point_pve.gameObject:SetActive(true)
    else
        self.red_point_pve.gameObject:SetActive(false)
    end
end

function MainScene:checkGuild()
    if GBIns.lv < SYSLOCK.guild then
        self.redPoint_Guild:SetActive(false)
        return
    end

    if GBIns.guildRed then
        self.redPoint_Guild:SetActive(true)
        return
    end

    if GBIns:inGuild() then
        if GBIns:canGuildSign() or GBIns:canGuildDailyBoxGet() or GBIns:canGuildPersonalBoxGet() then
            self.redPoint_Guild:SetActive(true)
            return
        end

        local list = GBIns:getQuestListByType(16)
        for k, v in pairs(list) do
            local qCfg = QuestConfig.instance():getCfgWithId(v.qid)
            if v.state == 1 and v.num >= qCfg.goal_val then
                self.redPoint_Guild:SetActive(true)
                return
            end
        end

        local list2 = GBIns:getQuestListByType(17)
        for k, v in pairs(list2) do
            local qCfg = QuestConfig.instance():getCfgWithId(v.qid)
            if v.state == 1 and v.num >= qCfg.goal_val then
                self.redPoint_Guild:SetActive(true)
                return
            end
        end
    end

    self.redPoint_Guild:SetActive(false)
end

--好友监听
function MainScene:onExitClick()
    PopTalkBox:ShowContentTex(
        GetUITransTex(10775),
        GetUITransTex(10776),
        AsyncUI.action(function()
            logError("quit game")
            UnityEngine.Application.Quit()
        end, true, false)
    )
end

--好友监听
function MainScene:onFriend(msg)
    --[[
    if msg.data.state==0 then--申请
        GBIns.friend_apply=true;
        --新好友
        self.go_friendPoint:SetActive(GBIns.friend_apply);
    end
    ]]
end

--重置摄像机
function MainScene:ResetScreenCamera()
    local w = UnityEngine.Screen.width
    local h = UnityEngine.Screen.height
    local oldPer = 16.0 / 9.0
    local per = w / h
    if per < oldPer then
        --填写固定比例

        --4:3   1.3333
        local per_4_3 = 4.0 / 3.0
        --ipadPro   1.333984375
        local per_ipadPro = 2732 / 2048
        --ipadPro 11寸   1.414
        local per_ipadPro11 = 2388 / 1668
        --3:2   1.5
        local per_3_2 = 3.0 / 2.0
        --16:10  8:5   1.6
        local per_16_10 = 16.0 / 10.0
        --1360:820  136:91   1.6
        local per_1360_820 = 1360.0 / 820.0

        if per <= per_4_3 then
            --BattleController.BGCam.fieldOfView = 75;
            find("HomeCamera"):GetComponent("Camera").fieldOfView = 75
        elseif per <= per_ipadPro then
            --BattleController.BGCam.fieldOfView = 75;
            find("HomeCamera"):GetComponent("Camera").fieldOfView = 75
        elseif per <= per_ipadPro11 then
            --BattleController.BGCam.fieldOfView = 71;
            find("HomeCamera"):GetComponent("Camera").fieldOfView = 71
        elseif per <= per_3_2 then
            --BattleController.BGCam.fieldOfView = 68;
            find("HomeCamera"):GetComponent("Camera").fieldOfView = 68
        elseif per <= per_16_10 then
            --BattleController.BGCam.fieldOfView = 66;
            find("HomeCamera"):GetComponent("Camera").fieldOfView = 66
        elseif per <= per_1360_820 then
            --BattleController.BGCam.fieldOfView = 63;
            find("HomeCamera"):GetComponent("Camera").fieldOfView = 63
        end
    end
end

--显示轮播
function MainScene:ShowLunbo(txt, times)
    self.go_lunbo:SetActive(true)
    self.tx_lunbo_txt.text = txt
    self.tr_lunbo_txt.localPosition = Vector3(217, 0, 0)
    self.tr_lunbo_txt:DOLocalMoveX(-500, 20):SetLoops(times):OnComplete(
        AsyncUI.action(function()
            self.go_lunbo:SetActive(false)
        end, true, false)
    )
end

function MainScene:OnTalkClick()
    if os.time() - self.clickTime < 1 then
        do
            return
        end
    end

    self.clickTime = os.time()

    math.randomseed(os.time())
    local index = math.random(8)
    local cvStr = "" .. self.NowFg .. "_click" .. index

    --对话内容

    local roleCv = RoleCvDic.instance():getCfgWithId(cvStr)
    if roleCv ~= nil then
        self.anim_sayBox.gameObject:SetActive(false)
        self.anim_sayBox.gameObject:SetActive(true)
        LuaResManager:PlayVoice(cvStr)
        self.tex_say.text = roleCv.desc
        self.anim_sayBox:Play()
    end
    self:OnSpineClick()
end

function MainScene:OnSpineClick()
    if self.Spine ~= nil then
        local te = self.Spine.state:SetAnimation(0, "idle2", false)
        te:ClearComplete()
        te.Complete =
            te.Complete +
            Util.ToSpineEntryDelegate(
                AsyncUI.action(function(_te)
                    -- body
                    self:BackToIdle()
                    te:ClearComplete()
                end, true, false)
            )
    end
end

function MainScene:BackToIdle()
    if self.Spine ~= nil then
        self.Spine.AnimationState:SetAnimation(0, "idle1", true)
    end
end

function MainScene:OpenSign(onfinished)
    return AsyncUI.run(function()
    if GBIns.isMonthSignOpen == false then
        if onfinished ~= nil then
            onfinished()
        end
        return
    end

    --[[
    local sl = SignControllerLayer:New(getRootPos(), 1,function ()
        if onfinished~=nil then
            onfinished();
        end
    end,function ()
        
    end);
    ]]
    local t1 = tonumber(os.date("%Y%m%d", GBIns:getServerDateStamp()))
    local t2 = tonumber(GBIns:getActivity().last_signday) or 0

    local isNeedPs = false
    if t1 > t2 then
        isNeedPs = true
    end

    local sl =
        AsyncUI.new(NewSignControllerLayer, getRootPos(), isNeedPs, AsyncUI.action(function()
            if onfinished ~= nil then
                onfinished()
            end
        end, true, false), AsyncUI.action(function()
        end, true, false))

    if t1 > t2 then
        self.CVS3D:DOScaleZ(1, 0):SetDelay(0.5):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    GBIns:mothSign(
                        AsyncUI.action(function(_obj)
                            sl:RefeshSign(false)
                            PopRewardBox:ShowPopItems(
                                _obj,
                                AsyncUI.action(function()
                                    --enableUICameraBlur(true)
                                end, true, false)
                            )
                        end, true, false),
                        AsyncUI.action(function()
                            sl:onBackBtnClick()
                         --失败直接关掉
                        end, true, false)
                    )
                end, true, false)
            )
        )
    end

    end)
end

--刷新头像/头像框/看板娘
function MainScene:RefeshBoardHero()
    --获取当前头像
    local hid = GBIns.head
    local questJo = PortraitConfig.instance():getCfgWithId(hid)
    if questJo ~= nil then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
        self.HandIcon:SetNativeSize()
    end

    --获取当前头像框
    local hid = GBIns.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(hid)
    if questJo ~= nil then
        self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
        self.HandblankIcon:SetNativeSize()
    end

    --获取当前称号
    local hid = GBIns.title
    if hid == 0 then
        self.tex_design.text = GetUITransTex(10086)
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.tex_design.text = questJo.name
    end

    --显示看板娘
    self:LoadHeroFg(GBIns.panel_hero)
end

--切换底部按钮
function MainScene:OnOtherClick()
    if self.changeAnim then
        self.changeAnim = false
        self.otherBtn.gameObject:SetActive(true)
        self.otherBtn2.gameObject:SetActive(false)

        self.go_Tag1:SetActive(true)
        self.go_Tag2:SetActive(false)
    else
        self.changeAnim = true
        self.otherBtn.gameObject:SetActive(false)
        self.otherBtn2.gameObject:SetActive(true)

        self.go_Tag1:SetActive(false)
        self.go_Tag2:SetActive(true)
    end
end

function MainScene:onDestroy()
    -- body
    self.commonListener:destroy()
    for i, v in pairs(self.eventHandlers) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end

    -- destructObj(self)
end

function MainScene:onLoadingInited()
end

------------------------------------------------------按钮
------------------------------------------------------按钮
------------------------------------------------------按钮
------------------------------------------------------按钮

--右边大按钮
function MainScene:onPveBtnClick()
    return AsyncUI.run(function()
    --[[if true then
        NativeCenter.Instance:LoadBilibiliCustomerPage()
        return
    end]]

    local funcFinish = AsyncUI.action(function()
        self:Show(true)
    end, true, false)
    local funcAllFinish = AsyncUI.action(function()
        FavorFrom = nil
        self:Show(true)
    end, true, false)
    local returnIndex = 0
    if FavorFrom ~= nil then
        local arr = string.split(FavorFrom, "|")
        if #arr == 2 then
            local heroid = tonumber(arr[1]) or 0
            if heroid ~= 0 then
                returnIndex = 1
                funcFinish = AsyncUI.action(function()
                    FavorFrom = nil
                    local dorm =
                        AsyncUI.new(DormControllerLayer, getRootPos(), AsyncUI.action(function()
                            self:onBaseBtnClick()
                        end, true, false), funcAllFinish)
                    dorm:JumpToHeroRoom(heroid)
                end, true, false)
            end
        end
    end

    if InfinityFrom ~= nil then
        InfinityFrom = nil
    end

    local pcl = AsyncUI.new(PveControllerLayer, getRootPos(), returnIndex, funcFinish, funcAllFinish)
    self:Show(false)

    end)
end

function MainScene:onDropShopBtnClick()
    return AsyncUI.run(function()

    local bcl =
        AsyncUI.new(DropShopControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:OnBossClick()
    return AsyncUI.run(function()

    local bcl =
        AsyncUI.new(BossBattleControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), nil)
    self:Show(false)

    --[[
    GBIns:getInfo(function (data)
        local info=data;

        self:Show(false)
        local bcl = BossBattleControllerLayer:New(getRootPos() ,function ()
            self:Show(true)
        end,function ()
            self:Show(true);
        end,info);

    end,function (  )
        
    end)

    ]]

    end)
end

function MainScene:OnSpecialCommandClick()
    return AsyncUI.run(function()
    AsyncUI.new(SpecialCommandLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))

    end)
end

function MainScene:onBagBtnClick()
    return AsyncUI.run(function()
    --[[
    -- StoryScene:New(getRootPos() ,"first",function (  )
    --     self:Show(false);
    --     local bcl = BagControllerLayer:New(getRootPos() ,function ()
    --         self:Show(true);
    --     end,function ()
    --         self:Show(true);
    --     end);
    -- end);

    -- do return end
    ]]


    local bcl =
        AsyncUI.new(BagControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:onEventBtnClick(idx)
    return AsyncUI.run(function()
    -- if  self.isHaveTuto then
    --     do return; end
    -- end

    SeManager.Instance:PlaySe("se_button")

    --问卷调查直接弹走
    local bannerE = self.openEvent[idx]
    if bannerE.act_type == 6 then
        local act_cfg = ActiveConfig:getActCfg(bannerE.act_key)
        UnityEngine.Application.OpenURL(act_cfg.link_url)
        do
            return
        end
    end

    --其他
    local index = bannerE.id
    if index then

        local bcl =
            AsyncUI.new(EventControllerLayer, getRootPos(), index, AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false))
    self:Show(false)
    end

    end)
end

function MainScene:onUpgradeBtnClick()
    return AsyncUI.run(function()
    self.upgradeLayer = AsyncUI.new(UpgradeControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), nil, AsyncUI.action(function()
            self:Show(false)
        end, true, false))

    end)
end

function MainScene:onGuideBtnClick()
    return AsyncUI.run(function()

    local gl =
        AsyncUI.new(GuideControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:onTeamBtnClick(index)
    return AsyncUI.run(function()

    local tl =
        AsyncUI.new(TeamControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), true)
    self:Show(false)
    if index ~= nil then
        tl:MakeSelect(index)
    end

    end)
end

function MainScene:onTongganBtnClick()
    return AsyncUI.run(function()

    self.glLayer =
        AsyncUI.new(GachaControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:onBaseBtnClick()
    return AsyncUI.run(function()

    local dl =
        AsyncUI.new(BaseControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
            self:checkTotuAfterInit()
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:onCashBtnClick(type)
    return AsyncUI.run(function()
    local cl =
        AsyncUI.new(CashControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    if type ~= 0 then
        cl:MakeSelect(type)
    end

    end)
end

function MainScene:onInfoBtnClick()
    return AsyncUI.run(function()
    local oldFg = self.NowFg
    local cl =
        AsyncUI.new(InfoControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
            if oldFg ~= self.NowFg then
                self:OnTalkClick()
            end
        end, true, false), AsyncUI.action(function()
            self:Show(true)
            if oldFg ~= self.NowFg then
                self:OnTalkClick()
            end
        end, true, false))
    self.anim_sayBox.gameObject:SetActive(false)
    self:Show(false)

    end)
end

function MainScene:onEmailBtnClick()
    return AsyncUI.run(function()
    local cl =
        AsyncUI.new(EmailControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:onQuestBtnClick()
    return AsyncUI.run(function()
    local cl =
        AsyncUI.new(QuestControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:onShopBtnClick()
    --local layer = NewShopControllerLayer
    local layer = ShopControllerLayer


    local cl =
        AsyncUI.new(layer,
        getRootPos(),
        AsyncUI.action(function()
            self:Show(true)
        end, true, false),
        AsyncUI.action(function()
            self:Show(true)
        end, true, false)
    )
    self:Show(false)
end

function MainScene:onRealPvpBtnClick()
    return AsyncUI.run(function()

    local sl =
        AsyncUI.new(RealtimePvpController, GameObject.Find("CVS").transform, AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), nil, nil)
    self:Show(false)
    --local npb = NextPvpBox:New()
    --]]

    end)
end

function MainScene:onFriendBtnClick()
    return AsyncUI.run(function()
    --PopBox:ShowPopID(20070);
    --do return; end

    local sl =
        AsyncUI.new(FriendControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(false)
        end, true, false))
    --self:Show(false);

    end)
end

function MainScene:onStoneBtnClick()
    return AsyncUI.run(function()
    -- EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
    -- PopBox:ShowPopID(20070);
    -- do return; end

    local sl =
        AsyncUI.new(StoneControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(false)
        end, true, false))

    end)
end

function MainScene:onLvupQuestBtnClick()
    return AsyncUI.run(function()

    AsyncUI.new(LvUpTaskControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end

function MainScene:onToFaceBookBtnClick()
    UnityEngine.Application.OpenURL("https://www.facebook.com/Kingsensegame")
end

function MainScene:onNoviceBtnClick()
    return AsyncUI.run(function()
    if NoviceEventControllerLayer.checkActive() then
        local pintuName = "Novice5"
        local openEvent = ActiveConfig:getAllOpenBanner()
        for k, v in pairs(openEvent) do
            local bannerE = v
            if bannerE.act_key == "xinbingCfg" then
                pintuName = string.gsub(bannerE.big_img, "Event", "Novice")
            end
        end


        AsyncUI.new(NoviceEventControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
            end, true, false), 101, pintuName)
    self:Show(false)
    end

    end)
end

--检查轮播图红点
function MainScene:CheckEventBannerRedPoint()
    --新兵考核
    -- self.go_newNovice:SetActive(false)

    local isHaveRed = false
    self.eventLoop_redpoint:SetActive(false)

    for i = 1, #self.Lunbo do
        local tagItem = self.Lunbo[i]
        tagItem.redPoint:SetActive(false)

        local bannerE = tagItem.bannerE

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
                    self.eventLoop_redpoint:SetActive(true)
                --tagItem.redPoint:SetActive(true);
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
                        --只有第一类新兵才有红点
                        if bannerE.act_key == "xinbingCfg" then
                            self.go_newNovice:SetActive(true)
                        end

                        self.eventLoop_redpoint:SetActive(true)
                        --tagItem.redPoint:SetActive(true);
                        break
                    end
                end
            end
        end

        --调查任务
        if bannerE.act_type == 4 then
            if ActiveConfig:isHaveRedPointEventShop() or GBIns:InquiryEventQuestRedpoint() then
                self.eventLoop_redpoint:SetActive(true)
            end
        end
    end

    --伴随掉落
    if ActiveConfig.checkIsHaveDropShopOpenRedPoint() then
        self.eventLoop_redpoint:SetActive(true)
    end

    --新版的行动力补给
    if GBIns:CheckPhysicEventRedpoint() then
        self.eventLoop_redpoint:SetActive(true)
    end
end

--检查基地红点
function MainScene:CheckBaseRedPoint()
    self.red_point_base:SetActive(false)
    if GBIns:getLv() >= SYSLOCK["base"] then
        --指挥中心
        if GBIns:checkCommandRedPoint() then
            self.red_point_base:SetActive(true)
            return
        end

        --浴室
        if GBIns:checkIsHaveBathRedPoint() then
            self.red_point_base:SetActive(true)
            return
        end

        --远征
        -- local isOpen=ActiveConfig:checkIsEnstructFinish();
        -- if isOpen then
        --     self.red_point_base:SetActive(true);
        --     return;
        -- end

        --食堂
        if GBIns:checkRestaruantRedPoint() then
            self.red_point_base:SetActive(true)
            return
        end
    end
end

--检查实时pvp是否开启红点
function MainScene:CheckPvpOpenTime()
    --国服测试暂时先不开
    self.pvpOpenTimeGo:SetActive(false)
    do
        return
    end

    if GBIns:getLv() >= SYSLOCK["RTA"] then
        local inMatchPeriod = ActiveConfig:checkIsRealPvpOpen()

        self.pvpOpenTimeGo:SetActive(inMatchPeriod)
    end
end

function MainScene:onPvpOpenBtnClick()
    return AsyncUI.run(function()
    if GBIns:getLv() >= SYSLOCK["RTA"] then

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 0, AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:Show(true)
            end, true, false))
    self:Show(false)
        pcl:MakeSelectBattleType(2)
        pcl:OnPvpClick()
    else
        PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["RTA"])))
    end

    end)
end

function MainScene:onInquiryBtnClick(index, tag)
    return AsyncUI.run(function()
    -- PopBox:ShowPopID(20070);
    -- do return; end


    local dl =
        AsyncUI.new(InquiryControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false), tonumber(index))
    self:Show(false)
    -- dl:MakeSelect(tonumber(index));
    if tag ~= nil and tag ~= "" then
        dl:ClickTag(tonumber(tag))
    end

    end)
end

function MainScene:onFetterBtnClick()
    return AsyncUI.run(function()

    local dl =
        AsyncUI.new(FetterControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    self:Show(false)

    end)
end


AsyncUI.install(MainScene, "Scenes.MainScene", 1, true)
return MainScene

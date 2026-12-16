local AsyncUI = require("Utils.AsyncUI")
local ShowResultPve = {}
ShowResultPve.__index = ShowResultPve
local GConfig = require("Config.data.GameConfig")
local PveResultItem = import(".PveResultItem")
local PveResultTeamHeroItem = import(".PveResultTeamHeroItem")
local PveResultShiliItem = import(".PveResultShiliItem")
local StageConfig = require "Config.StageConfig"
local StageCondConfig = import("Config.StageCondConfig")
local StoryControllerLayer = require "ControllerLayer.StoryControllerLayer"
local ItemDic = import("Config.ItemDic")
local TeamExp = import("Config.data.TeamExp")
local UnitConfig = import("Config.UnitConfig")
local TutoConfig = require "Config.TutoConfig"
local Relation2Config = import("Config.Relation2Config")
local StageCondItem = require "ControllerLayer.Pve.StageCondItem"
local LuaResManager = require("Utils.LuaResManager")
local BattleData = import("Scenes/BattleScene/BattleData")
local StoryConfig = import("Config.StoryConfig")
local ActiveConfig = import("Config.ActiveConfig")
local SoundUtil = import("Utils.SoundUtil")
local StoryScene = require("RetimeEngine.StoryScene")
local BossInvite = import("ControllerLayer.BossBattle.BossInviteController")
local BossBuyBox = import("ControllerLayer.BossBattle.BossBuyBox")
function ShowResultPve:New(bs, _go, onend, isClean)
    -- body
    local self = {}
    setmetatable(self, ShowResultPve)
    self.onend = onend
    self.gameObject = _go
    self.transform = _go.transform
    local tr = _go.transform

    self.battleScene = bs
    self.CleanModel = isClean
    print(self.CleanModel)

    self.IS_BOSS_BATTLE = self.battleScene.battleLogic.isBoss

    self.an_success = self.transform:Find("SuccessNew"):GetComponent("Animator")
    local ld_success = self.transform:Find("SuccessNew"):GetComponent("LuaDelegateBehavior")
    local ld_fail = self.transform:Find("Fail"):GetComponent("LuaDelegateBehavior")

    ld_success:AddFrameEvent("AnimEnd", handler(self, self.onAnimEnd))
    ld_fail:AddFrameEvent("AnimEnd", handler(self, self.onAnimEnd))
    ld_success:AddFrameEvent("ShowBtn", handler(self, self.onSuccessAnimFirstPhaseEnd))
    ld_fail:AddFrameEvent("ShowBtn", handler(self, self.checkRepeatState))

    self.tr_success = self.transform:Find("SuccessNew")
    --copyBlackBorder(self.transform:Find("Fail"))
    self.an_fail = self.transform:Find("Fail"):GetComponent("Animation")

    self.team_lv = self.an_success.transform:Find("expBg/lv"):GetComponent("Text")
    self.team_lvUp = self.an_success.transform:Find("expBg/up").gameObject
    self.team_addExp = self.an_success.transform:Find("expBg/expAdd"):GetComponent("Text")
    self.rect_teamExp = self.an_success.transform:Find("expBg/exp/cover"):GetComponent("RectTransform")
    self.teamExp_w = self.rect_teamExp.sizeDelta.x

    self.go_fail_cheng = self.an_fail.transform:Find("cheng").gameObject
    self.go_fail_gong = self.an_fail.transform:Find("gong").gameObject
    self.go_fail_en_cheng = self.an_fail.transform:Find("en_cheng").gameObject
    self.tex_next = self.an_fail.transform:Find("Next/n"):GetComponent("Text")
    self.successCloseBtn = self.an_success.transform:Find("close"):GetComponent("JButton")
    self.successCloseBtn:SetOnClickLuaCallback(
        function()
            self:SuccessToStory()
        end
    )
    self.successCloseTxt = self.an_success.transform:Find("exitTxt").gameObject
    self.successCloseTxt:SetActive(false)
    self.tr_confirm = self.an_success.transform:Find("confirmBtn")
    self.btn_success = self.an_success.transform:Find("confirmBtn"):GetComponent("JButton")
    self.btn_success:SetOnClickLuaCallback(
        function()
            self:SuccessToStory()
        end
    )

    self.nextBtn = self.an_success.transform:Find("nextBtn"):GetComponent("JButton")
    self.nextBtn:SetOnClickLuaCallback(
        function()
            self:SuccessToStory(true)
        end
    )

    self.nextBtn2 = self.an_success.transform:Find("nextBtn2"):GetComponent("JButton")
    self.nextBtn2:SetOnClickLuaCallback(
        function()
            self:SuccessToStory(true)
        end
    )

    self.btn_fail = self.an_fail.transform:Find("bg"):GetComponent("JButton")
    self.btn_fail:SetOnClickLuaCallback(handler(self, self.ClickToMain))

    self.an_fail.clip.legacy = true

    self.an_success.gameObject:SetActive(false)
    self.an_fail.gameObject:SetActive(false)

    --四个icon
    self.lvUp_btn = self.an_fail.transform:Find("lvUpBtn"):GetComponent("JButton")
    self.lvUp_btn:SetOnClickLuaCallback(handler(self, self.ClickToUpgrade))
    self.dressUp_btn = self.an_fail.transform:Find("dressBtn"):GetComponent("JButton")
    self.dressUp_btn:SetOnClickLuaCallback(handler(self, self.ClickToDressUp))
    self.team_btn = self.an_fail.transform:Find("teamBtn"):GetComponent("JButton")
    self.team_btn:SetOnClickLuaCallback(handler(self, self.ClickToTeam))
    self.skill_btn = self.an_fail.transform:Find("skillBtn"):GetComponent("JButton")
    self.skill_btn:SetOnClickLuaCallback(handler(self, self.ClickToTeamSkill))

    self.go_extra = self.transform:Find("SuccessNew/getextra").gameObject
    self.tex_extra = self.transform:Find("SuccessNew/getextra/tex"):GetComponent("Text")

    self.gameObject:SetActive(false)

    self.tw_next = nil

    self.AgainBtn = self.an_success.transform:Find("againBtn"):GetComponent("JButton")
    self.tr_AgainBtn = self.an_success.transform:Find("againBtn")
    self.AgainBtn:SetOnClickLuaCallback(handler(self, self.OnRestartClick))
    self.AgainBtn_cover = self.an_success.transform:Find("againBtn/cover").gameObject

    self.AgainBtn2 = self.an_fail.transform:Find("againBtn"):GetComponent("JButton")
    self.AgainBtn2:SetOnClickLuaCallback(handler(self, self.OnRestartClick))

    self.tr_TongJiBtn = self.an_success.transform:Find("TongJiBtn")
    self.TongJiBtn = self.an_success.transform:Find("TongJiBtn"):GetComponent("JButton")
    self.TongJiBtn:SetOnClickLuaCallback(handler(self, self.OnShowTongJiClick))
    self.TongJiClose = self.an_success.transform:Find("TongJi/cover"):GetComponent("JButton")
    self.TongJiClose:SetOnClickLuaCallback(handler(self, self.OnCloseTongJiClick))
    self.go_TongJi = self.an_success.transform:Find("TongJi").gameObject
    self.go_TongJi:SetActive(false)
    self.addHeroExpDelay = 2
    self.go_enChengGOng = self.an_success.transform:Find("en_chenggong").gameObject
    self.go_cheng = self.an_success.transform:Find("cheng").gameObject
    self.go_gong = self.an_success.transform:Find("gong").gameObject
    self.go_ui_cn = self.an_success.transform:Find("jieshuan/beijing/ui_cn").gameObject
    self.go_ui_en = self.an_success.transform:Find("jieshuan/beijing/ui_en").gameObject


    self.items = {}
    for i = 0, 9 do
        local _go = self.an_success.transform:Find("scroll/mask/Items/i" .. i).gameObject
        local thi = PveResultItem:New(_go)
        table.insert(self.items, thi)
        thi.gameObject:SetActive(false)
    end

    self.addHeroExpDelay = 2
    self.heroItems = {}
    for i = 0, 3 do
        local _go = self.an_success.transform:Find("TeamHeroItem_GO/TeamHeroItem" .. i).gameObject
        local thi = PveResultTeamHeroItem:New(_go)
        table.insert(self.heroItems, thi)
        thi.gameObject:SetActive(false)
    end

    self.ShiLi = self.an_success.transform:Find("ShiLi").gameObject
    self.ShiLiItems = {}
    for i = 1, 4 do
        local _go = self.an_success.transform:Find("ShiLi/ShiLiItem" .. i).gameObject
        local thi = PveResultShiliItem:New(_go)
        table.insert(self.ShiLiItems, thi)
    end

    --统计伤害
    local tr_heros = self.an_success.transform:Find("TongJi/Heros").gameObject
    self.HeroDmgItem = {}
    for i = 0, 3 do
        local _go = tr_heros.transform:GetChild(i).gameObject
        _go:SetActive(false)
        table.insert(self.HeroDmgItem, _go)
    end

    self.cond1 = StageCondItem:New(self.an_success.transform:Find("achieve1"))
    self.cond2 = StageCondItem:New(self.an_success.transform:Find("achieve2"))
    self.cond2Line = self.an_success.transform:Find("t5")

    self.cond1Line = self.an_success.transform:Find("t4").gameObject

    self.bossPointLine = self.an_success.transform:Find("t7").gameObject
    self.bossPoint = self.an_success.transform:Find("bossPoint").gameObject
    self.pointNum = self.bossPoint.transform:Find("num"):GetComponent("Text")

    local bossObj = self.an_success.transform:Find("bossObjs")
    self.bossObj = bossObj.gameObject

    bossObj:Find("againBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnRestartBossClick))
    bossObj:Find("helpBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnBossHelpClick))
    bossObj:Find("confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.SuccessToStory))

    self.repeatTipGo = self.transform:Find("repeatGo").gameObject
    self.repeatTipTxt = self.transform:Find("repeatGo/tip"):GetComponent("Text")
    local btnStop = self.transform:Find("repeatGo/btnStop"):GetComponent("JButton")
    btnStop:SetOnClickLuaCallback(handler(self, self.terminateRepetition))
    self.repeatTipGo:SetActive(false)

    if getCurrentLan() == "English" then
        self.AgainBtn2_rect = self.an_fail.transform:Find("againBtn/bg"):GetComponent("RectTransform")
        self.AgainBtn2_rect.sizeDelta = Vector2(220, 52)

        self.tr_cond1 = self.an_success.transform:Find("achieve1")
        self.tr_cond2 = self.an_success.transform:Find("achieve2")
        self.rect_cond1 = self.tr_cond1:GetComponent("RectTransform")
        self.rect_cond2 = self.tr_cond2:GetComponent("RectTransform")
        self.cond1Line = self.an_success.transform:Find("t4")
        self.cond2Line = self.an_success.transform:Find("t5")

        self.ts = {}

        for i = 1, 6 do
            self.ts[i] = self.an_success.transform:Find("t" .. i .. "/t")
            self.ts[i].gameObject:SetActive(false)
        end
        self.tr_cond1.transform.localPosition = Vector3(-250.819, 151, 0)
        self.tr_cond2.transform.localPosition = Vector3(182.5, 151, 0)
        self.cond1Line.transform.localPosition = Vector3(-99.4, 200, 0)
        self.cond2Line.transform.localPosition = Vector3(333, 200, 0)
        self.rect_cond1.sizeDelta = Vector2(397.5, 29)
        self.rect_cond2.sizeDelta = Vector2(397.5, 29)
    end

    return self
end

function ShowResultPve:destruct()
    self.battleScene = nil
    self.onend = nil
end

function ShowResultPve:onSuccessAnimFirstPhaseEnd()
    --copyBlackBorder(self.tr_success)
    self:checkRepeatState()
end

function ShowResultPve:terminateRepetition()
    BattleData.repeatCount = 0
    BattleData.repeatMax = 0
    self:checkRepeatState()
end

function ShowResultPve:onAnimEnd()
    if BattleData.repeatCount > 0 then
        coroutine.start(
            function()
                if not AsyncUI.wait(3) then return end

                if BattleData.repeatCount > 0 then
                    self:OnRestartClick()
                end
            end,
            self.transform
        )
    end
end

function ShowResultPve:runTutoConfirm()
    return AsyncUI.run(function()
    -- body
    --强制教程第一关结束
    if self.battleScene.tuto_stage == 1 then
        --强制教程第二关
        GBIns:saveTuto(
            "stg1",
            AsyncUI.action(function()
                local st =
                    AsyncUI.new(StoryScene, self.transform, "tutorial/StageTuto/stage-1-end", function()
                        --保存教程状态
                        BattleData.pms = {}
                        BattleData.pms.isTuto = true --教程关卡
                        BattleData.pms.tuto_stage = 3 --移动教学
                        BattleData.pms.from_forcetuto = true --是否是强制教程
                        SwitchToScene("BattleScene")
                    end)

                -- st:registerFuncWithName(
                --     "Continue",
                --     function(_onend)
                --         BattleData.pms = {}
                --         BattleData.pms.isTuto = true --教程关卡
                --         BattleData.pms.tuto_stage = 3 --移动教学
                --         BattleData.pms.from_forcetuto = true --是否是强制教程
                --         st:EndStory()
                --         SwitchToScene("BattleScene")
                --         --_onend()
                --     end
                -- )
                -- st:registerFuncWithName(
                --     "Cancel",
                --     function(_onend)
                --         st:EndStory()
                --         GBIns:saveTuto(
                --             "stg4",
                --             function()
                --                 --保存教程状态
                --                 SwitchToScene("MainScene")
                --             end,
                --             function()
                --             end,
                --             true
                --         )
                --     end
                -- )
            end, true, false),
            function()
            end,
            true
        )
    elseif self.battleScene.tuto_stage == 3 then
        GBIns:saveTuto(
            "stg3",
            AsyncUI.action(function()
                --保存教程状态

                local st =
                    AsyncUI.new(StoryScene, self.transform, "tutorial/StageTuto/stage-2-end", function()
                        BattleData.pms = {}
                        BattleData.pms.isTuto = true --教程关卡
                        BattleData.pms.tuto_stage = 4 --移动教学
                        BattleData.pms.from_forcetuto = true --是否是强制教程
                        SwitchToScene("BattleScene")
                    end)
                -- st:registerFuncWithName(
                --     "Continue",
                --     function(_onend)
                --         BattleData.pms = {}
                --         BattleData.pms.isTuto = true --教程关卡
                --         BattleData.pms.tuto_stage = 4 --移动教学
                --         BattleData.pms.from_forcetuto = true --是否是强制教程
                --         st:EndStory()
                --         SwitchToScene("BattleScene")
                --     end
                -- )
                -- st:registerFuncWithName(
                --     "Cancel",
                --     function(_onend)
                --         st:EndStory()
                --         GBIns:saveTuto(
                --             "stg4",
                --             function()
                --                 --保存教程状态
                --                 SwitchToScene("MainScene")
                --             end,
                --             function()
                --             end,
                --             true
                --         )
                --     end
                -- )
            end, true, false),
            function()
            end,
            true
        )
    elseif self.battleScene.tuto_stage == 4 then

        AsyncUI.new(StoryScene, self.transform, "tutorial/StageTuto/stage-3-end", function()
                self.battleScene.transform.gameObject:SetActive(false)
                GBIns:saveTuto(
                    "stg4",
                    function()
                        --保存教程状态
                        SwitchToScene("MainScene")
                    end,
                    function()
                    end,
                    true
                )
            end)
    self.tr_success.gameObject:SetActive(false)
    end

    --[[
    local cfg = TutoConfig.instance():getCfgWithId(26)

    -- and self.battleScene.tuto_stage == 1
    if self.battleScene.tuto_stage == 2 then
        cfg = TutoConfig.instance():getCfgWithId(42)
    end
    local tg_btn = GameObject.Find("Battle(Clone)/CVS/ResultPve/SuccessNew/confirmBtn")
    TutoBox:ShowCfg(cfg,tg_btn.gameObject)

    ]]

    end)
end

--加载角色立绘
function ShowResultPve:LoadHeroFg(HInfo)
    --切换立绘
    local tr_parent = self.transform:Find("SuccessNew/charPos")
    local hego = tr_parent:Find("heroSp")
    if hego ~= nil then
        destroy(hego.gameObject)
    end

    local skin = ""
    if HInfo.skinid > 0 then
        skin = "_" .. HInfo.skinid
    end
    local spID = HInfo.id .. skin

    resMgr:LoadFgHeroSelectAysn(
        spID,
        function(go)
            -- body
            local Spine = go
            Spine.name = "heroSp"
            Spine.transform:SetParent(tr_parent)
            Spine.transform.localPosition = Vector3.zero
            Spine.transform.localScale = Vector3(1, 1, 1)
            go:SetActive(true)
            Spine:GetComponent("Image").raycastTarget = false
            --if spID == "10001" or spID == 10001 then
            if self.battleScene.isTuto then
                go:GetComponent("Image").material = nil
            end
        end
    )
end

function ShowResultPve:Show(rs, isWin, dps)
    --[[
    
    ShiLi:SetActive(false);
    JiBan:SetActive(false);
    EasyTouch.SetEnabled(false);
    BattleController.HideAllUnitsBorder();
    ]]
    if self.gameObject.activeSelf then
        do
            return
        end
    end

    if isENChannel() then
        if getCurrentLan() == "Thai" or getCurrentLan() == "English" then
            self.go_enChengGOng:SetActive(true)
            self.go_fail_cheng:SetActive(false)
            self.go_fail_gong:SetActive(false)
            self.go_fail_en_cheng:SetActive(true)
            self.go_cheng:SetActive(false)
            self.go_gong:SetActive(false)
            self.go_ui_en:SetActive(true)
            self.go_ui_cn:SetActive(false)
        else
            self.go_fail_cheng:SetActive(true)
            self.go_fail_gong:SetActive(true)
            self.go_fail_en_cheng:SetActive(false)
            self.go_enChengGOng:SetActive(false)
            self.go_cheng:SetActive(true)
            self.go_gong:SetActive(true)
            self.go_ui_cn:SetActive(true)
            self.go_ui_en:SetActive(false)
        end
    else
        self.go_fail_cheng:SetActive(true)
        self.go_fail_gong:SetActive(true)
        self.go_fail_en_cheng:SetActive(false)
        self.go_enChengGOng:SetActive(false)
        self.go_cheng:SetActive(true)
        self.go_gong:SetActive(true)
        self.go_ui_cn:SetActive(true)
        self.go_ui_en:SetActive(false)
    end

    --[[
    var step = TutoMgr.CurrentStep;
    if (step != null && step.ShowTiming == TutoShowTiming.ResultReady)
    {
        TutoMgr.ShowStep();
    }
    ]]
    self.doLvUp = false

    self.bossObj:SetActive(false)
    self.bossPoint:SetActive(false)
    self.bossPointLine:SetActive(false)

    local ggc = import("Config/data/GameConfig")
    if isWin then
        SoundUtil.instance():playBGM(ggc.win_bgm)

        self.btn_success.gameObject:SetActive(true)
        self.nextBtn.gameObject:SetActive(false)
        self.nextBtn2.gameObject:SetActive(false)
        self.AgainBtn.gameObject:SetActive(true)
        local nowCfg = StageConfig.instance():getCfgWithId(self.battleScene.battleLogic.stageID)

        if (nowCfg.stype == 1 or nowCfg.stype == 8) and GBIns:IsStageDone(101) == false then
            local nextStageId = self:getNextStageId()
            self.btn_success.gameObject:SetActive(nextStageId == nil)
            self.nextBtn.gameObject:SetActive(nextStageId ~= nil)
        end
        if nowCfg.stype == 9 then
            local nextStageId = self:getNextStageId()
            self.AgainBtn.gameObject:SetActive(nextStageId == nil)
            self.nextBtn2.gameObject:SetActive(nextStageId ~= nil)
        end
    else
        SoundUtil.instance():playBGM(ggc.lose_bgm)
    end

    self.btn_success.enabled = true

    self.gameObject:SetActive(true)
    self.an_success.gameObject:SetActive(false)
    self.an_fail.gameObject:SetActive(false)

    --胜利语音
    local voice = {}
    local Heros = {}
    local my_team = self.battleScene.battleLogic.my_team

    for i = 1, #my_team do
        local teamH = my_team[i]
        local isOk = false
        if self.battleScene.battleLogic.stageID == 1 then --教程只显示赵玥
            if teamH.cfg_id == 10001 then
                isOk = true
            end
        else
            if teamH.cfg_id < 20000 then
                isOk = true
            end
        end
        if isOk then
            table.insert(voice, teamH.cfg_id)
            table.insert(Heros, teamH)
        end
    end
    if self.IS_BOSS_BATTLE or #Heros == 0 then
        local myDeadHeros = self.battleScene.battleLogic.dead_heros.t1
        for k, v in pairs(myDeadHeros) do
            if v.cfg_id < 20000 then
                table.insert(voice, v.cfg_id)
                table.insert(Heros, v)
            end
        end
    end
    if #voice > 0 then
        math.randomseed(os.time())
        local index = math.random(#voice)
        if isWin or self.IS_BOSS_BATTLE then
            LuaResManager:PlayVoice(voice[index] .. "_win")
            --加载角色
            self:LoadHeroFg(Heros[index])
        else
            LuaResManager:PlayVoice(voice[index] .. "_fail")
        end
    end

    self.go_extra:SetActive(false)

    if isWin then
        --[[
        var stage = AssetMgr.StageDic[LocalInfoMgr.Info.CurStage];
        GB.LogError("GB.Entrance:" + GB.Entrance.ToString());
        if (GB.Entrance == BattleEntrance.Daily)
        {
            go_extra:SetActive(true);
            tex_extra.text = string.Format("每日双倍奖励（{0}/3）",3- GB.ChapDic[stage.ChaptId].RewardX2);
        }
        else
        {
            go_extra:SetActive(false);
        }
        ]]
        --EasyTouch.SetEnabled(false);

        self.an_success.gameObject:SetActive(true)

        --local isHaveTuo = TutoMgr.CurrentStep;
        local isHaveTuo = false
        if isHaveTuo or self.battleScene.battleLogic.stageID == 1 then
            self.an_success:SetInteger("state", 2)
        else
            self.an_success:SetInteger("state", 1)
            SeManager.Instance:PlaySe("battle_victory")
        end

        --道具掉落
        for i = 1, 10 do
            self.items[i].gameObject:SetActive(false)
        end

        if rs ~= nil then
            --道具掉落
            local its = rs.show_items
            if its ~= nil and #its > 0 then
                local index = 1
                for k, v in pairs(its) do
                    for itemid, count in pairs(v) do
                        self.items[index].gameObject:SetActive(true)
                        local itJo = ItemDic.instance():getItemCfgWithId(itemid)
                        self.items[index]:Refesh(itJo, count)
                        index = index + 1
                    end
                end
            else
                its = rs.items
                local index = 1
                for k, v in pairs(its) do
                    self.items[index].gameObject:SetActive(true)
                    local itJo = ItemDic.instance():getItemCfgWithId(k)
                    self.items[index]:Refesh(itJo, v)
                    index = index + 1
                end
            end

            --角色等级
            local heroDiffs = rs.heroDiff
            if self.battleScene.isTuto then
                local hero = GBIns:getHeroWithHeroId(10006)
                if hero then
                    table.insert(
                        heroDiffs,
                        {
                            isFakeData = true,
                            hid = 10006,
                            star2 = hero.star2,
                            oldLv = hero.lv,
                            newLv = hero.lv,
                            oldExp = hero.exp,
                            newExp = hero.exp,
                            skin = hero.skin
                        }
                    )
                else
                    table.insert(
                        heroDiffs,
                        {
                            isFakeData = true,
                            hid = 10006,
                            star2 = 1,
                            oldLv = 1,
                            newLv = 1,
                            oldExp = 0,
                            newExp = 0,
                            skin = 0
                        }
                    )
                end
            end

            for i = 1, 4 do
                self.heroItems[i].gameObject:SetActive(false)
            end
            for i, v in ipairs(heroDiffs) do
                self.heroItems[i].gameObject:SetActive(true)
                self.heroItems[i]:ShowCardSuccess(v, self.addHeroExpDelay)
            end

            --战队等级
            local teamInfo = rs.teamDiff

            local LvNow = teamInfo.oldLv
            self.team_lv.text = GetUITransTex(10047) .. LvNow
            local stageID = self.battleScene.battleLogic.stageID
            local addExp = StageConfig.instance():getCfgWithId(stageID).team_exp
            addExp = addExp or 0
            self.team_addExp.text = "+" .. addExp

            --老的经验
            local e_now = teamInfo.oldExp
            local e_max = TeamExp[teamInfo.oldLv].exp
            local ww = self.teamExp_w * (e_now / e_max)

            local e_now2 = teamInfo.newExp
            local e_max2 = TeamExp[teamInfo.newLv].exp
            local ww2 = self.teamExp_w * (e_now2 / e_max2)

            local hh = self.rect_teamExp.sizeDelta.y
            self.rect_teamExp.sizeDelta = Vector2(ww, hh)
            --新的经验
            self.team_lvUp:SetActive(false)
            local perTime = 0.7

            local AddLv = teamInfo.newLv - teamInfo.oldLv
            self.addHeroExpDelay = 2
            if ww2 == 0 then
                self.team_addExp.gameObject:SetActive(false)
            end
            if AddLv <= 0 then
                self.rect_teamExp:DOSizeDelta(Vector2(ww2, hh), perTime):SetDelay(self.addHeroExpDelay)
            else
                self.doLvUp = true
                self.btn_success.gameObject:SetActive(true)
                self.nextBtn.gameObject:SetActive(false)
                -- self.rect_teamExp:DOSizeDelta(Vector2(self.teamExp_w, hh), perTime):SetDelay(self.addHeroExpDelay):OnComplete(

                -- funcToTweenAction(
                --     function (  )
                --         self.team_lvUp:SetActive(true);
                --         self.rect_teamExp.sizeDelta =Vector2(0, hh);
                --         LvNow=LvNow+1;
                --         self.team_lv.text = GetUITransTex(10047) ..LvNow;
                --     end
                -- )

                -- );

                -- self.addHeroExpDelay =self.addHeroExpDelay+ perTime;

                for ii = 1, AddLv do
                    self.rect_teamExp:DOSizeDelta(Vector2(self.teamExp_w, hh), perTime):SetDelay(self.addHeroExpDelay):OnComplete(
                        funcToTweenAction(
                            function()
                                self.rect_teamExp.sizeDelta = Vector2(0, hh)
                                LvNow = LvNow + 1
                                self.team_lv.text = GetUITransTex(10047) .. LvNow
                                if ii == AddLv and self.onlvupdelegate ~= nil then
                                    self.onlvupdelegate(
                                        function()
                                        end
                                    ) --播放升级动画
                                end
                            end
                        )
                    )

                    self.addHeroExpDelay = self.addHeroExpDelay + perTime
                end

                self.rect_teamExp:DOSizeDelta(Vector2(ww2, hh), perTime):SetDelay(self.addHeroExpDelay)
            end

            --势力进度
            self.ShiLi:SetActive(true)
            for i, v in ipairs(self.ShiLiItems) do
                local rj = Relation2Config.instance():getCfgById(i)
                if GBIns:getLv() < rj.cond then
                    v.gameObject:SetActive(false)
                else
                    v:SetItem(rj, nil)
                end
            end
            local jibanDiffs = rs.shili_update
            for i, v in ipairs(jibanDiffs) do
                local jb = v
                local id = tonumber(jb.shili)
                if id <= 4 then
                    local RJ = Relation2Config.instance():getCfgById(id)
                    self.ShiLiItems[id]:SetItem(RJ, jb)
                end
            end

            --DPS统计
            local ChangedHeros = dps

            local MaxDPS = ChangedHeros[1].DmgMake

            for i = 1, #self.HeroDmgItem do
                self.HeroDmgItem[i]:SetActive(false)
            end

            for i = 1, #ChangedHeros do
                if i <= #self.HeroDmgItem then
                    local HInfo = GBIns:getHeroWithHeroId(ChangedHeros[i].UnitID)
                    if HInfo ~= nil then
                        local heroJo = UnitConfig.instance():getCfgWithId(HInfo.hid)

                        self.HeroDmgItem[i].transform:Find("num"):GetComponent("Text").text = GetUITransTex(10436) .. ChangedHeros[i].DmgMake

                        self.HeroDmgItem[i].transform:Find("element"):GetComponent("Image").sprite = DD.SkillAtlas["attr_" .. heroJo.element]

                        --切换q版
                        local hego = self.HeroDmgItem[i].transform:Find("heroSp")
                        if hego ~= nil then
                            destroy(hego.gameObject)
                        end

                        local skin = ""
                        if HInfo.skin > 0 then
                            skin = "_" .. HInfo.skin
                        end
                        local spID = heroJo.sid .. skin

                        newSpine("battle", spID,
                            function(spineObject)
                                local Spine = spineObject
                                Spine.name = "heroSp"
                                Spine.transform:SetParent(self.HeroDmgItem[i].transform)
                                Spine.transform.localPosition = Vector3.zero
                                Spine.transform.localScale = Vector3(114, 114, 1)
                                Spine.transform.localPosition = Vector3(0, -94, 0)
                                if Spine.transform:GetChild(0):GetComponent("SkeletonAnimation") ~= nil then
                                    local sp = Spine.transform:GetChild(0):GetComponent("SkeletonAnimation")
                                    sp.gameObject.layer = 11
                                    sp:GetComponent("Renderer").sortingOrder = 50 --改变层级
                                end
                            end
                        )

                        self.HeroDmgItem[i]:SetActive(true)
                        if i == 1 then
                            if ChangedHeros[i].DmgMake == 0 then
                                self.HeroDmgItem[i].transform:Find("cover").transform.localScale = Vector3(0, 1, 1)
                            else
                                self.HeroDmgItem[i].transform:Find("cover").transform.localScale = Vector3(1, 1, 1)
                            end
                        else
                            if ChangedHeros[i].DmgMake == 0 then
                                self.HeroDmgItem[i].transform:Find("cover").transform.localScale = Vector3(0, 1, 1)
                            else
                                if MaxDPS ~= 0 then
                                    local scaleX = ChangedHeros[i].DmgMake / MaxDPS
                                    if scaleX < 0 then
                                        scaleX = 0
                                    end
                                    self.HeroDmgItem[i].transform:Find("cover").transform.localScale = Vector3(scaleX, 1, 1)
                                else
                                    self.HeroDmgItem[i].transform:Find("cover").transform.localScale = Vector3(1, 1, 1)
                                end
                            end
                        end
                    end
                end
            end

            local st = GBIns:getStageWithSId(stageID)
            local SJO = StageConfig.instance():getCfgWithId(stageID)

            if st ~= nil and st.cond1 ~= nil and tonumber(st.cond1) > 0 then
                local scond = StageCondConfig.instance():getCfgWithID(SJO.win_cond)
                local scond2 = StageCondConfig.instance():getCfgWithID(SJO.cond1)
                self.cond1.gameObject:SetActive(true)
                self.cond1:SetCond(true, SJO.WinRewards, scond)

                if st.cond2 ~= nil and tonumber(st.cond2) > 0 then
                    self.cond2.gameObject:SetActive(true)
                    self.cond2Line.gameObject:SetActive(true)
                    self.cond2:SetCond(true, SJO.Cond1Rewards, scond2)
                else
                    self.cond2:SetCond(false, SJO.Cond1Rewards, scond2)
                end

                if scond2 == nil then
                    self.cond2Line.gameObject:SetActive(false)
                end
            else
                self.cond1.gameObject:SetActive(false)
                self.cond2.gameObject:SetActive(false)
                self.cond2Line.gameObject:SetActive(false)
            end

            --爬塔不显示
            if SJO.stype == 2 or SJO.stype == 0 then
                self.AgainBtn_cover:SetActive(true)
                self.AgainBtn.enabled = false
            else
                self.AgainBtn_cover:SetActive(false)
                self.AgainBtn.enabled = true
            end

            if self.IS_BOSS_BATTLE then
                -- if true then
                self.cond1.gameObject:SetActive(false)
                self.cond2.gameObject:SetActive(false)
                self.cond2Line.gameObject:SetActive(false)
                self.cond1Line:SetActive(false)

                self.bossPoint:SetActive(true)
                self.bossPointLine:SetActive(true)

                self.buy_energy = rs.boss_data.buy_energy
                self.energy = rs.boss_data.energy
                self.pointNum.text = rs.boss_data.add_score

                local isDie = rs.boss_data.is_die

                if isDie == 1 then
                    self.bossObj.transform:Find("againBtn"):GetComponent("JButton").enabled = false
                    self.bossObj.transform:Find("helpBtn"):GetComponent("JButton").enabled = false
                    self.bossObj.transform:Find("againBtn/cover").gameObject:SetActive(true)
                    self.bossObj.transform:Find("helpBtn/cover").gameObject:SetActive(true)
                else
                    self.bossObj.transform:Find("againBtn"):GetComponent("JButton").enabled = true
                    self.bossObj.transform:Find("helpBtn"):GetComponent("JButton").enabled = true
                    self.bossObj.transform:Find("againBtn/cover").gameObject:SetActive(false)
                    self.bossObj.transform:Find("helpBtn/cover").gameObject:SetActive(false)
                end

                local isSelf = rs.boss_data.is_self

                if not isSelf then
                    self.bossObj.transform:Find("helpBtn"):GetComponent("JButton").enabled = false
                    self.bossObj.transform:Find("helpBtn/cover").gameObject:SetActive(true)
                end

                self.btn_success.gameObject:SetActive(false)
                self.nextBtn.gameObject:SetActive(false)
                self.nextBtn2.gameObject:SetActive(false)
                self.AgainBtn.gameObject:SetActive(false)

                self.bossObj:SetActive(true)
            end
        else
            self.team_lv.text = GetUITransTex(10047) .. 1
            self.team_addExp.text = "+" .. 0
        end

        --双倍的章节：次数情况
        --local day_chaps=json.decode(rs.day_chaps);
        --logError(#day_chaps);

        if (rs.double_rew or 0) >= 2 then
            self.go_extra:SetActive(true)
        end
    else
        self.an_fail.gameObject:SetActive(true)

        if self.tw_next ~= nil then
            self.tw_next:Kill()
        end
        self.tex_next.color = Color(1, 1, 1, 1)
        self.tw_next = self.tex_next:DOFade(0, 1):SetLoops(-1, DG.Tweening.LoopType.Yoyo)
        self.an_fail:Play()
    end

    if self.battleScene.isTuto and self.battleScene.battleLogic.from_forcetuto == true then
        LG.GB.LockUINum = LG.GB.LockUINum + 1
        coroutine.start(
            function()
                if not AsyncUI.wait(3.5) then return end
                LG.GB.LockUINum = LG.GB.LockUINum - 1
                self.battleScene:disableAllJButton()
                --self.battleScene:enableJButton("Battle(Clone)/CVS/ResultPve/SuccessNew/confirmBtn", nil)

                self:runTutoConfirm() --开始游戏
            end,
            self.transform
        )
    else
        -- self:checkRepeatState()
    end
    if self.battleScene.battleLogic.stageID == 1 then
        self.tr_AgainBtn.gameObject:SetActive(false)
        self.tr_confirm.gameObject:SetActive(false)
        self.tr_TongJiBtn.gameObject:SetActive(false)
    end

    self.battleScene:DelWeather()
end

function ShowResultPve:checkRepeatState()
    --DD:EmptyBackBtn()
    --DD:AddBackBtn(handler(self, self.SuccessToStory))
    if not self.IS_BOSS_BATTLE then
        -- if false then
        local haveNext = false
        local nowCfg = StageConfig.instance():getCfgWithId(self.battleScene.battleLogic.stageID)

        if nowCfg and (nowCfg.stype == 1 or nowCfg.stype == 8) and GBIns:IsStageDone(101) == false and self.doLvUp == false then
            local nextStageId = self:getNextStageId()
            haveNext = nextStageId ~= nil
        end

        local showRepeat = BattleData.repeatCount > 0

        self.repeatTipGo:SetActive(showRepeat)
        self.repeatTipTxt.text = string.format(GetUITransTex(10824), BattleData.repeatMax - BattleData.repeatCount, BattleData.repeatMax)
        self.btn_success.gameObject:SetActive(not showRepeat and not haveNext)
        self.nextBtn.gameObject:SetActive(not showRepeat and haveNext)

        --AGAIN btn 状态无法改变，在其他动画里状态被锁住了
        self.AgainBtn.gameObject:SetActive(not showRepeat)
        self.AgainBtn2.gameObject:SetActive(not showRepeat)
        coroutine.start(
            function()
                if not AsyncUI.wait(2) then return end
                self.successCloseTxt:SetActive(not showRepeat)
            end,
            self.transform
        )
    end
end

function ShowResultPve:OnShowTongJiClick()
    self.go_TongJi:SetActive(true)
end

function ShowResultPve:OnCloseTongJiClick()
    self.go_TongJi:SetActive(false)
end

function ShowResultPve:doSuccessToStory(toNext)
    return AsyncUI.run(function()
    local stageID = self.battleScene.battleLogic.stageID

    print(stageID)
    --非pvp
    if stageID ~= nil then
        local stage = StageConfig.instance():getCfgWithId(stageID)
        local st = GBIns:getStageWithSId(stageID)

        local ishaveStory = false

        if stage ~= nil then
            if stage.stype == 1 then
                if st == nil or tonumber(st.played) == 1 then
                    ishaveStory = true
                end
            elseif stage.stype == 2 then
                --end
                --if GBIns:getTowerLevel() >= GBIns:getTowerMaxLevel() then
                ishaveStory = true
            elseif stage.stype == 7 then
                ishaveStory = true
            elseif stage.stype == 8 then
                if st == nil or tonumber(st.played) == 1 then
                    ishaveStory = true
                end
            end
        end

        if BattleData.repeatCount > 0 then
            ishaveStory = false
        end

        if ishaveStory then
            local t_info = string.format("%s_%s", "pve_after", stageID)
            local storyCfg = StoryConfig.instance():getCfgWithTrigger(t_info)
            if storyCfg == nil then
                self:AfterStory(toNext)
                return
            end

            deleteBlackBorder(self.tr_success)

            local storyConroller =
                AsyncUI.new(StoryControllerLayer, self.transform, function()
                end, function()
                end)
    self.tr_success.gameObject:SetActive(false)

            storyConroller:PlayStageStory(
                "pve_after",
                stageID,
                function()
                    SoundUtil.instance():stopBGM()
                    self:AfterStory(toNext)
                end
            )

            return
        end
    end

    self:AfterStory(toNext)

    end)
end

function ShowResultPve:SuccessToStory(toNext)
    if BattleData.repeatCount > 0 then
        return
    end
    --EasyTouch.SetEnabled(true);
    --BattleController.HideAllUnitsBorder();
    --BattleController.ShowAllClider(false);
    self:doSuccessToStory(toNext)
end

function ShowResultPve:AfterStory(toNext)
    --StoryController.Instance.Show(false);
    -- self.gameObject:SetActive(false)

    self.battleScene:BlackAllElement()
    GBIns.isPlayNewStage = false
    if not toNext then
        self:AfterClickToMain()
    else
        local nextStageId = self:getNextStageId()

        if nextStageId then
            GBIns:startBattle(
                GBIns.cur_team,
                nextStageId,
                function(data)
                    -- body
                    BattleData.pms = data
                    SwitchToScene("BattleScene") --跳转到战斗场景
                end,
                function()
                    -- body
                    self:AfterClickToMain()
                end
            )
        else
            PopBox:ShowPopID(20195)
        end
    end
end

function ShowResultPve:getNextStageId()
    local nowStageId = self.battleScene.battleLogic.stageID
    local nowStageJo = StageConfig.instance():getCfgWithId(nowStageId)
    local nowChapter = nowStageJo.chapter
    local nowType = nowStageJo.stype
    local unlockDic = StageConfig.instance():getUnlockIds(nowStageId)
    local nextStageId = nil
    if nowType ~= 1 and nowType ~= 8 and nowType ~= 9 then
        return nil
    end
    if unlockDic ~= nil then
        for k, v in pairs(unlockDic) do
            local cfg = StageConfig.instance():getCfgWithId(v)
            if cfg and cfg.stype == nowType and cfg.chapter == nowChapter then
                if cfg.stype == 1 then
                    if (cfg.chapter or 0) % 100 > MAXCHAPTER then
                        return nil
                    end
                elseif cfg.stype == 8 then
                    local huodong = ActiveConfig.investigate
                    if huodong == nil then
                        return nil
                    end
                    local normalStages = huodong.normalStage
                    local now = GBIns:GetServerTime()
                    for _, chapter in ipairs(normalStages) do
                        local stages = chapter.zone_stages
                        local zoneStart = chapter.start_time
                        if now > zoneStart then
                            for _, stage in pairs(stages) do
                                if tonumber(v) == tonumber(stage.id) then
                                    return v
                                end
                            end
                        end
                    end
                    local secretStages = huodong.secretStage
                    for _, chapter in ipairs(secretStages) do
                        local zoneStart = chapter.start_time
                        if now > zoneStart then
                            local stage = chapter.zone_stages[1]
                            if stage ~= nil and tonumber(stage.id) == tonumber(v) then
                                return v
                            end
                        end
                    end
                    return nil
                end
                return v
            end
        end
    end
    return nil
end
function ShowResultPve:ClickToUpgrade()
    if BattleData.repeatCount > 0 then
        return
    end
    UpgradeFrom = 1

    self:AfterClickToMain()
end

function ShowResultPve:ClickToDressUp()
    if BattleData.repeatCount > 0 then
        return
    end
    DressUpFrom = 1

    self:AfterClickToMain()
end
function ShowResultPve:ClickToTeam()
    if BattleData.repeatCount > 0 then
        return
    end
    TeamFrom = 1
    self:AfterClickToMain()
end

function ShowResultPve:ClickToTeamSkill()
    if BattleData.repeatCount > 0 then
        return
    end
    TeamSkillFrom = 1

    self:AfterClickToMain()
end

function ShowResultPve:ClickToMain()
    if BattleData.repeatCount > 0 then
        return
    end
    --[[
        var step = TutoMgr.CurrentStep;
        if (step != null)
        {
            //新手引导直接退回主界面
            BattleController.br = null;
            GB.GoToTitle();
            return;
        }
        SwitchScene.Insatnce.MakeSwitch(AfterClickToMain);
    ]]
    self:AfterClickToMain()
end

function ShowResultPve:AfterClickToMain()
    --[[
        BattleController.ClearAll();

        AudioManager.Instance.PlayBGM("main");
        gameObject:SetActive(false);
        SeManager.Instance.StopLoopSe("run");
        BattleController.GoToMain();

    ]]
    -- self:Hide();
    --destroy(self.gameObject);

    if self.battleScene.isTuto and self.battleScene.battleLogic.from_forcetuto then
        TutoBox:CloseAllTuto()
    end

    self.onend()

    --SceneManager.LoadScene("BattleScene");--跳转场景
end

function ShowResultPve:OnBossHelpClick()
    local bossId = BattleData.boss_id

    --重新拉去一次boss的信息
    GBIns:getBossInfo(
        bossId,
        AsyncUI.action(function(bossInfo)
            --是否超时了
            local isOverTime = false
            if bossInfo.boss_time > 0 then
                local bt = GBIns:GetServerTime() - bossInfo.boss_time
                local leftTime = GConfig.sboss_resettime - bt
                if leftTime <= 0 then
                    isOverTime = true
                end
            end

            --boss已经死了
            if bossInfo.die == 1 then
                PopBox:ShowPopID(20216)
            elseif isOverTime then
                PopBox:ShowPopID(20217)
            else
                --self.bossInvite:Show(true,bossInfo);
                local bossInvite = AsyncUI.new(BossInvite, self.transform)
                bossInvite:Show(true, bossInfo)
            end
        end, true, false),
        function()
        end
    )
end

function ShowResultPve:BuyEnergy(num)
    local useNum = ((math.floor(self.buy_energy / 20) + 1) * 10) * num

    local name1 = ItemDic.instance():getItemCfgWithId(2).name
    local name2 = ItemDic.instance():getItemCfgWithId(215).name

    PopTalkBox:ShowContentWithIdAndItemifno4(
        10014,
        useNum,
        name1,
        num,
        name2,
        function()
            local haveNum = GBIns:getItemCountById(2)
            if useNum > haveNum then
                PopBox:ShowPopID(20218)
            else
                GBIns:buyEnergy(
                    num,
                    function(data)
                        self.buy_energy = data.buy_energy
                        self.energy = data.energy
                        self.energy_time = data.energy_time
                        PopBox:ShowPopID(20219)
                    end,
                    function()
                    end
                )
            end
        end
    )
end

function ShowResultPve:OnRestartBossClick()
    return AsyncUI.run(function()
    local bossId = BattleData.boss_id
    local style = BattleData.boss_pms.style

    local needPoint = style

    --能量点不足
    if self.energy < needPoint then
        PopBox:ShowPopID(20220)

        local bossBuy =
            AsyncUI.new(BossBuyBox, self.transform, function(num)
                self:BuyEnergy(num)
            end)
        local pms = {}
        pms.price = (math.floor(self.buy_energy / 20) + 1) * 10
        pms.maxBuyNum = (math.floor(self.buy_energy / 20) + 1) * 20 - self.buy_energy
        bossBuy:Show(true, pms)

        return
    end

    --重新拉去一次boss的信息
    GBIns:getBossInfo(
        bossId,
        function(bossInfo)
            --是否超时了
            local isOverTime = false
            if bossInfo.boss_time > 0 then
                local bt = GBIns:GetServerTime() - bossInfo.boss_time
                local leftTime = GConfig.sboss_resettime - bt
                if leftTime <= 0 then
                    isOverTime = true
                end
            end

            --boss已经死了
            if bossInfo.die == 1 then
                PopBox:ShowPopID(20216)
            elseif isOverTime then
                PopBox:ShowPopID(20217)
            else
                local StageId = self.battleScene.battleLogic.stageID
                GBIns:startBattle(
                    GBIns.cur_team,
                    StageId,
                    function(data)
                        -- body
                        BattleSceneFrom = "bossbattle" .. "|" .. 1
                        BattleData.pms = data
                        SwitchToScene("BattleScene") --跳转到战斗场景
                    end,
                    function()
                        -- body
                    end,
                    nil,
                    BattleData.boss_pms
                )
            end
        end,
        function()
        end
    )

    end)
end

--[[function ShowResultPve:GetCleanModel(b)

    self.CleanModel =  b

end
--]]
function ShowResultPve:OnRestartClick()
    if self.battleScene.teamLvupLayer ~= nil then
        self.battleScene.teamLvupLayer:onBackClick()
        self.battleScene.teamLvupLayer = nil
    end
    local StageId = self.battleScene.battleLogic.stageID
    if self.battleScene.isTuto then
        local tutoStage = {
            s10 = 1,
            s11 = 3,
            s12 = 4
        }
        BattleData.pms = {}
        BattleData.pms.isTuto = true --教程关卡
        BattleData.pms.tuto_stage = StageId
        BattleData.pms.from_forcetuto = false
        BattleData.pms.seed = 222
        SwitchToScene("BattleScene")
    else
        local isClean = 0
        if self.CleanModel then
            isClean = 1
        end
        GBIns:startBattle(
            GBIns.cur_team,
            StageId,
            function(data)
                -- body
                BattleData.pms = data
                SwitchToScene("BattleScene") --跳转到战斗场景
            end,
            function()
                -- body
            end,
            nil,
            nil,
            isClean
        )
    end
end

function ShowResultPve:Hide()
    --EasyTouch.SetEnabled(true);
    self.gameObject:SetActive(false)
end

return ShowResultPve

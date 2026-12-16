local AsyncUI = require("Utils.AsyncUI")
local RealtimePvpController = {
}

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

local ItemDic = require "Config.ItemDic"
local GameConfig = import("Config.data.GameConfig")

local PveHeroItem2 = import(".Pve.PveHeroItem2")
local ActiveConfig = import("Config.ActiveConfig")

local PVPRankConfig= import("Config.data.PVPRank")
local EventDispatcher = require("Common.EventDispatcher")


function RealtimePvpController:New(parentTransform, onfinished, onAllfinish, beforeInit, onloadcomplete)
    local self = {}
    setmetatable(self, RealtimePvpController)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.beforeInit = beforeInit
    self._uiClass = RealtimePvpController
    return AsyncUI.begin(self, "ControllerLayer.RealtimePvpController_back", AsyncUI.pack(parentTransform, onfinished, onAllfinish, beforeInit), onloadcomplete)
end

function RealtimePvpController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Pvp/RealtimePvpController"
    }, oncomplete)
end

function RealtimePvpController:afterpreload(parentTransform, onfinished, onAllfinish, beforeInit)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    self.beforeInit = beforeInit

    GBIns:pullPvpRank(
        AsyncUI.action(function()
            self:Init()
        end, true, false),
        AsyncUI.action(function()
            logError("拉取排行榜失败")
            self.onfinished()
        end, true, false)
    )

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
        end, true, false)
    )

    --Info
    self.info_name = self.transform:Find("Info/Name"):GetComponent("Text")
    self.info_title = self.transform:Find("Info/Title"):GetComponent("Text")

    self.info_lv = self.transform:Find("Info/Lv/lv"):GetComponent("Text")--玩家段位
    self.info_rank = self.transform:Find("Info/Rank/score"):GetComponent("Text")--玩家排名
    self.info_score = self.transform:Find("Info/Score/lv"):GetComponent("Text")--玩家积分

    self.HandblankIcon = self.transform:Find("Info/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Info/Head/handicon"):GetComponent("Image")

    self.go_score = self.transform:Find("Info/Score").gameObject;
    self.go_star = {};
    self.go_stars = self.transform:Find("Info/Stars").gameObject;
    self.go_stars:SetActive(true);
    for i = 0,4 do
        local img = self.transform:Find("Info/Stars/star ("..i..")"):GetComponent("Image");
        table.insert( self.go_star, img);
    end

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
    self.line = self.transform:Find("PvpSearch/linebg/line"):GetComponent("RectTransform");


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


    self.btn_march1 = self.transform:Find("Battle/StartBtn1"):GetComponent("JButton")
    self.goCant1 = self.btn_march1.transform:Find("cant").gameObject
    self.cantText1 = self.goCant1.transform:Find("t"):GetComponent("Text")
    self.btn_march1:SetOnClickLuaCallback(
        AsyncUI.action(function()
            local canMatch = self:checkMatchPeriod()
            if canMatch then
                self.type=2;
                self:OnMarchClick()
            else
                PopBox:ShowPopID(20194)
            end
        end, true, false)
    )

    self.openTimes = self.transform:Find("Battle/L/tt4"):GetComponent("Text");
    self.openTimes.text="";

    local inMatchPeriod, nextOpenIndex = self:checkMatchPeriod()
    local pvpMatchPeriods = ActiveConfig:getPvpMatchPeriods()
    
    local zoneDif = math.floor(GBIns.timeZoneD/3600)
    for i, v in ipairs(pvpMatchPeriods) do
        self.openTimes.text=self.openTimes.text..(v.startHour - zoneDif) .. ":" .. v.startMinute .. " - " .. (v.endHour - zoneDif) ..":" .. v.endMinute.."\n";
    end

    self.goCant1:SetActive(not inMatchPeriod)
    if not inMatchPeriod then
        local nextPeriod = pvpMatchPeriods[nextOpenIndex]
        self.cantText1.text = (nextPeriod.startHour - zoneDif) .. ":" .. nextPeriod.startMinute .. " - " .. (nextPeriod.endHour - zoneDif) ..":" .. nextPeriod.endMinute
    end


    self.btn_march2 = self.transform:Find("Battle/StartBtn2"):GetComponent("JButton")
    self.btn_march2:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.type=1;
            self:OnMarchClick()
        end, true, false)
    )
    self.goCant2 = self.btn_march2.transform:Find("cant").gameObject
    self.cantText2 = self.goCant2.transform:Find("t"):GetComponent("Text")


    self.Duanwei=self.transform:Find("Info/Duanwei"):GetComponent("Image");
    

    --记录
    self.go_record = self.transform:Find("Record").gameObject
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
    self.go_rank = self.transform:Find("Rank").gameObject
    self.RankList = RealtimePvpRankList:New(self.go_rank.transform)
    self.RankList:SetItems();

    --奖励
    self.go_reward = self.transform:Find("Reward").gameObject
    self.RewardList = RealtimePvpRewardList:New(self.go_reward.transform)
    self.RewardList:SetItems();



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

    EventDispatcher.instance():dispatchEvent("OnRealPVPUIShow");
    

    end)
end

function RealtimePvpController:checkMatchPeriod()
    

    return ActiveConfig:checkIsRealPvpOpen()
end

--显示系统规则
function RealtimePvpController:onRuleBtnClick()

    TutoInfoBox:ShowMultiTutoImg({16,71},nil);

end




function RealtimePvpController:OnMaketeamClick()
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



function RealtimePvpController:RefeshInfo()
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




    if GBIns.myPvpRank== nil or GBIns.myPvpRank==0 then
        self.info_rank.text = "";
    else
        self.info_rank.text = GBIns.myPvpRank
    end

    
    local info=GBIns.pvp;
    if info== nil then
        --段位
        self.info_lv.text = "";
        self.go_score:SetActive(false);
        self.go_stars:SetActive(true);
        for i = 1,#self.go_star do
            self.go_star[i].sprite=DD.SkillAtlas["pvpstar1"];
        end
        self.Duanwei.sprite = DD.SkillAtlas["pvprank_04"];
        self.Duanwei:SetNativeSize();
    else
        for k,v in pairs(PVPRankConfig) do
            if v.id==info.rank then
                self.info_lv.text = v.name;
            end
        end

        --霸主段位
        if info.rank == 1 then
            self.go_stars:SetActive(false);
            self.go_score:SetActive(true);
            self.info_score.text = info.bscore;
        else
            self.go_score:SetActive(false);
            self.go_stars:SetActive(true);
            for i = 1,#self.go_star do
                self.go_star[i].sprite=DD.SkillAtlas["pvpstar1"];
            end
            for i = 1,info.rstar do
                self.go_star[i].sprite=DD.SkillAtlas["pvpstar2"];
            end
        end


        if GBIns.myPvpRank== nil or GBIns.myPvpRank==0 then
            self.Duanwei.sprite = DD.SkillAtlas["pvprank_04"];
            self.Duanwei:SetNativeSize();
        else
            --段位图标
            --前10名
            local idx=GBIns.myPvpRank;
            if idx>0 and idx<=1 then
                self.Duanwei.sprite = DD.SkillAtlas["pvptop_1"]
            elseif idx<=5 then
                self.Duanwei.sprite = DD.SkillAtlas["pvptop_5"]
            elseif idx<=10 then
                self.Duanwei.sprite = DD.SkillAtlas["pvptop_10"]
            else
            --10名以后的段位
                local rankid=info.rank;
                self.Duanwei.sprite = DD.SkillAtlas["pvprank_0"..rankid];
            end
            self.Duanwei:SetNativeSize();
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

function RealtimePvpController:OnMarchClick()
    local teamId = GBIns.cur_team
    GBIns:PVPMatch(
        teamId,
        self.type,
        AsyncUI.action(function()
            self:ShowSearch()
        end, true, false),
        AsyncUI.action(function()
            print("开始匹配错误")
        end, true, false)
    )
end

function RealtimePvpController:OnClickCancelMatch()
    GBIns:PVPMatchCancel(
        AsyncUI.action(function()
            self:ShowMatch(false)
        end, true, false),
        AsyncUI.action(function()
            print("取消匹配错误")
        end, true, false)
    )
end

function RealtimePvpController:RefeshTeamInfo()
    --队伍
    --local team = GBIns.cur_team
    --self.tex_teamName.text = GBIns.teamnames[team]

    --队伍
    local team = GBIns:getCurTeam()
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
            self:RefeshTeamInfo()
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), true)
    self:Show(false)

    end)
end

function RealtimePvpController:onBackBtnClick()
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
    destroy(self.gameObject)
    self:onAllfinish()
end

--Tag页切换
function RealtimePvpController:MakeSelect(index)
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
        --[[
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
        ]]
    elseif index == 3 then
        if not self.rankInited then
            --排行榜
            --[[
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
            ]]

        else
            self.go_rank:SetActive(true)
        end
        self.go_rank:SetActive(true)
    elseif index == 4 then
        self.go_reward:SetActive(true)
    end

    self.NowSelectTagIndex = index
end

--刷新标题栏
function RealtimePvpController:RefeshTitle()
    -- self.title:refreshTitle()
end

function RealtimePvpController:onDestroy()
    if self.tw_matchTxt ~= nil then
        self.tw_matchTxt:Kill()
    end
    if self.tw_matchLine ~= nil then
        self.tw_matchLine:Kill()
    end
end




AsyncUI.install(RealtimePvpController, "ControllerLayer.RealtimePvpController_back", 5, true)
return RealtimePvpController

local AsyncUI = require("Utils.AsyncUI")
local TeamControllerLayer = {
    relations = {}
}

TeamControllerLayer.__index = TeamControllerLayer
local User = require "Entity.User"
local GBLua = import("Entity.GBLua")

local LuaResManager = require("Utils.LuaResManager")
local NicknameBox = import(".TwoStageBox.NicknameBox")
local DressInfoBox = import(".Team.DressInfoBox")
local LeaderInfo = import(".Team.LeaderInfo")
local GameConfig = require "Config.GameConfig"
local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local SkillConfig = import("Config.SkillConfig")
local Relation2Config = import("Config.Relation2Config")
local UnitConfig = import("Config.UnitConfig")

local CharControllerLayerNew = require "ControllerLayer.CharControllerLayerNew"
local DressControllerLayer = require "ControllerLayer.DressControllerLayer"
local ChangeDressControllerLayer = require "ControllerLayer.ChangeDressControllerLayer"

local TeamFetterListItem = import("ControllerLayer.Team.TeamFetterListItem")
local TeamPowerListItem = import("ControllerLayer.Team.TeamPowerListItem")

local MenuTagItem = import(".MenuTag.MenuTagItem")
local TeamCardItem = import(".Team.TeamCardItem")
local HeroItem = import(".Team.TeamHeroItem")
local SelectHeroInfo = import(".Team.SelectHeroInfo")
local ModuleSkillItem = import(".Team.ModuleSkill")
local SystemInfoBoardLayer = import(".TwoStageBox.SystemInfoBoardLayer")
local ReformationControlleLayer = import("ControllerLayer.ReformationControlleLayer")
local BattleData = require "Scenes.BattleScene.BattleData"
local ResearchControllerLayer = import("ControllerLayer.NewBase.ResearchControllerLayer")
local TeamAIManual = import("ControllerLayer.Team.TeamAIManual")

function TeamControllerLayer:New(parentTransform, onfinish, onAllfinish, needSwitchTeam, isDefence, isFromBoss, isFromFail, isFromPvp, onloadcomplete)
    local self = {}
    setmetatable(self, TeamControllerLayer)
    self.parentTransform = parentTransform
    self.onfinish = onfinish
    self.onAllfinish = onAllfinish
    self.needSwitchTeam = needSwitchTeam
    self.isDefence = isDefence
    self.isFromBoss = isFromBoss
    self.isFromFail = isFromFail
    self.isFromPvp = isFromPvp
    self._uiClass = TeamControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.TeamControllerLayer", AsyncUI.pack(parentTransform, onfinish, onAllfinish, needSwitchTeam, isDefence, isFromBoss, isFromFail, isFromPvp), onloadcomplete)
end

function TeamControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Team/TeamController",
        "UI/Team/TeamHeroItem"
    }, oncomplete)
end

function TeamControllerLayer:afterpreload(parentTransform, onfinish, onAllfinish, needSwitchTeam, isDefence, isFromBoss, isFromFail, isFromPvp)


    self.onfinished = onfinish
    self.onAllfinish = onAllfinish
    self.needSwitchTeam = needSwitchTeam
    self.isDefence = isDefence
    self.isFromBoss = isFromBoss
    self.isPvp = isFromPvp

    LuaResManager:loadRes(
        "Team",
        "TeamController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    --返回
    local backBtn =
        Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.gameObject.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.go_elementBox = self.transform:Find("ElementBox").gameObject
    self.go_elementBox:SetActive(false)
    self.transform:Find("ElementBox/big/white"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.canDrag = true
            self.go_elementBox:SetActive(false)
        end, true, false)
    )

    self.leaderInfo =
        LeaderInfo:New(
        self.transform:Find("InTeam/LeaderInfo"),
        AsyncUI.action(function()
            self.canDrag = true
        end, true, false)
    )

    self.dInfoBox =
        DressInfoBox:New(
        self.transform:Find("DressInfoBox"),
        AsyncUI.action(function()
            self.canDrag = true
        end, true, false),
        AsyncUI.action(function(heroid)
            self.gameObject:SetActive(false)
            local dorm =
                import("ControllerLayer.DormControllerLayer"):New(
                getRootPos(),
                AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshTeam(self.TeamIndex)
                    self.dInfoBox:RefeshDress()
                end, true, false),
                AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false)
            )
            dorm:ForceJumpToHeroRoom(heroid)
        end, true, false),
        AsyncUI.action(function(dress)
            self.gameObject:SetActive(false)
            local ShowList_Dress = {}
            table.insert(ShowList_Dress, dress)
            local dressC =
                import("ControllerLayer.DressControllerLayer"):New(
                getRootPos(),
                AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshTeam(self.TeamIndex)
                    self.dInfoBox:RefeshDress()
                end, true, false),
                AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false)
            )
            dressC:Show(true)
            dressC:ShowInfo(ShowList_Dress, dress, dress.did)
            dressC:onLvUpClick(nil)
        end, true, false)
    )

    local confirmTeamBtn =
        Util.FindChild(self.gameObject.transform, "TeamConfirmBtn").gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnConfirmTeamClick()
        end, true, false)
    )

    self.sHeroInfo1 = SelectHeroInfo:SetItem(self.transform:Find("TeamList/left/SelectHeroInfo1"))
    self.sHeroInfo2 = SelectHeroInfo:SetItem(self.transform:Find("TeamList/left/SelectHeroInfo2"))

    self.TeamId = 0
    self.btn_info =
        Util.FindChild(self.transform, "RuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnRuleClick()
        end, true, false)
    )

    if self.isDefence then
        Util.FindChild(self.transform, "RuleBtn").gameObject:SetActive(false)
    end

    self.btn_info2 =
        Util.FindChild(self.transform, "ModuleRuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnRuleClick2()
        end, true, false)
    )

    self.BtnInfo =
        Util.FindChild(self.transform, "FetterRuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnClickInfo()
        end, true, false)
    )
    self.go_info = SystemInfoBoardLayer:New(self.transform:Find("Fetter/Info"))
    self.go_info:Show(false)
    self.go_info:refreshInfo(5)

    self.leaveTeamBtn =
        Util.FindChild(self.transform, "BtnRemove"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnLeaveTeamClick()
        end, true, false)
    )

    self.LvUpBtn =
        Util.FindChild(self.transform, "BtnUp"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowCharCon(self.SelectCard2.HeroID, 2)
        end, true, false)
    )
    self.RBtnAnims = {}
    self.teamListCloseBtn =
        Util.FindChild(self.transform, "TeamListbackBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowTeamList(false)
        end, true, false)
    )

    self.hideInfoBtn = Util.FindChild(self.transform, "hideinfoBtn")

    self.hideInfoBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnHideInfoClick(self.isHideInfo)
        end, true, false)
    )

    self.aiManualBtn = Util.FindChild(self.transform, "btnAIManual")
    self.aiManualBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:SaveTeam(AsyncUI.action(function()
                GBIns:getTeamAI(self.TeamIndex, AsyncUI.action(function(data)

                    AsyncUI.new(TeamAIManual, getRootPos(), AsyncUI.action(function()
                        self:Show(true)
                    end, true, false), handler(self, self.onBackHomeBtnClick), self.TeamIndex, data)
    self:Show(false)
                end, true, false), NOP)
            end, true, false))
        end, true, false)
    )


    self.autoteamBtn =
        Util.FindChild(self.transform, "autoteamBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnAutoTeamClick()
        end, true, false)
    )
    self.canDrag = true
    self.isupdown = false
    self.movepos = 0
    self.LoopShowold = Vector3(0, 0, 0)

    self.go_module = Util.FindChild(self.transform, "Module").gameObject
    self.go_fetter = Util.FindChild(self.transform, "Fetter").gameObject

    self.go_module:SetActive(false)
    self.go_fetter:SetActive(false)

    self.go_fetterPower = Util.FindChild(self.go_fetter.transform, "PowerList").gameObject
    self.go_fetterHero = Util.FindChild(self.go_fetter.transform, "HeroList").gameObject
    self.moduleNum = self.go_module.transform:Find("bg/num").gameObject:GetComponent("Text")
    self.moduleBtn = Util.FindChild(self.transform, "moduleBtn")
    self.moduleBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            -- PopBox:ShowPopID(20070);
            self:OnModuleClick()
        end, true, false)
    )
    self.go_teamsbg = self.transform:Find("InTeam/teambg").gameObject
    self.go_teams = self.transform:Find("InTeam/teams").gameObject
    self.go_nameedit = self.transform:Find("InTeam/nameedit").gameObject
    self.transform:Find("InTeam/nameedit"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.canDrag = false
            local nameBox =
                AsyncUI.new(NicknameBox, getRootPos(), AsyncUI.action(function(name)
                    if name ~= "" then
                        self.team_name.text = name
                    end
                    self.canDrag = true
                end, true, false), 2, self.TeamIndex)
        end, true, false)
    )

    self.transform:Find("InTeam/btnList/kezhiBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.canDrag = false
            self.go_elementBox:SetActive(true)
        end, true, false)
    )

    self.reformationBtn = Util.FindChild(self.transform, "reformationBtn")
    self.reformationBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onReformationClick()
        end, true, false)
    )

    SystemLock:New(Util.FindChild(self.transform, "moduleBtn/sysLock"), "fetter", Util.FindChild(self.transform, "fetterBtn"):GetComponent("JButton"))
    self.fetterBtn = Util.FindChild(self.transform, "fetterBtn")
    self.fetterBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            PopBox:ShowPopID(20070)
            --self:OnFetterClick()
        end, true, false)
    )
    SystemLock:New(Util.FindChild(self.transform, "fetterBtn/sysLock"), "fetter", Util.FindChild(self.go_module.transform, "ModuleConfirmBtn"):GetComponent("JButton"))
    
    self.fetterBtn.gameObject:SetActive(false)

    local practiceBtn = self.transform:Find("InTeam/practiceBtn")
    if practiceBtn then
        practiceBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onPracticeClick))
        practiceBtn.gameObject:SetActive(false)
        table.insert(self.RBtnAnims, practiceBtn:GetComponent("Animator"))
    end

    table.insert(self.RBtnAnims, self.hideInfoBtn:GetComponent("Animator"))
    table.insert(self.RBtnAnims, Util.FindChild(self.transform, "autoteamBtn"):GetComponent("Animator"))
    table.insert(self.RBtnAnims, Util.FindChild(self.transform, "moduleBtn"):GetComponent("Animator"))
    table.insert(self.RBtnAnims, Util.FindChild(self.transform, "fetterBtn"):GetComponent("Animator"))
    table.insert(self.RBtnAnims, Util.FindChild(self.transform, "reformationBtn"):GetComponent("Animator"))
    table.insert(self.RBtnAnims, Util.FindChild(self.transform, "kezhiBtn"):GetComponent("Animator"))
    table.insert(self.RBtnAnims, Util.FindChild(self.transform, "btnAIManual"):GetComponent("Animator"))

    self.ModuleConfirmBtn =
        Util.FindChild(self.go_module.transform, "ModuleConfirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnModuleCloseClick()
        end, true, false)
    )
    self.moduleCloseBtn =
        Util.FindChild(self.go_module.transform, "moduleCloseBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnModuleCloseClick()
        end, true, false)
    )
    self.modulebackHome =
        Util.FindChild(self.go_module.transform, "modulebackHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onModulebackHomeBtnClick()
        end, true, false)
    )
    self.fetterCloseBtn =
        Util.FindChild(self.go_fetter.transform, "fetterCloseBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFetterCloseClick()
        end, true, false)
    )
    local fetterBackHome = self.go_fetter.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackHomeBtnClick))

    --势力羁绊Tag页
    local MenuTag_power = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_power").gameObject)
    local MenuTag_fetter = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_fetter").gameObject)
    MenuTag_fetter.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_ModuleFetter(1)
        end, true, false)
    )
    MenuTag_power.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect_ModuleFetter(2)
        end, true, false)
    )
    self.ModuleFetterMenuTags = {}
    table.insert(self.ModuleFetterMenuTags, MenuTag_fetter)
    table.insert(self.ModuleFetterMenuTags, MenuTag_power)

    self.heroDropDown =
        Util.FindChild(self.transform, "UIDropDown"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:SortScreen()
        end, true, false)
    )

    self.tex_hideInfo = Util.FindChild(self.hideInfoBtn.transform, "title"):GetComponent("Text")
    self.go_hideInfo = Util.FindChild(self.hideInfoBtn.transform, "select").gameObject

    self.tr_HeroRoot = Util.FindChild(self.transform, "TeamListHeros").gameObject
    LuaResManager:loadRes(
        "Team",
        "TeamHeroItem",
        AsyncUI.action(function(_prefab)
            self.go_HeroItem = newObject(_prefab)
        end, true, false)
    )
    self.go_HeroItem.transform:SetParent(self.tr_HeroRoot.transform)
    self.go_HeroItem:SetActive(false)

    self.go_Inteam = Util.FindChild(self.transform, "InTeam").gameObject
    self.go_TeamList = Util.FindChild(self.transform, "TeamList").gameObject
    self.go_Title = Util.FindChild(self.transform, "Hometitle").gameObject

    self.go_Title:SetActive(true)
    self.go_Inteam:SetActive(true)
    self.go_TeamList:SetActive(false)

    --模块
    -- self.tr_ModuleSkillRoot = Util.FindChild(self.transform, "ModuleSkillItemList").gameObject
    -- LuaResManager:loadRes(
    --     "Team",
    --     "ModuleSkillItem",
    --     function(_prefab)
    --         self.go_ModuleSkillItem = newObject(_prefab)
    --     end
    -- )
    -- self.go_ModuleSkillItem.transform:SetParent(self.tr_ModuleSkillRoot.transform)
    -- self.go_ModuleSkillItem:SetActive(false)

    self.HeroItems = {}
    self.SCView = self.tr_HeroRoot:GetComponent("SuperScrollViewController")
    -- self.ModuleSkills = {}
    -- self.SCView_ModuleSkill = self.tr_ModuleSkillRoot:GetComponent("SuperScrollViewController")

    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()

    local Teams = GBLua.Instance().teams
    self.Teams = CloneTable(Teams)

    self.team_name = self.transform:Find("InTeam/teamName"):GetComponent("Text")
    self.go_ArrowL = self.transform:Find("InTeam/teamBtnArrowL").gameObject
    self.transform:Find("InTeam/teamBtnArrowL"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSwipTeam(true)
        end, true, false)
    )
    self.go_ArrowR = self.transform:Find("InTeam/teamBtnArrowR").gameObject
    self.transform:Find("InTeam/teamBtnArrowR"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSwipTeam(false)
        end, true, false)
    )

    self.SelectCard = nil
    self.go_Inteam:SetActive(true)
    self.go_Title:SetActive(true)

    --设置编队
    self:InitTeam()
  
    if self.isDefence then
        self:MakeSelect(5)
    else
        if self.isPvp then
            self:MakeSelect(8)
            self.go_nameedit:SetActive(false)
            self.go_teams:SetActive(false)
            self.go_teamsbg:SetActive(false)
            self.go_ArrowL:SetActive(false)
            self.go_ArrowR:SetActive(false)
        else
            local openindex = 1
            if self.needSwitchTeam then
                openindex = GBIns.cur_team
            end
            self:MakeSelect(openindex)
        end
       
    end



    --暂时不用
    self:initFetterAndPower()

    self:ShowTeamList(false)

    --是否已经显示详情
    self.isHideInfo = false
    self:OnHideInfoClick(false)

    self:Show(true)

    if isFromFail then
        if GBIns.lv >= 7 then
            self:OnModuleClick()
        else
            local tips = string.format(GetUITransTex(10551), tostring(7))
            PopBox:ShowPopTex(tips)
        end
    end

    self.is_runningtuto = false
    if GBIns:isRunningTeam3Edit() or GBIns:isRunningTeamTutorial() then
        self.is_runningtuto = true
    end

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.moduleBtn_t = self.transform:Find("InTeam/btnList/moduleBtn/title"):GetComponent("Text")
            self.hideInfoBtn_t = self.transform:Find("InTeam/btnList/hideinfoBtn/title"):GetComponent("Text")
            self.element_t = self.transform:Find("InTeam/btnList/kezhiBtn/title"):GetComponent("Text")
            self.AI_t = self.transform:Find("InTeam/btnList/btnAIManual/title"):GetComponent("Text")

            self.moduleBtn_t.fontSize = 23
            self.hideInfoBtn_t.fontSize = 23
            self.element_t.fontSize = 23
            self.AI_t.fontSize = 23

        end
    end

    return self

end

function TeamControllerLayer:OnSwipTeam(isleft)
    if self.isOneTeam then
        do
            return
        end
    end

    if isleft then
        self.TeamIndex = self.TeamIndex - 1
        if self.TeamIndex < 1 then
            self.TeamIndex = self.maxTeamNum
        end
    else
        self.TeamIndex = self.TeamIndex + 1
        if self.TeamIndex > self.maxTeamNum then
            self.TeamIndex = 1
        end
    end

    self:MakeSelect(self.TeamIndex, true)
end

--Tag页切换
function TeamControllerLayer:MakeSelect(index, forceRefesh)
    self.reformationBtn.gameObject:SetActive(index == 5)
    local aiEnableList = {1, 2, 3, 4}
    if inWhiteList() then
        table.insert(aiEnableList, 5)
    end
    local idx = table.indexOf(aiEnableList, index)
    self.aiManualBtn.gameObject:SetActive(idx ~= nil)

    local intIndex = tonumber(index)
    for k, v in pairs(self.TeamTags) do
        v:MakeSelected(false)
    end
    self.TeamTags[intIndex]:MakeSelected(true)

    self.TeamIndex = intIndex

    --编队名字
    self.team_name.text = GBIns.teamnames[intIndex]

    self:RefeshTeam(self.TeamIndex, forceRefesh)
end

function TeamControllerLayer:HideChar(b)
    for i = 1, 4 do
        self.cards[i]:HideChar(b)
    end
end

function TeamControllerLayer:doTeamCardAnim()
    for i = 1, 4 do
        self.cards[i].gameObject:SetActive(false)
    end

    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end

    self.continue =
        coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.step(2) then return end
            for i = 1, 4 do
                self.cards[i].gameObject:SetActive(true)
                self.cards[i]:doEnterAnim()
                if not AsyncUI.step(1) then return end
            end
        end, true, false),
        self.transform
    )
end

function TeamControllerLayer:DoAnims()
    for i, v in ipairs(self.RBtnAnims) do
        v:SetInteger("state", 1)
        v.enabled = false
        v:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    v.enabled = true
                end, true, false)
            )
        ):Play()
    end

    self:doTeamCardAnim()
end

function TeamControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self:DoAnims()
    end
    if not (bool) then
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.coroutine = nil
        end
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

function TeamControllerLayer:onBackBtnClick()

    self:SaveTeam(
        AsyncUI.action(function()

            self:Show(false)
            if self.isPvp~=nil then
                if GBIns.myroomid~=nil then
                    WaitRoom:Show(true)
                    WaitRoom:isShowContent()
                else
                    WaitRoom:Show(false)
                end
            end
            destroy(self.gameObject)
            self:onfinished()
        end, true, false)
    )
end

function TeamControllerLayer:onBackHomeBtnClick()

    self:SaveTeam(
        AsyncUI.action(function()

            if self.isPvp~=nil then
                if GBIns.myroomid~=nil then
                    WaitRoom:Show(true)
                    --WaitRoom:isShowContent()
                    WaitRoom:FromBackClick()
                else
                    WaitRoom:Show(false)
                end
            end
            --删除所有返回键
            DD:EmptyBackBtn()
            self:Show(false)
            destroy(self.gameObject)
            
            self:onAllfinish()
        end, true, false)
    )
end

function TeamControllerLayer:SortScreen()
    SortScreenBox:Show(
        true,
        0,
        AsyncUI.action(function()
            self:screenAndSortHero()
        end, true, false)
    )
end

function TeamControllerLayer:screenAndSortHero()
    self:GetHeroList()

    self:sortHero()
    self:refreshScroll()
end

function TeamControllerLayer:sortHero()
    self.ShowList_Hero =
        SortScreenBox:sortHero(
        self.ShowList_Hero,
        AsyncUI.action(function(v)
            return self:inTeam(self.TeamIndex, v.hid)
        end, true, false)
    )
end

function TeamControllerLayer:OnClickInfo()
    self.go_info:Show(true)
end

function TeamControllerLayer:RefeshTitle()
    -- self.tex_jinbi.text = GBIns:getGold();
    -- self.tex_zuanshi.text = GBIns:getGem();
    -- self.tex_tili.text = GBIns:getTili();
end

function TeamControllerLayer:inTeam(teamIndex, hid)
    for k, v in pairs(self.Teams["team" .. teamIndex]) do
        if v == hid then
            return true
        end
    end

    return false
end

--保存编队
function TeamControllerLayer:SaveTeam(back)
    local TeamJS = {}
    local needSaveTeam = false
    if  self.isPvp==nil then
        if not GBIns:isTeamNotEmpty(self.Teams["team" .. self.TeamIndex]) then
            PopBox:ShowPopID(20020)
            return
        end
     end


    local min = 1
    local max = 4
    self.isOneTeam = false
    if self.isDefence then
        min = 5
        max = 5

        self.isOneTeam = true
    end
    if self.isPvp then
        min = 8
        max = 8
        self.isOneTeam = true
    end

    for i = min, max do
        local GBTeam = GBIns:GetTeam(i)
        local myTeam = self.Teams["team" .. i]
        for j = 1, 4 do
            if GBTeam[j] ~= myTeam[j] then
                needSaveTeam = true
                break
            end
        end
        if needSaveTeam then
            break
        end
    end
    if self.Teams["team1"][4] ~= -1 and UnityEngine.PlayerPrefs.GetInt(GBIns.id .. "Team4Setted", 0) == 0 then
        UnityEngine.PlayerPrefs.SetInt(GBIns.id .. "Team4Setted", 1)
    end

    for i = min, max do
        TeamJS["team" .. i] = json.encode(self.Teams["team" .. i])
    end

    if self.needSwitchTeam and not self.isDefence then
        if GBIns.cur_team ~= self.TeamIndex and GBIns:isTeamNotEmpty(self.Teams["team" .. self.TeamIndex]) then
            TeamJS.cur_team = self.TeamIndex
            needSaveTeam = true
        end
    end

    local onsuccess = AsyncUI.action(function()
        if back then
            back()
        end
    end, true, false)

    if needSaveTeam then
        if self.isDefence then
            GBIns:saveTeam(
                self.TeamIndex,
                json.encode(self.Teams["team" .. self.TeamIndex]),
                onsuccess,
                AsyncUI.action(function()
                end, true, false)
            )
        else
            if self.isPvp then
                GBIns:saveTeam(
                    self.TeamIndex,
                    json.encode(self.Teams["team" .. self.TeamIndex]),
                    onsuccess,
                    AsyncUI.action(function()
                    end, true, false)
                )

            else
              GBLua.Instance():saveAllTeam(
                  TeamJS,
                  onsuccess,
                  AsyncUI.action(function()
                     print("save team faild")
                  end, true, false)
                ) 
            end
        end
    else
        onsuccess()
    end
end
---------------------------------------------------------------------------队伍部分
---------------------------------------------------------------------------队伍部分
---------------------------------------------------------------------------队伍部分
--加载初始编队
function TeamControllerLayer:InitTeam()
    self.TeamTags = {}
    self.tr_teamRoot = Util.FindChild(self.transform, "teams")
    self.go_teamTag = Util.FindChild(self.transform, "MenuTag").gameObject
    local min = 1
    local max = 4
    self.isOneTeam = false
    if self.isDefence then
        min = 5
        max = 5
        self.isOneTeam = true
    end
    if self.isPvp then
        min = 8
        max = 8
        self.isOneTeam = true
    end

    self.maxTeamNum = max

    for i = min, max do
        local new = newObject(self.go_teamTag)
        new.transform:SetParent(self.tr_teamRoot)
        new.transform.localPosition = Vector3.zero
        new.transform.localScale = Vector3.one
        new:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:MakeSelect(i)
            end, true, false)
        )
        local newTag = MenuTagItem:CustemItem(new, i)
        self.TeamTags[i] = newTag
    end
    destroy(self.go_teamTag)

    self.cards = {}
    for i = 1, 4 do
        local card = Util.FindChild(self.transform, "card_" .. i)
        local hc =
            TeamCardItem:SetItem(
            card,
            i,
            AsyncUI.action(function(_hc)
                if CANCLICK then
                    self:ClickCardBtn(_hc)
                end
            end, true, false),
            AsyncUI.action(function(_hc)
                if CANCLICK then
                    self.canDrag = false
                    self:ShowCharCon(_hc.HeroID, 1)
                end
            end, true, false),
            AsyncUI.action(function(_hc)
                if CANCLICK then
                    self.canDrag = false
                    self:ShowDressCon(_hc)
                end
            end, true, false),
            AsyncUI.action(function(did, name, hid)
                if CANCLICK then
                    self.canDrag = false
                    self.dInfoBox:SetDress(did, name, hid)
                end
            end, true, false),
            AsyncUI.action(function(dress)
                if CANCLICK then
                    self.canDrag = false
                    self.transform.localPosition = Vector3(0, 100000, 0)
                    local ShowList_Dress = {}
                    table.insert(ShowList_Dress, dress)
                    local dressC =
                        import("ControllerLayer.DressControllerLayer"):New(
                        getRootPos(),
                        AsyncUI.action(function()
                            self.transform.localPosition = Vector3(0, 0, 0)
                            self:RefeshTeam(self.TeamIndex)
                        end, true, false),
                        AsyncUI.action(function()
                            self:onBackHomeBtnClick()
                        end, true, false)
                    )
                    dressC:Show(true)
                    dressC:ShowInfo(ShowList_Dress, dress, dress.did)
                    dressC:onDescClick(nil)
                end
            end, true, false),
            AsyncUI.action(function(txt)
                if CANCLICK then
                    self.canDrag = false
                    self.leaderInfo:SetInfo(txt)
                end
            end, true, false)
            ,self.isPvp
        )
            if i >= 3 then
                SystemLock:New(card:Find("sysLock"), "team" .. i, card.gameObject:GetComponent("JButton"))
            end
    
  
        table.insert(self.cards, hc)
    end

    self.card_4_redpoint = self.transform:Find("InTeam/cards/card_4/redPoint")

    --self.transform
end

function TeamControllerLayer:OnRuleClick()
    self.canDrag = false
    TutoInfoBox:ShowMultiTutoImg(
        {37},
        AsyncUI.action(function()
            self.movepos = UnityEngine.Input.mousePosition.x
            self.canDrag = true
        end, true, false)
    )
end
function TeamControllerLayer:OnRuleClick2()
    self.canDrag = false
    TutoInfoBox:ShowMultiTutoImg(
        {38},
        AsyncUI.action(function()
            self.movepos = UnityEngine.Input.mousePosition.x
            self.canDrag = true
        end, true, false)
    )
end

function TeamControllerLayer:onUpdate()
    --print ( 'self.TeamIndex:'..self.TeamIndex);
    if GBIns and self.TeamIndex == 1 and GBIns:isShowingTeamRedPoint() and self.Team[4] == -1 then
        self.card_4_redpoint.gameObject:SetActive(true)
    else
        self.card_4_redpoint.gameObject:SetActive(false)
    end

    if self.isOneTeam then
        do
            return
        end
    end

    if self.is_runningtuto then
        return
    end

    if SECOND_LAYER_OPEN then
        return
    end

    if not self.canDrag then
        self.movepos = UnityEngine.Input.mousePosition.x
        return
    end

    if UnityEngine.Input.GetMouseButtonUp(0) then
        self.isupdown = false
        self.FristIn = false
    end

    if self.isupdown then
        return
    end
    if self.FristIn then
        return
    end

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.movepos = UnityEngine.Input.mousePosition.x
    end
    if UnityEngine.Input.GetMouseButton(0) then
        local x = UnityEngine.Input.mousePosition.x - self.movepos
        local sensitive = UnityEngine.Screen.width * 0.02
        if math.abs(x) > sensitive then
            CANCLICK = false
        end
        self:SetTeamOffset(x)
    end
    if UnityEngine.Input.GetMouseButtonUp(0) then
        CANCLICK = true
        if math.abs(UnityEngine.Input.mousePosition.x - self.movepos) < UnityEngine.Screen.width * 0.08 then
            self:SetTeamOffset(0)
        elseif UnityEngine.Input.mousePosition.x - self.movepos > 0 then
            self:OnSwipTeam(true)
            self:SetTeamOffset(0)
        else
            self:OnSwipTeam(false)
            self:SetTeamOffset(0)
        end
    end
end

function TeamControllerLayer:SetTeamOffset(offx)
    for i = 1, 4 do
        self.cards[i]:SetCardImgOffset(offx * 0.3)
    end
end

--刷新队伍
function TeamControllerLayer:RefeshTeam(index, forceRefesh)
    self:GetHeroList(index)
    self:sortHero()

    self.canDrag = true

    -- self.anim_card:SetInteger("state", 1)
    -- self.anim_card.enabled = false
    -- self.anim_card:Update(0)
    -- DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
    --     funcToTweenAction(
    --         function()
    --             self.anim_card.enabled = true
    --         end
    --     )
    -- ):Play()

    --清空所有的角色
    --for k, v in pairs(self.cards) do
    --    v:HideCard()
    --    self.isHaveHeroInteam = false
    --end

    -- GB.SyncDressProp();
    self.isHaveHeroInteam = false
    self.Team = self.Teams["team" .. index]

    for i = 1, 4 do
        local h = self.Team[i]
        if h ~= -1 and h ~= 0 and h ~= nil then
            self.cards[i]:ShowCard(h, self.TeamIndex, forceRefesh)
            self.isHaveHeroInteam = true
        else
                self.cards[i]:HideCard()
        end
    end
end

--刷新里面列表角色
function TeamControllerLayer:RefeshTeamListHero()
    self.go_Title:SetActive(false)
    -- self.go_Inteam:SetActive(false)
    self.go_TeamList:SetActive(true)

    -- SortScreenBox:resetHeroScreen()

    self:GetHeroList()
    self:sortHero()

    self:refreshScroll()
end

function TeamControllerLayer:refreshScroll()
    self.SCView:NewScroll(
        self.go_HeroItem,
        #self.ShowList_Hero,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshHero(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

--刷新角色(不删除原有任务,切Tag的时候用)
function TeamControllerLayer:ContiRefeshHero()
    self:GetHeroList()
    self:sortHero()
    self.SCView:ContinueScroll(#self.ShowList_Hero)
end

--刷新单个角色
function TeamControllerLayer:OnRefeshHero(_transform, ID)
    local qi =
        HeroItem:SetItem(
        _transform,
        self.ShowList_Hero[ID],
        AsyncUI.action(function(_hi)
            self:ChoseHero(_hi)
        end, true, false),
        AsyncUI.action(function(_hi)
            self:ShowCharCon(_hi.HeroID, 2)
        end, true, false),
        self.isFromBoss
    )
    table.insert(self.HeroItems, qi)

    --是否在编队中
    -- for i = 1, 4 do
    if #self.Teams["team" .. self.TeamIndex] ~= 0 and self.Teams["team" .. self.TeamIndex] ~= "[]" then
        for i2, heroid in pairs(self.Teams["team" .. self.TeamIndex]) do
            if heroid == self.ShowList_Hero[ID].hid then
                qi:SetInTeam(true)
            end
        end
    end
    -- end
end

--点击角色小卡选择角色
function TeamControllerLayer:ChoseHero(_hi)
    self.SelectCard2 = _hi

    for i, v in ipairs(self.HeroItems) do
        v:MakeLineSelect(false)
    end
    _hi:MakeLineSelect(true)

    --刷新第二面板
    self.sHeroInfo2:SetHero(_hi.Hero)
    self.sHeroInfo1:CheckUp(self.sHeroInfo2)

    self.sHeroInfo2.gameObject:SetActive(true)
    self.sHeroInfo2:MakeSelect(true)
    self.sHeroInfo1:MakeSelect(false)
end

--显示角色详情页面
function TeamControllerLayer:ShowCharCon(_HeroID, OpenType)
    return AsyncUI.run(function()
    --打开角色面板
    local Hero = GBLua.Instance():getHeroWithHeroId(_HeroID)


    local idx = 1
    local hlist = {}

    if OpenType == 1 then
        for i, v in ipairs(self.cards) do
            if v.HeroID ~= 0 then
                local hid = v.HeroID
                table.insert(hlist, hid)
            end
        end
    else
        for i, v in ipairs(self.ShowList_Hero) do
            table.insert(hlist, v.hid)
        end
    end

    for i, v in ipairs(hlist) do
        if _HeroID == v then
            idx = i
        end
    end

    local ccl =
        AsyncUI.new(CharControllerLayerNew, getRootPos(), hlist, idx, AsyncUI.action(function()
            if self.go_TeamList.activeSelf then
                self:ContiRefeshHero()
            else
                self:RefeshTeam(self.TeamIndex)
            end
            self:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false))
    self.gameObject:SetActive(false)

    end)
end

--显示更换纪年页面
function TeamControllerLayer:ShowDressCon(_qi)
    return AsyncUI.run(function()
    --self.gameObject:SetActive(false)

    self.transform.localPosition = Vector3(0, 100000, 0)
    self:HideChar(true)
    local ccl =
        AsyncUI.new(ChangeDressControllerLayer, getRootPos(), _qi.Hero, AsyncUI.action(function()
            self.transform.localPosition = Vector3(0, 0, 0)
            --self.gameObject:SetActive(true)
            self:RefeshTeam(self.TeamIndex)
            self:RefeshTitle()
            self:HideChar(false)
        end, true, false), AsyncUI.action(function()
            self:Show(false)
            destroy(self.gameObject)
            self:onAllfinish()
        end, true, false), self.TeamIndex)

    end)
end

--从表里拿角色
function TeamControllerLayer:GetHeroList()
    self.ShowList_Hero = {}
    self.HeroItems = {}

    local HeroList = GBLua.Instance():getHeroList()

    for k, v in pairs(HeroList) do
        table.insert(self.ShowList_Hero, v)
    end

    self.ShowList_Hero = SortScreenBox:screenHero(self.ShowList_Hero)
end

--点击大卡
function TeamControllerLayer:ClickCardBtn(_hc)
    if self.isPvp==nil then
        if _hc.Index > GBLua.Instance():getMaxTeamNum() then
            PopBox:ShowPopID(20066)
            return
        end
    end
    
    for i, v in ipairs(self.HeroItems) do
        v:MakeLineSelect(false)
        v:SetInTeam(false)
    end

    self:RefeshTeamListHero()

    self.SelectCard = _hc
    self.SelectCard2 = nil

    self:ShowTeamList(true)

    self.sHeroInfo1:SetHero(self.SelectCard.Hero)
    self.sHeroInfo1:MakeSelect(true)
    self.sHeroInfo2.gameObject:SetActive(false)
end

--开启/关闭角色选择
function TeamControllerLayer:ShowTeamList(_bool)
    self.canDrag = not _bool
    self.go_TeamList:SetActive(_bool)
    self.go_Title:SetActive(not (_bool))
    -- self.go_Inteam:SetActive(not (_bool))

    if not (_bool) then
        self:RefeshTeam(self.TeamIndex)
    end

    self:HideChar(_bool)

    if _bool then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:ShowTeamList(false)
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--显示人物详情按钮
function TeamControllerLayer:OnHideInfoClick(_bool)
    if not (_bool) then
        self.isHideInfo = true
        self.tex_hideInfo.text = GetUITransTex(10236)
        self.go_hideInfo:SetActive(false)
        self:ShowAllInfo(false)
    else
        self.isHideInfo = false
        self.tex_hideInfo.text = GetUITransTex(10236)
        self.go_hideInfo:SetActive(true)
        self:ShowAllInfo(true)
    end
end

--显示大卡详情
function TeamControllerLayer:ShowAllInfo(_bool)
    for i, v in ipairs(self.cards) do
        v:ShowInfo(_bool)
    end
end

--点击确认编队
function TeamControllerLayer:OnConfirmTeamClick()
    -- 未选择角色
    if not (self.sHeroInfo2.gameObject.activeSelf) then
        self:ShowTeamList(false)
        self:RefeshTeam(self.TeamIndex)
        return
    end

    local isSwitch = false
    for i, v in ipairs(self.cards) do
        --team List 界面选择的卡
        if self.SelectCard2.HeroID == v.HeroID then
            isSwitch = true
            if self.SelectCard.HeroID == 0 then
                self.Team[i] = -1
            else
                --位置变换
                self.Team[i] = self.SelectCard.HeroID
            end
            break
        end
    end
    self.Team[self.SelectCard.Index] = self.SelectCard2.HeroID
    local Teams = GBLua.Instance().teams
    self:ShowTeamList(false)
    self:RefeshTeam(self.TeamIndex)
    if not isSwitch then
        self:InitTeamSkill()
    end
end

--一键编队按钮
function TeamControllerLayer:OnAutoTeamClick()
    self:AutoMakeTeam()
end

function TeamControllerLayer:AutoMakeTeam()
    --排序角色
    local HeroList = GBLua.Instance():getHeroList()

    table.sort(
        HeroList,
        AsyncUI.action(function(a, b)
            if a.lv == b.lv then
                if a.star == b.star then
                    if a.Rarity == b.Rarity then
                        return a.id > b.id
                    else
                        return a.Rarity > b.Rarity
                    end
                else
                    return a.star > b.star
                end
            else
                return a.lv > b.lv
            end
        end, true, false)
    )

    --自动上阵角色
    local max_num = GBLua.Instance():getMaxTeamNum()
    for i = 1, max_num do
        if self.Team[i] == -1 then
            local shero = self:getNextSuggest(self.Team, HeroList)
            if shero == nil then
                self.Team[i] = -1
            else
                self.Team[i] = shero.hid
            end
        end

        --[[
        if HeroList[i] ~= nil then
            if self.Team[i] == -1 then
                self.Team[i] = HeroList[i].hid
            end
            
        else
            self.Team[i] = -1
        end]]
    end
    if max_num < 4 then
        for i = max_num + 1, 4 do
            self.Team[i] = -1
        end
    end

    self:RefeshTeam(self.TeamIndex)

    local DressList = GBLua.Instance():getDressList()
    local ZhuanShuDress = {}
    local TongYongDress = {}

    local dress_clone = {} --CloneTable(DressList)

    for k, v in pairs(DressList) do
        if v["heroid" .. self.TeamIndex] == nil then
            table.insert(dress_clone, v)
        end
    end

    table.sort(
        dress_clone,
        AsyncUI.action(function(a, b)
            if a.lv == b.lv then
                if a.star == b.star then
                    if a.Rarity == b.Rarity then
                        return a.id > b.id
                    else
                        return a.Rarity > b.Rarity
                    end
                else
                    return a.star > b.star
                end
            else
                return a.lv > b.lv
            end
        end, true, false)
    )

    for k, v in pairs(dress_clone) do
        local DJO = self.DressJoDic:getDressById(v.did)
        if isCnChannel() then
            if DJO.p1_type ~= 2 then
                table.insert(TongYongDress, v)
            end
        else
            if DJO.p1_type == 2 then
                --table.insert(ZhuanShuDress, v)
            else
                table.insert(TongYongDress, v)
            end
        end
    end

    local heros = {}
    local TYIndex = 1
    for i, v in ipairs(self.cards) do
        local IsEquip = false
        if v.HeroID ~= 0 and v.HeroID ~= nil and v.Hero["did" .. self.TeamIndex] == nil then
            for i2, dress in ipairs(ZhuanShuDress) do
                local DJO = self.DressJoDic:getDressById(dress.did)
                if DJO.p1_cons == v.HeroID then
                    IsEquip = true
                    local hero = {}
                    hero["hero_id"] = tonumber(v.Hero.id)
                    hero["ud_id"] = dress.id
                    hero["eq_type"] = self.TeamIndex
                    table.insert(heros, hero)
                end
            end
            if not IsEquip and TongYongDress[TYIndex] ~= nil then
                local hero = {}
                hero["hero_id"] = tonumber(v.Hero.id)
                hero["ud_id"] = TongYongDress[TYIndex].id
                hero["eq_type"] = self.TeamIndex
                table.insert(heros, hero)
                TYIndex = TYIndex + 1
            end
        end
    end

    GBIns:saveAllequipDress(
        heros,
        AsyncUI.action(function()
            self:RefeshTeam(self.TeamIndex)
            self:InitTeamSkill()
        end, true, false)
    )
end

function TeamControllerLayer:getNextSuggest(inteamlist, rolelist)
    for k, rple in pairs(rolelist) do
        local inList = false

        for _k, v in pairs(inteamlist) do
            if v == rple.hid then
                inList = true
            end
        end

        if inList == false then
            return rple
        end
    end

    return nil
end

--移除编队
function TeamControllerLayer:OnLeaveTeamClick()
    self.Team[self.SelectCard.Index] = -1
    -- equipDress(_ud_id,onsuccess , onfaild)
    self:ShowTeamList(false)
    self:RefeshTeam(self.TeamIndex)
    self:InitTeamSkill()
    -- self:ResetModuleSkills();
end

--刷新选中的角色信息
function TeamControllerLayer:RefeshSelectheroInfo()
    self.sHeroInfo1:RefeshHero()
    self.sHeroInfo2:RefeshHero()
end

---------------------------------------------------------------------------模块、羁绊势力
---------------------------------------------------------------------------模块、羁绊势力
---------------------------------------------------------------------------模块、羁绊势力

--点击模块
function TeamControllerLayer:OnModuleClick()
    return AsyncUI.run(function()
    if not GBIns:doesBuildingUnlock(108) then
        PopBox:ShowPopID(20237)
        return
    end

    -- self:SaveTeam(
    --     function()
    --返回键注册
    -- DD:AddBackBtn(
    --     function()
            -- self:OnModuleCloseClick()
    --     end
    -- )

    local team = {1, 2, 3, 4}
    if self.isDefence then
        team = {5}
    end
    if self.isPvp then
        team = {8}
    end

    local layer =
        AsyncUI.new(ResearchControllerLayer, getRootPos(), AsyncUI.action(function()
            self.gameObject:SetActive(true)
        end, true, false), handler(self, self.onBackHomeBtnClick), team)
    self.gameObject:SetActive(false)
    layer:Show(true, self.TeamIndex)
    --     end
    -- )

    end)
end
--关闭模块
function TeamControllerLayer:OnModuleCloseClick()
    if #self.Teams["skill" .. self.TeamIndex] < 4 then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20076)
        end
        return
    end
    self:SaveModule(
        AsyncUI.action(function()
            self.canDrag = true
            --删除一个返回键
            DD:DelOneBackBtn()
            self.go_module:SetActive(false)
            self:HideChar(false)
        end, true, false)
    )
end

function TeamControllerLayer:onModulebackHomeBtnClick()
    if #self.Teams["skill" .. self.TeamIndex] < 4 then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20076)
        end
        return
    end
    self:onBackHomeBtnClick()
end

-- initial common list by commoncards[10001|10003|10004|10005]
function TeamControllerLayer:InitTeamSkill()
    do
        return
    end

    self.Teams["skill" .. self.TeamIndex] = {}
    local GameConfig = GameConfig.instance()
    local SkillList = GameConfig.CommonCards
    for k, v in pairs(SkillList) do
        table.insert(self.Teams["skill" .. self.TeamIndex], v)
    end

    self:SaveModule(
        AsyncUI.action(function()
        end, true, false)
    )
end

function TeamControllerLayer:refreshModuleCount()
    self.moduleNum.text = "0" .. #self.Teams["skill" .. self.TeamIndex]
end

--刷新模块
function TeamControllerLayer:RefeshModuleSkills()
    self:GetModuleSkillList()

    self.SCView_ModuleSkill:NewScroll(
        self.go_ModuleSkillItem,
        #self.ShowList_ModuleSkill,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshModuleSkill(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

--刷新模块(不删除原有模块,切Tag的时候用)
function TeamControllerLayer:ContiRefeshModuleSkill()
    self:GetModuleSkillList()
    self.SCView_ModuleSkill:ContinueScroll(#self.ShowList_ModuleSkill)
end

--刷新单个模块
function TeamControllerLayer:OnRefeshModuleSkill(_transform, ID)
    local qi =
        ModuleSkillItem:SetItem(
        _transform,
        self.Team,
        self.ShowList_ModuleSkill[ID],
        AsyncUI.action(function(_hi)
            self:ChoseModuleSkill(_hi)
        end, true, false),
        handler(self, self.checkModuleSkill)
    )
    table.insert(self.ModuleSkills, qi)

    --是否使用
    for k, v in pairs(self.Teams["skill" .. self.TeamIndex]) do
        if v == qi.SID then
            qi:MakeSelect(true)
        end
    end
end

--点击模块
function TeamControllerLayer:ChoseModuleSkill(_hi)
    if _hi.IsLock then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20078)
        end
        return
    end

    local isIn = false
    for k, v in pairs(self.Teams["skill" .. self.TeamIndex]) do
        if v == _hi.SID then
            _hi:MakeSelect(false)
            isIn = true
            table.remove(self.Teams["skill" .. self.TeamIndex], k)
            break
        end
    end

    if not isIn then
        if #self.Teams["skill" .. self.TeamIndex] == 6 then
            if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
                PopBox:ShowPopID(20077)
            end
            return
        end

        table.insert(self.Teams["skill" .. self.TeamIndex], _hi.SID)
        _hi:MakeSelect(true)
    end

    self:refreshModuleCount()
end

--从表里拿模块
function TeamControllerLayer:GetModuleSkillList()
    self.ShowList_ModuleSkill = {}
    self.ModuleSkills = {}
    local GameConfig = GameConfig.instance()
    local HeroList = GameConfig.CommonCards
    for k, v in pairs(HeroList) do
        local skjo = SkillConfig.instance():getConfigWithId(v)
        table.insert(self.ShowList_ModuleSkill, skjo)
    end

    local rjo = Relation2Config.instance().cfgs
    for i, v in pairs(rjo) do
        if v.type == 2 then
            local RJO = Relation2Config.instance():getCfgById(v.id)
            local R = GBIns:getShiliWithId(v.id)
            local sid = 0
            if R == nil then
                sid = RJO.RelationItems[1].rew_skill1
            else
                -- if RJO.RelationItems[1].rew_skill1 ~= nil then
                --     sid = RJO.RelationItems[R.lv].rew_skill1
                -- else
                --     for i = R.lv - 1, 1, -1 do
                --         if RJO.RelationItems[i].rew_skill1 ~= nil then
                --             sid = RJO.RelationItems[i].rew_skill1
                --             break
                --         end
                --     end
                -- end
                for i = R.lv, 1, -1 do
                    if RJO.RelationItems[i].rew_skill1 ~= nil then
                        sid = RJO.RelationItems[i].rew_skill1
                        break
                    end
                end

                if sid == 0 then
                    break
                end
            end
            skjo = SkillConfig.instance():getConfigWithId(sid)
            table.insert(self.ShowList_ModuleSkill, skjo)
        end
    end

    self.OpenList = {}
    local JiBanList = self.UnitJoDic:getFetterCfgs()
    for k, v in pairs(JiBanList) do
        local RJO = Relation2Config.instance():getCfgById(k)
        if RJO then
            local Num = 0
            for k2, hid in pairs(v) do
                for k3, v3 in pairs(self.Team) do
                    if v3 == hid then
                        Num = Num + 1
                    end
                end
            end
            if Num == #v then
                local R = GBIns:getShiliWithId(k)
                local sid = 0
                if R == nil then
                    sid = RJO.RelationItems[1].rew_skill1
                else
                    -- if RJO.RelationItems[1].rew_skill1 ~= nil then
                    --     sid = RJO.RelationItems[R.lv].rew_skill1
                    -- else
                    --     for i = R.lv - 1, 1, -1 do
                    --         if RJO.RelationItems[i].rew_skill1 ~= nil then
                    --             sid = RJO.RelationItems[i].rew_skill1
                    --             break
                    --         end
                    --     end
                    -- end
                    for i = R.lv, 1, -1 do
                        if RJO.RelationItems[i].rew_skill1 ~= nil then
                            sid = RJO.RelationItems[i].rew_skill1
                            break
                        end
                    end

                    if sid == 0 then
                        break
                    end

                    table.insert(self.OpenList, sid)
                end
            end
        end
    end

    table.sort(
        self.ShowList_ModuleSkill,
        AsyncUI.action(function(a, b)
            local havea = a.id
            local haveb = b.id

            local Skills = self.Teams["skill" .. self.TeamIndex]
            for i = 1, #Skills do
                if Skills[i] == havea then
                    havea = havea - 10000
                end
                if Skills[i] == haveb then
                    haveb = haveb - 10000
                end
            end

            for k, v in pairs(self.OpenList) do
                if a.id == v then
                    havea = havea - 500
                end
                if b.id == v then
                    haveb = haveb - 500
                end
            end

            return havea < haveb
        end, true, false)
    )
end

function TeamControllerLayer:checkModuleSkill(sid)
    for k, v in ipairs(self.OpenList) do
        if v == sid then
            return true
        end
    end
    return false
end

--保存模块
function TeamControllerLayer:SaveModule(back)
    do return end

    local TeamJS = {}
    local needSaveTeam = false

    local GBTeam = GBIns.teams["skill" .. self.TeamIndex]
    local myTeam = self.Teams["skill" .. self.TeamIndex]
    local max = #myTeam

    for j = max, 1, -1 do
        --check fetter skill is in now list
        if myTeam[j] > 10005 and table.indexOf(self.OpenList, myTeam[j]) == nil then
            table.remove(myTeam, j)
        end
    end

    if #GBTeam ~= #myTeam then
        needSaveTeam = true
    else
        local num = 0
        for j = 1, #myTeam do
            if table.indexOf(GBTeam, myTeam[j]) == nil then
                needSaveTeam = true
                break
            end
        end
    end

    local onsuccess = AsyncUI.action(function()
        back()
    end, true, false)

    if needSaveTeam then
        onsuccess()
        -- GBLua.Instance():saveCommonSkill(
        --     self.TeamIndex,
        --     self.Teams["skill" .. self.TeamIndex],
        --     onsuccess,
        --     function()
        --         print("save team faild")
        --     end
        -- )
    else
        onsuccess()
    end
end

--------------------------------------------------------------------------势力
--------------------------------------------------------------------------势力
--------------------------------------------------------------------------势力
--------------------------------------------------------------------------势力
------------------------羁绊、势力

--点击羁绊
function TeamControllerLayer:OnFetterClick()
    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:OnFetterCloseClick()
        end, true, false)
    )
    self.go_Title:SetActive(false)
    self.go_fetter:SetActive(true)
    self:MakeSelect_ModuleFetter(1)
    self:HideChar(true)
    self.canDrag = false
end
--关闭羁绊
function TeamControllerLayer:OnFetterCloseClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self.go_Title:SetActive(true)
    self.go_fetter:SetActive(false)
    self:HideChar(false)
    self.canDrag = true
end

function TeamControllerLayer:initFetterAndPower()
    do
        return
    end

    self.fetterList = {}
    self.tr_fetterRoot = self.go_fetterPower.transform:Find("Mask/List")
    self.go_fetterItem = self.tr_fetterRoot:Find("fetterItem").gameObject

    self.HfetterList = {}
    self.tr_HfetterRoot = self.go_fetterHero.transform:Find("Mask/List")
    self.go_HfetterItem = self.tr_HfetterRoot:Find("fetterItem").gameObject
    local index = 1
    local cfgs = Relation2Config.instance():getConfigs()

    for k, v in pairs(cfgs) do
        if v.type == 1 then
            local go = newObject(self.go_fetterItem)
            go.transform:SetParent(self.tr_fetterRoot)
            go.transform.localScale = Vector3.one
            go.transform.localPosition = Vector3.zero
            local pci = TeamPowerListItem:New(go, self.Teams["team" .. self.TeamIndex])
            pci.clickDelegate = handler(self, self.onPowerClick)
            table.insert(self.fetterList, pci)
        elseif v.type == 2 then
            local go = newObject(self.go_HfetterItem)
            go.transform:SetParent(self.tr_HfetterRoot)
            go.transform.localScale = Vector3.one
            go.transform.localPosition = Vector3.zero
            local pci = TeamFetterListItem:New(go, self.Teams["team" .. self.TeamIndex])
            pci.clickDelegate = handler(self, self.onFetterClick)
            table.insert(self.HfetterList, pci)
        end
    end

    self.go_fetterItem:SetActive(false)
    self.go_fetterItem.transform:SetAsLastSibling()

    self.go_HfetterItem:SetActive(false)
    self.go_HfetterItem.transform:SetAsLastSibling()
end

function TeamControllerLayer:onPowerClick(item)
    item:makeSelect()
end

function TeamControllerLayer:onFetterClick(item)
    item:makeSelect()
end

--羁绊势力Tag页切换
function TeamControllerLayer:MakeSelect_ModuleFetter(index)
    for k, v in pairs(self.ModuleFetterMenuTags) do
        v:MakeSelected(false)
    end
    self.ModuleFetterMenuTags[index]:MakeSelected(true)

    self.go_fetterPower:SetActive(false)
    self.go_fetterHero:SetActive(false)

    if index == 1 then
        --羁绊
        self.go_fetterHero:SetActive(true)
        self:onFetterHeroClick()
    elseif index == 2 then
        --势力
        self.go_fetterPower:SetActive(true)
        self:onFetterPowerClick()
    end

    self.NowSelectTagIndex = index
end

function TeamControllerLayer:onFetterHeroClick()
    for i, v in ipairs(self.fetterList) do
        v:Close()
    end

    self:refreshFetter()
end

function TeamControllerLayer:refreshFetter()
    self:closeAllFetter()
    local index = 1
    table.Clear(self.relations)

    --local team = GBIns:GetTeam(self.TeamIndex)
    local team = self.Teams["team" .. self.TeamIndex]
    for i = 1, 4 do
        if team[i] ~= nil and team[i] ~= -1 and team[i] ~= 0 then
            local Relations = UnitConfig.instance():getHeroCfgById(team[i]).Relations
            for i, v in ipairs(Relations) do
                if v ~= 0 then
                    local rjo = Relation2Config.instance():getCfgById(v)
                    if rjo and rjo.type == 2 then
                        local canAdd = true
                        if table.indexOf(self.relations, v) == nil then
                            self.HfetterList[index]:TeamSetHero(rjo, team)
                            table.insert(self.relations, v)
                            index = index + 1
                        end
                    end
                end
            end
        end
    end

    for i, v in ipairs(self.HfetterList) do
        if v.unLock == false then
            v.transform:SetAsLastSibling()
        elseif v.canUse == true then
            v.transform:SetAsFirstSibling()
        end
    end

    -- for i,v in ipairs(self.HfetterList) do
    --     if not v.white.gameObject.activeSelf then
    --         v.transform:SetAsFirstSibling()
    --     end
    -- end
end

function TeamControllerLayer:closeAllFetter()
    for i, v in ipairs(self.HfetterList) do
        v.gameObject:SetActive(false)
    end
end

function TeamControllerLayer:onFetterPowerClick()
    for i, v in ipairs(self.HfetterList) do
        v:Close()
    end

    self:refreshPower()
end

function TeamControllerLayer:refreshPower()
    local index = 1
    for k, v in pairs(Relation2Config.instance():getConfigs()) do
        if v.type == 1 then
            self.fetterList[index]:TeamSetPower(v, self.Teams["team" .. self.TeamIndex])
            self.fetterList[index]:SetIcon("Camp_" .. v.id)
            index = index + 1
        end
    end
end

function TeamControllerLayer:onReformationClick()
    self:SaveTeam(
        AsyncUI.action(function()

            AsyncUI.new(ReformationControlleLayer, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false), self.TeamIndex)
    self.gameObject:SetActive(false)
        end, true, false)
    )
end

function TeamControllerLayer:onPracticeClick()
    -- BattleData.pms.flag = false
    -- BattleData.pms.enemy_team_pms = {
    --     x = 6, y = 2, skills = {}, passive = {}, hp = 5000, atk = 0, attr = 1, avatarid = 30001, unit.def1 = 1000, unit.def2 = 1000, unit.attack_range = 0, unit.move = 0, unit.job = 203
    -- }
    -- BattleData.pms.my_team_pms = {

    -- }
    -- BattleData.pms.
    self:saveSingleTeam(
        AsyncUI.action(function()
            GBIns:startBattle(
                self.TeamIndex,
                15,
                AsyncUI.action(function(data)
                    -- body
                    BattleSceneFrom = "teamcontroller" .. "|" .. self.TeamIndex
                    BattleData.pms = data
                    BattleData.pms.testMode = 1
                    SwitchToScene("BattleScene") --跳转到战斗场景
                end, true, false),
                AsyncUI.action(function()
                    -- body
                end, true, false)
            )
        end, true, false)
    )
end

function TeamControllerLayer:saveSingleTeam(func)
    local uTeam = GBIns:GetTeam(self.TeamIndex)
    local myTeam = self.Teams["team" .. self.TeamIndex]

    local needSave = false
    local sum = 0
    for i = 1, 4 do
        local hid = myTeam[i]
        if tonumber(hid) ~= tonumber(uTeam[i]) then
            needSave = true
        end

        sum = sum + hid
    end

    if sum <= 0 then
        PopBox:ShowPopID(20020)
        return
    end

    local onsuccess = AsyncUI.action(function()
        if func then
            func()
        end
    end, true, false)

    if needSave then
        GBIns:saveTeam(
            self.TeamIndex,
            json.encode(myTeam),
            onsuccess,
            AsyncUI.action(function()
            end, true, false)
        )
    else
        onsuccess()
    end
end


AsyncUI.install(TeamControllerLayer, "ControllerLayer.TeamControllerLayer", 9, true)
return TeamControllerLayer

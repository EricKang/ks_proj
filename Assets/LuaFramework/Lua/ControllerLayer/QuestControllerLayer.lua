local AsyncUI = require("Utils.AsyncUI")
local QuestControllerLayer = {}

QuestControllerLayer.__index = QuestControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local UpgradeControllerLayer = require "ControllerLayer.UpgradeControllerLayer"
local PveControllerLayer = require "ControllerLayer.PveControllerLayer"
local GachaControllerLayer = require "ControllerLayer.GachaControllerLayer"
local FriendControllerLayer = require "ControllerLayer.FriendControllerLayer"
local GuideControllerLayer = require "ControllerLayer.GuideControllerLayer"
local BagControllerLayer = require "ControllerLayer.BagControllerLayer"
local StoneControllerLayer = require "ControllerLayer.StoneControllerLayer"
local DormControllerLayer = import("ControllerLayer.DormControllerLayer")
local CommandCenter = import("ControllerLayer.NewBase.CommandCenter")
local FetterControllerLayer = import("ControllerLayer.FetterControllerLayer")
local BathroomControllerLayer = import("ControllerLayer.BathroomControllerLayer")
local GuideControllerLayer = import("ControllerLayer.GuideControllerLayer")
local BaseShopControllerLayer = import("ControllerLayer.BaseShopControllerLayer")

local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local GBLua = import("Entity.GBLua")

local MenuTagItem = import(".MenuTag.MenuTagItem")
local QuestItem = import(".Quest.QuestItem")

local QuestJODic = require "Config.QuestConfig"
local TeamLvupAnimLayer = require("ControllerLayer.TeamLvupAnimLayer")
local EventDispatcher = require("Common.EventDispatcher")
local StageDic = require "Config.StageConfig"
function QuestControllerLayer:New(parentTransform, onfinished, onAllfinish, onLoadFinish, onloadcomplete)
    local self = {}
    setmetatable(self, QuestControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.onLoadFinish = onLoadFinish
    self._uiClass = QuestControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.QuestControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, onLoadFinish), onloadcomplete)
end

function QuestControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Quest/AchiListItem",
        "UI/Quest/QuestController",
        "UI/Quest/QuestListItem"
    }, oncomplete)
end

function QuestControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, onLoadFinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    LuaResManager:loadRes(
        "Quest",
        "QuestController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            if type(onLoadFinish) == "function" then
                onLoadFinish()
            end
        end, true, false)
    )

    --标题栏货币
    -- local Items ={4,1,2}
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        nil,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false)
    )

    --Tag页
    local Tag_Daily = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_Daily").gameObject)
    local Tag_Main = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_Main").gameObject)
    local Tag_Extra = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_Extra").gameObject)
    local Tag_Achi = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_Achi").gameObject)
    local Tag_Weekly = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_Weekly").gameObject)

    Tag_Daily.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    Tag_Main.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    Tag_Extra.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    Tag_Achi.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(4)
        end, true, false)
    )
    Tag_Weekly.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(5)
        end, true, false)
    )
    self.MenuTags = {}
    table.insert(self.MenuTags, Tag_Daily)
    table.insert(self.MenuTags, Tag_Main)
    table.insert(self.MenuTags, Tag_Extra)
    table.insert(self.MenuTags, Tag_Achi)
    table.insert(self.MenuTags, Tag_Weekly)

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

    --一键领取
    local AllGetBtn =
        Util.FindChild(self.gameObject.transform, "GetAllBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnAllGetCkick()
        end, true, false)
    )

    --任务
    self.QuestItems = {}
    self.tr_questRoot = Util.FindChild(self.gameObject.transform, "ShowList_Quest")
    LuaResManager:loadRes(
        "Quest",
        "QuestListItem",
        AsyncUI.action(function(_prefab)
            self.quest_item = newObject(_prefab)
        end, true, false)
    )
    self.quest_item.transform:SetParent(self.tr_questRoot.transform)
    self.quest_item:SetActive(false)

    --成就
    self.AchiItems = {}
    self.tr_achiRoot = Util.FindChild(self.gameObject.transform, "ShowList_Achi")
    LuaResManager:loadRes(
        "Quest",
        "AchiListItem",
        AsyncUI.action(function(_prefab)
            self.achi_item = newObject(_prefab)
        end, true, false)
    )
    self.achi_item.transform:SetParent(self.tr_achiRoot.transform)
    self.achi_item:SetActive(false)

    self.New_Main = self.transform:Find("menu/btns/Mask/List/MenuTag_Main/new").gameObject
    self.New_Daily = self.transform:Find("menu/btns/Mask/List/MenuTag_Daily/new").gameObject
    self.New_Extra = self.transform:Find("menu/btns/Mask/List/MenuTag_Extra/new").gameObject
    self.New_Achi = self.transform:Find("menu/btns/Mask/List/MenuTag_Achi/new").gameObject
    self.New_Weekly = self.transform:Find("menu/btns/Mask/List/MenuTag_Weekly/new").gameObject

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.no_Mainen = self.transform:Find("menu/btns/Mask/List/MenuTag_Main/notselect/engt").gameObject
            self.no_Dailyen = self.transform:Find("menu/btns/Mask/List/MenuTag_Daily/notselect/engt").gameObject
            self.no_Extra = self.transform:Find("menu/btns/Mask/List/MenuTag_Extra/notselect/engt").gameObject
            self.no_Achi= self.transform:Find("menu/btns/Mask/List/MenuTag_Achi/notselect/engt").gameObject
            self.no_Weekly = self.transform:Find("menu/btns/Mask/List/MenuTag_Weekly/notselect/engt").gameObject

            self.se_Mainen = self.transform:Find("menu/btns/Mask/List/MenuTag_Main/select/engt").gameObject
            self.se_Dailyen = self.transform:Find("menu/btns/Mask/List/MenuTag_Daily/select/engt").gameObject
            self.se_Extra = self.transform:Find("menu/btns/Mask/List/MenuTag_Extra/select/engt").gameObject
            self.se_Achi= self.transform:Find("menu/btns/Mask/List/MenuTag_Achi/select/engt").gameObject
            self.se_Weekly = self.transform:Find("menu/btns/Mask/List/MenuTag_Weekly/select/engt").gameObject

            self.no_Mainen:SetActive(false)
            self.no_Dailyen:SetActive(false)
            self.no_Extra:SetActive(false)
            self.no_Achi:SetActive(false)
            self.no_Weekly:SetActive(false)
            self.se_Mainen:SetActive(false)
            self.se_Dailyen:SetActive(false)
            self.se_Extra:SetActive(false)
            self.se_Achi:SetActive(false)
            self.se_Weekly:SetActive(false)

            
  
        
        end
    end

    self.SCView_Quest = self.tr_questRoot:GetComponent("SuperScrollViewController")
    self.SCView_Achi = self.tr_achiRoot:GetComponent("SuperScrollViewController")

    self.SCView_Achi:NewScroll(
        self.achi_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshAchi(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.SCView_Quest:NewScroll(
        self.quest_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshQuest(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.QuestJODic = QuestJODic.instance()

    self.eventHandlers = {}

    table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onSigleQuestChange", handler(self, self.onSigleQuestChange)))

    self:Show(true)

    return self

end

--任务状态改变
function QuestControllerLayer:onSigleQuestChange(id)
    --logError("onSigleQuestChange")
    self:ContiRefeshQuest()
end

function QuestControllerLayer:RefeshiUI()
    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    self:ContiRefeshQuest()
    self:CheckNew()
    self:RefeshTitle()
end

function QuestControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self:MakeSelect(1)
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

--Tag页切换
function QuestControllerLayer:MakeSelect(index)
    if index == nil then
        index = 1
    end

    if self.NowSelectTagIndex == index then
        return
    end

    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self:RefeshTitle()

    self.NowSelectTagIndex = index
    self:ContiRefeshQuest()

    self:CheckNew()
end

function QuestControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function QuestControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

---------------------------------------------------------------------------任务部分
---------------------------------------------------------------------------任务部分
---------------------------------------------------------------------------任务部分
--刷新任务(不删除原有任务,切Tag的时候用)
function QuestControllerLayer:ContiRefeshQuest()
    self:GetQuestList(self.NowSelectTagIndex)

    self.tr_questRoot.gameObject:SetActive(false)
    self.tr_achiRoot.gameObject:SetActive(false)

    if self.NowSelectTagIndex == 4 then
        self.tr_questRoot.gameObject:SetActive(false)
        self.tr_achiRoot.gameObject:SetActive(true)
        self.SCView_Achi:ContinueScroll(#self.ShowList_Achi)
    else
        self.tr_questRoot.gameObject:SetActive(true)
        self.tr_achiRoot.gameObject:SetActive(false)
        self.TrueShowList = {}
        if self.NowSelectTagIndex == 1 then
            self.TrueShowList = self.ShowList_Daily
        elseif self.NowSelectTagIndex == 2 then
            self.TrueShowList = self.ShowList_Main
        elseif self.NowSelectTagIndex == 3 then
            self.TrueShowList = self.ShowList_Extra
        elseif self.NowSelectTagIndex == 5 then
            self.TrueShowList = self.ShowList_Weekly
        end
        self.SCView_Quest:ContinueScroll(#self.TrueShowList)
    end
end

function QuestControllerLayer:GetQuest(_qi)
    GBIns:completeQuest(
        _qi.Quest.id,
        AsyncUI.action(function(obj)
            -- logError("领取成功")
            -- _qi:SetAnim(function()
            -- end)
            self:OnRefeshRemoveItems(_qi)
            PopRewardBox:ShowPopItems(
                obj,
                AsyncUI.action(function()
                    if obj.lvup ~= nil then
                        local info = obj.lvup
                        local team_lvupdata = {
                            lv = info.lvupinfo.data.data.lv,
                            exp = info.lvupinfo.data.data.exp,
                            oldlv = info.lvupinfo.data.orginfo.oldlv,
                            oldexp = info.lvupinfo.data.orginfo.oldexp,
                            physic_old = info.org_physic,
                            physic = info.new_physic
                        }

                        if team_lvupdata.lv > team_lvupdata.oldlv then --升级了
                            AsyncUI.new(TeamLvupAnimLayer, self.parentTransform, team_lvupdata, AsyncUI.action(function()
                                    if GBIns:isRunningAnyLvupTuto() then --如果升级了，到了教程，跳转场景
                                        SwitchToScene("MainScene")
                                    end
                                end, true, false))
                        end
                    else
                        EventDispatcher.instance():dispatchEvent("OnQuestCompleteUIEnd")
                    end
                end, true, false)
            )

            --TeamLvupAnimLayer
        end, true, false),
        AsyncUI.action(function()
            -- logError("领取失败")
        end, true, false)
    )
end

function QuestControllerLayer:OnRefeshRemoveItems(_go)
    local trGroup = nil
    if self.NowSelectTagIndex == 4 then
        trGroup = Util.FindChild(self.tr_achiRoot, "List")
    else
        trGroup = Util.FindChild(self.tr_questRoot, "List")
    end

    self:ContiRefeshQuest()
end

function QuestControllerLayer:CheckNew()
    self.New_Main:SetActive(false)
    self.New_Extra:SetActive(false)
    self.New_Achi:SetActive(false)
    self.New_Daily:SetActive(false)
    self.New_Weekly:SetActive(false)

    for i, v in ipairs(self.ShowList_Achi) do
        if v.state == 1 then
            self.New_Achi:SetActive(true)
            break
        end
    end
    for i, v in ipairs(self.ShowList_Main) do
        if v.state == 1 then
            self.New_Main:SetActive(true)
            break
        end
    end
    for i, v in ipairs(self.ShowList_Daily) do
        if v.state == 1 then
            self.New_Daily:SetActive(true)
            break
        end
    end
    for i, v in ipairs(self.ShowList_Extra) do
        if v.state == 1 then
            self.New_Extra:SetActive(true)
            break
        end
    end
    for i, v in ipairs(self.ShowList_Weekly) do
        if v.state == 1 then
            self.New_Weekly:SetActive(true)
            break
        end
    end
end

function QuestControllerLayer:JumpTo(_qi)
    return AsyncUI.run(function()
    local JumpInfo = _qi.QJO.SkipTo

    local data = {
        source_type = JumpInfo[1],
        source_par = JumpInfo[2]
    }
    local ItemGet = import("ControllerLayer/TwoStageBox/ItemGet/ItemGet")
    ItemGet.onJumpClick(
        data,
        AsyncUI.action(function()
            self:Show(false)
        end, true, false),
        AsyncUI.action(function()
            self.gameObject:SetActive(true)
            self:RefeshiUI()
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
    
    do
        return
    end

    --具体的主线关卡
    if JumpInfo[1] == 1 then
        --每日行动

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        if JumpInfo[2] == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            local chapterid = StageDic.instance():getCfgWithId(JumpInfo[2]).chapter
            --local chapterid = tonumber(string.sub(tostring(JumpInfo[2]),1,1))
            pcl:OnChaptClick(chapterid)
            pcl:OnSamallStageClick(JumpInfo[2])
            pcl:ResetJumpBack()
        end
    elseif JumpInfo[1] == 2 then
        --营救行动
        if GBIns:getLv() >= SYSLOCK["dailyAct"] then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            if JumpInfo[2] == 0 then
                pcl:MakeSelectBattleType(1)
                pcl.pveMenu:OnDailyClick()
                pcl:ResetJumpBack()
            else
                pcl:MakeSelectBattleType(1)
                pcl.pveMenu:OnDailyClick()
                pcl:OnChaptClick(JumpInfo[2])
                pcl:ResetJumpBack()
            end
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["dailyAct"])))
        end
    elseif JumpInfo[1] == 3 then
        --虚拟演习
        if GBIns:getLv() >= SYSLOCK["tower"] then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            pcl:AfterShowTower()
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["tower"])))
        end
    elseif JumpInfo[1] == 4 then
        --扭蛋
        -- if GBIns:getLv() >= SYSLOCK["NRTA"] then
        if GBIns:doesPuppetOpen() then

            local pcl =
                AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            pcl:MakeSelectBattleType(2)
        else
            -- PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["NRTA"])))
            local StageConfig = import("Config.StageConfig")
            local stageCfg = StageConfig.instance():getCfgWithId(215)
            PopBox:ShowPopTex(string.format(GetUITransTex(11068), stageCfg.title .. " " .. stageCfg.name))
        end
    elseif JumpInfo[1] == 5 then
        --通感者者页签

        local pcl =
            AsyncUI.new(GachaControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
    elseif JumpInfo[1] == 6 then
        --商城
        AsyncUI.new(UpgradeControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false), nil, AsyncUI.action(function(layer)
                self:Show(false)
                layer:MakeSelect(JumpInfo[2])
            end, true, false))
    elseif JumpInfo[1] == 7 then
        --好友

        --local layer = import("ControllerLayer.NewShopControllerLayer")
        local layer = import("ControllerLayer.ShopControllerLayer")
        local pcl =
            AsyncUI.new(layer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        pcl:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 8 then
        --任务
        if GBIns:getLv() >= SYSLOCK["friend"] then
            local pcl =
                AsyncUI.new(FriendControllerLayer, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false), AsyncUI.action(function()
                    self:Show(false)
                end, true, false))
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["friend"])))
        end
    elseif JumpInfo[1] == 9 then
        --图鉴
        self:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 10 then
        --背包
        if GBIns:getLv() >= SYSLOCK["guide"] then

            local pcl =
                AsyncUI.new(GuideControllerLayer, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
            pcl:MakeSelect(JumpInfo[2])
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["guide"])))
        end
    elseif JumpInfo[1] == 11 then
        --活动页面

        local pcl =
            AsyncUI.new(BagControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        pcl:MakeSelect(JumpInfo[2])
    elseif JumpInfo[1] == 12 then
        --主线章节选择(普通)
        AsyncUI.deferHide(function() self:Show(false) end)
        local EventControllerLayer = require "ControllerLayer.EventControllerLayer"
        if EventControllerLayer.checkActive(JumpInfo[2]) then
            local pcl =
                AsyncUI.new(EventControllerLayer, getRootPos(), JumpInfo[2], AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self:RefeshiUI()
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
        else
            self:Show(true)
        end
    elseif JumpInfo[1] == 13 then
        --子程式

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        if JumpInfo[2] == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:OnChaptClick(JumpInfo[2])
            pcl:ShowHard(false)
            pcl:ResetJumpBack()
        end
    elseif JumpInfo[1] == 14 then
        --主线章节选择(困难)

        local pcl =
            AsyncUI.new(StoneControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
    elseif JumpInfo[1] == 15 then
        --基地跳转

        local pcl =
            AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self:RefeshiUI()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        if JumpInfo[2] == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:OnChaptClick(JumpInfo[2])
            pcl:ShowHard(true)
            pcl:ResetJumpBack()
        end
    elseif JumpInfo[1] == 16 then
        local info2 = JumpInfo[2]

        if info2 == 1 then
            --宿舍

            local dcl =
                AsyncUI.new(DormControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:Show(true)
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
        elseif info2 == 2 then
            --浴室 
            GBIns:getRoomList(AsyncUI.action(function( )

                local dl = AsyncUI.new(BathroomControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:Show(true);
                end, true, false), AsyncUI.action(function()
                    
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false);
            end, true, false) , AsyncUI.action(function (  )
                -- logError("拉取浴室信息失败");
            end, true, false) )
        elseif info2 == 3 then
            --委托中心
            local func = AsyncUI.action(function()

                local EntrustControllerLayer = import("ControllerLayer.EntrustControllerLayer")
                local ecl =
                    AsyncUI.new(EntrustControllerLayer, getRootPos(), AsyncUI.action(function()
                        self:Show(true)
                    end, true, false), AsyncUI.action(function()
                        self:onBackHomeBtnClick()
                    end, true, false))
    self:Show(false)
            end, true, false)
            if GBIns.entrustList == nil then
                GBIns:getEntrustData(
                    func,
                    AsyncUI.action(function()
                    end, true, false)
                )
            else
                func()
            end
        elseif info2 == 4 then
            --资料库


            local el =
                AsyncUI.new(GuideControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:Show(true)
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
        elseif info2 == 5 then
            --会客室

            local cl =
            AsyncUI.new(CommandCenter, GBIns.id, getRootPos(), AsyncUI.action(function()
                    self:Show(true)
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
        elseif info2 == 6 then
            --基地商城

            local cl =
                AsyncUI.new(BaseShopControllerLayer, getRootPos(), AsyncUI.action(function()
                    self:Show(true)
                end, true, false), AsyncUI.action(function()
                    self:onBackHomeBtnClick()
                end, true, false))
    self:Show(false)
        end
    elseif JumpInfo[1] == 17 then

        local cl =
            AsyncUI.new(FetterControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
        local info2 = JumpInfo[2]
        if info2 == 1 then
            cl:ShowFetter()
        elseif info2 == 2 then
            cl:ShowPower()
        end
    end

    end)
end

--刷新单个任务
function QuestControllerLayer:OnRefeshQuest(_transform, ID)
    for k, v in pairs(self.QuestItems) do
        if v.transform == _transform then
            v:refreshMeQuest(self.TrueShowList[ID])
            return
        end
    end

    local qi =
        QuestItem:SetItem_Quest(
        _transform,
        self.TrueShowList[ID],
        AsyncUI.action(function(qi)
            self:JumpTo(qi)
        end, true, false),
        AsyncUI.action(function(_qi)
            self:GetQuest(_qi)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
    table.insert(self.QuestItems, qi)
end

--刷新单个成就
function QuestControllerLayer:OnRefeshAchi(_transform, ID)
    for k, v in pairs(self.AchiItems) do
        if v.transform == _transform then
            v:refreshMeAchi(self.ShowList_Achi[ID])
            return
        end
    end

    local ai =
        QuestItem:SetItem_Achi(
        _transform,
        self.ShowList_Achi[ID],
        AsyncUI.action(function(_ai)
            self:JumpTo(_ai)
        end, true, false),
        AsyncUI.action(function(_ai)
            self:GetQuest(_ai)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
    table.insert(self.AchiItems, ai)
end

--从表里拿任务
function QuestControllerLayer:GetQuestList(index)
    self.ShowList_Achi = {}
    self.ShowList_Main = {}
    self.ShowList_Extra = {}
    self.ShowList_Daily = {}
    self.ShowList_Weekly = {}
    -- self.QuestItems = {};
    -- self.AchiItems = {};

    local QuestDic = GBLua.Instance():GetShowQuests()

    for k, v in pairs(QuestDic) do
        local QJO = self.QuestJODic:getCfgWithId(v.qid)
        if QJO ~= nil then
            if QJO.type == 2 and QJO.goal ~= 257 and QJO.goal ~= 263 then
                table.insert(self.ShowList_Achi, v)
            elseif QJO.type == 3 and QJO.goal ~= 257 and QJO.goal ~= 263 and QJO.goal ~= 2 and QJO.goal ~= 202 then
                table.insert(self.ShowList_Daily, v)
            elseif QJO.type == 1 and QJO.goal ~= 257 and QJO.goal ~= 263 and QJO.goal ~= 202 then
                table.insert(self.ShowList_Main, v)
            elseif QJO.type == 6 and QJO.goal ~= 257 and QJO.goal ~= 263 and QJO.goal ~= 2 and QJO.goal ~= 20 then
                table.insert(self.ShowList_Extra, v)
            elseif QJO.type == 4 and QJO.goal ~= 257 and QJO.goal ~= 263 and QJO.goal ~= 2 then
                table.insert(self.ShowList_Weekly, v)
            end
        end
    end

    if index == 4 then
        self.NowQuestType = 2
        self:SortQuestAchi(self.ShowList_Achi)
    elseif index == 1 then
        self.NowQuestType = 3
        self:SortQuestAchi(self.ShowList_Daily)

        --把完成的加进去
        for k,v in pairs(GBIns.finished_quest) do
            --print(k,v)
            local QJO = self.QuestJODic:getCfgWithId(v)
            if QJO ~= nil and QJO.type == 3 and QJO.goal ~= 257 and QJO.goal ~= 263 and QJO.goal ~= 2 and QJO.goal ~= 202 then
                local quest = {}
                quest["id"] = v
                quest["qid"] = v
                quest["num"] = QJO.goal_val
                quest["state"] = 2
                table.insert(self.ShowList_Daily, quest)
            end
        end


    elseif index == 3 then
        self.NowQuestType = 6
        self:SortQuestAchi(self.ShowList_Extra)
    elseif index == 2 then
        self.NowQuestType = 1
        self:SortQuestAchi(self.ShowList_Main)
    elseif index == 5 then
        self.NowQuestType = 4
        self:SortQuestAchi(self.ShowList_Weekly)

        --把完成的加进去
        for k,v in pairs(GBIns.finished_quest) do
            --print(k,v)
            local QJO = self.QuestJODic:getCfgWithId(v)
            if QJO ~= nil and QJO.type == 4 and QJO.goal ~= 257 and QJO.goal ~= 263 and QJO.goal ~= 2 then
                local quest = {}
                quest["id"] = v
                quest["qid"] = v
                quest["num"] = QJO.goal_val
                quest["state"] = 2
                table.insert(self.ShowList_Weekly, quest)
            end
        end
    end
end

--排序任务
function QuestControllerLayer:SortQuestAchi(list)
    table.sort(
        list,
        AsyncUI.action(function(a, b)
            local idxa = a.qid
            local idxb = b.qid
            local QJOa = self.QuestJODic:getCfgWithId(a.qid)
            local QJOb = self.QuestJODic:getCfgWithId(b.qid)

            if a.state == 1 then
                idxa = idxa + 100000
            elseif a.state == 2 then
                idxa = idxa - 100000
            else
                if a.num ~= 0 then
                    idxa = idxa + (a.num / QJOa.goal_val) * 10000
                end
            end

            if b.state == 1 then
                idxb = idxb + 100000
            elseif b.state == 2 then
                idxb = idxb - 100000
            else
                if b.num ~= 0 then
                    idxb = idxb + (b.num / QJOb.goal_val) * 10000
                end
            end

            return idxa > idxb
        end, true, false)
    )
end

--一键领取按钮
function QuestControllerLayer:OnAllGetCkick()
    local qusets = {self.ShowList_Main, self.ShowList_Achi, self.ShowList_Daily, self.ShowList_Weekly, {}, self.ShowList_Extra}

    local canComplete = false
    for k, v in pairs(qusets[self.NowQuestType]) do
        if v.state == 1 then
            canComplete = true
            break
        end
    end

    if not canComplete then
        PopBox:ShowPopID(20185)
        return
    end

    GBIns:completeAllQuest(
        self.NowQuestType,
        AsyncUI.action(function(obj)
            self:ContiRefeshQuest()

            PopRewardBox:ShowPopItems(
                obj,
                AsyncUI.action(function()
                    if obj.lvup ~= nil then
                        local info = obj.lvup
                        local team_lvupdata = {
                            lv = info.lvupinfo.data.data.lv,
                            exp = info.lvupinfo.data.data.exp,
                            oldlv = info.lvupinfo.data.orginfo.oldlv,
                            oldexp = info.lvupinfo.data.orginfo.oldexp,
                            physic_old = info.org_physic,
                            physic = info.new_physic
                        }

                        if team_lvupdata.lv > team_lvupdata.oldlv then --升级了
                            AsyncUI.new(TeamLvupAnimLayer, self.parentTransform, team_lvupdata, AsyncUI.action(function()
                                    if GBIns:isRunningAnyLvupTuto() then --如果升级了，到了教程，跳转场景
                                        SwitchToScene("MainScene")
                                    end
                                end, true, false))
                        end
                    else
                        EventDispatcher.instance():dispatchEvent("OnQuestCompleteUIEnd")
                    end
                end, true, false)
            )
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

--刷新标题栏
function QuestControllerLayer:RefeshTitle()
    self.Cur:RefeshTitle()
end

function QuestControllerLayer:onDestroy()
    for i, v in ipairs(self.eventHandlers) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end


AsyncUI.install(QuestControllerLayer, "ControllerLayer.QuestControllerLayer", 5, true)
return QuestControllerLayer

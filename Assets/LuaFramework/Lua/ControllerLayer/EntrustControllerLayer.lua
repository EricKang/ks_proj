local AsyncUI = require("Utils.AsyncUI")
local EntrustControllerLayer = {
    autoFinishDic = {},
    hireBuffs = {}, --存入佣兵的id，没有佣兵的位置为0
    NowBuffIndex = 0 --选择buff时，对应hireBuffs中的值，未选buff时为0
}

EntrustControllerLayer.__index = EntrustControllerLayer

local LuaResManager = require("Utils.LuaResManager")

local ItemDic = require "Config.ItemDic"
local JobBaseDic = require "Config.JobBaseConfig"
local MercenaryDic = require "Config.MercenaryConfig"
local OfflineQuestDic = require "Config.OfflineQuestConfig"
local UnitDic = require "Config.UnitConfig"
local GameConfig = require "Config.GameConfig"

local SimpleItem = import(".Bag.SimpleItem")

local MenuTagItem = import(".MenuTag.MenuTagItem")
local FenJieItem = import(".Upgrade.FenJieItem")

local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")
local SortScreenBoxLayer = import(".TwoStageBox.SortScreenBoxLayer")
local UIDropDownLayer = import(".TwoStageBox.SortScreen.UIDropDownLayer")

local YBItem = import(".Entrust.YBItem")
local RWItem = import(".Entrust.RWItem")
local RWSelectItem = import(".Entrust.RWSelectItem")

local BuildingUpPanel = import("ControllerLayer.NewBase.BuildingUpPanel")

function EntrustControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, EntrustControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = EntrustControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.EntrustControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function EntrustControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Entrust/EntrustController",
        "UI/Entrust/YBItem"
    }, oncomplete)
end

function EntrustControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Entrust",
        "EntrustController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end, true, false)
    )

    --大Tag页面
    self.go_RWTag = Util.FindChild(self.transform, "RWTag").gameObject
    self.go_YBTag = Util.FindChild(self.transform, "YBTag").gameObject
    self.go_SkillTag = Util.FindChild(self.transform, "SkillTag").gameObject

    --标题栏货币
    self.Zuanshi1 = Util.FindChild(self.transform, "zuanshi1")
    self.Zuanshi2 = Util.FindChild(self.transform, "zuanshi2")
    self.BianDang1 = Util.FindChild(self.transform, "biandang1")
    self.BianDang2 = Util.FindChild(self.transform, "biandang2")
    self.JinBi = Util.FindChild(self.transform, "jinbi")

    self.RuleBtn = Util.FindChild(self.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    --Tag页
    local RWTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "RWTagBtn").gameObject)
    local YBTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "YBTagBtn").gameObject)
    local SkillTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "SkillTagBtn").gameObject)
    RWTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    YBTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    SkillTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    self.MenuTags = {}
    table.insert(self.MenuTags, RWTag)
    table.insert(self.MenuTags, YBTag)
    table.insert(self.MenuTags, SkillTag)

    --升级管理
    self.infoPanel =
        BuildingUpPanel:New(
        self.transform:Find("Info"),
        106,
        AsyncUI.action(function()
        end, true, false),
        AsyncUI.action(function()
            local building = GBIns:getBuildingByBid(106)
            if building then
                self.lvTxt.text = "LV-" .. building.lv
            else
                self.lvTxt.text = ""
            end
        end, true, false)
    )

    self.btnBg = self.transform:Find("btnbg").gameObject
    self.btnBg:SetActive(true)
    self.btnInfoGo = self.transform:Find("btnbg/btnInfo").gameObject
    self.btnInfoGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.infoPanel:Show(true)
        end, true, false)
    )
    --泰文适配
    if isENChannel() then
        if getCurrentLan() == "Thai" then
            self.tr_btnInfo_t = self.transform:Find("btnbg/btnInfo/Text")
            self.tr_btnInfo_t.transform.localPosition = Vector3(self.tr_btnInfo_t.transform.localPosition.x + 83,self.tr_btnInfo_t.transform.localPosition.y,0)
            self.tr_btnInfo_lv = self.transform:Find("btnbg/btnInfo/lv")
            self.tr_btnInfo_lv.transform.localPosition = Vector3(self.tr_btnInfo_lv.transform.localPosition.x + 172,self.tr_btnInfo_lv.transform.localPosition.y,0)
        end
        if getCurrentLan() == "English" then
            self.tr_btnInfo_t = self.transform:Find("btnbg/btnInfo/Text")
            self.tr_btnInfo_t1 = self.transform:Find("btnbg/btnInfo/t1")
            self.tr_btnInfo_t1.gameObject:SetActive(false)
            self.tr_btnInfo_t.transform.localPosition = Vector3(26.7,-0.9500122,0)
            self.tr_btnInfo_lv = self.transform:Find("btnbg/btnInfo/lv")
            self.tr_btnInfo_lv.transform.localPosition = Vector3(98.2,-3.8,0)
        end
    end
   
    self.showMenuBtn = self.transform:Find("showBtn").gameObject
    self.showMenuBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.btnBg.activeSelf then
                self.btnBg:SetActive(false)
            else
                self.btnBg:SetActive(true)
            end
        end, true, false)
    )
    self.lvTxt = self.btnInfoGo.transform:Find("lv"):GetComponent("Text")
    self.infoPanel.gameObject:SetActive(false)
    local building = GBIns:getBuildingByBid(106)
    if building then
        self.lvTxt.text = "LV-" .. building.lv
    else
        self.lvTxt.text = ""
    end

    --返回
    local backBtn =
        Util.FindChild(self.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    --佣兵列表
    self.ShowList_YB = {}
    self.YBItems = {}
    self.SCView_YB = Util.FindChild(self.transform, "YBs"):GetComponent("SuperScrollViewController")
    LuaResManager:loadRes(
        "Entrust",
        "YBItem",
        AsyncUI.action(function(_prefab)
            self.go_YBItem = newObject(_prefab)
            self.go_YBItem:SetActive(false)
            self.go_YBItem.transform:SetParent(self.transform)
        end, true, false)
    )

    self.SCView_YB:NewScroll(
        self.go_YBItem,
        #self.ShowList_YB,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshYB(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.YBNow = Util.FindChild(self.transform, "YBNow"):GetComponent("Text")
    self.YBNum = Util.FindChild(self.transform, "YBNum"):GetComponent("Text")

    --佣兵信息
    self.go_YBInfo = Util.FindChild(self.transform, "ChonseYB").gameObject
    self.go_YBInfo:SetActive(false)
    local backBtn =
        Util.FindChild(self.transform, "backBtn1"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCloseYBClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.transform, "backHome1"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.go_YBLock = Util.FindChild(self.transform, "Lock").gameObject
    self.go_YBNotLock = Util.FindChild(self.transform, "NoLock").gameObject

    self.YBName = Util.FindChild(self.transform, "YBName"):GetComponent("Text")
    self.YBID = Util.FindChild(self.transform, "YBID"):GetComponent("Text")
    self.YBLockInfo = Util.FindChild(self.transform, "YBLockInfo"):GetComponent("Text")
    self.YBDesc = Util.FindChild(self.transform, "YBDesc"):GetComponent("Text")
    self.YBLV = Util.FindChild(self.transform, "YBLV"):GetComponent("Text")
    self.YBGetNow = Util.FindChild(self.transform, "YBGetNow"):GetComponent("Text")
    self.YBGetNum = Util.FindChild(self.transform, "YBGetNum"):GetComponent("Text")
    self.LvUpInfo = Util.FindChild(self.transform, "LvUpInfo"):GetComponent("Text")

    self.YBCost1 = Util.FindChild(self.transform, "YBCost1")
    self.YBCost2 = Util.FindChild(self.transform, "YBCost2")
    self.FristGetCost = Util.FindChild(self.transform, "FristGetCost")

    self.FristGetBtn = Util.FindChild(self.transform, "FristGetBtn").gameObject
    self.FristGetBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:GetYB()
        end, true, false)
    )
    self.LockGetBtn = Util.FindChild(self.transform, "LockGetBtn").gameObject
    self.LockGetBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            PopBox:ShowPopID(20143)
            --未解锁无法招募佣兵
            return
        end, true, false)
    )

    local LvUpBtn =
        Util.FindChild(self.go_YBNotLock.transform, "LvUpBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:LvUpYB()
        end, true, false)
    )
    local GetBtn =
        Util.FindChild(self.go_YBNotLock.transform, "GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:GetYB()
        end, true, false)
    )

    --委托任务列表
    self.ShowList_RW = {}
    self.RWItems = {}
    -- self.SCView_RW = Util.FindChild(self.transform, "RWs"):GetComponent("SuperScrollViewController")
    self.RWList = self.transform:Find("RWTag/RWShow/RWs/Mask/List")
    self.go_RWItem = self.RWList:Find("RWItem").gameObject
    -- LuaResManager:loadRes(
    --     "Entrust",
    --     "RWItem",
    --     function(_prefab)
    --         self.go_RWItem = newObject(_prefab)
    --         self.go_RWItem:SetActive(false)
    --         self.go_RWItem.transform:SetParent(self.RWList)
    --         self.go_RWItem.transform.localScale = Vector3(1, 1, 1)
    --     end
    -- )

    self.RWTags = {}
    self.Tr_RWTag = Util.FindChild(self.transform, "RWTags")
    for i = 0, self.Tr_RWTag.childCount - 1 do
        local RWTag = MenuTagItem:SetItem(self.Tr_RWTag:GetChild(i).gameObject)
        RWTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:RWTagSelect(i + 1)
            end, true, false)
        )
        table.insert(self.RWTags, RWTag)
    end

    self.BotBtn = Util.FindChild(self.transform, "bgbot").gameObject
    self.RefeshBtn = Util.FindChild(self.transform, "RefeshBtn").gameObject
    self.RefeshBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:RefeshAllRW()
        end, true, false)
    )
    self.RefeshCost = Util.FindChild(self.transform, "RefeshCost")
    self.AllGetBtn = Util.FindChild(self.transform, "AllGetBtn").gameObject
    self.AllGetBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:AllGet()
        end, true, false)
    )

    --委托出战详情
    self.go_RWInfo = Util.FindChild(self.transform, "ChoseRW").gameObject
    self.go_RWInfo:SetActive(false)
    local backBtn =
        Util.FindChild(self.transform, "backBtn2"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCloseRWClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.transform, "backHome2"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
    self.YBHeroTags = {}
    self.Tr_YBHero = Util.FindChild(self.transform, "YBHeroTags")
    for i = 0, self.Tr_YBHero.childCount - 1 do
        local RWTag = MenuTagItem:SetItem(self.Tr_YBHero:GetChild(i).gameObject)
        RWTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:YBHeroTagSelect(i + 1)
            end, true, false)
        )
        table.insert(self.YBHeroTags, RWTag)
    end

    self.ChoseNum = 0
    self.ChoseList = {}
    self.Choses = {}
    self.SCView_Chose = Util.FindChild(self.transform, "ChoseRW/Chose"):GetComponent("SuperScrollViewController")

    self.SCView_Chose:NewScroll(
        self.go_YBItem,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshYBHero(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.RW_Name = Util.FindChild(self.transform, "RWName"):GetComponent("Text")
    self.RW_Lv = Util.FindChild(self.transform, "RWLV"):GetComponent("Text")
    self.RW_Chose = Util.FindChild(self.transform, "RWChose"):GetComponent("Text")
    self.RW_Time = Util.FindChild(self.transform, "RWTime"):GetComponent("Text")
    self.RW_Cover = Util.FindChild(self.transform, "RWCover")

    self.RW_Gift1 = Util.FindChild(self.transform, "RW_Gift1")
    self.RW_Gift2 = Util.FindChild(self.transform, "RW_Gift2")
    self.RW_Cost = Util.FindChild(self.transform, "RW_Cost")

    self.NowBuffT = Util.FindChild(self.transform, "NowBuffT"):GetComponent("Text")
    self.RedPoint = Util.FindChild(self.transform, "RedPoint").gameObject
    self.hireBuffs = {}
    self.DropUpDownTable = {}
    self.BuffDropDown = Util.FindChild(self.transform, "BuffDropUp")
    self.tr_DropUpItem = Util.FindChild(self.BuffDropDown, "sortBtnBg")
    self.BuffDropDown.gameObject:SetActive(false)
    self.ShowBuff = false
    local BuffsBtn =
        Util.FindChild(self.transform, "Buffs"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowBuffs()
        end, true, false)
    )

    self.SelectItems = {}
    self.Tr_SelectItem = Util.FindChild(self.transform, "Selects")
    for i = 0, self.Tr_SelectItem.childCount - 1 do
        table.insert(self.SelectItems, self.Tr_SelectItem:GetChild(i))
    end

    local GoLiXianBtn =
        Util.FindChild(self.transform, "ChoseRW/GoBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:GoLiXian()
        end, true, false)
    )
    local AutoTeamBtn =
        Util.FindChild(self.transform, "AutoTeamBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:AutoTeam()
        end, true, false)
    )

    self:createRws()

    self:Show(true)

    if GBIns:isRunningExplore() then
        --[[
        local tg_btn = GameObject.Find("CVS/EntrustController(Clone)/title/RuleBtn");
        local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton));
        
        _jb:InvokeOnclick();
        ]]
        GBIns:saveTuto(
            "Explore",
            AsyncUI.action(function()
            end, true, false),
            AsyncUI.action(function()
            end, true, false),
            1
        )
    end

    return self

end

function EntrustControllerLayer:Show(bool)
    self.UnitDic = UnitDic.instance()
    self.ItemDic = ItemDic.instance()
    self.GameConfig = GameConfig.instance()
    self.MercenaryDic = MercenaryDic.instance()
    self.OfflineQuestDic = OfflineQuestDic.instance()

    self.gameObject:SetActive(bool)
    if bool then
        self:RefeshTitle()
        self:MakeSelect(1)
    end
    if not (bool) then
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.coroutine = nil
        end
        self:UnLoadHeroFg()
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

--左边大Tag页切换
function EntrustControllerLayer:MakeSelect(index)
    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self.go_RWTag:SetActive(false)
    self.go_YBTag:SetActive(false)
    self.go_SkillTag:SetActive(false)

    if index == 1 then
        self.go_RWTag:SetActive(true)

        self:RWTagSelect(1)
    elseif index == 2 then
        self.go_YBTag:SetActive(true)

        self:RefeshYB()
    elseif index == 3 then
        self.go_SkillTag:SetActive(true)
    end
end

--显示系统规则
function EntrustControllerLayer:onRuleBtnClick()
    --[[
    local RuleBox = RuleBoxLayer:New(getRootPos(), 10)
    RuleBox.gameObject.layer = 5
    ]]

    TutoInfoBox:ShowMultiTutoImg2({"mission1","mission2","mission3","mission4","mission5","mission6","mission7"}, nil)

end

function EntrustControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function EntrustControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self.onAllfinish()
end

--刷新标题栏
function EntrustControllerLayer:RefeshTitle()
    local ZuanShiCount = 0
    local BianDangCount = 0
    local JinBiCount = 0
    BianDangCount = GBIns:getItemCountById(301)
    ZuanShiCount = GBIns:getItemCountById(2)
    JinBiCount = GBIns:getItemCountById(1)

    SimpleItem:SetItem(self.Zuanshi1, ZuanShiCount, 2, nil, nil)
    SimpleItem:SetItem(self.Zuanshi2, ZuanShiCount, 2, nil, nil)
    SimpleItem:SetItem(self.BianDang1, BianDangCount, 301, nil, nil)
    SimpleItem:SetItem(self.BianDang2, BianDangCount, 301, nil, nil)
    SimpleItem:SetItem(self.JinBi, JinBiCount, 1, nil, nil)
end

---------------------------------------------------------------------------------------------------------------------------------佣兵部分
---------------------------------------------------------------------------------------------------------------------------------佣兵部分
---------------------------------------------------------------------------------------------------------------------------------佣兵部分
--获取佣兵列表
function EntrustControllerLayer:GetYBList()
    self.ShowList_YB = {}

    local Count = 0

    for itemk, itemv in ipairs(GBIns.hires) do
        table.insert(self.ShowList_YB, itemv)

        if itemv.count > 0 then
            Count = Count + 1
        end

        if self.NowYB ~= nil then
            if self.NowYB.UID == itemv.mid then
                self.NowYB.YB.lv = itemv.lv
                self.NowYB.YB.count = itemv.count
            end
        end
    end

    --按ID排序
    table.sort(
        self.ShowList_YB,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )

    self.YBNow.text = Count
    self.YBNum.text = #GBIns.hires
end

--刷新所有佣兵信息
function EntrustControllerLayer:RefeshYB()
    self:GetYBList()
    self.SCView_YB:ContinueScroll(#self.ShowList_YB)
end

--单个佣兵信息的刷新方法
function EntrustControllerLayer:OnRefeshYB(_transform, ID)
    local YB = nil
    for k, v in pairs(self.YBItems) do
        if v.transform == _transform then
            YB = v
            break
        end
    end

    if YB == nil then
        YB =
            YBItem:New(
            _transform,
            AsyncUI.action(function(_YB)
                self:onYBClick(_YB)
            end, true, false)
        )
        table.insert(self.YBItems, YB)
    end

    YB:refreshMeYB(self.ShowList_YB[ID])

    if YB.YB.is_unlock == 0 then
        YB:SetLock(true)
        YB:SetGet(false, 1)
    else
        YB:SetLock(false)
        if YB.YB.count == 0 then
            YB:SetGet(true, 1)
        else
            YB:SetGet(false, 1)
        end
    end
end

--继续刷新一遍（进都不会归零）
function EntrustControllerLayer:ContiRefeshYB()
    self:GetYBList()
    self.SCView_YB:ContinueScroll(#self.ShowList_YB)
end

--显示单个佣兵信息详情页（招募、升级）
function EntrustControllerLayer:onYBClick(_YB)
    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onCloseYBClick()
        end, true, false)
    )

    self.go_YBInfo:SetActive(true)
    self.go_YBLock:SetActive(false)
    self.go_YBNotLock:SetActive(false)
    self.LockGetBtn:SetActive(false)
    self.FristGetBtn:SetActive(false)

    self.NowYB = _YB

    self.IsMaxLv = false
    self.IsMaxCnt = false
    self.NowLevelUp = nil

    self.YBName.text = _YB.HJO.name
    self.YBID.text = "NO." .. _YB.YB.mid
    self.YBLockInfo.text = _YB.HJO.desc
    self.YBDesc.text = _YB.HJO.Levelup[1].spfun_desc

    self:RefeshHeroFg(_YB.YB.mid)

    --未解锁
    if _YB.Lock.activeSelf then
        self.go_YBLock:SetActive(true)
        self.LockGetBtn:SetActive(true)
        return
    end

    --未招募
    if _YB.go_Get.activeSelf then
        self.go_YBLock:SetActive(true)
        self.FristGetBtn:SetActive(true)
        local FristGetCost = SimpleItem:SetItem(self.FristGetCost, _YB.HJO.Levelup[1].Recruits[2], _YB.HJO.Levelup[1].Recruits[1], nil, nil)
        self.NowLevelUp = _YB.HJO.Levelup[1]
        return
    else
        --已招募
        self.go_YBNotLock:SetActive(true)
    end

    local max = #_YB.HJO.Levelup
    for i, v in ipairs(_YB.HJO.Levelup) do
        if v.level == _YB.YB.lv then
            self.NowLevelUp = v
            if i + 1 > max then
                self.NextLevelUp = _YB.HJO.Levelup[max]
            else
                self.NextLevelUp = _YB.HJO.Levelup[i + 1]
            end

            if #_YB.HJO.Levelup == i then
                self.IsMaxLv = true
            end
            if v.max_count == _YB.YB.count then
                self.IsMaxCnt = true
            end
        end
    end
    self.YBLV.text = _YB.YB.lv
    self.YBGetNow.text = _YB.YB.count
    self.YBGetNum.text = self.NowLevelUp.max_count
    self.YBDesc.text = self.NowLevelUp.spfun_desc

    local cost1 = SimpleItem:SetItem(self.YBCost1, self.NowLevelUp.Recruits[2], self.NowLevelUp.Recruits[1], nil, nil)
    local cost2 = SimpleItem:SetItem(self.YBCost2, self.NextLevelUp.Costs[2], self.NextLevelUp.Costs[1], nil, nil)

    for i3, v3 in ipairs(self.NowYB.HJO.Levelup) do
        if v3.level == self.NowYB.YB.lv then
            if i3 == #self.NowYB.HJO.Levelup then
                self.LvUpInfo.gameObject:SetActive(false)
            else
                self.LvUpInfo.gameObject:SetActive(true)
                self.LvUpInfo.text = GetUITransTex(10332) .. self.NowYB.HJO.Levelup[i3 + 1].level
            end
        end
    end
end

--关闭单个佣兵页
function EntrustControllerLayer:onCloseYBClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self.go_YBInfo:SetActive(false)
end

--加载角色spine
function EntrustControllerLayer:RefeshHeroFg(sid)
    if self.NowFg ~= nil and self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = self.NowFg
    --加载spine
    local HJO = self.MercenaryDic:getItemCfgWithId(self.NowYB.UID)
    if HJO == nil then
        return
    end
    fgName = HJO.spineid

    newSpine("battle", fgName,
        AsyncUI.action(function(spineObject)
            self.Spine = spineObject
            self.Spine.transform:SetParent(self.go_YBInfo.transform)
            self.Spine.transform.localPosition = Vector3.zero
            self.Spine.transform.localScale = Vector3(150, 150, 1)
            self.Spine.transform.localPosition = Vector3(-300, -150, 0)
            self.Spine.transform:SetSiblingIndex(1)
            -- if self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation") ~= nil then
            --     local sp = self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation")
            --     self.Spine.layer = 14
            --     sp.gameObject.layer = 14
            -- end
        end, true, false)
    )
end

--卸载spine
function EntrustControllerLayer:UnLoadHeroFg()
    self.NowFg = 0
    if self.Spine ~= nil then
        destroy(self.Spine)
    end
    self.Spine = nil
end

--升级佣兵
function EntrustControllerLayer:LvUpYB()
    if self.IsMaxLv then
        PopBox:ShowPopID(20144)
        --满级
        return
    end

    for i3, v3 in ipairs(self.NowYB.HJO.Levelup) do
        if v3.level == self.NowYB.YB.lv then
            if self.NowYB.HJO.Levelup[i3 + 1].level > GBIns.lv then
                local tex = GetUITransTex(10332) .. " " .. self.NowYB.HJO.Levelup[i3 + 1].level
                PopBox:ShowPopTex(tex)
                --战队等级不足

                --PopBox:ShowPopID(20154)
                --战队等级不足
                return
            end
        end
    end

    local JinBiCount = 0
    JinBiCount = GBIns:getItemCountById(self.NextLevelUp.Costs[1])

    if JinBiCount < self.NextLevelUp.Costs[2] then
        PopBox:ShowPopID(20073)
        --没钱不能招
        return
    end

    GBIns:lvUpMercenary(
        self.NowYB.YB.id,
        AsyncUI.action(function()
            self:RefeshTitle()
            self:ContiRefeshYB()
            self:onYBClick(self.NowYB)
        end, true, false),
        AsyncUI.action(function()
            -- logError("升级失败")
        end, true, false)
    )
end

--招募佣兵
function EntrustControllerLayer:GetYB()
    if self.IsMaxCnt then
        PopBox:ShowPopID(20145)
        --招满
        return
    end

    local JinBiCount = 0
    JinBiCount = GBIns:getItemCountById(self.NowLevelUp.Recruits[1])

    if JinBiCount < self.NowLevelUp.Recruits[2] then
        PopBox:ShowPopID(20073)
        --没钱不能招
        return
    end

    GBIns:recruitMercenary(
        self.NowYB.YB.id,
        AsyncUI.action(function()
            self:RefeshTitle()
            self:ContiRefeshYB()
            self:onYBClick(self.NowYB)
        end, true, false),
        AsyncUI.action(function()
            -- logError("招募失败")
        end, true, false)
    )
end

---------------------------------------------------------------------------------------------------------------------------------任务部分
---------------------------------------------------------------------------------------------------------------------------------任务部分
---------------------------------------------------------------------------------------------------------------------------------任务部分

--完成已经到时间的任务
function EntrustControllerLayer:GetAllFinished()
    local RWList = {}
    for itemk, itemv in ipairs(GBIns.entrustList) do
        local ts = tonumber(tostring(itemv.start_time))
        if ts ~= 0 then
            if itemv.state == 0 then
                local serverdt = tonumber(tostring(GBIns:GetServerTime()))
                local leftbathTime = itemv.duration * 60 - (serverdt - itemv.start_time)
                leftbathTime = tonumber(tostring(leftbathTime))
                if leftbathTime <= 0 then
                    table.insert(RWList, itemv.idx)
                end
            end
        end
    end
    self:GetRWList()
    -- if #RWList == 0 then
    -- else
    --     LG.GB.FinishLxrwReq(
    --         RWList,
    --         function()
    --             --logError("完成成功")
    --             self:GetRWList()
    --         end,
    --         function()
    --             logError("完成失败")
    --         end
    --     )
    -- end
end

--获取任务列表
function EntrustControllerLayer:GetRWList()
    self.ShowList_RW = {}

    local YBNum = 0

    for itemk, itemv in ipairs(GBIns.entrustList) do
        table.insert(self.ShowList_RW, itemv)
    end

    local newList = {}

    --重置远征任务红点
    GBIns.lx_quest = {}

    --self.RWIndex == 3
    for i, v in ipairs(self.ShowList_RW) do
        local ts = tonumber(tostring(v.start_time))
        if ts ~= 0 and v.state > 0 then
            v.RWIndex = 3
            table.insert(newList, v)

            --重置远征任务红点
            local task = {}
            task.state = v.state
            task.start_time = v.start_time
            task.qid = v.qid
            table.insert(GBIns.lx_quest, task)
        end
    end
    --self.RWIndex == 1
    for i, v in ipairs(self.ShowList_RW) do
        local ts = tonumber(tostring(v.start_time))
        if ts == 0 then
            v.RWIndex = 1
            table.insert(newList, v)
        end
    end
    --self.RWIndex == 2
    for i, v in ipairs(self.ShowList_RW) do
        local ts = tonumber(tostring(v.start_time))
        if ts ~= 0 and v.state == 0 then
            v.RWIndex = 2
            table.insert(newList, v)

            --重置远征任务红点
            local task = {}
            task.state = v.state
            task.start_time = v.start_time
            task.qid = v.qid
            table.insert(GBIns.lx_quest, task)
        end
    end
    self.ShowList_RW = newList
end

--刷新所有任务信息
function EntrustControllerLayer:createRws()
    self:GetAllFinished()
    -- self.SCView_RW:NewScroll(
    --     self.go_RWItem,
    --     #self.ShowList_RW,
    --     function(Tr_item, _ItemId)
    --         self:OnRefeshRW(Tr_item, _ItemId + 1)
    --     end
    -- )
    for k, v in pairs(self.ShowList_RW) do
        self:createRwList(v)
    end
end

--单个任务信息的刷新方法
function EntrustControllerLayer:createRwList(data)
    local go = newObject(self.go_RWItem)
    go:SetActive(true)
    go.transform:SetParent(self.RWList)
    go.transform.localPosition = Vector3.zero
    go.transform.localScale = Vector3.one
    local RW =
        RWItem:SetItem(
        go.transform,
        data,
        AsyncUI.action(function(_RW)
            --显示编队选择
            self:onRWClick(_RW)
        end, true, false),
        AsyncUI.action(function(_RW)
            --快速完成
            self:SkipRW(_RW)
        end, true, false),
        AsyncUI.action(function(_RW)
            --领取
            self:GetRWGift(_RW)
        end, true, false)
    )

    local rwinfo = data
    RW:SetDone(rwinfo.RWIndex)
    --RW:SetDone(self.RWIndex)

    table.insert(self.RWItems, RW)
end

--继续刷新一遍（进都不会归零）
function EntrustControllerLayer:ContiRefeshRW()
    self:GetAllFinished()
    local index = 1
    for k, v in pairs(self.RWItems) do
        if self.ShowList_RW[k] then
            v.gameObject:SetActive(true)
            v:refreshMe(self.ShowList_RW[k])
        else
            v.gameObject:SetActive(false)
        end
    end
end

--显示委托任务编队选择页面(刷新信息)
function EntrustControllerLayer:onRWClick(_RW)
    self.NowRW = _RW

    self.Recmds = {}
    for i, v in ipairs(self.NowRW.RWJO.Recmds) do
        table.insert(self.Recmds, v)
    end

    self.SelectYBHeroList = {}
    self.go_RWInfo:SetActive(true)
    self.go_RWTag:SetActive(false)

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onCloseRWClick()
        end, true, false)
    )

    self.RW_Name.text = _RW.RWJO.name
    self.RW_Lv.text = "LV-" .. _RW.RWJO.level
    self.RW_Time.text = timestampToDate(tonumber(tostring(_RW.RW.duration * 60)))

    local Gift1 = SimpleItem:SetItem(self.RW_Gift1, _RW.RWJO.Reward1[2], _RW.RWJO.Reward1[1], nil, nil)
    local Gift2 = SimpleItem:SetItem(self.RW_Gift2, _RW.RWJO.Reward2[2], _RW.RWJO.Reward2[1], nil, nil)
    self.costItem = SimpleItem:SetItem(self.RW_Cost, _RW.RWJO.Cost1[2], _RW.RWJO.Cost1[1], nil, nil)
    self.cost = _RW.RWJO.Cost1[2]

    for i, v in ipairs(self.SelectItems) do
        RWSelectItem:SetItem(v, 0, nil)
    end

    self.NowBuffIndex = 0
    self.DelLv = 0
    self.NowBuffT.text = GetUITransTex(10323)
    self.ChoseNum = self.NowRW.RWJO.Chance[1]
    self.RW_Chose.text = self.ChoseNum .. "%"
    self.RW_Cover.localScale = Vector3(self.ChoseNum / 100, 1, 1)

    self.DropUpDownTable = {}
    table.insert(self.DropUpDownTable, GetUITransTex(10323))
    self.hireBuffs = {}

    self:SetBuffDropUp()

    self:YBHeroTagSelect(1)
end

--关闭编队选择页面
function EntrustControllerLayer:onCloseRWClick()
    --删除一个返回键
    DD:DelOneBackBtn()

    self.go_RWInfo:SetActive(false)
    self.go_RWTag:SetActive(true)
    self:ContiRefeshRW()
end

--重置所有任务
function EntrustControllerLayer:RefeshAllRW()
    if GBIns.lxRefreshCount ~= #self.GameConfig.OqResets / 2 then
        if #self.ShowList_RW == 0 then
            PopBox:ShowPopID(20153)
            --没有任务不可刷刷新
            return
        end

        local canRefesh = false
        for i = 1, #self.ShowList_RW do
            local slr = self.ShowList_RW[i]

            if slr.RWIndex == 1 then
                canRefesh = true
            end
        end
        if not canRefesh then
            PopBox:ShowPopID(20197)
            --没有可以刷新的委托任务
            return
        end

        local id = 0
        local count = 0
        if GBIns.lxRefreshCount == #self.GameConfig.OqResets / 2 then
            id = self.GameConfig.OqResets[#self.GameConfig.OqResets - 1]
            count = self.GameConfig.OqResets[#self.GameConfig.OqResets]
        else
            id = self.GameConfig.OqResets[GBIns.lxRefreshCount * 2 + 1]
            count = self.GameConfig.OqResets[GBIns.lxRefreshCount * 2 + 2]
        end
        if GBIns:isItemEnough(id, count) then
            PopTalkBox:ShowContentWithIdAndItemifno(
                10030,
                count,
                self.ItemDic:getItemCfgWithId(id).name,
                AsyncUI.action(function()
                    GBIns:refreshEntrustMission(
                        AsyncUI.action(function()
                            self:RefeshTitle()
                            if self.coroutine ~= nil then
                                coroutine.stop(self.coroutine)
                                self.coroutine = nil
                            end
                            self.coroutine =
                                coroutine.start(
                                AsyncUI.action(function()
                                    if not AsyncUI.wait(0.3) then return end
                                    self:RWTagSelect(self.RWIndex)
                                end, true, false),
                                self.transform
                            )
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false)
                    )
                end, true, false)
            )
        end
    else
        PopBox:ShowPopID(20152)
        --刷新次数已达上限
        return
    end
end

--委托任务Tag页切换
function EntrustControllerLayer:RWTagSelect(index)
    for k, v in pairs(self.RWTags) do
        v:MakeSelected(false)
    end
    self.RWTags[index]:MakeSelected(true)
    self.RWIndex = index

    self.BotBtn:SetActive(false)
    self.RefeshBtn:SetActive(false)
    self.AllGetBtn:SetActive(false)

    --[[

    if index == 1 then
        self.BotBtn:SetActive(true)
        self.RefeshBtn:SetActive(true)

        local id = 0
        local count = 0
        if GBIns.lxRefreshCount == #self.GameConfig.OqResets / 2 then
            id = self.GameConfig.OqResets[#self.GameConfig.OqResets - 1]
            count = self.GameConfig.OqResets[#self.GameConfig.OqResets]
        else
            id = self.GameConfig.OqResets[GBIns.lxRefreshCount * 2 + 1]
            count = self.GameConfig.OqResets[GBIns.lxRefreshCount * 2 + 2]
        end

        SimpleItem:SetItem(self.RefeshCost, count, id, nil, nil)
    elseif index == 2 then
        --同步服务器时间
        -- LG.GB.GetServerTimeReq(
        -- function()
        --     print("同步服务器时间成功");
        -- end,
        -- function()
        --     print("同步服务器时间失败");
        -- end);
    elseif index == 3 then
        self.BotBtn:SetActive(true)
        self.AllGetBtn:SetActive(true)
    end
    ]]
    self.BotBtn:SetActive(true)
    self.RefeshBtn:SetActive(true)
    self.AllGetBtn:SetActive(true)

    local id = 0
    local count = 0
    if GBIns.lxRefreshCount == #self.GameConfig.OqResets / 2 then
        id = self.GameConfig.OqResets[#self.GameConfig.OqResets - 1]
        count = self.GameConfig.OqResets[#self.GameConfig.OqResets]
    else
        id = self.GameConfig.OqResets[GBIns.lxRefreshCount * 2 + 1]
        count = self.GameConfig.OqResets[GBIns.lxRefreshCount * 2 + 2]
    end

    SimpleItem:SetItem(self.RefeshCost, count, id, nil, nil)

    -- self:RefeshRW()
    self:ContiRefeshRW()
end

--任务详情出战
function EntrustControllerLayer:YBHeroTagSelect(index)
    for k, v in pairs(self.YBHeroTags) do
        v:MakeSelected(false)
    end
    self.YBHeroTags[index]:MakeSelected(true)

    self:RefeshChoseYBHero(index)
end

--获取出战角色或者佣兵
function EntrustControllerLayer:GetChoseYBHero(index)
    self.ChoseList = {}
    local herolist = GBIns:getHeroList()
    if index == 1 then
        --推荐的职业或角色提前
        for i, v in ipairs(herolist) do
            table.insert(self.ChoseList, v)
        end

        --按等级排序
        table.sort(
            self.ChoseList,
            AsyncUI.action(function(a, b)
                local aSelected = self:inSelected(a.hid)
                local bSelected = self:inSelected(b.hid)

                if aSelected == bSelected then
                    local ajo = self.UnitDic:getCfgWithId(a.hid)
                    local bjo = self.UnitDic:getCfgWithId(b.hid)
                    local aProb = self:calcuteProb(a)
                    local bProb = self:calcuteProb(b)

                    if a.entrust == b.entrust then
                        return aProb > bProb
                    else
                        return a.entrust < b.entrust
                    end
                else
                    return aSelected > bSelected
                end
            end, true, false)
        )
    elseif index == 2 then
        for itemk, itemv in ipairs(GBIns.hires) do
            if itemv.count > 0 then
                table.insert(self.ChoseList, itemv)
            end
        end

        --按ID排序
        table.sort(
            self.ChoseList,
            AsyncUI.action(function(a, b)
                local aSelected = self:inSelected(a.mid)
                local bSelected = self:inSelected(b.mid)

                if aSelected == bSelected then
                    local ajo = self.MercenaryDic:getItemCfgWithId(a.mid)
                    local bjo = self.MercenaryDic:getItemCfgWithId(b.mid)
                    local aProb = self:calcuteProb(a)
                    local bProb = self:calcuteProb(b)
                    local canUseA = (a.canuse == 0 and {0} or {1})[1]
                    local canUseB = (b.canuse == 0 and {0} or {1})[1]

                    if canUseA == canUseB then
                        return aProb > bProb
                    else
                        return canUseA > canUseB
                    end
                else
                    return aSelected > bSelected
                end
            end, true, false)
        )
    end
end

function EntrustControllerLayer:inSelected(hid)
    for k, v in pairs(self.SelectYBHeroList) do
        if v == hid then
            return 1
        end
    end
    return 0
end

--刷新出战角色或者佣兵
function EntrustControllerLayer:RefeshChoseYBHero(index)
    self.YBIndex = index
    self:refreshYBHeroList()
end

function EntrustControllerLayer:refreshYBHeroList()
    self:GetChoseYBHero(self.YBIndex)
    self.SCView_Chose:ContinueScroll(#self.ChoseList)
end

--单个出战角色或者佣兵的刷新方法
function EntrustControllerLayer:OnRefeshYBHero(_transform, ID)
    local index = self.YBIndex
    local YB = nil
    for k, v in pairs(self.Choses) do
        if v.transform == _transform then
            YB = v
        end
    end
    if YB == nil then
        YB =
            YBItem:New(
            _transform,
            AsyncUI.action(function(_YB)
                self:SelectYBHero(_YB)
            end, true, false)
        )
        table.insert(self.Choses, YB)
    end

    if index == 1 then
        YB:refreshMeHero(self.ChoseList[ID], self.NowRW.RWJO)
        if YB.Hero.entrust ~= 0 then
            YB:SetGet(true, 2)
        end
    else
        YB:refreshMeYB(self.ChoseList[ID], self.NowRW.RWJO)
        local CntCount = YB.YB.canuse
        for _k, _v in pairs(self.SelectYBHeroList) do
            if _v == YB.UID then
                CntCount = CntCount - 1
            end
        end
        YB:SetCnt(CntCount)
    end

    local isin = false
    for i, v in pairs(self.SelectYBHeroList) do
        if v == YB.UID then
            isin = true
            break
        end
    end
    YB:MakeSelected(isin)
    -- if not (isin) then
    YB:SetChose(self:calcuteProb(self.ChoseList[ID]))
    -- end

    for i, v in ipairs(self.SelectYBHeroList) do
        if YB.UID == v then
            YB:MakeSelected(true)
        end
    end
end

function EntrustControllerLayer:calcuteBuffEffect(hid)
    local ReqJob = self.BuffID - 4 + 200

    for k, v in pairs(self.SelectYBHeroList) do
        local HJO = nil
        local hJob = 0
        if v < 30000 then
            HJO = self.UnitDic:getCfgWithId(v)
            hJob = HJO.job
        else
            HJO = self.MercenaryDic:getItemCfgWithId(v)
            hJob = HJO.class
        end
        if v ~= hid and ReqJob == hJob then
            return 0
        end
    end

    local hJob = 0

    if hid < 30000 then
        HJO = self.UnitDic:getCfgWithId(hid)
        hJob = HJO.job
    else
        HJO = self.MercenaryDic:getItemCfgWithId(hid)
        hJob = HJO.class
    end

    if (self.BuffID or 0) > 4 then
        if ReqJob == hJob then
            return self.BuffLv or 0
        end
    end

    return 0
end

function EntrustControllerLayer:calcuteProbByTeam(data, preTeam, args)
    local nowTeamProb = self:calcTeamProb(preTeam, args)
    local calcTeam = CloneTable(preTeam)

    local uid = nil
    local checkIsLeave = true
    if data.hid ~= nil then
        uid = data.hid
    else
        uid = data.mid
        local CntCount = data.canuse
        for _k, _v in pairs(preTeam) do
            if _v == uid then
                CntCount = CntCount - 1
            end
        end
        if CntCount > 0 then
            checkIsLeave = false
        end
    end
    if checkIsLeave and self:inSelected(uid) == 1 then
        local index = table.indexOf(calcTeam, uid)
        table.remove(calcTeam, index)
    else
        table.insert(calcTeam, uid)
    end
    local virtualTeamProb = self:calcTeamProb(calcTeam, args)

    return virtualTeamProb - nowTeamProb
end

function EntrustControllerLayer:calcuteProb(data)
    return self:calcuteProbByTeam(
        data,
        self.SelectYBHeroList,
        {
            reqLv = self.NowRW.RWJO.level - self.DelLv or 0,
            buffID = self.BuffID,
            buffLv = self.BuffLv
        }
    )

    -- local probNum = 0
    -- local _Chance = self.NowRW.RWJO.Chance
    -- local _level = self.NowRW.RWJO.level - self.DelLv or 0

    -- local HJO = nil
    -- local jobId = nil
    -- local uid = nil
    -- local checkIsLeave = true
    -- if self.YBIndex == 1 then
    --     HJO = self.UnitDic:getCfgWithId(data.hid)
    --     jobId = HJO.job
    --     uid = data.hid
    -- else
    --     HJO = self.MercenaryDic:getItemCfgWithId(data.mid)
    --     jobId = HJO.class
    --     uid = data.mid
    --     local CntCount = data.canuse
    --     for _k, _v in pairs(self.SelectYBHeroList) do
    --         if _v == uid then
    --             CntCount = CntCount - 1
    --         end
    --     end
    --     if CntCount > 0 then
    --         checkIsLeave = false
    --     else
    --         print("do breakpoint")
    --     end
    -- end

    -- local lv = data.lv
    -- --当前所需的职业
    -- local jobReqs = self.Recmds
    -- if checkIsLeave and self:inSelected(uid) == 1 then
    --     --全部需要的职业
    --     jobReqs = self.NowRW.RWJO.Recmds
    --     for k, v in pairs(self.SelectYBHeroList) do
    --     end
    -- else
    --     for i, v in pairs(jobReqs) do
    --         if v < 10000 then
    --             if v == jobId then
    --                 probNum = probNum + _Chance[2] / 3
    --                 break
    --             end
    --         else
    --             if v == uid then
    --                 probNum = probNum + _Chance[2] / 3
    --                 break
    --             end
    --         end
    --     end
    -- end

    -- if lv > _level then
    --     lv = _level
    -- end

    -- probNum = probNum + (_Chance[3] / 3) * (lv / _level)
    -- if (self.BuffID or 0) > 4 then
    --     probNum = probNum + self:calcuteBuffEffect(data)
    -- end

    -- if probNum > 100 then
    --     probNum = 100
    -- end

    -- if checkIsLeave and self:inSelected(uid) == 1 then
    --     probNum = probNum * -1
    -- end

    -- return probNum
end

--选择角色或佣兵出战
function EntrustControllerLayer:SelectYBHero(_Item)
    for i, v in ipairs(self.SelectYBHeroList) do
        if _Item.UID > 30000 then
            if _Item.YB.canuse == 0 then
                PopBox:ShowPopID(20151)
                --出战已达上限
                return
            end

            local CntCount = _Item.YB.canuse
            for k, v in pairs(self.SelectYBHeroList) do
                if v == _Item.UID then
                    CntCount = CntCount - 1
                end
            end
            if CntCount == 0 then
                PopBox:ShowPopID(20151)
                --出战已达上限
                return
            end
        else
            if _Item.UID == v then
                _Item:MakeSelected(false)
                table.remove(self.SelectYBHeroList, i)

                if _Item.UID > 30000 then
                    local CntCount = _Item.YB.canuse
                    for k, v in pairs(self.SelectYBHeroList) do
                        if v == _Item.UID then
                            CntCount = CntCount - 1
                        end
                    end
                    _Item:SetCnt(CntCount)
                end

                --刷新出战的佣兵角色以及其他信息
                self:onYBHeroSwitch()
                return
            end
        end
    end

    if #self.SelectYBHeroList == 3 then
        PopBox:ShowPopID(20146)
        --出战上限已满
        return
    end

    if _Item.go_Get.activeSelf then
        PopBox:ShowPopID(20150)
        --该角色已有进行中委托
        return
    end

    if _Item.UID > 30000 then
        local CntCount = _Item.YB.canuse
        for k, v in pairs(self.SelectYBHeroList) do
            if v == _Item.UID then
                CntCount = CntCount - 1
            end
        end
        if CntCount == 0 then
            PopBox:ShowPopID(20151)
            --出战已达上限
            return
        end
    end

    _Item:MakeSelected(true)
    table.insert(self.SelectYBHeroList, _Item.UID)

    if _Item.UID > 30000 then
        local CntCount = _Item.YB.canuse
        for k, v in pairs(self.SelectYBHeroList) do
            if v == _Item.UID then
                CntCount = CntCount - 1
            end
        end
        _Item:SetCnt(CntCount)
    end

    --刷新出战的佣兵角色以及其他信息
    self:onYBHeroSwitch()
end

function EntrustControllerLayer:onYBHeroSwitch()
    self:RefeshSelectYBHero()
    self:SetBuffDropUp()
    self:SetBuffEffect()
end

--刷新出战信息
function EntrustControllerLayer:RefeshSelectYBHero()
    self.DropUpDownTable = {}
    table.insert(self.DropUpDownTable, GetUITransTex(10323))
    self.hireBuffs = {}

    for i, v in ipairs(self.SelectItems) do
        RWSelectItem:SetItem(v, 0, nil)
    end

    for k, v in pairs(self.SelectYBHeroList) do
        RWSelectItem:SetItem(
            self.SelectItems[k],
            v,
            AsyncUI.action(function(_IT)
                _IT:SetItem(self.SelectItems[k], 0, nil)
                table.remove(self.SelectYBHeroList, k)
                for i2, v2 in pairs(self.Choses) do
                    if v2.gameObject.activeSelf then
                        if v2.UID == _IT.UID then
                            if v2.UID < 30000 then
                                v2:MakeSelected(false)
                            else
                                local nohave = true
                                for k4, v4 in pairs(self.SelectYBHeroList) do
                                    if v4 == v2.UID then
                                        nohave = false
                                    end
                                end

                                if nohave then
                                    v2:MakeSelected(false)
                                end
                            end
                            if v2.UID > 30000 then
                                local CntCount = v2.YB.canuse
                                for k3, v3 in pairs(self.SelectYBHeroList) do
                                    if v3 == v2.UID then
                                        CntCount = CntCount - 1
                                    end
                                end
                                v2:SetCnt(CntCount)
                            end
                            break
                        end
                    end
                end

                self:onYBHeroSwitch()
            end, true, false),
            self.NowRW.RWJO
        )
        for k2, v2 in pairs(self.Choses) do
            if v2.gameObject.activeSelf then
                if v2.UID == v then
                    v2:MakeSelected(true)
                end
            end
        end
    end

    -----设置BUFF
    self.Recmds = {}
    for i, v in ipairs(self.NowRW.RWJO.Recmds) do
        table.insert(self.Recmds, v)
    end
    for i, v in pairs(self.SelectYBHeroList) do
        for i2, v2 in pairs(self.Recmds) do
            if v < 30000 then
                local HJO = self.UnitDic:getCfgWithId(v)
                if v2 == HJO.job or v2 == HJO.id or v2 == HJO.element then
                    table.remove(self.Recmds, i2)
                end
            else
                local HJO = self.MercenaryDic:getItemCfgWithId(v)
                if v2 == HJO.class or v2 == HJO.id or v2 == HJO.element then
                    table.remove(self.Recmds, i2)
                end
            end
        end
    end

    local JobNumChose = 0
    local SelectLvNum = 0
    local reqLv = self.NowRW.RWJO.level - self.DelLv
    local Recmd = {}
    for i, v in ipairs(self.NowRW.RWJO.Recmds) do
        table.insert(Recmd, v)
    end

    for i, v in pairs(self.SelectYBHeroList) do
        for i2, v2 in pairs(Recmd) do
            local HJO = nil
            if v < 30000 then
                HJO = self.UnitDic:getCfgWithId(v)
                if v2 == HJO.job or v2 == HJO.id or v2 == HJO.element then
                    JobNumChose = JobNumChose + 1
                    table.remove(Recmd, i2)
                end
            else
                HJO = self.MercenaryDic:getItemCfgWithId(v)
                if v2 == HJO.class or v2 == HJO.id or v2 == HJO.element then
                    JobNumChose = JobNumChose + 1
                    table.remove(Recmd, i2)
                end
            end
        end
        if v > 30000 then
            local HJO = self.MercenaryDic:getItemCfgWithId(v)

            for itemk, itemv in ipairs(GBIns.hires) do
                if itemv.mid == v then
                    local addLv = itemv.lv
                    if itemv.lv > reqLv then
                        addLv = reqLv
                    end
                    SelectLvNum = SelectLvNum + addLv
                    for i3, v3 in ipairs(HJO.Levelup) do
                        if v3.level == itemv.lv then
                            table.insert(self.DropUpDownTable, v3.spfun_desc)
                            table.insert(self.hireBuffs, v)
                        end
                    end
                end
            end

            self:SetBuffDropUp()
        else
            for i, hero in ipairs(GBIns:getHeroList()) do
                if hero.hid == v then
                    local addLv = hero.lv
                    if hero.lv > reqLv then
                        addLv = reqLv
                    end
                    SelectLvNum = SelectLvNum + addLv
                    table.insert(self.DropUpDownTable, "null")
                    table.insert(self.hireBuffs, 0)
                end
            end
        end
    end

    -----设置成功率
    self.ChoseNum = self.NowRW.RWJO.Chance[1]
    self.ChoseNum = self.ChoseNum + self.NowRW.RWJO.Chance[2] * (JobNumChose / 3)
    self.ChoseNum = self.ChoseNum + self.NowRW.RWJO.Chance[3] * (SelectLvNum / (reqLv * 3))
    if self.ChoseNum > 100 then
        self.ChoseNum = 100
    end

    for i, v in ipairs(self.Choses) do
        local isin = false
        if v.gameObject.activeSelf == true then
            local data = nil
            if v.UID > 30000 then
                data = v.YB
            else
                data = v.Hero
            end
            v:SetChose(self:calcuteProb(data))
        -- end
        end
    end
end

--设置BUFF
function EntrustControllerLayer:SetBuffDropUp()
    --设置BUFF
    self.NowBuff = 0
    for i = 1, self.tr_DropUpItem.childCount - 1 do
        destroy(self.tr_DropUpItem:GetChild(i).gameObject)
    end
    UIDropDownLayer:Init(
        self.DropUpDownTable,
        self.BuffDropDown,
        AsyncUI.action(function(index)
            if index == 1 then
                self.NowBuffIndex = 0
            else
                self.NowBuffIndex = self.hireBuffs[index - 1]
            end
            self:ShowBuffs()
            self.NowBuffT.text = self.DropUpDownTable[index]
        end, true, false)
    )

    local buffCount = 0
    for k, v in ipairs(self.hireBuffs) do
        if v ~= 0 then
            buffCount = buffCount + 1
            self.RedPoint:SetActive(true)
            break
        end
    end
    if buffCount == 0 then
        self.RedPoint:SetActive(false)
    end

    local haveBuff = false
    for k, v in pairs(self.hireBuffs) do
        if v ~= 0 and v == self.NowBuffIndex then
            haveBuff = true
            break
        end
    end
    if not (haveBuff) then
        self.NowBuffIndex = 0
        self.NowBuffT.text = GetUITransTex(10323)
    end
end

--显示BUFF
function EntrustControllerLayer:ShowBuffs()
    if not (self.ShowBuff) then
        self.ShowBuff = true
        self.BuffDropDown.gameObject:SetActive(true)
    else
        self.ShowBuff = false
        self.BuffDropDown.gameObject:SetActive(false)
    end

    self:SetBuffEffect()
end

--设置BUFF效果
function EntrustControllerLayer:SetBuffEffect()
    self.DelLv = 0
    self.NowBuff = 0
    self.BuffID = 0
    self.BuffLv = 0
    for k, v in pairs(self.hireBuffs) do
        if v == self.NowBuffIndex then
            if self.SelectYBHeroList[k] < 30000 then
                self.NowBuff = 0
            else
                self.NowBuff = k
            end
            break
        end
    end

    --状态初始化
    for i, v in pairs(self.Choses) do
        if v.gameObject.activeSelf then
            local data = nil
            if v.UID > 30000 then
                data = v.YB
            else
                data = v.Hero
            end
            v:SetChose(self:calcuteProb(data))
        -- end
        end
    end
    local Gift1 = SimpleItem:SetItem(self.RW_Gift1, self.NowRW.RWJO.Reward1[2], self.NowRW.RWJO.Reward1[1], nil, nil)
    local Gift2 = SimpleItem:SetItem(self.RW_Gift2, self.NowRW.RWJO.Reward2[2], self.NowRW.RWJO.Reward2[1], nil, nil)
    self.costItem = SimpleItem:SetItem(self.RW_Cost, self.NowRW.RWJO.Cost1[2], self.NowRW.RWJO.Cost1[1], nil, nil)
    self.cost = self.NowRW.RWJO.Cost1[2]
    self.RW_Chose.text = string.format("%.1f", self.ChoseNum .. "") .. "%"
    self.RW_Cover:DOScale(Vector3(self.ChoseNum / 100, 1, 1), 0.2)
    self.RW_Time.text = timestampToDate(tonumber(tostring(self.NowRW.RW.duration * 60)))

    if self.NowBuff == 0 then
        self:refreshYBHeroList()
        return
    end

    local Uid = self.SelectYBHeroList[self.NowBuff]
    local HJO = self.MercenaryDic:getItemCfgWithId(Uid)
    local BufID = 0
    local BufLV = 0

    for itemk, itemv in ipairs(GBIns.hires) do
        if itemv.mid == Uid then
            for i3, v3 in ipairs(HJO.Levelup) do
                if v3.level == itemv.lv then
                    BufID = v3.spfun_type
                    BufLV = v3.spfun_value
                end
            end
        end
    end

    self.BuffID = BufID
    self.BuffLv = BufLV

    if BufID == 0 then
        return
    end

    if BufID == 1 then
        self.RW_Time.text = timestampToDate(tonumber(tostring(self.NowRW.RW.duration * 60 * ((100 - BufLV) / 100))))
    elseif BufID == 2 then
        self.cost = math.floor(self.NowRW.RWJO.Cost1[2] * (1 - BufLV * 0.01))
        self.costItem = SimpleItem:SetItem(self.RW_Cost, self.cost, self.NowRW.RWJO.Cost1[1], nil, nil)
    elseif BufID == 3 then
        local add = (1 + BufLV * 0.01)
        local Gift1 = SimpleItem:SetItem(self.RW_Gift1, math.floor(self.NowRW.RWJO.Reward1[2] * add), self.NowRW.RWJO.Reward1[1], nil, nil)
        local Gift2 = SimpleItem:SetItem(self.RW_Gift2, math.floor(self.NowRW.RWJO.Reward2[2] * add), self.NowRW.RWJO.Reward2[1], nil, nil)
    elseif BufID == 4 then
        self.DelLv = BufLV
    else
        local Job = BufID - 4 + 200
        for k, v in pairs(self.SelectYBHeroList) do
            local HJO = nil
            local hJob = 0
            if v < 30000 then
                HJO = self.UnitDic:getCfgWithId(v)
                hJob = HJO.job
            else
                HJO = self.MercenaryDic:getItemCfgWithId(v)
                hJob = HJO.class
            end
            if Job == hJob then
                local ChoseNum = self.ChoseNum + BufLV
                if ChoseNum > 100 then
                    ChoseNum = 100
                end
                self.RW_Chose.text = string.format("%.1f", ChoseNum .. "") .. "%"
                self.RW_Cover:DOScale(Vector3(ChoseNum / 100, 1, 1), 0.2)
                break
            end
        end
    end

    if self.BuffID > 4 then
        self:refreshYBHeroList()
    end
end

function EntrustControllerLayer:calcTeamProb(team, args)
    local JobNumChose = 0
    local SelectLvNum = 0
    local reqLv = self.NowRW.RWJO.level
    local buffID = 0
    local buffLv = 0
    if args then
        reqLv = args.reqLv
        buffID = args.buffID
        buffLv = args.buffLv
    end
    local Recmd = CloneTable(self.NowRW.RWJO.Recmds)

    for i, v in pairs(team) do
        for i2, v2 in pairs(Recmd) do
            local HJO = nil
            if v < 30000 then
                HJO = self.UnitDic:getCfgWithId(v)
                if v2 == HJO.job or v2 == HJO.id or v2 == HJO.element then
                    JobNumChose = JobNumChose + 1
                    table.remove(Recmd, i2)
                end
            else
                HJO = self.MercenaryDic:getItemCfgWithId(v)
                if v2 == HJO.class or v2 == HJO.id or v2 == HJO.element then
                    JobNumChose = JobNumChose + 1
                    table.remove(Recmd, i2)
                end
            end
        end
        if v > 30000 then
            local HJO = self.MercenaryDic:getItemCfgWithId(v)
            for itemk, itemv in ipairs(GBIns.hires) do
                if itemv.mid == v then
                    local addLv = itemv.lv
                    if itemv.lv > reqLv then
                        addLv = reqLv
                    end
                    SelectLvNum = SelectLvNum + addLv
                end
            end
        else
            for i, hero in ipairs(GBIns:getHeroList()) do
                if hero.hid == v then
                    local addLv = hero.lv
                    if hero.lv > reqLv then
                        addLv = reqLv
                    end
                    SelectLvNum = SelectLvNum + addLv
                end
            end
        end
    end

    local probNum = self.NowRW.RWJO.Chance[1]
    probNum = probNum + self.NowRW.RWJO.Chance[2] * (JobNumChose / 3)
    probNum = probNum + self.NowRW.RWJO.Chance[3] * (SelectLvNum / (reqLv * 3))
    if buffID or 0 > 4 then
        local Job = buffID - 4 + 200
        for k, v in pairs(team) do
            local HJO = nil
            local hJob = 0
            if v < 30000 then
                HJO = self.UnitDic:getCfgWithId(v)
                hJob = HJO.job
            else
                HJO = self.MercenaryDic:getItemCfgWithId(v)
                hJob = HJO.class
            end
            if Job == hJob then
                probNum = probNum + buffLv or 0
                break
            end
        end
    end

    return probNum
end

--自动选择出战角色或者佣兵
function EntrustControllerLayer:AutoTeam()
    for i, v in ipairs(self.SelectYBHeroList) do
        for k2, v2 in pairs(self.Choses) do
            if v2.UID == v then
                v2:MakeSelected(false)
                break
            end
        end
    end

    self.SelectYBHeroList = {}

    local heroList = {}
    for k, v in pairs(GBIns:getHeroList()) do
        if v.entrust == 0 then
            table.insert(heroList, v)
        end
    end

    if #heroList == 0 then
        PopBox:ShowPopID(20147)
        return
    end

    local hireList = {}
    for k, v in pairs(GBIns.hires) do
        if v.canuse > 0 then
            table.insert(hireList, v)
        end
    end

    if #heroList + #hireList < 3 then
        PopBox:ShowPopID(20156)
        return
    end

    local sortFunc = AsyncUI.action(function(a, b)
        local probA = self:calcuteProbByTeam(a, self.SelectYBHeroList)
        local probB = self:calcuteProbByTeam(b, self.SelectYBHeroList)

        if probA == probB then
            local uidA = a.hid or a.mid
            local uidB = b.hid or b.mid
            return uidA > uidB
        else
            return probA < probB
        end
    end, true, false)

    table.sort(heroList, sortFunc)

    local hero = table.remove(heroList)
    table.insert(self.SelectYBHeroList, hero.hid)

    local mergeList = mergeTables(heroList, hireList)
    for i = 1, 2 do
        table.sort(mergeList, sortFunc)
        local select = table.remove(mergeList)
        table.insert(self.SelectYBHeroList, select.hid or select.mid)
    end

    --刷新出战的佣兵角色以及其他信息
    self:onYBHeroSwitch()
end

--确认派遣
function EntrustControllerLayer:GoLiXian()
    local BianDangCount = 0
    BianDangCount = GBIns:getItemCountById(301)

    if #self.SelectYBHeroList < 3 then
        PopBox:ShowPopID(20147)
        --出战上限不足无法开始
        return
    end
    if BianDangCount < self.cost then
        PopBox:ShowPopID(20149)
        --便当不足无法出战
        return
    end

    local NotHaveH = true
    for k, v in pairs(self.SelectYBHeroList) do
        if v < 30000 then
            NotHaveH = false
        end
    end
    if NotHaveH then
        --出战上限不足无法开始
        PopBox:ShowPopID(20148)
        return
    end

    GBIns:startEntrustMission(
        {
            id = self.NowRW.RW.id,
            hero1 = self.SelectYBHeroList[1],
            hero2 = self.SelectYBHeroList[2],
            hero3 = self.SelectYBHeroList[3],
            buff = self.NowBuff
        },
        AsyncUI.action(function()
            self:RefeshTitle()
            self:onCloseRWClick()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

--领取任务奖励
function EntrustControllerLayer:GetRWGift(_RW)
    local RWList = {}
    local element = {}
    element.id = _RW.RW.id
    table.insert(RWList, element)

    GBIns:getEntrustReward(
        RWList,
        AsyncUI.action(function(rewards)
            PopRewardBox:ShowPopItems({rewards = rewards})
            self:RefeshTitle()
            self:ContiRefeshRW()
        end, true, false),
        AsyncUI.action(function()
            logError("领取任务失败")
        end, true, false)
    )
end

--快速完成任务
function EntrustControllerLayer:SkipRW(_RW)
    if _RW.AutoTimeDone then
        local costElement = {}
        costElement.id = _RW.RW.id
        costElement.cost = 0
        table.insert(self.autoFinishDic, costElement)

        if #self.autoFinishDic ~= 0 then
            _RW.canUpdate = false
            GBIns:finishEntrustMission(
                self.autoFinishDic,
                AsyncUI.action(function()
                    _RW.canUpdate = true
                    self:RefeshTitle()
                    self:ContiRefeshRW()
                end, true, false),
                AsyncUI.action(function()
                    _RW.canUpdate = true
                    self:RefeshTitle()
                    self:ContiRefeshRW()
                end, true, false)
            )
            self.autoFinishDic = {}
        end

        return
    end

    if GBIns:isItemEnough(2, _RW.finishPriceNumNow) then
        PopTalkBox:ShowContentWithIdAndItemifno(
            10031,
            _RW.finishPriceNumNow,
            self.ItemDic:getItemCfgWithId(_RW.RWJO.Cost2[1]).name,
            AsyncUI.action(function()
                local RWList = {}
                local costElement = {}
                costElement.id = _RW.RW.id
                costElement.cost = _RW.finishPriceNumNow
                table.insert(RWList, costElement)
                GBIns:finishEntrustMission(
                    RWList,
                    AsyncUI.action(function()
                        -- logError("快速完成成功")
                        self:RefeshTitle()
                        self:ContiRefeshRW()
                    end, true, false),
                    AsyncUI.action(function()
                        -- logError("快速完成失败")
                    end, true, false)
                )
            end, true, false)
        )
    end
end

--一键领取
function EntrustControllerLayer:AllGet()
    local GetList = {}

    for itemk, itemv in ipairs(GBIns.entrustList) do
        local ts = tonumber(tostring(itemv.start_time))
        if ts ~= 0 and itemv.state > 0 then
            local element = {}
            element.id = itemv.id
            table.insert(GetList, element)
        end
    end

    if #GetList == 0 then
        PopBox:ShowPopID(20155)
        --没有可领取任务
        return
    else
        GBIns:getEntrustReward(
            GetList,
            AsyncUI.action(function(rewards)
                -- logError("领取任务成功")
                PopRewardBox:ShowPopItems({rewards = rewards})
                self:RefeshTitle()
                self:ContiRefeshRW()
            end, true, false),
            AsyncUI.action(function()
                logError("领取任务失败")
            end, true, false)
        )
    end
end

AsyncUI.install(EntrustControllerLayer, "ControllerLayer.EntrustControllerLayer", 4, true)
return EntrustControllerLayer

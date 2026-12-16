local AsyncUI = require("Utils.AsyncUI")
local UpgradeControllerLayer = {
    ScreenType = 0,
    heroItems = {},
    dressItems = {}
}

UpgradeControllerLayer.__index = UpgradeControllerLayer

local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"

local AddressableResManager = require("Utils.AddressableResManager")
local NetMgr = require("Utils.NetMgr")
local CharControllerLayerNew = require "ControllerLayer.CharControllerLayerNew"
local DressControllerLayer = require "ControllerLayer.DressControllerLayer"
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
local ResetControllerLayer = import("ControllerLayer.ResetControllerLayer")

local HeroItem = import(".Upgrade.UpHeroItem")
local DressItem = import(".Upgrade.UpDressItem")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local FenJieItem = import(".Upgrade.FenJieItem")
local SortScreen = import(".TwoStageBox.SortScreen")
local GBLua = import("Entity.GBLua")

function UpgradeControllerLayer:New(parentTransform, onfinished, onAllfinish, isToDress, onloadcomplete)
    local self = {}
    setmetatable(self, UpgradeControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.isToDress = isToDress
    self._uiClass = UpgradeControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.UpgradeControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, isToDress), onloadcomplete)
end

function UpgradeControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Upgrade/UpgradeController",
        "UI/Upgrade/UpgradeDressItem",
        "UI/Upgrade/UpgradeHeroItem"
    }, oncomplete)
end

function UpgradeControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, isToDress)
    local parentTransform = self.parentTransform
    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()

    local _go = newObject(self.resources:getPrefab("UI/Upgrade/UpgradeController"))
    self.gameObject = _go
    self.transform = _go.transform
    self.resources:bind(_go)
    -- copyBlackBorder(self.transform)
    _go.transform:SetParent(parentTransform)
    _go.transform.localPosition = Vector3.zero
    _go.transform.localScale = Vector3.one
    _go.transform.localPosition = Vector3.one

    local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    --标题栏货币
    -- local Items ={4,1,2}
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self.Cur:RefeshTitle()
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
    local HeroTag = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "HeroTag").gameObject)
    local DressTag = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "DressTag").gameObject)
    local ResetTag = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "ResetTag").gameObject)
    HeroTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    DressTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    ResetTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    self.MenuTags = {}
    table.insert(self.MenuTags, HeroTag)
    table.insert(self.MenuTags, DressTag)

    ResetTag.gameObject:SetActive(true)
    table.insert(self.MenuTags, ResetTag)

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

    --分解纪念 GBLua:isRunningDressLvup
    self.ShowfenjieBtn = Util.FindChild(self.gameObject.transform, "fenjieBtn").gameObject
    self.ShowfenjieBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFenjieCkick()
        end, true, false)
    )
    self.tex_fenjie = Util.FindChild(self.ShowfenjieBtn.transform, "title"):GetComponent("Text")
    self.go_fenjie = Util.FindChild(self.gameObject.transform, "fenjie").gameObject
    self.go_fenjie:SetActive(false)
    self.go_FJitem = Util.FindChild(self.go_fenjie.transform, "FenjieItem").gameObject
    self.fenjieNum = Util.FindChild(self.go_fenjie.transform, "num"):GetComponent("Text")
    local FJallBtn = Util.FindChild(self.gameObject.transform, "FJallBtn").gameObject
    FJallBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:SetAllFenjie()
        end, true, false)
    )

    local fenjieGetBtn =
        self.transform:Find("fenjie/getBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnGetFenjieCkick()
        end, true, false)
    )

    --角色
    self.heroItems = {}
    self.ShowListHero = {}
    self.tr_heroRoot = Util.FindChild(self.gameObject.transform, "Hero")
    self.SCViewHero = self.tr_heroRoot:GetComponent("SuperScrollViewController")
    self.hero_item = newObject(self.resources:getPrefab("UI/Upgrade/UpgradeHeroItem"))
    self.SCViewHero:NewScroll(
        self.hero_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshHero(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.hero_item.transform:SetParent(self.tr_heroRoot.transform)
    self.hero_item:SetActive(false)

    --纪年
    self.dressItems = {}
    self.ShowListDress = {}
    self.tr_dressRoot = Util.FindChild(self.gameObject.transform, "Dress")
    self.SCViewDress = self.tr_dressRoot:GetComponent("SuperScrollViewController")
    self.dress_item = newObject(self.resources:getPrefab("UI/Upgrade/UpgradeDressItem"))
    self.SCViewDress:NewScroll(
        self.dress_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshDress(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.dress_item.transform:SetParent(self.tr_dressRoot.transform)
    self.dress_item:SetActive(false)

    --筛选
    local ShowScreenBtn =
        Util.FindChild(self.gameObject.transform, "SortBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowScreen()
        end, true, false)
    )

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    self:Show(true, true)

    if self.isToDress then
        self:MakeSelect(2)
    end
    if self.pendingTag ~= nil then
        local pendingTag = self.pendingTag
        self.pendingTag = nil
        self:MakeSelect(pendingTag)
    end

    GBIns:getIsGetShiliReward(
        AsyncUI.action(function(obj)
        end, true, false),
        NOP
    )

    self:registerBackButton()
end





--显示系统规则
function UpgradeControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg({25, 26}, nil)
end

function UpgradeControllerLayer:onDestroy()
    if self.resources then
        self.resources:release()
    end
end

function UpgradeControllerLayer:registerBackButton()
    DD:AddBackBtn(AsyncUI.action(function()
        self:onBackBtnClick()
    end, true, false))
end

function UpgradeControllerLayer:Show(bool, deferBackButton)
    self.gameObject:SetActive(bool)
    if bool then
        self:MakeSelect(1)
    end

    if deferBackButton then
        return
    end
    if bool then
        self:registerBackButton()
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--Tag页切换
function UpgradeControllerLayer:MakeSelect(index)
    if self.isPreloading then
        self.pendingTag = index
        return
    end
    self.ScreenType = (index - 1) % 2
    self.tag = index

    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self.Cur:RefeshTitle()
    self:ResetFenjieSelect()
    self.isShowFenjie = false
    self.go_fenjie:SetActive(false)
    self.tex_fenjie.text = GetUITransTex(10037)

    if index == 1 or index == 3 then
        self:RefeshHero()
        self.ShowfenjieBtn.gameObject:SetActive(false)
    elseif index == 2 then
        self:RefeshDress()
        self.ShowfenjieBtn.gameObject:SetActive(true)
    end
end

function UpgradeControllerLayer:onBackBtnClick()
    if self.isPreloading then
        self.resources:release()
        self:onfinished()
        return
    end
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function UpgradeControllerLayer:onBackHomeBtnClick()
    if self.isPreloading then
        DD:EmptyBackBtn()
        self.resources:release()
        self.onAllfinish()
        return
    end
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self.onAllfinish()
end

---------------------------------------------------------------------------角色部分
---------------------------------------------------------------------------角色部分
---------------------------------------------------------------------------角色部分

--刷新角色
function UpgradeControllerLayer:RefeshHero()
    self.tr_heroRoot.gameObject:SetActive(true)
    self.tr_dressRoot.gameObject:SetActive(false)

    self:GetHeroList()
    self:SortHero()

    self:refreshHeroScroll()
end

function UpgradeControllerLayer:refreshHeroScroll()
    self.SCViewHero:ContinueScroll(#self.ShowListHero)
end

--刷新单个角色
function UpgradeControllerLayer:OnRefeshHero(_transform, ID)
    local hi = nil
    for k, v in pairs(self.heroItems) do
        if v.transform == _transform then
            v:refreshMe(self.ShowListHero[ID])
            v:MakeLineSelect(false)
            return
        end
    end

    hi =
        HeroItem:SetItem(
        _transform,
        self.ShowListHero[ID],
        AsyncUI.action(function(_hi)
            self:OnHeroClick(_hi)
        end, true, false)
    )
    hi:MakeLineSelect(false)
    table.insert(self.heroItems, hi)
end

--从表里拿角色
function UpgradeControllerLayer:GetHeroList()
    self.ShowListHero = {}
    -- table.Clear(self.heroItems)

    local HeroList = nil
    if self.tag == 3 then
        HeroList = {}
        local list = GBIns:getHeroList()
        for k, v in pairs(list) do
            if v.lv > 1 or v.skill_level2 > 0 then
                table.insert(HeroList, v)
            end
        end
    end
    -- if self.HeroScreenList == nil then
    --     for k, v in pairs(HeroList) do
    --         table.insert(self.ShowListHero, v)
    --     end
    --     return
    -- end

    self.ShowListHero = SortScreenBox:screenHero(HeroList)
end

function UpgradeControllerLayer:CloseHero()
    for i, v in ipairs(self.heroItems) do
        v:MakeLineSelect(false)
        -- v.gameObject:SetActive(false)
    end
end

--筛选角色
function UpgradeControllerLayer:ScreenAllHero()
    -- self.heroScreen = LG.LocalInfoMgr.Info.UG_ScreenH
    self.HeroScreenList = SortScreenBox.HeroscreenList

    self:CloseHero()

    self:GetHeroList()

    self:SortHero()

    self:refreshHeroScroll()
end

--排序角色
function UpgradeControllerLayer:SortHero()
    self.ShowListHero = SortScreenBox:sortHero(self.ShowListHero)
end

--点击角色
function UpgradeControllerLayer:OnHeroClick(_hi)
    return AsyncUI.run(function()
    --local HeroID = _hi.HeroID
    --打开角色面板
    -- self.gameObject:SetActive(false)

    local idx = 1
    local hlist = {}
    for i, v in ipairs(self.ShowListHero) do
        local hid = v.hid
        table.insert(hlist, hid)
        if _hi.Hero.hid == hid then
            idx = i
        end
    end

    if self.tag == 1 then

        local ccl =
            AsyncUI.new(CharControllerLayerNew, getRootPos(), hlist, idx, AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self.Cur:RefeshTitle()
                self:RefeshHero()
            end, true, false), AsyncUI.action(function()
                self:Show(false)
                destroy(self.gameObject)
                self:onAllfinish()
            end, true, false))
    self.gameObject:SetActive(false)
    else
        local hero = _hi.Hero

        local func = AsyncUI.action(function()

            local re =
                AsyncUI.new(ResetControllerLayer, getRootPos(), AsyncUI.action(function()
                    self.gameObject:SetActive(true)
                    self.Cur:RefeshTitle()
                    self:RefeshHero()
                end, true, false), AsyncUI.action(function()
                    self:Show(false)
                    destroy(self.gameObject)
                    self:onAllfinish()
                end, true, false), _hi.Hero.hid, idx, hlist)
    self.gameObject:SetActive(false)
        end, true, false)

        if hero:isInTeam() then
            PopTalkBox:ShowContent(10056, func)
        else
            func()
        end
    end

    end)
end

---------------------------------------------------------------------------纪年部分
---------------------------------------------------------------------------纪年部分
---------------------------------------------------------------------------纪年部分

--刷新纪年
function UpgradeControllerLayer:RefeshDress()
    self.tr_heroRoot.gameObject:SetActive(false)
    self.tr_dressRoot.gameObject:SetActive(true)

    self:GetDressList()
    self:SortDress()

    self:refreshDressScroll()
end

function UpgradeControllerLayer:refreshDressScroll()
    self.SCViewDress:ContinueScroll(#self.ShowListDress)
end

--刷新单个纪年
function UpgradeControllerLayer:OnRefeshDress(_transform, ID)
    local hi = nil
    for k, v in pairs(self.dressItems) do
        if v.transform == _transform then
            v:refreshMe(self.ShowListDress[ID])
            hi = v
            break
        end
    end
    if hi == nil then
        hi =
            DressItem:SetItem(
            _transform,
            self.ShowListDress[ID],
            AsyncUI.action(function(_hi)
                self:OnDressClick(_hi)
            end, true, false)
        )
        table.insert(self.dressItems, hi)
    end

    if self.isShowFenjie then
        local showFenjie = false
        for i, v in ipairs(self.fenjieSelects) do
            if v == self.ShowListDress[ID].id then
                showFenjie = true
                break
            end
        end
        hi:MakeLineSelect(showFenjie)
    end
end

--从表里拿纪年
function UpgradeControllerLayer:GetDressList()
    table.Clear(self.ShowListDress)
    -- table.Clear(self.dressItems)

    local DressList = GBLua.Instance():getDressList()

    -- if self.DressScreenList == nil then
    --     for k, v in pairs(DressList) do
    --         table.insert(self.ShowListDress, v)
    --     end
    --     return
    -- end

    self.ShowListDress = SortScreenBox:screenDress(DressList)
end

function UpgradeControllerLayer:CloseDress()
    for i, v in ipairs(self.dressItems) do
        v:MakeLineSelect(false)
    end
end

--筛选纪年
function UpgradeControllerLayer:ScreenAllDress()
    self.DressScreenList = SortScreenBox.DressscreenList

    self:CloseDress()
    self:ResetFenjieSelect()

    self:GetDressList()

    self:SortDress()

    self:refreshDressScroll()
end

--排序纪年
function UpgradeControllerLayer:SortDress()
    self.ShowListDress =
        SortScreenBox:sortDress(
        self.ShowListDress,
        AsyncUI.action(function(v)
            local equiped = false
            if v.towerHeroId ~= nil then
                return true
            else
                for i = 1, 5 do
                    if v["heroid" .. i] ~= nil then
                        return true
                    end
                end
            end

            return false
        end, true, false)
    )
end

--点击纪年
function UpgradeControllerLayer:OnDressClick(_hi)
    return AsyncUI.run(function()
    --local HeroID = _hi.HeroID
    if self.isShowFenjie then
        if _hi.lockimg.activeSelf then
            PopBox:ShowPopID(20082)
            return
        end

        if _hi:isInTeam() then
            return
        end

        local dress = _hi.Dress

        local isEquiped = false
        for i = 1, 5 do
            if _hi.Dress["heroid" .. i] ~= nil then
                isEquiped = true
                break
            end
        end

        if _hi.Dress.towerHeroId ~= nil then
            isEquiped = true
        end

        if isEquiped or _hi.Dress.isLock == 1 then
            do
                return
            end
        end

        local dressJo = self.DressJoDic:getDressById(dress.did)

        local price = dressJo.Resolve.count * dress.star
        if dressJo.ExResolve ~= nil then
            price = price + dressJo.ExResolve.count
        end

        if self.fenjieSelects ~= nil then
            if TableContains(self.fenjieSelects, _hi.id) then
                _hi:MakeLineSelect(false)
                self.selectNum = self.selectNum - 1
                TableRemove(self.fenjieSelects, _hi.id)
                self.FJitem:SetAddNum(-price)
            else
                _hi:MakeLineSelect(true)
                self.selectNum = self.selectNum + 1
                table.insert(self.fenjieSelects, _hi.id)
                self.FJitem:SetAddNum(price)
            end
        else
            _hi:MakeLineSelect(true)
            self.selectNum = self.selectNum + 1
            table.insert(self.fenjieSelects, _hi.id)
            self.FJitem:SetAddNum(price)
        end

        self.fenjieNum.text = self.selectNum
    else
        --打开纪年面板

        local ccl =
            AsyncUI.new(DressControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
                self.Cur:RefeshTitle()
                self:RefeshDress()
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self.gameObject:SetActive(false)

        local idx = 1
        for k, v in ipairs(self.ShowListDress) do
            if v.id == _hi.id then
                idx = k
            end
        end

        ccl:ShowInfo(self.ShowListDress, self.ShowListDress[idx], idx)
        ccl:onDescClick(nil)
    end

    end)
end

---------------------------------------------------------------------------分解部分
---------------------------------------------------------------------------分解部分
---------------------------------------------------------------------------分解部分

--点击分解按钮
function UpgradeControllerLayer:OnFenjieCkick()
    self.FenjieAll = false
    if self.go_fenjie.activeSelf then
        self.isShowFenjie = false
        self.go_fenjie:SetActive(false)
        self.tex_fenjie.text = GetUITransTex(10037)
    else
        self.isShowFenjie = true
        self.go_fenjie:SetActive(true)
        self.tex_fenjie.text = GetUITransTex(10035)
    end

    self:ResetFenjieSelect()
end

--重置分解状态
function UpgradeControllerLayer:ResetFenjieSelect()
    self.selectNum = 0
    self.fenjieNum.text = self.selectNum

    --礼装分解
    self.FJitem = FenJieItem:SetItem(3, self.go_FJitem)

    self.fenjieSelects = {}

    for k, v in pairs(self.dressItems) do
        v:MakeLineSelect(false)
    end
end

--设置所有分解
function UpgradeControllerLayer:SetAllFenjie()
    self.FenjieAll = true
    self:ResetFenjieSelect()

    for k, v in pairs(self.dressItems) do
        local isEquiped = false
        for i = 1, 5 do
            if v.Dress["heroid" .. i] ~= nil then
                isEquiped = true
                break
            end
        end

        if v.Dress.towerHeroId ~= nil then
            isEquiped = true
        end

        if not v.lockimg.activeSelf and isEquiped == false then
            v:MakeLineSelect(true)
        end
    end

    --从纪念表中找出所有可分解纪念（）
    for k, v in pairs(self.ShowListDress) do
        local isEquiped = false
        for i = 1, 5 do
            if v["heroid" .. i] ~= nil then
                isEquiped = true
                break
            end
        end

        if v.towerHeroId ~= nil then
            isEquiped = true
        end
        if v.isLock ~= 1 and isEquiped == false then
            local dress = v
            local dressJo = self.DressJoDic:getDressById(dress.did)

            local price = dressJo.Resolve.count * dress.star
            if dressJo.ExResolve ~= nil then
                price = price + dressJo.ExResolve.count
            end
            self.FJitem:SetAddNum(price)
            self.selectNum = self.selectNum + 1
            self.fenjieNum.text = self.selectNum

            table.insert(self.fenjieSelects, v.id)
        end
    end
end

function UpgradeControllerLayer:ShowScreen()
    -- logError("筛选")
    -- local ss = SortScreen:New(nil)
    local screenType = self.ScreenType
    SortScreenBox:Show(
        true,
        screenType,
        AsyncUI.action(function()
            self:doScreenAndSort(screenType)
        end, true, false)
    )
    --[[local ccl = SortScreenBoxLayer:New(getUICamera() ,function ()
		self.gameObject:SetActive(true);
	end);--]]
end

function UpgradeControllerLayer:doScreenAndSort(screenType)
    if screenType == 0 then
        self:ScreenAllHero()
    elseif screenType == 1 then
        self:ScreenAllDress()
    end
end

function UpgradeControllerLayer:OnGetFenjieCkick()
    self.FenjieAll = false

    local fenjie = {}
    local count = 0
    local showWarning = false
    for k, v in ipairs(self.fenjieSelects) do
        count = count + 1
        fenjie[tostring(k)] = {}
        fenjie[tostring(k)].id = v
        local dress = GBIns:getDressById(v)
        if dress.Rarity > 4 then
            showWarning = true
        end
    end

    if count >= 10 then
        showWarning = true
    end

    local func = AsyncUI.action(function()
        GBIns:dressFenjie(
            fenjie,
            AsyncUI.action(function()
                -- body
                self:AfterDressReq()
            end, true, false),
            AsyncUI.action(function(e)
                -- body
                logError(e)
            end, true, false)
        )
    end, true, false)

    if showWarning then
        PopTalkBox:ShowContent(10070, func)
    else
        func()
    end
end

function UpgradeControllerLayer:AfterDressReq()
    --DeleteDressItem();
    self:ResetFenjieSelect()
    self.Cur:RefeshTitle()
    --CloseHeroAndDress();
    self:RefeshDress()
end


AsyncUI.install(UpgradeControllerLayer, "ControllerLayer.UpgradeControllerLayer", 5, true)
return UpgradeControllerLayer

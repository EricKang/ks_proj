local AsyncUI = require("Utils.AsyncUI")
local BaseControllerLayer = {}

BaseControllerLayer.__index = BaseControllerLayer

local LuaResManager = require("Utils.LuaResManager")

local ResaurentControllerLayer = import ".ResaurentControllerLayer"
local DormControllerLayer = import ".DormControllerLayer"
local BathroomControllerLayer = import ".BathroomControllerLayer"
local NewBathroomControllerLayer = import "ControllerLayer.NewBase.NewBathroomControllerLayer"
local EntrustControllerLayer = require "ControllerLayer.EntrustControllerLayer"
local NewGuideControllerLayer = require "ControllerLayer.NewBase.NewGuideControllerLayer"
local BaseShopControllerLayer = import("ControllerLayer.BaseShopControllerLayer")
local ParlorControllerLayer = require "ControllerLayer.ParlorControllerLayer"
local InfinityControllerLayer = require "ControllerLayer.InfinityControllerLayer"
local SoundUtil = import("Utils.SoundUtil")
local ActiveConfig = import("Config.ActiveConfig")
local ShopControllerLayer = import("ControllerLayer.ShopControllerLayer")
local ResearchControllerLayer = import("ControllerLayer.NewBase.ResearchControllerLayer")
local CommandCenter = import("ControllerLayer.NewBase.CommandCenter")
local BaseVisitItem = import("ControllerLayer.NewBase.BaseVisitItem")
local BaseFriendManager = import("ControllerLayer.NewBase.BaseFriendManager")
local ItemDic = import("Config.ItemDic")

local GameConfig = require "Config.GameConfig"
-- local StoneControllerLayer_Play = import ".StoneControllerLayer_Play"

local MenuTagItem = import(".MenuTag.MenuTagItem")

local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")

function BaseControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, BaseControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = BaseControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.BaseControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function BaseControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Base/BaseController",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function BaseControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Base",
        "BaseController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    --标题栏
    self.RuleBtn = Util.FindChild(self.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )
    self.title_tr = self.transform:Find("title")
    self.transform:Find("title/balancebg"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            InfoBox:ShowContentBig(302)
        end, true, false)
    )
    local itemCfg = ItemDic.instance():getItemCfgWithId(302)
    local itemIcon = self.transform:Find("title/balancebg/icon"):GetComponent("Image")
    itemIcon.sprite = DD.SkillAtlas[itemCfg.icon]
    self.itemCount = self.transform:Find("title/balancebg/count"):GetComponent("Text")
    self.itemCount.text = GBIns:getItemCountById(302)
    self.currencyListener =
        G_EventDispatcher:addEvent(
        "RefreshCurrency",
        AsyncUI.action(function()
            self.itemCount.text = GBIns:getItemCountById(302)
        end, true, false)
    )
    self.tr_bg = self.transform:Find("Panel/bg")

    self.panelScroll = self.transform:Find("Panel"):GetComponent("ScrollRect")
    self.sideIndicator = self.transform:Find("sideIndicator").gameObject

    --print(self.tr_bg.localPosition.x)
    self.go_jidijiesuo = self.tr_bg:Find("jidijiesuo_2").gameObject
    self.go_jidijiesuo:SetActive(false)
    self.rect_jidijiesuo = self.tr_bg:Find("jidijiesuo_2"):GetComponent("RectTransform")
    --self.rect_jidijiesuo.anchoredPosition = Vector2(0,0)

    self.DormBtn = Util.FindChild(self.transform, "DormBtn")
    self.rect_Dorm_btn = self.DormBtn:Find("btn"):GetComponent("RectTransform")
    self.DormBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDormBtnClick()
        end, true, false)
    )

    SystemLock:New(
        self.DormBtn:Find("sysLock"),
        "dorm",
        self.DormBtn:GetComponent("JButton"),
        self.transform,
        {self.DormBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.BathBtn = Util.FindChild(self.transform, "BathBtn")
    self.BathBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBathBtnBtnClick()
        end, true, false)
    )
    SystemLock:New(
        self.BathBtn:Find("sysLock"),
        "bath",
        self.BathBtn:GetComponent("JButton"),
        self.transform,
        {self.BathBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.ResaurentBtn = Util.FindChild(self.transform, "ResaurentBtn")
    self.ResaurentBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onResaurentBtnClick()
        end, true, false)
    )
    SystemLock:New(
        self.ResaurentBtn:Find("sysLock"),
        "restaurant",
        self.ResaurentBtn:GetComponent("JButton"),
        self.transform,
        {self.ResaurentBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.EntrustBtn = Util.FindChild(self.transform, "EntrustBtn")
    self.EntrustBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onEntrustBtnClick()
        end, true, false)
    )
    SystemLock:New(
        self.EntrustBtn:Find("sysLock"),
        "entrust",
        self.EntrustBtn:GetComponent("JButton"),
        self.transform,
        {self.EntrustBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.GuideBtn = Util.FindChild(self.transform, "GuideBtn")
    self.GuideBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onGuideBtnClick()
        end, true, false)
    )
    SystemLock:New(
        self.GuideBtn:Find("sysLock"),
        "guide",
        self.GuideBtn:GetComponent("JButton"),
        self.transform,
        {self.GuideBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.ParlorBtn = Util.FindChild(self.transform, "ParlorBtn")
    self.ParlorBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnParlorBtnClick()
        end, true, false)
    )
    SystemLock:New(
        self.ParlorBtn:Find("sysLock"),
        "livingroom",
        self.ParlorBtn:GetComponent("JButton"),
        self.transform,
        {self.ParlorBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.TradeBtn = Util.FindChild(self.transform, "TradeBtn")
    self.TradeBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            print("on Trade Click")
            self:onBaseShopClick(13)
        end, true, false)
    )
    SystemLock:New(
        self.TradeBtn:Find("sysLock"),
        "goldshop",
        self.TradeBtn:GetComponent("JButton"),
        self.transform,
        {self.TradeBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.ResearchBtn = Util.FindChild(self.transform, "SkillResearch")
    -- local researchLBD = self.ResearchBtn.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    -- researchLBD:SetOnVisibleDelegate(function()
    --     luaIdePrintWarn("researchBtn became visible")
    -- end)

    -- researchLBD:SetOnInvisibleDelegate(function()
    --     luaIdePrintWarn("researchBtn became invisible")
    -- end)

    self.ResearchBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onResearchClick()
        end, true, false)
    )
    SystemLock:New(
        self.ResearchBtn:Find("sysLock"),
        "research",
        self.ResearchBtn:GetComponent("JButton"),
        self.transform,
        {self.ResearchBtn:Find("ps")},
        AsyncUI.action(function(bid)
            self:PlayUnlock(bid)
        end, true, false)
    )

    self.GameConfig = GameConfig.instance()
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

    self.buildManagerPage = self.transform:Find("buildManagerPage").gameObject
    self.buildManagerPage.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.buildManagerPage:SetActive(false)
        end, true, false)
    )
    self.buildManagerPage:SetActive(false)

    self.visitItems = {}
    local roomIds = {10101, 10401, 10402, 10403}
    for i = 1, 4 do
        local tr = self.buildManagerPage.transform:Find("scroll/Viewport/Content/item" .. i)
        local item = BaseVisitItem:New(tr, roomIds[i], handler(self, self.refreshVisitItems))
        table.insert(self.visitItems, item)
    end

    self.friendManager = BaseFriendManager:New(self.transform:Find("Friend"), handler(self, self.onVisitClick))
    self.friendManager.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.friendManager:Show(false)
        end, true, false)
    )
    self.friendManager.gameObject:SetActive(false)
    self.showBtnCVS = true
    self.btnCVS = self.transform:Find("btnCVS")

    self.transform:Find("showBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.showBtnCVS = not self.showBtnCVS
            self.btnCVS.gameObject:SetActive(self.showBtnCVS)
        end, true, false)
    )

    self.btnCVS:Find("btnInfo"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            local center = GBIns:getBuildingByBid(101)
            if center then
                self.buildManagerPage:SetActive(true)
                self:refreshVisitItems()
            else
                PopBox:ShowPopID(20232)
            end
        end, true, false)
    )

    self.btnCVS:Find("btnFriend"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            local center = GBIns:getBuildingByBid(101)
            if center then
                self.friendManager:Show(true)
            else
                PopBox:ShowPopID(20232)
            end
        end, true, false)
    )
    self.tr_btninfo_t = self.btnCVS:Find("btnInfo/Text")
    self.tr_btninfo_en = self.btnCVS:Find("btnInfo/t1")
    self.tr_btnfriend = self.btnCVS:Find("btnFriend")
    self.tr_btnfriend_t = self.btnCVS:Find("btnFriend/Text")
    self.tr_btnfriend_en = self.btnCVS:Find("btnFriend/t1")
    self.tr_mgr_ent = self.transform:Find("buildManagerPage/bg2/t1")
    self.tr_friend_ent= self.transform:Find("Friend/bg2/t1")
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_btninfo_t.transform.localPosition = Vector3(self.tr_btninfo_t.transform.localPosition.x + 30,self.tr_btninfo_t.transform.localPosition.y,self.tr_btninfo_t.transform.localPosition.z)
            local items_t1 = {}
            local items_ent = {}
            for i=1,4 do
                items_t1[i] = self.transform:Find("buildManagerPage/scroll/Viewport/Content/item"..i.."/unlock/t1")
                items_ent[i] = self.transform:Find("buildManagerPage/scroll/Viewport/Content/item"..i.."/unlock/ent")
                items_t1[i].transform.localPosition = Vector3(-35.3,48.8,0)
                items_ent[i].gameObject:SetActive(false)
            end
            
            self.tr_btnfriend.transform.localPosition = Vector3(-144,-311,0)
            self.tr_btnfriend_t.transform.localPosition = Vector3(42,-1.3,0)
            self.tr_btnfriend_en.gameObject:SetActive(false)
            self.tr_btninfo_en.gameObject:SetActive(false)

            self.tr_mgr_ent.gameObject:SetActive(false)
            self.tr_friend_ent.gameObject:SetActive(false)
        end

        --泰文适配
        if getCurrentLan() == "Thai" then
            self.tr_btninfo_t.transform.localPosition = Vector3(self.tr_btninfo_t.transform.localPosition.x + 58,self.tr_btninfo_t.transform.localPosition.y,self.tr_btninfo_t.transform.localPosition.z)
            self.tr_btnfriend.transform.localPosition = Vector3(self.tr_btnfriend.transform.localPosition.x + 144,self.tr_btnfriend.transform.localPosition.y,self.tr_btnfriend.transform.localPosition.z)
            self.tr_btnfriend_t.transform.localPosition = Vector3(self.tr_btnfriend_t.transform.localPosition.x + 20,self.tr_btnfriend_t.transform.localPosition.y,self.tr_btnfriend_t.transform.localPosition.z)
            local items_t = {}
            local items_t1 = {}
            local item_openbtn = {}
            local item_opening = {}
            local items_ent = {}
            for i=1,4 do
                items_t[i] = self.transform:Find("buildManagerPage/scroll/Viewport/Content/item"..i.."/unlock/t")
                items_t[i]:GetComponent("Text").fontSize = 34 
                items_t1[i] = self.transform:Find("buildManagerPage/scroll/Viewport/Content/item"..i.."/unlock/t1")
                items_ent[i] = self.transform:Find("buildManagerPage/scroll/Viewport/Content/item"..i.."/unlock/ent")
                item_openbtn[i] = self.transform:Find("buildManagerPage/scroll/Viewport/Content/item"..i.."/btnOpen/Text")
                item_opening[i] = self.transform:Find("buildManagerPage/scroll/Viewport/Content/item"..i.."/Opening/Text")
                item_openbtn[i]:GetComponent("RectTransform").sizeDelta = Vector2(160,44)
                item_openbtn[i].transform.localPosition = Vector3.zero
                item_opening[i]:GetComponent("RectTransform").sizeDelta = Vector2(160,44)
                item_opening[i].transform.localPosition = Vector3.zero
                if i == 1 then
                    items_t1[i]:GetComponent("Text").fontSize = 28
                    items_t[i].transform.localPosition = Vector3(items_t[i].transform.localPosition.x,items_t[i].transform.localPosition.y+3.6,items_t[i].transform.localPosition.z)
                    items_t1[i].transform.localPosition = Vector3(items_t1[i].transform.localPosition.x + 24.4,items_t1[i].transform.localPosition.y-22.2,items_t1[i].transform.localPosition.z)
                    items_ent[i].transform.localPosition = Vector3(items_ent[i].transform.localPosition.x,items_ent[i].transform.localPosition.y-27.9,items_ent[i].transform.localPosition.z)
                    
                else
                    items_t1[i]:GetComponent("Text").fontSize = 20
                    items_t1[i].transform.localPosition = Vector3(items_t1[i].transform.localPosition.x - 6.5,items_t1[i].transform.localPosition.y-6.8,items_t1[i].transform.localPosition.z)

                end
          
            end
    

        end
    end
    
    

    


    self.redpoint_enstruct = self.transform:Find("Panel/bg/EntrustBtn/btn/redPoint").gameObject
    self.redpoint_bathroom = self.transform:Find("Panel/bg/BathBtn/btn/redPoint").gameObject
    self.redpoint_resaurent = self.transform:Find("Panel/bg/ResaurentBtn/btn/redPoint").gameObject
    self.redpoint_center = self.transform:Find("Panel/bg/ParlorBtn/btn/redPoint").gameObject
    self.redpoint_enstruct:SetActive(false)
    self.redpoint_bathroom:SetActive(false)
    self.redpoint_resaurent:SetActive(false)
    self.redpoint_center:SetActive(false)

    self.rect_map = self.transform:Find("bg")

    self.bgFront = self.transform:Find("Panel/bg")
    self.bgMid = self.transform:Find("Sky/mid")
    self.bgBack = self.transform:Find("Sky/back")

    self.skyTr = self.transform:Find("Sky")
    self.panelTr = self.transform:Find("Panel")
    self.panelBg = self.panelTr:Find("bg")

    self:screenAdapt()

    self.frontInitialX = self.bgFront.localPosition.x
    self.midInitialX = self.bgMid.localPosition.x
    self.backInitialX = self.bgBack.localPosition.x

    self.lastForntX = self.frontInitialX

    self:Show(true)

    return self

end

function BaseControllerLayer:screenAdapt()
    local screenwidth = UnityEngine.Screen.width
    local screenheight = UnityEngine.Screen.height

    local pct = screenwidth / screenheight
    local org_pct = pct

    if (pct > (16.0 / 9)) then
        local width = pct * 720
        local tmp = (width - 1280) / 2.0

        local skyOrgPos = self.skyTr.localPosition
        self.skyTr.localPosition = Vector3(skyOrgPos.x - tmp, skyOrgPos.y, skyOrgPos.z)
        local panelOrgPos = self.panelTr.localPosition

        -- panel Left: -tmp Right:-tmp
        self.panelTr:GetComponent("RectTransform").offsetMin = Vector2(-tmp, 0)
        self.panelTr:GetComponent("RectTransform").offsetMax = Vector2(tmp, 0)
    end
end

function BaseControllerLayer:PlayUnlock(bid)
    self.bid = bid

    if self.bid == 101 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(-215.5, 82.1)
    elseif self.bid == 102 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(-348.2, 221.5)
    elseif self.bid == 103 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(-922.7, -60.8)
    elseif self.bid == 104 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(-746, -7.7)
    elseif self.bid == 105 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(-472.6, -121)
    elseif self.bid == 106 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(-628.4, 127)
    elseif self.bid == 107 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(40.5, 71.8)
    elseif self.bid == 108 then
        self.rect_jidijiesuo.anchoredPosition = Vector2(835.8, -51)
    end
    self.go_jidijiesuo:SetActive(true)

    if self.tw ~= nil then
        self.tw:Kill()
    end

    self.tw =
        self.transform:DOScaleZ(1, 0):SetDelay(1):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.go_jidijiesuo:SetActive(false)
            end, true, false)
        )
    )

    self:checkRedpoint()
end

function BaseControllerLayer:onResearchClick()
    return AsyncUI.run(function()

    local layer = AsyncUI.new(ResearchControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), {1, 2, 3, 4})
    self:Show(false)
    layer:Show(true, nil)

    end)
end

function BaseControllerLayer:refreshVisitItems()
    for k, v in pairs(self.visitItems) do
        v:refreshState()
    end
end

function BaseControllerLayer:onVisitClick(data, list)
    return AsyncUI.run(function()
    local openVisit = data.base_open_visit
    local uid = data.uid
    local bid = math.floor(openVisit / 100)

    -- bid = 104
    -- openVisit = 10401

    if bid == 101 then

        AsyncUI.new(CommandCenter, uid, self.uiroot, AsyncUI.action(function()
                --self.gameObject:SetActive(true)
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                --self.gameObject:SetActive(true)
                self:onBackHomeBtnClick()
            end, true, false), list)
    self:Show(false)
    else
        GBIns:getBuildInfo(
            uid,
            bid,
            AsyncUI.action(function(data)

                local dl =
                    AsyncUI.new(NewBathroomControllerLayer, getRootPos(), AsyncUI.action(function()
                        self:Show(true)
                    end, true, false), AsyncUI.action(function()
                        self:onBackHomeBtnClick()
                    end, true, false), uid, openVisit, list, data)
    self:Show(false)
            end, true, false),
            NOP
        )
    end

    end)
end

function BaseControllerLayer:onBaseShopClick(index)
    return AsyncUI.run(function()


    local cl =
        AsyncUI.new(ShopControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), nil, 24)
    self:Show(false)

    end)
end

function BaseControllerLayer:checkRedpoint()
    self.redpoint_center:SetActive(GBIns:checkCommandRedPoint())
    self.redpoint_bathroom:SetActive(GBIns:checkIsHaveBathRedPoint())
    self.redpoint_resaurent:SetActive(GBIns:checkRestaruantRedPoint())
end

function BaseControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        local ggc = import("Config/data/GameConfig")
        SoundUtil.instance():playBGM(ggc.base_bgm)
        self:checkRedpoint()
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

--显示系统规则
function BaseControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg2({"base1", "base2", "base3", "base4", "base5"}, nil)
end

function BaseControllerLayer:onBackBtnClick()
    self:Show(false)
    self:onfinished()
    if self.tw ~= nil then
        self.tw:Kill()
    end
    destroy(self.gameObject)
end

function BaseControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    self.onAllfinish()
    if self.tw ~= nil then
        self.tw:Kill()
    end
    destroy(self.gameObject)
end

function BaseControllerLayer:onResaurentBtnClick()
    return AsyncUI.run(function()


    AsyncUI.new(ResaurentControllerLayer, self.uiroot, AsyncUI.action(function()
            --self.gameObject:SetActive(true)
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            --self.gameObject:SetActive(true)
            self:onBackHomeBtnClick()
        end, true, false))
    self:Show(false)

    end)
end

--进入客厅
function BaseControllerLayer:OnParlorBtnClick()
    return AsyncUI.run(function()
    --self.gameObject:SetActive(false)


    AsyncUI.new(CommandCenter, GBIns.id, self.uiroot, AsyncUI.action(function()
            --self.gameObject:SetActive(true)
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            --self.gameObject:SetActive(true)
            self:onBackHomeBtnClick()
        end, true, false))
    self:Show(false)

    end)
end

--进入好感度系统
function BaseControllerLayer:onDormBtnClick()
    local func = AsyncUI.action(function()


        local cl =
            AsyncUI.new(DormControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    self:Show(false)
    end, true, false)

    self:checkBuilding(103, func)
end

function BaseControllerLayer:checkBuilding(bid, openFunc)
    if GBIns:doesBuildingUnlock(bid) then
        openFunc()
    else
        PopTalkBox:ShowContent(
            "确认花费XX 解锁该建筑？",
            AsyncUI.action(function()
                GBIns:upgradeBuilding(bid, openFunc, NOP)
            end, true, false)
        )
    end
end

--进入泳池系统
function BaseControllerLayer:onBathBtnBtnClick()
    return AsyncUI.run(function()

    local dl =
        AsyncUI.new(NewBathroomControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false))
    self:Show(false)
    --拉去浴室信息
    -- GBIns:getRoomList(function( )

    -- end , function()
    --     -- logError("拉取浴室信息失败");
    -- end )

    end)
end

--进入离线委托系统
function BaseControllerLayer:onEntrustBtnClick()
    --10级可以进入
    if 10 < self.GameConfig.oq_unlock then
        --已经领取
        local tex = string.format(GetUITransTex(10551), tostring(self.GameConfig.oq_unlock))
        PopBox:ShowPopTex(tex)

        return
    end

    --self:Show(false);

    local func = AsyncUI.action(function()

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
                --self:Show(true);
            end, true, false)
        )
    else
        func()
    end
end

--进入图鉴系统
function BaseControllerLayer:onGuideBtnClick()
    return AsyncUI.run(function()


    local el =
        AsyncUI.new(NewGuideControllerLayer, getRootPos(), AsyncUI.action(function()
            self:Show(true)
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false))
    self:Show(false)

    end)
end

function BaseControllerLayer:onUpdate(_go)
    self.sideIndicator:SetActive(self.panelScroll.horizontalNormalizedPosition < 0.5)
    do return end

    if self.lastForntX == self.bgFront.localPosition.x then
        return
    else
        self.lastForntX = self.bgFront.localPosition.x
    end
    local difFrontX = self.lastForntX - self.frontInitialX
    self.bgMid.localPosition = Vector3(self.midInitialX + difFrontX / 1.1, self.bgMid.localPosition.y, self.bgMid.localPosition.z)
    self.bgBack.localPosition = Vector3(self.backInitialX + difFrontX / 5, self.bgBack.localPosition.y, self.bgBack.localPosition.z)

    --按下移动
    -- if UnityEngine.Input.GetMouseButton(0) then
    --     --记录鼠标按下的位置
    --     self.second_x = UnityEngine.Input.GetAxis("Mouse X");
    --     self.second_y = UnityEngine.Input.GetAxis("Mouse Y");
    --     -- logError(self.ismove)

    --     local p = self.rect_map.anchoredPosition;

    --     p.x = self.second_x * 16 + p.x;

    --     if p.x < -1150 then
    --         p.x = -1150
    --     end
    --     if p.x > -60 then
    --         p.x = -60
    --     end

    --     p.x = tonumber(string.format("%.1f", p.x))
    --     p.y = 0

    --     self.rect_map.anchoredPosition = p;
    -- end
end

function BaseControllerLayer:onDestroy()
    if self.currencyListener then
        G_EventDispatcher:removeEvent(self.currencyListener.ename, self.currencyListener.el)
    end
end


AsyncUI.install(BaseControllerLayer, "ControllerLayer.BaseControllerLayer", 4, true)
return BaseControllerLayer

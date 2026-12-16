local AsyncUI = require("Utils.AsyncUI")
local GachaControllerLayer = {}

GachaControllerLayer.__index = GachaControllerLayer

local GBLua = require "Entity.GBLua"

local LuaResManager = require("Utils.LuaResManager")

local DressControllerLayer = require "ControllerLayer.DressControllerLayer"
local CharControllerLayerNew = require "ControllerLayer.CharControllerLayerNew"
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
local MenuTagItem = import(".MenuTag.MenuTagItem")
local probData = require "Config.data.PoolRate"
-- local CommonListener = require("Common.CommonListener")

local CardPoolDic = require "Config.CardPoolConfig"
local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local ItemDic = require "Config.ItemDic"
local PurchaseConfig = import("Config.PurchaseConfig")
local GachaConfig = import("Config.GachaConfig")

local MapCir = import(".Gacha.MapCir")
local GachaCardItem = import(".Gacha.GachaCardItem")
local GachaSearchInfo = import(".Gacha.GachaSearchInfo")
local GachaSearchItem = import(".Gacha.GachaSearchItem")
local GachaEffectController = import ".Gacha.GachaEffectController"
local GachaResultController = import ".Gacha.GachaResultController"
local GachaProb = import(".Gacha.GachaProb")
local EventDispatcher = require("Common.EventDispatcher")
local SimpleItem = import(".Bag.SimpleItem")

local GachaSearchAnim = import(".Gacha.GachaSearchAnim")
local GachaCharInfo = import(".Gacha.GachaCharInfo")

local SoundUtil = import("Utils.SoundUtil")

local NetMgr = require("Utils.NetMgr")

function GachaControllerLayer:New(parentTransform, onfinished, onAllfinish, onLoadFinish, onloadcomplete)
    local self = {}
    setmetatable(self, GachaControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.onLoadFinish = onLoadFinish
    self._uiClass = GachaControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.GachaControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, onLoadFinish), onloadcomplete)
end

function GachaControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Gacha/GachaController",
        "UI/Gacha/PoolTag",
        "UI/Gacha/mapCir",
        "UI/TwoStage/GachaCharInfo"
    }, oncomplete)
end

function GachaControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, onLoadFinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    LuaResManager:loadRes(
        "Gacha",
        "GachaController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            if type(onLoadFinish) == "function" then
                onLoadFinish()
            end
        end, true, false)
    )

    local ggc = import("Config/data/GameConfig")
    self.lastBGM = SoundUtil.instance().curMusicName
    SoundUtil.instance():playBGM(ggc.lot_bgm)

    self.poolIdArr = {}

    --标题栏货币
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self.Cur:RefeshTitle()
            self.gameObject:SetActive(true)
            self:registListener()
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        nil,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
            self:removeListener()
        end, true, false)
    )

    --[[local Items = {2}
    self.Cur2 =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("Mask/SearchPos/title"),
        function()
            self.Cur2:RefeshTitle()
            self.gameObject:SetActive(true)
        end,
        function()
            self:onBackHomeBtnClick()
        end,
        Items,
        5,
        function()
            self.gameObject:SetActive(false)
        end
    )
    self.Cur2:ShowAddBtn(false)
    
    self.Cur3 =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("Mask/GachaCardList"),
        function()
            self.Cur3:RefeshTitle()
            self.gameObject:SetActive(true)
        end,
        function()
            self:onBackHomeBtnClick()
        end,
        Items,
        5,
        function()
            self.gameObject:SetActive(false)
        end
    )
    self.Cur3:ShowAddBtn(false)
    ]]
    --self.searchTitleGo = self.transform:Find("Mask/SearchPos/title").gameObject

    --Tag页
    self.PoolTags = {}
    self.Tr_PoolTags = Util.FindChild(self.transform, "PoolTag")
    LuaResManager:loadRes(
        "Gacha",
        "PoolTag",
        AsyncUI.action(function(_prefab)
            self.go_PoolTag = newObject(_prefab)
            self.go_PoolTag.transform.localPosition = Vector3.zero
            self.go_PoolTag.transform.localScale = Vector3.one
            self.go_PoolTag:SetActive(false)
            self.go_PoolTag.transform:SetParent(self.transform)
            if isENChannel() then
                if getCurrentLan() == "English" then
                   self.no_engt = self.go_PoolTag.transform:Find("notselect/engt")
                   self.engt = self.go_PoolTag.transform:Find("select/engt")
                   self.engt.gameObject:SetActive(false)
                   self.no_engt.gameObject:SetActive(false)
                end
            end
        end, true, false)
    )
    self.Banners = self.transform:Find("Banners/img"):GetComponent("Image")

    --返回
    self.backBtn = Util.FindChild(self.transform, "backBtn")
    self.backBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBackClick()
        end, true, false)
    )
    --self.backBtn2 = Util.FindChild(self.transform, "backBtn2")
    --self.search_title = self.transform:Find("Mask/SearchPos/title") -- Util.FindChild(self.transform, "backBtn2")
    --self.search_title_cg = self.search_title.gameObject:GetComponent("CanvasGroup")
    --self.backBtn_img = self.backBtn2:GetComponent(typeof(UnityEngine.UI.Image));
    --[[self.backBtn2:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            
            if self.search_title_cg.alpha ~= 1 then
                return;
            end
            self:OnBackClick2()
        end
    )]]
    --[[self.backBtn3 = Util.FindChild(self.transform, "backBtn3")
    self.backBtn3:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            
            
            self:OnBackClick3()
        end
    )]]
    self.backHomeBtn = Util.FindChild(self.transform, "backHome")
    self.backHomeBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
    --[[
    self.btnOrgPos = self.backBtn3.position
    ]]
    --[[
    self.backHomeBtn2 = Util.FindChild(self.transform, "backHome2")
    self.backHomeBtn2:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            
            
            self:onBackHomeBtnClick()
        end
    )]]
    --[[
    self.AgainGachaBtn = Util.FindChild(self.transform, "again_gachaBtn")
    self.AgainGachaBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnAgainMakeGachaClick()
        end
    )]]
    --self.btnCenterPos = Vector3(self.btnOrgPos.x + (self.AgainGachaBtn.position.x - self.btnOrgPos.x)/2, self.btnOrgPos.y, self.btnOrgPos.z)

    --self.GSInfo = GachaSearchInfo:Init(Util.FindChild(self.transform, "searchinfo"))

    self.Tws = {}

    self.gacha_anim = self.transform:GetComponent("Animator")

    self.go_mapDirs = {}

    self.map_scale1 = 1.5
    self.map_scale2 = 4

    self.go_bg = Util.FindChild(self.transform, "bg").gameObject

    -- self.showRateBtn = Util.FindChild(self.transform,"gantan"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
    --     self:OnShowRateClick()
    -- end);

    -- if (GB.Instance.IsYinghuochong)
    -- {
    --     showRateBtn.gameObject:SetActive(false);
    -- }

    if Util.FindChild(self.transform, "GachaRate") ~= nil then
        self.closeRateBtn =
            Util.FindChild(self.transform, "GachaRate"):GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnCloseRateClick()
            end, true, false)
        )
        self.go_rate = transform.Find("GachaRate").gameObject
        self.go_rate:SetActive(false)
    end

    self.makeGacha1Btn = Util.FindChild(self.transform, "gacha1Btn")
    self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnMakeGachaClick(1)
        end, true, false)
    )
    self.makeGacha10Btn = Util.FindChild(self.transform, "gacha10Btn")
    self.makeGacha10Btn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnMakeGachaClick(10)
        end, true, false)
    )
    self.posGacha10 = self.makeGacha10Btn.position
    self.posGacha1 = self.makeGacha1Btn.position
    self.midPos = Vector3(self.posGacha1.x + (self.posGacha10.x - self.posGacha1.x) / 2, self.posGacha1.y, self.posGacha1.z)

    --[[
    self.skipBtn = Util.FindChild(self.transform, "skipBtn")
    self.skipBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnSkipClick()
        end
    )]]
    --[[self.lunpan = Util.FindChild(self.transform, "Lunpan").gameObject
    self.lunpan1 = Util.FindChild(self.lunpan.transform, "lunpanL").gameObject
    self.lunpan2 = Util.FindChild(self.lunpan.transform, "lunpanR").gameObject
    self.sliderposbg =
        Util.FindChild(self.transform, "sliderposbg"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:ShowLunpan()
        end
    )

    self.l1 = Util.FindChild(self.lunpan.transform, "l1"):GetComponent("Image")
    self.l2 = Util.FindChild(self.lunpan.transform, "l2"):GetComponent("Image")

    self.lunpanL = Util.FindChild(self.lunpan1.transform, "lunpan"):GetComponent("Image")
    self.lunpanR = Util.FindChild(self.lunpan2.transform, "lunpan"):GetComponent("Image")
    self.Lpos = Util.FindChild(self.lunpan1.transform, "npos"):GetComponent("Text")
    self.Rpos = Util.FindChild(self.lunpan2.transform, "spos"):GetComponent("Text")

    self.rect_map = Util.FindChild(self.transform, "map"):GetComponent("RectTransform")
    self.rect_mapLine = Util.FindChild(self.transform, "mline"):GetComponent("RectTransform")
    self.sl = Util.FindChild(self.transform, "sl"):GetComponent("Image")

    self.go_gachaEnter = Util.FindChild(self.transform, "GachaEnter").gameObject
    self.go_gachaEnter:SetActive(false)

    self.go_gachaCardList = Util.FindChild(self.transform, "GachaCardList").gameObject
    self.go_gachaCardList:SetActive(false)
    self.exRewardsGo = self.go_gachaCardList.transform:Find("exReward").gameObject
    self.exRewardsNum = self.exRewardsGo.transform:Find("num"):GetComponent("Text")

    self.tr_grids = Util.FindChild(self.transform, "Grid")

    self.anim_list = self.go_gachaCardList.transform:GetComponent("Animator")

    self.herolist = {}
    self.dresslist = {}
    self.gcItems = {}
    for i = 0, 9 do
        local gci = GachaCardItem:SetItem(Util.FindChild(self.tr_grids:GetChild(i), "GachaCardItem"), 0, nil)
        table.insert(self.gcItems, gci)
    end

    self.ismove = false
    self.IsWarning = false
    self.NowmapPos = nil

    self.Npos1 = Util.FindChild(self.transform, "Npos1"):GetComponent("Text")
    self.Spos1 = Util.FindChild(self.transform, "Spos1"):GetComponent("Text")

    self.Npos2_1 = Util.FindChild(self.transform, "Npos2_1"):GetComponent("Text")
    self.Spos2_2 = Util.FindChild(self.transform, "Spos2_2"):GetComponent("Text")

    self.go_GachaPos_ps2 = Util.FindChild(self.transform, "sousuo2").gameObject
    self.go_GachaPos_ps2:SetActive(false)

    self.makeGachaBtn = Util.FindChild(self.transform, "gachaBtn")
    self.makeGachaBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeGacha()
        end
    )

    self.makeGacha1Btn = Util.FindChild(self.transform, "gacha1Btn")
    self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnMakeGachaClick(1)
        end
    )
    self.posGacha1 = self.makeGacha1Btn.position

    self.makeGacha10Btn = Util.FindChild(self.transform, "gacha10Btn")
    self.makeGacha10Btn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnMakeGachaClick(10)
        end
    )
    self.posGacha10 = self.makeGacha10Btn.position
    self.midPos = Vector3(self.posGacha1.x + (self.posGacha10.x - self.posGacha1.x)/2, self.posGacha1.y, self.posGacha1.z)

    self.go_GachaPos = Util.FindChild(self.transform, "SearchPos").gameObject
    self.anim = self.go_GachaPos.transform:GetComponent("Animator")
    self.lunpananim = Util.FindChild(self.go_GachaPos.transform, "Lunpan"):GetComponent("Animator")

    self.go_GachaPos:SetActive(false)

    self.gachaSearchItems_oldPos = {}
    self.gachaSearchItems = {}
    for i = 1, 10 do
        local gsi = GachaSearchItem:Init(Util.FindChild(self.go_GachaPos.transform, "GachaSearchItem" .. i), self.rect_map)
        table.insert(self.gachaSearchItems_oldPos, gsi.transform.localPosition)
        table.insert(self.gachaSearchItems, gsi)
    end
    
    ]]
    self.makeGacha1Btn = Util.FindChild(self.transform, "gacha1Btn")
    self.makeGacha10Btn = Util.FindChild(self.transform, "gacha10Btn")
    self.Gacha1Cost = self.makeGacha1Btn:Find("gacha1Cost")
    self.Gacha10Cost = self.makeGacha10Btn:Find("gacha10Cost")
    --self.AgainCost = self.AgainGachaBtn.transform:Find("againCost")

    self.CardPoolDic = CardPoolDic.instance()
    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()
    self.ItemJoDic = ItemDic.instance()

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    --self.GachaResultController = GachaResultController:New(getRootPos(), handler(self, self.MakeGachaDelay), handler(self, self.OnSkipClick))

    --扭蛋概率
    self.btnInfo = Util.FindChild(self.transform, "btnInfo")
    self.btnInfo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBtnInfoCkick()
        end, true, false)
    )


    self.Info = GachaProb:New(Util.FindChild(self.transform, "Info"))
    self.Info.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCloseBtnInfoCkick()
        end, true, false)
    )

    --up hero info
    self.btnChar = Util.FindChild(self.transform, "btnChar")
    self.btnChar:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showHeroInfo()
        end, true, false)
    )



    --几个比商城
    self.btnShop = Util.FindChild(self.transform, "btnShop")
    self.btnShop:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:showJumpToShop(18)
        end, true, false)
    )

    self.charInfo = AsyncUI.new(GachaCharInfo, self.transform, self)

    --扭蛋概率按钮
    self.go_rate = self.transform:Find("RateBox").gameObject
    self.tex_rate = self.transform:Find("Banners/btnRate/rate"):GetComponent("Text")

    self.btnRate = Util.FindChild(self.transform, "btnRate")
    self.btnRate:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.go_rate:SetActive(true)
        end, true, false)
    )

    if isENChannel() then
        self.btnRate.transform.localPosition = Vector3(314,-148.4,0)
     end
    self.go_rate:SetActive(false)
    self.rateText = self.transform:Find("RateBox/List2/Mask/List/Info/tex2"):GetComponent("Text")
    self.transform:Find("RateBox/close"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.go_rate:SetActive(false)
        end, true, false)
    )

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    self.gachaTip = self.transform:Find("gachaTip").gameObject
    self.gachaTip2 = self.transform:Find("gachaTip2").gameObject    --付费卡池独有
    self.gachaLeft = self.transform:Find("gachaTip/tip/num"):GetComponent("Text")
    self.gachaTip:SetActive(false)
    self.gachaTip2:SetActive(false)

    self:registListener()

    self:Show(true)

    return self

end

function GachaControllerLayer:SetRate(poolId)
    --默认次数
    local gachaNum = 0
    if GBIns.DynamicProb[poolId] ~= nil then
        gachaNum = GBIns.DynamicProb[poolId].dynamic_num
    end

    local mrPer = calculateGachaRate(gachaNum)

    self.rateText.text = string.format(GetUITransTex(11138), tostring(gachaNum), tostring(mrPer) .. "%")
    if mrPer <= 2 then
        self.tex_rate.gameObject:SetActive(false)
    else
        self.tex_rate.gameObject:SetActive(true)
        self.tex_rate.text = tostring(mrPer) .. "%"
    end
end

function GachaControllerLayer:showJumpToShop(id,selected)
    return AsyncUI.run(function()
    local layer = import("ControllerLayer.ShopControllerLayer")
    local pcl =
        AsyncUI.new(layer, self.parentTransform, AsyncUI.action(function()
            self:Show(true)
            if selected~= nil then
                self:MakeSelect(selected)
            end
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), AsyncUI.action(function()
            self:Show(false)
        end, true, false), id)

    end)
end

function GachaControllerLayer:lockUI()
    if self.gameObject and self.gameObject.activeSelf then
        if not self.paySuccess then
            NetMgr:LockUI()
        end
    end
end

function GachaControllerLayer:onPayServerMsg(msg)
    if self.gameObject and self.gameObject.activeSelf then
        NetMgr:UnLockUI()
        self.paySuccess = true

        --[[
        self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(function()
            self:OnMakeGachaClick(1)
        end)
        self.searchTitleGo:SetActive(false)
        ]]
        self:OnMakeGachaClick(1)
    end
end

--显示系统规则
function GachaControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg({24, 23, 22}, nil)
end

function GachaControllerLayer:onDestroy()
    if self.tw then
        self.tw:Kill()
        self.tw = nil
    end

    if #self.Tws ~= 0 then
        for i, v in ipairs(self.Tws) do
            v:Kill()
        end
        self.Tws = nil
    end

    self:removeListener()

    self.gameObject = nil
end

function GachaControllerLayer:registListener()
    self.payHandler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.onPayServerMsg))
    self.payHandler2 = EventDispatcher.instance():addEvent("paySuccessFromDevice", handler(self, self.lockUI))
end

function GachaControllerLayer:removeListener()
    if self.payHandler then
        EventDispatcher.instance():removeEvent(self.payHandler.ename, self.payHandler.el)
        self.payHandler = nil
    end

    if self.payHandler2 then
        EventDispatcher.instance():removeEvent(self.payHandler2.ename, self.payHandler2.el)
        self.payHandler2 = nil
    end
end

function GachaControllerLayer:OnBtnInfoCkick()
    self.Info:setLayer(self.poolIndex)
end
function GachaControllerLayer:OnCloseBtnInfoCkick()
    self.Info:Show(false)
end

function GachaControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self.gacha_anim:SetInteger("state", 1)
        self.gacha_anim.enabled = false
        self.gacha_anim:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.gacha_anim.enabled = true
                end, true, false)
            )
        ):Play()

        self:RefeshPoolTag()
        local isTutoEnd = GBIns:isTutoEnd("Chest")
        if isTutoEnd then
            for k, v in pairs(self.PoolTags) do
                self:MakeSelect(v.id)
                break
            end
        else
            self:MakeSelect(2)
        end

        --计算UR MR的数量
        DD.MRNum = GBIns:GetMRNum()
    end
    if not (bool) then
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.continue = nil
        end
        if self.coroutine2 ~= nil then
            coroutine.stop(self.coroutine2)
            self.continue2 = nil
        end
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:OnBackClick()
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--刷新标题栏
function GachaControllerLayer:RefeshTitle()
    local cfg = self.CardPoolDic:getCfgWithId(self.poolIndex)
    self.Cur:SetTitle(cfg.Tokens)

    self.Cur:RefeshTitle()
    --[[self.Cur2:RefeshTitle()
    self.Cur2:ShowAddBtn(false)
    self.Cur3:RefeshTitle()
    self.Cur3:ShowAddBtn(false)]]
end

--根据开启状态创建Tag页
function GachaControllerLayer:RefeshPoolTag()
    for k, v in pairs(self.PoolTags) do
        destroy(v.gameObject)
    end

    table.Clear(self.PoolTags)
    table.Clear(self.poolIdArr)

    local CardPools = self.CardPoolDic.cfgs

    local pools = {}
    for k, v in pairs(CardPools) do
        table.insert(pools, v)
    end

    table.sort(
        pools,
        AsyncUI.action(function(a, b)
            return a.sortId < b.sortId
        end, true, false)
    )

    for k, v in pairs(pools) do
        if v.pool ~= 1 then
            if string.IsNullOrEmpty(v.enable_times) or GBIns:getPoolCountById(v.id) < tonumber(v.enable_times) then
                local go = GameObject.Instantiate(self.go_PoolTag)
                go.transform:SetParent(self.Tr_PoolTags)
                go.transform.localPosition = Vector3(0, 0, 0)
                go.transform.localScale = Vector3(1, 1, 1)

                local tag = MenuTagItem:SetPoolItem(go, v)
                tag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
                    AsyncUI.action(function()
                        self:MakeSelect(v.id)
                    end, true, false)
                )
                tag["id"] = v.id
                tag["cover"] = v.cover
                go:SetActive(true)
                table.insert(self.PoolTags, tag)
           
                table.insert(self.poolIdArr, v.id)
            end
        end
    end

    --欧美屏蔽

   --[[ for i = 1, #self.PoolTags do
        if self.PoolTags[i].id ==2 or self.PoolTags[i].id ==4 or self.PoolTags[i].id ==202103 then
            self.PoolTags[i].gameObject:SetActive(true)
        else
            self.PoolTags[i].gameObject:SetActive(false)
        end
    end
    --]]



    --如果是在新手引导
    local isTutoEnd = GBIns:isTutoEnd("Chest")
    if not isTutoEnd then
        for i = 1, #self.PoolTags do
            if self.PoolTags[i].id ~= 2 then
                self.PoolTags[i].gameObject:SetActive(false)
            end
        end
    end
end

--Tag页切换
function GachaControllerLayer:MakeSelect(index)
    if index == 4 then
        self.btnInfo.gameObject:SetActive(false)
        self.btnShop.gameObject:SetActive(false) 
        --[[if isENChannel()then
            if isWHChannel() then
                self.btnInfo.gameObject:SetActive(false)
            end
        end 
        --]] 
    else
        self.btnInfo.gameObject:SetActive(true)
        self.btnShop.gameObject:SetActive(true)
      --[[  if isENChannel()then
            if isWHChannel() then
                self.btnInfo.gameObject:SetActive(false)
            end
        end
        --]]
    end

    self.select_index = index

    self:refreshGachTip(index)

    for k, v in pairs(self.PoolTags) do
        if v.id == index then
            v:MakeSelected(true)
            self.poolIndex = v.id
            self:SetRate(v.id)
            loadSprite(self.Banners, "eventbanner_" .. v.cover, v.cover, "EventBanner")
        else
            v:MakeSelected(false)
        end
    end

    local poolCfg = CardPoolDic.instance():getCfgWithId(self.poolIndex)


    if poolCfg.type == 5 then
        self.btnRate.gameObject:SetActive(true)
        self.Info:showGuaranteeTip2(true)
            --网红包屏蔽
        --[[if isENChannel() then
            if isWHChannel() then
                self.go_btnRate = Util.FindChild(self.transform, "btnRate").gameObject
                self.go_btnRate:SetActive(false)
                self.btnChar.transform.localPosition = Vector3(252.5,232.8,0)
            end
        end
        --]]
    else
        self.btnRate.gameObject:SetActive(false)
        self.Info:showGuaranteeTip2(false)
    end

    self.btnChar.gameObject:SetActive(false)
    if not string.IsNullOrEmpty(poolCfg.up_hero) then
        local arr = string.split(poolCfg.up_hero, "|")
        if #arr > 0 then
            self.btnChar.gameObject:SetActive(true)
        end
    end
 

    self:RefeshTitle()

    self:SetSale()
end

function GachaControllerLayer:refreshGachTip(index)
    local poolCfg = CardPoolDic.instance():getCfgWithId(index)

    self.gachaTip:SetActive(false)
    self.gachaTip2:SetActive(false)
    self.Info:showGuaranteeTip(false)
    if poolCfg then
        local cfg = GachaConfig.instance():getGachaDataByPool(poolCfg.pool)

        if poolCfg.pool == 7 then
            self.gachaTip2:SetActive(true)
        elseif string.IsNullOrEmpty(cfg.sprule2) then
            self.gachaTip:SetActive(false)
            self.Info:showGuaranteeTip(false)
        else
            self.Info:showGuaranteeTip(true)
            if GBIns:checkGuarantee(index) then
                self.gachaTip:SetActive(false)
            else
                --韩国暂时先关闭
                --self.gachaLeft.text =""
                self.gachaTip:SetActive(true)
                local count = GBIns:getPoolCountById(index)
                local leftCount = 20 - count
                if leftCount < 0 then
                    leftCount = 0
                end
                self.gachaLeft.text = leftCount
            end
        end
    end
end

function GachaControllerLayer:OnBackClick()
    --[[local a = self.backBtn_img.color.a;

    print( 'color.a:'..a );
    do return end;]]
    self:Show(false)
    if self.GachaResultController ~= nil then
        self.GachaResultController:Destory()
    end
    destroy(self.gameObject)
    self:onfinished()
    SoundUtil.instance():playBGM(self.lastBGM)
end

function GachaControllerLayer:OnBackClick2()
    self.gacha_anim:SetInteger("state", 1)
    self.GSInfo:Show(false)
    self.go_bg:SetActive(true)
    self.go_GachaPos:SetActive(false)
end

function GachaControllerLayer:OnBackClick3()
    self.go_bg:SetActive(false)
    self.go_gachaCardList:SetActive(false)

    self:SetSale()
    self.go_bg:SetActive(true)
    self:RefeshPoolTag()

    if table.indexOf(self.poolIdArr, self.poolIndex) == nil then
        self:MakeSelect(self.poolIdArr[1])
    else
        self:MakeSelect(self.poolIndex)
    end

    self.gacha_anim:SetInteger("state", 1)
    self.gacha_anim.enabled = false
    self.gacha_anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.gacha_anim.enabled = true
            end, true, false)
        )
    ):Play()

    self.go_GachaPos:SetActive(false)
end

function GachaControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    if self.GachaResultController ~= nil then
        self.GachaResultController:Destory()
    end
    destroy(self.gameObject)
    SoundUtil.instance():playBGM(self.lastBGM)
    self:onAllfinish()
end

function GachaControllerLayer:OnAgainMakeGachaClick()
    -- if #GBIns:getHeroList() >= 200 then
    --     PopBox:ShowPopID(20051);
    --     return;
    -- end
    -- if #GBIns:getDressList() >= 200 then
    --     PopBox:ShowPopID(20052);
    --     return;
    -- end
    self.NowmapPos = nil

    if not self.IsSale then
        local PJO = self.CardPoolDic:getCfgWithId(self.poolIndex)
        if self.gachaType == 1 then
            local costId = PJO.Cost1[1].id
            if self.Gacha1Price > GBIns:getItemCountById(costId) then
                PopBox:ShowPopID(20053)
                return
            end
        elseif self.gachaType == 10 then
            local costId = PJO.Cost10[1].id
            if self.Gacha10Price > GBIns:getItemCountById(costId) then
                PopBox:ShowPopID(20053)
                return
            end
        end
    end

    self.go_bg:SetActive(false)
    self:ShowPosPanel()
    self.go_gachaCardList:SetActive(false)
end

function GachaControllerLayer:SetSale()
    self.IsSale = false
    self.SaleCount1 = 0
    self.SaleCount10 = 0
    local PJO = self.CardPoolDic:getCfgWithId(self.poolIndex)
    if #PJO.Cost1 == 0 then
        self.makeGacha1Btn.gameObject:SetActive(false)
    else
        self.makeGacha1Btn.gameObject:SetActive(true)
        self.makeGacha1Btn.position = self.posGacha1
        local useItem = false
        if #PJO.SaleCost1 ~= 0 then
            for k, v in pairs(PJO.SaleCost1) do
                local ucount = GBIns:getItemCountById(v.id)
                local id = v.id
                local count = v.count
                if count <= ucount then
                    useItem = true
                    self.IsSale = true
                    local bi = SimpleItem:SetItem(self.Gacha1Cost, count, v.id, nil, nil)
                    bi:refreshCount(count .. "/" .. ucount)
                    break
                end
            end
        end

        if useItem == false then
            self.Gacha1Price = PJO.Cost1[1].count
            local bi = SimpleItem:SetItem(self.Gacha1Cost, PJO.Cost1[1].count, PJO.Cost1[1].id, nil, nil)
        end
    end

    if #PJO.Cost10 == 0 then
        self.makeGacha10Btn.gameObject:SetActive(false)
    else
        self.makeGacha10Btn.gameObject:SetActive(true)
        self.makeGacha10Btn.position = self.posGacha10
        local useItem = false
        if #PJO.SaleCost10 ~= 0 then
            for k, v in pairs(PJO.SaleCost10) do
                local ucount = GBIns:getItemCountById(v.id)
                local id = v.id
                local count = v.count
                if count <= ucount then
                    useItem = true
                    self.IsSale = true
                    local bi = SimpleItem:SetItem(self.Gacha10Cost, count, v.id, nil, nil)
                    bi:refreshCount(count .. "/" .. ucount)
                    break
                end
            end
        end

        if useItem == false then
            self.Gacha10Price = PJO.Cost10[1].count
            local bi = SimpleItem:SetItem(self.Gacha10Cost, PJO.Cost10[1].count, PJO.Cost10[1].id, nil, nil)
        end
    end

    self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnMakeGachaClick(1)
        end, true, false)
    )

    if PJO.pool == 7 then
        self.IsSale = true
        self.makeGacha1Btn.gameObject:SetActive(true)
        self.makeGacha10Btn.gameObject:SetActive(false)
        self.makeGacha1Btn.position = self.midPos
        local itemCnt = GBIns:getItemCountById(PJO.SaleCost1[1].id)
        if itemCnt == 0 then
            --[[self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(function()
                GBIns:buyRMBItem(PJO.purchaseID, function()
                end)
                -- coroutine.start(function()
                --     coroutine.wait(5)
                --     EventDispatcher.instance():dispatchEvent("onPayRefeshUI")
                -- end)
            end)]]
            local bi = SimpleItem:SetItem(self.Gacha1Cost, PJO.SaleCost1[1].count, PJO.SaleCost1[1].id, nil, nil)
            bi:refreshCount(0)
            self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(
                AsyncUI.action(function()
                    -- 跳转商店
                    self:showJumpToShop(6002,202103)
                end, true, false)
            )
            local payCfg = PurchaseConfig.instance():getItemCfgWithId(PJO.purchaseID)
            -- bi:refreshCurrencyCount("JPY", payCfg.cost_pay)
        else
            --[[self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(function()
                self.searchTitleGo:SetActive(false)
                self:OnMakeGachaClick(1)
            end)]]
            local bi = SimpleItem:SetItem(self.Gacha1Cost, PJO.SaleCost1[1].count, PJO.SaleCost1[1].id, nil, nil)
            -- bi:refreshCurrencyCount("PAIED", GetUITransTex(10653))
            bi:refreshCount("1/1")
        end
    else
        self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnMakeGachaClick(1)
            end, true, false)
        )
    end
end

------------------------------------------------------------------地图部分
------------------------------------------------------------------地图部分
------------------------------------------------------------------地图部分

function GachaControllerLayer:Changgetosearch()
    -- if #GBIns:getHeroList() >= 200 then
    --     PopBox:ShowPopID(20051);
    --     return;
    -- end
    -- if #GBIns:getDressList() >= 200 then
    --     PopBox:ShowPopID(20052);
    --     return;
    -- end
    self.NowmapPos = nil
    if GBIns:isTutoEnd("Chest") then
        if not (self.IsSale) then
            local PJO = self.CardPoolDic:getCfgWithId(self.poolIndex)
            if self.gachaType == 1 then
                local costId = PJO.Cost1[1].id
                if self.Gacha1Price > GBIns:getItemCountById(costId) then
                    PopBox:ShowPopID(20053)
                    return
                end
            elseif self.gachaType == 10 then
                local costId = PJO.Cost10[1].id
                if self.Gacha10Price > GBIns:getItemCountById(costId) and GBIns:isTutoEnd("Chest") then
                    PopBox:ShowPopID(20053)
                    return
                end
            end
        end
    end

    SeManager.Instance:PlaySe("ui_gacha_enter")

    self.gacha_anim:SetInteger("state", 2)
    self.gacha_anim.enabled = false
    self.gacha_anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.gacha_anim.enabled = true
            end, true, false)
        )
    ):Play()

    GachaEffectController:New(
        self.transform,
        AsyncUI.action(function()
            self:StartAnim()
        end, true, false)
    )
end

function GachaControllerLayer:StartAnim()
    --打开新的
    self.go_gachaEnter:SetActive(true)
    if self.tw then
        self.tw:Kill()
    end
    self.tw =
        self.transform:DOLocalMoveZ(0, 3.15):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:ShowPosPanel()
            end, true, false)
        )
    )
end

function GachaControllerLayer:ShowPosPanel()
    return AsyncUI.run(function()
    self.go_gachaEnter:SetActive(false)
    self.startGacha = false
    self.CanSkip = false
    self.isFinishEnter = false
    self.isSearched = false
    self.pTick = 0
    self.PressThreshold = 0.1
    self.go_GachaPos_ps2:SetActive(false)
    self.go_GachaPos:SetActive(true)
    self:CloseLunpan()
    self.makeGachaBtn.gameObject:SetActive(true)
    self.backBtn2.gameObject:SetActive(true)
    self.IsChange = false

    self.skipBtn.gameObject:SetActive(false)

    self.anim:SetInteger("state", 1)
    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim.enabled = true
            end, true, false)
        )
    ):Play()

    self.sl_length_dir = 0
    self.sl_length = 0
    self.sl_length_min = 0.1
    self.sl_length_max = 0.2
    self.sl_length_spd = 0.005

    self.rect_map.pivot = Vector2(0.5, 0.5)
    self.rect_map.localEulerAngles = Vector3(0, 0, 0)
    self.rect_map.localScale = Vector3(self.map_scale1, self.map_scale1, 1)
    self.rect_map.localPosition = Vector2(0, 0)
    self:UpdatePos(self.rect_map.localPosition)

    for i = 1, #self.gachaSearchItems do
        self.gachaSearchItems[i].transform.localPosition = self.gachaSearchItems_oldPos[i]
        self.gachaSearchItems[i]:Hide()
    end

    for i = 1, #self.go_mapDirs do
        destroy(self.go_mapDirs[i].gameObject)
    end
    self.go_mapDirs = {}

    local maxW = 850 / 1.5
    local maxH = -700 / 1.5

    local ranges = {}
    table.insert(ranges, Vector4(200, 566, 180, 466))
    table.insert(ranges, Vector4(-566, -200, 180, 466))
    table.insert(ranges, Vector4(-566, -200, -466, -180))
    table.insert(ranges, Vector4(200, 566, -466, -180))
    table.insert(ranges, Vector4(-200, 200, -180, 180))

    LuaResManager:loadRes(
        "Gacha",
        "mapCir",
        AsyncUI.action(function(_prefab)
            self.go_mapDir = newObject(_prefab)
            self.go_mapDir:SetActive(false)
            self.go_mapDir.transform:SetParent(self.transform)
        end, true, false)
    )

    for i = 1, 5 do
        local go = newObject(self.go_mapDir)
        go.transform:SetParent(self.rect_map)
        go.transform.localScale = Vector3(1, 1, 1)
        self.go_mapDir.transform.localPosition = Vector3.zero
        go.transform:GetComponent("RectTransform").localPosition = Vector3(math.random(ranges[i].x, ranges[i].y), math.random(ranges[i].z, ranges[i].w), 0)
        local mapCir = MapCir:SetItem(go)
        local size = math.random(150, 300)
        table.insert(self.go_mapDirs, mapCir)
        go:SetActive(false)
    end

    if self.coroutine2 ~= nil then
        coroutine.stop(self.coroutine2)
        self.continue2 = nil
    end
    self.continue2 =
        coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(1) then return end
            self.isFinishEnter = true
        end, true, false),
        self.transform
    )

    end)
end

function GachaControllerLayer:UpdatePos(mapPos)
    self:CheckWarning(mapPos)
    local x = (mapPos.x * 10) / 10.0
    local y = (mapPos.y * 10) / 10.0
    self.Npos1.text = "" .. x
    self.Spos1.text = "" .. y

    self.Npos2_1.text = "" .. x
    self.Spos2_2.text = "" .. y

    self.Lpos.text = "" .. x
    self.Rpos.text = "" .. y
end

function GachaControllerLayer:UpdateSl()
    --变长
    if self.sl_length_dir == 0 then
        self.sl_length = self.sl_length + self.sl_length_spd
        if self.sl_length >= self.sl_length_max then
            self.sl_length_dir = 1
            self.sl_length = self.sl_length_max
        end
        self.sl.fillAmount = self.sl_length
    end
    --变短
    if self.sl_length_dir == 1 then
        self.sl_length = self.sl_length - self.sl_length_spd
        if self.sl_length <= self.sl_length_min then
            self.sl_length_dir = 0
            self.sl_length = self.sl_length_min
        end
        self.sl.fillAmount = self.sl_length
    end
end

function GachaControllerLayer:ShowLunpan()
    if self.isshowlunpan then
        self.lunpananim:SetInteger("state", 2)
        self.lunpananim.enabled = false
        self.lunpananim:Update(0)

        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.lunpananim.enabled = true
                end, true, false)
            )
        ):Play()

        self.isshowlunpan = false
        self.GSInfo:Show(false)
    else
        SeManager.Instance:PlaySe("gacha_lunpan")

        self.lunpananim:SetInteger("state", 1)
        self.lunpananim.enabled = false
        self.lunpananim:Update(0)

        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.lunpananim.enabled = true
                end, true, false)
            )
        ):Play()

        self.isshowlunpan = true
    end
end

function GachaControllerLayer:CloseLunpan()
    self.lunpananim:SetInteger("state", 2)
    self.lunpananim.enabled = false
    self.lunpananim:Update(0)

    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.lunpananim.enabled = true
            end, true, false)
        )
    ):Play()

    self.isshowlunpan = false
    self.GSInfo:Show(false)
end

function GachaControllerLayer:CheckWarning(mapPos)
    self.pTick = Time.deltaTime + self.pTick
    if self.pTick > self.PressThreshold then
        self.pTick = 0

        self.sl_length_spd = 0.005
        self.sl_length_min = 0.1
        self.sl_length_max = 0.2

        local isFind = false
        for k, v in pairs(self.go_mapDirs) do
            local type = v:GetDisType(mapPos)
            if type > -1 then
                self.IsWarning = true
                self.NowmapPos = v
                isFind = true
                if not self.isenter then
                    self.anim:SetInteger("state", 7)
                    self.anim.enabled = false
                    self.anim:Update(0)
                    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                self.anim.enabled = true
                            end, true, false)
                        )
                    ):Play()
                    self.transform:DOScaleZ(1, 0):SetDelay(0.4):OnComplete(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                self.anim:SetInteger("state", 8)
                                self.anim.enabled = false
                                self.anim:Update(0)
                                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                    funcToTweenAction(
                                        AsyncUI.action(function()
                                            self.anim.enabled = true
                                        end, true, false)
                                    )
                                ):Play()
                            end, true, false)
                        )
                    )
                end
                self.isenter = true
                -- self.anim:SetBool("isenter", true);
                v.gameObject:SetActive(true)

                if type == 0 then
                    self.sl_length_spd = 0.018
                    self.sl_length_min = math.random(0.28, 0.32)
                    self.sl_length_max = math.random(0.38, 0.42)
                elseif type == 1 then
                    self.sl_length_spd = 0.016
                    self.sl_length_min = math.random(0.48, 0.52)
                    self.sl_length_max = math.random(0.58, 0.62)
                elseif type == 2 then
                    self.sl_length_spd = 0.014
                    self.sl_length_min = math.random(0.68, 0.72)
                    self.l_length_max = math.random(0.78, 0.82)
                elseif type == 3 then
                    self.IsChange = true
                    self.sl_length_spd = 0.012
                    if not self.isSearched then
                        self.sl_length_min = math.random(0.88, 0.92)
                        self.sl_length_max = 1
                        self.isSearched = true
                        self.anim:SetInteger("state", 6)
                        self.anim.enabled = false
                        self.anim:Update(0)
                        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                            funcToTweenAction(
                                AsyncUI.action(function()
                                    self.anim.enabled = true
                                end, true, false)
                            )
                        ):Play()
                        self.transform:DOScaleZ(1, 0):SetDelay(1.2):OnComplete(
                            funcToTweenAction(
                                AsyncUI.action(function()
                                    self.sl_length_dir = 0
                                    self.sl_length = 0
                                    self.sl_length_min = 0.1
                                    self.sl_length_max = 0.2
                                    self.sl_length_spd = 0.005
                                    v:MakeLock(mapPos, tonumber(self.Npos1.text), tonumber(self.Spos1.text))
                                    self.GSInfo:SetInfo(v)
                                    self.transform:DOScaleZ(1, 0):SetDelay(0.4):OnComplete(
                                        funcToTweenAction(
                                            AsyncUI.action(function()
                                                self.anim:SetInteger("state", 5)
                                                self.anim.enabled = false
                                                self.anim:Update(0)
                                                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                                    funcToTweenAction(
                                                        AsyncUI.action(function()
                                                            self.anim.enabled = true
                                                            self.isSearched = false
                                                            self.IsChange = false
                                                        end, true, false)
                                                    )
                                                ):Play()
                                            end, true, false)
                                        )
                                    )
                                end, true, false)
                            )
                        )
                    end
                end
                break
            end
        end

        if not isFind then
            for k, v in pairs(self.go_mapDirs) do
                if not v.IsLock then
                    v.gameObject:SetActive(false)
                end
            end
        end
    end

    if self.NowmapPos ~= nil and self.NowmapPos:GetDisType(mapPos) == -1 and self.isenter then
        self.anim:SetInteger("state", 2)
        self.anim.enabled = false
        self.anim:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.anim.enabled = true
                end, true, false)
            )
        ):Play()
        self.ismove = true
        self.isenter = false
        self.IsWarning = false
    end
end

function GachaControllerLayer:onUpdate(_go)
    if LG.GB.LockUINum > 0 then
        return
    end

    if self.go_GachaPos == nil or not (self.go_GachaPos.activeSelf) then
        return
    end
    if not (self.isFinishEnter) then
        return
    end

    if self.IsChange then
        return
    end

    self:UpdateSl()

    -- if self.isSearched then
    --     return;
    -- end

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.movepos = self.rect_map.localPosition - UnityEngine.Input.mousePosition
        self.OldPos = self.rect_map.localPosition

        if not self.ismove then
            self.ismove = true
            self.anim:SetInteger("state", 2)
            self.anim.enabled = false
            self.anim:Update(0)
            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.anim.enabled = true
                    end, true, false)
                )
            ):Play()
        end
    end

    --鼠标抬起
    if UnityEngine.Input.GetMouseButtonUp(0) then
        if not (self.isshowlunpan) and not (self.startGacha) then
            for i, v in ipairs(self.go_mapDirs) do
                if v:GetDisType(self.rect_map.localPosition) == 4 then
                    -- self.GB.Es:SetActive(false);
                    self.GSInfo:SetInfo(v)
                    self.rect_map.transform:DOLocalMove(v.rect3, 0.2, false):AppendCallback(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                self.anim:SetInteger("state", 3)
                                self.anim.enabled = false
                                self.anim:Update(0)
                                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                    funcToTweenAction(
                                        AsyncUI.action(function()
                                            self.anim.enabled = true
                                        end, true, false)
                                    )
                                ):Play()
                                self.GB.Es:SetActive(true)
                                self.GSInfo:Show(true)
                            end, true, false)
                        )
                    ):Play()
                end
            end
        end

        if not (self.IsChange) and not (self.isSearched) and self.ismove then
            self.anim:SetInteger("state", 3)
            self.anim.enabled = false
            self.anim:Update(0)
            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.anim.enabled = true
                    end, true, false)
                )
            ):Play()
        end

        self.ismove = false
    end

    --按下移动
    if UnityEngine.Input.GetMouseButton(0) then
        --记录鼠标按下的位置
        local p = UnityEngine.Input.mousePosition + self.movepos
        if self.isshowlunpan then
            local ww = UnityEngine.Screen.width
            local move = p.y - self.OldPos.y
            if UnityEngine.Input.mousePosition.x > ww / 6 and UnityEngine.Input.mousePosition.x < ww / 6 * 5 then
                -- p = UnityEngine.Input.mousePosition + self.movepos
            elseif UnityEngine.Input.mousePosition.x <= ww / 6 then
                self.lunpanL.transform.eulerAngles = Vector3.forward * move
                p.x = move * 0.5 + p.x
                p.y = self.OldPos.y
            elseif UnityEngine.Input.mousePosition.x >= ww / 6 * 5 then
                self.lunpanR.transform.eulerAngles = Vector3.forward * move
                p.y = move * 0.5 + p.y
                p.x = self.OldPos.x
            end
        else
            p = UnityEngine.Input.mousePosition + self.movepos
        end

        local screenwidth = UnityEngine.Screen.width
        local screenheight = UnityEngine.Screen.height

        local pct = screenwidth / screenheight
        local org_pct = pct
        local num = 900

        local width = pct * 720
        local tmp = (width - 1280) / 2.0
        num = 900 - tmp

        if p.x < -1 * num then
            p.x = -1 * num
        end
        if p.x > num then
            p.x = num
        end
        if p.y < -750 then
            p.y = -750
        end
        if p.y > 750 then
            p.y = 750
        end

        p.x = tonumber(string.format("%.1f", p.x))
        p.y = tonumber(string.format("%.1f", p.y))

        self:UpdatePos(p)

        self.rect_map.localPosition = p
        self.rect_mapLine.localPosition = Vector2(p.x * 0.2, -1.2)

        self.GSInfo:Show(false)
    end
end

---------------------------------------------------------------------------抽卡部分
---------------------------------------------------------------------------抽卡部分
---------------------------------------------------------------------------抽卡部分

function GachaControllerLayer:ShowMe()
    self.gameObject:SetActive(true)
end
function GachaControllerLayer:HideMe()
    self.gameObject:SetActive(false)
end

--单抽/10抽
function GachaControllerLayer:OnMakeGachaClick(num, isRetry)
    return AsyncUI.run(function()
    self.gachaType = num

    local cfg = self.CardPoolDic:getCfgWithId(self.poolIndex)

    local tokens = cfg.Tokens
    if self.gachaType == 1 then
        tokens = cfg.Tokens1
    elseif self.gachaType == 10 then
        tokens = cfg.Tokens10
    end

    if GBIns:isTutoEnd("Chest") then
        --if not (self.IsSale) then
        local PJO = self.CardPoolDic:getCfgWithId(self.poolIndex)
        if self.gachaType == 1 then
            local isSaleCostEnable = false
            local SaleCost1 = PJO.SaleCost1
            if SaleCost1 ~= nil and #SaleCost1 ~= 0 then
                local sc1id = SaleCost1[1].id
                local sc1count = SaleCost1[1].count
                local mySaleCount = GBIns:getItemCountById(sc1id)
                if mySaleCount < sc1count then
                    isSaleCostEnable = false
                else
                    isSaleCostEnable = true
                end
            end
            if isSaleCostEnable == false and PJO.purchaseID ~= nil then
                local payCfg = PurchaseConfig.instance():getItemCfgWithId(PJO.purchaseID)
                GBIns:buyRMBItem(
                    PJO.purchaseID,
                    AsyncUI.action(function()
                    end, true, false)
                )
                --bi:refreshCurrencyCount("JPY", payCfg.cost_pay)
                --self.makeGacha1Btn:GetComponent("JButton"):SetOnClickLuaCallback(function()
                -- coroutine.start(function()
                --     coroutine.wait(5)
                --     EventDispatcher.instance():dispatchEvent("onPayRefeshUI")
                -- end)
                --end)
                return
            end
            if isSaleCostEnable == false then
                local isMoneyEnable = false
                if #PJO.Cost1 > 0 then
                    local costId = PJO.Cost1[1].id
                    local cost = PJO.Cost1[1].count
                    isMoneyEnable = GBIns:isItemEnough(costId, cost)
                end
                if isMoneyEnable == false then
                    -- PopBox:ShowPopID(20053)
                    return
                end
            end
        elseif self.gachaType == 10 then
            --[[local costId = PJO.Cost10[1].id
                if self.Gacha10Price > GBIns:getItemCountById(costId) and GBIns:isTutoEnd('Chest')  then
                    PopBox:ShowPopID(20053)
                    return
                end]]
            local isSaleCostEnable = false
            local SaleCost1 = PJO.SaleCost10
            if SaleCost1 ~= nil and #SaleCost1 ~= 0 then
                self.makeGacha10Btn.gameObject:SetActive(true)
                for k, v in pairs(SaleCost1) do
                    local ucount = GBIns:getItemCountById(v.id)
                    local id = v.id
                    local count = v.count
                    if count <= ucount then
                        isSaleCostEnable = true
                        break
                    end
                end
            end

            if isSaleCostEnable == false then
                local isMoneyEnable = true
                local costId = PJO.Cost10[1].id
                local cost = PJO.Cost10[1].count
                isMoneyEnable = GBIns:isItemEnough(costId, cost)

                if isMoneyEnable == false then
                    -- PopBox:ShowPopID(20053)
                    return
                end
            end
        end
    --end
    end

    self:HideMe()
    AsyncUI.new(GachaSearchAnim, cfg, self.gachaType, self.parentTransform, AsyncUI.action(function()
            self:ShowMe()

            for k, v in pairs(GBIns.condGiftFlag) do
                if v == true then
                    DD:openCondGiftBox(k)
                    break
                end
            end

            self.gacha_anim:SetInteger("state", 1)
            self.gacha_anim.enabled = false
            self.gacha_anim:Update(0)
            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.gacha_anim.enabled = true
                    end, true, false)
                )
            ):Play()

            self:RefeshPoolTag()
            --self:MakeSelect(self.select_index)

            if table.indexOf(self.poolIdArr, self.select_index) == nil then
                self:MakeSelect(self.poolIdArr[1])
            else
                self:MakeSelect(self.select_index)
            end
        end, true, false), self.onAllfinish, AsyncUI.action(function()
            self:OnMakeGachaClick(num, true)
         --retry
        end, true, false), isRetry)

    --print( 'tokens:'..tokens )
    --[[
    self.Cur2:SetTitle(tokens)
    self.Cur3:SetTitle(tokens)
    self.Cur2:RefeshTitle()
    self.Cur2:ShowAddBtn(false)
    self.Cur3:RefeshTitle()
    self.Cur3:ShowAddBtn(false)
    
    self:Changgetosearch()
    ]]

    end)
end

--开始抽卡抽卡
function GachaControllerLayer:MakeGacha()
    -- if #GBIns:getHeroList() >= 200 then
    --     PopBox:ShowPopID(20051);
    --     return;
    -- end
    -- if #GBIns:getDressList() >= 200 then
    --     PopBox:ShowPopID(20052);
    --     return;
    -- end

    self.NowmapPos = nil

    if not self.IsSale then
        local PJO = self.CardPoolDic:getCfgWithId(self.poolIndex)
        if self.gachaType == 1 then
            local costId = PJO.Cost1[1].id
            if self.Gacha1Price > GBIns:getItemCountById(costId) then
                PopBox:ShowPopID(20053)
                return
            end
        elseif self.gachaType == 10 then
            local costId = PJO.Cost10[1].id
            if self.Gacha10Price > GBIns:getItemCountById(costId) then
            --PopBox:ShowPopID(20053)
            --return
            end
        end
    end

    if self.isshowlunpan then
        self:ShowLunpan()
    end

    self.startGacha = true
    local pool = self.poolIndex
    GBLua.Instance():gacha(
        {type = self.gachaType, pool = pool},
        AsyncUI.action(function(obj)
            self.searchTitleGo:SetActive(true)
            self.gachaResult = obj.rewards

            --动态卡池概率的变化
            self.old_dynamic_num = obj.old_dynamic_num
            self.new_dynamic_num = obj.new_dynamic_num

            self.herolist = {}
            self.dresslist = {}
            for i, v in ipairs(self.gachaResult) do
                if v < 20000 then
                    local id = v
                    if id > 10000 then
                        table.insert(self.herolist, id)
                    else
                        local itJo = self.ItemJoDic:getItemCfgWithId(id)
                        local hJo = self.UnitJoDic:getCfgWithId(itJo.value)
                        table.insert(self.herolist, hJo.id)
                    end
                end
            end

            for i, v in ipairs(obj.dress) do
                local dress = GBIns:getDressById(v.id)
                table.insert(self.dresslist, dress)
            end

            if obj.ex_rewards ~= nil then
                self.exRewards = {}
                for k, v in pairs(obj.ex_rewards) do
                    self.exRewards.itemId = tonumber(k)
                    self.exRewards.count = tonumber(v)
                end
            end

            self:Gogacha()
        end, true, false),
        AsyncUI.action(function(msg)
            logError("失败")
        end, true, false)
    )
end

function GachaControllerLayer:Gogacha()
    self.GSInfo:Show(false)

    self:RefeshTitle()

    self:SetSale()

    self.gachaIndex = 0

    if #self.Tws ~= 0 then
        for i, v in ipairs(self.Tws) do
            v:Kill()
        end
    end
    self.Tws = {}

    if self.gachaType == 1 then
        SeManager.Instance:PlaySkillSe("ui_gacha_1")

        self.gachaSearchItems[1].transform.localPosition = self.gachaSearchItems_oldPos[1] - self.rect_map.localPosition / self.map_scale1
        self:ShowGachaItem(1)
    else
        SeManager.Instance:PlaySkillSe("ui_gacha_10")

        for i = 1, #self.gachaSearchItems do
            self.gachaSearchItems[i].transform.localPosition = self.gachaSearchItems_oldPos[i] - self.rect_map.localPosition / self.map_scale1
            self:ShowGachaItem(i)
        end
    end

    for k, v in pairs(self.go_mapDirs) do
        v.gameObject:SetActive(false)
    end

    self.rect_map.pivot = Vector2(0.5, 0.5)
    self.rect_map.localEulerAngles = Vector3(0, 0, 0)
    self.rect_map.localScale = Vector3(self.map_scale1, self.map_scale1, 1)

    local pos_x = self.rect_map.localPosition.x
    local pos_y = self.rect_map.localPosition.y

    local img_w = self.rect_map.sizeDelta.x * self.map_scale1
    local img_h = self.rect_map.sizeDelta.y * self.map_scale1

    local pivot_x = (img_w / 2 - pos_x) / img_w
    local pivot_y = (img_h / 2 - pos_y) / img_h

    self.rect_map.pivot = Vector2(pivot_x, pivot_y)

    local new_pos_x = (0.5 - pivot_x) * img_w
    local new_pos_y = (0.5 - pivot_y) * img_h
    -- self.rect_map.localPosition = self.rect_map.localPosition - Vector2(new_pos_x, new_pos_y);
    self.rect_map.localPosition = Vector3.zero

    local tw = self.rect_map:DOScale(Vector3(1, 1, 1), 0.067):SetEase(Ease.OutQuad)
    table.insert(self.Tws, tw)
    local tw = self.rect_map:DOScale(Vector3(self.map_scale2 * 0.9, self.map_scale2 * 0.9, 1), 1.43):SetEase(Ease.OutQuad):SetDelay(0.067)
    table.insert(self.Tws, tw)

    local tw = self.rect_map:DOScale(Vector3(self.map_scale2 * 0.9, self.map_scale2, 1), 0.83):SetEase(Ease.OutQuad):SetDelay(1.5)
    table.insert(self.Tws, tw)
    local tw = self.rect_map:DOLocalRotate(Vector3(0, 0, -50), 1.5):SetEase(Ease.Linear)
    table.insert(self.Tws, tw)
    local tw = self.rect_map:DOLocalRotate(Vector3(60, 0, -50), 0.833):SetEase(Ease.OutQuad):SetDelay(1.167)
    table.insert(self.Tws, tw)

    self.anim:SetInteger("state", 4)

    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim.enabled = true
            end, true, false)
        )
    ):Play()

    self.IsChange = true

    self.CanSkip = true

    self.gachaIndex = 0

    self.makeGachaBtn.gameObject:SetActive(false)
    self.skipBtn.gameObject:SetActive(true)

    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(1.5):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:MakeGachaDelay_eff()
            end, true, false)
        )
    )
    table.insert(self.Tws, tw)
end

function GachaControllerLayer:ShowGachaItem(i)
    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(0.3 + 0.15 * i):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.gachaSearchItems[i]:Show(3)
            end, true, false)
        )
    )
    table.insert(self.Tws, tw)
end

function GachaControllerLayer:MakeGachaDelay_eff()
    local delay = 0.5
    local delayAdd = 0
    for i = 1, self.gachaType, 1 do
        local rare = 3
        local Gr = self.gachaResult[i]
        if Gr > 10000 and Gr < 20000 then
            local hJo = self.UnitJoDic:getCfgWithId(Gr)
            rare = hJo.rarity
        end

        if Gr > 20000 then
            local dress = GBIns:getDressById(Gr)
            local djo = self.DressJoDic:getDressById(dress.did)
            rare = djo.rarity
        end

        local addtime_after = 0.25
        local delayAdd = 0.5

        local addtime_before = 0
        local ii = i + 1
        if ii < 10 then
            local rare2 = 3
            local Gr2 = self.gachaResult[i]
            if Gr2 > 10000 and Gr2 < 20000 then
                local hJo = self.UnitJoDic:getCfgWithId(Gr)
                rare2 = hJo.rarity
            end

            if Gr2 > 20000 then
                local dress = GBIns:getDressById(Gr)
                local djo = self.DressJoDic:getDressById(dress.did)
                rare = djo.rarity
            end
        end

        delay = addtime_before + delay
        self:ShowFinal(i, delay, rare)
        delay = addtime_after + delay
    end

    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(delay + delayAdd + 0.5):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:MakeGachaDelay(0)
            end, true, false)
        )
    )

    table.insert(self.Tws, tw)
end

function GachaControllerLayer:ShowFinal(index, delay, rare)
    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(delay):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.gachaSearchItems[index]:CloseFinal(rare)

                --OnShowGachaList
            end, true, false)
        )
    )
    table.insert(self.Tws, tw)
end

function GachaControllerLayer:MakeGachaDelay(delay)
    if self.gachaType == 1 then
        if self.gachaIndex >= 1 then
            self:ShowGachaList()
            return
        end
    end
    if self.gachaType == 10 then
        if self.gachaIndex >= 10 then
            self:ShowGachaList()
            return
        end
    end

    self.gachaIndex = self.gachaIndex + 1

    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(delay):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.go_GachaPos:SetActive(false)
                self:Hide(true)
                self.GachaResultController:SetInfo(self.gachaResult[self.gachaIndex])
            end, true, false)
        )
    )
    table.insert(self.Tws, tw)
end

function GachaControllerLayer:OnSkipClick()
    VoiceManager.Instance:Stop()
    -- CanSkip = false;
    self.go_GachaPos:SetActive(false)
    SeManager.Instance:StopSkillSe()
    self:ShowGachaList()
end

function GachaControllerLayer:ShowGachaList()
    if #self.Tws ~= 0 then
        for i, v in ipairs(self.Tws) do
            v:Kill()
        end
    end
    self.Tws = {}

    self:Hide(false)
    self.CanSkip = false

    SeManager.Instance:PlaySe("gacha_result")

    --单抽
    if self.gachaType == 1 then
        self.tr_grids.localPosition = Vector3(523, 260, 0)
    end
    --10连
    if self.gachaType == 10 then
        self.tr_grids.localPosition = Vector3(35, 258, 0)
    end

    for k, v in pairs(self.gcItems) do
        v.gameObject:SetActive(false)
    end

    for i = 1, self.gachaType do
        local Gr = self.gachaResult[i]
        self.gcItems[i]:SetItem(
            self.gcItems[i].transform,
            Gr,
            AsyncUI.action(function(_gci)
                --logError("显示详情")
                self:ShowHeroOrDressInfo(_gci)
            end, true, false)
        )
    end

    self.go_gachaCardList:SetActive(true)
    self.AgainGachaBtn.gameObject:SetActive(true)
    self.backBtn3.position = self.btnOrgPos
    local cfg = CardPoolDic.instance():getCfgWithId(self.poolIndex)
    if not string.IsNullOrEmpty(cfg.enable_times) and GBIns:getPoolCountById(cfg.id) >= tonumber(cfg.enable_times) then
        self.AgainGachaBtn.gameObject:SetActive(false)
        self.backBtn3.position = self.btnCenterPos
    end

    if self.exRewards ~= nil and self.exRewards.itemId ~= nil then
        local curItem = self.Cur3:getCurItemByItemid(self.exRewards.itemId)
        if curItem then
            self.exRewardsGo:SetActive(true)
            self.exRewardsGo.transform:SetParent(curItem.transform)
            self.exRewardsGo.transform.localPosition = Vector3(0, -46, 0)
            self.exRewardsGo.transform.localScale = Vector3(1, 1, 1)
            self.exRewardsNum.text = "" .. self.exRewards.count
        else
            self.exRewardsGo:SetActive(false)
        end
        self.exRewards = nil
    else
        self.exRewardsGo:SetActive(false)
    end

    self.anim_list:SetInteger("state", 1)
    self.anim_list.enabled = false
    self.anim_list:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim_list.enabled = true
                --OnShowGachaList
                EventDispatcher.instance():dispatchEvent("OnShowGachaList")
            end, true, false)
        )
    ):Play()
end

function GachaControllerLayer:Hide(bool)
    if bool then
        -- self.transform.localPosition = Vector3(-100000,0,0);
        self.gameObject:SetActive(false)
    else
        -- self.transform.localPosition = Vector3(0, 0, 0);
        self.gameObject:SetActive(true)
    end

    self:RefeshTitle()
end

--显示详情
function GachaControllerLayer:ShowHeroOrDressInfo(_gci)
    return AsyncUI.run(function()
    AsyncUI.deferHide(function() self.gameObject:SetActive(false) end)
    if _gci.ID > 20000 then
        local idx = 1
        local ShowList = {}
        for i, v in ipairs(self.dresslist) do
            table.insert(ShowList, v)
            if _gci.DressID == v.id then
                idx = i
            end
        end

        local ccl =
            AsyncUI.new(DressControllerLayer, getRootPos(), AsyncUI.action(function()
                self.gameObject:SetActive(true)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
        ccl:Show(true)
        ccl:ShowInfo(ShowList, ShowList[idx], idx)
        ccl:onDescClick()
    else
        local idx = 1
        local hlist = {}
        for i, v in ipairs(self.herolist) do
            local hid = v
            table.insert(hlist, hid)
            if _gci.HeroID == hid then
                idx = i
            end
        end

        local ccl =
            AsyncUI.new(CharControllerLayerNew, getRootPos(), hlist, idx, AsyncUI.action(function()
                self.gameObject:SetActive(true)
            end, true, false), AsyncUI.action(function()
                self:onBackHomeBtnClick()
            end, true, false))
    end

    end)
end

function GachaControllerLayer:showHeroInfo()
    local poolCfg = CardPoolDic.instance():getCfgWithId(self.poolIndex)
    if not string.IsNullOrEmpty(poolCfg.up_hero) then
        self.charInfo:show(true, string.split(poolCfg.up_hero, "|"))
    end
end


AsyncUI.install(GachaControllerLayer, "ControllerLayer.GachaControllerLayer", 5, true)
return GachaControllerLayer

local AsyncUI = require("Utils.AsyncUI")
local NewShopControllerLayer = {}

NewShopControllerLayer.__index = NewShopControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local PurchaseDic = require "Config.PurchaseConfig"
local MenuTagItem = import(".MenuTag.MenuTagItem")

local ShopConfig = require "Config.ShopConfig"
local ItemDic = require "Config.ItemDic"
local EventDispatcher = require("Common.EventDispatcher")
local ShopTagConfig = import("Config.ShopTagConfig")
local JunlingPanel = import(".Cash.JunlingPanel")
local GrowUpPanel = import(".Cash.GrowUpPanel")
local MoonCardPanel = import(".Cash.MoonCardPanel")
local LvupFundPanel = import(".Cash.LvupFundPanel")
local StartOffPanel = import(".Cash.StartOffPanel")
local ActiveConfig = import("Config.ActiveConfig")
local PurchaseConfig = import("Config.PurchaseConfig")
local NewShopItem = import(".Shop.NewShopItem")
local ShopItem = import(".Shop.ShopItem")
local SkinShopPanel = import(".Shop.SkinShopPanel")

local ObjectPool = import("Utils.ObjectPool")

function NewShopControllerLayer:New(parentTransform, onfinished, onAllFinish, onLoadFinish, openId, onloadcomplete)
    local self = {}
    setmetatable(self, NewShopControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllFinish = onAllFinish
    self.onLoadFinish = onLoadFinish
    self.openId = openId
    self._uiClass = NewShopControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.NewShopControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllFinish, onLoadFinish, openId), onloadcomplete)
end

function NewShopControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cash/LvUpFundItem",
        "UI/Cash/MoonCardItem",
        "UI/Cash/QiChengItem",
        "UI/Cover/blankborder",
        "UI/Shop/NewShopController"
    }, oncomplete)
end

function NewShopControllerLayer:afterpreload(parentTransform, onfinished, onAllFinish, onLoadFinish, openId)


    self.onfinished = onfinished
    self.onAllfinish = onAllFinish

    -- data
    local goldShopCfg = ShopConfig.instance():getCfgWithId(13)
    self.goldUnlockConds = goldShopCfg.UnlockCond

    self.commonShowList = {}

    LuaResManager:loadRes(
        "Shop",
        "NewShopController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

            if type(onLoadFinish) == "function" then
                onLoadFinish()
            end
        end, true, false)
    )
    local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
    local Items = {2}
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self:RefeshTitle()
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        Items,
        5,
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false),
        true,
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false),
        AsyncUI.action(function()
            self:MakeSelect(4)
        end, true, false)
    )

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

    self.btncashInfo1 = Util.FindChild(self.transform, "btncashInfo1")
    self.btncashInfo1:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBtncashInfo1Ckick()
        end, true, false)
    )
    self.btncashInfo2 = Util.FindChild(self.transform, "btncashInfo2")
    self.btncashInfo2:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBtncashInfo2Ckick()
        end, true, false)
    )
    self.btncashKr = Util.FindChild(self.transform, "btncashKr")
    self.btnprobKr = Util.FindChild(self.transform, "btnprobKr")
    self.krCashInfo = self.transform:Find("krCashInfo").gameObject
    self.btncashKr:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.krCashInfo:SetActive(true)
        end, true, false)
    )
    self.btnprobKr:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            UnityEngine.Application.OpenURL("https://m.cafe.naver.com/kingsense/13749")
        end, true, false)
    )
    self.krCashInfo.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.krCashInfo:SetActive(false)
        end, true, false)
    )

    self.btncashKr.gameObject:SetActive(false)
    self.btnprobKr.gameObject:SetActive(false)
    self.btncashInfo1.gameObject:SetActive(false)
    self.btncashInfo2.gameObject:SetActive(false)
    self.Info1_ios = Util.FindChild(self.transform, "Info1_ios").gameObject
    self.Info1_android = Util.FindChild(self.transform, "Info1_android").gameObject
    self.Info2 = Util.FindChild(self.transform, "Info2").gameObject
    self.Info1_ios:SetActive(false)
    self.Info1_android:SetActive(false)
    self.Info2:SetActive(false)
    self.Info1_ios.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBtnClosecashInfo1IosCkick()
        end, true, false)
    )
    self.Info1_android.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBtnClosecashInfo1AndroidCkick()
        end, true, false)
    )
    self.Info2.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBtnClosecashInfo2Ckick()
        end, true, false)
    )

    self.TopTime = Util.FindChild(self.transform, "time"):GetComponent("Text")
    self.RefeshShopBtn = Util.FindChild(self.transform, "RefeshBtn")
    self.refreshJBtn = self.RefeshShopBtn:GetComponent("JButton")
    self.refreshJBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnRefeshShopClick()
        end, true, false)
    )
    self.White = Util.FindChild(self.RefeshShopBtn, "white").gameObject
    self.Img_refeshNum = Util.FindChild(self.RefeshShopBtn, "t"):GetComponent("Text")
    self.Img_refeshIcon = Util.FindChild(self.RefeshShopBtn, "icon"):GetComponent("Image")
    self.Tex_ShengYuNum = Util.FindChild(self.RefeshShopBtn, "tt"):GetComponent("Text")

    self.goRechargeItem = self.transform:Find("RechargeShop/Shop/Mask/List/ShopItem").gameObject

    -- 通用
    self.uiPanel1 = self.transform:Find("CommonShop").gameObject
    self.commonContent = self.uiPanel1.transform:Find("Mask/List")
    self.commonItems = {}
    self.goCommonItem = self.uiPanel1.transform:Find("Mask/List/commonItem").gameObject
    local ci = NewShopItem:New(self.goCommonItem.transform, handler(self, self.OnShopItemClick))
    self.goCommonItem:SetActive(false)
    table.insert(self.commonItems, ci)

    -- self.commonSCView = self.uiPanel1:GetComponent("SuperScrollViewController");
    -- self.commonSCView:NewScroll(self.goCommonItem, 0, function(Tr_item, _ItemId)
    --     self:onRefreshCommonShop(Tr_item, _ItemId + 1)
    -- end)
    -- 君临
    -- 原君临结构被废弃，客户端直接会把君临拆成多个top tag。
    -- self.JLPanel = JunlingPanel:New(self.transform:Find("Junling"), ActiveConfig:getJunlinCfg())
    self.uiPanel2 = self.transform:Find("Junling").gameObject
    -- 皮肤
    self.uiPanel3 = self.transform:Find("SkinShop").gameObject
    self.SkinPanel = SkinShopPanel:New(self.transform:Find("SkinShop"), self)
    -- 月卡
    self.moonCardPanel = AsyncUI.new(MoonCardPanel, self.transform:Find("MoonCard"))
    self.uiPanel4 = self.moonCardPanel.gameObject
    -- 成长礼包
    self.growPanel = GrowUpPanel:New(self.transform:Find("ChengZhang"))
    self.uiPanel5 = self.growPanel.gameObject
    --充值
    self.uiPanel6 = self.transform:Find("RechargeShop").gameObject
    self.rechargeSCView = self.uiPanel6.transform:Find("Shop"):GetComponent("SuperScrollViewController")
    self.rechargeSCView:NewScroll(
        self.goRechargeItem,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshShop(Tr_item, _ItemId + 1)
        end, true, false)
    )
    -- 启程补给
    self.startPanel = AsyncUI.new(StartOffPanel, self.transform:Find("QiCheng"))
    self.uiPanel7 = self.startPanel.gameObject
    -- 成长基金
    self.lvFundPanel = AsyncUI.new(LvupFundPanel, self.transform:Find("LvUpFund"))
    self.uiPanel8 = self.lvFundPanel.gameObject

    local bigTagRoot = self.transform:Find("botShopTags")
    local bigTagItem = bigTagRoot:Find("ShopTag").gameObject
    self.subTagRoot = self.transform:Find("topTags")
    self.subTagRoot.gameObject:SetActive(true)
    local subTagItem = self.subTagRoot:Find("tag").gameObject
    self.subTagPool = ObjectPool:New(subTagItem, 10, self.subTagRoot, 5)

    self.bigTags = {}
    self.subTags = {}

    self.shopCfgs = {}
    for k, tagCfg in pairs(ShopTagConfig.instance().cfgs) do
        local shopIdArr = string.split(tagCfg.shopid, "|")
        local openArr = {}
        for i, shopid in pairs(shopIdArr) do
            local cfg = ShopConfig.instance():getCfgWithId(shopid)
            local go = true
            if shopid == 13 then
                if GBIns:getBuildingByBid(107)==nil then
                    go = false
                end
            end
            if cfg ~= nil and cfg.show == 1 and go then
                local isOpen = true
                if not string.IsNullOrEmpty(cfg.close) then
                    local openTime = 0
                    local now = GBIns:GetServerTime()
                    local timeZoneD = GBIns.timeZoneD
                    if not string.IsNullOrEmpty(cfg.open) then
                        local openArr = {}
                        for num in string.gmatch(cfg.open, "%d+") do
                            table.insert(openArr, tonumber(num))
                        end

                        openTime =
                            os.time(
                            {
                                day = tonumber(openArr[3]) or 1,
                                month = tonumber(openArr[2]) or 1,
                                year = tonumber(openArr[1]) or 1970,
                                hour = tonumber(openArr[4]) or 0,
                                minute = tonumber(openArr[5]) or 0,
                                second = tonumber(openArr[6]) or 0
                            }
                        ) - timeZoneD
                    end
                    local closeArr = {}
                    for num in string.gmatch(cfg.close, "%d+") do
                        table.insert(closeArr, tonumber(num))
                    end
                    local closeTime =
                        os.time(
                        {
                            day = tonumber(closeArr[3]) or 1,
                            month = tonumber(closeArr[2]) or 1,
                            year = tonumber(closeArr[1]) or 1970,
                            hour = tonumber(closeArr[4]) or 0,
                            minute = tonumber(closeArr[5]) or 0,
                            second = tonumber(closeArr[6]) or 0
                        }
                    ) - timeZoneD

                    if now < openTime or now > closeTime then
                        isOpen = false
                    end
                end
                if cfg.show and isOpen then
                    local doInsert = true
                    if cfg.ui_type == 1 then
                        if cfg.id == 17 then
                            if not ActiveConfig.checkTowerShopOpen() then
                                doInsert = false
                            end
                        elseif cfg.id == 16 then
                            if not ActiveConfig.checkPvpShopOpen() then
                                doInsert = false
                            end
                        end
                    elseif cfg.ui_type == 7 then
                        --启程补给
                        local QiChengDic = ActiveConfig:getQichengCfg()
                        if not QiChengDic then
                            doInsert = false
                        else
                            if QiChengDic[1].par == "server" then
                                if GBIns.server_days > #QiChengDic then
                                    doInsert = false
                                end
                            elseif QiChengDic[1].par == "reg" then
                                if GBIns.reg_days > #QiChengDic then
                                    doInsert = false
                                end
                            end
                        end
                    elseif cfg.ui_type == 2 then
                        --君临福利
                        doInsert = false
                        local list = ActiveConfig:getJunlinCfg()
                        self.JLDatas = {}
                        local index = 20000
                        for k, v in pairs(list) do
                            local tempCfg = {
                                id = tonumber(v.id) + 20000,
                                name = v.title,
                                isJL = true,
                                en_name = v.title_en or "",
                                reset_times = 0,
                                ui_type = 1,
                                show_rule = 1,
                                show_token = cfg.show_token,
                                show_chancerate = 1
                            }
                            self.JLDatas["JL" .. tempCfg.id] = v.list
                            table.insert(openArr, tempCfg)
                            index = index + 1
                        end
                    end
                    if doInsert then
                        table.insert(openArr, cfg)
                    end
                end
            end
        end
        if #openArr > 0 then
            local go = newObject(bigTagItem)
            go.transform:SetParent(bigTagRoot)
            go.transform.localScale = Vector3(1, 1, 1)
            go:SetActive(true)
            local bigTag = MenuTagItem:setNewShop(go, openArr, tagCfg, handler(self, self.openBigTag))
            table.insert(self.bigTags, bigTag)
        end
    end

    for i = 1, 8 do
        self["uiPanel" .. i]:SetActive(false)
    end

    if openId ~= nil then
        if not self:MakeSelect(openId) then
            self:openBigTag(self.bigTags[1])
        end
    elseif #self.bigTags > 0 then
        self:openBigTag(self.bigTags[1])
    end

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.refreshShop))

    self:Show(true)
    return self

end

function NewShopControllerLayer:MakeSelect(shopid)
    for k, v in pairs(self.bigTags) do
        local subCfgs = v.subShopCfg
        for _k, cfg in pairs(subCfgs) do
            if cfg.id == shopid then
                self:openBigTag(v, shopid)
                return true
            end
        end
    end
    return false
end

function NewShopControllerLayer:openBigTag(bigTag, defaultId)
    for k, v in pairs(self.bigTags) do
        v:MakeSelected(false)
        v:checkNewShopRedPoint()
    end
    bigTag:MakeSelected(true)

    self.subTagPool:RecycleAll()
    table.Clear(self.subTags)
    local subCfgs = bigTag.subShopCfg
    local openIndex = 1
    for k, cfg in pairs(subCfgs) do
        local go = self.subTagPool:Get()
        local subTag = MenuTagItem:setSubShopItem(go, cfg, handler(self, self.openShop))
        subTag.transform:SetAsFirstSibling()
        subTag:showCutLine(k ~= 1)
        table.insert(self.subTags, subTag)
        if cfg.id == defaultId then
            openIndex = k
        end
    end

    -- if #self.subTags == 1 then
    --     self.subTagRoot.gameObject:SetActive(false)
    -- else
    --     self.subTagRoot.gameObject:SetActive(true)
    -- end

    self:openShop(self.subTags[openIndex])
end

function NewShopControllerLayer:onUpdate()
    self:RefeshLeftTime()
end

--ui_type: 显示类型 1：通用， 2：君临， 3：皮肤  4：月卡  5：成长礼包
--6：充值  7：启程  8:成长基金
function NewShopControllerLayer:openShop(subTag)
    for i = 1, 8 do
        self["uiPanel" .. i]:SetActive(false)
    end

    for k, v in pairs(self.subTags) do
        v:MakeSelected(false)
        v:checkSubTagRedPoint()
    end
    subTag:MakeSelected(true)

    local cfg = subTag.shopCfg
    local tokenArr = {1}
    local showLaw = 1
    local showChance = 0
    if cfg ~= nil then
        local uiType = cfg.ui_type or 1
        self.nowShopId = cfg.id
        self["uiPanel" .. uiType]:SetActive(true)
        if uiType == 1 then
            local func = AsyncUI.action(function()
                self:refreshCommonShop(cfg.id)
            end, true, false)
            if self.nowShopId == 17 then
                if GBIns.towerShop == nil then
                    GBIns:getTowerShopInfo(
                        AsyncUI.action(function()
                            func()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false)
                    )
                else
                    func()
                end
            elseif self.nowShopId == 16 then
                if GBIns.ansyPvpShop == nil then
                    GBIns:getAsyPvpShopInfo(
                        AsyncUI.action(function()
                            func()
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false)
                    )
                else
                    func()
                end
            else
                func()
            end
        elseif uiType == 3 then
            self.SkinPanel:refreshShop()
        elseif uiType == 4 then
            self.moonCardPanel:RefeshMoonCard()
        elseif uiType == 5 then
            GBIns:setLvUpPacketTag()
            self.growPanel:RefeshChengzhang()
        elseif uiType == 6 then
            self:refreshShop(self.nowShopId)
        elseif uiType == 7 then
            self.startPanel:RefeshQiCheng()
        elseif uiType == 8 then
            self.lvFundPanel:RefeshLvUpFund()
        end
        if not string.IsNullOrEmpty(cfg.show_token) then
            tokenArr = string.split(cfg.show_token, "|")
            for k, v in pairs(tokenArr) do
                v = tonumber(v)
            end
        end

        showLaw = cfg.show_rule
        showChance = tonumber(cfg.show_chancerate) or 0
    end
    self:showLaw(showLaw, showChance == 1)

    self.Cur:SetTitle(tokenArr)
    self.Cur:RefeshTitle()

    self:refreshResetState(self.nowShopId)
end

function NewShopControllerLayer:showLaw(showRule, showChance)
    if showRule == 1 then
        self.btncashKr.gameObject:SetActive(isBiliBiliChannel())
        self.btncashInfo1.gameObject:SetActive(not isBiliBiliChannel())
        self.btncashInfo2.gameObject:SetActive(not isBiliBiliChannel())
    else
        self.btncashKr.gameObject:SetActive(false)
        self.btncashInfo1.gameObject:SetActive(false)
        self.btncashInfo2.gameObject:SetActive(false)
    end

    if isBiliBiliChannel() and showChance then
        self.btnprobKr.gameObject:SetActive(true)
    else
        self.btnprobKr.gameObject:SetActive(false)
    end
end

function NewShopControllerLayer:refreshShop()
    -- if shopid == nil then
    local shopid = self.nowShopId
    -- end

    self:refreshTitle()

    if shopid < 20000 then
        local SJO = ShopConfig.instance():getCfgWithId(shopid)
        if SJO then
            local uiType = SJO.ui_type
            if uiType == 1 then
                self:refreshCommonShop(shopid)
            elseif uiType == 2 then
            elseif uiType == 3 then
                self.SkinPanel:refreshShop()
            elseif uiType == 4 then
                self.moonCardPanel:ContiRefeshMoonCard()
            elseif uiType == 5 then
                self.growPanel:ContiRefeshChengzhang()
            elseif uiType == 6 then
                self:getShopList(shopid)
                self.rechargeSCView:ContinueScroll(#self.commonShowList)
            elseif uiType == 7 then
                self.startPanel:onPayServerMsg()
            elseif uiType == 8 then
                self.lvFundPanel:onPayServerMsg()
            end
        end
        self:refreshResetState(shopid)
    else
        self:refreshCommonShop(shopid)
    end
end

function NewShopControllerLayer:refreshResetState(id)
    local shopCfg = ShopConfig.instance():getCfgWithId(id)
    if shopCfg == nil or shopCfg.reset_times == 0 or shopCfg.reset_times == nil then
        self.RefeshShopBtn.gameObject:SetActive(false)
        self.TopTime.gameObject:SetActive(false)
        self:SetLeftTime(nil)
    else
        local active = true
        --金币商店特判
        if id == 13 then
            active = self:canGoldShopRefresh()
        end

        self.RefeshShopBtn.gameObject:SetActive(true)
        self.TopTime.gameObject:SetActive(true)
        local resetLimit = GBIns:getShopResetLimit(self.nowShopId)
        local resetTime = GBIns:getShopResetState(self.nowShopId)
        if resetLimit ~= nil and resetTime >= resetLimit then
            self.RefeshShopBtn.gameObject:SetActive(true)
            self.White.gameObject:SetActive(true)
            self.Tex_ShengYuNum.gameObject:SetActive(true)

            self.Img_refeshNum.text = "X ??"
            self.Tex_ShengYuNum.text = GetUITransTex(10194) .. "：<color=#f00>0</color>/" .. resetLimit
        else
            self.RefeshShopBtn.gameObject:SetActive(true)
            self.White.gameObject:SetActive(false or not active)
            self.Tex_ShengYuNum.gameObject:SetActive(true and active)

            local Item1 = shopCfg.ResetCost[resetTime + 1]
            if Item1 and Item1.id ~= nil then
                if (tonumber(Item1.count) or 0) < 10 then
                    self.Img_refeshNum.text = "X 0" .. tostring(Item1.count)
                else
                    self.Img_refeshNum.text = "X " .. tostring(Item1.count)
                end
            else
                self.Img_refeshNum.text = "X 0"
            end
            self.Tex_ShengYuNum.text = GetUITransTex(10194) .. "：<color=#f00>" .. resetLimit - resetTime .. "</color>/" .. resetLimit
        end

        local It = shopCfg.ResetCost[1]
        local It2 = ItemDic.instance():getItemCfgWithId(It.id)
        if It2 and DD.SkillAtlas:ContainsKey(It2.icon) then
            self.Img_refeshIcon.sprite = DD.SkillAtlas:get_Item(It2.icon)
        end

        self:SetLeftTime(shopCfg)
    end
end

function NewShopControllerLayer:canGoldShopRefresh()
    local goods = GBIns:getShop(13)
    for k, data in pairs(goods) do
        local cfg = PurchaseConfig.instance():getItemCfgWithId(data.stock_id)
        local isUnlock = true
        if tonumber(cfg.unlock_type) == 2 then
            if GBIns:IsStageDone(self.goldUnlockConds[k]) then
                isUnlock = false
            end
        end
        if isUnlock then
            if cfg.times == nil or cfg.times == 0 then
                --无购买次数限制
                return true
            else
                local leftTime = cfg.times - data.buy_cnt
                if leftTime > 0 then
                    return true
                end
            end
        end
    end
    return false
end

function NewShopControllerLayer:SetLeftTime(shopItem)
    self.refeshshopItem = shopItem
end

function NewShopControllerLayer:RefeshLeftTime()
    if self.refeshshopItem ~= nil and not self.isRequesting then
        self.LeftTime = -1
        if #self.refeshshopItem.BeginHours > 0 then
            for i = 0, #self.refeshshopItem.BeginHours - 1 do
                local SeverTime = GBIns:getServerDateStamp()
                local sTime = GBIns:GetServerTime()
                local timeZoneD = GBIns.timeZoneD
                local nextTime = os.time({day = os.date("%d", SeverTime), month = os.date("%m", SeverTime), year = os.date("%Y", SeverTime), hour = 12, minute = 0, second = 0}) + 12 * 3600 - timeZoneD
                --最近的下一个刷新时间
                local t = nextTime - sTime
                if self.LeftTime ~= t then
                    self.LeftTime = t
                    if self.LeftTime > 0 then
                        local ts = timestampToDateTime(self.LeftTime)
                        if tonumber(ts.Hour) > 0 then
                            self.TopTime.text = string.format(GetUITransTex(10193), tostring(ts.Hour), tostring(ts.Min))
                        end
                        if tonumber(ts.Hour) == 0 and tonumber(ts.Min) > 0 then
                            self.TopTime.text = string.format(GetUITransTex(10489), tostring(ts.Min), tostring(ts.Sec))
                        end
                        if tonumber(ts.Hour) == 0 and tonumber(ts.Min) == 0 then
                            self.TopTime.text = string.format(GetUITransTex(10490), tostring(ts.Sec))
                        end
                    end
                end

                break
            end
            if self.LeftTime < 0 then
                self.TopTime.text = ""
                self.isRequesting = true
                GBIns:ResetShop(
                    self.nowShopId,
                    AsyncUI.action(function()
                        self.isRequesting = false
                        self:refreshShop(self.nowShopId)
                    end, true, false),
                    AsyncUI.action(function()
                        self.isRequesting = false
                        -- logError("刷新失败")
                    end, true, false)
                )
            end
        end
    end
end

function NewShopControllerLayer:OnRefeshShopClick()
    
    local resetLimit = GBIns:getShopResetLimit(self.nowShopId)
    local resetTime = GBIns:getShopResetState(self.nowShopId)
    --不能刷新了
    if resetTime >= resetLimit then
        PopBox:ShowPopID(20108)
        return
    end

    if self.nowShopId == 13 then
        if not self:canGoldShopRefresh() then
            PopBox:ShowPopID(10898)
            return
        end
    end
    ---钱不够
    local shopItem = ShopConfig.instance():getCfgWithId(self.nowShopId)
    local Item = shopItem.ResetCost[resetTime + 1]
    local IT = ItemDic.instance():getItemCfgWithId(Item.id)
    if IT then
        if not GBIns:isItemEnough(Item.id, Item.count) then
            return
        end
        PopTalkBox:ShowContentWithIdAndItemifno4(
            10022,
            Item.count,
            IT.name,
            "",
            "",
            AsyncUI.action(function()
                GBIns:ResetShop(
                    self.nowShopId,
                    AsyncUI.action(function()
                        self:refreshShop(self.nowShopId)
                    end, true, false),
                    AsyncUI.action(function()
                        -- logError("刷新失败")
                    end, true, false)
                )
            end, true, false)
        )
    end
end

function NewShopControllerLayer:refreshCommonShop(shopId)
    self:getShopList(shopId)
    -- self.commonSCView:ContinueScroll(#self.commonShowList)
    for k, v in pairs(self.commonItems) do
        v.gameObject:SetActive(false)
    end

    local nowItemCount = #self.commonItems
    for id = 1, #self.commonShowList do
        local ci = nil
        if id <= nowItemCount then
            ci = self.commonItems[id]
        else
            ci = self:getNewCommonItem()
        end
        ci.gameObject:SetActive(true)
        self:onRefreshCommonShop(ci, id)
    end
end

function NewShopControllerLayer:getNewCommonItem()
    local go = newObject(self.goCommonItem)
    go.transform:SetParent(self.commonContent)
    go.transform.localScale = Vector3(1, 1, 1)
    local ci = NewShopItem:New(go.transform, handler(self, self.OnShopItemClick))
    table.insert(self.commonItems, ci)
    return ci
end

function NewShopControllerLayer:onRefreshCommonShop(ci, id)
    local unlockCond = nil
    if self.nowShopId == 13 then
        unlockCond = self.goldUnlockConds[id]
    end
    if self.nowShopId < 20000 then
        if self.nowShopId == 17 then
            ci:refreshMeTower(self.commonShowList[id])
            return
        elseif self.nowShopId == 16 then
            ci:refreshMePvp(self.commonShowList[id])
            return
        end
        ci:refreshMe(self.commonShowList[id], unlockCond)
    elseif self.nowShopId > 20000 then
        ci:refreshMeJL(self.commonShowList[id])
    end
end

function NewShopControllerLayer:OnRefeshShop(_transform, ID)
    local mi =
        ShopItem:SetItem(
        _transform,
        self.commonShowList[ID],
        AsyncUI.action(function(_mi)
            self:OnShopItemClick(_mi)
        end, true, false),
        AsyncUI.action(function(_mi)
            self:OnShopBuy(_mi)
        end, true, false)
    )
end

function NewShopControllerLayer:OnShopItemClick(mi)
    self.ItemNow = mi

    ShopBox:ShowContent(
        self.ItemNow.ItemId,
        2,
        AsyncUI.action(function()
            self:OnShopBuy()
        end, true, false)
    )
end

function NewShopControllerLayer:OnShopBuy()
    if not self.ItemNow:checkCanBuy() then
        PopBox:ShowPopID(20055)
        return
    end

    if self.ItemNow.PJO.cost_pay ~= nil then
        GBIns:buyRMBItem(
            self.ItemNow.ItemId,
            AsyncUI.action(function()
            end, true, false)
        )
        return
    end

    local itemid = self.ItemNow.ItemId or self.ItemNow.itemId
    local cfg = PurchaseConfig.instance():getItemCfgWithId(itemid)
    local ItemID = tonumber(cfg.Costs[1].id)
    local IJO = ItemDic.instance():getItemCfgWithId(ItemID)
    if IJO ~= nil then
        local count = GBIns:getItemCountById(ItemID)
        local CostNum = tonumber(cfg.Costs[1].count)
        if count >= CostNum then
            GBIns:buyShopItem(
                self.nowShopId,
                cfg.id,
                AsyncUI.action(function()
                    self.ItemNow = nil
                    self:refreshShop(self.nowShopId)
                end, true, false),
                AsyncUI.action(function()
                    self.ItemNow = nil
                    logError("购买失败")
                end, true, false)
            )
        else
            PopBox:ShowPopIDAddTex(20075, IJO.name)
            return
        end
    else
        PopBox:ShowPopIDAddTex(20075, IJO.name)
        return
    end
end

function NewShopControllerLayer:getShopList(shopid)
    table.Clear(self.commonShowList)
    if shopid < 20000 then
        --爬塔商店
        if shopid == 17 then
            local items = GBIns.towerShop.list
            if items ~= nil then
                for i = 1, #items do
                    local StoreJo = items[i]
                    --过期的商品不显示
                    local ds = GBIns:GetServerTime()
                    if ds < tonumber(StoreJo.end_buytime) then
                        table.insert(self.commonShowList, items[i])
                    end
                end
            end
            return
        end
        -- pvp商店
        if shopid == 16 then
            local items = GBIns.ansyPvpShop.list or {}
            for k, v in pairs(items) do
                table.insert(self.commonShowList, v)
            end
            return
        end

        local ShopList = GBIns:getShop(shopid) or {}

        for k, v in pairs(ShopList) do
            local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
            if PJO1.status_switch == 1 or PJO1.status_switch == nil then
                table.insert(self.commonShowList, v)
            end
        end

        if shopid == 13 then
            --金币商店按照下发排序，不再进行额外的排序操作
        else
            table.sort(
                self.commonShowList,
                AsyncUI.action(function(a, b)
                    return a.stock_id < b.stock_id
                end, true, false)
            )
        end
    elseif shopid > 20000 then
        self.commonShowList = clone(self.JLDatas["JL" .. shopid])
    end
end

function NewShopControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    -- if bool then
    -- end
    -- if not(bool) then

    -- end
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

function NewShopControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function NewShopControllerLayer:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
end

function NewShopControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

function NewShopControllerLayer:refreshTitle()
    self.Cur:RefeshTitle()
end

function NewShopControllerLayer:OnBtnClosecashInfo1IosCkick(_aaa)
    self.Info1_ios:SetActive(false)
end

function NewShopControllerLayer:OnBtnClosecashInfo1AndroidCkick(_aaa)
    self.Info1_android:SetActive(false)
end

function NewShopControllerLayer:OnBtnClosecashInfo2Ckick(_aaa)
    self.Info2:SetActive(false)
end

function NewShopControllerLayer:OnBtncashInfo1Ckick(_aaa)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        self.Info1_android:SetActive(true)
    elseif _platform == "IOS" then
        self.Info1_ios:SetActive(true)
    else
        self.Info1_android:SetActive(true)
    end
end

function NewShopControllerLayer:OnBtncashInfo2Ckick(_aaa)
    self.Info2:SetActive(true)
end


AsyncUI.install(NewShopControllerLayer, "ControllerLayer.NewShopControllerLayer", 6, true)
return NewShopControllerLayer

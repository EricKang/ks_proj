local AsyncUI = require("Utils.AsyncUI")
local ShopControllerLayer = {
}

ShopControllerLayer.__index = ShopControllerLayer;

local LuaResManager = require("Utils.LuaResManager");

local ActiveConfig = import("Config.ActiveConfig")
local EventDispatcher = require("Common.EventDispatcher")
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local RecommendShop= import(".NewShop.RecommendShop")
local BestSkinShop= import(".NewShop.BestSkinShop")
local CommonShop= import(".NewShop.CommonShop")
local CashShop= import(".NewShop.CashShop")
local MoonCardShop = import(".NewShop.MoonCardShop")
local PackageShop = import(".NewShop.PackageShop")
local LvupFundPanel = import(".Cash.LvupFundPanel")

local ShopConfig = require "Config.ShopConfig"
local ShopTagConfig = import("Config.ShopTagConfig")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local ObjectPool = import("Utils.ObjectPool")

function ShopControllerLayer:New(parentTransform, onfinished, onAllfinish, onLoadFinish, openId, onloadcomplete)
    local self = {}
    setmetatable(self, ShopControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.onLoadFinish = onLoadFinish
    self.openId = openId
    self._uiClass = ShopControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.ShopControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, onLoadFinish, openId), onloadcomplete)
end

function ShopControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cash/LvUpFundItem",
        "UI/Cash/MoonCardItem",
        "UI/Shop/ShopController"
    }, oncomplete)
end

function ShopControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, onLoadFinish, openId)




    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;

    LuaResManager:loadRes("Shop",'ShopController'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

        if type(onLoadFinish) == "function" then
            onLoadFinish()
        end
	end, true, false));



    local Items = {2}
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("curRoot/curRoot"),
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

    --联系客服
    local go_help=self.transform:Find("HelpBtn").gameObject;
    go_help:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            --UnityEngine.Application.OpenURL("https://cafe.naver.com/kingsense");
            UnityEngine.Application.OpenURL("https://wpa1.qq.com/v0WATl7R?_type=wpa&qidian=true")
        end, true, false)
    )
    go_help:SetActive(isCnChannel());
    --go_help:SetActive(false);
    if isHideQQ() then
        go_help:SetActive(false);
    end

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

    self.recommendShop=RecommendShop:New(self.transform:Find("Recommend").gameObject,AsyncUI.action(function (shopid)
        self:MakeSelect(shopid)
    end, true, false));
    self.bestSkinShop=BestSkinShop:New(self.transform:Find("BestSkin").gameObject);

    self.commonShop=CommonShop:New(self.transform:Find("CommonShop").gameObject);

    self.cashShop=CashShop:New(self.transform:Find("CashShop").gameObject);


    self.go_right=self.transform:Find("right").gameObject;

    -- 月卡
    self.moonCardShop = AsyncUI.new(MoonCardShop, self.transform:Find("MoonCard"))
    
    --成长礼包
    self.packageShop= PackageShop:New(self.transform:Find("PackageShop").gameObject)

    -- 成长基金
    self.lvFundPanel = AsyncUI.new(LvupFundPanel, self.transform:Find("LvUpFund"))
    self.lvFundPanel:Show(false)

    --法律相关
    self:initLaw()

    --商店的Tag
    self:CreateShopTag(openId);


    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.refreshShop))





    self:Show(true)

    return self

end



function ShopControllerLayer:initLaw()
    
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
    if isENChannel() then
        self.go_btncashInfo1 = Util.FindChild(self.transform, "btncashInfo1").gameObject
        self.go_btncashInfo2 = Util.FindChild(self.transform, "btncashInfo2").gameObject
        self.go_btncashInfo1:SetActive(false)
        self.go_btncashInfo2:SetActive(false)
    end
    self.btncashKr = Util.FindChild(self.transform, "btncashKr")
    self.btnprobKr = Util.FindChild(self.transform, "btnprobKr")
    self.krCashInfo = self.transform:Find("LawKr/krCashInfo").gameObject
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


end


function ShopControllerLayer:refreshShop()
    self:refreshTitle()
end


function ShopControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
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




function ShopControllerLayer:CreateShopTag(openId)

    --父页签
    local bigTagRoot = self.transform:Find("ShopTags")
    local bigTagItem = bigTagRoot:Find("ShopTag").gameObject
    self.bigTags = {}
    self.shopCfgs = {}

    --子页签
    self.subTagRoot = self.transform:Find("SubTags")
 
    self.subTagRoot.gameObject:SetActive(true)
    local subTagItem = self.subTagRoot:Find("SubTag").gameObject
       --欧美适配 
       if isENChannel() then
        if getCurrentLan() == "English" then
            self.subTagItem_engt = subTagItem.transform:Find("select/engt")
            self.subTagItem_no_engt = subTagItem.transform:Find("notselect/engt")
            self.subTagItem_engt.gameObject:SetActive(false)
            self.subTagItem_no_engt.gameObject:SetActive(false)
        end
    end
    self.subTagPool = ObjectPool:New(subTagItem, 10, self.subTagRoot, 5)
    self.subTags = {}


    --现创建个推荐商城主页签
    local cfg={};
    cfg.id=999;
    cfg.name= GetUITransTex(10164);
    cfg.engname="";

    local go = newObject(bigTagItem)
    go.transform:SetParent(bigTagRoot)
    go.transform.localScale = Vector3(1, 1, 1)
    go:SetActive(true)
    local bigTag = MenuTagItem:setNewShop(go, {}, cfg, handler(self, self.openBigTag))
    table.insert(self.bigTags, bigTag)


    --其他主页签
    local shopTagCfgs = ShopTagConfig.instance().cfgs
    for k, tagCfg in pairs(shopTagCfgs) do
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
                        local openTime = dateToTimeStamp(cfg.open) - GBIns.timeZoneD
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

    if openId ~= nil then
        if not self:MakeSelect(openId) then
            self:openBigTag(self.bigTags[1])
        end
    elseif #self.bigTags > 0 then
        self:openBigTag(self.bigTags[1])
    end

end

function ShopControllerLayer:MakeSelect(shopid)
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

function ShopControllerLayer:openBigTag(bigTag, defaultId)
    for k, v in pairs(self.bigTags) do
        v:MakeSelected(false)
        v:checkNewShopRedPoint()
    end
    bigTag:MakeSelected(true)


    --关闭全部商店
    self:closeAllShop();

    --清空子页签
    self.subTagPool:RecycleAll()
    table.Clear(self.subTags)

    self.go_right:SetActive(false);
    --打开推荐商店
    if bigTag.SJo.id==999 then
        self.recommendShop:Show(true);
        self.Cur:SetTitle({});
        self.Cur:RefeshTitle()
        self:showLaw(false, true)
        do return end
    end

    --创建子页签
    local subCfgs = bigTag.subShopCfg
    local openIndex = 1
    for k, cfg in pairs(subCfgs) do
        local go = self.subTagPool:Get()
        local subTag = MenuTagItem:setSubShopItem(go, cfg, handler(self, self.openShop))
        --subTag.transform:SetAsFirstSibling()
        subTag.transform:SetAsLastSibling()
        subTag:showCutLine(k ~= 1)
        subTag.id=cfg.id
        table.insert(self.subTags, subTag)
        if cfg.id == defaultId then
            openIndex = k
        end

    end



    self:openShop(self.subTags[openIndex])

    --皮肤商城不显示子页签

    self.go_right:SetActive(true);
    for i=1,#self.subTags do  
        self.subTags[i].gameObject:SetActive(true);

        --皮肤商城不显示子页签
        if self.nowShopId==11 or self.nowShopId==2 then
            self.go_right:SetActive(false);
            self.subTags[i].gameObject:SetActive(false);
        end
        --便利店
        if self.subTags[i].id == 24 then
            local goldShop=GBIns:getBuildingByBid(107);
            --未开放
            if goldShop==nil then
                self.subTags[i].gameObject:SetActive(false);
            end
        end
    end



end

function ShopControllerLayer:closeAllShop()
    self.recommendShop:Show(false);
    self.bestSkinShop:Show(false);
    self.commonShop:Show(false);
    self.cashShop:Show(false);
    self.moonCardShop:Show(false);
    self.packageShop:Show(false);
    self.lvFundPanel:Show(false)
end

--ui_type: 显示类型 1：通用， 2：君临， 3：皮肤  4：月卡  5：成长礼包
--6：充值  7：启程  8:成长基金
function ShopControllerLayer:openShop(subTag)
    --关闭全部商店
    self:closeAllShop();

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

        --通用商店
        if uiType == 1 then
            local func = AsyncUI.action(function()
                --self:refreshCommonShop(cfg.id)
                self.commonShop:Show(true,self.nowShopId);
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
                --[[
            elseif self.nowShopId == 16 then
                if GBIns.ansyPvpShop == nil then
                    GBIns:getAsyPvpShopInfo(
                        function()
                            func()
                        end,
                        function()
                        end
                    )
                else
                    func()
                end
                ]]

            else
                func()
            end

        --皮肤商店
        elseif uiType == 3 then
            self.bestSkinShop:Show(true,self.nowShopId);

        --月卡
        elseif uiType == 4 then
            self.moonCardShop:Show(true,self.nowShopId);
        --成长礼包
        elseif uiType == 5 then
            GBIns:setLvUpPacketTag() --先不存档
            self.packageShop:Show(true,self.nowShopId);
        --充值
        elseif uiType == 6 then
            --self:refreshShop(self.nowShopId)
            self.cashShop:Show(true,self.nowShopId);
        --启程
        elseif uiType == 7 then
            --self.startPanel:RefeshQiCheng()

        --成长基金
        elseif uiType == 8 then
            self.lvFundPanel:Show(true)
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

    --显示法律信息
    self:showLaw(showLaw, showChance == 1)

    self.Cur:SetTitle(tokenArr)
    self.Cur:RefeshTitle()

end

--显示法律信息
function ShopControllerLayer:showLaw(showRule, showChance)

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




function ShopControllerLayer:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
end


function ShopControllerLayer:onBackBtnClick()

    --[[
    if self.recommendShop.gameObject.activeSelf then
        self:Show(false)
        destroy(self.gameObject)
        self:onfinished()
    else
        self:openBigTag(self.bigTags[1])
    end
    ]]


    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end


function ShopControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

function ShopControllerLayer:refreshTitle()
    self.Cur:RefeshTitle()
end

function ShopControllerLayer:OnBtnClosecashInfo1IosCkick(_aaa)
    self.Info1_ios:SetActive(false)
end

function ShopControllerLayer:OnBtnClosecashInfo1AndroidCkick(_aaa)
    self.Info1_android:SetActive(false)
end

function ShopControllerLayer:OnBtnClosecashInfo2Ckick(_aaa)
    self.Info2:SetActive(false)
end

function ShopControllerLayer:OnBtncashInfo1Ckick(_aaa)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        self.Info1_android:SetActive(true)
    elseif _platform == "IOS" then
        self.Info1_ios:SetActive(true)
    else
        self.Info1_android:SetActive(true)
    end
end

function ShopControllerLayer:OnBtncashInfo2Ckick(_aaa)
    self.Info2:SetActive(true)
end



AsyncUI.install(ShopControllerLayer, "ControllerLayer.ShopControllerLayer", 6, true)
return ShopControllerLayer
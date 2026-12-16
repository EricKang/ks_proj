local AsyncUI = require("Utils.AsyncUI")
local BaseShopControllerLayer = {
    showList = {},
    goldShopList = {}
}

BaseShopControllerLayer.__index = BaseShopControllerLayer

local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
local ShopConfig = require "Config.ShopConfig"
local ItemDic = require "Config.ItemDic"
local PurchaseConfig = require "Config.PurchaseConfig"
local MenuTagItem = import(".MenuTag.MenuTagItem")
local LuaResManager = require("Utils.LuaResManager")
local GoldItem = import(".BaseShop.GoldItem")
local ShopItem = import(".Shop.ShopItem")
local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")

function BaseShopControllerLayer:New(parentTr, onFinish, onAllFinish, onloadcomplete)
    local self = {}
    setmetatable(self, BaseShopControllerLayer)
    self.parentTr = parentTr
    self.onFinish = onFinish
    self.onAllFinish = onAllFinish
    self._uiClass = BaseShopControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.BaseShopControllerLayer", AsyncUI.pack(parentTr, onFinish, onAllFinish), onloadcomplete)
end

function BaseShopControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Base/BaseShopController",
        "UI/Base/BaseShopItem",
        "UI/Base/GoldItem",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function BaseShopControllerLayer:afterpreload(parentTr, onFinish, onAllFinish)



    local self = {}
    setmetatable(self, BaseShopControllerLayer)
    self.onfinished = onFinish
    self.onAllfinish = onAllFinish

    LuaResManager:loadRes(
        "Base",
        "BaseShopController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTr)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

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
        AsyncUI.action(function (  )
            self.gameObject:SetActive(false)
        end, true, false))

    --Tag页
    self.tr_ShopTags = Util.FindChild(self.transform, "ShopTags")
    self.go_ShopTag = Util.FindChild(self.tr_ShopTags, "ShopTag").gameObject
    self.go_ShopTag:SetActive(false)
    self.ShopTags = {}

    self.goldShopList = {}
    self.goldShopGo = Util.FindChild(self.transform, "GoldShop").gameObject
    self.GSScroll = self.goldShopGo:GetComponent("SuperScrollViewController")
    LuaResManager:loadRes(
        "Base",
        "GoldItem",
        AsyncUI.action(function(_prefab)
            self.goGoldItem = newObject(_prefab)
            self.goGoldItem.transform:SetParent(self.transform)
            self.goGoldItem.gameObject:SetActive(false)
            self.goGoldItem.transform.localScale = Vector3.one
        end, true, false)
    )

    self.shopGo = self.transform:Find("Shop").gameObject
    self.SCView = self.shopGo:GetComponent("SuperScrollViewController");
    LuaResManager:loadRes("Base",'BaseShopItem'  ,AsyncUI.action(function ( _prefab )
        self.go_ShopItem = newObject(_prefab);
        self.go_ShopItem.transform:SetParent(self.transform);
        self.go_ShopItem.gameObject:SetActive(false)
    end, true, false));

    self.TopTime = Util.FindChild(self.transform, "time"):GetComponent("Text")
    self.RefeshShopBtn = Util.FindChild(self.transform, "RefeshBtn")
    self.RefeshShopBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnRefeshShopCkick()
        end, true, false)
    )
    self.White = Util.FindChild(self.RefeshShopBtn, "white").gameObject

    self.Img_refeshNum = Util.FindChild(self.RefeshShopBtn, "t"):GetComponent("Text")
    self.Img_refeshIcon = Util.FindChild(self.RefeshShopBtn, "icon"):GetComponent("Image")

    self.Tex_ShengYuNum = Util.FindChild(self.RefeshShopBtn, "tt"):GetComponent("Text")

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

    self.transform:Find("title/RuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    local goldShopCfg = ShopConfig.instance():getCfgWithId2(13)
    self.goldUnlockConds = goldShopCfg.UnlockCond

    self:refreshShopTag()
    for k, v in pairs(self.ShopTags) do
        self:makeSelect(v.id)
        break
    end

    self:Show(true)

    return self

end

function BaseShopControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)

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

function BaseShopControllerLayer:refreshShopTag()
    for k, v in pairs(self.ShopTags) do
        destroy(v.gameObject)
    end

    local Shops = ShopConfig.instance().cfgs2
    --按ID排序
    table.sort(
        Shops,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )

    for k, v in pairs(Shops) do
        if v.show == 1 then
            local go = newObject(self.go_ShopTag)
            go.transform:SetParent(self.tr_ShopTags)
            go.transform.localPosition = Vector3(0, 0, 0)
            go.transform.localScale = Vector3(1, 1, 1)

            local tag = MenuTagItem:SetShopItem(go, v)
            tag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
                AsyncUI.action(function()
                    self:makeSelect(v.id)
                end, true, false)
            )
            tag["id"] = v.id
            go:SetActive(true)
            table.insert(self.ShopTags, tag)
        end
    end
end

function BaseShopControllerLayer:makeSelect(index)
    self.nowShopId = index
    for k, v in pairs(self.ShopTags) do
        if v.id == index then
            v:MakeSelected(true)
        else
            v:MakeSelected(false)
        end
    end

    self.goldShopGo:SetActive(false)
    self.shopGo:SetActive(false)

    if self.nowShopId == 13 then
        self.goldShopGo:SetActive(true)
        if self.gsInited == true then
            self:ContiRefeshGoldShop()
        else
            self:refreshGoldShop()
        end
    else
        self.shopGo:SetActive(true)
        self:RefeshShop()
        -- if self.shopInited == true then
        --     self:ContiRefeshOtherShop()
        -- else
        --     self:RefeshShop()
        -- end
    end

    local resetTime = GBIns:getShopResetState(self.nowShopId)

    self.TopTime.gameObject:SetActive(true)

    local shopItem = ShopConfig.instance():getCfgWithId2(self.nowShopId)
    --不能刷新了
    local resetLimit = GBIns:getShopResetLimit(self.nowShopId)

    if resetLimit ~= nil and resetTime >= resetLimit then
        self.RefeshShopBtn.gameObject:SetActive(true)
        self.White.gameObject:SetActive(true)

        self.Img_refeshNum.text = "X ??"
        self.Tex_ShengYuNum.text = GetUITransTex(10194) .. "：<color=#f00>0</color>/" .. resetLimit
    else
        self.RefeshShopBtn.gameObject:SetActive(true)
        self.White.gameObject:SetActive(false)

        local Item1 = shopItem.ResetCost[resetTime + 1]
        if Item1.id ~= nil then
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

    local It = shopItem.ResetCost[1]
    local It2 = ItemDic.instance():getItemCfgWithId(It.id)
    if It2 and DD.SkillAtlas:ContainsKey(It2.icon) then
        self.Img_refeshIcon.sprite = DD.SkillAtlas:get_Item(It2.icon)
    end

    self:SetLeftTime(shopItem)

    -- self:refreshTitle()

    -- self:RefeshShop();
end

--刷新商店列表
function BaseShopControllerLayer:OnRefeshShopCkick()
    local resetLimit = GBIns:getShopResetLimit(self.nowShopId)
    local resetTime = GBIns:getShopResetState(self.nowShopId)
    --不能刷新了
    if resetTime >= resetLimit then
        PopBox:ShowPopID(20108)
        return
    end
    ---钱不够
    local shopItem = ShopConfig.instance():getCfgWithId2(self.nowShopId)
    local Item = shopItem.ResetCost[resetTime + 1];
    local IT = ItemDic.instance():getItemCfgWithId(Item.id)
    if IT then
        if not GBIns:isItemEnough(Item.id, Item.count) then
            return
        end
        PopTalkBox:ShowContentWithIdAndItemifno4(10022, Item.count,IT.name,"","",AsyncUI.action(function()
        
            GBIns:ResetShop(self.nowShopId,AsyncUI.action(function (  )
                self:makeSelect(self.nowShopId);
            end, true, false),AsyncUI.action(function (  )
                -- logError("刷新失败")
            end, true, false));
        end, true, false))
    end

end

function BaseShopControllerLayer:getShopResetLimit(id)
    local shopItem = ShopConfig.instance():getCfgWithId2(id)
    local resetLimit = 0
    if shopItem then
        --不能刷新了
        resetLimit = shopItem.reset_times
        if shopItem.reset_condtype == 1 then
            --关卡解锁
            resetLimit = 0
            for k, v in pairs(shopItem.RestCond) do
                if not GBIns:IsStageDone(v) then
                    resetLimit = resetLimit + 1
                end
            end
        end
    end
    return resetLimit
end

function BaseShopControllerLayer:SetLeftTime(shopItem)
    self.refeshshopItem = shopItem
end

function BaseShopControllerLayer:onDestroy()
end

function BaseShopControllerLayer:onUpdate()
    self:RefeshLeftTime()
end

function BaseShopControllerLayer:RefeshLeftTime()
    if self.refeshshopItem ~= nil then
        self.LeftTime = -1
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
            GBIns:ResetShop(
                self.nowShopId,
                AsyncUI.action(function()
                    self:ContiRefeshShop()
                end, true, false),
                AsyncUI.action(function()
                    -- logError("刷新失败")
                end, true, false)
            )
        end
    else
    end
end

function BaseShopControllerLayer:ContiRefeshShop()
    if self.nowShopId == 13 then
        self:ContiRefeshGoldShop()
    else
        self:ContiRefeshOtherShop()
    end
end

--刷新商店
function BaseShopControllerLayer:RefeshShop()
    self:getShopList();
    self.SCView:NewScroll(self.go_ShopItem,#self.showList , AsyncUI.action(function (Tr_item , _ItemId)
        self:OnRefeshShop(Tr_item, _ItemId + 1)
    end, true, false));
end

function BaseShopControllerLayer:OnRefeshShop(_transform, ID)
    local mi = ShopItem:SetItem(_transform, self.showList[ID])
    mi:setClickEvent(
        AsyncUI.action(function(_mi)
            self:OnShopItemClick(_mi)
        end, true, false)
    )
    table.insert(self.goldShopList, mi)
end

--继续刷新商店(不删除原有商店,切Tag的时候用)
function BaseShopControllerLayer:ContiRefeshOtherShop()
    self:getShopList();
    self.SCView:ContinueScroll(#self.showList);
    self:refreshTitle()
end

--刷新商店
function BaseShopControllerLayer:refreshGoldShop()
    self:getShopList(13)
    self.GSScroll:NewScroll(
        self.goGoldItem,
        #self.showList,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshGoldShop(Tr_item, _ItemId + 1)
        end, true, false)
    )
    self.gsInited = true
end

--继续刷新商店(不删除原有商店,切Tag的时候用)
function BaseShopControllerLayer:ContiRefeshGoldShop()
    self:getShopList(13)
    self.GSScroll:ContinueScroll(#self.showList)
    self:refreshTitle()
end

-- 刷新单个商店道具
function BaseShopControllerLayer:OnRefeshGoldShop(_transform, ID)
    local mi = GoldItem:SetItem(_transform, self.showList[ID], self.goldUnlockConds[ID])
    mi:setClickEvent(
        AsyncUI.action(function(_mi)
            self:OnShopItemClick(_mi)
        end, true, false)
    )
    table.insert(self.goldShopList, mi)
end

function BaseShopControllerLayer:OnShopItemClick(mi)
    self.ItemNow = mi

    ShopBox:ShowContent(
        self.ItemNow.itemId or self.ItemNow.ItemId,
        2,
        AsyncUI.action(function()
            self:OnShopBuy()
        end, true, false)
    )
end

--道具购买/领取
function BaseShopControllerLayer:OnShopBuy()
    --不能刷新了
    if not self.ItemNow:checkCanBuy() then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20055)
        end
        return
    end
    local itemid = self.ItemNow.itemId or self.ItemNow.ItemId
    local cfg = PurchaseConfig.instance():getItemCfgWithId(itemid)
    local ItemID = tonumber(cfg.Costs[1].id)
    local IJO = ItemDic.instance():getItemCfgWithId(ItemID)
    if IJO ~= nil then
        local CostNum = tonumber(cfg.Costs[1].count)
        if GBIns:isItemEnough(ItemID, CostNum) then
            GBIns:buyShopItem(
                self.nowShopId,
                cfg.id,
                AsyncUI.action(function()
                    self.ItemNow = nil
                    self:ContiRefeshGoldShop()
                end, true, false),
                AsyncUI.action(function()
                    self.ItemNow = nil
                    logError("购买失败")
                end, true, false)
            )
        else
            return
        end
    else
        return
    end
end

function BaseShopControllerLayer:getShopList(index)
    table.Clear(self.showList)
    table.Clear(self.goldShopList)
    local shopId = index or self.nowShopId
    local ShopList = GBIns:getShop(shopId) or {}

    for k, v in pairs(ShopList) do
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if PJO1.status_switch == 1 or PJO1.status_switch == nil then
            table.insert(self.showList, v)
        end
    end

    if shopId == 13 then
        -- table.sort(
        --     self.showList,
        --     function(a, b)
        --         if a.sort == b.sort then
        --             return a.stock_id < b.stock_id
        --         else
        --             return (a.sort or 0) < (b.sort or 0)
        --         end
        --     end
        -- )
    else
        table.sort(
            self.showList,
            AsyncUI.action(function(a, b)
                return a.stock_id < b.stock_id
            end, true, false)
        )
    end
end

function BaseShopControllerLayer:onBackBtnClick()
    self:Show(false)
    self:destroyMe()
    self:onfinished()
end

function BaseShopControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    self:destroyMe()
    self:onAllfinish()
end

function BaseShopControllerLayer:refreshTitle()
end

function BaseShopControllerLayer:destroyMe()
    destroy(self.gameObject)
end

function BaseShopControllerLayer:onRuleBtnClick()
    return AsyncUI.run(function()
    local RuleBox = AsyncUI.new(RuleBoxLayer, getRootPos(), 14)
    RuleBox.gameObject.layer = 5

    end)
end


AsyncUI.install(BaseShopControllerLayer, "ControllerLayer.BaseShopControllerLayer", 4, true)
return BaseShopControllerLayer

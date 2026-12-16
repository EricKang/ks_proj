local AsyncUI = require("Utils.AsyncUI")
local StartOffPanel = {}

StartOffPanel.__index = StartOffPanel

local QiChengItem = import(".QiChengItem")
local LuaResManager = require("Utils.LuaResManager")
local PurchaseConfig = require "Config.PurchaseConfig"
local ActiveConfig = import("Config.ActiveConfig")
local ItemDic = require "Config.ItemDic"
local SimpleItem = import("..Bag.SimpleItem")

function StartOffPanel:New(transform, onloadcomplete)
    local self = {}
    setmetatable(self, StartOffPanel)
    self.transform = transform
    self._uiClass = StartOffPanel
    return AsyncUI.begin(self, "ControllerLayer.Cash.StartOffPanel", AsyncUI.pack(transform), onloadcomplete)
end

function StartOffPanel:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cash/QiChengItem"
    }, oncomplete)
end

function StartOffPanel:afterpreload(transform)



    self.gameObject = transform.gameObject
    self.transform = transform

    self.QiChengItems = {}
    self.tr_QiChengRoot = Util.FindChild(self.transform, "QiChengList")
    local tr = Util.FindChild(self.transform, "QiChengItem")
    if tr then
        self.QiCheng_Item = tr.gameObject
    end
    if self.QiCheng_Item == nil then
        LuaResManager:loadRes(
            "Cash",
            "QiChengItem",
            AsyncUI.action(function(_prefab)
                self.QiCheng_Item = newObject(_prefab)
                self.QiCheng_Item.transform:SetParent(self.transform)
                self.QiCheng_Item.transform.localScale = Vector3(1, 1, 1)
            end, true, false)
        )
    end
    self.QiCheng_Item.transform:SetParent(self.tr_QiChengRoot.transform)
    self.QiCheng_Item:SetActive(false)
    self.BuyQiCheng = Util.FindChild(self.transform, "QiChengBuyBtn")
    self.BuyQiCheng:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnQiChengBuy()
        end, true, false)
    )
    self.QiChengText = Util.FindChild(self.BuyQiCheng.transform, "t"):GetComponent("Text")
    self.QiChengItemRewards = {}
    self.Tr_QiChengItemRewards = Util.FindChild(self.transform, "QiChengItemRewards")
    for i = 0, self.Tr_QiChengItemRewards.childCount - 1 do
        local Item = self.Tr_QiChengItemRewards:GetChild(i)
        table.insert(self.QiChengItemRewards, Item)
    end

    self.SCView_QiCheng = self.tr_QiChengRoot:GetComponent("SuperScrollViewController")

    self.QiChengDesc = self.transform:Find("desc"):GetComponent("Text")
    self.QiChengDesc.text = ActiveConfig.qichengCfg.descr
    return self

end

--刷新启程
function StartOffPanel:RefeshQiCheng()
    -- self.BuyQiCheng.gameObject:SetActive(false);
    self:GetQiChengList()
    self.SCView_QiCheng:NewScroll(
        self.QiCheng_Item,
        #self.ShowList_QiCheng,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshQiCheng(Tr_item, _ItemId + 1)
        end, true, false)
    )

    local HaveOpen = false
    for k, v in pairs(self.QiChengItems) do
        if v.IsOpen == 0 then
            if not GBIns:hadBought(v.ItemId) then
                HaveOpen = true
                self:OnQiChengItemClick(v)
            end
        end
    end

    if not (HaveOpen) then
        self:OnQiChengItemClick(self.QiChengItems[1])
    end
end

--刷新启程(不删除原有启程,切Tag的时候用)
function StartOffPanel:ContiRefeshQiCheng()
    self:GetQiChengList()
    self.SCView_QiCheng:ContinueScroll(#self.ShowList_QiCheng)

    local HaveOpen = false
    for k, v in pairs(self.QiChengItems) do
        if v.IsOpen == 0 then
            if not GBIns:hadBought(v.ItemId) then
                HaveOpen = true
                self:OnQiChengItemClick(v)
            end
        end
    end

    if not (HaveOpen) then
        self:OnQiChengItemClick(self.QiChengItems[1])
    end
end

--刷新单个启程
function StartOffPanel:OnRefeshQiCheng(_transform, ID)
    local qi =
        QiChengItem:SetItem(
        _transform,
        self.ShowList_QiCheng[ID],
        AsyncUI.action(function(_qi)
            self:OnQiChengItemClick(_qi)
        end, true, false)
    )
    table.insert(self.QiChengItems, qi)
end

--从表里拿启程
function StartOffPanel:GetQiChengList()
    self.ShowList_QiCheng = {}
    self.QiChengItems = {}

    local QiChengDic = ActiveConfig:getQichengCfg()

    for k, v in pairs(QiChengDic) do
        table.insert(self.ShowList_QiCheng, v)
    end

    --按ID排序
    table.sort(
        self.ShowList_QiCheng,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )
end

--点击单个启程
function StartOffPanel:OnQiChengItemClick(_qi)
    for i, v in ipairs(self.QiChengItems) do
        v:MakeSelect(false)
    end
    _qi:MakeSelect(true)

    self.SelectQiChengNow = _qi
    self:ShowQiChengInfo()
end

--显示启程礼包内容
function StartOffPanel:ShowQiChengInfo()
    for k, v in pairs(self.QiChengItemRewards) do
        v.gameObject:SetActive(false)
    end

    local JiJinItem = self.SelectQiChengNow.QiCheng.rewards

    local index = 1
    for k, v in pairs(JiJinItem) do
        local bi =
            SimpleItem:SetItem(
            self.QiChengItemRewards[index],
            v,
            tonumber(k),
            AsyncUI.action(function(_bi)
                -- self.onClick(self)
            end, true, false),
            AsyncUI.action(function(_bi)
                local itemJo = ItemDic.instance():getItemCfgWithId(tonumber(k))
                local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc
                InfoBox:ShowContent(txt, _bi.transform.position)
            end, true, false)
        )
        bi.gameObject:SetActive(true)
        index = index + 1
    end

    self.QiChengText.text = GetUITransTex(10136) .. " " .. CASHTAG .. self.SelectQiChengNow.QiCheng.money
end

--启程购买
function StartOffPanel:OnQiChengBuy()
    if self.SelectQiChengNow == nil then
        return
    end

    if self.SelectQiChengNow.IsOpen ~= 0 then
        PopBox:ShowPopID(20160)
        --礼包未开放
        return
    end

    if self.SelectQiChengNow.BuyCover.activeSelf then
        PopBox:ShowPopID(20159)
        --礼包已购买
        return
    end

    if self.SelectQiChengNow.OutTime.activeSelf then
        PopBox:ShowPopID(20161)
        --礼包已过期
        return
    end

    GBIns:buyRMBItem(
        self.SelectQiChengNow.ItemId,
        AsyncUI.action(function()
            self:BuyFail()
        end, true, false)
    )
end

--购买失败
function StartOffPanel:BuyFail()
    PopBox:ShowPopID(20120)
end

function StartOffPanel:onPayServerMsg()
    self:ContiRefeshQiCheng()
    self:OnQiChengItemClick(self.SelectQiChengNow)
end


AsyncUI.install(StartOffPanel, "ControllerLayer.Cash.StartOffPanel", 2, true)
return StartOffPanel

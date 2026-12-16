local AsyncUI = require("Utils.AsyncUI")
local LvFundBuyBox = {}

LvFundBuyBox.__index = LvFundBuyBox

local ActiveConfig = import("Config.ActiveConfig")
local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")

function LvFundBuyBox:New(onBuyClick, onloadcomplete)
    local self = {}
    setmetatable(self, LvFundBuyBox)
    self.onBuyClick = onBuyClick
    self._uiClass = LvFundBuyBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.LvFundBuyBox", AsyncUI.pack(onBuyClick), onloadcomplete)
end

function LvFundBuyBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/LvFundBuyBox"
    }, oncomplete)
end

function LvFundBuyBox:afterpreload(onBuyClick)



    self.onBuyClick = onBuyClick

    LuaResManager:loadRes(
        "TwoStage",
        "LvFundBuyBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.Item = self.transform:Find("content/item").gameObject

    -- self.itemRootTotal = self.transform:Find("content/itemRootTotal")
    self.totalScroll = self.transform:Find("content/total/Viewport/scroll")
    self.totalGrid = self.transform:Find("content/total/Viewport/grid")

    self.nowScroll = self.transform:Find("content/now/Viewport/scroll")
    self.nowGrid = self.transform:Find("content/now/Viewport/grid")

    local cover = self.transform:Find("cover"):GetComponent("JButton")
    cover:SetOnClickLuaCallback(AsyncUI.action(function()
        self:onCloseClick()
    end, true, false))

    local btnBuy = self.transform:Find("content/btnBuy"):GetComponent("JButton")
    btnBuy:SetOnClickLuaCallback(AsyncUI.action(function()
        if self.onBuyClick ~= nil then
            self.onBuyClick()
        end
        self:onCloseClick()
    end, true, false))

    local JinjinInfo = ActiveConfig:getJiJinCfg()

    local list = {}
    for k, v in pairs(JinjinInfo.cfgs) do
        table.insert(list, v)
    end

    table.sort(list, AsyncUI.action(function(a,b)
        return a.lv < b.lv
    end, true, false))

    local totalList = {}
    local nowList = {}
    for k, v in pairs(list) do
        local toNow = GBIns:getLv() >= v.lv
        local freeItems = v.free_rewards or {}
        local payItems = v.rewards
        local id = v.id
        if not GBIns:isFreeFundGot(id) then
            for k, v in pairs(freeItems) do
                if totalList[tostring(k)] == nil then
                    totalList[tostring(k)] = 0
                end
                totalList[tostring(k)] = totalList[tostring(k)] + v
                if toNow then
                    if nowList[tostring(k)] == nil then
                        nowList[tostring(k)] = 0
                    end
                    nowList[tostring(k)] = nowList[tostring(k)] + v
                end
            end
        end

        for k, v in pairs(payItems) do
            if totalList[tostring(k)] == nil then
                totalList[tostring(k)] = 0
            end
            totalList[tostring(k)] = totalList[tostring(k)] + v
            if toNow then
                if nowList[tostring(k)] == nil then
                    nowList[tostring(k)] = 0
                end
                nowList[tostring(k)] = nowList[tostring(k)] + v
            end
        end
    end

    local totalParent = self.totalGrid
    if table.length(totalList) > 4 then
        totalParent = self.totalScroll
    end
    for k, v in pairs(totalList) do
        self:newItem(tonumber(k), v, totalParent)
    end

    local nowParent = self.nowGrid
    if table.length(nowList) > 4 then
        nowParent = self.nowScroll
    end

    for k, v in pairs(nowList) do
        self:newItem(tonumber(k), v, nowParent)
    end

    self:Show(true)

    return self

end

function LvFundBuyBox:newItem(id, count, parent)
    local go = newObject(self.Item)
    go.transform:SetParent(parent)
    go.transform.localScale = Vector3(0.7, 0.7, 1)
    go.transform.localPosition = Vector3(0, 0, 0)
    go:SetActive(true)

    local itemJo = ItemDic.instance():getItemCfgWithId(id)
    local num = go.transform:Find("num"):GetComponent("Text")
    num.text = count
    local icon = go.transform:Find("icon"):GetComponent("Image")
    icon.sprite = DD.SkillAtlas[itemJo.icon]

    go:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function()
        local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
        InfoBox:ShowContent(txt, go.transform.position)
    end, true, false))
end

function LvFundBuyBox:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(handler(self, self.onCloseClick))
    else
        DD:DelOneBackBtn()
    end
    enableUICameraBlur(b)
end

function LvFundBuyBox:onCloseClick()
    self:Show(false)
    destroy(self.gameObject)
end


AsyncUI.install(LvFundBuyBox, "ControllerLayer.TwoStageBox.LvFundBuyBox", 2, true)
return LvFundBuyBox

local AsyncUI = require("Utils.AsyncUI")
local MultipleChoiceBox = {}

MultipleChoiceBox.__index = MultipleChoiceBox

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")
local OptionalItem = import("ControllerLayer.TwoStageBox.SelectItem.OptionalItem")
local OptionalDress = import("ControllerLayer.TwoStageBox.SelectItem.OptionalDress")
local ObjectPool = import("Utils.ObjectPool")

function MultipleChoiceBox:New(itemid, onBuySuccess, onloadcomplete)
    local self = {}
    setmetatable(self, MultipleChoiceBox)
    self.itemid = itemid
    self.onBuySuccess = onBuySuccess
    self._uiClass = MultipleChoiceBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.MultipleChoiceBox", AsyncUI.pack(itemid, onBuySuccess), onloadcomplete)
end

function MultipleChoiceBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/MultipleChoiceBox"
    }, oncomplete)
end

function MultipleChoiceBox:afterpreload(itemid, onBuySuccess)



    self.itemid = itemid
    self.onBuySuccess = onBuySuccess

    LuaResManager:loadRes(
        "TwoStage",
        "MultipleChoiceBox",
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

    local cover = self.transform:Find("cover"):GetComponent("JButton")
    cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCloseClick()
        end, true, false)
    )

    self.go_item = self.transform:Find("PopItem").gameObject
    self.go_item:SetActive(false)

    self.go_dress = self.transform:Find("PopDress").gameObject
    self.go_dress:SetActive(false)

    self.itemPool = ObjectPool:New(self.go_item, 20, nil, 5)
    self.dressPool = ObjectPool:New(self.go_dress, 10, nil, 5)

    self.goArrow = self.transform:Find("content/arrow").gameObject

    self.trScroll = self.transform:Find("content/itemRoot/Viewport/scroll")
    self.trGrid = self.transform:Find("content/itemRoot/Viewport/grid")

    self.tip = self.transform:Find("content/t"):GetComponent("Text")

    local data = ItemDic.instance():getItemCfgWithId(itemid)

    local items = {}
    if not string.IsNullOrEmpty(data.inner) then
        items = JS2Items(data.inner)
    end

    local dresses = {}
    if not string.IsNullOrEmpty(data.dressin) then
        dresses = JS2Items(data.dressin)
    end

    self.optionalNum = data.value or 1

    self.tip.text = string.format(GetUITransTex(10860), self.optionalNum, 0)

    local num = #items + #dresses
    local parent = self.trGrid
    self.goArrow:SetActive(false)
    if num >= 6 then
        self.goArrow:SetActive(true)
        parent = self.trScroll
    end

    local index = 1

    self.items = {}
    self.selected = {}

    for k, v in pairs(items) do
        local go = self.itemPool:Get()
        go.transform:SetParent(parent)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = OptionalItem:New(go.transform)
        psi:SetItem(v.id, v.count, index, handler(self, self.onItemClick))
        psi:doSelected(false)
        table.insert(self.items, psi)
        index = index + 1
    end

    for k, v in pairs(dresses) do
        local go = self.dressPool:Get()
        go.transform:SetParent(parent)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = OptionalDress:New(go.transform)
        psi:SetItem({did = v.id}, index, handler(self, self.onItemClick))
        psi:doSelected(false)
        table.insert(self.items, psi)
        index = index + 1
    end

    local btnConfirm = self.transform:Find("content/btnBuy"):GetComponent("JButton")
    btnConfirm:SetOnClickLuaCallback(handler(self, self.onConfirmClick))

    local cancelBtn = self.transform:Find("content/cancelBtn"):GetComponent("JButton")
    cancelBtn:SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self:Show(true)

    return self

end

function MultipleChoiceBox:onItemClick(it)
    local idx = table.indexOf(self.selected, it.Index)
    if idx ~= nil then
        it:doSelected(false)
        table.remove(self.selected, idx)
        self.tip.text = string.format(GetUITransTex(10860), self.optionalNum, #self.selected)
        return
    end

    if #self.selected == self.optionalNum then
        PopBox:ShowPopID(20202)
        return
    end

    table.insert(self.selected, it.Index)
    it:doSelected(true)
    self.tip.text = string.format(GetUITransTex(10860), self.optionalNum, #self.selected)
end

function MultipleChoiceBox:onConfirmClick()
    if #self.selected == self.optionalNum then
        GBIns:getOptionalGift(
            self.itemid,
            json.encode(self.selected),
            AsyncUI.action(function()
                self:onCloseClick()
                self.onBuySuccess()
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )
    elseif #self.selected < self.optionalNum then
        PopBox:ShowPopID(20203)
    else
        PopBox:ShowPopID(20202)
    end
end

function MultipleChoiceBox:Show(b)
    self.gameObject:SetActive(b)
    enableUICameraBlur(b)
end

function MultipleChoiceBox:onCloseClick()
    self:Show(false)
    self.itemPool:Clear()
    self.dressPool:Clear()
    destroy(self.gameObject)
end


AsyncUI.install(MultipleChoiceBox, "ControllerLayer.TwoStageBox.MultipleChoiceBox", 3, true)
return MultipleChoiceBox

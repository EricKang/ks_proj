local ComponentBase = import("Others.ComponentBase")

local UIDropDown = {
    selects = {},
    IndexNow = 1,
    optionOpen = false
}

local UIDropDownItem = import(".UIDropDownItem")

UIDropDown.__index = UIDropDown

function UIDropDown:New(transform, selects)
    local self = ComponentBase:New(transform, "UIDropDown")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(UIDropDown, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    setmetatable(self, UIDropDown)

    if selects ~= nil then
        self.selects = selects
    end

    self.colseBtn = transform:Find("cover"):GetComponent("JButton")
    self.colseBtn:SetOnClickLuaCallback(handler(self, self.OnCloseClick))
    self.colseBtn.gameObject:SetActive(false)

    self.tr_items = transform:Find("sortBtnBg")
    self.go_item = self.tr_items:Find("item").gameObject
    self.go_item:SetActive(false)

    self.items = {}

    self:resetOptions(selects)

    if self.gameObject.name == "DropUpDown" then
        self.items[2].transform:Find("arr").transform.rotation = Quaternion(0, 0, 90, 0)
    end

    if self.transform:Find("selectBtn") ~= nil then
        self.btnNow = self.transform:Find("selectBtn")
        local JBtn = self.btnNow:GetComponent("JButton")
        self.nowTexCanClick = false
        if JBtn ~= nil then
            JBtn:SetOnClickLuaCallback(handler(self, self.onNowClick))
            self.nowTexCanClick = true
        end
        self.nowTex = self.btnNow:Find("title"):GetComponent("Text")
        self.nowTex.text = self.selects[1]
    end

    return self
end

function UIDropDown:Init(afterSort)
    self.AfterSort = afterSort
end

function UIDropDown:onNowClick()
    if self.optionOpen then
        self.tr_items.gameObject:SetActive(false)
    else
        self.tr_items.gameObject:SetActive(true)
        self:SetSelect()
    end

    self.optionOpen = not self.optionOpen
end

function UIDropDown:OnItemClick(index)
    self.IndexNow = index

    self:SetSelect()

    if self.nowTexCanClick then
        self:onNowClick()
        self.nowTex.text = self.selects[self.IndexNow]
    end

    if self.AfterSort ~= nil then
        self.AfterSort(self.IndexNow)
    end
end

function UIDropDown:resetOptions(selects)
    for k, v in pairs(self.items) do
        destroy(v.gameObject)
    end

    table.Clear(self.items)

    self.selects = selects or {}
    for i, v in pairs(self.selects) do
        local go = newObject(self.go_item)
        go:SetActive(true)
        go.transform:SetParent(self.tr_items)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local udi = UIDropDownItem:Init(go.transform, nil, v, i, handler(self, self.OnItemClick))
        table.insert(self.items, udi)
    end
end

function UIDropDown:SetNowCheck(type)
    self.IndexNow = self.items[type].index
    self.colseBtn.gameObject:SetActive(false)
end

function UIDropDown:SetSelect()
    for i, v in ipairs(self.items) do
        v:SetItem(v.Index == self.IndexNow)
    end
end

function UIDropDown:OnCloseClick( )
    self.colseBtn.gameObject:SetActive(false)
end

return UIDropDown

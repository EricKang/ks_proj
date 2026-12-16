local UIDropDown2 = {}

UIDropDown2.__index = UIDropDown2

local UIDropDownItem = import("ControllerLayer/TwoStageBox/SortScreen/UIDropDownItem")

function UIDropDown2:New(transform, selects, afterSort)
    local self = {}
    setmetatable(self, UIDropDown2)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.afterSort = afterSort
    self.selects = selects

    self:Init()

    self.items = {}
    for i = 1, #self.selects do
        local go = newObject(self.go_item)
        go:SetActive(true)
        go.transform:SetParent(self.tr_items)
        go.transform.localScale = Vector3(1, 1, 1)
        local udi = UIDropDownItem:Init(go.transform, nil, self.selects[i], i, handler(self, self.OnItemClick))
        table.insert(self.items, udi)
    end

    self.IndexNow = 1
    self.tex_now.text = self.selects[self.IndexNow]

    self.tr_items.gameObject:SetActive(false)

    return self
end

function UIDropDown2:New2(transform, selects, afterSort)
    local self = {}
    setmetatable(self, UIDropDown2)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.afterSort = afterSort

    self:Init()

    self.items = {}
    self:refreshSelect(selects)

    return self
end

function UIDropDown2:Init()
    local transform = self.transform
    self.colseBtn = transform:Find("cover"):GetComponent("JButton")
    self.colseBtn:SetOnClickLuaCallback(handler(self, self.OnCloseClick))
    self.colseBtn.gameObject:SetActive(false)

    self.tex_now = transform:Find("selectBtn/title"):GetComponent("Text")
    self.tr_items = transform:Find("sortBtnBg")
    self.go_item = self.tr_items:Find("item").gameObject
    self.go_item:SetActive(false)

    self.nowBtn = transform:Find("selectBtn"):GetComponent("JButton")
    self.nowBtn:SetOnClickLuaCallback(handler(self, self.OnNowClick))
end

function UIDropDown2:OnCloseClick()
    self.tr_items.gameObject:SetActive(false)
    self.colseBtn.gameObject:SetActive(false)
end

function UIDropDown2:OnNowClick()
    self.colseBtn.gameObject:SetActive(not self.tr_items.gameObject.activeSelf)
    self.tr_items.gameObject:SetActive(not self.tr_items.gameObject.activeSelf)
end

function UIDropDown2:OnItemClick(index)
    self.IndexNow = index
    self.tex_now.text = self.selects[self.IndexNow]

    self.tr_items.gameObject:SetActive(false)
    self.colseBtn.gameObject:SetActive(false)

    for i, v in ipairs(self.items) do
        v:check(false)
    end
    self.items[index]:check(true)

    if self.afterSort then
        self.afterSort()
    end
end

function UIDropDown2:refreshSelect(selects)
    self.selects = selects
    for k, v in pairs(self.items) do
        v.gameObject:SetActive(false)
    end

    local length = #self.items
    for k, v in pairs(self.selects) do
        local pp = self.items[k]
        if pp == nil then
            pp = self:newItem()
        end
        pp:refreshMe(v, k)
    end
end

function UIDropDown2:newItem()
    local go = newObject(self.go_item)
    go:SetActive(true)
    go.transform:SetParent(self.tr_items)
    go.transform.localScale = Vector3(1, 1, 1)
    local pp = UIDropDownItem:New2(go.transform, handler(self, self.onItemClick2), Color32(255, 255, 255, 255), Color32(0, 0, 0, 255))
    table.insert(self.items, pp)
    return pp
end

function UIDropDown2:onItemClick2(index)
    self.IndexNow = index

    for i, v in ipairs(self.items) do
        v:check2(false)
    end
    self.items[index]:check2(true)

    if self.afterSort then
        self.afterSort()
    end
end

function UIDropDown2:SetNowCheck(_type)
    self.IndexNow = self.items[_type].Index - 1
    self.tex_now.text = self.selects[self.IndexNow]
    self.tr_items.gameObject:SetActive(false)
    self.colseBtn.gameObject:SetActive(false)
end

return UIDropDown2

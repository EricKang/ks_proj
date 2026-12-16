local UIDorp = {
    
}

UIDorp.__index = UIDorp

local UIDropItem = import("ControllerLayer/UserInfo/UIDropItem")

function UIDorp:New(transform, selectable, afterSort)
    local self = {}
    setmetatable(self, UIDorp)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.afterSort = afterSort
    self.selects = selectable

    self.colseBtn = transform:Find("cover"):GetComponent("JButton")
    self.colseBtn:SetOnClickLuaCallback(handler(self, self.OnCloseClick))
    self.colseBtn.gameObject:SetActive(false)

    self.tex_now = transform:Find("title"):GetComponent("Text")
    self.tr_items = transform:Find("down")
    self.go_item = self.tr_items:Find("grid/SortItem").gameObject
    self.go_item:SetActive(false)

    self.nowBtn = transform:Find("bg"):GetComponent("JButton")
    self.nowBtn:SetOnClickLuaCallback(handler(self, self.OnNowClick))

    self.items = {}
    for i = 1, #selectable do
        local go = GameObject.Instantiate(self.go_item)
        go:SetActive(true)
        go.transform:SetParent(self.tr_items:Find("grid"))
        go.transform.localScale = Vector3.one
        go.transform.localPosition = Vector3.zero
        local udi = UIDropItem:Init(go, self.selects[i], function(  )
            self:OnItemClick(i)
        end)
        table.insert(self.items, udi)
    end

    self.items[1]:makeSelect(true)


    self.tr_items.gameObject:SetActive(false)

    return self
end

function UIDorp:OnCloseClick()
    self.tr_items.gameObject:SetActive(false)
    self.colseBtn.gameObject:SetActive(false)
end

function UIDorp:OnNowClick()
    self.colseBtn.gameObject:SetActive(not self.tr_items.gameObject.activeSelf)
    self.tr_items.gameObject:SetActive(not self.tr_items.gameObject.activeSelf)
end

function UIDorp:OnItemClick(index)
    self.IndexNow = index
    self.tex_now.text = self.selects[self.IndexNow]

    self.tr_items.gameObject:SetActive(false)

    for i, v in ipairs(self.items) do
        v:makeSelect(false)
    end
    self.items[index]:makeSelect(true)

    self.colseBtn.gameObject:SetActive(false)

    if self.afterSort ~= nil then
        self:afterSort(index)
    end
end

function UIDorp:SetSelf( )
    for i, v in ipairs(self.items) do
        v:makeSelect(false)
    end
    self.items[1]:makeSelect(true)
    self.IndexNow = 1
    self.tex_now.text = self.selects[self.IndexNow]
end

return UIDorp

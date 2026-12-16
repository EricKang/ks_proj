local ComponentBase = import("Others.ComponentBase")

local UISort = {
    isOpen = false,
    selects = {}
}

UISort.__index = UISort

function UISort:New(transform, selects)
    local self = ComponentBase:New(transform, "UISort")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(UISort, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    setmetatable(self, UISort)

    if selects ~= nil then
        self.selects = selects
    end

    self.go_content = self.transform:Find("down").gameObject
    self.colseBtn = transform:Find("down/close"):GetComponent("JButton")
    self.colseBtn:SetOnClickLuaCallback(handler(self, self.OnCloseClick))

    self.tr_items = transform:Find("down/grid")
    self.go_item = self.tr_items:Find("UISortItem").gameObject
    self.go_item:SetActive(false)

    self.openBtn = transform:Find("bg"):GetComponent("JButton")
    self.openBtn:SetOnClickCallback(handler(self, self.OnOpenClick))

    self.selectText = transform:Find("title"):GetComponent("Text")

    self.items = {}
    for i, v in ipairs(self.selects) do
        local go = newObject(self.go_item)
        go:SetActive(true)
        go.transform:SetParent(self.tr_items)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local udi = UISortItem:New(go.transform)
        udi:Init(selects[i], i + 1, handler(self, self.OnItemClick))
        table.insert(self.items, udi)
    end

    self.tr_root = transform:Find("arrow").transform
    self.tr_root.rotation = Quaternion(0, 0, 0, 0)

    self.isOpen = false

    return self
end

function UISort:Init(afterSort)
    self.AfterSort = afterSort
end

function UISort:OnOpenClick()
    self.go_content:SetActive(not self.isOpen)
    if not self.isOpen then
        self.tr_root.rotation = Quaternion(0, 0, 90, 0)
    else
        self.tr_root.rotation = Quaternion(0, 0, 0, 0)
    end

    self.isOpen = not self.isOpen
end

function UISort:OnCloseClick()
    self.isOpen = false
    self.tr_root.rotation = Quaternion(0, 0, 0, 0)
    self.go_content:SetActive(false)
end

function UISort:OnItemClick(udi)
    self.IndexNow = udi.Index
    self:OnCloseClick()
    self.selectText.text = udi.title.text

    if self.AfterSort ~= nil then
        self.AfterSort()
    end
end
return UISort

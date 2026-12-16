local ComponentBase = import("Others.ComponentBase")

local UISortItem = {}

UISortItem.__index = UISortItem

function UISortItem:New(transform)
    local self = ComponentBase:New(transform, "UISortItem")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(UISortItem, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    setmetatable(self, UISortItem)

    return self
end

function UISortItem:Init(t, index, onClick)
    self.title = self.transform:Find("title"):GetComponent("Text")
    self.title.text = t
    self.Index = index
    local btn = self.transform:GetComponent("JButton")
    btn:SetOnClickLuaCallback(
        function()
            if onClick then
                onClick(self)
            end
        end
    )
end

return UISortItem

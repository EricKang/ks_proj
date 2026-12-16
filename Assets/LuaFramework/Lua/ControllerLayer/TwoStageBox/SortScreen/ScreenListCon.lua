local ComponentBase = import("Others.ComponentBase")

local ScreenListCon = {
    selects = {}
}

local ScreenDownItem2 = import(".ScreenDownItem2")

ScreenListCon.__index = ScreenListCon

function ScreenListCon:New(transform, selects)
    local self = ComponentBase:New(transform, "ScreenListCon")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(ScreenListCon, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    setmetatable(self, ScreenListCon)

    if selects ~= nil then
        self.selects = selects
    end

    self.items = {}
    self.ConScreenList = {}
    self.IndexNow = 0

    for i = 0, transform.childCount - 1 do
        local udi = ScreenDownItem2:New(transform:GetChild(i), self)
        udi:Init(self.selects[i + 1])
        udi.OnClick = handler(self, self.OnItemClick)
        table.insert(self.items, udi)
    end

    return self
end

function ScreenListCon:Init()
end

function ScreenListCon:RefeshItem()
    self.ConScreenList = {}
    for i, udi in ipairs(self.items) do
        udi:SetItem()
    end
end

function ScreenListCon:OnItemClick(tr)
    tr:check()
end

function ScreenListCon:ChooseAllItem()
    for i, v in ipairs(self.items) do
        v:Open()
    end
end

function ScreenListCon:SetItemImg()
    for i, v in ipairs(self.items) do
        if v.Check == true then
            if i == 1 then
                if self.items[2].Check == true then
                    v:SetPinImg(4)
                else
                    v:SetPinImg(1)
                end
            elseif i == #self.items then
                if self.items[#self.items - 1].Check == true then
                    v:SetPinImg(3)
                else
                    v:SetPinImg(1)
                end
            else
                if self.items[i + 1].Check == true and self.items[i - 1].Check == true then
                    v:SetPinImg(2)
                elseif self.items[i + 1].Check == true and self.items[i - 1].Check == false then
                    v:SetPinImg(4)
                elseif self.items[i + 1].Check == false and self.items[i - 1].Check == true then
                    v:SetPinImg(3)
                else
                    v:SetPinImg(1)
                end
            end
        end
    end
end

return ScreenListCon

local ComponentBase = import("Others.ComponentBase")

local ScreenDownItem2 = {
    Check = false,
    Index = 1
}

ScreenDownItem2.__index = ScreenDownItem2

function ScreenDownItem2:New(transform, btnlist)
    local self = ComponentBase:New(transform, "ScreenDownItem2")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(ScreenDownItem2, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    setmetatable(self, ScreenDownItem2)

    self.img = transform:Find("img").gameObject
    self.img:SetActive(false)

    self.list = {}
    self.BtnList = btnlist

    local btn = self.transform:GetComponent("JButton")
    btn:SetOnClickLuaCallback(handler(self, self.clickMe))

    return self
end

function ScreenDownItem2:Init(index)
    self.Index = index
end

function ScreenDownItem2:clickMe(go)
    if self.OnClick then
        self.OnClick(self)
    end
end

function ScreenDownItem2:SetItem()
    if SortScreenBox.ShowType == 0 then
        self.list = LG.LocalInfoMgr.Info.UG_ScreenH
    elseif SortScreenBox.ShowType == 1 then
        self.list = LG.LocalInfoMgr.Info.UG_ScreenD
    elseif SortScreenBox.ShowType == 2 then
        self.list = LG.LocalInfoMgr.Info.ScreenS
    end
    self.Check = false
    self.img:SetActive(false)

    -- for k, v in pairs(self.list) do
    for i = 0, self.list.Count - 1 do
        if self.Index == self.list[i] then
            self.Check = true
            self.img:SetActive(true)
            table.insert(self.BtnList.ConScreenList, self.Index)
        end
    end
end

function ScreenDownItem2:check()
    if self.Check == false then
        table.insert(self.BtnList.ConScreenList, self.Index)
        self.Check = true
        self.img:SetActive(true)
    else
        TableRemove(self.BtnList.ConScreenList, self.Index)
        self.Check = false
        self.img:SetActive(false)
    end
    self.BtnList:SetItemImg()
end

function ScreenDownItem2:Open()
    self.Check = true
    self.img:SetActive(true)
    table.insert(self.BtnList.ConScreenList, self.Index)
end

function ScreenDownItem2:SetPinImg(index)
    self.img:GetComponent("Image").sprite = DD.Atlas["chosebtn" .. index]
end

return ScreenDownItem2

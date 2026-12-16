local IndicatorItem = {}


IndicatorItem.__index = IndicatorItem

function IndicatorItem:New(transform, clickfunc) 
    local self = {};    
    setmetatable(self, IndicatorItem);

    self.transform = transform
    self.gameObject = transform.gameObject
    self.clickfunc = clickfunc

    self.id = 0

    self.select = self.transform:Find("select").gameObject
    self.unselect = self.transform:Find("unselect").gameObject

    local btn = self.transform:GetComponent("JButton")
    if btn then
        btn:SetOnClickLuaCallback(function()
            if self.clickfunc then
                self.clickfunc(self.id)
            end
        end)
    end

    return self;
end

function IndicatorItem:makeSelect(b)
    self.select:SetActive(b)
    self.unselect:SetActive(not b)
end


return IndicatorItem
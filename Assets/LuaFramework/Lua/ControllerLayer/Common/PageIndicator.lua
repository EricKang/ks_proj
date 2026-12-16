local PageIndicator = {}

PageIndicator.__index = PageIndicator

local ObjectPool = import("Utils.ObjectPool")
local IndicatorItem = import(".IndicatorItem")

function PageIndicator:New(transform, onClick)
    local self = {}
    setmetatable(self, PageIndicator)

    self.transform = transform
	self.gameObject = self.gameObject
	self.onClick = onClick

    local item = self.transform:Find("item").gameObject
    self.pool = ObjectPool:New(item, 10, self.transform, 3)

    self.items = {}

    return self
end

function PageIndicator:refreshMe(num)
    for k, v in pairs(self.items) do
        v.gameObject:SetActive(false)
    end

    for i = 1, num do
        if i <= #self.items then
			self.items[i].gameObject:SetActive(true)
			self.items[i].id = i
        else
            local item = self:getNewItem()
			table.insert(self.items, item)
			item.id = i
        end
	end
end

function PageIndicator:toPage(index)
	if self.onClick then
		self.onClick(index)
	end
end

function PageIndicator:changeIndicator(index)
	for k, v in pairs(self.items) do
		v:makeSelect(v.id == index)
	end
end

function PageIndicator:getNewItem()
    local item = self.pool:Get()
    return IndicatorItem:New(item.transform, nil)
end

return PageIndicator

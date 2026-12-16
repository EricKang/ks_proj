local ClueItem = {}


ClueItem.__index = ClueItem

function ClueItem:New(tr, onClick) 
    local self = {};    
    setmetatable(self, ClueItem);

    self.transform = tr
    self.gameObject = tr.gameObject

    self.select = self.transform:Find("selectBg").gameObject
    self.unSelect = self.transform:Find("noselectBg").gameObject

    self.name1 = self.select.transform:Find("name"):GetComponent("Text")
    self.name2 = self.unSelect.transform:Find("name"):GetComponent("Text")

    self.lock = self.transform:Find("lock").gameObject

    self.unSelect:GetComponent("JButton"):SetOnClickLuaCallback(function()
        onClick(self)
    end)
    return self;
end

function ClueItem:refreshMe(data, index)
    self.data = data
    self.index = index

    self.select:SetActive(false)
    self.unSelect:SetActive(false)
    self.lock:SetActive(false)

    if GBIns:isSubStoryReaded(data.id) then
        self.state = 1
        self.name1.text = self.data.plus_title or ""
        self.name2.text = self.data.plus_title or ""
    else
        self.state = 0
        self.lock:SetActive(true)
    end
end

function ClueItem:makeSelect(b)
    if self.state == 1 then
        self.select:SetActive(b)
        self.unSelect:SetActive(not b)
    end
end

return ClueItem
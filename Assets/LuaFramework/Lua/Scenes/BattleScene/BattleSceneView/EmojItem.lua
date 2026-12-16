local EmojItem = {}


EmojItem.__index = EmojItem

function EmojItem:New(tr, onClick) 
    local self = {};    
    setmetatable(self, EmojItem);

    self.idx = 0

    self.transform = tr
    self.gameObject = tr.gameObject
    self.img = self.transform:Find("img"):GetComponent("Image")

    tr:GetComponent("JButton"):SetOnClickLuaCallback(function()
        onClick(self)
    end)
    
    return self;
end

function EmojItem:refreshMe(idx)
    self.idx = idx

    local sp = DD.SkillAtlas:get_Item("pvpEmoj" .. idx)
    self.img.sprite = sp
    self.gameObject:SetActive(sp ~= nil)
end

return EmojItem
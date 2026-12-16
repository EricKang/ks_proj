local InquiryCheckBox = {}


InquiryCheckBox.__index = InquiryCheckBox

function InquiryCheckBox:New(tr, count, func) 
    local self = {};    
    setmetatable(self, InquiryCheckBox);

    self.transform = tr;
    self.gameObject = tr.gameObject
    self.func = func

    self.boxes = {}
    for i = 1, count do
        local box = {}
        local boxTr = tr:Find("box" .. i)
        boxTr:GetComponent("JButton"):SetOnClickLuaCallback(function()
            self:makeSelected(i)
        end)
        local selectGo = boxTr:Find("selected").gameObject
        box.transform = boxTr
        box.selectGo = selectGo
        table.insert(self.boxes, box)
    end

    return self;
end

function InquiryCheckBox:makeSelected(index)
    for k, v in pairs(self.boxes) do
        if index ~= k then
            v.selectGo:SetActive(false)
        else
            v.selectGo:SetActive(true)
        end
    end

    if self.func then
        self.func(index)
    end
end

return InquiryCheckBox
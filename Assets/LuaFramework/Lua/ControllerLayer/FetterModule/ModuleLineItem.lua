local ModuleLineItem = {}

ModuleLineItem.__index = ModuleLineItem

function ModuleLineItem:New(transform)
    local self = {}
    setmetatable(self, ModuleLineItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.img_line = transform:Find("img"):GetComponent("Image")
    self.tex_num = transform:Find("t"):GetComponent("Text")
    self.img_bg = transform:Find("bg"):GetComponent("Image")
    self.gameObject:SetActive(true)

    return self
end

function ModuleLineItem:SetExp(exp)
    self.tex_num.text = exp
end

function ModuleLineItem:SetNoviceLineColor(_type)
    if _type == 0 then
        self.img_line.gameObject:SetActive(true);
        self.img_bg.color = Color32(255, 255, 255, 255);
        self.tex_num.color = Color32(0, 0, 0, 255);
    else
        self.img_line.gameObject:SetActive(false);
        self.img_bg.color = Color32(55, 55, 55, 255);
        self.tex_num.color = Color32(105, 105, 105, 255);
    end
end

return ModuleLineItem

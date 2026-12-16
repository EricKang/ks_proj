local FetterLineItem = {
}

FetterLineItem.__index = FetterLineItem;


function FetterLineItem:New(go)
    local self = {}; 
    setmetatable(self, FetterLineItem); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;
    self.num = tr:Find("t"):GetComponent("Text");

    return self;
end


function FetterLineItem:SetItem(num)
    self.num.text=tostring(num);
end



return FetterLineItem
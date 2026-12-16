local FetterListItem = {}


FetterListItem.__index = FetterListItem

function FetterListItem:New(transform) 
    local self = {};    
    setmetatable(self, FetterListItem);

    self.transform = transform
    self.gameObject = transform.gameObject

    

    return self;
end

return FetterListItem
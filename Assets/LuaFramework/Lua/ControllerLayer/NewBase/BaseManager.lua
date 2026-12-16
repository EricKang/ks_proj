local BaseManager = {}


BaseManager.__index = BaseManager

function BaseManager:New() 
    local self = {};    
    setmetatable(self, BaseManager);

    self.transform = transform
    self.gameObject = self.transform.gameObject

    self.titleTxt = self.transform:Find("title"):GetComponent("Text")

    self.buildingGo = self.transform:Find("Building").gameObject
    self.humanGo = self.transform:Find("Human").gameObject
    self.friendGo = self.transform:Find("Friend").gameObject

    return self;
end

return BaseManager
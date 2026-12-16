local StatisticRecordItem = {}


StatisticRecordItem.__index = StatisticRecordItem

function StatisticRecordItem:New(transform, data) 
    local self = {};    
    setmetatable(self, StatisticRecordItem);

    self.transform = transform;
    self.gameObject = transform.gameObject;

    self.txt = self.transform:Find("text"):GetComponent("Text")

    if not string.IsNullOrEmpty(data) then
        self.txt.text = data
    end

    return self;
end

return StatisticRecordItem
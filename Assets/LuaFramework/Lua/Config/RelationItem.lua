local RelationItem = {}


RelationItem.__index = RelationItem

function RelationItem:New(cfg) 
    local self = cfg;    
    setmetatable(self, RelationItem);

    -- self = cfg;
    self.Rew_items = {}
    self.UnlockItem = {}

    self.addAttr1 = 0
    self.addAttr2 = 0
    self.addAttr3 = 0
    self.addAttr4 = 0

    if not string.IsNullOrEmpty(self.rew_item) then
        for w in string.gmatch( self.rew_item, "%d+|%d+" ) do
            local sss = string.split(w, "|");
            local iid = tonumber(sss[1]);
            local count = tonumber(sss[2]);
            local item = {Count = count, ItemID = iid};
            table.insert(self.Rew_items, item)
        end
    end
    self.rew_item = nil;

    if not string.IsNullOrEmpty(self.unlockitem) then
        for w in string.gmatch( self.unlockitem, "%d+|%d+" ) do
            local sss = string.split(w, "|");
            local iid = tonumber(sss[1]);
            local count = tonumber(sss[2]);
            local item = {Count = count, ItemID = iid};
            table.insert(self.UnlockItem, item)
        end
    end
    self.unlockitem = nil;

    if not string.IsNullOrEmpty(self.rew_attr) then
        local s = string.split(self.rew_attr, "|");
        if s[1] == "1" then
            self.addAttr1 = tonumber(s[2]);
        elseif s[1] == "2" then
            self.addAttr2 = tonumber(s[2]);
        elseif s[1] == "3" then
            self.addAttr3 = tonumber(s[2]);
        elseif s[1] == "4" then
            self.addAttr4 = tonumber(s[2]);
        end
    end

    if not string.IsNullOrEmpty(self.team_attr) then
        local s = string.split(self.team_attr, "|");
        if s[1] == "1" then
            self.addAttr1 = tonumber(s[2]);
        elseif s[1] == "2" then
            self.addAttr2 = tonumber(s[2]);
        elseif s[1] == "3" then
            self.addAttr3 = tonumber(s[2]);
        elseif s[1] == "4" then
            self.addAttr4 = tonumber(s[2]);
        end
    end

    return self;
end

return RelationItem
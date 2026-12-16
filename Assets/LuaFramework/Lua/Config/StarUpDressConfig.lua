local StarUpDressConfig = {}

local starUpData = import(".data.DressStarLevel");

StarUpDressConfig.__index = StarUpDressConfig

function StarUpDressConfig.instance()
    if StarUpDressConfig.__instance == nil then
        StarUpDressConfig.__instance = StarUpDressConfig:New();
    end

    return StarUpDressConfig.__instance;
end

function StarUpDressConfig:New() 
    local self = {};    
    setmetatable(self, StarUpDressConfig);

    self.cfg = {};
    for i,v in ipairs(starUpData) do
        self.cfg["starUp_"..v.id] = v;
    end

    self.needItems = {}
    return self;
end

function StarUpDressConfig:getCfgById(id)
    if id == nil then
        return nil;
    end
    return self.cfg["starUp_"..id];
end

function StarUpDressConfig:getNeedItems(id)
    if self.needItems["needItems_"..id] ~= nil then
        return self.needItems["needItems_"..id];
    end

    self.needItems["needItems_"..id] = {};
    local cfg = self:getCfgById(id);
    local needItemStr = cfg.need_items;
    
    for w in string.gmatch( needItemStr, "%d+|%d+" ) do
        local sss = string.split(w, "|");
        local iid = tonumber(sss[1]);
        local count = tonumber(sss[2]);
        local drop = {Count = count, ItemID = iid};
        table.insert(self.needItems["needItems_"..id], drop)
    end
    needItemStr = nil;
    return self.needItems["needItems_"..id];
end

return StarUpDressConfig
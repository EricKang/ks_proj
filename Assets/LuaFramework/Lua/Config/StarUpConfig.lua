local StarUpConfig = {}

local starUpData = import(".data.StarUp");
local starUp2 = import(".data.StarUp2")

StarUpConfig.__index = StarUpConfig

function StarUpConfig.instance()
    if StarUpConfig.__instance == nil then
        StarUpConfig.__instance = StarUpConfig:New();
    end

    return StarUpConfig.__instance;
end

function StarUpConfig:New() 
    local self = {};    
    setmetatable(self, StarUpConfig);

    self.cfg = {};
    self.needItems = {}
    for i,v in ipairs(starUpData) do
        if self.cfg["starUp_"..v.job]==nil then
            self.cfg["starUp_"..v.job]={};
            self.needItems["needItems_"..v.job] = {}
            self.cfg["starUp_"..v.job]["stage"..v.stage]= v;
        else
            self.cfg["starUp_"..v.job]["stage"..v.stage]= v;
            self.needItems["needItems_"..v.job]["stage"..v.stage]={};
            local needItemStr = v.need_items;
            for w in string.gmatch( needItemStr, "%d+|%d+" ) do
                local sss = string.split(w, "|");
                local iid = tonumber(sss[1]);
                local count = tonumber(sss[2]);
                local drop = {Count = count, ItemID = iid};
                table.insert( self.needItems["needItems_"..v.job]["stage"..v.stage], drop)
            end
            needItemStr = nil;
        end
    end

    self.cfg2 = {}
    self.starSubCount = {}
    self.MAXSTAR = #starUp2
    for k, v in pairs(starUp2) do
        self.cfg2["star" .. v.id] = v
        if self["starSubCount" .. v.star] == nil then
            self["starSubCount" .. v.star] = 0
        end
        self["starSubCount" .. v.star] = self["starSubCount" .. v.star] + 1
    end

    
    return self;
end

function StarUpConfig:getCfgByJobStar(job,star)
    if job == nil or star==nil then
        return nil;
    end
    return self.cfg["starUp_"..job]["stage"..star];
end

function StarUpConfig:getNeedItems(job,star)
    return self.needItems["needItems_"..job]["stage"..star];
end

function StarUpConfig:getStarSubCount(star)
    if star == nil then
        return 0
    end

    return self["starSubCount" .. star] or 0
end

function StarUpConfig:getCfgById(_id)
    if _id == nil then
        return nil
    end

    return self.cfg2["star" .. _id]
end

return StarUpConfig
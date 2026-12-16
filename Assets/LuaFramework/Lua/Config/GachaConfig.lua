local GachaConfig = {}

GachaConfig.__index = GachaConfig
local gachaData = import(".data.Gacha")
local probData = import(".data.PoolRate")
local CardPoolConfig = import(".CardPoolConfig")

function GachaConfig.instance()
    -- body
    if GachaConfig.__instance == nil then
        GachaConfig.__instance = GachaConfig:New()
    end

    return GachaConfig.__instance
end

function GachaConfig:New()
    local self = {}
    setmetatable(self, GachaConfig)

    self.cfgs = {}

    self.probCfg = {}
    self.probTypes = {}
    for k, v in pairs(probData) do
        local index = table.indexOf(self.probTypes, v.type)
        if index == nil then
            table.insert(self.probTypes, v.type)
            self.probCfg[#self.probTypes] = {}
            self.probCfg[#self.probTypes].heroTotal = 0
            self.probCfg[#self.probTypes].dressTotal = 0
            self.probCfg[#self.probTypes].fragTotal = 0
            index = #self.probTypes
        end

        local cfg = {
            rate = tonumber(v.rate),
            hero_rate = tonumber(v.hero_rate),
            dress_rate = tonumber(v.dress_rate),
            frag_rate = tonumber(v.sp_rate) or 0
        }

        if v.rarity == 6 then
            self.probCfg[index].mr = cfg
        elseif v.rarity == 5 then
            self.probCfg[index].ur = cfg
        elseif v.rarity == 4 then
            self.probCfg[index].sr = cfg
        elseif v.rarity == 3 then
            self.probCfg[index].r = cfg
        end
        self.probCfg[index].heroTotal = self.probCfg[index].heroTotal + cfg.hero_rate
        self.probCfg[index].dressTotal = self.probCfg[index].dressTotal + cfg.dress_rate
        self.probCfg[index].fragTotal = self.probCfg[index].fragTotal + cfg.frag_rate
    end
    
    return self
end

function GachaConfig:getGachaDataByPool(pool)
    for k, v in pairs(gachaData) do
        if pool == v.id then
            return v
        end
    end
    
    return nil
end

function GachaConfig:getGachaProbByPoolId(id)
    if self.cfgs["p" .. id] then
        return self.cfgs["p" .. id]
    end

    local poolCfg = CardPoolConfig.instance():getCfgWithId(id)
    local pool = poolCfg.pool

    local data = nil
    for k, v in pairs(gachaData) do
        if pool == v.id then
            data = v
            break
        end
    end

    if data == nil then
        return nil
    end

    self.cfgs["p" .. id] = {}
    local pool = data.pool
    local heroPool = {}
    local dressPool = {}
    local fragPool = {}
    local weight = 0
    for k, v in pairs(pool) do
        if v.w1 > 0 then
            if v.type == 6 then
                weight = weight + v.w1
                table.insert(heroPool, v)
            elseif v.type == 7 then
                weight = weight + v.w1
                table.insert(dressPool, v)
            elseif v.type == 8 then
                weight = weight + v.w1
                table.insert(fragPool, v)
            end
        end
    end

    for k, v in pairs(heroPool) do
        v.prob = v.w1 / weight
    end

    table.sort(heroPool, function(a, b)
        return a.rarity > b.rarity
    end)

    for k, v in pairs(dressPool) do
        v.prob = v.w1 / weight
    end

    table.sort(dressPool, function(a, b)
        return a.rarity > b.rarity
    end)

    for k, v in pairs(fragPool) do
        v.prob = v.w1 / weight
    end

    table.sort(fragPool, function(a, b)
        return a.rarity > b.rarity
    end)

    self.cfgs["p" .. id].heroPool = heroPool
    self.cfgs["p" .. id].dressPool = dressPool
    self.cfgs["p" .. id].fragPool = fragPool
    local index = nil
    for k, v in pairs(self.probTypes) do
        local arr = string.split(v, "|")
        for _, _v in pairs(arr) do
            if _v == tostring(id) then
                index = k
                break
            end
        end
    end

    self.cfgs["p" .. id].all = self.probCfg[index]
    return self.cfgs["p" .. id]
end

return GachaConfig

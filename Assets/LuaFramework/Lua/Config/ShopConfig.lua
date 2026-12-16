local ShopConfig = {}

ShopConfig.__index = ShopConfig
local shopData = import(".data.Shop")
local shopData2 = import(".data.Shop2")
local LuaTextTransConfig = import(".LuaTextTransConfig")
function ShopConfig.instance(serdata, reset)
    -- body
    if ShopConfig.__instance == nil then
        ShopConfig.__instance = ShopConfig:New(serdata)
    else
        if serdata then
            ShopConfig.__instance:setCfgByServerData(serdata)
        end

        if reset then
            ShopConfig.__instance = ShopConfig:New()
        end
    end

    return ShopConfig.__instance
end

function ShopConfig:New(serdata)
    local self = {}
    setmetatable(self, ShopConfig)

    self.cfgs = {}
    self.cfgs1 = {}
    self.cfgs2 = {}
    if serdata == nil then
        for k, v in pairs(shopData) do
            self:initShop(v, 1)
        end

        for k, v in pairs(shopData2) do
            self:initShop(v, 2)
        end
    else
        self:setCfgByServerData(serdata)
    end
    return self
end

function ShopConfig:setCfgByServerData(sdata)
    self.cfgs = nil
    self.cfgs1 = nil
    self.cfgs2 = nil
    self.cfgs = {}
    self.cfgs1 = {}
    self.cfgs2 = {}
    for k, v in pairs(sdata) do
        local stype = (v.show_pos or 0) + 1
        self:initShop(v, stype)
    end
end

function ShopConfig:initShop(v, stype)
    v.name = LuaTextTransConfig.instance():getStr(v.name)

    local nameStr = v.name
    local curLan = getCurrentLan()
    if isENChannel() then
        if curLan == "English" then
            v.name = v.lan_enname or nameStr
        elseif curLan == "Chinese" then
            v.name = v.lan_cnname or nameStr
        elseif curLan == "Thai" then
            v.name = v.lan_tlname or nameStr
        end
    end

    if v.times == 0 then
        v.times = nil
    end

    local ResetCost = {}
    if v.reset_cost ~= nil then
        ResetCost = JS2Items(v.reset_cost)
    end
    v["ResetCost"] = ResetCost

    if v.ui_type == 0 then
        v.ui_type = 1
    end

    local BeginHours = {}
    local ExpireHours = {}
    if v.auto_reset ~= nil and v.auto_reset ~= "" then
        local h = string.split(v.auto_reset, "|")
        for k2, v2 in pairs(h) do
            local hour = tonumber(v2)
            if hour == 0 then
                table.insert(BeginHours, 24)
            else
                table.insert(BeginHours, hour)
            end
        end

        for i = 1, #BeginHours do
            for j = i + 1, #BeginHours do
                if BeginHours[j] < BeginHours[i] then
                    local t = BeginHours[i]
                    BeginHours[i] = BeginHours[j]
                    BeginHours[j] = t
                end
            end
        end

        for k2, v2 in pairs(BeginHours) do
            table.insert(ExpireHours, v2)
        end

        BeginHours = {}
        table.insert(BeginHours, 0)

        for k2, v2 in pairs(ExpireHours) do
            table.insert(BeginHours, v2)
        end
    end
    v["BeginHours"] = BeginHours
    v["ExpireHours"] = ExpireHours

    v.RestCond = {}
    if v.reset_condtype == 1 then
        v.RestCond = string.split(v.reset_cond, "|")
    end

    v.UnlockCond = {}
    if v.hurdles_condtype == 1 then
        v.UnlockCond = string.split(v.hurdles_cond, "|")
    end

    self.cfgs["shop_" .. v.id] = v
    self["cfgs" .. stype]["shop_" .. v.id] = v
end

function ShopConfig:getCfgWithId(id)
    return self.cfgs["shop_" .. id]
end

function ShopConfig:getCfgWithId1(id)
    return self.cfgs1["shop_" .. id]
end

function ShopConfig:getCfgWithId2(id)
    return self.cfgs2["shop_" .. id]
end

return ShopConfig

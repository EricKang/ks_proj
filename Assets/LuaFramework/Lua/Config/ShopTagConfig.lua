local ShopTagConfig = {}

local data = import(".data.ShopTag")

ShopTagConfig.__index = ShopTagConfig

function ShopTagConfig.instance(serdata, reset)
    -- body
    if ShopTagConfig.__instance == nil then
        ShopTagConfig.__instance = ShopTagConfig:New(serdata)
    else
        if serdata then
            ShopTagConfig.__instance:setCfgs(serdata)
        end

        if reset then
            ShopTagConfig.__instance = ShopTagConfig:New()
        end
    end

    return ShopTagConfig.__instance
end

function ShopTagConfig:New(serdata)
    local self = {}
    setmetatable(self, ShopTagConfig)

    local sourceData = data
    if serdata ~= nil then
        sourceData = serdata
    end
    self:setCfgs(sourceData)
    return self
end

function ShopTagConfig:setCfgs(data)
    self.cfgs = {}
    for k, v in pairs(data) do
        table.insert(self.cfgs, v)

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
    end
end

return ShopTagConfig

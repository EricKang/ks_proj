local PurchaseConfig = {}

PurchaseConfig.__index = PurchaseConfig

local itemdata = import(".data.Purchase")
local itemData2 = import(".data.Purchase2")
local LuaTextTransConfig = import(".LuaTextTransConfig")
function PurchaseConfig.instance(serdata, reset)
    -- body
    if PurchaseConfig.__instance == nil then
        PurchaseConfig.__instance = PurchaseConfig:New(serdata)
    else
        if serdata then
            PurchaseConfig.__instance:setCfgByData(serdata)
        end

        if reset then
            PurchaseConfig.__instance = PurchaseConfig:New()
        end
    end

    return PurchaseConfig.__instance
end

function PurchaseConfig:onSDKProductCallback(data)
    
    --[[
    if currency == "CNY" then
        CASHTAG = "¥"
    elseif currency == "THB" then
        CASHTAG = "฿"
    else
        CASHTAG = "$"
    end
    ]]
    --OnProductCallback
    --print( 'onSDKProductCallback:'..json.encode(data) )
    local currency_data = data.data
    --[[]]    
    for k,v in pairs(self.cfgs) do
        if v.cost_pay ~= nil  then
            if v.billing_and ~= nil and  v.billing_and ~= "" and currency_data[v.billing_and] ~= nil then
                --local price = tonumber(currency_data[v.billing_and].price)
                --local cost_pay = (price*1.0)/1000000.0
                --v.cost_pay = string.format("%.2f",cost_pay)
                CASHTAG = currency_data[v.billing_and].currency
                --美元 英镑 澳元 泰铢 欧元
                if CASHTAG ~= "USD" and CASHTAG ~= "GBP" and CASHTAG ~= "AUD" and CASHTAG ~= "THB" and CASHTAG ~= "EUR" then
                    
                    CASHTAG = "USD"
                    v.cost_pay = v.lan_en --string.format("%.2f",cost_pay)
                else

                    local symbolPrice = "AA"..currency_data[v.billing_and].symbolPrice
                    local currency_symbole = string.splitCurrency( symbolPrice)
                    --local symbol = string.gsub(symbolPrice, v.cost_pay , "")
                    --symbol = string.sub(symbol,-1)
                    

                    local arr = string.split(symbolPrice,currency_symbole)
                    v.cost_pay = arr[2] --string.format("%.2f",cost_pay)
                    
                end

                --print('CASHTAG:'..CASHTAG)
            end
            --[[
            if currency == "CNY" then
                v.cost_pay = v.lan_cn or v.cost_pay
            elseif currency == "THB" then
                v.cost_pay = v.lan_tl or v.cost_pay
            else
                v.cost_pay = v.lan_en or v.cost_pay
            end
            ]]

        end
    end
    
end

function PurchaseConfig:New(serdata)
    local self = {}
    setmetatable(self, PurchaseConfig)

    local data = nil
    if serdata then
        data = serdata
    else
        data = mergeTables(itemdata, itemData2)
    end
    self:setCfgByData(data)
    return self
end

function PurchaseConfig:setCfgByData(data)
    local originalGoods = {}
    self.cfgs = {}
    for k, v in pairs(data) do
        if v.status_switch == nil or v.status_switch ~= 0 then
			--翻译
            v.name = LuaTextTransConfig.instance():getStr(v.name)

            local nameStr = v.name
            local curLan = getCurrentLan()
            if isENChannel() then
                local descStr = v.desc
                if curLan == "English" then
                    v.name = v.lan_enname or nameStr
                    v.desc = v.lan_endesc or descStr
                elseif curLan == "Chinese" then
                    v.name = v.lan_cnname or nameStr
                    v.desc = v.lan_cndesc or descStr
                elseif curLan == "Thai" then
                    v.name = v.lan_tlname or nameStr
                    v.desc = v.lan_tldesc or descStr
                end
            end

            self.cfgs["PurchaseConfig_" .. v.id] = v

            if v.cost_pay == 0 then
                v.cost_pay = nil
            else
                if isENChannel() then
                    local costPay = v.cost_pay
                    --en channel 没有用到cost_pay字段，其他渠道SDK渠道需要这个字段去验证
                    if curLan == "English" then
                        v.cost_pay = v.lan_en or v.cost_pay
                    elseif curLan == "Chinese" then
                        v.cost_pay = v.lan_cn or v.cost_pay
                    elseif curLan == "Thai" then
                        v.cost_pay = v.lan_tl or v.cost_pay
                    end
                end
            end

            v.Items = {}
            if v.item ~= nil then
                v.Items = JS2Items(v.item)
            end

            v.Costs = {}
            if v.cost ~= nil then
                v.Costs = JS2Items(v.cost)
            end

            v.Pars = {}
            if v.shop_id == 6 and v.par ~= "" and v.par ~= nil then
                if string.find(v.par, "|") == nil then
                    table.insert(v.Pars, v.par)
                else
                    local src_arr = string.split(v.par, "|")
                    for k2, v2 in pairs(src_arr) do
                        table.insert(v.Pars, v2)
                    end
                end
            end

            if v.unlock_show ~= nil and v.unlock_show ~= "" and v.unlock_show ~= 0 then
                originalGoods[tostring(v.unlock_show)] = v.id
                v.unlock_show = tonumber(v.unlock_show)
            end
        else
            self.cfgs["PurchaseConfig_" .. v.id] = nil
        end
    end

    for k, v in pairs(originalGoods) do
        local cfg = self:getItemCfgWithId(k)
        if cfg then
            cfg.originalId = v
        end
    end
end

function PurchaseConfig:getItemCfgWithId(id)
    if id == nil then
        return nil
    end
    return self.cfgs["PurchaseConfig_" .. id]
end

return PurchaseConfig

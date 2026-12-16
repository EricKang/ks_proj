local CardPoolConfig = {}

CardPoolConfig.__index = CardPoolConfig
local storydata = import(".data.CardPool")
local LuaTextTransConfig = import(".LuaTextTransConfig")
function CardPoolConfig.instance()
    -- body
    if CardPoolConfig.__instance == nil then
        CardPoolConfig.__instance = CardPoolConfig:New()
    end

    return CardPoolConfig.__instance
end

function CardPoolConfig:New()
    local self = {}
    setmetatable(self, CardPoolConfig)

    self.cfgs = {}
    local sortId = 1
    for k, v in pairs(storydata) do
        --翻译
        v.name = LuaTextTransConfig.instance():getStr(v.name)
        self.cfgs["CardPool_" .. v.id] = v
        v.sortId = sortId
        sortId = sortId + 1

        self.cfgs["CardPool_" .. v.id].Cost1 = {}
        if not string.IsNullOrEmpty(v.cost1) then
            if string.find(v.cost1, "}{") == nil then
                v.cost1 = string.gsub(v.cost1, "{", "")
                v.cost1 = string.gsub(v.cost1, "}", "")
                local Item = JSToItem(v.cost1)
                table.insert(self.cfgs["CardPool_" .. v.id].Cost1, Item)
            else
                local src_arr = string.split(v.cost1, "}{")
                for k2, v2 in pairs(src_arr) do
                    v2 = string.gsub(v2, "{", "")
                    v2 = string.gsub(v2, "}", "")
                    local Item = JSToItem(v2)
                    table.insert(self.cfgs["CardPool_" .. v.id].Cost1, Item)
                end
            end
        end

        self.cfgs["CardPool_" .. v.id].Cost10 = {}
        if v.cost2 ~= "" then
            if string.find(v.cost2, "}{") == nil then
                v.cost2 = string.gsub(v.cost2, "{", "")
                v.cost2 = string.gsub(v.cost2, "}", "")
                local Item = JSToItem(v.cost2)
                table.insert(self.cfgs["CardPool_" .. v.id].Cost10, Item)
            else
                local src_arr = string.split(v.cost2, "}{")
                for k2, v2 in pairs(src_arr) do
                    v2 = string.gsub(v2, "{", "")
                    v2 = string.gsub(v2, "}", "")
                    local Item = JSToItem(v2)
                    table.insert(self.cfgs["CardPool_" .. v.id].Cost10, Item)
                end
            end
        end

        self.cfgs["CardPool_" .. v.id].SaleCost1 = {}
        if string.IsNullOrEmpty(v.priority_cost1) ~= true then
            local items = JS2Items(v.priority_cost1)
            self.cfgs["CardPool_" .. v.id].SaleCost1 = items
        end

        self.cfgs["CardPool_" .. v.id].SaleCost10 = {}
        if string.IsNullOrEmpty(v.priority_cost2) ~= true then
            local items = JS2Items(v.priority_cost2)
            self.cfgs["CardPool_" .. v.id].SaleCost10 = items
        end

        local arr = string.split(v.show_token, "|")
        self.cfgs["CardPool_" .. v.id].Tokens = {}
        for i = 1, #arr do
            table.insert(self.cfgs["CardPool_" .. v.id].Tokens, tonumber(arr[i]))
        end

        self.cfgs["CardPool_" .. v.id].Tokens1 = {}
        local arr = string.split(v.show_token2, "|")
        for i = 1, #arr do
            table.insert(self.cfgs["CardPool_" .. v.id].Tokens1, tonumber(arr[i]))
        end

        self.cfgs["CardPool_" .. v.id].Tokens10 = {}
        local arr = string.split(v.show_token3, "|")
        for i = 1, #arr do
            table.insert(self.cfgs["CardPool_" .. v.id].Tokens10, tonumber(arr[i]))
        end

        local reReward1 = nil
        local reReward2 = nil
        -- self.cfgs["CardPool_" .. v.id].exRewrdBase = nil
        if not string.IsNullOrEmpty(v.ex_rewards) then
            local exRewards = {}
            local baseItem = JSToItem(v.ex_rewards)

            if not string.IsNullOrEmpty(v.repeat_item1) then
                reReward1 = JS2Items(v.repeat_item1)
            end

            if not string.IsNullOrEmpty(v.repeat_item2) then
                reReward2 = JS2Items(v.repeat_item2)
            end

            for i = 4, 1, -1 do
                local data = {
                    rarity = i + 2,
                    itype = 1,
                    itemId = baseItem.id,
                    num1 = baseItem.count,
                    num2 = baseItem.count
                }
                if reReward1 and reReward1[i] then
                    data.num2 = data.num2 + reReward1[i].count
                end
                table.insert(exRewards, data)
            end

            for i = 4, 1, -1 do
                local data = {
                    rarity = i + 2,
                    itype = 2,
                    itemId = baseItem.id,
                    num1 = baseItem.count,
                    num2 = baseItem.count
                }
                if reReward2 and reReward2[i] then
                    data.num2 = data.num2 + reReward2[i].count
                end
                table.insert(exRewards, data)
            end

            if v.type == 5 then
                local data = {
                    rarity = 6,
                    itype = 3, 
                    itemId = baseItem.id,
                    num1 = baseItem.count,
                    num2 = baseItem.count
                }
                table.insert(exRewards, data)
            end

            self.cfgs["CardPool_" .. v.id].exRewards = exRewards
        end
    end

    return self
end

function CardPoolConfig:getCfgWithId(id)
    return self.cfgs["CardPool_" .. id]
end

return CardPoolConfig

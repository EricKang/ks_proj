local GameConfig = {}
GameConfig.__index = GameConfig

local itemdata = import(".data.GameConfig")

function GameConfig.instance()
    -- body
    if GameConfig.__instance == nil then
        GameConfig.__instance = GameConfig:New()
    end

    return GameConfig.__instance
end

function GameConfig:New()
    local self = {}
    setmetatable(self, GameConfig)

    self = itemdata

    self.M3Restarts = {}
    if self.m3restart ~= "" then
        if string.find(self.m3restart, "|") == nil then
            table.insert(self.M3Restarts, tonumber(self.m3restart))
        else
            local src_arr = string.split(self.m3restart, "|")
            for k2, v2 in pairs(src_arr) do
                table.insert(self.M3Restarts, tonumber(v2))
            end
        end
    end

    self.OqResets = {}
    if self.oq_reset ~= "" then
        if string.find(self.oq_reset, "}{") == nil then
            table.insert(self.OqResets, tonumber(self.oq_reset))
        else
            local src_arr = string.split(self.oq_reset, "}{")
            for k2, v2 in pairs(src_arr) do
                v2 = string.gsub(v2, "{", "")
                v2 = string.gsub(v2, "}", "")
                local Cost = string.split(v2, "|")
                for k3, v3 in pairs(Cost) do
                    table.insert(self.OqResets, tonumber(v3))
                end
            end
        end
    end

    self.CommonCards = {}
    if self.common_card ~= "" then
        if string.find(self.common_card, "}{") == nil then
            local src_arr = string.split(self.common_card, "}{")
            for k2, v2 in pairs(src_arr) do
                v2 = string.gsub(v2, "{", "")
                v2 = string.gsub(v2, "}", "")
                local Cost = string.split(v2, "|")
                for k3, v3 in pairs(Cost) do
                    table.insert(self.CommonCards, tonumber(v3))
                end
            end
        end
    end

    self.NicknamePrice= JSToItem(self.changeid_price);

    self.Intimacy = {}
    if self.intimacy ~= "" and self.intimacy ~= nil then
        local strArr = string.split(self.intimacy, "|")
        for i, v in ipairs(strArr) do
            table.insert(self.Intimacy, tonumber(v))
        end
		end
		self.intimacy = nil
		
		self.Supports = {}
    if self.support ~= "" and self.support ~= nil then
        local strArr = string.split(self.support, "|")
        for i, v in ipairs(strArr) do
            table.insert(self.Supports, tonumber(v))
        end
		end
		self.support = nil

    return self
end

return GameConfig

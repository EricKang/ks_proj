local QuestConfig = {}

QuestConfig.__index = QuestConfig

local questdata = import(".data.Quest")
local achidata = import(".data.Achieve")
local LuaTextTransConfig = import(".LuaTextTransConfig")

function QuestConfig.instance()
    -- body
    if QuestConfig.__instance == nil then
        QuestConfig.__instance = QuestConfig:New()
    end

    return QuestConfig.__instance
end

function QuestConfig:New()
    local self = {}
    setmetatable(self, QuestConfig)

    self.cfgs = {}
    self.specialCfgs = {}
    for k, v in pairs(questdata) do
        if v.status_switch == 1 or v.status_switch == nil then
            v.name = LuaTextTransConfig.instance():getStr(v.name)
            v.desc = LuaTextTransConfig.instance():getStr(v.desc)
            if v.goal == 252 or v.goal == 2 or v.goal == 246 then
                table.insert( self.specialCfgs, v)
            end

            self.cfgs["quest_" .. v.id] = v

            self.cfgs["quest_" .. v.id].SkipTo = {}
            if v.skip_to ~= "" then
                if string.find(v.skip_to, "|") == nil then
                    table.insert(self.cfgs["quest_" .. v.id].SkipTo, tonumber(v.skip_to))
                else
                    local src_arr = string.split(v.skip_to, "|")
                    for k2, v2 in pairs(src_arr) do
                        table.insert(self.cfgs["quest_" .. v.id].SkipTo, tonumber(v2))
                    end
                end
            end

            self.cfgs["quest_" .. v.id].Rewards = {}
            if v.rewards ~= "" then
                if string.find(v.rewards, "}{") == nil then
                    v.rewards = string.gsub(v.rewards, "{", "")
                    v.rewards = string.gsub(v.rewards, "}", "")
                    local Item = JSToItem(v.rewards)
                    table.insert(self.cfgs["quest_" .. v.id].Rewards, Item)
                else
                    local src_arr = string.split(v.rewards, "}{")
                    for k2, v2 in pairs(src_arr) do
                        v2 = string.gsub(v2, "{", "")
                        v2 = string.gsub(v2, "}", "")
                        local Item = JSToItem(v2)
                        table.insert(self.cfgs["quest_" .. v.id].Rewards, Item)
                    end
                end
            end
        end
    end

    for k, v in pairs(achidata) do
        --翻译
        if v.status_switch == 1 or v.status_switch == nil then
            v.name = LuaTextTransConfig.instance():getStr(v.name)
            v.desc = LuaTextTransConfig.instance():getStr(v.desc)

            self.cfgs["quest_" .. v.id] = v

            self.cfgs["quest_" .. v.id].SkipTo = {}
            if v.skip_to ~= "" then
                if string.find(v.skip_to, "|") == nil then
                    table.insert(self.cfgs["quest_" .. v.id].SkipTo, tonumber(v.skip_to))
                else
                    local src_arr = string.split(v.skip_to, "|")
                    for k2, v2 in pairs(src_arr) do
                        table.insert(self.cfgs["quest_" .. v.id].SkipTo, tonumber(v2))
                    end
                end
            end

            self.cfgs["quest_" .. v.id].Rewards = {}
            if v.rewards ~= "" then
                if string.find(v.rewards, "}{") == nil then
                    v.rewards = string.gsub(v.rewards, "{", "")
                    v.rewards = string.gsub(v.rewards, "}", "")
                    local Item = JSToItem(v.rewards)
                    table.insert(self.cfgs["quest_" .. v.id].Rewards, Item)
                else
                    local src_arr = string.split(v.rewards, "}{")
                    for k2, v2 in pairs(src_arr) do
                        v2 = string.gsub(v2, "{", "")
                        v2 = string.gsub(v2, "}", "")
                        local Item = JSToItem(v2)
                        table.insert(self.cfgs["quest_" .. v.id].Rewards, Item)
                    end
                end
            end
        end
    end

    return self
end

function QuestConfig:getCfgWithId(id)
    if id == nil then
        return nil
    end
    if self.cfgs["quest_" .. id] == nil then
        --log(id)
        return nil
    end
    return self.cfgs["quest_" .. id]
end

return QuestConfig

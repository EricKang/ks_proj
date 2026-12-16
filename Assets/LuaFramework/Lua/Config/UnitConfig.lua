local UnitConfig = {}

UnitConfig.__index = UnitConfig

local unitdata = import(".data.Unit")
local npcdata = import(".data.Npc")
local LuaTextTransConfig = import(".LuaTextTransConfig")
local Relation2Config = import(".Relation2Config")

function UnitConfig.instance()
    -- body
    if UnitConfig.__instance == nil then
        UnitConfig.__instance = UnitConfig:New()
    end

    return UnitConfig.__instance
end

function UnitConfig:New()
    local self = {}
    setmetatable(self, UnitConfig)

    self.cfgs = {}
    self.heroCfgs = {}
    self.heroCount = 0
    for k, v in pairs(unitdata) do
        if v.status_switch == nil or v.status_switch == 1 then
            --角色翻译
            v.job_name = LuaTextTransConfig.instance():getStr(v.job_name)
            v.name = LuaTextTransConfig.instance():getStr(v.name)
            v.painter = LuaTextTransConfig.instance():getStr(v.painter)
            v.role_desc = LuaTextTransConfig.instance():getStr(v.role_desc)
            v.role_life = LuaTextTransConfig.instance():getStr(v.role_life)
            v.height = LuaTextTransConfig.instance():getStr(v.height)
            v.weight = LuaTextTransConfig.instance():getStr(v.weight)
            v.age = LuaTextTransConfig.instance():getStr(v.age)
            v.sex = LuaTextTransConfig.instance():getStr(v.sex)
            v.like = LuaTextTransConfig.instance():getStr(v.like)
            v.disgusting = LuaTextTransConfig.instance():getStr(v.disgusting)
            v.influence = LuaTextTransConfig.instance():getStr(v.influence)
            v.role_lines = LuaTextTransConfig.instance():getStr(v.role_lines)
            v.role_cv = LuaTextTransConfig.instance():getStr(v.role_cv)
            v.role_jcv = LuaTextTransConfig.instance():getStr(v.role_jcv)
            v.tag1 = LuaTextTransConfig.instance():getStr(v.role_jcv)

            v.isNpc = false
            self.cfgs["unit_" .. v.id] = v
            self.heroCfgs["hero_" .. v.id] = v
            self.heroCount = self.heroCount + 1
            v.Relations = {}

            if not string.IsNullOrEmpty(v.relation_id) then
                local lvs = string.split(v.relation_id, "|")
                -- table.insert(v.Relations, 0)
                for i, _v in ipairs(lvs) do
                    local rjo = Relation2Config.instance():getCfgById(_v)
                    if rjo then
                        table.insert(v.Relations, tonumber(_v))
                    end
                end
                v.relation_id = nil
            end

            self.cfgs["unit_" .. v.id].Skills = {}
            if v.active ~= "" then
                if string.find(v.active, "|") == nil then
                    table.insert(self.cfgs["unit_" .. v.id].Skills, tonumber(v.active))
                else
                    local src_arr = string.split(v.active, "|")
                    for k2, v2 in pairs(src_arr) do
                        table.insert(self.cfgs["unit_" .. v.id].Skills, tonumber(v2))
                    end
                end
            end

            self.cfgs["unit_" .. v.id].Resolve = {}
            if v.resolve ~= "" then
                if string.find(v.resolve, "}{") == nil then
                    v.resolve = string.gsub(v.resolve, "{", "")
                    v.resolve = string.gsub(v.resolve, "}", "")
                    local Item = JSToItem(v.resolve)
                    table.insert(self.cfgs["unit_" .. v.id].Resolve, Item)
                else
                    local src_arr = string.split(v.resolve, "}{")
                    for k2, v2 in pairs(src_arr) do
                        v2 = string.gsub(v2, "{", "")
                        v2 = string.gsub(v2, "}", "")
                        local Item = JSToItem(v2)
                        table.insert(self.cfgs["unit_" .. v.id].Resolve, Item)
                    end
                end
            end

            self.cfgs["unit_" .. v.id].Gifts = {}
            if v.hero_gift ~= "" then
                if string.find(v.hero_gift, "|") == nil then
                    table.insert(self.cfgs["unit_" .. v.id].Gifts, tonumber(v.hero_gift))
                else
                    local src_arr = string.split(v.hero_gift, "|")
                    for k2, v2 in pairs(src_arr) do
                        table.insert(self.cfgs["unit_" .. v.id].Gifts, tonumber(v2))
                    end
                end
            end

            self.cfgs["unit_" .. v.id].Emoji = {}
            if v.emoji ~= "" then
                if string.find(v.emoji, "|") == nil then
                    table.insert(self.cfgs["unit_" .. v.id].Emoji, tonumber(v.emoji))
                else
                    local src_arr = string.split(v.emoji, "|")
                    for k2, v2 in pairs(src_arr) do
                        table.insert(self.cfgs["unit_" .. v.id].Emoji, tonumber(v2))
                    end
                end
            end

            self.cfgs["unit_" .. v.id].Pos1 = {}
            if v.pos1 ~= "" then
                if string.find(v.pos1, "|") == nil then
                    table.insert(self.cfgs["unit_" .. v.id].Pos1, tonumber(v.pos1))
                else
                    local src_arr = string.split(v.pos1, "|")
                    self.cfgs["unit_" .. v.id].Pos1["x"] = tonumber(src_arr[1])
                    self.cfgs["unit_" .. v.id].Pos1["y"] = tonumber(src_arr[2])
                    self.cfgs["unit_" .. v.id].Pos1["z"] = tonumber(src_arr[3])
                end
            end

            self.cfgs["unit_" .. v.id].Pos2 = {}
            if v.pos2 ~= "" then
                if string.find(v.pos2, "|") == nil then
                    table.insert(self.cfgs["unit_" .. v.id].Pos2, tonumber(v.pos2))
                else
                    local src_arr = string.split(v.pos2, "|")
                    self.cfgs["unit_" .. v.id].Pos2["x"] = tonumber(src_arr[1])
                    self.cfgs["unit_" .. v.id].Pos2["y"] = tonumber(src_arr[2])
                    self.cfgs["unit_" .. v.id].Pos2["z"] = tonumber(src_arr[3])
                end
            end

            self.cfgs["unit_" .. v.id].Pos3 = {}
            if v.pos3 ~= "" then
                if string.find(v.pos3, "|") == nil then
                    table.insert(self.cfgs["unit_" .. v.id].Pos3, tonumber(v.pos3))
                else
                    local src_arr = string.split(v.pos3, "|")
                    self.cfgs["unit_" .. v.id].Pos3["x"] = tonumber(src_arr[1])
                    self.cfgs["unit_" .. v.id].Pos3["y"] = tonumber(src_arr[2])
                    self.cfgs["unit_" .. v.id].Pos3["z"] = tonumber(src_arr[3])
                end
            end
        end
    end
    for k, v in pairs(npcdata) do
        --翻译
        v.name = LuaTextTransConfig.instance():getStr(v.name)
        v.npc_desc = LuaTextTransConfig.instance():getStr(v.npc_desc)
        v.npc_info = LuaTextTransConfig.instance():getStr(v.npc_info)

        v.isNpc = true
        self.cfgs["unit_" .. v.id] = v
    end

    self.Fetters = {}
    for k, v in pairs(self.heroCfgs) do
        for k2, jbid in pairs(v.Relations) do
            if self.Fetters[jbid] == nil then
                self.Fetters[jbid] = {}
                table.insert(self.Fetters[jbid], v.id)
            else
                table.insert(self.Fetters[jbid], v.id)
            end
        end
    end
    return self
end

function UnitConfig:getHeroCfgs()
    return self.heroCfgs
end

function UnitConfig:getCfgs()
    return self.cfgs
end

function UnitConfig:getHeroCfgById(_id)
    if _id == nil then
        return nil
    end
    local hero = self.heroCfgs["hero_" .. _id]
    if hero == nil then
        print("hero is nil " .. _id)
    end
    return hero
end

function UnitConfig:getCfgWithId(id)
    if id == nil then
        return nil
    end
    local unit = self.cfgs["unit_" .. id]
    if unit == nil then
        print("unit cfg is nil " .. id)
    end
    return self.cfgs["unit_" .. id]
end

function UnitConfig:getUnitNameWithId(id)
    if id == nil then
        return ""
    end
    local cfg = self.cfgs["unit_" .. id]
    if cfg ~= nil then
        --翻译
        cfg.name = LuaTextTransConfig.instance():getStr(cfg.name)

        return cfg.name
    end
    return ""
end

function UnitConfig:getFetterCfgs()
    return self.Fetters
end

return UnitConfig

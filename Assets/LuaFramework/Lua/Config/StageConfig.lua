local StageConfig = {}

StageConfig.__index = StageConfig

local stagedata = import(".data.Stage")
local exStageData = import(".data.ExStage")
local LuaTextTransConfig = import(".LuaTextTransConfig")


function StageConfig.instance()
    -- body
    if StageConfig.__instance == nil then
        StageConfig.__instance = StageConfig:New()
    end

    return StageConfig.__instance
end

function StageConfig:New()
    local self = {}
    setmetatable(self, StageConfig)

    self.cfgs = {}
    self.unlockDic = {}
    for k, v in pairs(stagedata) do
        self:handleStageData(v)
    end

    self.infPerRewards = {} --????(personal)
    self.infSerRewards = {} --????(server)
    self.infSerFPReward = {} --??????(server first pass)
    self.infCAReward = {} --??(competition area)??

    self.minInfSID = 9999999
    if exStageData then
        for k, v in pairs(exStageData) do
            if v.status_switch == 1 or v.status_switch == nil then
                if v.id < self.minInfSID then
                    self.minInfSID = v.id
                end
                self:handleStageData(v)
                self:handleInfinityData(v)
            end
        end
    end

    return self
end

function StageConfig:handleInfinityData(v)
    if v.status_switch == 1 or v.status_switch == nil then
        if not string.IsNullOrEmpty(v.self_stagesrew) then
            local id = v.id
            local items = JS2Items(v.self_stagesrew)
            self.infPerRewards[tostring(id)] = items
        end
        if not string.IsNullOrEmpty(v.ser_stagesrew) then
            local id = v.id
            local items = JS2Items(v.ser_stagesrew)
            self.infSerRewards[tostring(id)] = items
        end
        if not string.IsNullOrEmpty(v.zonef10_rewards) then
            local id = v.id
            local items = JS2Items(v.zonef10_rewards)
            self.infCAReward[tostring(id)] = items
        end
        if not string.IsNullOrEmpty(v.ser_fstrew) then
            local id = v.id
            local items = JS2Items(v.ser_fstrew)
            self.infSerFPReward[tostring(id)] = items
        end
    end
end

function StageConfig:getInfinityPersonalReward(minSid, maxSid)
    local rewards = {}
    for id = minSid, maxSid do
        if self.infPerRewards[tostring(id)] ~= nil then
            for k, item in pairs(self.infPerRewards[tostring(id)]) do
                if rewards[tostring(item.id)] == nil then
                    rewards[tostring(item.id)] = 0
                end
                rewards[tostring(item.id)] = rewards[tostring(item.id)] + item.count
            end
        end
    end
    return rewards
end

function StageConfig:getInfinityServerReward(minSid, maxSid)
    local rewards = {}
    for id = minSid, maxSid do
        if self.infSerRewards[tostring(id)] ~= nil then
            for k, item in pairs(self.infSerRewards[tostring(id)]) do
                if rewards[tostring(item.id)] == nil then
                    rewards[tostring(item.id)] = 0
                end
                rewards[tostring(item.id)] = rewards[tostring(item.id)] + item.count
            end
        end
    end
    return rewards
end

function StageConfig:getServerRewardFloor(sid)
    local floors = {}
    for k, v in pairs(self.infSerRewards) do
        if tonumber(k) <= sid then
            table.insert(floors, tonumber(k))
        end
    end
    return floors
end

function StageConfig:getPersonalRewardFloor(sid)
    local floors = {}
    for k, v in pairs(self.infPerRewards) do
        if tonumber(k) <= sid then
            table.insert(floors, tonumber(k))
        end
    end
    return floors
end

function StageConfig:handleStageData(v)
    if v.status_switch == 1 or v.status_switch == nil or inWhiteList() then
        --翻译
        v.name = LuaTextTransConfig.instance():getStr(v.name)
        v.desc = LuaTextTransConfig.instance():getStr(v.desc)

        self.cfgs["stage_" .. v.id] = v

        self.cfgs["stage_" .. v.id].UIPos = {}
        if v.ui_pos ~= "" then
            if string.find(v.ui_pos, "|") == nil then
                table.insert(self.cfgs["stage_" .. v.id].UIPos, tonumber(v.ui_pos))
            else
                local src_arr = string.split(v.ui_pos, "|")
                for k2, v2 in pairs(src_arr) do
                    table.insert(self.cfgs["stage_" .. v.id].UIPos, tonumber(v2))
                end
            end
        end

        self.cfgs["stage_" .. v.id].Support = {}
        if v.support ~= "" then
            if string.find(v.support, "|") == nil then
                table.insert(self.cfgs["stage_" .. v.id].Support, tonumber(v.support))
            else
                local src_arr = string.split(v.support, "|")
                for k2, v2 in pairs(src_arr) do
                    table.insert(self.cfgs["stage_" .. v.id].Support, tonumber(v2))
                end
            end
        end

        self.cfgs["stage_" .. v.id].Npc = {}
        if v.npc ~= "" then
            if string.find(v.npc, "|") == nil then
                table.insert(self.cfgs["stage_" .. v.id].Npc, tonumber(v.npc))
            else
                local src_arr = string.split(v.npc, "|")
                for k2, v2 in pairs(src_arr) do
                    table.insert(self.cfgs["stage_" .. v.id].Npc, tonumber(v2))
                end
            end
        end

        self.cfgs["stage_" .. v.id].Size = {}
        if v.size ~= "" then
            if string.find(v.size, "|") == nil then
                table.insert(self.cfgs["stage_" .. v.id].Size, tonumber(v.size))
            else
                local src_arr = string.split(v.size, "|")
                for k2, v2 in pairs(src_arr) do
                    table.insert(self.cfgs["stage_" .. v.id].Size, tonumber(v2))
                end
            end
        end

        self.cfgs["stage_" .. v.id].Drops = {}
        if not string.IsNullOrEmpty(v.drop) then
            for str in string.gmatch(v.drop, "%d+|%d+[#%d]*") do
                local itemStr = string.split(str, "#")
                local Item = JSToItem(itemStr[1])
                Item.rate = tonumber(itemStr[2]) or 100
                table.insert(self.cfgs["stage_" .. v.id].Drops, Item)
            end
        end

        self.cfgs["stage_" .. v.id].KillDrops = {}
        if not string.IsNullOrEmpty(v.kill_rewards) then
            for str in string.gmatch(v.kill_rewards, "%d+|%d+[#%d]*") do
                local itemStr = string.split(str, "#")
                local Item = JSToItem(itemStr[1])
                Item.rate = tonumber(itemStr[2]) or 100
                table.insert(self.cfgs["stage_" .. v.id].KillDrops, Item)
            end
        end

        self.cfgs["stage_" .. v.id].WinRewards = {}
        if not string.IsNullOrEmpty(v.win_rewards) then
            if string.find(v.win_rewards, "}{") == nil then
                v.win_rewards = string.gsub(v.win_rewards, "{", "")
                v.win_rewards = string.gsub(v.win_rewards, "}", "")
                local itemStr = string.split(v.win_rewards, "#")
                local Item = JSToItem(itemStr[1])
                table.insert(self.cfgs["stage_" .. v.id].WinRewards, Item)
            else
                local src_arr = string.split(v.win_rewards, "}{")
                for k2, v2 in pairs(src_arr) do
                    v2 = string.gsub(v2, "{", "")
                    v2 = string.gsub(v2, "}", "")
                    local itemStr = string.split(v2, "#")
                    local Item = JSToItem(itemStr[1])
                    table.insert(self.cfgs["stage_" .. v.id].WinRewards, Item)
                end
            end
        end

        self.cfgs["stage_" .. v.id].Cond1Rewards = {}
        if not string.IsNullOrEmpty(v.cond1_rewards) then
            if string.find(v.cond1_rewards, "}{") == nil then
                v.cond1_rewards = string.gsub(v.cond1_rewards, "{", "")
                v.cond1_rewards = string.gsub(v.cond1_rewards, "}", "")
                local itemStr = string.split(v.cond1_rewards, "#")
                local Item = JSToItem(itemStr[1])
                table.insert(self.cfgs["stage_" .. v.id].Cond1Rewards, Item)
            else
                local src_arr = string.split(v.cond1_rewards, "}{")
                for k2, v2 in pairs(src_arr) do
                    v2 = string.gsub(v2, "{", "")
                    v2 = string.gsub(v2, "}", "")
                    local itemStr = string.split(v2, "#")
                    local Item = JSToItem(itemStr[1])
                    table.insert(self.cfgs["stage_" .. v.id].Cond1Rewards, Item)
                end
            end
        end

        self.cfgs["stage_" .. v.id].Unlocks = {}
        if type(v.unlock) == "number" then
            table.insert(self.cfgs["stage_" .. v.id].Unlocks, v.unlock)
        elseif type(v.unlock) == "string" then
            if not string.IsNullOrEmpty(v.unlock) then
                if string.find(v.unlock, "|") then
                    local arr = string.split(v.unlock, "|")
                    for i, _v in ipairs(arr) do
                        table.insert(self.cfgs["stage_" .. v.id].Unlocks, tonumber(_v))
                    end
                else
                    table.insert(self.cfgs["stage_" .. v.id].Unlocks, tonumber(v.unlock))
                end
            end
        end

        for _, sid in pairs(self.cfgs["stage_" .. v.id].Unlocks) do
            if self.unlockDic["unlockDic" .. sid] == nil then
                self.unlockDic["unlockDic" .. sid] = {}
            end
            table.insert(self.unlockDic["unlockDic" .. sid], v.id)
        end

        self.cfgs["stage_" .. v.id].AttrFix = {
            hp = 0,
            atk = 0,
            def1 = 0,
            def2 = 0,
            luck = 0
        }
        if type(v.unlock) == "string" then
            if not string.IsNullOrEmpty(v.attr_rate) then
                local arr = string.split(v.attr_rate, "|")
                if #arr == 5 then
                    self.cfgs["stage_" .. v.id].AttrFix.hp = tonumber(arr[1]) or 0
                    self.cfgs["stage_" .. v.id].AttrFix.atk = tonumber(arr[2]) or 0
                    self.cfgs["stage_" .. v.id].AttrFix.def1 = tonumber(arr[3]) or 0
                    self.cfgs["stage_" .. v.id].AttrFix.def2 = tonumber(arr[4]) or 0
                    self.cfgs["stage_" .. v.id].AttrFix.luck = tonumber(arr[5]) or 0
                end
            end
        end
    end
end

function StageConfig:getCfgWithId(id)
    if id == nil then
        return nil
    end

    return self.cfgs["stage_" .. id]
end

--??id????????
function StageConfig:getUnlockIds(id)
    if id == nil then
        return nil
    end

    return self.unlockDic["unlockDic" .. id]
end

return StageConfig

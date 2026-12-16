local NewBaseBuildConfig = {}

NewBaseBuildConfig.__index = NewBaseBuildConfig

local basebuildingdata = import(".data.BaseBuilding2")
local LuaTextTransConfig = import(".LuaTextTransConfig")
function NewBaseBuildConfig.instance()
    -- body
    if NewBaseBuildConfig.__instance == nil then
        NewBaseBuildConfig.__instance = NewBaseBuildConfig:New()
    end

    return NewBaseBuildConfig.__instance
end

function NewBaseBuildConfig:New()
    local self = {}
    setmetatable(self, NewBaseBuildConfig)

    self.cfgs = {}
    for k, v in pairs(basebuildingdata) do
        --翻译
        v.name = LuaTextTransConfig.instance():getStr(v.name)

        self.cfgs["building_" .. v.id] = v
        -- print("building_"..v.id)
        if v.id == 104 then
            self:initRoomUnlockCfgs(v)
        end
    end
    return self
end

function NewBaseBuildConfig:initRoomUnlockCfgs(bcfg)
    self.roomUnlockCfg = {}
    for k, v in pairs(bcfg.BuildingFun) do
        local roomids = string.split(v.rooms_id, "|")
        for index, val in pairs(roomids) do
            if self.roomUnlockCfg[val] == nil then
                local outPutItems = JS2Items(v.output)
                local visitRewards = JS2Items(v.visit_rew)
                local heroCapacity = string.split(v.hero_capacity, "|")
                local temp = {
                    id = tonumber(val),
                    unlockLevel = v.level,
                    output = outPutItems[index],
                    visitReward = visitRewards[index],
                    unlockItem = nil,
                    output_interval = v.output_interval,
                    heroMax = v.heroes,
                    oneHeroCapacity = tonumber(heroCapacity[index])
                }
                self.roomUnlockCfg[val] = temp
            end
        end
    end
end

function NewBaseBuildConfig:getRoomUnlockCfg(rid)
    if rid == 10404 then
        local lvFunc = self:getFuncByLv(104, 1)
        return {
            id = rid,
            output = JSToItem(lvFunc.sproom_output),
            visitReward = JSToItem(lvFunc.sproom_visit_rew),
            output_interval = lvFunc.output_interval,
            unlockItem = JSToItem(lvFunc.sproom_unlock),
            unlockLevel = 1,
            heroMax = lvFunc.heroes,
            oneHeroCapacity = lvFunc.sproom_hero_capacity,
        }
    else
        return self.roomUnlockCfg[tostring(rid)]
    end
end

function NewBaseBuildConfig:getCfgWithId(id)
    -- print("building_"..id)
    return self.cfgs["building_" .. id]
end

function NewBaseBuildConfig:getFuncByLv(id, lv)
    local cfg = self:getCfgWithId(id)
    if cfg == nil then
        return 0
    end

    for k, v in pairs(cfg.BuildingFun) do
        if v.level == lv then
            return v
        end
    end
end

function NewBaseBuildConfig:getUnlockLvById(id, lv)
    local cfg = self:getCfgWithId(id)
    if cfg == nil then
        return 0
    end

    local levelCfg = nil
    for k, v in pairs(cfg.BuildingFun) do
        if v.level == lv then
            levelCfg = v
            break
        end
    end

    if levelCfg then
        local conds = string.split(levelCfg.build_cond, "&")
        local cond = string.split(conds[1], "|")
        return tonumber(cond[2]) or 0
    else
        return 0
    end
end

function NewBaseBuildConfig:getBathRoomCfg(rid, blv)
    local lvFunc = nil
    if rid == 10404 then
        lvFunc = self:getFuncByLv(104, blv)
        return {
            id = rid,
            output = JSToItem(lvFunc.sproom_output),
            visitReward = JSToItem(lvFunc.sproom_visit_rew),
            output_interval = lvFunc.output_interval,
            heroMax = lvFunc.heroes,
            oneHeroCapacity = lvFunc.sproom_hero_capacity,
            unlockItem = JSToItem(lvFunc.sproom_unlock),
            unlockLevel = 1,
        }
    else
        local unlockCfg = self:getRoomUnlockCfg(rid) or {}
        local unlockLv = unlockCfg.unlockLevel or 1
        if blv >= unlockLv then
            lvFunc = self:getFuncByLv(104, blv)
            local outPutItems = JS2Items(lvFunc.output)
            local visitRewards = JS2Items(lvFunc.visit_rew)
            local heroCapacity = string.split(lvFunc.hero_capacity, "|")
            local index = rid % 10
            return {
                id = tonumber(rid),
                unlockLevel = lvFunc.level,
                output = outPutItems[index],
                visitReward = visitRewards[index],
                unlockItem = nil,
                output_interval = lvFunc.output_interval,
                heroMax = lvFunc.heroes,
                oneHeroCapacity = heroCapacity[index],
            }
        else
            return unlockCfg
        end
    end
end

function NewBaseBuildConfig:getUnlockCostByBidAndLv(id, lv)
    local cfg = self:getCfgWithId(id)
    if cfg == nil then
        return nil
    end

    local levelCfg = nil
    for k, v in pairs(cfg.BuildingFun) do
        if v.level == lv then
            levelCfg = v
            break
        end
    end

    if id == 101 and lv > 1 then
        return levelCfg.build_cost2
    else
        return levelCfg.build_cost
    end
end

return NewBaseBuildConfig

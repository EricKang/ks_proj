local PuppetRewardConfig = {}

PuppetRewardConfig.__index = PuppetRewardConfig

local data = import(".data.AsyncPVP2")

function PuppetRewardConfig.instance(serdata, reset)
    -- body
    if PuppetRewardConfig.__instance == nil then
        PuppetRewardConfig.__instance = PuppetRewardConfig:New(serdata)
    else
        if serdata then
            PuppetRewardConfig.__instance:setCfgs(serdata)
        end

        if reset then
            PuppetRewardConfig.__instance = PuppetRewardConfig:New()
        end
    end

    return PuppetRewardConfig.__instance
end

function PuppetRewardConfig:setCfgs(data)
    self.cfgs = {}
    for k, v in pairs(data) do
        local cfg = {}
        local conds = string.split(v.rank_cond, "|")
        if #conds == 2 then
            cfg.top = tonumber(conds[1])
            cfg.bot = tonumber(conds[2])
        else
            cfg.top = tonumber(conds[1])
            cfg.bot = tonumber(conds[1])
        end
        cfg.dailyReward = self:dataToItem(v.rew_item1)

        local minuteRewrd = self:dataToItem(v.rew_item2)
        cfg.hourReward = {
            id = minuteRewrd.id,
            count = FloorNum((minuteRewrd.count or 0) * 60)
        }
        cfg.seasonReward = self:dataToItem(v.rew_item3)
        cfg.id = k
        table.insert(self.cfgs, cfg)
    end

    local emeptyTop = 1001
    if #self.cfgs > 0 then
        emeptyTop = self.cfgs[#self.cfgs].bot + 1
    end
    self.emptyReward = {
        dailyReward = {id = 211, count = 0},
        hourReward = {id = 211, count = 0},
        seasonReward = {id = 2, count = 0},
        id = 0,
        bot = 999999,
        top = emeptyTop
    }
end

function PuppetRewardConfig:New(serdata)
    local self = {}
    setmetatable(self, PuppetRewardConfig)

    local sourceData = data
    if serdata ~= nil then
        sourceData = serdata
    end

    self:setCfgs(sourceData)
    return self
end

function PuppetRewardConfig:dataToItem(data)
    local temp = {id = 0, count = 0}
    if type(data) == "string" then
        temp = JSToItem(data)
    elseif type(data) == "table" then
        for k, v in pairs(data) do
            temp.id = tonumber(k) or 0
            temp.count = tonumber(v) or 0
        end
    end

    return temp
end

function PuppetRewardConfig:getCfgByRank(rank)
    if rank == nil then
        return nil
    end
    for k, v in pairs(self.cfgs) do
        if rank >= v.top and rank <= v.bot then
            return v
        end
    end

    return self.emptyReward
end

function PuppetRewardConfig:getSeasonRewardCountWhenUp(origRank, nowRank)
    local lv = nowRank
    -- local count = 0
    local rewards = {}
    while lv <= origRank do
        local cfg = self:getCfgByRank(lv)
        local tempLv = nil
        local k = 0
        if cfg.bot < origRank then
            tempLv = cfg.bot
            k = 1
        else
            tempLv = origRank
        end
        if rewards[tostring(cfg.seasonReward.id)] == nil then
            rewards[tostring(cfg.seasonReward.id)] = 0
        end
        rewards[tostring(cfg.seasonReward.id)] = rewards[tostring(cfg.seasonReward.id)] + (tempLv - lv + k) * cfg.seasonReward.count or 0
        lv = tempLv + 1
    end
    return rewards
end

return PuppetRewardConfig

local BaseRoom = {}

BaseRoom.__index = BaseRoom

local BaseDecorate = import("Config.data.BaseDecorate")

function BaseRoom:New(data, building)
    local self = {}
    setmetatable(self, BaseRoom)

    self:refreshMe(data, building)

    return self
end

function BaseRoom:refreshMe(data, building)
    self.building = building
    self.uid = building.uid
    self.bid = building.bid
    self.rid = data.id
    self.skin = data.skin
    self.rtype = data.rtype
    self.decorates = data.decorates
    self.rew_time = data.rew_time
    self.rew_count = data.rew_count
    self.rew_itemid = data.rew_itemid
    self.is_click = data.is_click
    self:resetHeros(data.heros)
end

function BaseRoom:resetHeros(heros)
    if self.heros == nil then
        self.heros = {}
    end
    if self.uid == GBIns.id then
        for k, v in pairs(self.heros) do
            local hid = v.hid
            local hero = GBIns:getHeroWithHeroId(hid)
            hero:setBaseDuty(nil, nil)
        end
    end

    table.Clear(self.heros)
    for k, v in pairs(heros) do
        if self.uid == GBIns.id then
            local hid = v.hid
            local hero = GBIns:getHeroWithHeroId(hid)
            hero:setBaseDuty(self.bid, self.rid)
        end
        table.insert(self.heros, v)
    end
end

function BaseRoom:getUsingDecorate(dtype)
    local decorate = nil
    for k, v in pairs(self.decorates) do
        if v.type == dtype then
            for _, cfg in pairs(BaseDecorate) do
                if v.id == cfg.id then
                    local useTime = v.rew_time
                    local duration = cfg.duration or 0
                    local now = GBIns:GetServerTime()
                    local passTime = now - useTime
                    local leftTime = duration - passTime
                    if leftTime > 0 then
                        return v
                    end
                end
            end
        end
    end

    return decorate
end

return BaseRoom

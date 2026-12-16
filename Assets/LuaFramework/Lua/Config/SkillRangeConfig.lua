local SkillRangeConfig = {}

SkillRangeConfig.__index = SkillRangeConfig
local rngdata = import(".data.SkillRange")

function SkillRangeConfig.instance()
    if SkillRangeConfig.__instance == nil then
        SkillRangeConfig.__instance = SkillRangeConfig:New()
    end

    return SkillRangeConfig.__instance
end

function SkillRangeConfig:New()
    local self = {}
    setmetatable(self, SkillRangeConfig)

    self.cfgs = {}
    for i, v in ipairs(rngdata) do
        self.cfgs["skillrng_" .. v.id] = self:Convert(v)
    end
    return self
end

function SkillRangeConfig:Convert(data)
    local cfg = {}
    cfg.Points = {}
    cfg.Types = {}

    for i, v in ipairs(data.pos) do
        local ss = string.split(v, "|")
        local x = tonumber(ss[1])
        local y = tonumber(ss[2])
        local p = {X = x, Y = y}
        table.insert(cfg.Points, p)

        local Type = 0
        if ss[3] == "&" then
            Type = 0
        elseif ss[3] == "*" then
            Type = 1
        elseif ss[3] == "$" then
            Type = 2
        end
        table.insert(cfg.Types, Type)
    end

    return cfg
end

function SkillRangeConfig:getCfgWithId(id)
    return self.cfgs["skillrng_" .. id]
end

return SkillRangeConfig

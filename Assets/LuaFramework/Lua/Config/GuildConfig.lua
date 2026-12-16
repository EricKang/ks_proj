local GuildConfig = {}

GuildConfig.__index = GuildConfig;

local data = import(".data.Guild")

function GuildConfig.instance()
	-- body
	if GuildConfig.__instance == nil then
		GuildConfig.__instance = GuildConfig:New();
	end

	return GuildConfig.__instance;
end

function GuildConfig:New() 
    local self = {};    
    setmetatable(self, GuildConfig);

	self.cfgs = {}
	for k, v in pairs(data) do
		local arr = (v.attr and {string.split(v.attr, "|")} or {{}})[1]
		v.hp = tonumber(arr[1]) or 0
		v.atk = tonumber(arr[2]) or 0
		v.def1 = tonumber(arr[3]) or 0
		v.def2 = tonumber(arr[4]) or 0
		table.insert(self.cfgs, v)
	end

    return self;
end

function GuildConfig:getCfgByLv(lv)
	if lv == nil then
		return nil
	end

	return self.cfgs[tonumber(lv)]
end

function GuildConfig:getMaxPlayerByLv(lv)
	local cfg = self:getCfgByLv(lv)
	local maxNum = 0
    if cfg ~= nil then
        maxNum = cfg.max_players
	end
	return maxNum
end

function GuildConfig:getConfigs()
	return self.cfgs
end
return GuildConfig

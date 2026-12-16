local FavorConfig = {}

FavorConfig.__index = FavorConfig;

local favorData = import(".data.Favor")

function FavorConfig.instance()
	-- body
	if FavorConfig.__instance == nil then
		FavorConfig.__instance = FavorConfig:New();
	end

	return FavorConfig.__instance;
end

function FavorConfig:New() 
    local self = {};    
    setmetatable(self, FavorConfig);

	self.cfgs = {}
	self.lvMax = #favorData
	self.stageUnlock = {}
	for i,v in ipairs(favorData) do
		self.cfgs["favor_"..v.id] = v
		if v.hero_stage ~= nil then
			table.insert(self.stageUnlock, v.id)
		end
	end

    return self;
end

function FavorConfig:getCfgById(_id)
	if _id == nil then
		return
	end
	return self.cfgs['favor_'.._id]
end

function FavorConfig:getNextUnlockLv(llv)
	for k, v in pairs(self.stageUnlock) do
		if llv < v then
			return v
		end
	end
	return nil
end

function FavorConfig:getCfgs()
	return self.cfgs
end

return FavorConfig

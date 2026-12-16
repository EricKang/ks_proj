local SkinConfig = {}

local data = import(".data.Skin")

SkinConfig.__index = SkinConfig;

function SkinConfig.instance()
	-- body
	if SkinConfig.__instance == nil then
		SkinConfig.__instance = SkinConfig:New();
	end

	return SkinConfig.__instance;
end

function SkinConfig:New() 
    local self = {};    
    setmetatable(self, SkinConfig);

	self.cfgs = {}
	self.itemKeyCfg = {}
	self.heroKeyCfg = {}
	for k, v in pairs(data) do
		local arr = string.split(v.source_type, "|")
		v.sType = tonumber(arr[1])
		v.sValue = tonumber(arr[2])

		self.cfgs["s" .. v.id] = v
		self.itemKeyCfg["i" .. v.item_id] = v

		if v.hero_id~= nil then
			if self.heroKeyCfg["h" .. v.hero_id] == nil then
				self.heroKeyCfg["h" .. v.hero_id] = {}
			end
			if v.sType ~= 4 then
				table.insert(self.heroKeyCfg["h" .. v.hero_id], v)
			end
		end
	end

    return self;
end

function SkinConfig:getCfgBySkinId(sid)
	if sid == nil then
		return sid
	end

	return self.cfgs["s" .. sid]
end

function SkinConfig:getCfgByItemId(itemid)
	if itemid == nil then
		return nil
	end

	return self.itemKeyCfg["i" .. itemid]
end

function SkinConfig:getSkinArrByHeroId(heroid)
	if heroid == nil then
		return nil
	end

	return self.heroKeyCfg["h" .. heroid]
end
return SkinConfig

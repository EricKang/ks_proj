local ItemSourceConfig = {
}


ItemSourceConfig.__index = ItemSourceConfig;

local itemdata = import(".data.ItemSource");

function ItemSourceConfig.instance()
	-- body
	if ItemSourceConfig.__instance == nil then
		ItemSourceConfig.__instance = ItemSourceConfig:New();
	end

	return ItemSourceConfig.__instance;
end

function ItemSourceConfig:New()
	local self = {}; 
    setmetatable(self, ItemSourceConfig); 

    self.cfgs = {}
	for k,v in pairs(itemdata) do
		if v.status_switch == nil or v.status_switch == 1 then
			table.insert( self.cfgs,v)
		end
			-- self.cfgs["ItemSourceConfig_"..v.itemid] = v;
			-- self.cfgs["ItemSourceConfig_"..v.id].Pars = {};

			-- if self.cfgs["ItemSourceConfig_"..v.id].par_type ~= "" then
			-- 	if string.find(self.cfgs["ItemSourceConfig_"..v.id].par_type , "|") == nil then
			-- 		table.insert( self.cfgs["ItemSourceConfig_"..v.id].Pars, tonumber(self.cfgs["ItemSourceConfig_"..v.id].par_type) )
			-- 	else
		
			-- 		local src_arr = string.split( self.cfgs["ItemSourceConfig_"..v.id].par_type , '|' )
			-- 		for k2,v2 in pairs(src_arr) do
			-- 			table.insert( self.cfgs["ItemSourceConfig_".. v.id].Pars, tonumber(v2) )
			-- 		end
			-- 	end
			-- end
		end
	return self
end

function ItemSourceConfig:getItemCfgWithId(id)
	return self.cfgs["ItemSourceConfig_"..id];
end

return ItemSourceConfig;
local OfflineQuest = {
}


OfflineQuest.__index = OfflineQuest;

local itemdata = import(".data.OfflineQuest");
local LuaTextTransConfig = import(".LuaTextTransConfig");

function OfflineQuest.instance()
	-- body
	if OfflineQuest.__instance == nil then
		OfflineQuest.__instance = OfflineQuest:New();
	end

	return OfflineQuest.__instance;
end

function OfflineQuest:New()
	local self = {}; 
    setmetatable(self, OfflineQuest); 

    self.cfgs = {}
	for k,v in pairs(itemdata) do
		
		--翻译
		v.name=LuaTextTransConfig.instance():getStr(v.name);

		self.cfgs["OfflineQuest_"..v.id] = v;

		v.Recmds = {};
		if v.recmd_par ~= nil then
			v.recmd_par = string.gsub(v.recmd_par,'{','')
			v.recmd_par = string.gsub(v.recmd_par,'}','')
			if string.find(v.recmd_par , "|") == nil then
				table.insert( v.Recmds, tonumber(v.recmd_par) )
			else
				local src_arr = string.split( v.recmd_par , '|' )
				for k2,v2 in pairs(src_arr) do
					table.insert( v.Recmds, tonumber(v2) )
				end
			end
		end

		v.Chance = {};
		if v.chance ~= nil then
			v.chance = string.gsub(v.chance,'{','')
			v.chance = string.gsub(v.chance,'}','')
			if string.find(v.chance , "|") == nil then
				table.insert( v.Chance, tonumber(v.chance) )
			else
				local src_arr = string.split( v.chance , '|' )
				for k2,v2 in pairs(src_arr) do
					table.insert( v.Chance, tonumber(v2) )
				end
			end
		end

		v.Reward1 = {};
		if v.reward1 ~= nil then
			v.reward1 = string.gsub(v.reward1,'{','')
			v.reward1 = string.gsub(v.reward1,'}','')
			if string.find(v.reward1 , "|") == nil then
				table.insert( v.Reward1, tonumber(v.reward1) )
			else
				local src_arr = string.split( v.reward1 , '|' )
				for k2,v2 in pairs(src_arr) do
					table.insert( v.Reward1, tonumber(v2) )
				end
			end
		end

		v.Reward2 = {};
		if v.reward2 ~= nil then
			v.reward2 = string.gsub(v.reward2,'{','')
			v.reward2 = string.gsub(v.reward2,'}','')
			if string.find(v.reward2 , "|") == nil then
				table.insert( v.Reward2, tonumber(v.reward2) )
			else
				local src_arr = string.split( v.reward2 , '|' )
				for k2,v2 in pairs(src_arr) do
					table.insert( v.Reward2, tonumber(v2) )
				end
			end
		end

		v.Cost1 = {};
		if v.cost_item1 ~= nil then
			v.cost_item1 = string.gsub(v.cost_item1,'{','')
			v.cost_item1 = string.gsub(v.cost_item1,'}','')
			if string.find(v.cost_item1 , "|") == nil then
				table.insert( v.Cost1, tonumber(v.cost_item1) )
			else
				local src_arr = string.split( v.cost_item1 , '|' )
				for k2,v2 in pairs(src_arr) do
					table.insert( v.Cost1, tonumber(v2) )
				end
			end
		end

		v.Cost2 = {};
		if v.cost_item2 ~= nil then
			v.cost_item2 = string.gsub(v.cost_item2,'{','')
			v.cost_item2 = string.gsub(v.cost_item2,'}','')
			if string.find(v.cost_item2 , "|") == nil then
				table.insert( v.Cost2, tonumber(v.cost_item2) )
			else
				local src_arr = string.split( v.cost_item2 , '|' )
				for k2,v2 in pairs(src_arr) do
					table.insert( v.Cost2, tonumber(v2) )
				end
			end
		end

	end
	
    return self
end

function OfflineQuest:getItemCfgWithId(id)
	if id == nil then
		return nil
	end
	return self.cfgs["OfflineQuest_"..id];
end

return OfflineQuest;
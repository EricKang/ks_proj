local ChapterConfig = {}



ChapterConfig.__index = ChapterConfig;
local StageConfig = import(".StageConfig")

local Chapterdata = import(".data.Chapter");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function ChapterConfig.instance()
	-- body
	if ChapterConfig.__instance == nil then
		ChapterConfig.__instance = ChapterConfig:New();
	end

	return ChapterConfig.__instance;
end

function ChapterConfig:New()
	local self = {}; 
    setmetatable(self, ChapterConfig); 

	self.cfgs = {}
	MAXCHAPTER = 0
	for k,v in pairs(Chapterdata) do
		if v.status_switch == 1 or v.status_switch == nil or inWhiteList() then
			if v.type == 1 then
				if v.id > MAXCHAPTER then
					MAXCHAPTER = v.id
				end
			end

			v.name=LuaTextTransConfig.instance():getStr(v.name);

			self.cfgs["Chapter_"..v.id] = v;


			--异质研究 关卡拆分
			if v.type==4 then

				self.cfgs["Chapter_"..v.id].StageIds = {};

				local sids=ConvertToItemStr(v.stages);

				for i=1,#sids do
					local newId=v.id+9999+i;
					self.cfgs["Chapter_"..newId]={};
					self.cfgs["Chapter_"..newId].id = newId;
					self.cfgs["Chapter_"..newId].StageIds = {};
					self.cfgs["Chapter_"..newId].type=9999;
					self.cfgs["Chapter_"..newId].UIPos = {};
					self.cfgs["Chapter_"..newId].OpenDays = {};
					self.cfgs["Chapter_"..newId].UiScale = {};
					self.cfgs["Chapter_"..newId].map = v.map;
					self.cfgs["Chapter_"..newId].map_name = v.map_name;
					self.cfgs["Chapter_"..newId].pos_area = v.pos_area;
					self.cfgs["Chapter_"..newId].day_rewards = v.day_rewards;
					self.cfgs["Chapter_"..newId].cond = v.cond;
					self.cfgs["Chapter_"..newId].rewards = v.rewards;
					self.cfgs["Chapter_"..newId].rewards2 = v.rewards2;
					self.cfgs["Chapter_"..newId].rewards3 = v.rewards3;
					self.cfgs["Chapter_"..newId].day_rewards = v.day_rewards;
					self.cfgs["Chapter_"..newId].name = v.name;
					self.cfgs["Chapter_"..newId].desc = v.desc;

					local src_arr = string.split(sids[i] , '|' )
					for k2,v2 in pairs(src_arr) do
						local stageConfig = StageConfig.instance():getCfgWithId(tonumber(v2))
						if stageConfig then
							table.insert( self.cfgs["Chapter_"..newId].StageIds, tonumber(v2) )
							stageConfig.chapter = newId;
						end
					end
				end

			else
				self.cfgs["Chapter_"..v.id].StageIds = {};
				if v.stages ~= "" then
					if string.find(v.stages , "|") == nil then
						table.insert( self.cfgs["Chapter_"..v.id].StageIds, tonumber(v.stages) )
					else
						local src_arr = string.split( v.stages , '|' )
						for k2,v2 in pairs(src_arr) do
							table.insert( self.cfgs["Chapter_"..v.id].StageIds, tonumber(v2) )
						end
					end
				end
			end

			


			self.cfgs["Chapter_"..v.id].UIPos = {};
			if v.ui_pos ~= "" then
				if string.find(v.ui_pos , "|") == nil then
					table.insert( self.cfgs["Chapter_"..v.id].UIPos, tonumber(v.ui_pos) )
				else
					local src_arr = string.split( v.ui_pos , '|' )
					for k2,v2 in pairs(src_arr) do
						table.insert( self.cfgs["Chapter_"..v.id].UIPos, tonumber(v2) )
					end
				end
			end

			self.cfgs["Chapter_"..v.id].OpenDays = {};
			if v.open_day ~= "" then
				if string.find(v.open_day , "|") == nil then
					table.insert( self.cfgs["Chapter_"..v.id].OpenDays, tonumber(v.open_day) )
				else
					local src_arr = string.split( v.open_day , '|' )
					for k2,v2 in pairs(src_arr) do
						table.insert( self.cfgs["Chapter_"..v.id].OpenDays, tonumber(v2) )
					end
				end
			end

			self.cfgs["Chapter_"..v.id].UiScale = nil;
			local src_arr = string.split( v.ui_pos , '|' )
			for k2,v2 in pairs(src_arr) do
				self.cfgs["Chapter_"..v.id].UiScale = tonumber(v2)
			end
		end
    end
    return self
end



function ChapterConfig:getCfgWithId(id)
	if id == nil then
		return nil
	end
	return self.cfgs["Chapter_"..id];
end

function ChapterConfig:getCfg()
	return self.cfgs;
end

return ChapterConfig;
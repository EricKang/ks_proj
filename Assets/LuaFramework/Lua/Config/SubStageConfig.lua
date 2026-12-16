local SubStageConfig = {}
SubStageConfig.__index = SubStageConfig;

local Paneldata = import(".data.SubStory");

function SubStageConfig.instance()
	-- body
	if SubStageConfig.__instance == nil then
		SubStageConfig.__instance = SubStageConfig:New();
	end

	return SubStageConfig.__instance;
end

function SubStageConfig:New()
	local self = {}; 
    setmetatable(self, SubStageConfig); 

	self.cfgsNums=0;
	self.cfgs = {}
	self.chapterList = {}
	for k,v in pairs(Paneldata) do
		self.cfgsNums=self.cfgsNums+1
		self.cfgs["SubStage_"..v.id] = v;
		if self.chapterList["chapter_" .. v.chapter] == nil then
			self.chapterList["chapter_" .. v.chapter] = {}
		end
		table.insert(self.chapterList["chapter_" .. v.chapter], v)
	end
    
    return self
end


function SubStageConfig:getCfgWithId(_id)
    return self.cfgs["SubStage_".._id];
end

function SubStageConfig:getListByChapter(cid)
	if cid == nil then
		return {}
	end

	return self.chapterList["chapter_" .. cid] or {}
end


return SubStageConfig;


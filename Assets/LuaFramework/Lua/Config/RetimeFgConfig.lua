local RetimeFgConfig = {}



RetimeFgConfig.__index = RetimeFgConfig;

local data = import(".data.RetimeFg");

function RetimeFgConfig.instance()
	-- body
	if RetimeFgConfig.__instance == nil then
		RetimeFgConfig.__instance = RetimeFgConfig:New();
	end

	return RetimeFgConfig.__instance;
end

function RetimeFgConfig:New()
	local self = {}; 
    setmetatable(self, RetimeFgConfig); 

	self.cfgs = {}


	for k,v in pairs(data) do
		self.cfgs["data_"..v.name] = v;
	end



    return self
end

function RetimeFgConfig:addPosy(name,scale,y)
	if self.cfgs["data_"..name]~= nil then
		self.cfgs["data_"..name]["scale_"..scale]=y;
	else
		self.cfgs["data_"..name]={};
		self.cfgs["data_"..name]["scale_"..scale]=y;
	end
end

function RetimeFgConfig:addFgFacepos(name,x,y)
	if self.cfgs["data_"..name]~= nil then
		self.cfgs["data_"..name]["facex"]=x;
		self.cfgs["data_"..name]["facey"]=y;
	else
		self.cfgs["data_"..name]={};
		self.cfgs["data_"..name]["facex"]=x;
		self.cfgs["data_"..name]["facey"]=y;
	end
end

function RetimeFgConfig:getCfgWithId(_id)
	if _id == nil then
		return nil
	end
	local data = self.cfgs["data_".._id];
	return data;
end

return RetimeFgConfig;
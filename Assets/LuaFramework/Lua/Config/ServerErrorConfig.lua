local ServerErrorConfig = {}

ServerErrorConfig.__index = ServerErrorConfig;

local data = import(".data.ErrorCode")

function ServerErrorConfig.instance()
	-- body
	if ServerErrorConfig.__instance == nil then
		ServerErrorConfig.__instance = ServerErrorConfig:New();
	end

	return ServerErrorConfig.__instance;
end

function ServerErrorConfig:New() 
    local self = {};    
    setmetatable(self, ServerErrorConfig);

	self.cfgs = {}
	for i, v in pairs(data) do
		self.cfgs["serverError_"..v.code] = v
	end

    return self;
end

function ServerErrorConfig:getCfgById(_id)
	if _id == nil then
		return nil
	end
	
	return self.cfgs["serverError_".._id]
end

return ServerErrorConfig

local SocketConfig = {
}


SocketConfig.__index = SocketConfig;

local itemdata = import(".data.Socket");

function SocketConfig.instance()
	-- body
	if SocketConfig.__instance == nil then
		SocketConfig.__instance = SocketConfig:New();
	end

	return SocketConfig.__instance;
end

function SocketConfig:New()
	local self = {}; 
    setmetatable(self, SocketConfig); 

    self.cfgs = {}
    for k,v in pairs(itemdata) do
    	self.cfgs["SocketConfig_"..v.id] = v;
    end
    return self
end

function SocketConfig:getItemCfgWithId(id)
	return self.cfgs["SocketConfig_"..id];
end

return SocketConfig;
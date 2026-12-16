local BallConfig = {}



BallConfig.__index = BallConfig;

local resBall = import(".data.ResBall");

function BallConfig.instance()
	-- body
	if BallConfig.__instance == nil then
		BallConfig.__instance = BallConfig:New();
	end

	return BallConfig.__instance;
end

function BallConfig:New()
	local self = {}; 
    setmetatable(self, BallConfig); 

    self.cfgs = {}
    for k,v in pairs(resBall) do
    	self.cfgs["ResBall_"..v.id] = v;
    end
    return self
end



function BallConfig:getCfgWithId(id)
	local bdfg = self.cfgs["ResBall_"..id]; 
	return bdfg
end

return BallConfig;
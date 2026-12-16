local PlayNameConfig = {}
PlayNameConfig.__index = PlayNameConfig;

local Paneldata = import(".data.PlayName");

function PlayNameConfig.instance()
	-- body
	if PlayNameConfig.__instance == nil then
		PlayNameConfig.__instance = PlayNameConfig:New();
	end

	return PlayNameConfig.__instance;
end

function PlayNameConfig:New()
	local self = {}; 
    setmetatable(self, PlayNameConfig); 

	self.cfgsNums=0;
    self.cfgs = {}
	for k,v in pairs(Paneldata) do
		self.cfgsNums=self.cfgsNums+1
    	self.cfgs["PlayName_"..v.id] = v;
    end
    
    return self
end


function PlayNameConfig:getCfgWithId(_id)
    return self.cfgs["PlayName_".._id];
end



return PlayNameConfig;


local PanelConfig = {}
PanelConfig.__index = PanelConfig;

local Paneldata = import(".data.Panel");

function PanelConfig.instance()
	-- body
	if PanelConfig.__instance == nil then
		PanelConfig.__instance = PanelConfig:New();
	end

	return PanelConfig.__instance;
end

function PanelConfig:New()

	local self = {}; 
    setmetatable(self, PanelConfig); 



    self.cfgs = {};


    for k,v in pairs(Paneldata) do
    	self.cfgs["lv"..(k+1)] = v;
    end

	return self;
end


function PanelConfig:getCfgWithLv( _lv )
	-- body
	return self.cfgs["lv".._lv];
end



return PanelConfig;


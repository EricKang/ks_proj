

local TutoConfig = {}



TutoConfig.__index = TutoConfig;

local Tutodata = import(".data.Tuto");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function TutoConfig.instance()
	-- body
	if TutoConfig.__instance == nil then
		TutoConfig.__instance = TutoConfig:New();
	end

	return TutoConfig.__instance;
end

function TutoConfig:New()
	local self = {}; 
    setmetatable(self, TutoConfig); 

    self.cfgs = {}
	for k,v in pairs(Tutodata) do
						        		        								--翻译
																				v.content=LuaTextTransConfig.instance():getStr(v.content);

    	self.cfgs["tt_"..v.id] = v;
    end
    
    return self
end


function TutoConfig:getCfgWithId(_id)
    return self.cfgs["tt_".._id];
end


return TutoConfig;
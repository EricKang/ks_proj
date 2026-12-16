

local SystemNoteConfig = {}



SystemNoteConfig.__index = SystemNoteConfig;

local Tutodata = import(".data.SystemNote");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function SystemNoteConfig.instance()
	-- body
	if SystemNoteConfig.__instance == nil then
		SystemNoteConfig.__instance = SystemNoteConfig:New();
	end

	return SystemNoteConfig.__instance;
end

function SystemNoteConfig:New()
	local self = {}; 
    setmetatable(self, SystemNoteConfig); 

    self.cfgs = {}
	for k,v in pairs(Tutodata) do
		
		--翻译
		v.interface_name=LuaTextTransConfig.instance():getStr(v.interface_name);
		v.desc=LuaTextTransConfig.instance():getStr(v.desc);

    	self.cfgs["SystemNote_"..v.id] = v;
    end
    
    return self
end


function SystemNoteConfig:getCfgWithId(_id)
    return self.cfgs["SystemNote_".._id];
end


return SystemNoteConfig;
local TileObjConfig = {}

TileObjConfig.__index = TileObjConfig;

local TileObj = import(".data.TileObj");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function TileObjConfig.instance()
	-- body
	if TileObjConfig.__instance == nil then
		TileObjConfig.__instance = TileObjConfig:New();
	end

	return TileObjConfig.__instance;
end

function TileObjConfig:New()
	local self = {}; 
    setmetatable(self, TileObjConfig); 

    self.cfgs = {}
	for k,v in pairs(TileObj) do
		        								--翻译
												v.name=LuaTextTransConfig.instance():getStr(v.name);
												v.desc=LuaTextTransConfig.instance():getStr(v.desc);

    	self.cfgs["tileobj_"..v.id] = v;
    end
    return self
end

function TileObjConfig:getCfgWithId(_id)
	return self.cfgs["tileobj_".._id]
end



return TileObjConfig;
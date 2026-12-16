local LuaTextTransConfig = {}

LuaTextTransConfig.__index = LuaTextTransConfig;

local buffdata = import(".data.LuaTextTrans");

function LuaTextTransConfig.instance()
	-- body
	if LuaTextTransConfig.__instance == nil then
		LuaTextTransConfig.__instance = LuaTextTransConfig:New();
	end

	return LuaTextTransConfig.__instance;
end

function LuaTextTransConfig:New()
	local self = {}; 
    setmetatable(self, LuaTextTransConfig); 

    self.cfgs = {}
    for k,v in pairs(buffdata) do
		self.cfgs["msg_"..v.index] = v;
    end
    return self
end


function LuaTextTransConfig:getCfgWithId(id)
	if id==nil then
		return nil;
	end

	return self.cfgs["msg_"..id];
end


function LuaTextTransConfig:getStr(id)
	if id==nil then
		return id;
	end
	if self.cfgs["msg_"..id]==nil then
		return id;
	end
	return self.cfgs["msg_"..id].str;
end

return LuaTextTransConfig;
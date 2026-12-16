local MsgboxDic = {}



MsgboxDic.__index = MsgboxDic;

local buffdata = import(".data.Msgbox");
local LuaTextTransConfig = import(".LuaTextTransConfig");

function MsgboxDic.instance()
	-- body
	if MsgboxDic.__instance == nil then
		MsgboxDic.__instance = MsgboxDic:New();
	end

	return MsgboxDic.__instance;
end

function MsgboxDic:New()
	local self = {}; 
    setmetatable(self, MsgboxDic); 

    self.cfgs = {}
	for k,v in pairs(buffdata) do
		--翻译
		v.title=LuaTextTransConfig.instance():getStr(v.title);
		v.text=LuaTextTransConfig.instance():getStr(v.text);

		self.cfgs["msg_"..v.id] = v;

    end
    return self
end



function MsgboxDic:getItemCfgWithId(id)
	return self.cfgs["msg_"..id];
end

return MsgboxDic;
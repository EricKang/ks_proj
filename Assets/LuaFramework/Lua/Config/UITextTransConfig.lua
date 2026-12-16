local UITextTransConfig = {}

UITextTransConfig.__index = UITextTransConfig;

local buffdata = import(".data.UITextTrans");

function UITextTransConfig.instance()
	-- body
	if UITextTransConfig.__instance == nil then
		UITextTransConfig.__instance = UITextTransConfig:New();
	end

	return UITextTransConfig.__instance;
end

function UITextTransConfig:New()
	local self = {}; 
    setmetatable(self, UITextTransConfig); 

    self.cfgs = {}
    for k,v in pairs(buffdata) do
		self.cfgs["msg_"..v.id] = v;
    end
    return self
end


function UITextTransConfig:getCfgWithId(id)
	if id == nil then
			return nil
	end
	return self.cfgs["msg_"..id];
end

return UITextTransConfig;
local NicknameConfig = {}



NicknameConfig.__index = NicknameConfig;

local resNickname = import(".data.RndName");

function NicknameConfig.instance()
	-- body
	if NicknameConfig.__instance == nil then
		NicknameConfig.__instance = NicknameConfig:New();
	end

	return NicknameConfig.__instance;
end

function NicknameConfig:New()
	local self = {}; 
    setmetatable(self, NicknameConfig); 

	self.cfgs1 = {}--xx的
	self.cfgs2 = {}
	for k,v in pairs(resNickname) do
		if v.type==1 then
			table.insert( self.cfgs1,v.name);
		else
			table.insert( self.cfgs2,v.name);
		end
	end
	
    return self
end



function NicknameConfig:getRandomNickName()
	math.randomseed(os.time());
	local idx1=math.random(1, #self.cfgs1);
	local idx2=math.random(1, #self.cfgs2);

	local name=self.cfgs1[idx1]..self.cfgs2[idx2];
	return name
end

return NicknameConfig;
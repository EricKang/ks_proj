local UserTiliInfo = {TiliTime=nil}

UserTiliInfo.__index = UserTiliInfo;




function UserTiliInfo:New() 
    local self = {}; 
    setmetatable(self, UserTiliInfo); 
    return self;
end

function UserTiliInfo:initWithJson(jobj)
	if jobj ~= nil then
		self.TiliTime = jobj["0"]
	end
end


return UserTiliInfo;
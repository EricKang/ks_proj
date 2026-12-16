local UserParlorExp = {}

UserParlorExp.__index = UserParlorExp;

function UserParlorExp:New()

	local self = {}; 
    setmetatable(self, UserParlorExp); 

    return self; 
end

function UserParlorExp:setData(data)
    self.data = data
end


--获取当前进度
function UserParlorExp:getPct()
    if self.data.state == 0 then
        return self.data.pct
    end
    local pct = self.data.pct;
    local pass_time = GBIns:GetServerTime() - self.data.start_time;
    if pass_time < 0 then
        pass_time = 0
    end
    --local 
    local total = self.data.end_time - self.data.start_time;
    if total == 0 then
        return 10000;
    end

    local pct2 = 10000 - pct;

    local pass_pct = pass_time/total;

    if pass_pct > 1 then
        pass_pct = 1;
    end

    return pct + (pass_pct*pct2);

end

function UserParlorExp:getLeftTime()

    --local 
    local total = self.data.end_time - GBIns:GetServerTime();
    if total <=0 then
        return 0;
    end
    return getTimeCommonStr(total);

end

return UserParlorExp;
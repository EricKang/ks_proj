local BgmManager = {}

BgmManager.__index = BgmManager

function BgmManager:New() 
    local self = {};    
    setmetatable(self, BgmManager); 
    self.afterChange=nil;

    return self;    --返回自身
end

function BgmManager:PlayBgm(name)
    
    BgmMgr:PlayBGM(name);
end

function BgmManager:SetCrossDuration(time)
    BgmMgr.CrossDuration=time;
end

function BgmManager:StopMusic(time)
    BgmMgr:Stop(time)
end

return BgmManager;
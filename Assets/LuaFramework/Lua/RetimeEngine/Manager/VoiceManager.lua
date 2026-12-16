local VoiceManager = {}

VoiceManager.__index = VoiceManager

function VoiceManager:New(afterPlayVoice) 
    local self = {};    
    setmetatable(self, VoiceManager); 
    self.afterChange=nil;

    self.afterPlayVoice=afterPlayVoice;

    return self;    --返回自身
end

function VoiceManager:IsPlayingVoice()
    return VoiceMgr:IsPlayingVoice();
end

function VoiceManager:PlayVoice(str)
    VoiceMgr:PlayVoice(str,function (  )
        self.afterPlayVoice();
    end);
end

function VoiceManager:Stop()
    VoiceMgr:Stop();
end

return VoiceManager;
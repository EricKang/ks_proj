local VoiceComponent = {}


VoiceComponent.__index = VoiceComponent

function VoiceComponent:New(trs) 
    local self = {};    
    setmetatable(self, VoiceComponent);

    self.sl_all = trs.sl_all
    self.sl_bgm = trs.sl_bgm
    self.sl_se = trs.sl_se
    self.sl_cv = trs.sl_cv

    self.tx_all = trs.tx_all
    self.tx_bgm = trs.tx_bgm
    self.tx_se = trs.tx_se
    self.tx_cv = trs.tx_cv

    registerSliderChangeFunc(self.sl_all, handler(self, self.OnAllSlider))
    registerSliderChangeFunc(self.sl_bgm, handler(self, self.OnBgmSlider))
    registerSliderChangeFunc(self.sl_se, handler(self, self.OnSeSlider))
    registerSliderChangeFunc(self.sl_cv, handler(self, self.OnCvSlider))


    return self;
end

function VoiceComponent:OnAllSlider(v)
    CSGameConfig.ALL_vol = v;
    AudioManager.Instance:SetVol()
    VoiceManager.Instance:SetVol()
    SeManager.Instance:SetVol()

    self.tx_all.text = "" .. Util.Int(v * 100)
end

function VoiceComponent:OnBgmSlider(v)
    CSGameConfig.BGM_vol = v;
    AudioManager.Instance:SetVol();
    self:SetKg();
    self.tx_bgm.text = "" .. Util.Int(v * 100)
end

function VoiceComponent:OnSeSlider(v)
    CSGameConfig.SE_vol = v;
    SeManager.Instance:SetVol();
    self:SetKg();
    self.tx_se.text = "" .. Util.Int(v * 100)
end

function VoiceComponent:OnCvSlider(v)
    CSGameConfig.VOICE_vol = v;
    VoiceManager.Instance:SetVol();
    self:SetKg();
    self.tx_cv.text = "" .. Util.Int(v * 100)
end

function VoiceComponent:LoadSetting()
    local allV = CSGameConfig.ALL_vol;
    local bgmV = CSGameConfig.BGM_vol;
    local seV = CSGameConfig.SE_vol;
    local cvV = CSGameConfig.VOICE_vol;
    self.sl_all.value = allV
    self.sl_bgm.value = bgmV;
    self.sl_se.value = seV;
    self.sl_cv.value = cvV;

    self.tx_all.text = "" .. Util.Int(allV * 100)
    self.tx_bgm.text = "" .. Util.Int(bgmV * 100)
    self.tx_se.text = "" .. Util.Int(seV * 100)
    self.tx_cv.text = "" .. Util.Int(cvV * 100)

    self:SetKg();
    
end

function VoiceComponent:SaveSetting()
    CSGameConfig.ALL_vol = self.sl_all.value
    CSGameConfig.BGM_vol = self.sl_bgm.value
    CSGameConfig.SE_vol = self.sl_se.value
    CSGameConfig.VOICE_vol = self.sl_cv.value


    self:SetKg();


    CSGameConfig.SaveSetting()
end

function VoiceComponent:SetKg()
    local bgmKG = 0
    local seKG = 0
    local VKG = 0
    if CSGameConfig.BGM_vol>0 then
        bgmKG = 1
    end
    if CSGameConfig.SE_vol>0 then
        seKG = 1
    end
    if CSGameConfig.VOICE_vol>0 then
        VKG = 1
    end
    CSGameConfig.BGM_KG = bgmKG
    CSGameConfig.SE_KG = seKG
    CSGameConfig.VOICE_KG = VKG
end

return VoiceComponent
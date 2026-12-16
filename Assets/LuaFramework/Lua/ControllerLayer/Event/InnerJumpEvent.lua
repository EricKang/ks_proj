local InnerJumpEvent = {}

InnerJumpEvent.__index = InnerJumpEvent

local ActiveConfig = import("Config.ActiveConfig")

--内部跳转
function InnerJumpEvent:New(transform)
    local self = {}
    setmetatable(self, InnerJumpEvent)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.tex_time = transform:Find("EventTime"):GetComponent("Text");

    self.tex_content = transform:Find("infoBg/EventContent"):GetComponent("Text");
    self.infoBg = transform:Find("infoBg").gameObject

    self.btn_go = self.transform:Find("EventStartBtn"):GetComponent("JButton");
    self.btn_tex= self.transform:Find("EventStartBtn/title"):GetComponent("Text");
    self.btn=self.transform:Find("EventStartBtn").gameObject;

    self.img_banner=self.transform:Find("banner"):GetComponent("Image");

    self:Show(false)

    return self
end

function InnerJumpEvent:Show(b,bannerE,onClick)
    self.gameObject:SetActive(b)
    if b then

        local act_cfg = ActiveConfig:getActCfg(bannerE.act_key);

        self.btn_go:SetOnClickLuaCallback(function ()
            onClick(bannerE);
        end);

        --加载图片，限时信息
        if bannerE.big_img~= nil then
            local sp = LG.AssetMgr.LoadAbSprite("eventbanner_"..bannerE.big_img, bannerE.big_img, "EventBanner")
            if sp then
                self.img_banner.sprite= sp
            end
        end


        --处理特殊的
        local LeftDays=0;
        --开服
        if act_cfg.begin_type == "server" then
            LeftDays =act_cfg.begin_days - GBIns.server_days 
        --注册
        elseif act_cfg.begin_type == "reg" then
            LeftDays =  act_cfg.begin_days - GBIns.reg_days 
        --正常时间
        else
            LeftDays= nil;
        end
        if LeftDays==nil then
            local startTime = ActiveConfig:getStartTime(act_cfg)
            local endTime = ActiveConfig:getEndTime(act_cfg)
            if tonumber(startTime) == 0 or tonumber(endTime) == 0 then
                self.tex_time.text = ""
            else
                local d1 = timeStampToDay(startTime , ".")
                local d2 = timeStampToDay(endTime, ".")
                self.tex_time.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2;
            end
        else
            if LeftDays>=0 then
                self.tex_time.text=string.format(GetUITransTex(10706),(LeftDays+1))
            else
                self.tex_time.text=""
            end
        end

       
        if bannerE.act_type==0 then
            self.btn:SetActive(false);
        else
            if bannerE.btn_tex=="" or bannerE.btn_tex==nil then
                self.btn:SetActive(false);
            else
                self.btn:SetActive(true);
                self.btn_tex.text=bannerE.btn_tex;
            end
        end

        if string.IsNullOrEmpty(bannerE.info) then
            self.infoBg:SetActive(false)
        else
            self.infoBg:SetActive(true)
            self.tex_content.text=bannerE.info;
        end


    end
end

return InnerJumpEvent

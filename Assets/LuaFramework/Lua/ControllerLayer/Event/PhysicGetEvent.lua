local PhysicGetEvent = {}

PhysicGetEvent.__index = PhysicGetEvent

local ActiveConfig = import("Config.ActiveConfig")
local PhysicGetEventItem = import(".PhysicGetEventItem")

--内部跳转
function PhysicGetEvent:New(transform,onGet)
    local self = {}
    setmetatable(self, PhysicGetEvent)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.onGet=onGet;
    self.tex_time = transform:Find("EventTime"):GetComponent("Text");

    self.tex_content = transform:Find("infoBg/EventContent"):GetComponent("Text");
    self.infoBg = transform:Find("infoBg").gameObject

    self.btn_go = self.transform:Find("EventStartBtn"):GetComponent("JButton");
    self.btn_tex= self.transform:Find("EventStartBtn/title"):GetComponent("Text");
    self.btn=self.transform:Find("EventStartBtn").gameObject;

    self.cantGet_go = self.transform:Find("CantGet").gameObject;

    self.tex1=transform:Find("top/tex1"):GetComponent("Text");
    self.tex2=transform:Find("top/tex2"):GetComponent("Text");

    self.img_banner=self.transform:Find("banner"):GetComponent("Image");

    self.items={}
    for i=1,3 do 
      local it=PhysicGetEventItem:New(self.transform:Find("food"..i),function (  )
        GBIns:getXdlbjRewards(i, function (  )
            self:RefeshInfo();
            if self.onGet~= nil then
                self.onGet();
            end
        end , function (  )
            
        end )
      end) ;
      table.insert( self.items, it);
    end

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))


    self:Show(false)

    return self
end

function PhysicGetEvent:onUpdate()

    for i=1,#self.items do
        self.items[i]:UpdateTime();
    end
    
    local min=99999999;
    local max=0;
    local idx_min=1;
    local idx_max=1;

    local cantGet=true;
    for i=1,#self.items do
        if self.items[i].leftTime <min and  self.items[i].leftTime >0 then
            min=self.items[i].leftTime;
            idx_min=i;
        end
        if self.items[i].leftTime >max  then
            max=self.items[i].leftTime;
            idx_max=i;
        end

        if self.items[i].leftTime ==0 then
            cantGet=false;
        end

    end

    if min<99999999 then
        self.tex1.text=GetUITransTex(11077)..": "..self.items[idx_min].time.text;
    else
        self.tex1.text=GetUITransTex(11077)..": 00:00:00";
    end

    if max>0 then
        self.tex2.text=GetUITransTex(11078)..": "..self.items[idx_max].time.text;
    else
        self.tex2.text=GetUITransTex(11078).." 00:00:00";
    end

    self.cantGet_go:SetActive(cantGet);

end

function PhysicGetEvent:RefeshInfo()
    local xdl_arr=GBIns.xdl_arr;

    for i=1,#xdl_arr do
        self.items[i]:RefeshInfo(xdl_arr[i]);
    end

    self.tex1.text=GetUITransTex(11077);
    self.tex2.text=GetUITransTex(11078);

end

function PhysicGetEvent:Show(b,bannerE,onClick)
    self.gameObject:SetActive(b)
    if b then

        local act_cfg = ActiveConfig:getActCfg(bannerE.act_key);

        self:RefeshInfo()

        --一键领取
        self.btn_go:SetOnClickLuaCallback(function ()

            GBIns:getXdlbjRewards(nil, function (  )
                self:RefeshInfo();
            end , function (  )
                
            end )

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

return PhysicGetEvent

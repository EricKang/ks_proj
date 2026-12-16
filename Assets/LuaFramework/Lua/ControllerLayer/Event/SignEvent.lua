local SignEvent = {}

SignEvent.__index = SignEvent

local EventSignItemPanel = import(".EventSignItemPanel")
local ActiveConfig = import("Config.ActiveConfig")
local LuaResManager = require("Utils.LuaResManager");
--每日签到
function SignEvent:New(transform)
    local self = {}
    setmetatable(self, SignEvent)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.tex_time = transform:Find("EventTime"):GetComponent("Text")


    self.itemsPanel = EventSignItemPanel:New(transform)

    self.img_banner=self.transform:Find("banner"):GetComponent("Image");
    self.img_banner2=self.transform:Find("banner2"):GetComponent("Image");

    self:Show(false)

    return self
end

function SignEvent:Show(b,bannerE)
    self.gameObject:SetActive(b)
    if b then

        local act_cfg=ActiveConfig:getEventSignCfg();
        if bannerE.act_key == "createRoleCfg" then
            act_cfg = ActiveConfig:getCreateRoleSignCfg()
        end
        self.img_banner2.gameObject:SetActive(false);
        --加载图片，限时信息
        if bannerE.big_img~= nil then
            loadSprite(self.img_banner, "eventbanner_"..bannerE.big_img, bannerE.big_img, "EventBanner")

            loadEventSprite(self.img_banner2, "eventbanner_"..bannerE.big_img.."_2", function(image, sprite)

                self.img_banner2.gameObject:SetActive(true);
    end)
        end

        local d1 = timeStampToDay(act_cfg.startTime, ".")
        local d2 = timeStampToDay(act_cfg.endTime, ".")
        self.tex_time.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2

        local days = GBIns.activity.even_signdays
        if bannerE.act_key == "createRoleCfg" then
            days = GBIns.activity.createrole_sign
        end
        self.itemsPanel:RefeshSignItem(act_cfg, days)
    end
end

return SignEvent

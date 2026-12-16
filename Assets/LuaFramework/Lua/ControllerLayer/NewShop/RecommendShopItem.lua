local RecommendShopItem = {
}

RecommendShopItem.__index = RecommendShopItem;

local SkinConfig = import("Config.SkinConfig")
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"

local ActiveConfig = import("Config.ActiveConfig")

function RecommendShopItem:New(go,onclick)
    local self = {}; 
    setmetatable(self, RecommendShopItem); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.name=self.transform:Find("item/name"):GetComponent("Text");
    self.img=self.transform:Find("item/img"):GetComponent("Image");
    self.icon=self.transform:Find("item/icon"):GetComponent("Image");

    self.onclick=onclick;

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnJumpClick))

    return self; 
end


function RecommendShopItem:OnJumpClick()
    local jump=self.Cfg.shop_id;
    self.onclick(jump);
end


function RecommendShopItem:SetItem(cfg)
    self.Cfg=cfg;
    
    self.name.text=cfg.name;
    if isENChannel() then
        if getCurrentLan() == "English" then
           self.name.text = cfg.lan_enname
        elseif getCurrentLan() == "Chinese" then
            self.name.text = cfg.lan_cnname
        elseif getCurrentLan() == "Thai" then
            self.name.text = cfg.lan_tlname
        end
    end

    if cfg.show_type==1 then
        --大图
        self.img.gameObject:SetActive(true);
        self.icon.gameObject:SetActive(false);

        local sp = LG.AssetMgr.LoadAbSprite("eventbanner_"..cfg.img_src, cfg.img_src, "EventBanner")
        if sp then
            self.img.sprite= sp
        end
    else
        --道具
        self.img.gameObject:SetActive(false);
        self.icon.gameObject:SetActive(true);

        self.icon.sprite=DD.SkillAtlas[cfg.img_src];
    end
end


return RecommendShopItem
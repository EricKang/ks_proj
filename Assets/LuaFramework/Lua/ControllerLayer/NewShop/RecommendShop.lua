local RecommendShop = {
}

RecommendShop.__index = RecommendShop;

local SkinConfig = import("Config.SkinConfig")
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"

local ActiveConfig = import("Config.ActiveConfig")

local RecommendShopItem = import(".RecommendShopItem")

function RecommendShop:New(go,onJump)
    local self = {}; 
    setmetatable(self, RecommendShop); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.title=self.transform:Find("Up/title"):GetComponent("Text");
    self.img_banner=self.transform:Find("banner"):GetComponent("Image");

    self.recomItems={}
    for i=1,4 do
        local it=self.transform:Find("Up/Jump"..i).gameObject;
        local rsi=RecommendShopItem:New(it,function (shopId)
            onJump(shopId);
        end);
        table.insert( self.recomItems, rsi);
    end

    self.transform:Find("Up/btnGo"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            --跳转到皮肤商城
            onJump(11);
        end
    )
    

    self.gameObject:SetActive(false);

    return self; 
end


function RecommendShop:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self:InitShop(  );
    else

    end
end

function RecommendShop:InitShop(  )

    local shopRecom=ActiveConfig.Cfgs.shop_cfg.shopRecom;

    local sp = LG.AssetMgr.LoadAbSprite("eventbanner_"..shopRecom.big_img, shopRecom.big_img, "EventBanner")
    if sp then
        self.img_banner.sprite= sp
    end

    for i=1,4 do
        self.recomItems[i]:SetItem(shopRecom.recom_list[i])
    end

    self.title.text=shopRecom.title

    local skinId=ItemDic.instance():getItemCfgWithId(shopRecom.hero_skin).value;
    self:LoadHero(skinId);
end


function RecommendShop:LoadHero(skinId)

    local skJo = SkinConfig.instance():getCfgBySkinId(skinId);
    local hJo = UnitJoConfig.instance():getCfgWithId(skJo.hero_id)
    self:LoadHeroFg(hJo.id,skinId);
end

function RecommendShop:LoadHeroFg(sid,skinid)

    --卸载spine
    self:UnLoadHeroFg();
    self.NowFg = sid;

    local fgName = ""..self.NowFg
    if skinid > 0 then
        fgName = fgName .. "_" .. skinid
    end

    local go=LG.AssetMgr.LoadHomeFg(fgName) 
    self.Spine =newObject(go) 
    self.Spine:SetActive(true)
    self.Spine.transform:SetParent(self.transform);
    self.Spine.transform.localPosition = Vector3(-51, -93, 0);
    self.Spine.transform.localScale = Vector3(0.88, 0.88, 1);
    self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation"):GetComponent("Renderer").sortingOrder =4;
    self.Spine.gameObject:SetActive(true)


end

--卸载spine
function RecommendShop:UnLoadHeroFg(sid)
    self.NowFg = 0;
    if self.Spine ~= nil then
        destroy(self.Spine.gameObject);
    end
    self.Spine = nil;     
   
end

return RecommendShop
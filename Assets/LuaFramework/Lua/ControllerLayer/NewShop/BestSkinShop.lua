local BestSkinShop = {
}

BestSkinShop.__index = BestSkinShop;

local SkinConfig = import("Config.SkinConfig")
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"

local PurchaseConfig = import("Config.PurchaseConfig")
local SkinConfig = import("Config.SkinConfig")
local BestSkinShopItem = import(".BestSkinShopItem")

local EventDispatcher = require("Common.EventDispatcher")

local AllSkinShop=import(".AllSkinShop")

function BestSkinShop:New(go)
    local self = {}; 
    setmetatable(self, BestSkinShop); 
    self.transform =  go.transform;
    self.gameObject = go;

    self.priceIcon=self.transform:Find("Up/icon"):GetComponent("Image");
    self.price=self.transform:Find("Up/price"):GetComponent("Text");

    self.SCView = self.transform:Find("Up/SkinList"):GetComponent("SuperScrollViewController");
    self.skinItem = self.transform:Find("Up/SkinList/Mask/List/SkinItem").gameObject
    self.skinItem:SetActive(false)
    self.SCView:NewScroll(self.skinItem, 0, function(Tr_item, _ItemId)
        self:onRefreshSkinItem(Tr_item, _ItemId + 1)
    end)
    self.showList = {}
    self.skinItems = {}
    self.isFirstIn=true;

    --购买按钮
    self.transform:Find("Up/btnBuy"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnBuyClick))
    self.go_buyCover=self.transform:Find("Up/btnBuy/cover").gameObject;

    self.go_bg=self.transform:Find("bg").gameObject;
    self.go_bg2=self.transform:Find("bg2").gameObject;
    self.go_bg2:SetActive(false);

    --购买列表
    self.allSkinShop = AllSkinShop:New(self.transform.parent:Find("AllSkin").gameObject,function (  )
        self.gameObject:SetActive(true);
    end);

    --进入全皮肤
    self.transform:Find("Up/AllBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.gameObject:SetActive(false);
            self.allSkinShop:Show(true)
        end
    )

    self.charNameTxt = self.transform:Find("Up/charName"):GetComponent("Text")
    --
    self.scrollRect = self.transform:Find("Up/SkinList"):GetComponent("ScrollRect")
    self.scrollRect.horizontalNormalizedPosition = 0 --0最左边，1最右边



    self.gameObject:SetActive(false);

    return self; 
end

function BestSkinShop:OnBuyClick()


    if not self.CanBuy then
        PopBox:ShowPopID(20055)
        return
    end

    if self.BuyCfg.cost_pay ~= nil then
        GBIns:buyRMBItem(
            self.BuyCfg.id,
            function()
                self:RefreshShop()
            end
        )
        return
    end

    local itemid = self.BuyCfg.id
    local cfg = PurchaseConfig.instance():getItemCfgWithId(itemid)
    local ItemID = tonumber(cfg.Costs[1].id)
    local IJO = ItemDic.instance():getItemCfgWithId(ItemID)
    if IJO ~= nil then
        local count = GBIns:getItemCountById(ItemID)
        local CostNum = tonumber(cfg.Costs[1].count)


        CostNum= math.floor(CostNum*self.discount/100);

        if count >= CostNum then
            GBIns:buyShopItem(
                self.nowShopId,
                cfg.id,
                function()
                    EventDispatcher.instance():dispatchEvent("onPayRefeshUI");
                    self:RefreshShop()
                end,
                function()
                    logError("购买失败")
                end
            )
        else
            --PopBox:ShowPopIDAddTex(20075, IJO.name)
            PopBox:ShowPopID(20241)
            return
        end
    else
        --PopBox:ShowPopIDAddTex(20075, IJO.name)
        PopBox:ShowPopID(20241)
        return
    end
end

function BestSkinShop:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self.allSkinShop:Show(false)
        self.isFirstIn=true;
        self.skinItems={};
        self:InitShop(  );
    else
        self.allSkinShop:Show(false)
    end
end



function BestSkinShop:onRefreshSkinItem(tr, id)

    for k, v in pairs(self.skinItems) do
        if v.transform == tr then
            v:refreshMe(self.showList[id])
            return
        end
    end

    local si = BestSkinShopItem:SetItem(tr, self.showList[id])
    si:setOnClick(handler(self, self.onShopItemClick))
    
    table.insert( self.skinItems, si);
    if self.isFirstIn then
        self.isFirstIn=false;
        self:onShopItemClick(si)
    end


end

function BestSkinShop:onShopItemClick(si)

    self.CanBuy=si.CanBuy;
    self.BuyCfg=si.Cfg;
    self.discount=si.discount;

    self.go_buyCover:SetActive(not si.CanBuy);


    for i=1,#self.skinItems do
        self.skinItems[i]:MakeSelect(false)
    end

    si:MakeSelect(true)

    --购买

    local cfg=si.Cfg;
    if cfg.cost_pay ~= nil then
        self.priceIcon.gameObject:SetActive(false);

        local price= cfg.cost_pay;
        price= math.floor(price*self.discount/100);

        self.price.text = CASHTAG .. price;
    else
        self.priceIcon.gameObject:SetActive(true);
        local IJO = ItemDic.instance():getItemCfgWithId(cfg.Costs[1].id);
        self.priceIcon.sprite = DD.SkillAtlas[IJO.icon]

        local price= cfg.Costs[1].count;
        price= math.floor(price*self.discount/100);

        self.price.text = price;
    end

    local skinId=si.skinId;
    self:LoadHero(skinId);
end

function BestSkinShop:RefreshShop()
    self:getShopList()
    self.SCView:ContinueScroll(#self.showList)

end

function BestSkinShop:getShopList()
    table.Clear(self.showList)

    self.nowShopId=11;
    local showList = GBIns:getShop(11)

    for k, v in pairs(showList) do
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if PJO1 and PJO1.is_new==1 then
            local items = PJO1.Items
            local skinItem = items[1]
            local skinCfg = SkinConfig.instance():getCfgByItemId(skinItem.id)
            if skinCfg and (PJO1.status_switch == 1 or PJO1.status_switch == nil) then

                --开启时间
                if PJO1.open~= nil and PJO1.close~= nil then
                    local openT= dateToTimeStamp(PJO1.open) - GBIns.timeZoneD
                    local endT= dateToTimeStamp(PJO1.close) - GBIns.timeZoneD
                    local nowT=GBIns:GetServerTime();
                    if nowT>=openT and nowT<=endT then
                        table.insert(self.showList, v)
                    end
                else
                    table.insert(self.showList, v)
                end
            end
        end
    end

    table.sort(self.showList, function(a, b)
        local PJO1 = PurchaseConfig.instance():getItemCfgWithId(a.stock_id)
        local PJO2 = PurchaseConfig.instance():getItemCfgWithId(b.stock_id)
        return PJO1.sort_weight > PJO2.sort_weight
    end)


end


function BestSkinShop:InitShop(  )
    self:RefreshShop();
end


function BestSkinShop:LoadHero(skinId)
    local skJo = SkinConfig.instance():getCfgBySkinId(skinId);
    local hJo = UnitJoConfig.instance():getCfgWithId(skJo.hero_id)
    self.charNameTxt.text = skJo.name .. "-" ..hJo.name
    self:LoadHeroFg(hJo.id,skinId);
end

function BestSkinShop:LoadHeroFg(sid,skinid)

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
    self.Spine.transform.localPosition = Vector3(0, 0, 0);
    self.Spine.transform.localScale = Vector3(0.85, 0.85, 1);
    self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation"):GetComponent("Renderer").sortingOrder =4;
    self.Spine.gameObject:SetActive(true)

    self.go_bg:SetActive(true);
    self.go_bg2:SetActive(false);
    --坐标修正
    if skinid== 1014 then --沐子菲女仆
        self.Spine.transform.localPosition = Vector3(3.34, -30, 0);
        self.Spine.transform.localScale = Vector3(0.83, 0.83, 1);
    elseif skinid== 1013 then --赵月洛丽塔
        self.Spine.transform.localPosition = Vector3(7, 84, 0);
        self.Spine.transform.localScale = Vector3(0.67, 0.67, 1);
    elseif skinid== 1018 then --K婚纱
        self.Spine.transform.localPosition = Vector3(0, -40, 0);
        self.Spine.transform.localScale = Vector3(0.75, 0.75, 1);
    elseif skinid== 1016 then --纪纲的皮肤
        self.Spine.transform.localPosition = Vector3(-32, -38, 0);
        self.Spine.transform.localScale = Vector3(0.85, 0.85, 1);
        self.go_bg2:SetActive(true);
        self.go_bg:SetActive(false);    
    elseif skinid== 1024 then --君弘的皮肤
        self.Spine.transform.localPosition = Vector3(0, 0, 0);
        self.Spine.transform.localScale = Vector3(0.85, 0.85, 1);
        self.go_bg2:SetActive(true);
        self.go_bg:SetActive(false);
    elseif skinid== 1011 then --苏苏情人节的皮肤
        self.Spine.transform.localPosition = Vector3(-18, 16, 0);
        self.Spine.transform.localScale = Vector3(0.71, 0.71, 1);
        self.go_bg:SetActive(true);
        self.go_bg2:SetActive(false);
    elseif skinid== 1001 then --赵月君临的皮肤
        self.Spine.transform.localPosition = Vector3(-73, -4, 0);
        self.Spine.transform.localScale = Vector3(0.72, 0.72, 1);
        self.go_bg2:SetActive(true);
        self.go_bg:SetActive(false);
    elseif skinid== 1004 then --K君临的皮肤
        self.Spine.transform.localPosition = Vector3(1, -51, 0);
        self.Spine.transform.localScale = Vector3(0.795, 0.795, 1);
        self.go_bg2:SetActive(true);
        self.go_bg:SetActive(false);
    elseif skinid== 1021 then --7号的皮肤
        self.Spine.transform.localPosition = Vector3(0, 0, 0);
        self.Spine.transform.localScale = Vector3(0.85, 0.85, 1);
        self.go_bg2:SetActive(true);
        self.go_bg:SetActive(false);
    elseif skinid== 1019 then --龙骑斧泳装
        self.Spine.transform.localPosition = Vector3(-55, -80, 0);
        self.Spine.transform.localScale = Vector3(0.85, 0.85, 1);
    end


    local go=LG.AssetMgr.LoadBattleHero(fgName) 
    self.SpineQ =newObject(go) 
    self.SpineQ:SetActive(true)
    self.SpineQ.transform:SetParent(self.transform);
    self.SpineQ.transform.localPosition = Vector3(-519, -273, 0);
    self.SpineQ.transform.localScale = Vector3(88, 88, 1);
    self.SpineQ.transform:GetChild(0):GetComponent("SkeletonAnimation"):GetComponent("Renderer").sortingOrder =9;
    self.SpineQ.gameObject:SetActive(true)
end

--卸载spine
function BestSkinShop:UnLoadHeroFg(sid)
    self.NowFg = 0;

    if self.Spine ~= nil then
        destroy(self.Spine.gameObject);
    end
    self.Spine = nil; 
    
    if self.SpineQ ~= nil then
        destroy(self.SpineQ.gameObject);
    end
    self.SpineQ = nil; 
end

return BestSkinShop
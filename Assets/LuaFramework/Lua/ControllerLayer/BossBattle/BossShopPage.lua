local BossShopPage = {}

BossShopPage.__index = BossShopPage

local PurchaseConfig = import("Config.PurchaseConfig")
local BossShopItem = import(".BossShopItem")
local ItemDic = require "Config.ItemDic"
local CurControllerLayer = import("ControllerLayer.CurControllerLayer")

function BossShopPage:New(transform, control)
    local self = {}
    setmetatable(self, BossShopPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.control = control

    local item = self.transform:Find("item").gameObject
    item:SetActive(false)

    self.items = {}
    self.ds = {}

    self.scroll = self.transform:Find("Scroll"):GetComponent("SuperScrollViewController")
    self.scroll:NewScroll(
        item,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    self.roleRoot = self.transform:Find("role")

    self.gameObject:SetActive(true)

    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform,
        function()
            self.Cur:RefeshTitle()
            self.control.gameObject:SetActive(true)
        end,
        function()
            self.control:onHomeBackClick()
        end,
        {216},
        5,
        function()
            self.control.gameObject:SetActive(false)
        end
    )

    self.gameObject:SetActive(false)

    local backBtn = self.transform:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:SetActive(false)
    end);

    return self
end

function BossShopPage:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.ds[_id])
            return
        end
    end

    local item = BossShopItem:New(_tr, handler(self, self.onBuyClick))
    item:refreshMe(self.ds[_id])
    table.insert(self.items, item)
end

function BossShopPage:onBuyClick(si)
    self.ItemNow = si

    ShopBox:ShowContent(
        self.ItemNow.itemId or self.ItemNow.ItemId,
        2,
        function()
            self:OnShopBuy()
        end
    )
end

--道具购买/领取
function BossShopPage:OnShopBuy()
    --不能刷新了
    if not self.ItemNow:checkCanBuy() then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20055)
        end
        return
    end
    local itemid = self.ItemNow.itemId or self.ItemNow.ItemId
    local cfg = PurchaseConfig.instance():getItemCfgWithId(itemid)
    local ItemID = tonumber(cfg.Costs[1].id)
    local IJO = ItemDic.instance():getItemCfgWithId(ItemID)
    if IJO ~= nil then
        local CostNum = tonumber(cfg.Costs[1].count)
        if GBIns:isItemEnough(ItemID, CostNum) then
            GBIns:buyShopItem(
                23,
                cfg.id,
                function()
                    self.ItemNow = nil
                    self:refreshMe()
                end,
                function()
                    self.ItemNow = nil
                    logError("购买失败")
                end
            )
        else
            return
        end
    else
        return
    end
end

function BossShopPage:refreshMe()
    self:getShopList()
    self.scroll:ContinueScroll(#self.ds)
end

function BossShopPage:getShopList()
    local list = GBIns:getShop(23)
    table.sort(
        list,
        function(a, b)
            local cfgA = PurchaseConfig.instance():getItemCfgWithId(a.stock_id)
            local cfgB = PurchaseConfig.instance():getItemCfgWithId(b.stock_id)
            local parA = (tonumber(cfgA.par) or 0)
            local parB = (tonumber(cfgB.par) or 0)
            if parA == parB then
                return a.stock_id < b.stock_id
            else
                return parA < parB
            end
        end
    )
    self.ds = list
end

function BossShopPage:SetActive(b)
    self.gameObject:SetActive(b)
    if b then


        if self.Spine == nil then
            self:LoadHeroFg(10040)
        end
        self:refreshMe()
    end

    
    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:Show(false)
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end

function BossShopPage:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = self.NowFg

    --加载spine
    resMgr:LoadFgHeroSelectAysn(
        fgName,
        function(go)
            self.Spine = go
            self.Spine:SetActive(true)
            self.Spine.transform:SetParent(self.roleRoot)
            self.Spine.transform:SetAsFirstSibling()
            -- local Pos3 = UnitConfig.instance():getCfgWithId(self.NowFg).Pos3
            -- local addPos = Vector3(Pos3.x, Pos3.y, 0)
            self.Spine.transform.localPosition = Vector3(0, 0, 0)
            self.Spine.transform.localScale = Vector3(1, 1, 1) * 0.8
            local a = self.Spine:GetComponent("Image")
            self.Spine:GetComponent("Image").raycastTarget = false
        end
    )
end

--卸载spine
function BossShopPage:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine)
    end

    self.Spine = nil
end

return BossShopPage

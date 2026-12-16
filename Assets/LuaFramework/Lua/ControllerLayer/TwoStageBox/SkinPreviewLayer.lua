local AsyncUI = require("Utils.AsyncUI")
local SkinPreviewLayer = {}

local LuaResManager = require("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")
local SkinConfig = import("Config.SkinConfig")
local PurchaseConfig = import("Config.PurchaseConfig")
local ItemDic = import("Config.ItemDic")
local EventDispatcher = require("Common.EventDispatcher")
local SkinPreviewItem = import(".SkinPreview.SkinPreviewItem")
local ShopConfig = import("Config.ShopConfig")

SkinPreviewLayer.__index = SkinPreviewLayer

function SkinPreviewLayer:New(parent, heroId, chooseSkin, onFinish, onloadcomplete)
    local self = {}
    setmetatable(self, SkinPreviewLayer)
    self.parent = parent
    self.heroId = heroId
    self.chooseSkin = chooseSkin
    self.onFinish = onFinish
    self._uiClass = SkinPreviewLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.SkinPreviewLayer", AsyncUI.pack(parent, heroId, chooseSkin, onFinish), onloadcomplete)
end

function SkinPreviewLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/TwoStage/SkinPreviewLayer"
    }, oncomplete)
end

function SkinPreviewLayer:afterpreload(parent, heroId, chooseSkin, onFinish)



    self.onFinish = onFinish

    self.heroId = heroId

    LuaResManager:loadRes(
        "TwoStage",
        "SkinPreviewLayer",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            copyBlackBorder(self.transform)
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackClick))
    local content = self.transform:Find("content")

    local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
    local showToken = {32}
    local shopCfg = ShopConfig.instance():getCfgWithId(11)
    if shopCfg and not string.IsNullOrEmpty(shopCfg.show_token) then
        showToken = string.split(shopCfg.show_token, "|")
        for k, v in pairs(showToken) do
            v = tonumber(v)
        end
    end

    self.Cur = CurControllerLayer:New(GameObject.Instantiate(DD.Cur), self.transform:Find("title"), nil, nil, showToken)

    self.qRoot = content:Find("Qbg")
    self.qRoot:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onQheroClick))
    self.desc = content:Find("Desc"):GetComponent("Text")

    self.btnBuy = content:Find("btnBuy").gameObject
    self.btnBuy:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnShopItemClick))
    self.priceIcon = self.btnBuy.transform:Find("priceicon"):GetComponent("Image")
    self.price = self.btnBuy.transform:Find("price"):GetComponent("Text")
    self.packDesc = self.btnBuy.transform:Find("packdesc"):GetComponent("Text")

    self.btnUse = content:Find("btnUse").gameObject
    self.btnUse:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onUseClick))

    self.tipGo = content:Find("tip").gameObject
    self.tipLabel = self.tipGo.transform:Find("tipText"):GetComponent("Text")

    self.itemRoot = content:Find("scroll/Content")
    self.skinItemGo = content:Find("scroll/Content/skinItem").gameObject

    self.skinRoot = self.transform:Find("skinMask")

    local data = {
        id = 0,
        name = GetUITransTex(10521),
        hero_id = heroId,
        item_id = 0,
        skin_desc = GetUITransTex(10521)
    }
    self.skinItems = {}
    local siDefault = SkinPreviewItem:New(self.skinItemGo, data, handler(self, self.onSkinItemClick))
    table.insert(self.skinItems, siDefault)

    local skinArr = SkinConfig.instance():getSkinArrByHeroId(heroId)
    self.selectSkinItem = nil
    for k, v in pairs(skinArr) do
        local go = newObject(self.skinItemGo)
        go:SetActive(true)
        go.transform:SetParent(self.itemRoot)
        go.transform.localScale = Vector3.one

        local si = SkinPreviewItem:New(go, v, handler(self, self.onSkinItemClick))
        table.insert(self.skinItems, si)
        if v.id == chooseSkin then
            self.selectSkinItem = si
        end
    end
    if self.selectSkinItem == nil then
        self.selectSkinItem = self.skinItems[1]
    end

    self:onSkinItemClick(self.selectSkinItem)

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.refreshMe))

    DD:AddBackBtn(handler(self, self.onBackClick))

    return self

end

function SkinPreviewLayer:OnShopItemClick()
    if self.selectSkinItem == nil then
        return
    end

    ShopBox:ShowContent(
        self.selectSkinItem.data.sValue,
        2,
        AsyncUI.action(function()
            self:OnShopBuy()
        end, true, false)
    )
end

function SkinPreviewLayer:OnShopBuy()
    local pid = self.selectSkinItem.data.sValue
    local PJO = PurchaseConfig.instance():getItemCfgWithId(pid)
    if PJO == nil then
        return
    end

    if PJO.cost_pay ~= nil then
        GBIns:buyRMBItem(
            pid,
            AsyncUI.action(function()
            end, true, false)
        )
        return
    end

    local ItemID = tonumber(PJO.Costs[1].id)
    local IJO = ItemDic.instance():getItemCfgWithId(ItemID)
    if IJO ~= nil then
        local count = GBIns:getItemCountById(ItemID)
        local CostNum = tonumber(PJO.Costs[1].count)
        if count >= CostNum then
            GBIns:buyShopItem(
                PJO.shop_id,
                PJO.id,
                AsyncUI.action(function()
                    self:refreshMe()
                end, true, false),
                AsyncUI.action(function()
                end, true, false)
            )
        else
            PopBox:ShowPopIDAddTex(20075, IJO.name)
            return
        end
    else
        PopBox:ShowPopIDAddTex(20075, IJO.name)
        return
    end
end

function SkinPreviewLayer:onUseClick()
    if self.selectSkinItem ~= nil then
        GBIns:heroChangeSkin(
            self.selectSkinItem.heroId,
            self.selectSkinItem.itemId,
            self.selectSkinItem.skinId,
            AsyncUI.action(function()
                self:refreshMe()
            end, true, false)
        )
    end
end

function SkinPreviewLayer:refreshMe()
    for k, v in pairs(self.skinItems) do
        v:refreshState()
    end
    self:refreshBot()
end

function SkinPreviewLayer:onSkinItemClick(si)
    self.selectSkinItem = si

    self.desc.text = si.data.skin_desc or ""
    for k, v in pairs(self.skinItems) do
        v:makeSelected(false)
    end
    si:makeSelected(true)

    self:refreshBot()

    local fgName = si.heroId
    if si.skinId > 0 then
        fgName = fgName .. "_" .. si.skinId
    end

    self:UnLoadHeroFg()




    local gotemp = newSpine("home", fgName)
    self:AfterLoadSelectFg(gotemp)


    newSpine("battle", fgName,
        AsyncUI.action(function(spineObject)
            self.QHero = spineObject
            self.QHero.transform:SetParent(self.qRoot)
            self.QHero.transform.localScale = Vector3(70, 70, 1)
            self.QHero.transform.localPosition = Vector3(0, -57, 0)

            local spine = self.QHero.transform:Find("Spine"):GetComponent("SkeletonAnimation")
            self.qSpine = spine
            spine:GetComponent("Renderer").sortingOrder = 12
            self.QHero.transform:Find("Shadow"):GetComponent("SpriteRenderer").sortingOrder = 12
            spine.state:SetAnimation(0, "idle", true)
        end, true, false)
    )
end

function SkinPreviewLayer:onQheroClick()
    if self.qSpine ~= nil then
        local actionName = {"attack", "run", "victory", "fail"}
        local unitJo = UnitConfig.instance():getHeroCfgById(self.heroId)
        if unitJo then
            table.insert(actionName, unitJo.Skills[1])
            table.insert(actionName, unitJo.Skills[2])
            table.insert(actionName, unitJo.ult)
        end

        local anim = tostring(actionName[math.random(#actionName)])
        if self.qSpine.skeleton.Data:FindAnimation(anim) then
            if anim ~= "run" then
                local te2 = self.qSpine.state:SetAnimation(0, anim, false)
                te2:ClearComplete()
                te2.Complete =
                    te2.Complete +
                    Util.ToSpineEntryDelegate(
                        AsyncUI.action(function(_te)
                            local te3 = self.qSpine.state:SetAnimation(0, "idle", true)
                            te3:ClearComplete()
                        end, true, false)
                    )
            else
                self.qSpine.state:SetAnimation(0, anim, true)
            end
        else
            self:onQheroClick()
        end
    end
end

function SkinPreviewLayer:refreshBot()
    local si = self.selectSkinItem
    self.btnBuy:SetActive(false)
    self.btnUse:SetActive(false)
    self.tipGo:SetActive(false)
    if si == nil then
        return
    end

    if si.heroOwned == false and si.skinId <= 1 then
        --未获得角色，且当前选择的是默认皮肤
        self.tipGo:SetActive(true)
        self.tipLabel.text = GetUITransTex(10810)
        return
    end

    if si.owned == false then
        local isSaling = false
        local stype = si.data.sType
        local pid = self.selectSkinItem.data.sValue or 0
        local PJO = PurchaseConfig.instance():getItemCfgWithId(pid)
        if stype == 1 then
            isSaling = true
        elseif stype == 2 then
            if PJO and PJO.status_switch == 1 then
                isSaling = true
            else
                isSaling = false
            end
        elseif stype == 3 or stype == 4 or stype == 5 then
            isSaling = false
        end
        self.tipGo:SetActive(not isSaling)
        self.btnBuy:SetActive(isSaling)
        if not isSaling then
            self.tipLabel.text = si.data.source_desc
        else
            if stype == 1 then
                self.priceIcon.gameObject:SetActive(true)
                self.price.gameObject:SetActive(true)
                self.packDesc.gameObject:SetActive(false)
                if PJO then
                    if PJO.cost_pay ~= nil then
                        self.priceIcon.gameObject:SetActive(false)
                        self.price.text = CASHTAG .. PJO.cost_pay
                    else
                        local IJO = ItemDic.instance():getItemCfgWithId(PJO.Costs[1].id)
                        self.priceIcon.sprite = DD.SkillAtlas[IJO.icon]
                        self.price.text = PJO.Costs[1].count
                    end
                else
                    self.priceIcon.gameObject:SetActive(false)
                    self.price.text = ""
                end
            else
                self.priceIcon.gameObject:SetActive(false)
                self.price.gameObject:SetActive(false)
                self.packDesc.gameObject:SetActive(true)
                self.packDesc.text = si.data.source_desc
            end
        end
    else
        if si.heroOwned == false then
            --??????????????????????
            self.btnUse:SetActive(false)
            self.tipGo:SetActive(true)
            self.tipLabel.text = GetUITransTex(10810)
        else
            if si.isUsing == false then
                self.btnUse:SetActive(true)
            else
                self.tipGo:SetActive(true)
                self.tipLabel.text = GetUITransTex(10769)
            end
        end
    end
end

function SkinPreviewLayer:AfterLoadSelectFg(go)
    if go ~= nil then
        self.go_fg = go
        self.go_fg:SetActive(true)
        self.go_fg.transform:SetParent(self.skinRoot)
        -- self.go_fg.name = self.transform.parent.name
        self.go_fg.transform.localScale = Vector3(0.85, 0.85, 1)
        self.go_fg.transform.localPosition = Vector3(215, -61, 0)
        -- self.go_fg.transform.localScale = Vector3(1, 1, 1)
        self.go_fg.transform:SetAsFirstSibling()

        
        if  self.selectSkinItem.heroId==10032 and self.selectSkinItem.skinId==1032 then
            self.go_fg.transform.localPosition = Vector3(319, -61, 0)
        end
    end
end

function SkinPreviewLayer:UnLoadHeroFg()
    if self.go_fg ~= nil then
        destroy(self.go_fg)
    end
    self.go_fg = nil

    if self.QHero ~= nil then
        destroy(self.QHero)
        self.QHero = nil
        self.qSpine = nil
    end
end

function SkinPreviewLayer:onBackClick()
    DD:DelOneBackBtn()

    if self.onFinish ~= nil then
        self.onFinish()
    end

    destroy(self.gameObject)
end

function SkinPreviewLayer:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
end


AsyncUI.install(SkinPreviewLayer, "ControllerLayer.TwoStageBox.SkinPreviewLayer", 5, true)
return SkinPreviewLayer

local CurControllerLayer = {}

CurControllerLayer.__index = CurControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = require "Config.ItemDic"

local MenuTagItem = import(".MenuTag.MenuTagItem")

local CurItem = import(".Cur.CurItem")
local PhysicItem = import(".Cur.PhysicItem")
local PurchaseConfig = import("Config.PurchaseConfig")
local GoldExchangePanel = import(".Cur.GoldExchangePanel")

function CurControllerLayer:New(_go, parentTransform, onBack, onBackHome, Items, _layer, ExJump, isInShop, toGem, toGold, posOffset)
    local self = {}
    setmetatable(self, CurControllerLayer)
    self.gameObject = _go
    -- self.gameObject.layer = 5
    self.transform = _go.transform
    self.parentTransform = parentTransform
    self.transform:SetParent(parentTransform)
    if posOffset == nil then
        posOffset = Vector3.zero
    end
    self.transform.localPosition = Vector3.zero + posOffset
    self.transform.localScale = Vector3.one
    self.onBack = onBack
    self.onBackHome = onBackHome
    self.ExJump = ExJump
    self.isInShop = isInShop
    self.toGem = toGem
    self.toGold = toGold
    -- 万能密钥 back
    local items = Items or {4, 1, 2}
    if exchangeCoreOpen() and Items == nil then
        items = {4, 1, 2, 32}
    end

    self.TiliInfo = self.transform:Find("TiliInfo").gameObject
    self.goldPanel = GoldExchangePanel:New(self.transform:Find("goldPanel"))
    self.goldPanel.gameObject:SetActive(false)

    if _layer ~= nil then
        setLayer(self.gameObject, _layer, true)
        --PopBox:ShowPopTex("层级已经设置")
    -- self.gameObject.layer = _layer
    -- self.TiliInfo.layer = _layer
    -- self.goldPanel.gameObject.layer = _layer
    end

    self.itemRoot = self.transform:Find("CurItems")

    self.circlePS = self.transform:Find("CirclePs")
    self.circlePS.gameObject:SetActive(false)

    self.currencyTransform = {}
    self.CurItems = {}
    for i = 1, 4 do
        local tr = self.transform:Find("CurItems/CurItem" .. i)
        table.insert(self.currencyTransform, tr)
    end

    --增加体力栏

    self.TiliInfo:SetActive(false)
    self.TiliT1 = self.TiliInfo.transform:Find("NextTime"):GetComponent("Text")
    self.TiliT2 = self.TiliInfo.transform:Find("AllTime"):GetComponent("Text")
    self.Physics = {}
    local addItemGo = self.TiliInfo.transform:Find("addItem").gameObject
    addItemGo:SetActive(false)
    self.physicSC = self.TiliInfo.transform:Find("AddItems"):GetComponent("SuperScrollViewController")
    self.physicScrollRect = self.physicSC:GetComponent("ScrollRect")
    self.ds = {}
    self.physicSC:NewScroll(
        addItemGo,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshPhysicItem(Tr_item, _ItemId + 1)
        end
    )
    local CloseTiliBtn =
        self.TiliInfo.transform:Find("white"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:ReSetInfo()
            self:ShowTiliInfo(false)
        end
    )

    self.gameObject:SetActive(true)

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.E1 = self.TiliInfo.transform:Find("E1")
            self.E2 = self.TiliInfo.transform:Find("E2")
            self.E1.gameObject:SetActive(false)
            self.E2.gameObject:SetActive(false)
        end
    end

    self:Show(true)
    self:SetTitle(items)
    self:RefeshTitle()

    self:screenAdapt()

    -- curListener = curListener + 1
    -- luaIdePrintWarn("curListener add:" .. curListener)
    self.physicalListener = G_EventDispatcher:addEvent("RefreshPhysical", handler(self, self.RefeshTitle))
    self.currencyListener = G_EventDispatcher:addEvent("RefreshCurrency", handler(self, self.RefeshTitle))

    return self
end

function CurControllerLayer:screenAdapt()
    local screenwidth = UnityEngine.Screen.width
    local screenheight = UnityEngine.Screen.height

    local pct = screenwidth / screenheight
    local org_pct = pct
    if pct > MAX_RESOLUTION then
        screenwidth = screenheight * MAX_RESOLUTION
        pct = MAX_RESOLUTION
    end

    if pct > 16 / 9 then
        local width = pct * 720
        local tmp = (width - 1280) / 2.0
        self.transform.localPosition = Vector3(self.transform.localPosition.x + tmp, self.transform.localPosition.y, self.transform.localPosition.z)
    end
end

function CurControllerLayer:onUpdate()
    if self.TiliInfo.activeSelf then
        self:updatePhyInfo()
    end
end

function CurControllerLayer:onRefreshPhysicItem(tr, id)
    for k, v in pairs(self.Physics) do
        if v.transform == tr then
            v:SetItem(self.ds[id])
            return
        end
    end

    local pp = PhysicItem:New(tr, handler(self, self.onPhyUseClick), handler(self, self.onPhyGetClick))
    pp:SetItem(self.ds[id])
    table.insert(self.Physics, pp)
end

function CurControllerLayer:onPhyUseClick(pp)
    if pp.ItemID == 5001 then
        ShopBox:BuyPhysics(
            function()
                self:OnShopBuy()
            end
        )
    else
        local _items = {}
        local id = pp.ItemID
        _items[tostring(id)] = {
            count = 1
        }
        GBIns:UseTreasureItem(
            _items,
            function()
                self:refreshPhyScroll(true)
            end,
            function()
            end
        )
    end
end

function CurControllerLayer:refreshPhyScroll()
    self.ds = nil
    self.ds = {5001}
    for i = 51, 53 do
        if GBIns:getItemCountById(i) > 0 and GBIns:GetItemExpireDate(i) then
            table.insert(self.ds, i)
        end
    end

    for i = 18, 20 do
        table.insert(self.ds, i)
    end

    self.physicScrollRect.verticalNormalizedPosition = 1
    self.physicSC:ContinueScroll(#self.ds)
end

function CurControllerLayer:onPhyGetClick(pp)
    local id = pp.ItemID
    if id == 5001 then
        if self.ExJump ~= nil then
            self:ReSetInfo()
            self:ExJump()
        end

        if not self.isInShop then
            --local layer = import("ControllerLayer.NewShopControllerLayer")
            local layer = import("ControllerLayer.ShopControllerLayer")
            local si =
                layer:New(
                getRootPos(),
                function()
                    self:onBack()
                end,
                function()
                    self:ReSetInfo()
                    self:onBackHome()
                end
            )
            si:MakeSelect(2)
        end
    else
        self:Jump(id)
    end
end

--设置标题栏
function CurControllerLayer:SetTitle(Items, show)
    table.Clear(self.CurItems)

    self.circlePS.gameObject:SetActive(false)

    if #Items > 3 then
        self.itemRoot.localScale = Vector3(0.9, 0.9, 1)
    else
        self.itemRoot.localScale = Vector3(1, 1, 1)
    end

    for i, v in ipairs(self.currencyTransform) do
        v.gameObject:SetActive(false)
    end

    for i = 1, #Items do
        self.CurItems[i] =
            CurItem:New(
            self.currencyTransform[i],
            Items[i],
            function(_ci)
                self:OnCurItemClick(_ci)
            end
        )
        if Items[i] == 4 or Items[i] == 2 or Items[i] == 32 or Items[i] == 1 then
            self.CurItems[i]:showAddBtn(true)
            if Items[i] == 1 then
                self:checkFreeGold(self.CurItems[i])
            end
        else
            self.CurItems[i]:showAddBtn(false)
        end
    end
end

function CurControllerLayer:checkFreeGold(curItem)
    self.circlePS.gameObject:SetActive(false)

    local shopData = GBIns:getShop(25)
    if shopData then
        local itemData = shopData[1]
        if itemData then
            local stockData = PurchaseConfig.instance():getItemCfgWithId(itemData.stock_id)
            if stockData then
                local buyCount = itemData.buy_cnt
                local costArr = JS2Items(stockData.cost)
                if buyCount == 0 and #costArr > 0 then
                    self.circlePS.gameObject:SetActive(true)
                    self.circlePS:SetParent(curItem.transform)
                    self.circlePS.localPosition = Vector3(81, 0, 0)
                    self.goldFreeListener = G_EventDispatcher:addEvent("removeGoldFreeTip", function()
                        self.circlePS.gameObject:SetActive(false)
                    end)
                    return
                end
            end
        end
    end
end

--刷新标题栏
function CurControllerLayer:RefeshTitle()
    for i, v in pairs(self.CurItems) do
        if v.gameObject ~= nil and v.gameObject.activeSelf then
            if v.ItemID == 4 then
                v:RefeshNum(GBIns:getPhysic() .. "/" .. GBIns:getMaxPhysic())
            else
                v:RefeshNum(GBIns:getItemCountById(v.ItemID))
            end
        end
    end
end

--重置状态
function CurControllerLayer:ReSetInfo()
    for i, v in pairs(self.CurItems) do
        if v.gameObject.activeSelf then
            v:MakeSelected(false)
        end
    end

    self:ShowTiliInfo(false)
end

--点击加道具
function CurControllerLayer:OnCurItemClick(_ci)
    self:ReSetInfo()

    if _ci.ItemID == 4 then
        for i, v in ipairs(self.CurItems) do
            if v.ItemID == 4 then
                v:MakeSelected(true)
            end
        end
        self:openTiliInfo()
    elseif _ci.ItemID == 2 or _ci.ItemID == 32 then
        local tempFunc = function()
            if not self.isInShop then
                if type(self.ExJump) == "function" then
                    self.ExJump()
                end
                --local layer = NewShopControllerLayer
                local layer = import("ControllerLayer.ShopControllerLayer")

                local si =
                    layer:New(
                    getRootPos(),
                    function()
                        self:onBack()
                    end,
                    function()
                        self:ReSetInfo()
                        self:onBackHome()
                    end
                )
                si:MakeSelect(2)
            else
                if self.toGem then
                    self.toGem()
                end
            end
        end
        -- 万能密钥 back
        if exchangeCoreOpen() and _ci.ItemID == 2 and GBIns:getItemCountById(32) > 0 then
            CoreExchange:Show(true, 2)
        else
            tempFunc()
        end
    elseif _ci.ItemID == 1 then
        -- if not self.isInShop then
        --     if type(self.ExJump) == "function" then
        --         self.ExJump()
        --     end

        --     --local layer = NewShopControllerLayer
        --     local layer = import("ControllerLayer.ShopControllerLayer")

        --     local si =
        --         layer:New(
        --         getRootPos(),
        --         function()
        --             self:onBack()
        --         end,
        --         function()
        --             self:ReSetInfo()
        --             self:onBackHome()
        --         end
        --     )
        --     si:MakeSelect(4)
        -- else
        --     if self.toGold then
        --         self.toGold()
        --     end
        -- end
        self:openGoldPanel()
    end
end

function CurControllerLayer:openGoldPanel()
    self.goldPanel:Show(true)
    --PopBox:ShowPopTex("已经打开了")
end

function CurControllerLayer:openTiliInfo()
    self:ShowTiliInfo(true)
    self:refreshPhyScroll()
end

function CurControllerLayer:updatePhyInfo()
    if GBIns:getPhysic() >= GBIns:getMaxPhysic() then
        self.TiliT1.text = GetUITransTex(10504) .. "  : 00:00:00"
        self.TiliT2.text = GetUITransTex(10505) .. "  : 00:00:00"
    else
        local T1 = GBIns:getPhysicalNextTime()
        local T2 = GBIns:getAllPhysicLeftTimeStr() --GBIns:getPhysicalLeftTime()
        self.TiliT1.text = GetUITransTex(10504) .. "  : " .. T1.Hour .. ":" .. T1.Min .. ":" .. T1.Sec
        self.TiliT2.text = GetUITransTex(10505) .. "  : <color=#4fff81>" .. T2.Hour .. ":" .. T2.Min .. ":" .. T2.Sec .. "</color>"
    end
end

function CurControllerLayer:ShowTiliInfo(_bool)
    self.TiliInfo:SetActive(_bool)
    -- self.Physics[1] =
    --     PhysicItem:New(
    --     self.Physics[1].transform,
    --     5001,
    --     function()
    --         ShopBox:BuyPhysics(
    --             function()
    --                 self:OnShopBuy()
    --             end
    --         )
    --     end,
    --     function()
    --         if self.ExJump ~= nil then
    --             self:ReSetInfo()
    --             self:ExJump()
    --         end
    --         -- else
    --         -- self.parentTransform.parentTransform.gameObject:SetActive(false)
    --         if not self.isInShop then
    --             local layer = NewShopControllerLayer

    --             local si =
    --                 layer:New(
    --                 getRootPos(),
    --                 function()
    --                     self:onBack()
    --                 end,
    --                 function()
    --                     self:ReSetInfo()
    --                     self:onBackHome()
    --                 end
    --             )
    --             si:MakeSelect(2)
    --         end
    --     end
    -- )

    -- for i = 2, 4 do
    --     local id = 16 + i
    --     self.Physics[i] =
    --         PhysicItem:New(
    --         self.Physics[i].transform,
    --         id,
    --         function()
    --             local _items = {}
    --             _items[tostring(id)] = {
    --                 count = 1
    --             }
    --             GBIns:UseTreasureItem(
    --                 _items,
    --                 function()
    --                     self:ShowTiliInfo(true)
    --                 end,
    --                 function()
    --                 end
    --             )
    --         end,
    --         function()
    --             self:Jump(id)
    --         end
    --     )
    -- end
end

function CurControllerLayer:Jump(_id)
    local count = GBIns:getItemCountById(_id)
    ItemGetBoxD:RefeshInfo(
        _id,
        count,
        function()
            self:onBack()
        end,
        function()
            self.onBackHome()
        end,
        function()
            self:ExJump()
        end
    )
end

function CurControllerLayer:OnShopBuy()
    local count = GBIns:getItemCountById(2)
    local CostNum = self.Physics[1].Cost
    if GBIns:isItemEnough(2, CostNum) then
        GBIns:buyShopItem(
            5,
            5001,
            function()
                self:refreshPhyScroll()
            end,
            function()
                logError("购买失败")
            end
        )
    else
        return
    end
end

function CurControllerLayer:onDestroy()
    -- luaIdePrintWarn("on tilecomponent destroy")
    -- curListener = curListener - 1
    -- luaIdePrintWarn("curListener remove:" .. curListener)
    if self.physicalListener then
        G_EventDispatcher:removeEvent(self.physicalListener.ename, self.physicalListener.el)
    end
    if self.currencyListener then
        G_EventDispatcher:removeEvent(self.currencyListener.ename, self.currencyListener.el)
    end
    if self.goldFreeListener then
        G_EventDispatcher:removeEvent(self.goldFreeListener.ename, self.goldFreeListener.el)
    end
    self.physicalListener = nil
    self.currencyListener = nil
    self.goldFreeListener = nil
end

function CurControllerLayer:Show(_bool)
    self.gameObject:SetActive(_bool)
end

function CurControllerLayer:ShowAddBtn(b)
    for k, v in pairs(self.CurItems) do
        v:showAddBtn(b)
    end
end

function CurControllerLayer:getCurItemByItemid(itemid)
    for i, v in pairs(self.CurItems) do
        if v.gameObject.activeSelf then
            if v.ItemID == itemid then
                return v
            end
        end
    end
    return nil
end

function CurControllerLayer:setScale(scale)
    if self.itemRoot then
        self.itemRoot.localScale = scale
    end
end

return CurControllerLayer

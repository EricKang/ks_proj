local CashShop = {}

CashShop.__index = CashShop

local ItemDic = require "Config.ItemDic"

local ActiveConfig = import("Config.ActiveConfig")

local CashShopItem = import(".CashShopItem")

local PurchaseConfig = import("Config.PurchaseConfig")
local ShopConfig = require "Config.ShopConfig"
local EventDispatcher = require("Common.EventDispatcher")
local CashRewardItem = import(".CashRewardItem")
local SimpleItem = import("..Bag.SimpleItem")

function CashShop:New(go)
    local self = {}
    setmetatable(self, CashShop)
    self.transform = go.transform
    self.gameObject = go

    self.cashShowList = {}
    self.cashContent = self.transform:Find("Up/Mask/List")
    self.cashItems = {}
    self.goCashItem = self.transform:Find("Up/Mask/List/CashItem").gameObject
    local ci = CashShopItem:New(self.goCashItem.transform, handler(self, self.OnShopItemClick))
    self.goCashItem:SetActive(false)
    table.insert(self.cashItems, ci)

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.refreshShop))
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self.isShow = false
    self.gameObject:SetActive(false)
    --self.tr_cashreward = self.transform:Find("CashReward")
    --self.tr_cashreward.gameObject:SetActive(true)

    --欧美充值累计
    if isENChannel() then
        ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        self.tr_cashreward = self.transform:Find("CashReward")
        self.go_arrowLeft = self.tr_cashreward:Find("arrowleft").gameObject
        self.go_arrowRight = self.tr_cashreward:Find("arrowright").gameObject
        self.tr_cashreward.gameObject:SetActive(false)
        self.reward_list = {}
        self.reward_items = {}
        self.tr_itemRoot = self.tr_cashreward:Find("RewardList")
        self.tr_list = self.tr_cashreward:Find("RewardList/Mask/List")
        self.go_cashItem = self.tr_cashreward:Find("CashRewardItem").gameObject
        self.go_cashItem:SetActive(false)
        self.items = {}
        for i = 1, 4 do
            table.insert(self.items, self.tr_cashreward:Find("content/item" .. i))
        end
        for k, v in pairs(self.items) do
            self.items[k].gameObject:SetActive(false)
        end
        self.SCView = self.tr_itemRoot:GetComponent("SuperScrollViewController")
        self.SCView:NewScroll(
            self.go_cashItem,
            0,
            function(Tr_item, _ItemId)
                self:_onRefesh(Tr_item, _ItemId)
            end
        )
        self.go_rechargeBtn = self.tr_cashreward:Find("rechargeBtn").gameObject
        self.rechargeBtn =
            self.tr_cashreward:Find("rechargeBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self.tr_cashreward.gameObject:SetActive(false)
                self.tr_Up.gameObject:SetActive(true)
            end
        )

        self.go_getBtn = self.tr_cashreward:Find("GetBtn").gameObject
        self.go_getBtn:SetActive(false)
        self.getBtn =
            self.tr_cashreward:Find("GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self:onGetClick()
            end
        )

        self.tr_Up = self.transform:Find("Up")
        self.need_t = self.tr_cashreward:Find("need_t"):GetComponent("Text")
        self.go_need = self.tr_cashreward:Find("need_t").gameObject
        self.toRewardBtn =
            self.transform:Find("Up/toRewardBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self.tr_Up.gameObject:SetActive(false)
                self.tr_cashreward.gameObject:SetActive(true)

                GBIns:getTotalCumulative(
                    function(data)
                        self.totalNum = data.total_recharge
                        self:RefeshItems()
                        self.score_t.text = string.format(GetUITransTex(11341), data.total_recharge)
                        --"累计充值："..data.total_recharge
                    end,
                    function()
                    end
                )
            end
        )
        self.toRewardBtn = self.transform:Find("Up/toRewardBtn")
        self.score_t = self.transform:Find("score"):GetComponent("Text")
        self.go_score = self.transform:Find("score").gameObject

        if ActiveConfig:isActiveOpen( ActiveEnum.ALLCHARGE) then
            self.toRewardBtn.gameObject:SetActive(true)
            self.go_score:SetActive(true)
        else
            self.toRewardBtn.gameObject:SetActive(false)
            self.go_score:SetActive(false)
        end
    

        self.toCashBtn =
            self.tr_cashreward:Find("toCashBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self.tr_Up.gameObject:SetActive(true)
                self.tr_cashreward.gameObject:SetActive(false)
            end
        )

        GBIns:getTotalCumulative(
            function(data)
                self.totalNum = data.total_recharge
                self:RefeshItems()
                self.score_t.text = string.format(GetUITransTex(11341), data.total_recharge)
                --"累计充值："..data.total_recharge
            end,
            NOP
        )

        self:RefeshItems()
    end
    return self
end

function CashShop:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
end

function CashShop:refreshShop()
    if self.isShow and self.gameObject ~= nil and self.gameObject.activeSelf then
        self:refreshCashShop(self.nowShopId)
    end
    self:RefeshItems()
    --if self.
end

function CashShop:Show(bool, shopId)
    self.isShow = bool
    self.gameObject:SetActive(bool)
    if bool then
        self:LoadHeroFg(10001, 0)
        self:InitShop(shopId)
    else
    end
end

function CashShop:InitShop(shopid)
    self.nowShopId = shopid
    self:refreshCashShop(self.nowShopId)
end

function CashShop:refreshCashShop(shopId)
    self:getShopList(shopId)

    for k, v in pairs(self.cashItems) do
        v.gameObject:SetActive(false)
    end

    local nowItemCount = #self.cashItems
    for id = 1, #self.cashShowList do
        local ci = nil
        if id <= nowItemCount then
            ci = self.cashItems[id]
        else
            ci = self:getNewCashItem()
        end
        ci.gameObject:SetActive(true)
        self:onRefreshCashShop(ci, id)
    end
end

function CashShop:getNewCashItem()
    local go = newObject(self.goCashItem)
    go.transform:SetParent(self.cashContent)
    go.transform.localScale = Vector3(1, 1, 1)
    local ci = CashShopItem:New(go.transform, handler(self, self.OnShopItemClick))
    table.insert(self.cashItems, ci)
    return ci
end

function CashShop:onRefreshCashShop(ci, id)
    if self.nowShopId < 20000 then
        ci:refreshMe(self.cashShowList[id])
    end
end

function CashShop:OnShopItemClick(mi)
    self.ItemNow = mi

    ShopBox:ShowContent(
        self.ItemNow.ItemId,
        2,
        function()
            self:OnShopBuy()
        end
    )
end

function CashShop:getShopList(shopid)
    table.Clear(self.cashShowList)
    if shopid < 20000 then
        local ShopList = GBIns:getShop(shopid) or {}

        for k, v in pairs(ShopList) do
            local PJO1 = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
            if PJO1.status_switch == 1 or PJO1.status_switch == nil then
                table.insert(self.cashShowList, v)
            end
        end

        table.sort(
            self.cashShowList,
            function(a, b)
                return a.stock_id < b.stock_id
            end
        )
    end
end

function CashShop:OnShopBuy()
    GBIns:buyRMBItem(
        self.ItemNow.ItemId,
        function()
        end
    )
end

function CashShop:LoadHeroFg(sid, skinid)
    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = "" .. self.NowFg
    if skinid > 0 then
        fgName = fgName .. "_" .. skinid
    end

    local go = LG.AssetMgr.LoadHomeFg(fgName)
    self.Spine = newObject(go)
    self.Spine:SetActive(true)
    self.Spine.transform:SetParent(self.transform)
    self.Spine.transform.localPosition = Vector3(-166, -27, 0)
    self.Spine.transform.localScale = Vector3(0.85, 0.85, 1)
    self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation"):GetComponent("Renderer").sortingOrder = 4
    self.Spine.gameObject:SetActive(true)
end

--卸载spine
function CashShop:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine.gameObject)
    end
    self.Spine = nil
end

--欧美累计充值相关
function CashShop:_onRefesh(_transform, ID)
    for k, v in pairs(self.reward_items) do
        if v.transform == _transform then
            v:refeshMe(self.reward_list[ID + 1], self.quest_state, ID + 1)
            return
        end
    end

    local item =
        CashRewardItem:New(
        _transform,
        self.reward_list[ID + 1],
        self.quest_state,
        ID + 1,
        function(_item)
            self:ClickReward(_item)
        end
    )
    table.insert(self.reward_items, item)
end

function CashShop:getRewardList()
    self.reward_list = {}
    self.quest_state = {}
    --self.fin_quest = {}
    --self.reward_list = ActiveConfig.totalRechargeCfg


    if type(ActiveConfig.totalRechargeCfg.quests) == "table" then
      if ActiveConfig:isActiveOpen(ActiveEnum.ALLCHARGE)  then
        for k, v in pairs(ActiveConfig.totalRechargeCfg.quests) do
            table.insert(self.reward_list, v)
        end
    
        for k,v in pairs(self.reward_list) do
            local quest =  GBIns:getQuestWithQid(v.cid)
            table.insert(self.quest_state,quest)
        end
    
    
        for k,v in pairs(self.reward_list) do
            local quest =  GBIns:getFinishedQuestWithQid(v.cid)
            local quests = {}
            quests["id"] = quest
            quests["qid"] = quest
            --quest["num"] = QJO_fin.goal_val
            quests["state"] = 3
            table.insert(self.quest_state,quests)
        end
    end
end


   --[[ for k, v in pairs(GBIns.allquests) do
        if self.reward_list ~= nil then
            for i, j in pairs(self.reward_list) do
                if v.qid == j.cid then
                    table.insert(self.quest_state, v)
                    print(123)
                end
            end
        end
    end
    for k, v in pairs(GBIns.finished_quest) do
        if self.reward_list ~= nil then
            for i, j in pairs(self.reward_list) do
                if v == j.cid then
                    --table.insert(self.fin_quest,v)
                    --print(123)
                    local quest = {}
                    quest["id"] = v
                    quest["qid"] = v
                    --quest["num"] = QJO_fin.goal_val
                    quest["state"] = 3
                    table.insert(self.quest_state, quest)
                end
            end
        end
    end
    --]]

   
end

function CashShop:sortItems(list)
    table.sort(
        list,
        function(a, b)
            local idxa = a.goal_val
            local idxb = b.goal_val
            for k, v in pairs(self.quest_state) do
                if v.qid == a.cid then
                    if v.state == 3 then
                        idxa = idxa + 100000
                    elseif v.state == 1 then
                        idxa = idxa - 100000
                    else
                        idxa = idxa + 10000
                    end
                end
            end
            for k, v in pairs(self.quest_state) do
                if v.qid == b.cid then
                    if v.state == 3 then
                        idxb = idxb + 100000
                    elseif v.state == 1 then
                        idxb = idxb - 100000
                    else
                        idxb = idxb + 10000
                    end
                end
            end
            return idxa < idxb
        end
    )
end

function CashShop:MakeSelectItem(_item)
    for k, v in pairs(self.reward_items) do
        v.go_Choose:SetActive(false)
    end
    if _item~=nil then
        _item.go_Choose:SetActive(true)
    end
 
end

function CashShop:ClickReward(_item)
    self.go_need:SetActive(false)
    self.now_item = _item
    self:MakeSelectItem(self.now_item)
    for k, v in pairs(self.items) do
        self.items[k].gameObject:SetActive(false)
    end
    local item = JS2Items(_item.data.rewards)
    for k, v in pairs(item) do
        self.items[k].gameObject:SetActive(true)
        SimpleItem:SetItem(self.items[k], item[k].count, item[k].id, 1, nil, nil, true)
    end
    self.need_t.text = ""
    local need = 0
    if self.totalNum - self.now_item.data.goal_val >= 0 then
        self.go_need:SetActive(false)
    else
        self.go_need:SetActive(true)
        need = self.now_item.data.goal_val - self.totalNum
        self.need_t.text = string.format(GetUITransTex(11343), need)
    end
    --self.need_t.text =

    if self.now_item.isCanOpen then
        --领取按钮打开
        self.go_getBtn:SetActive(true)
        self.go_rechargeBtn:SetActive(false)
    else
        self.go_rechargeBtn:SetActive(true)
        self.go_getBtn:SetActive(false)
    end
end

function CashShop:CloseReward()
    for k, v in pairs(self.items) do
        self.items[k].gameObject:SetActive(false)
    end
end

function CashShop:onGetClick()
    if self.now_item ~= nil then
        GBIns:completeQuest(
            self.now_item.quest_id,
            function(obj) 
                PopRewardBox:ShowPopItems(
                    obj,
                    function()
                    end
                )
                self:RefeshItems()
                self.go_rechargeBtn:SetActive(false)
                self.go_getBtn:SetActive(false)
                self:MakeSelectItem(nil)
                self:CloseReward()
            end,
            NOP
        )
    end
 
end

function CashShop:RefeshItems()
    self:getRewardList()
    -- 做排序
    self:sortItems(self.reward_list)
    self.SCView:ContinueScroll(#self.reward_list)


end

function CashShop:onUpdate()
    if self.tr_list.transform.localPosition.x > 0 then
        self.go_arrowLeft:SetActive(false)
        self.go_arrowRight:SetActive(true)
    elseif self.tr_list.transform.localPosition.x < 0 and self.tr_list.transform.localPosition.x > -(36 * (#self.reward_items - 1)) then
        self.go_arrowLeft:SetActive(true)
        self.go_arrowRight:SetActive(true)
    elseif self.tr_list.transform.localPosition.x <= -(36 * (#self.reward_items - 1)) then
        self.go_arrowLeft:SetActive(true)
        self.go_arrowRight:SetActive(false)
    end
end

return CashShop

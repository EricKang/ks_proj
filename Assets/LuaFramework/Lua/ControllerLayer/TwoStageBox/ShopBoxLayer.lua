local AsyncUI = require("Utils.AsyncUI")
local ShopBoxLayer = {
    isInited = false
}
ShopBoxLayer.__index = ShopBoxLayer;

local LuaResManager = require("Utils.LuaResManager");

local QuestJoDic = require "Config.QuestConfig"
local PurchaseDic = require "Config.PurchaseConfig"
local ItemDic = require "Config.ItemDic"

local SimpleItem = import ("..Bag.SimpleItem");

ShopBox = nil

function ShopBoxLayer.instance()
    if ShopBoxLayer.__instance == nil then
        ShopBoxLayer.__instance = ShopBoxLayer:New(GameObject.Find("GB/GBCVS").transform, nil)
        ShopBox = ShopBoxLayer.__instance
    end

    return ShopBoxLayer.__instance
end

function ShopBoxLayer:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, ShopBoxLayer)
    self.parentTransform = parentTransform
    self._uiClass = ShopBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.ShopBoxLayer", AsyncUI.pack(parentTransform), onloadcomplete)
end

function ShopBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/ShopBox"
    }, oncomplete)
end

function ShopBoxLayer:afterpreload(parentTransform)
    if self.isInited then
        return
    end
    self.isInited = true
    



    LuaResManager:loadRes("TwoStage",'ShopBox'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end, true, false));

    self.Small = Util.FindChild(self.transform,"small");
    self.Big = Util.FindChild(self.transform,"big");

    self.name = Util.FindChild(self.Small,"name"):GetComponent("Text")
    self.name2 = Util.FindChild(self.Big,"name"):GetComponent("Text")
    self.info = Util.FindChild(self.Small,"desc"):GetComponent("Text")
    self.info2 = Util.FindChild(self.Big,"desc"):GetComponent("Text")
    self.icon = Util.FindChild(self.Small,"img"):GetComponent("Image")
    self.icon2 = Util.FindChild(self.Big,"img"):GetComponent("Image")
    self.num = Util.FindChild(self.Small,"num"):GetComponent("Text")

    self.Cost1 = Util.FindChild(self.transform,"Cost1"):GetComponent("Text")
    self.Cost2 = Util.FindChild(self.transform,"Cost2"):GetComponent("Text")
    self.Cost3 = Util.FindChild(self.transform,"Cost3"):GetComponent("Text")
    self.CostIcon1 = Util.FindChild(self.transform ,"CostIcon1"):GetComponent("Image")
    self.CostIcon2 = Util.FindChild(self.transform ,"CostIcon2"):GetComponent("Image")

    self.scroll = self.Big:Find("ShowItem"):GetComponent("ScrollRect")

    local tr_item = Util.FindChild(self.transform ,"Items")
    self.items = {};
    for i=0,tr_item.childCount - 1 do
        local Item = tr_item:GetChild(i)
        table.insert(self.items, Item)
    end

    self.transform:Find("big/confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onConfirmClick()
    end, true, false));
    self.transform:Find("small/confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onConfirmClick()
    end, true, false));
    self.transform:Find("big/cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onCancelClick()
    end, true, false));
    self.transform:Find("small/cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onCancelClick()
    end, true, false));

    self.ownNum = Util.FindChild(self.Small, "ownNum"):GetComponent("Text")

    self:Show(false)
    
    return self

end

function ShopBoxLayer:Show(b)
    self.gameObject:SetActive(b);
    enableUICameraBlur(b)
    if b then
        self.scroll.horizontalNormalizedPosition = 0
    end
end

-- type : 1 _ItemID类型是数据， 2 _ItemID类型是数字id  , 3-类型是数据结构， pvp商品， 4 类型是数据结构{reward = {id = x, count = x}, cost = {id = x, count = x}}
function ShopBoxLayer:ShowContent(_ItemID,Type, onfinished,discount)
    self.ItemID = _ItemID;
    if _ItemID == 0 then
        return
    end
    self.onfinished = onfinished;

    self.Big.gameObject:SetActive(false);
    self.Small.gameObject:SetActive(true);
    self.num.text = ""
    self.ownNum.text = ""


    if Type == 1 then
        local Gift = _ItemID
        self.PJO = Gift
        
        self.name.text = self:ignoreRichText(Gift.name1) .. self:ignoreRichText(Gift.name2)
        self.name2.text = self:ignoreRichText(Gift.name1) .. self:ignoreRichText(Gift.name2)
        self.info.text = Gift.desc
        self.info2.text = Gift.desc

        self.icon.sprite = DD.SkillAtlas[Gift.icon]
        self.icon:SetNativeSize() 
        self.icon2.sprite = DD.SkillAtlas[Gift.icon]
        self.icon2:SetNativeSize() 

        local index = 1
        if table.length(_ItemID.rewards)  >= 1 then
            self.Big.gameObject:SetActive(true);
            self.Small.gameObject:SetActive(false);
            for i,v in ipairs(self.items) do
                v.gameObject:SetActive(false)
            end
            for k,v in pairs(_ItemID.rewards) do
                local bi = SimpleItem:SetItem(self.items[index], v, tonumber(k),AsyncUI.action(function (_bi)
                    -- self.onClick(self)
                end, true, false),AsyncUI.action(function (_bi)
                    local itemJo = ItemDic.instance():getItemCfgWithId(tonumber(k))
                    local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;             
                    InfoBox:ShowContent(txt, _bi.transform.position)
                end, true, false));
                bi.gameObject:SetActive(true)  
                index = index + 1
            end
        end
        if self.PJO.buy_type ~= 3 then
            self.IsRmb = true;
            self.CostIcon1.gameObject:SetActive(false);
            self.CostIcon2.gameObject:SetActive(false);
            self.Cost2.gameObject:SetActive(false);
            self.Cost3.gameObject:SetActive(true);

            

            self.Cost1.text = CASHTAG .. Gift.money
            self.Cost2.text = CASHTAG .. Gift.money
            self.Cost3.text = CASHTAG .. Gift.money
        end
    elseif Type == 2 then
        self.PJO = PurchaseDic.instance():getItemCfgWithId(_ItemID)

        local showPack = true
        if self.PJO.pack ~= 1 then
            showPack = false
        end

        local isDouble = false
        if exchangeCoreOpen() then
            if self.PJO.shop_id == 2 then
                if not GBIns:IsFirstBuy(self.PJO.id) then
                    showPack = false
                else
                    isDouble = true
                    showPack = true
                end
            end
        end

        
        -- self.name.text = self.PJO.name;
        

        -- self.icon.sprite = DD.SkillAtlas[self.PJO.icon]
        -- self.icon:SetNativeSize() 

        if showPack then
            self.Big.gameObject:SetActive(true);
            self.Small.gameObject:SetActive(false);

            self.name2.text = self:ignoreRichText(self.PJO.name);
            self.icon2.sprite = DD.SkillAtlas[self.PJO.icon]
            self.icon2:SetNativeSize() 

            self.info.text = self.PJO.desc;
            self.info2.text = self.PJO.desc;

            for i,v in ipairs(self.items) do
                v.gameObject:SetActive(false)
            end
            local rewards = CloneTable(self.PJO.Items)
            if exchangeCoreOpen() then
                if isDouble then
                    local it = {
                        id = 2,
                        count = rewards[1].count
                    }
                    table.insert(rewards, it)
                end
            end
            for i=1, #rewards do
                local bi = SimpleItem:SetItem(self.items[i + 1], rewards[i].count, rewards[i].id,AsyncUI.action(function (_bi)
                    -- self.onClick(self)
                end, true, false),AsyncUI.action(function (_bi)
                    local itemJo = ItemDic.instance():getItemCfgWithId(rewards[i].id);
                    local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
                    InfoBox:ShowContent(txt, _bi.transform.position)
                end, true, false));
                bi.gameObject:SetActive(true)
            end
        else
            self.IJo = ItemDic.instance():getItemCfgWithId(self.PJO.Items[1].id)
            self.info.text = self.IJo.desc;
            self.info2.text = self.IJo.desc;
            local nameStr = self.IJo.name
            self.name.text = self:ignoreRichText(nameStr);
            self.icon.sprite = DD.SkillAtlas[self.IJo.icon]
            self.icon:SetNativeSize()
            self.num.text = "x " .. self.PJO.Items[1].count 
            self.ownNum.text = GetUITransTex(10024) .. " " .. GBIns:getItemCountById(self.PJO.Items[1].id)
        end

        if self.PJO.buy_type ~= 3 then
            if self.PJO.cost_pay ~= nil then
                self.IsRmb = true;
                self.CostIcon1.gameObject:SetActive(false);
                self.CostIcon2.gameObject:SetActive(false);
                self.Cost2.gameObject:SetActive(false);
                self.Cost3.gameObject:SetActive(true);


                local price= self.PJO.cost_pay;
                --打折
                if discount== nil or discount== 0 then
                    discount=100;
                end
                local starTime=self.PJO.discount_start;
                local endTime=self.PJO.discount_end;
                local serverTime=GBIns:GetServerTime();
                if starTime==nil or endTime==nil or  starTime=="" or endTime=="" or   (serverTime>=starTime and serverTime<=endTime) then
                    price= math.floor(price*discount/100);
                end

                if isENChannel then
                    price = self.PJO.cost_pay
                end

                self.Cost1.text = CASHTAG .. price;
                self.Cost2.text = CASHTAG .. price;
                self.Cost3.text = CASHTAG .. price;

                if self.PJO.cost_pay==0 then
                    self.Cost1.text = GetUITransTex(10137)
                    self.Cost2.text = GetUITransTex(10137)
                    self.Cost3.text = GetUITransTex(10137)
                end
            else
                self.IsRmb = false;
                self.CostIcon1.gameObject:SetActive(true);
                self.CostIcon2.gameObject:SetActive(true);
                self.Cost2.gameObject:SetActive(true);
                self.Cost3.gameObject:SetActive(false);
                local Item = ItemDic.instance():getItemCfgWithId(self.PJO.Costs[1].id)
                self.CostIcon1.sprite = DD.SkillAtlas[Item.icon]
                self.CostIcon2.sprite = DD.SkillAtlas[Item.icon]


                local price= self.PJO.Costs[1].count;
                --打折
                if discount== nil or discount== 0 then
                    discount=100;
                end
                local starTime=self.PJO.discount_start;
                local endTime=self.PJO.discount_end;
                local serverTime=GBIns:GetServerTime();
                if starTime==nil or endTime==nil or  starTime=="" or endTime=="" or   (serverTime>=starTime and serverTime<=endTime) then
                    price= math.floor(price*discount/100);
                end

                self.Cost1.text = price;
                self.Cost2.text = price;
                self.Cost3.text = price;
            end
        end
    elseif Type == 3 then
        --pvp商品
        self.PJO = _ItemID
        self.Big.gameObject:SetActive(false);
        self.Small.gameObject:SetActive(true);

        self.IJo = ItemDic.instance():getItemCfgWithId(self.PJO.itemid)
        self.info.text = self.IJo.desc;
        self.info2.text = self.IJo.desc;
        local nameStr = self.IJo.name
        self.name.text = self:ignoreRichText(nameStr);
        self.icon.sprite = DD.SkillAtlas[self.IJo.icon]
        self.icon:SetNativeSize() 

        self.IsRmb = false;
        self.CostIcon1.gameObject:SetActive(true);
        self.CostIcon2.gameObject:SetActive(true);
        self.Cost2.gameObject:SetActive(true);
        self.Cost3.gameObject:SetActive(false);
        local Item = ItemDic.instance():getItemCfgWithId(211)
        self.CostIcon1.sprite = DD.SkillAtlas[Item.icon]
        self.CostIcon2.sprite = DD.SkillAtlas[Item.icon]
        self.Cost1.text = self.PJO.cost;
        self.Cost2.text = self.PJO.cost;
        self.Cost3.text = self.PJO.cost;

        self.num.text = "x " .. self.PJO.count
        self.ownNum.text = GetUITransTex(10024) .. " " .. GBIns:getItemCountById(self.PJO.itemid)
    elseif Type == 4 then
        --调查任务商品
        self.PJO = _ItemID
        self.Big.gameObject:SetActive(false);
        self.Small.gameObject:SetActive(true);

        local rewardId = self.PJO.reward.id

        self.IJo = ItemDic.instance():getItemCfgWithId(rewardId)
        self.info.text = self.IJo.desc
        self.info2.text = self.IJo.desc
        local nameStr = self.IJo.name
        self.name.text = self:ignoreRichText(nameStr);
        self.icon.sprite = DD.SkillAtlas[self.IJo.icon]
        self.icon:SetNativeSize() 
        self.num.text = "x " .. self.PJO.reward.count

        self.IsRmb = false;
        self.CostIcon1.gameObject:SetActive(true);
        self.CostIcon2.gameObject:SetActive(true);
        self.Cost2.gameObject:SetActive(true);
        self.Cost3.gameObject:SetActive(false);
        local cost = self.PJO.cost
        local Item = ItemDic.instance():getItemCfgWithId(cost.id)
        self.CostIcon1.sprite = DD.SkillAtlas[Item.icon]
        self.CostIcon2.sprite = DD.SkillAtlas[Item.icon]
        self.Cost1.text = cost.count
        self.Cost2.text = cost.count
        self.Cost3.text = cost.count

        self.ownNum.text = GetUITransTex(10024) .. " ".. GBIns:getItemCountById(rewardId)
    end

    if self.PJO.buy_type == 3 then
        self.CostIcon1.gameObject:SetActive(false);
        self.CostIcon2.gameObject:SetActive(false);
        self.Cost2.gameObject:SetActive(false);
        self.Cost3.gameObject:SetActive(true);
        self.Cost1.text = GetUITransTex(10137)
        self.Cost2.text = GetUITransTex(10137)
        self.Cost3.text = GetUITransTex(10137)
    end

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:onCancelClick()
    end, true, false));

    self:Show(true)
end

function ShopBoxLayer:ignoreRichText(str)
    if string.find(str, "[><]") then
        str = string.match(str, ">.*<" )
        str = string.gsub(str, "[><]", "")
    end
    return str
end

function ShopBoxLayer:BuyPhysics(onfinished)
    self.ItemID = 5001;
    
    self.onfinished = onfinished;

    self.Big.gameObject:SetActive(false);
    self.Small.gameObject:SetActive(true);

    self.PJO = PurchaseDic.instance():getItemCfgWithId(self.ItemID)
    self.IJo = ItemDic.instance():getItemCfgWithId(self.PJO.Items[1].id)

    self.name.text = self:ignoreRichText(self.PJO.name);
    self.name2.text = self:ignoreRichText(self.PJO.name);
    self.info.text = self.IJo.desc;
    self.info2.text = self.IJo.desc;

    self.icon.sprite = DD.SkillAtlas[self.PJO.icon]
    self.icon:SetNativeSize() 
    self.icon2.sprite = DD.SkillAtlas[self.PJO.icon]
    self.icon2:SetNativeSize() 
    
    self.CostIcon1.gameObject:SetActive(true);
    self.CostIcon2.gameObject:SetActive(true);
    self.Cost2.gameObject:SetActive(true);
    self.Cost3.gameObject:SetActive(false);
    local Item = ItemDic.instance():getItemCfgWithId(self.PJO.Costs[1].id)


    self.num.text = "x " .. self.PJO.Items[1].count 

    self.CostIcon1.sprite = DD.SkillAtlas[Item.icon]
    self.CostIcon2.sprite = DD.SkillAtlas[Item.icon]
    self.Shop  = GBIns:getShop(self.PJO.shop_id)
    if self.Shop[1].buy_cnt < self.PJO.times then
        self.Cost1.text = self.PJO.Costs[self.Shop[1].buy_cnt + 1].count
        self.Cost2.text = self.PJO.Costs[self.Shop[1].buy_cnt + 1].count
        self.Cost3.text = self.PJO.Costs[self.Shop[1].buy_cnt + 1].count
    else
        self.Cost1.text = self.PJO.Costs[self.PJO.times].count
        self.Cost2.text = self.PJO.Costs[self.PJO.times].count
        self.Cost3.text = self.PJO.Costs[self.PJO.times].count
    end

    self.ownNum.text = ""
    
    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:onCancelClick()
    end, true, false));
    
    self:Show(true)
end

function ShopBoxLayer:onConfirmClick()
    --删除一个返回键
    DD:DelOneBackBtn()

    self.onfinished();
    self:Show(false)
    self = nil;
end


function ShopBoxLayer:onCancelClick()
    --删除一个返回键
    DD:DelOneBackBtn()

    self:Show(false)
    self = nil;
end

function ShopBoxLayer:Hide()
    self:Show(false)
    self = nil;
end


AsyncUI.install(ShopBoxLayer, "ControllerLayer.TwoStageBox.ShopBoxLayer", 2, true)
return ShopBoxLayer
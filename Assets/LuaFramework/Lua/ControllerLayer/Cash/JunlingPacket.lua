local JunlingPacket = {}

JunlingPacket.__index = JunlingPacket

local SimpleItem = import("..Bag.SimpleItem")
local ItemDic = import("Config.ItemDic")
local EventDispatcher = require("Common.EventDispatcher")

function JunlingPacket:New(transform)
    local self = {}
    setmetatable(self, JunlingPacket)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.labelName = self.transform:Find("name"):GetComponent("Text")
    self.labelLimit = self.transform:Find("limit"):GetComponent("Text")
    self.labelCost = self.transform:Find("btnBuy/cost"):GetComponent("Text")

    self.items = {}
    self.itemGo = self.transform:Find("content/item1").gameObject
    self.itemRoot = self.transform:Find("content")
    for i = 1, 4 do
        self:newItem(self.transform:Find("content/item" .. i))
    end

    self.btnBuy = self.transform:Find("btnBuy").gameObject
    self.btnOver = self.transform:Find("btnOver").gameObject

    self.btnBuy:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBuyClick()
        end
    )

    self.btnOver:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            PopBox:ShowPopID(20159)
        end
    )

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", function()
        if self.gameObject.activeSelf then
            return
        end
        self:refreshState()
    end)

    return self
end

function JunlingPacket:onDestroy()
    EventDispatcher.instance():removeEvent(self.refresh_handler.ename, self.refresh_handler.el)
end

function JunlingPacket:SetActive(b)
    self.gameObject:SetActive(b)
    self.itemRoot.gameObject:SetActive(b)
    if not b then
        self.data = nil
        self.ItemId = nil
    end
end

function JunlingPacket:NewData(data, afterBuy)
    local self = {}
    setmetatable(self, JunlingPacket)

    self.data = data
    self.ItemId = data.id
    self.afterBuy = afterBuy

    return self
end

function JunlingPacket:refreshMe(data)
    self.data = data
    self.ItemId = data.id


    self.labelName.text = data.name1 .. data.name2
    self.labelCost.text = GetUITransTex(10136).." "..CASHTAG..data.money

    for k, v in pairs(self.items) do
        v.gameObject:SetActive(false)
    end

    local index = 1
    for k, v in pairs(data.rewards) do
        local item = self.items[index]
        if item == nil then
            item = self:newItem()
        end
        item.gameObject:SetActive(true)
        item:RefeshItem(v, k)
        index = index + 1
    end

    self:refreshState()
end

function JunlingPacket:checkState()
    if GBIns:GetPayCount(self.data.stock, self.ItemId) < self.data.times then
        return true
    else
        return false
    end
end

function JunlingPacket:refreshState()
    local data = self.data
    if data then
        local leftTime = GBIns:GetPayCount(data.stock, data.id)
        local str = ""
        
        local colorStr = "<color=#ff0000>"
        if leftTime == data.times then
           colorStr = "<color=#000000>" 
        end

        if data.stock == 1 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10145), tt)
        elseif data.stock == 2 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10146), tt)
        elseif data.stock == 3 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10147), tt)
        elseif data.stock == 4 then
            local tt = colorStr .. leftTime .. "</color>/" .. data.times
            str = string.format(GetUITransTex(10148), tt)
        end
        self.labelLimit.text = str
        if self:checkState() then
            self.btnBuy:SetActive(true)
            self.btnOver:SetActive(false)
        else
            self.btnBuy:SetActive(false)
            self.btnOver:SetActive(true)
        end
    end
end

function JunlingPacket:onBuyClick()
    ShopBox:ShowContent(
        self.data,
        1,
        function()
            self:onShopBuy()
        end
    )
end

function JunlingPacket:onShopBuy()
    if self.ItemId == nil then
        return
    end

    if self:checkState() then
        if self.data.buy_type == 3 then
            GBIns:getFreeShopItem(self.ItemId, function()
                if self.afterBuy then
                    self.afterBuy()
                end
            end, function()
            end)
        else
            GBIns:buyRMBItem(self.ItemId,function (  )
                self:BuyFail()  
            end)
        end
    else
        PopBox:ShowPopID(20159)--礼包已购买
        return
    end
end

--购买失败
function JunlingPacket:BuyFail()
    PopBox:ShowPopID(20120)
end

function JunlingPacket:newItem(tr)
    if not tr then
        tr = newObject(self.itemGo).transform
        tr:SetParent(self.itemRoot)
        tr.localScale = Vector3(0.8794, 0.8794, 1)
    end
    local item =
        SimpleItem:SetItem(
        tr,
        0,
        0,
        0,
        function(item)
            local itemJo = ItemDic.instance():getItemCfgWithId(tonumber(item.ItemId))
            if itemJo then
                local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc
                InfoBox:ShowContent(txt, item.transform.position)
            end
        end
    )
    item.gameObject:SetActive(false)
    table.insert(self.items, item)
    return item
end

return JunlingPacket

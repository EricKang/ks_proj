local TestDressSelectLayer = {}

TestDressSelectLayer.__index = TestDressSelectLayer

local DressConfig = require "Config.DressConfig"
local LuaResManager = require("Utils.LuaResManager")
local testDressItem = import(".testDressItem")

function TestDressSelectLayer:New(tr)
    local self = {}
    setmetatable(self, TestDressSelectLayer)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.go_DressItem = self.transform:Find("dressItem").gameObject
    self.go_DressItem:SetActive(false)

    Util.FindChild(self.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    self.dressItems = {}
    self.dressList = {}

    self.SCView = Util.FindChild(self.transform, "ListDresss"):GetComponent("SuperScrollViewController")
    self.SCView:NewScroll(
        self.go_DressItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshDressItem(Tr_item, _ItemId + 1)
        end
    )

    return self
end

function TestDressSelectLayer:Show(b, roleItem)
    self.roleItem = roleItem
    self.gameObject:SetActive(b)
    if b then
        self:refreshScroll()
    end
end

function TestDressSelectLayer:refreshScroll()
    self:getDressList()
    self.SCView:ContinueScroll(#self.dressList)
end

function TestDressSelectLayer:getDressList()
    if #self.dressList == 0 then
        local cfgs = CloneTable(DressConfig.instance().dressCfgs)
        self.dressList = {}
        for k, v in pairs(cfgs) do
            if v.p1_type == 1 then
                table.insert(self.dressList, v)
            end
        end
        table.sort(self.dressList, function(a, b)
            local aVal = a.id
            local bVal = b.id
    
            return aVal < bVal
        end)
    end
end

function TestDressSelectLayer:onRefreshDressItem(tr, ID)
    for k, v in pairs(self.dressItems) do
        if v.transform == tr then
            v:refreshMe(self.dressList[ID])
            return
        end
    end

    local pp = testDressItem:New(tr, handler(self, self.choseDress), NOP)
    pp:refreshMe(self.dressList[ID])
    table.insert(self.dressItems, pp)
end

function TestDressSelectLayer:choseDress(pp)
    self.roleItem:setDress(pp.did)
    self:Show(false)
end

return TestDressSelectLayer

local InfinityRankPanel = {}

InfinityRankPanel.__index = InfinityRankPanel

local LuaResManager = require("Utils.LuaResManager")
local InfinityRankItem = import(".InfinityRankItem")
local PortraitConfig = import("Config.PortraitConfig")
local MenuTagItem = import("ControllerLayer.MenuTag.MenuTagItem")

function InfinityRankPanel:New(transform, onBack, onBackHome, afterRequest)
    local self = {}
    setmetatable(self, InfinityRankPanel)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.onBack = onBack
    self.onBackHome = onBackHome
    self.afterRequest = afterRequest

    self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBackClick()
        end
    )
    self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBackHomeClick()
        end
    )

    local rankTr = self.transform:Find("Rank")

    self.rankItems = {}

    local rankItem = rankTr:Find("InfinityRankItem").gameObject
    rankItem:SetActive(false)

    self.myRankItem = InfinityRankItem:New(rankTr:Find("MyRank"))

    self.rankSC = rankTr:Find("RankList"):GetComponent("SuperScrollViewController")
    self.rankSC:NewScroll(
        rankItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshRankItem(Tr_item, _ItemId + 1)
        end
    )

    local infoTr = self.transform:Find("Info")
    self.name = infoTr:Find("name"):GetComponent("Text")
    self.title = infoTr:Find("title"):GetComponent("Text")
    self.headBlank = infoTr:Find("Head/blank"):GetComponent("Image")
    self.headIcon = infoTr:Find("Head/handicon"):GetComponent("Image")
    self.curLevel = infoTr:Find("Lv/t"):GetComponent("Text")
    self.rankNum = infoTr:Find("Rank/t"):GetComponent("Text")
    self.zoneTxt = infoTr:Find("zone/t"):GetComponent("Text")

    self.menuTags = {}
    for i = 1, 2 do
        local item = MenuTagItem:SetItem(self.transform:Find("btn" .. i).gameObject)
        item.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function()
            self:getRankData(i)
        end)
        table.insert(self.menuTags, item)
    end

    self:initInfo()

    self.gameObject:SetActive(false)

    return self
end

function InfinityRankPanel:initInfo()
    self.name.text = GBIns.nickname

    --??????
    local hid = GBIns.title
    if hid == 0 then
        self.title.text = GetUITransTex(10086)
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.title.text = questJo.name
    end

    --???????
    local questJo = PortraitConfig.instance():getCfgWithId(GBIns.fhead)
    self.headBlank.sprite = DD.HeroAtlas[questJo.icon]

    --??????
    local questJo = PortraitConfig.instance():getCfgWithId(GBIns.head)
    self.headIcon.sprite = DD.HeroAtlas[questJo.icon]

    self.zoneTxt.text = GBIns.infinityInfo.zone
end

function InfinityRankPanel:onRefreshRankItem(tr, ID)
    for k, v in pairs(self.rankItems) do
        if v.transform == tr then
            v:refreshMe(self.rankData[ID], ID)
            return
        end
    end

    local ili = InfinityRankItem:New(tr)
    ili:refreshMe(self.rankData[ID], ID)
    table.insert(self.rankItems, ili)
end

function InfinityRankPanel:Show(b)
    if b then
        self:getRankData(2)
    else
        self.gameObject:SetActive(false)
        DD:DelOneBackBtn()
    end
end

function InfinityRankPanel:getRankData(_type)
    for k, v in pairs(self.menuTags) do
        v:MakeSelected(k == _type)
    end

    local onsuccess = function(obj)
        self.gameObject:SetActive(true)
        DD:AddBackBtn(handler(self, self.onBackClick))
        if self.afterRequest ~= nil then
            self.afterRequest()
        end
        self.rankData = obj.data
        self.myData = obj.mdata
        self.myRankNo = obj.myrank
        self:refreshMe()
    end

    if _type == 1 then
        GBIns:getInfinityRankList(onsuccess, NOP)
    else
        GBIns:getInfinityServerRankList(onsuccess, NOP)
    end
end

function InfinityRankPanel:refreshMe()
    self.rankSC:ContinueScroll(#self.rankData)
    self.curLevel.text = GBIns:getCurInfinityLevel() - 1
    self.rankNum.gameObject:SetActive(tonumber(self.myRankNo) ~= 0)
    self.rankNum.text = self.myRankNo

    self.myRankItem:refreshMe(self.myData, self.myRankNo)
end

function InfinityRankPanel:onBackClick()
    self:Show(false)
    if self.onBack ~= nil then
        self.onBack()
    end
end

function InfinityRankPanel:onBackHomeClick()
    if self.onBackHome ~= nil then
        self.onBackHome()
    end
end

return InfinityRankPanel

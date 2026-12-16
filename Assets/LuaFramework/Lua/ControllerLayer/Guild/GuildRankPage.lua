local GuildRankPage = {}

GuildRankPage.__index = GuildRankPage

local GuildRankItem = import(".GuildRankItem")
local LuaResManager = require("Utils.LuaResManager")

function GuildRankPage:New(transform, control)
    local self = {}
    setmetatable(self, GuildRankPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.control = control

    self.searchTex = self.transform:Find("search/searchinput"):GetComponent("InputField")
    local searchBtn = self.transform:Find("search/searchBtn"):GetComponent("JButton")

    searchBtn:SetOnClickLuaCallback(handler(self, self.onSearchClick))

    self.myRankNode = GuildRankItem:New(self.transform:Find("myInfo"))

    self.scrollTr = self.transform:Find("rankList")
    self.scrollRect = self.scrollTr:GetComponent("RectTransform")
    local item = self.transform:Find("guildInfoItem").gameObject
    item.transform:SetParent(self.scrollTr.transform)
    item:SetActive(false)

    for i = 1, 3 do
        self["gif" .. i] = GuildRankItem:New(self.transform:Find("guildInfo" .. i), handler(self, self.submitApplication), handler(self, self.cancelApplication))
    end

    self.items = {}
    self.ds = {}
    self.dsAfter3 = {}
    self.scroll = self.transform:Find("rankList"):GetComponent("SuperScrollViewController")
    self.scroll:NewScroll(
        item,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    return self
end

function GuildRankPage:refreshMe()
    table.Clear(self.dsAfter3)
    local max = (#self.ds > 3 and {3} or {#self.ds})[1]
    for i = 1, max do
        self["gif" .. i].gameObject:SetActive(true)
        self["gif" .. i]:refreshMe(self.ds[i], i)
    end
    for i = max + 1, 3 do
        self["gif" .. i].gameObject:SetActive(false)
    end

    for i = 4, #self.ds do
        table.insert(self.dsAfter3, self.ds[i])
    end

    if GBIns:inGuild() then
        self.myRankNode.gameObject:SetActive(true)
        self.myRankNode:refreshMe(self.myRankData, self.myRank)
        self.scrollRect.sizeDelta = Vector2(1145, 290)
    else
        self.scrollRect.sizeDelta = Vector2(1145, 360)
        self.myRankNode.gameObject:SetActive(false)
    end

    self.scroll:ContinueScroll(#self.dsAfter3)
end

function GuildRankPage:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.dsAfter3[_id], _id + 3)
            return
        end
    end

    local item = GuildRankItem:New(_tr, handler(self, self.submitApplication), handler(self, self.cancelApplication))
    item:refreshMe(self.dsAfter3[_id], _id + 3)
    table.insert(self.items, item)
end

function GuildRankPage:SetActive(b)
    self.gameObject:SetActive(b)
end

function GuildRankPage:openMe(afterRequest, onfaild)
    if self.needRequest then
        self.needRequest = false
        GBIns:getGuildList(
            "",
            0,
            function(data)
                self.ds = data.push
                self.myRank = data.myrank
                self.myRankData = data.mydata
    
                if afterRequest ~= nil then
                    afterRequest()
                end
                self:refreshMe()
            end,
            onfaild
        )
    else
        if afterRequest ~= nil then
            afterRequest()
        end
    end
end

function GuildRankPage:onSearchClick()
    local content = string.trim(self.searchTex.text)

    GBIns:getGuildList(
        content,
        1,
        function(data)
            self.searchTex.text = ""
            self.control:openSearchPage(2, data.push)
        end
    )
end

function GuildRankPage:submitApplication(gri)
    local gid = gri.data.id
    GBIns:submitApplication(
        gid,
        function(obj)
            local index = nil
            for k, v in pairs(self.ds) do
                if v.id == gid then
                    v.is_apply = true
                    v.apply_id = obj.id
                    break
                end
            end
            self:refreshMe()
        end,
        NOP
    )
end

function GuildRankPage:cancelApplication(gri)
    local aid = gri.data.apply_id or 0
    GBIns:cancelApplication(
        aid,
        function()
            local index = nil
            for k, v in pairs(self.ds) do
                if v.apply_id == aid then
                    v.is_apply = false
                    v.apply_id = 0
                    break
                end
            end
            self:refreshMe()
        end,
        NOP
    )
end

return GuildRankPage

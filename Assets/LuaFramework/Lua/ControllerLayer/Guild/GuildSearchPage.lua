local GuildSearchPage = {
    ANAME = "GuildSearchPage"
}

GuildSearchPage.__index = GuildSearchPage

local GuildInfoItem = import(".GuildInfoItem")

function GuildSearchPage:New(transform, control)
    local self = {}
    setmetatable(self, GuildSearchPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.control = control

    self.uiType = 1

    self.searchTex = self.transform:Find("search/searchinput"):GetComponent("InputField")
    local searchBtn = self.transform:Find("search/searchBtn"):GetComponent("JButton")

    searchBtn:SetOnClickLuaCallback(handler(self, self.onSearchClick))

    local guildInfoItem = self.transform:Find("guildInfoItem").gameObject
    guildInfoItem:SetActive(false)

    self.items = {}
    self.ds = {}
    self.scroll = self.transform:Find("Scroll"):GetComponent("SuperScrollViewController")
    self.scroll:NewScroll(
        guildInfoItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    self.title = self.transform:Find("ttbg/title"):GetComponent("Text")

    self.btnAllReject = self.transform:Find("bot/allRejectBtn").gameObject
    self.btnAllApply = self.transform:Find("bot/allApplyBtn").gameObject

    self.btnAllReject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.rejectAll))
    self.btnAllApply:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.applyAll))

    self:refreshMe()

    return self
end

--[[
    uiType
        1:玩家查看收到的邀请, 显示同意或者拒绝按钮
        2:玩家搜索公会
            2.1玩家无公会， 显示申请按钮
            2.2玩家已加入公会，不显示申请按钮
]]
function GuildSearchPage:openMe(uiType, dataList)
    self.uiType = uiType or 1
    self.ds = dataList or {}

    self:refreshMe()
end

function GuildSearchPage:refreshMe()
    local str = ""
    if self.uiType == 1 then
        str = GetUITransTex(10919)
    else
        str = GetUITransTex(10924)
    end
    self.title.text = str

    self.btnAllApply:SetActive(not GBIns:inGuild() and self.uiType == 2)
    self.btnAllReject:SetActive(self.uiType == 1)

    self.scroll:ContinueScroll(#self.ds)
end

function GuildSearchPage:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.ds[_id], self.uiType)
            return
        end
    end

    local item = GuildInfoItem:New(_tr, handler(self, self.onAgree), handler(self, self.onReject), handler(self, self.onApply), handler(self, self.cancelApplication))
    item:refreshMe(self.ds[_id], self.uiType)
    table.insert(self.items, item)
end

function GuildSearchPage:onAgree(gi)
    local id = gi.data.id
    GBIns:agreeGuildInvitation(
        id,
        function()
            self.control:openPage(1)
        end,
        NOP
    )
end

function GuildSearchPage:onReject(gi)
    local id = gi.data.id
    print(#self.ds)

    local onSuccess = function()
        local index = nil
        for k, v in pairs(self.ds) do
            if v.id == id then
                index = k
                break
            end
        end
        if index then
            table.remove(self.ds, index)
        end
        self:refreshMe()
    end

    GBIns:rejectGuildInvitation(id, onSuccess, NOP)
end

function GuildSearchPage:rejectAll()
    local ids = {}
    for k, v in pairs(self.ds) do
        table.insert(ids, v.id)
    end
    GBIns:rejectAllGuildInvitation(
        ids,
        function()
            self.ds = {}
            self:refreshMe()
        end,
        NOP
    )
end

function GuildSearchPage:applyAll()
    self.control.rankPage.needRequest = true
    local ids = {}
    for k, v in pairs(self.ds) do
        if v.is_apply ~= true then
            table.insert(ids, v.id)
        end
    end

    GBIns:submitAllApplication(
        ids,
        function(obj)
            for gid, aid in pairs(obj) do
                for k, v in pairs(self.ds) do
                    if v.id == tonumber(gid) then
                        v.is_apply = true
                        v.apply_id = tonumber(aid)
                        break
                    end
                end
            end

            self.control.rankPage.needRequest = true
            self:refreshMe()
        end
    )
end

function GuildSearchPage:onApply(gi)
    local gid = gi.data.id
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
            self.control.rankPage.needRequest = true
            self:refreshMe()
        end,
        NOP
    )
end

function GuildSearchPage:cancelApplication(gi)
    local aid = gi.data.apply_id or 0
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
            self.control.rankPage.needRequest = true
            self:refreshMe()
        end,
        NOP
    )
end

function GuildSearchPage:SetActive(b)
    self.gameObject:SetActive(b)
    if not b then
        table.Clear(self.ds)
    end
end

function GuildSearchPage:onSearchClick()
    local content = string.trim(self.searchTex.text)
    self.uiType = 2

    GBIns:getGuildList(
        content,
        1,
        function(data)
            self.searchTex.text = ""
            self.ds = data.push or {}
            self:refreshMe()
        end,
        function()
        end
    )
end

return GuildSearchPage

local MemberSearchPage = {}

MemberSearchPage.__index = MemberSearchPage

local PlayerInfoItem = import(".PlayerInfoItem")

function MemberSearchPage:New(transform, control, afterAgree, memberPage)
    local self = {}
    setmetatable(self, MemberSearchPage)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.control = control
    self.memberPage = memberPage

    self.afterAgree = afterAgree

    self.uiType = 1

    self.search = self.transform:Find("search").gameObject
    self.searchTex = self.transform:Find("search/searchinput"):GetComponent("InputField")
    local searchBtn = self.transform:Find("search/searchBtn"):GetComponent("JButton")

    searchBtn:SetOnClickLuaCallback(handler(self, self.onSearchClick))

    local item = self.transform:Find("playerInfoItem").gameObject
    item:SetActive(false)

    self.items = {}
    self.ds = {}
    self.scrollHeight = {490, 430}
    self.scroll = self.transform:Find("Scroll"):GetComponent("SuperScrollViewController")
    self.scrollRect = self.transform:Find("Scroll"):GetComponent("RectTransform")
    self.scroll:NewScroll(
        item,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    self.title = self.transform:Find("title"):GetComponent("Text")

    local bot = self.transform:Find("bot")
    self.bot = bot
    self.allReject = bot:Find("allRejectBtn").gameObject
    self.allReject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.rejectAllApplication))

    self.allAgree = bot:Find("allAgreeBtn").gameObject
    self.allAgree:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.agreeAllApplication))

    self:refreshMe()

    return self
end

function MemberSearchPage:refreshMe()
    self.bot.gameObject:SetActive(self.uiType == 2)

    self.scrollRect.sizeDelta = Vector2(1157, self.scrollHeight[self.uiType])
    self.scroll:ContinueScroll(#self.ds)
end

--[[
    uiType
        1:邀请新成员
        2:查看申请
]]
function MemberSearchPage:openMe(uiType, dataList)
    self.uiType = uiType or 1
    self.ds = dataList or {}

    self:refreshMe()
end

function MemberSearchPage:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.ds[_id], self.uiType)
            return
        end
    end

    local item = PlayerInfoItem:New(_tr, handler(self, self.invitePlayer), handler(self, self.agreeApplication), handler(self, self.rejectApplication))
    item:refreshMe(self.ds[_id], self.uiType)
    table.insert(self.items, item)
end

function MemberSearchPage:invitePlayer(pi)
    local data = pi.data
    GBIns:invitePlayerToGuild(
        data.id,
        function()
            for k, v in pairs(self.ds) do
                if v.id == data.id then
                    v.is_invite = true
                    break
                end
            end
            self:refreshMe()
        end,
        NOP
    )
end

function MemberSearchPage:agreeApplication(pi)
    local data = pi.data
    local id = data.id
    GBIns:agreePlayerApplication(
        id,
        function()
            self:afterAgree()
            self:removeData(id)
        end,
        NOP
    )
end

function MemberSearchPage:rejectApplication(pi)
    local data = pi.data
    local id = data.id
    GBIns:rejectPlayerApplication(
        id,
        function()
            self:removeData(id)
        end,
        NOP
    )
end

function MemberSearchPage:removeData(id)
    local index = nil
    for k, v in pairs(self.ds) do
        if v.id == id then
            index = k
            break
        end
    end
    if index ~= nil then
        table.remove(self.ds, index)
    end
    self:refreshMe()
end

function MemberSearchPage:SetActive(b)
    self.gameObject:SetActive(b)
end

function MemberSearchPage:rejectAllApplication()
    local ids = {}
    for k, v in pairs(self.ds) do
        table.insert(ids, v.id)
    end
    GBIns:rejectAllApplication(
        ids,
        function()
            self.ds = {}
            self:refreshMe()
        end,
        NOP
    )
end

function MemberSearchPage:agreeAllApplication()
    local ids = {}
    for k, v in pairs(self.ds) do
        table.insert(ids, v.id)
    end

    GBIns:agreeAllApplication(
        ids,
        function()
            self.ds = {}
            self:refreshMe()
            self.afterAgree(true)
        end,
        NOP
    )
end

function MemberSearchPage:onSearchClick()
    local content = string.trim(self.searchTex.text)
    self.uiType = 1

    GBIns:getInviteUserList(
        content,
        1,
        function(data)
            self.searchTex.text = ""
            self.ds = data
            self:refreshMe()
            self.memberPage:clickOnTag(self.uiType + 1)
        end
    )
end

return MemberSearchPage

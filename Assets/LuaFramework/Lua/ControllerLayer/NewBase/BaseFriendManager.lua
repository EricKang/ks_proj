local BaseFriendManager = {}

BaseFriendManager.__index = BaseFriendManager

local BaseFriendItem = import(".BaseFriendItem")
local BaseVisitLogItem = import(".BaseVisitLogItem")

function BaseFriendManager:New(tr, onVisit)
    local self = {}
    setmetatable(self, BaseFriendManager)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.onVisit = onVisit

    local page1 = self.transform:Find("page1")
    self.page1 = page1.gameObject
    local page2 = self.transform:Find("page2")
    self.page2 = page2.gameObject

    self.friendScroll = page1:Find("Scroll"):GetComponent("SuperScrollViewController")
    local friendItem = page1:Find("FriendItem").gameObject
    friendItem:SetActive(false)
    self.friendScroll:NewScroll(
        friendItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshFriendItem(Tr_item, _ItemId + 1)
        end
    )

    self.xiala = page1:Find("xiala").gameObject
    self.xiala.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.xiala:SetActive(false)
        end
    )
    self.screenList = {0, 10101, 10401, 10402, 10403}
    self.screenText = {GetUITransTex(11177), GetUITransTex(10745), GetUITransTex(11180), GetUITransTex(11181),  GetUITransTex(11182)}  --GetUITransTex()
    self.drawDownItems = {}
    for i = 1, 5 do
        local item = {}
        item.id = self.screenList[i]
        local cell = self.xiala.transform:Find("bg/cell" .. i)
        item.select = cell:Find("select").gameObject
        item.unselect = cell:Find("unselect").gameObject
        cell:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self:onScreenClick(i)
            end
        )
        table.insert(self.drawDownItems, item)
    end

    self.selectT = page1:Find("selectBtn/t"):GetComponent("Text")

    page1:Find("selectBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.xiala:SetActive(true)
        end
    )

    self.btnFriendSelect = self.transform:Find("btnfriend/select").gameObject
    self.btnLogSelect = self.transform:Find("btnlist/select").gameObject
    self.transform:Find("btnfriend"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onPageClick(1)
        end
    )
    self.transform:Find("btnlist"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onPageClick(2)
        end
    )

    self.logScroll = page2:Find("Scroll"):GetComponent("SuperScrollViewController")
    local logItem = page2:Find("logItem").gameObject
    logItem:SetActive(false)
    self.logScroll:NewScroll(
        logItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshLogItem(Tr_item, _ItemId + 1)
        end
    )


    self.allFriendlist = {}
    self.friendlist = {}
    self.friendItems = {}
    self.friendScreen = 0

    self:onScreenClick(1)
    self:onPageClick(1)

    self.logList = {}
    self.logItems = {}

    --泰文适配
    if getCurrentLan() == "Thai" then
       self.tr_btnfriend_t = self.transform:Find("btnfriend/t")
       self.tr_btnfriend_t.sizeDelta = Vector2(self.tr_btnfriend_t.sizeDelta.x,self.tr_btnfriend_t.sizeDelta.y+10)
       self.tr_btnlist_t = self.transform:Find("btnlist/t")
       self.tr_btnlist_t.sizeDelta = Vector2(self.tr_btnlist_t.sizeDelta.x,self.tr_btnlist_t.sizeDelta.y+10)
    end
    return self
end

function BaseFriendManager:onPageClick(index)
    self.page1:SetActive(index == 1)
    self.page2:SetActive(index ~= 1)
    self.btnFriendSelect:SetActive(index == 1)
    self.btnLogSelect:SetActive(index ~= 1)

    if index == 2 then
        self:getLogList()
    end
end

function BaseFriendManager:getLogList( )
    -- if self.logInited then
    --     self:refreshLogScroll()
    -- else
    table.Clear(self.logList)
    local bid = math.floor(GBIns.base_open_visit/100)
    GBIns:getVisitLog(nil, function(obj)
        self.logInited = true
        self.logList = obj or {}
        self:refreshLogScroll()
    end, NOP)
    -- end
end

function BaseFriendManager:refreshLogScroll( )
    self.logScroll:ContinueScroll(#self.logList)
end

function BaseFriendManager:onScreenClick(i)
    self.xiala:SetActive(false)
    self.friendScreen = self.screenList[i]
    self.selectT.text = self.screenText[i]
    for k, v in pairs(self.drawDownItems) do
        v.select:SetActive(i == k)
        v.unselect:SetActive(i ~= k)
    end

    self:refreshFriendScroll()
end

function BaseFriendManager:onRefreshFriendItem(tr, index)
    for k, v in pairs(self.friendItems) do
        if v.transform == tr then
            v:refreshMe(self.friendlist[index])
            return
        end
    end

    local pp =
        BaseFriendItem:New(
        tr,
        function(data)
            if self.onVisit then
                local openVisit = data.base_open_visit
                local list = {}
                for k, v in pairs(self.friendlist) do
                    if tonumber(v.base_open_visit) == openVisit then
                        table.insert(list, v)
                    end
                end
                self.onVisit(data, list)
            end
        end
    )
    pp:refreshMe(self.friendlist[index])
    table.insert(self.friendItems, pp)
end


function BaseFriendManager:onRefreshLogItem(tr, index)
    for k, v in pairs(self.logItems) do
        if v.transform == tr then
            v:refreshMe(self.logList[index])
            return
        end
    end

    local pp = BaseVisitLogItem:New(tr)
    pp:refreshMe(self.logList[index])
    table.insert(self.logItems, pp)
end

function BaseFriendManager:Show(b)
    if b then
        self:getFriendList(
            function()
                self.gameObject:SetActive(true)
            end
        )
    else
        self.gameObject:SetActive(false)
    end
end

function BaseFriendManager:getFriendList(func)
    GBIns:getFriendList(
        nil,
        0,
        function(data)
            if func ~= nil then
                func()
            end
            table.Clear(self.allFriendlist)

            local lst = data.list --好友列表 state 状态：（0.待确认，1.已添加，2.已拒绝，3.删除好友）
            for i = 1, #lst do
                local friendIt = lst[i]
                local baseOpen = tonumber(friendIt.base_open_visit) or 0
                if friendIt.state == 1 and baseOpen > 0 then
                    table.insert(self.allFriendlist, friendIt)
                end
            end

            self:refreshFriendScroll()
        end,
        NOP
    )
end

function BaseFriendManager:screenFriendList()
    table.Clear(self.friendlist)
    for k, v in pairs(self.allFriendlist) do
        if self.friendScreen == 0 then
            table.insert(self.friendlist, v)
        elseif self.friendScreen == tonumber(v.base_open_visit) then
            table.insert(self.friendlist, v)
        end
    end

    table.sort(
        self.friendlist,
        function(a, b)
            --return tonumber(a.base_open_visit) < tonumber(b.base_open_visit)
            return tonumber(a.base_build_lv) > tonumber(b.base_build_lv)
        end
    )
end

function BaseFriendManager:refreshFriendScroll()
    self:screenFriendList()
    self.friendScroll:ContinueScroll(#self.friendlist)
end

return BaseFriendManager

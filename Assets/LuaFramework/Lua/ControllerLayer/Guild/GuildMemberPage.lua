local GuildMemberPage = {
    needRequest = false
}

GuildMemberPage.__index = GuildMemberPage

local MemberInfoItem = import(".MemberInfoItem")
local PortraitConfig = import("Config.PortraitConfig")
local GuildConfig = import("Config.GuildConfig")
local MemberSearchPage = import(".MemberSearchPage")
local MenuTagItem = import("ControllerLayer.MenuTag.MenuTagItem")

function GuildMemberPage:New(transform, control)
    local self = {}
    setmetatable(self, GuildMemberPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.control = control

    self.botTags = self.transform:Find("tags").gameObject

    self.btnMember = MenuTagItem:SetItem(self.transform:Find("tags/btnMember").gameObject)
    self.btnMember.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.openMemberPage))

    self.btnInvite = MenuTagItem:SetItem(self.transform:Find("tags/btnInvite").gameObject)
    self.btnInvite.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onInviteClick))

    self.btnCheckApply = MenuTagItem:SetItem(self.transform:Find("tags/btnCheckApply").gameObject)
    self.btnCheckApply.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCheckApplyClick))
    self.btnCheckApply:setRedPointCheckFunc(
        function()
            return GBIns.guildRed
        end
    )

    self.tagItems = {self.btnMember, self.btnInvite, self.btnCheckApply}

    self.memberNum = self.transform:Find("memberNum/t"):GetComponent("Text")

    local item = self.transform:Find("memberInfoItem").gameObject
    item:SetActive(false)

    self.items = {}
    self.ds = {}

    self.scroll = self.transform:Find("Scroll"):GetComponent("SuperScrollViewController")
    self.scroll:NewScroll(
        item,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    self.btnGrid = self.transform:Find("btnGrid").gameObject

    local mask = self.btnGrid.transform:Find("mask")
    self.maskTr = mask
    self.maskRect = mask:GetComponent("RectTransform")

    self.btnAppoint = mask:Find("grid/btnAppoint").gameObject
    self.btnAppoint:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onAppointClick))

    self.btnTransfer = mask:Find("grid/btnTransfer").gameObject
    self.btnTransfer:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.transferPresient))

    self.btnDismiss = mask:Find("grid/btnDismiss").gameObject
    self.btnDismiss:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onDismissClick))

    self.btnAddFriend = mask:Find("grid/btnAddFriend").gameObject
    self.btnAddFriend:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onAddClick))

    self.btnInfo = mask:Find("grid/btnInfo").gameObject
    self.btnInfo:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onInfoClick))

    self.btnRemove = mask:Find("grid/btnRemove").gameObject
    self.btnRemove:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onRemoveClick))

    self.gridTr = mask:Find("grid")

    local gridCover = self.btnGrid.transform:Find("cover"):GetComponent("JButton")
    gridCover:SetOnClickLuaCallback(
        function()
            self:showBtnGrid(false)
        end
    )
    self.btnGrid:SetActive(false)

    local playerInfoTr = self.transform:Find("PlayerInfo")
    self.playerInfo = playerInfoTr.gameObject
    self.infoHeadBlank = playerInfoTr:Find("Head/blank"):GetComponent("Image")
    self.infoHeadIcon = playerInfoTr:Find("Head/handicon"):GetComponent("Image")

    self.infoName = playerInfoTr:Find("name"):GetComponent("Text")
    self.infoLv = playerInfoTr:Find("lv"):GetComponent("Text")
    self.infoId = playerInfoTr:Find("id"):GetComponent("Text")

    playerInfoTr:Find("btn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:showPlayerInfo(false)
        end
    )
    playerInfoTr:Find("btnConfirm"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:showPlayerInfo(false)
        end
    )
    self.playerInfo.gameObject:SetActive(false)

    self.memberSearchPage = MemberSearchPage:New(self.transform:Find("memberSearchPage"), self.control, handler(self, self.afterAgree), self)
    self.memberSearchPage:SetActive(false)
    return self
end

function GuildMemberPage:afterAgree(isAll)
    self:refreshMemberNum()
    self.needRequest = true

    if isAll then
        self:onCheckApplyClick()
    end
end

function GuildMemberPage:onAppointClick()
    if self.chooseMember ~= nil then
        local memberData = clone(self.chooseMember)
        local onYesClick = function()
            self:setMemberJob(memberData.id, 3)
        end

        self:showBtnGrid(false)
        PopTalkBox:ShowContentWithIdAndItemifno4(10050, memberData.nickname, "", "", "", onYesClick)
    end
end

function GuildMemberPage:setMemberJob(uid, job)
    GBIns:setMemberJob(
        uid,
        job,
        function(list)
            -- self.ds = list
            for k, v in pairs(self.ds) do
                if v.id == uid then
                    v.job = job
                end
                if job == 4 and v.id == GBIns.id then
                    v.job = 0
                end
            end
            self:refreshMe()
        end,
        NOP
    )
end

function GuildMemberPage:onDismissClick()
    if self.chooseMember ~= nil then
        local memberData = clone(self.chooseMember)
        local onYesClick = function()
            self:setMemberJob(memberData.id, 0)
        end

        self:showBtnGrid(false)
        PopTalkBox:ShowContentWithIdAndItemifno4(10051, memberData.nickname, "", "", "",  onYesClick)
    end
end

function GuildMemberPage:onAddClick()
    if self.chooseMember ~= nil then
        local ids = {}
        local memberData = clone(self.chooseMember)
        table.insert(ids, memberData.id)
        GBIns:applyFriend(
            ids,
            function()
                self:showBtnGrid(false)
            end,
            NOP
        )
    end
end

function GuildMemberPage:transferPresient()
    if self.chooseMember ~= nil then
        local memberData = clone(self.chooseMember)
        local onYesClick = function()
            self:setMemberJob(memberData.id, 4)
        end

        self:showBtnGrid(false)
        PopTalkBox:ShowContentWithIdAndItemifno4(10052, memberData.nickname, "", "", "",  onYesClick)
    end
end

function GuildMemberPage:onRemoveClick()
    if self.chooseMember ~= nil then
        local memberData = clone(self.chooseMember)
        local onsuccess = function()
            local index = nil
            for k, v in pairs(self.ds) do
                if v.id == memberData.id then
                    index = k
                    break
                end
            end
            if index then
                table.remove(self.ds, index)
            end
            self:refreshMe()
        end

        local onYesClick = function()
            GBIns:removeFromGuild(memberData.id, onsuccess, NOP)
        end

        self:showBtnGrid(false)
        PopTalkBox:ShowContentWithIdAndItemifno4(10053, memberData.nickname, "", "", "",  onYesClick)
    end
end

function GuildMemberPage:onInfoClick()
    if self.chooseMember ~= nil then
        local data = clone(self.chooseMember)
        self:showBtnGrid(false)
        self:showPlayerInfo(true, data)
    end
end

function GuildMemberPage:showPlayerInfo(b, data)
    self.playerInfo:SetActive(b)
    if b then
        DD:AddBackBtn(
            function()
                self:showPlayerInfo(false)
            end
        )

        self.infoLv.text = "LV-" .. data.lv
        self.infoName.text = data.nickname or ""
        self.infoId.text = "UID:" .. data.id

        --获取当前头像框
        local HandBlankID = data.fhead
        local questJo = PortraitConfig.instance():getCfgWithId(HandBlankID)
        self.infoHeadBlank.sprite = DD.HeroAtlas[questJo.icon]

        --获取当前头像
        local HandID = data.head
        local questJo2 = PortraitConfig.instance():getCfgWithId(HandID)
        self.infoHeadIcon.sprite = DD.HeroAtlas[questJo2.icon]
    else
        DD:DelOneBackBtn()
    end
end

function GuildMemberPage:onInviteClick()
    if self.tag ~= 2 then
        GBIns:getInviteUserList(
            nil,
            0,
            function(data)
                self:openMemberSearchpage(1, data)
            end,
            function()
            end
        )
    end
end

function GuildMemberPage:onCheckApplyClick()
    GBIns:getApplyList(
        function(data)
            self:openMemberSearchpage(2, data)
        end,
        function()
        end
    )
end

function GuildMemberPage:openMemberPage()
    local func = function()
        self.scroll.gameObject:SetActive(true)
        self.memberSearchPage:SetActive(false)
    end

    self:openMe(func, NOP)
end

function GuildMemberPage:openMemberSearchpage(uiType, list)
    self.scroll.gameObject:SetActive(false)
    self.memberSearchPage:SetActive(true)
    self.memberSearchPage:openMe(uiType, list)
    self:clickOnTag(uiType + 1)
end

function GuildMemberPage:refreshMe()
    self:sortMemberList()
    self.scroll:ContinueScroll(#self.ds)

    local job = GBIns:getMyGuildJob()
    self.botTags:SetActive(job >= 3)

    self:refreshMemberNum()
end

function GuildMemberPage:refreshMemberNum()
    local guildLv = (GBIns:inGuild() and {(GBIns.guildInfo.lv or 0)} or {0})[1]
    local maxNum = GuildConfig.instance():getMaxPlayerByLv(guildLv)
    local guildInfo = GBIns.guildInfo
    self.memberNum.text = guildInfo.players .. "/" .. maxNum
end

function GuildMemberPage:onMemberClick(mi)
    local data = mi.data
    local onlyShowInfo = false
    local num = 1
    if data.id == GBIns.id then
        onlyShowInfo = true
    else
        local job = GBIns:getMyGuildJob()

        if job > data.job then
            if job >= 3 then
                num = num + 1
                if job == 4 then
                    num = num + 1
                    if data.job == 0 or data.job == 3 then
                        num = num + 1
                    end
                end
            end
        end

        if data.id ~= GBIns.id and not data.is_friend then
            num = num + 1
        end
        self.btnAppoint:SetActive(job == 4 and data.job == 0 and job > data.job)
        self.btnDismiss:SetActive(job == 4 and data.job == 3 and job > data.job)
        self.btnTransfer:SetActive(job == 4 and job > data.job)
        self.btnRemove:SetActive(job >= 3 and job > data.job)
        self.btnAddFriend:SetActive(data.id ~= GBIns.id and not data.is_friend)
        onlyShowInfo = job <= data.job and data.is_friend
    end

    if not onlyShowInfo then
        self.chooseMember = data
        self:showBtnGrid(true)

        local height = 0
        if num >= 2 then
            local heightArr = {87.5, 130.75, 175.88, 230}
            local sizeDelta = self.maskRect.sizeDelta
            height = heightArr[num - 1]
            self.maskRect.sizeDelta = Vector2(sizeDelta.x, height)
        end

        local pos = mi.transform.position
        local mousePos = UnityEngine.Input.mousePosition
        local wPos = getUICamera():GetComponent("Camera"):ScreenToWorldPoint(mousePos)
        self.maskTr.position = Vector3(wPos.x, pos.y, pos.z)

        local localPosition = self.maskTr.localPosition
        local y = localPosition.y
        if y < height - 360 then
            y = height - 360
        elseif y > 360 then
            y = 360
        end

        self.maskTr.localPosition = Vector3(localPosition.x, y, 0)
    else
        self:showPlayerInfo(true, data)
    end
end

function GuildMemberPage:showBtnGrid(b)
    self.btnGrid:SetActive(b)
    if b then
        DD:AddBackBtn(
            function()
                self:showBtnGrid(false)
            end
        )
    else
        self.chooseMember = nil
        DD:DelOneBackBtn()
    end
end

function GuildMemberPage:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.ds[_id])
            return
        end
    end

    local item = MemberInfoItem:New(_tr, handler(self, self.onMemberClick))
    item:refreshMe(self.ds[_id])
    table.insert(self.items, item)
end

function GuildMemberPage:openMe(afterRequest, requestFaild)
    if self.needRequest then
        self.needRequest = false
        GBIns:getGuildMemberList(
            function(data)
                self.ds = data
                self:refreshMe()
                self:clickOnTag(1)
                if afterRequest ~= nil then
                    afterRequest()
                end
            end,
            function()
                if requestFaild ~= nil then
                    requestFaild()
                end
            end
        )
    else
        afterRequest()
        self:clickOnTag(1)
    end
end

function GuildMemberPage:clickOnTag(i)
    self.tag = i

    if i ~= 3 then
        self.btnCheckApply:checkRedPoint()
    end
    for k, v in pairs(self.tagItems) do
        v:MakeSelected(k == i)
    end
end

function GuildMemberPage:sortMemberList()
    table.sort(
        self.ds,
        function(a, b)
            if a.job == b.job then
                return a.lv > b.lv
            else
                return a.job > b.job
            end
        end
    )
    -- local data = clone(self.ds[2])
    -- for i = 1, 10 do
    --     local da = clone(data)
    --     da.job = 0
    --     table.insert(self.ds, da)
    -- end
end

function GuildMemberPage:SetActive(b)
    self.gameObject:SetActive(b)
    if b then
        self.scroll.gameObject:SetActive(true)
        self:refreshMe()
    else
        self.memberSearchPage:SetActive(false)

        self.tag = nil
    end
end

return GuildMemberPage

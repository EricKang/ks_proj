local BathRoomManager = {}

BathRoomManager.__index = BathRoomManager

local BaseDecorateData = import("Config.data.BaseDecorate")
local bathDecorateItem = import(".bathDecorateItem")
local RoomItem = import(".RoomItem")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")

function BathRoomManager:New(tr, onClose)
    local self = {}
    setmetatable(self, BathRoomManager)

    self.bid = 104

    self.transform = tr
    self.gameObject = tr.gameObject

    self.onClose = onClose

    self.page1 = self.transform:Find("page1")
    self.page2 = self.transform:Find("page2")

    self.infoT1 = Util.FindChild(self.page1, "infoT"):GetComponent("Text")
    self.infoT2 = Util.FindChild(self.page2, "infoT"):GetComponent("Text")
    local buildCfg = NewBaseBuildConfig.instance():getCfgWithId(104)
    self.infoT1.text = buildCfg.desc
    self.infoT2.text = buildCfg.desc

    self.grid = self.page1:Find("grid")
    self.building = GBIns:getBuildingByBid(104)
    self.roomItems = {}
    if self.building then
        for i = 1, 3 do
            local ri = RoomItem:New(self.grid:Find("item" .. i), 10400 + i, self.building, handler(self, self.onRoomItemClick))
            table.insert(self.roomItems, ri)
        end
    end
    --特殊房间暂时隐藏
    self.grid:Find("item4").gameObject:SetActive(false)

    self.transform:Find("Cover"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self.dtype = 1

    self.typeSelectMenu = {}
    self.selectBtns = {}
    for i = 1, 3 do
        local btn = self.transform:Find("page2/btnType" .. i)
        self.selectBtns[i] = btn.transform:Find("select").gameObject
        self.selectBtns[i]:SetActive(false)
        btn:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self:selectDecorateType(i)
            end
        )
        table.insert(self.typeSelectMenu, btn)
    end

    self.decorateScoll = self.page2:Find("Scroll"):GetComponent("SuperScrollViewController")
    local decorateItem = self.decorateScoll.transform:Find("Mask/List/decorateItem").gameObject
    self.decorateScoll:NewScroll(
        decorateItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshDecorateItem(Tr_item, _ItemId + 1)
        end
    )

    self.decorateDataList = {}
    self.decorateItems = {}

    self:openPage(1)

    return self
end

function BathRoomManager:refreshRooms()
    for k, v in pairs(self.roomItems) do
        v:refreshMe()
    end
end

function BathRoomManager:onRoomItemClick(roomItem)
    local rid = roomItem.rid
    local room = self.building:getRoomByRid(rid)
    if room then
        self.rid = rid
        self:openPage(2)
        self:refreshDecorateScroll()
    else
        self.rid = nil
        if rid % 10 == 4 then
            --购买特殊房间
            local roomUnlockCfg = NewBaseBuildConfig.instance():getRoomUnlockCfg(10404)
            local unlockItem = roomUnlockCfg.unlockItem
            PopTalkBox:ShowContentWithIdAndItemifno(
                10059,unlockItem.id,unlockItem.count,
                --"是否花费" .. unlockItem.id .. " * " .. unlockItem.count .. "解锁特殊房间",
                function()
                    GBIns:buySpecialRoom(
                        104,
                        function()
                            self.rid = rid
                            self:openPage(2)
                            self:refreshDecorateScroll()
                            self:refreshRooms()
                        end,
                        NOP
                    )
                end
            )
        else
        end
    end
end

function BathRoomManager:refreshDecorateScroll()
    self:getDecorateData()
    self.decorateScoll:ContinueScroll(#self.decorateDataList)
end

function BathRoomManager:selectDecorateType(dtype)
    for i = 1, 3 do
        self.selectBtns[i]:SetActive(false)
    end
    self.selectBtns[dtype]:SetActive(true)
    self.dtype = dtype
    self:refreshDecorateScroll()
end

function BathRoomManager:getDecorateData()
    table.Clear(self.decorateDataList)
    for k, v in pairs(BaseDecorateData) do
        if v.bud_room == self.rid and v.type == self.dtype then
            table.insert(self.decorateDataList, v)
        end
    end
end

function BathRoomManager:onRefreshDecorateItem(tr, index)
    for k, v in pairs(self.decorateItems) do
        if v.transform == tr then
            v:refreshMe(self.decorateDataList[index], self.rid, self.dtype)
            return
        end
    end

    local item = bathDecorateItem:New(tr, handler(self, self.onDecorateClick))
    item:refreshMe(self.decorateDataList[index], self.rid, self.dtype)
    table.insert(self.decorateItems, item)
end

function BathRoomManager:onDecorateClick(item)
    local cfg = item.cfg
    local room = self.building:getRoomByRid(self.rid)

    PopTalkBox:ShowContentWithIdAndItemifno4(
        10037,cfg.cost,
        GetUITransTex(11103),cfg.name,nil,
        function()
            GBIns:buyRoomDecoration(
                104,
                self.rid,
                cfg.id,
                function()
                    self:refreshDecorateScroll()
                end,
                NOP
            )
        end,
        NOP
    )
end

function BathRoomManager:openPage(page)
    self.page = page
    self.page1.gameObject:SetActive(false)
    self.page2.gameObject:SetActive(false)
    self["page" .. page].gameObject:SetActive(true)
    if page == 2 then
        self:selectDecorateType(1)
    else
        self:refreshRooms()
    end
end

function BathRoomManager:onCloseClick()
    if self.page == 2 then
        self:openPage(1)
    else
        if self.onClose ~= nil then
            self.onClose()
        end
        self:Show(false)
    end
end

function BathRoomManager:Show(b)
    self.gameObject:SetActive(b)
    if b then
        self:openPage(1)
    else
    end
end

return BathRoomManager

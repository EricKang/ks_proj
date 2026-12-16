local HeroManage = {}

HeroManage.__index = HeroManage

local HeroManageItem = import(".HeroManageItem")
local HeroManageCell = import(".HeroManageCell")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")

function HeroManage:New(tr, bid, roomId, onClose, onConfirm)
    local self = {}
    setmetatable(self, HeroManage)

    self.transform = tr
    self.gameObject = tr.gameObject

    -- self:setBuildingAndRoom(bid, roomId)

    self.onClose = onClose
    self.onConfirm = onConfirm

    self.numMax = 6

    self.page1Tr = self.transform:Find("page1")
    self.page2Tr = self.transform:Find("page2")

    self.infoT = Util.FindChild(self.transform, "infoT"):GetComponent("Text")

    self.page1Tr:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )
    self.list = self.page1Tr:Find("list") or nil
    if self.list then
        self.list.gameObject:SetActive(false)
    end

    self.btn_pulldown = self.page1Tr:Find("nameBg") or nil
    if self.btn_pulldown then
        self.btn_pulldown:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.ShowPullDown))
    end

    self.cellScroll = self.page1Tr:Find("Scroll"):GetComponent("SuperScrollViewController")
    local goCellItem = self.cellScroll.transform:Find("Mask/List/cellItem").gameObject
    self.cellScroll:NewScroll(
        goCellItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshCell(Tr_item, _ItemId + 1)
        end
    )

    self.page2Tr:Find("btnconfirm"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onSetBtnClick()
        end
    )

    self.page2Tr:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:openPage(1)
        end
    )

    self.page2Tr:Find("btnCancel"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:openPage(1)
        end
    )

    self.scroll = self.page2Tr:Find("Scroll"):GetComponent("SuperScrollViewController")
    local goHeroItem = self.page2Tr:Find("Scroll/Mask/List/heroManageItem").gameObject
    goHeroItem:SetActive(false)

    self.scroll:NewScroll(
        goHeroItem,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    self.roomSelectBtns = {}
    if self.transform:Find("page1/dropDown") then
        local dropDown = self.transform:Find("page1/dropDown")
        self.pulldown = dropDown:Find("list")
        self.pulldown.gameObject:SetActive(false)
        dropDown:Find("nameBg"):GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                if self.pulldown.gameObject.activeSelf then
                    self.pulldown.gameObject:SetActive(false)
                else
                    self.pulldown.gameObject:SetActive(true)
                end
            end
        )

        self.indexText = dropDown:Find("nameBg/index"):GetComponent("Text")
        local building = GBIns:getBuildingByBid(104)
        for i = 1, 4 do
            local roomId = 10400 + i
            local btn = {}
            local tr = self.pulldown:Find("cell" .. i)
            btn.gameObject = tr.gameObject
            btn.roomId = roomId
            btn.select = tr:Find("select").gameObject
            if isENChannel() then
                if getCurrentLan()=="Thai" then
                    btn.rect_t = tr:Find("Text"):GetComponent("RectTransform")
                    btn.rect_t.sizeDelta = Vector2(186,40)
                end
            end
            tr:GetComponent("JButton"):SetOnClickLuaCallback(
                function()
                    self:setBuildingAndRoom(104, roomId)
                    self:refreshPage1()
                    self.pulldown.gameObject:SetActive(false)
                end
            )
            table.insert(self.roomSelectBtns, btn)
        end

        self:refreshDropDownBox()
    end

    local page1 = self.transform:Find("page1")
    local top = self.transform:Find("page1/top")
    local t1 = self.transform:Find("page1/top/t1")

    self.numTex = self.transform:Find("page1/top/t1"):GetComponent("Text")
    self.numTex2 = self.transform:Find("page2/num"):GetComponent("Text")

    self.heroItems = {}
    self.dataList = {}

    self.cellItems = {}
    self.cellData = {}
    --泰文版适配
    if getCurrentLan() == "Thai" then
        self.infoT.lineSpacing = 1
        self.top_t = self.transform:Find("page1/top/t")
        self.top_t.sizeDelta = Vector2(self.top_t.sizeDelta.x, self.top_t.sizeDelta.y + 10)
        self.top_t.transform.localPosition = Vector3(self.top_t.transform.localPosition.x-26,self.top_t.transform.localPosition.y-4,0)
    end
    --英文版适配
    if getCurrentLan() == "English" then
        self.top_t = self.transform:Find("page1/top/t")
        self.en_t = self.transform:Find("page1/bg1/t1")
        self.en_t.gameObject:SetActive(false)
        self.top_t.sizeDelta = Vector2(self.top_t.sizeDelta.x+4, self.top_t.sizeDelta.y)
        self.top_t.transform.localPosition = Vector3(self.top_t.transform.localPosition.x-38,self.top_t.transform.localPosition.y,0)
    end
    return self
end

function HeroManage:setBuildingAndRoom(bid, roomId)
    self.bid = bid
    self.roomId = roomId
    self.building = GBIns:getBuildingByBid(self.bid)
    self.room = self.building:getRoomByRid(self.roomId)

    local cfg = NewBaseBuildConfig.instance():getCfgWithId(self.bid)
    self.infoT.text = cfg.desc

    self:refreshHeroNum()

    self:refreshDropDownBox()
end

function HeroManage:refreshHeroNum()
    self.building = GBIns:getBuildingByBid(self.bid)
    self.room = self.building:getRoomByRid(self.roomId)

    local funcCfg = NewBaseBuildConfig.instance():getFuncByLv(self.bid, self.building.lv)
    self.numMax = funcCfg.heroes
    self.numTex.text = #self.room.heros .. "/" .. self.numMax
end

function HeroManage:refreshDropDownBox()
    if self.bid == 104 then
        local building = GBIns:getBuildingByBid(104)
        local max = 0
        local cur = 0
        for k, v in pairs(self.roomSelectBtns) do
            local room = building:getRoomByRid(v.roomId)
            if room then
                max = max + 1
            end
            v.gameObject:SetActive(room ~= nil)
            v.select:SetActive(v.roomId == self.roomId)
            if v.roomId == self.roomId then
                cur = k
            end
        end
        self.indexText.text = cur .. "/" .. max
    end
end

function HeroManage:openPage(pageId)
    if pageId == 1 then
        self.page1Tr.gameObject:SetActive(true)
        self.page2Tr.gameObject:SetActive(false)
        self:refreshPage1()
    elseif pageId == 2 then
        self.page1Tr.gameObject:SetActive(false)
        self.page2Tr.gameObject:SetActive(true)
        self:refreshPage2()
    end
end

function HeroManage:refreshPage1()
    self:getCellData()
    self.cellScroll:ContinueScroll(#self.cellData)
    self:refreshHeroNum()
end

function HeroManage:getCellData()
    local buildingCfg = NewBaseBuildConfig.instance():getCfgWithId(self.bid)
    local maxCellNum = buildingCfg.BuildingFun[#buildingCfg.BuildingFun].heroes
    local openCellNum = NewBaseBuildConfig.instance():getFuncByLv(self.bid, self.building.lv).heroes
    local building = GBIns:getBuildingByBid(self.bid)
    self.room = self.building:getRoomByRid(self.roomId)
    local heros = self.room.heros
    table.Clear(self.cellData)
    for i = 1, #heros do
        table.insert(self.cellData, {state = 1, hid = heros[i].hid})
    end

    for i = #heros + 1, openCellNum do
        table.insert(self.cellData, {state = 2})
    end

    for i = openCellNum + 1, maxCellNum do
        table.insert(self.cellData, {state = 3})
    end
end

function HeroManage:onRefreshCell(tr, index)
    for k, v in pairs(self.cellItems) do
        if v.transform == tr then
            v:refreshMe(self.cellData[index].state, self.cellData[index].hid)
            return
        end
    end

    local item = HeroManageCell:New(tr, handler(self, self.onCellClick))
    item:refreshMe(self.cellData[index].state, self.cellData[index].hid)
    table.insert(self.cellItems, item)
end

function HeroManage:onCellClick(cell)
    if cell.state == 3 then
        PopBox:ShowPopID(20229)
    else
        self:openPage(2)
    end
end

function HeroManage:refreshPage2()
    self:getDataList()
    self.scroll:ContinueScroll(#self.dataList)
    self.numTex2.text = #self.inDutyList .. "/" .. self.numMax
end

function HeroManage:getDataList()
    table.Clear(self.dataList)
    local tempList = CloneTable(GBIns:getHeroList())

    if self.bid == 104 then
        for k, v in pairs(tempList) do
            if v.sex_int == 0 then -- 浴室屏蔽皇甫浩和刚首
                table.insert(self.dataList, v)
            end
        end
    else
        self.dataList = tempList
    end

    table.sort(
        self.dataList,
        function(a, b)
            local valA = self:getSortVal(a)
            local valB = self:getSortVal(b)
            return valA > valB
        end
    )

    self.inDutyList = {}

    for k, hero in pairs(self.dataList) do
        if hero:inBaseDuty(self.bid, self.roomId) then
            table.insert(self.inDutyList, hero.hid)
        end
    end
end

function HeroManage:getSortVal(hero)
    local val = 0
    local inCurDuty = hero:inBaseDuty(self.bid, self.roomId)
    local inDuty = hero:inBaseDuty()

    if inCurDuty then
        val = val + 100
    else
        if inDuty then
            val = val - 100
        end
    end

    return val
end

function HeroManage:onRefreshItem(tr, index)
    for k, v in pairs(self.heroItems) do
        if v.transform == tr then
            v:refreshMe(self.dataList[index], self.bid, self.roomId)
            return
        end
    end

    local item = HeroManageItem:New(tr, handler(self, self.onItemClick))
    item:refreshMe(self.dataList[index], self.bid, self.roomId)
    table.insert(self.heroItems, item)
end

function HeroManage:onItemClick(item)
    local hid = item.hid
    local index = table.indexOf(self.inDutyList, hid)
    if index == nil then
        if #self.inDutyList >= self.numMax then
            PopBox:ShowPopID(20228)
            return false
        else
            local hero = item.hero
            local _, rid = hero:getBaseDuty()
            if rid ~= nil and rid ~= self.roomId then
                PopBox:ShowPopID(20230)
                return
            end

            table.insert(self.inDutyList, hid)
            self.numTex2.text = #self.inDutyList .. "/" .. self.numMax
            return true
        end
    else
        table.remove(self.inDutyList, index)
        self.numTex2.text = #self.inDutyList .. "/" .. self.numMax
        return false
    end
end

function HeroManage:Show(b)
    self.gameObject:SetActive(b)
    if b then
        self:openPage(1)
    else
        if self.onClose ~= nil then
            self.onClose()
        end
    end
end

function HeroManage:ShowPullDown()
    if self.list.gameObject.activeSelf then
        self.list.gameObject:SetActive(false)
    else
        self.list.gameObject:SetActive(true)
    end
end

--点击设置
function HeroManage:onSetBtnClick()
    GBIns:putHeroToBuild(
        self.inDutyList,
        self.bid,
        self.roomId,
        function()
            self:openPage(1)
            self.onConfirm()
        end,
        function()
        end
    )
end

return HeroManage

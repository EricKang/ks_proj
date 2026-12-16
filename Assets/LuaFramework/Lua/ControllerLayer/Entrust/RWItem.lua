local RWItem = {
    canUpdate = true
}

RWItem.__index = RWItem

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"

local SimpleItem = import("..Bag.SimpleItem")

local OfflineQuestDic = require "Config.OfflineQuestConfig"
local UnitDic = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"
local MercenaryConfig = import("Config.MercenaryConfig")

function RWItem:Init()
    self.Time = Util.FindChild(self.transform, "Time"):GetComponent("Text")
    self.Lv = Util.FindChild(self.transform, "Lv"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform, "Name"):GetComponent("Text")
    self.Cover = Util.FindChild(self.transform, "Cover")
    self.Rarity = Util.FindChild(self.transform, "Rarity"):GetComponent("Image")
    self.Chose = Util.FindChild(self.transform, "Chose"):GetComponent("Text")

    --泰文适配
    if getCurrentLan() == "Thai" then
        self.rect_Name = Util.FindChild(self.transform, "Name"):GetComponent("RectTransform")
        self.rect_Name.sizeDelta = Vector2(self.rect_Name.sizeDelta.x,45)
    end

    self.TJ = Util.FindChild(self.transform, "TJ"):GetComponent("Text")

    self.leftRwTime = 0
    self.leftRwTimeMax = 0

    self.Gift1Tr = Util.FindChild(self.transform, "Gift1")
    self.Gift2Tr = Util.FindChild(self.transform, "Gift2")
    self.CostTr = Util.FindChild(self.transform, "Cost")
    self.SkipCostTr = Util.FindChild(self.transform, "SkipCost")

    self.Teams = {}
    self.Tr_Team = Util.FindChild(self.transform, "TeamImgs")
    for i = 0, self.Tr_Team.childCount - 1 do
        local Icon = self.Tr_Team:GetChild(i):GetComponent("Image")
        table.insert(self.Teams, Icon)
    end

    self.GoBtn = Util.FindChild(self.transform, "GoBtn").gameObject
    self.GoBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.onGo(self)
        end
    )

    self.GetBtn = Util.FindChild(self.transform, "GetBtn").gameObject
    self.GetBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.onGet(self)
        end
    )
    self.False = Util.FindChild(self.transform, "false").gameObject
     --失败
    self.True = Util.FindChild(self.transform, "true").gameObject
     --成功

    self.SkipBtn = Util.FindChild(self.transform, "SkipBtn").gameObject
    self.SkipBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.onSkip(self)
        end
    )

    local update = self.gameObject:GetComponent(typeof(LuaFramework.LuaDelegateBehavior))
    if update ~= nil then
        destroy(update)
    end
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.GoBtn_t = self.GoBtn.transform:Find("t")
            self.GoBtn_t.transform.localPosition = Vector3(-7,3.8,0)
            self.GetBtn_t = self.GetBtn.transform:Find("tt")
            self.GetBtn_t.transform.localPosition = Vector3(49,3,0)
         
        end
    end
end

function RWItem:SetItem(Transform, _RW, onGo, onSkip, onGet)
    local self = {}
    setmetatable(self, RWItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onGo = onGo
    self.onSkip = onSkip
    self.onGet = onGet
    self.finishPriceNumNow = 0

    self:Init()

    self:refreshMe(_RW)
    return self
end

function RWItem:refreshMe(_RW)
    self.RW = _RW

    local ItemDic = ItemDic.instance()
    local OfflineQuestDic = OfflineQuestDic.instance()

    self.RWJO = OfflineQuestDic:getItemCfgWithId(self.RW.qid)
    self.Name.text = self.RWJO.name
    self.Lv.text = self.RWJO.level

    --self.Rarity.sprite = DD.Atlas:get_Item("RW_" .. self.RWJO.rarity);
    if self.RWJO.rarity == 1 then
        self.Rarity.color = Color(192 / 255, 233 / 255, 0 / 255)
    end
    if self.RWJO.rarity == 2 then
        self.Rarity.color = Color(0 / 255, 147 / 255, 204 / 255)
    end
    if self.RWJO.rarity == 3 then
        self.Rarity.color = Color(182 / 255, 78 / 255, 166 / 255)
    end

    self.Gift1 =
        SimpleItem:SetItem(
        self.Gift1Tr,
        self.RWJO.Reward1[2],
        self.RWJO.Reward1[1],
        function()
        end,
        function()
        end
    )
    self.Gift2 =
        SimpleItem:SetItem(
        self.Gift2Tr,
        self.RWJO.Reward2[2],
        self.RWJO.Reward2[1],
        function()
        end,
        function()
        end
    )

    local Cost1 =
        SimpleItem:SetItem(
        self.CostTr,
        self.RWJO.Cost1[2],
        self.RWJO.Cost1[1],
        function()
        end,
        function()
        end
    )
    local Cost2 =
        SimpleItem:SetItem(
        self.SkipCostTr,
        self.RWJO.Cost2[2],
        self.RWJO.Cost2[1],
        function()
        end,
        function()
        end
    )

    for i, v in ipairs(self.Teams) do
        if self.RWJO.Recmds[i] ~= 0 then
            local id = self.RWJO.Recmds[i]
            local spID = nil
            if self.RW["hero" .. i] ~= 0 then
                id = self.RW["hero" .. i]
            end
            if id < 10000 then
                if self.RWJO.recmd_type == 3 then
                    v.sprite = DD.SkillAtlas["attr_" .. id]
                elseif self.RWJO.recmd_type == 1 then
                    spID = "b" .. id
                    if DD.Atlas:ContainsKey(spID) then
                        v.sprite = DD.Atlas:get_Item(spID)
                    end
                end
            else
                if id > 20000 then
                    spID = "min_" .. id
                else
                    spID = "s_" .. id
                end
                if DD.HeroAtlas:ContainsKey(spID) then
                    v.sprite = DD.HeroAtlas:get_Item(spID)
                end
            end
        end
    end

    --时间到了自动完成
    self.AutoTimeDone = false

    self:SetDone(_RW.RWIndex)
end

function RWItem:SetChose()
    self.ChoseNum = 0
    local JobNumChose = 0
    local SelectLvNum = 0
    local Recmd = {}
    for i, v in ipairs(self.RWJO.Recmds) do
        table.insert(Recmd, v)
    end

    self.SelectYBHeroList = {}
    local mercTab = {}
    for i = 1, 3 do
        if self.RW["hero" .. i] ~= 0 then
            table.insert(self.SelectYBHeroList, self.RW["hero" .. i])
        end
    end

    -- local bufVal = 0
    -- local bufRole = 0
    -- if self.RW.buff ~= nil and self.RW.buff > 0 then
    --     for i,v in ipairs(self.SelectYBHeroList) do
    --         if v > 30000 then
    --             local HJO = MercenaryConfig.instance():getItemCfgWithId(v)
    --             if HJO and HJO.Levelup and HJO.Levelup[1] ~= nil and HJO.Levelup[1].spfun_type == self.RW.buff then
    --                 bufRole = v
    --                 local mercenary = GBIns:getMercenaryByMid(v)
    --                 for i2, v2 in ipairs(HJO.Levelup) do
    --                     if v2.level == mercenary.lv then
    --                         bufVal = v2.spfun_value
    --                     end
    --                 end
    --             end
    --         end
    --     end
    -- end

    local delLv = 0
    local add = 1
    self.ChoseNum = 0
    if self.RW.buff ~= nil and self.RW.buff > 0 and self.RW.buff <= #self.SelectYBHeroList then
        local hid = self.SelectYBHeroList[self.RW.buff]
        local HJO = MercenaryConfig.instance():getItemCfgWithId(hid)
        local buffId = 0
        local buffVal = 0
        for itemk, itemv in ipairs(GBIns.hires) do
            if itemv.mid == hid then
                for i3, v3 in ipairs(HJO.Levelup) do
                    if v3.level == itemv.lv then
                        buffId = v3.spfun_type
                        buffVal = v3.spfun_value
                        break
                    end
                end
                break
            end
        end

        if buffId == 3 then
            add = 1 + buffVal * 0.01
        elseif buffId == 4 then
            delLv = buffVal
        elseif buffId > 4 then
            local Job = buffId - 4 + 200
            for k, v in pairs(self.SelectYBHeroList) do
                if v ~= hid then
                    local hJob = 0
                    if v > 30000 then
                        local HJO2 = MercenaryConfig.instance():getItemCfgWithId(v)
                        hJob = HJO2.class
                    else
                        local HJO2 = UnitDic.instance():getCfgWithId(v)
                        hJob = HJO2.job
                    end
                    if Job == hJob then
                        self.ChoseNum = self.ChoseNum + buffVal
                        break
                    end
                end
            end
        end
    end

    self.Gift1:RefeshItem(math.floor(self.RWJO.Reward1[2] * add), self.RWJO.Reward1[1])
    self.Gift2:RefeshItem(math.floor(self.RWJO.Reward2[2] * add), self.RWJO.Reward2[1])

    local reqLv = self.RWJO.level - delLv

    for i, v in pairs(self.SelectYBHeroList) do
        for i2, v2 in pairs(Recmd) do
            local HJO = nil
            local UnitDic = UnitDic.instance()
            if v < 30000 then
                HJO = UnitDic:getCfgWithId(v)
                if v2 == HJO.job or v2 == HJO.sid or v2 == HJO.element then
                    JobNumChose = JobNumChose + 1
                    table.remove(Recmd, i2)
                end
            else
                HJO = MercenaryConfig.instance():getItemCfgWithId(v)
                if v2 == HJO.class or v2 == HJO.id or v2 == HJO.element then
                    JobNumChose = JobNumChose + 1
                    table.remove(Recmd, i2)
                end
            end
        end

        if v > 30000 then
            local HJO = MercenaryConfig.instance():getItemCfgWithId(v)
            local mercenary = GBIns:getMercenaryByMid(v)
            local addLv = mercenary.lv
            if mercenary.lv > reqLv then
                addLv = reqLv
            end
            SelectLvNum = SelectLvNum + addLv
        else
            for i, hero in ipairs(GBIns:getHeroList()) do
                if hero.hid == v then
                    local addLv = hero.lv
                    if hero.lv > reqLv then
                        addLv = reqLv
                    end
                    SelectLvNum = SelectLvNum + addLv
                end
            end
        end
    end

    self.ChoseNum = self.ChoseNum + self.RWJO.Chance[1]
    self.ChoseNum = self.ChoseNum + self.RWJO.Chance[2] * (JobNumChose / 3)
    self.ChoseNum = self.ChoseNum + self.RWJO.Chance[3] * (SelectLvNum / (reqLv * 3))

    if self.ChoseNum > 100 then
        self.ChoseNum = 100
    end

    self.Chose.text = string.format("%.1f", self.ChoseNum .. "") .. "%"
    self.Cover.localScale = Vector3((self.ChoseNum / 100), 1, 1)
end

function RWItem:SetDone(index)
    self.GoBtn:SetActive(false)
    self.GetBtn:SetActive(false)
    self.SkipBtn:SetActive(false)

    self.NowIndex = index

    if index == 1 then
        self.GoBtn:SetActive(true)

        self.Time.text = GetUITransTex(10315) .. "：" .. timestampToDate(self.RW.duration * 60)

        self.TJ.text = GetUITransTex(10316)
    elseif index == 2 then
        self.SkipBtn:SetActive(true)
        self:SetChose()

        self:SetLeftTime()
    elseif index == 3 then
        self.GetBtn:SetActive(true)
        self:SetChose()

        if self.RW.state == 1 then
            self.True:SetActive(false)
            self.False:SetActive(true)
        else
            self.True:SetActive(true)
            self.False:SetActive(false)
        end

        self.TJ.text = GetUITransTex(10324)

        self.Time.text = GetUITransTex(10327)
    end
end

function RWItem:onUpdate()
    self:RefeshLeftTime()
end

--设置剩余时间
function RWItem:SetLeftTime()
    self.leftRwTimeMax = self.RW.duration * 60
    self.TJ.text = GetUITransTex(10324)
end

--刷新剩余时间
function RWItem:RefeshLeftTime()
    if self.NowIndex == 2 and self.canUpdate == true then
        local serverdt = tonumber(tostring(GBIns:GetServerTime()))

        self.leftRwTime = self.RW.duration * 60 - (serverdt - self.RW.start_time)

        self.Time.text = GetUITransTex(10325) .. "：" .. timestampToDate(self.leftRwTime)
        local Cost2 =
            SimpleItem:SetItem(
            self.SkipCostTr,
            self.finishPriceNumNow,
            self.RWJO.Cost2[1],
            function()
            end,
            function()
            end
        )

        local cost = math.ceil(self.leftRwTime / self.leftRwTimeMax * self.RWJO.Cost2[2])
        if cost < 0 then
            cost = 0
        end
        self.finishPriceNumNow = cost

        if self.leftRwTime < 0 then
            self.NowIndex = -1

            self.leftRwTime = 0
            self.AutoTimeDone = true
            self.onSkip(self)
        end
    end
end

return RWItem

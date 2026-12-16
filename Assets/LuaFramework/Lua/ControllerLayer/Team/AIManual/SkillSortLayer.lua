local SkillSortLayer = {}

SkillSortLayer.__index = SkillSortLayer

local LuaResManager = require("Utils.LuaResManager")
local SkillItem = import(".SkillItem")
local Pool = import("Utils.Pool")
local UnitConfig = import("Config.UnitConfig")
local SkillConfig = import("Config.SkillConfig")
local SkillSlotItem = import(".SkillSlotItem")

function SkillSortLayer:New(tr, onConfirm)
    local self = {}
    setmetatable(self, SkillSortLayer)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
    self.transform.localPosition = Vector3.zero
    self.transform.localScale = Vector3.one

    self.onConfirm = onConfirm

    -- self.transform:Find("btnClose"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))
    local cover = self.transform:Find("cover"):GetComponent("JButton")
    cover:SetOnClickLuaCallback(handler(self, self.onCloseClick))
    local cancelBtn = self.transform:Find("cancelBtn"):GetComponent("JButton")
    cancelBtn:SetOnClickLuaCallback(handler(self, self.onCloseClick))

    local confirmBtn = self.transform:Find("confirmBtn"):GetComponent("JButton")
    confirmBtn:SetOnClickLuaCallback(handler(self, self.onConfirmClick))

    self.selectedScroll = self.transform:Find("selectedList/scroll"):GetComponent("ScrollRect")
    self.optionScroll = self.transform:Find("optionList/scroll"):GetComponent("ScrollRect")

    self.sortedRoot = self.selectedScroll.content
    self.unchooseRoot = self.optionScroll.content

    self.itemGo = self.transform:Find("skillItem").gameObject
    self.itemGo:SetActive(false)
    local suItem = SkillItem:New(self.itemGo.transform, self.itemGo.transform.parent, handler(self, self.onSkillItemClick))
    self.itemPool = Pool:New(suItem, 10, 4)

    self.slotItems = {}
    for i = 1, 6 do
        local pp = SkillSlotItem:New(self.transform:Find("selectedList/scroll/Viewport/skillList/seatItem" .. i), handler(self, self.onSlotClick), i)
        table.insert(self.slotItems, pp)
    end

    self.gameObject:SetActive(false)

    return self
end

--data ： 这个角色完整的AI数据
function SkillSortLayer:Show(b, data, isCom, teamIndex, testTeam)
    if b and data then
        DD:AddBackBtn(handler(self, self.onCloseClick))
        self.data = CloneTable(data)
        self.hid = self.data.hid
        self.teamIndex = teamIndex
        self.testTeam = testTeam
        self.isCom = isCom
        self:resetMe()
        self:chooseSlot(self.slotItems[1])
        enableUICameraBlur(true)
        self.gameObject:SetActive(true)
    else
        DD:DelOneBackBtn()
        self.data = nil
        self.isCom = nil
        self.testTeam = nil
        self.gameObject:SetActive(false)
        enableUICameraBlur(false)
    end
end

--[[
    self.sortedSkill = {} --已排序技能
    self.unchooseSkill = {} --未选择技能
    self.totalSkill = {}  --全部技能
    技能都只放id
]]
function SkillSortLayer:resetMe()
    self.selectedScroll.enabled = self.isCom == true
    self.sortedSkill = {}
    self.unchooseSkill = {}
    self.totalSkill = {}
    local maxSelect = 4
    if self.isCom then
        self.sortedSkill = CloneTable(self.data.common_skill)
        if self.testTeam then
            self.totalSkill = self.testTeam.skill
        else
            self.totalSkill = CloneTable(GBIns:getTeamSkill(self.teamIndex))
        end
        maxSelect = #self.totalSkill
    else
        local t = self.data.skill
        local tempArr = {}
        for k, v in pairs(t) do
            if v.order > 0 then
                table.insert(tempArr, v)
            end
        end

        table.sort(
            tempArr,
            function(a, b)
                local valA = a.order
                -- if a.order == -1 then
                --     valA = valA + 10000
                -- end

                local valB = b.order
                -- if b.order == -1 then
                --     valB = valB + 10000
                -- end
                return valA < valB
            end
        )

        for k, v in pairs(tempArr) do
            table.insert(self.sortedSkill, v.id)
        end
        local hid = self.data.hid
        -- if self.testTeam then
        local heroCfg = UnitConfig.instance():getCfgWithId(hid)
        for k, v in pairs(heroCfg.Skills) do
            table.insert(self.totalSkill, v)
        end
        table.insert(self.totalSkill, heroCfg.ult)
        -- else
        --     local hero = GBIns:getHeroById(hid)
        --     self.totalSkill = hero:getSkillList()
        -- end
        table.insert(self.totalSkill, -1000) --加入普攻
    end

    for k, v in pairs(self.totalSkill) do
        if table.indexOf(self.sortedSkill, v) == nil then
            table.insert(self.unchooseSkill, v)
        end
    end

    for k, v in pairs(self.sortedSkill) do
        self.slotItems[k]:setSkill({hid = self.hid, skillId = v})
    end

    for i = #self.sortedSkill + 1, 6 do
        self.slotItems[i]:setSkill(nil)
    end

    for i = 1, maxSelect do
        self.slotItems[i].gameObject:SetActive(true)
    end

    for i = maxSelect + 1, 6 do
        self.slotItems[i].gameObject:SetActive(false)
    end

    self:refreshUnchooseSkills()
end

function SkillSortLayer:onSlotClick(item)
    self:chooseSlot(item)
    if item.data ~= nil then
        local skillId = item.skillId
        item:setSkill(nil)
        self:unloadSkill(skillId)
        self:refreshUnchooseSkills()
    end
end

function SkillSortLayer:chooseSlot(item)
    self.selectSlot = item
    for k, v in pairs(self.slotItems) do
        v:makeSelect(false)
    end
    item:makeSelect(true)
end

function SkillSortLayer:unloadSkill(skillId)
    local index = table.indexOf(self.unchooseSkill, skillId)
    if index == nil then
        table.insert(self.unchooseSkill, skillId)
    end
end

function SkillSortLayer:refreshUnchooseSkills()
    self.itemPool:RecycleAll()
    table.sort(self.unchooseSkill)
    for k, v in pairs(self.unchooseSkill) do
        local item = self.itemPool:Get()
        item.transform:SetParent(self.unchooseRoot)
        item:refreshMe({hid = self.hid, skillId = v})
    end
end

function SkillSortLayer:onSkillItemClick(item)
    if self.selectSlot ~= nil then
        if self.selectSlot.data ~= nil then
            local skillId = self.selectSlot.skillId
            self:unloadSkill(skillId)
        end
        self.selectSlot:setSkill(item.data)
    end
    local skillId = item.skillId
    local index = table.indexOf(self.unchooseSkill, skillId)
    if index then
        table.remove(self.unchooseSkill, index)
    end

    self:refreshUnchooseSkills()
end

function SkillSortLayer:onSkillItemDragStart()
end

function SkillSortLayer:onSkillItemDraging()
end

function SkillSortLayer:onSkillItemDragEnd()
end

function SkillSortLayer:onConfirmClick()
    local selected = {}
    for k, v in pairs(self.slotItems) do
        if v.data ~= nil then
            table.insert(selected, v.skillId)
        end
    end

    if self.isCom then
        self.data.common_skill = selected
    else
        self.data.skill = {}
        local num = 1
        for k, v in pairs(selected) do
            local temp = {}
            if v > 0 then
                local scfg = SkillConfig.instance():getConfigWithId(v)
                temp.id = tonumber(scfg.prefab) or v
                temp.order = num
            else
                temp.id = v
                temp.order = num
            end
            num = num + 1
            table.insert(self.data.skill, temp)
        end

        for k, v in pairs(self.unchooseSkill) do
            local temp = {}
            if v > 0 then
                local scfg = SkillConfig.instance():getConfigWithId(v)
                temp.id = tonumber(scfg.prefab) or v
                temp.order = -1
            else
                temp.id = v
                temp.order = -1
            end
            num = num + 1
            table.insert(self.data.skill, temp)
        end
    end

    self.onConfirm(self.data)
    self:onCloseClick()
end

function SkillSortLayer:onCloseClick()
    self:Show(false)
end

function SkillSortLayer:destoryMe()
    self.itemPool:Clear()
    destroy(self.gameObject)
end
return SkillSortLayer

local TeamAIRoleItem = {}

TeamAIRoleItem.__index = TeamAIRoleItem

local SkillItem = import(".SkillItem")
local Pool = import("Utils.Pool")
local UnitConfig = import("Config.UnitConfig")
local SkillConfig = import("Config.SkillConfig")
local SkillSlotItem = import(".SkillSlotItem")
local LuaResManager = require("Utils.LuaResManager")

function TeamAIRoleItem:New(tr, data, seat)
    local self = {}
    setmetatable(self, TeamAIRoleItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.data = {}
    self.roleView = nil
    self.roleOrgPos = Vector3(0, 35, 0)
    self.hid = 0
    self.seat = seat --角色行动顺序

    self.roleRootTr = self.transform:Find("roleRoot")
    self.viewBtn = self.roleRootTr:GetComponent("JButton")

    self.bgImg = self.transform:Find("bg"):GetComponent("Image")
    self.posImg = self.transform:Find("pos"):GetComponent("Image")
    self.roleRootImg = self.roleRootTr:GetComponent("Image")

    self.greyMat = self.bgImg.material

    local skillItemGo = self.transform:Find("skillItem").gameObject
    skillItemGo:SetActive(false)
    -- local skillI = SkillItem:New(skillItemGo.transform, self.transform)
    -- self.itemPool = Pool:New(skillI, 10, 3)

    self.btn1 = self.transform:Find("skillNode1/skillList"):GetComponent("JButton")
    -- self.root1 = self.btn1.transform
    self.slots = {}
    for i = 1, 4 do
        local pp = SkillSlotItem:New(self.btn1.transform:Find("seatItem" .. i), NOP, i)
        table.insert(self.slots, pp)
    end

    self.btn2 = self.transform:Find("skillNode2/skillList"):GetComponent("JButton")
    self.root2 = self.btn2.transform
    self.commonSlot = {}
    for i = 1, 3 do
        local pp = SkillSlotItem:New(self.btn2.transform:Find("seatItem" .. i), NOP, i)
        table.insert(self.commonSlot, pp)
    end

    self.frontFrame1 = self.transform:Find("skillNode1/frontFrame").gameObject
    self.postFrame1 = self.transform:Find("skillNode1/postFrame").gameObject
    self.frontBtn1 = self.transform:Find("skillNode1/priorityBtn/front").gameObject
    self.postBtn1 = self.transform:Find("skillNode1/priorityBtn/post").gameObject
    self.frontFrame2 = self.transform:Find("skillNode2/frontFrame").gameObject
    self.postFrame2 = self.transform:Find("skillNode2/postFrame").gameObject
    self.frontBtn2 = self.transform:Find("skillNode2/priorityBtn/front").gameObject
    self.postBtn2 = self.transform:Find("skillNode2/priorityBtn/post").gameObject

    self.transform:Find("skillNode1/priorityBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:changePriority(2)
        end
    )
    self.transform:Find("skillNode2/priorityBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:changePriority(1)
        end
    )

    self:initMe(data)
    return self
end

function TeamAIRoleItem:changePriority(priority)
    if self.data then
        self.data.common_release_type = priority
        self:refreshPriorityUI()
    end
end

function TeamAIRoleItem:refreshPriorityUI()
    self.frontFrame1:SetActive(self.data.common_release_type ~= 1)
    self.postFrame1:SetActive(self.data.common_release_type == 1)
    self.frontBtn1:SetActive(self.data.common_release_type ~= 1)
    self.postBtn1:SetActive(self.data.common_release_type == 1)

    self.frontFrame2:SetActive(self.data.common_release_type == 1)
    self.postFrame2:SetActive(self.data.common_release_type ~= 1)
    self.frontBtn2:SetActive(self.data.common_release_type == 1)
    self.postBtn2:SetActive(self.data.common_release_type ~= 1)
end

--[[
    data结构：
    {
        hid = 10001,    --服务器结构无，需客户端手动添加
        order = 1,  -- 角色行动顺序，小的先动 
        common_skill = {}, --该角色优先使用的通用技能
        common_release_type = 1, --1:通用技能优先使用，2：普通技能优先使用
        skill = {   
            {
                id = 20082,     --普通攻击id为-1000
                order = 2001,   --技能顺序，如果该技能不想使用，空置技能为-1， 
            },
            {
                id = 20083,
                order = 2002,
            }
        }
    }
]]
function TeamAIRoleItem:initMe(data)
    self.data = data
    if data ~= nil then
        self.hid = data.hid or 0
        if self.hid > 0 then
            self:loadHero(self.hid)
        end
    end
    self:changeData(data)
end

function TeamAIRoleItem:loadHero(heroId)
    if self.goHero ~= nil then
        destroy(self.goHero)
        self.goHero = nil
        self.roleView = nil
    end

    local fgName = heroId
    if GBIns then
        local hero = GBIns:getHeroById(heroId)
        if hero and hero.skin > 0 then
            fgName = fgName .. "_" .. hero.skin
        end
    end

    LuaResManager:loadHeroRes(
        fgName,
        function(_prefab)
            self.goHero = newObject(_prefab)
            self.goHero.transform:SetParent(self.roleRootTr, false)
            self.goHero.transform:SetAsFirstSibling()
            self.goHero.transform.localPosition = self.roleOrgPos
            self.goHero.transform.localScale = Vector3(75, 75, 1)
            self.goHero.transform.localEulerAngles = Vector3(0, 0, 0)
            self.roleView = self.goHero.transform
        end
    )
    -- local Spine = self.goHero.transform:Find("Spine"):GetComponent("SkeletonAnimation");
    -- Spine:GetComponent("Renderer").sortingOrder = 12 + (4 - self.y);
    -- self.goHero.transform:Find("Shadow"):GetComponent("SpriteRenderer").sortingOrder = 12 + (4 - self.y);
end

--和其他位置更换数据，改变数据中的order为当前seat
function TeamAIRoleItem:changeData(data)
    self.data = data
    if self.data ~= nil then
        self.hid = self.data.hid
        self.data.order = self.seat

        -- self.itemPool:RecycleAll()
        self:refreshRoleSkill()
        self:refreshComSkill()
        self:refreshPriorityUI()
        self.bgImg.material = nil
        self.posImg.material = nil
        self.roleRootImg.material = nil
    else
        self.hid = 0

        self:toEmptyState()
    end
end

function TeamAIRoleItem:toEmptyState()
    for i = 1, 4 do
        self.slots[i]:setSkill(nil)
    end

    for i = 1, 3 do
        self.commonSlot[i]:setSkill(nil)
    end

    self.frontFrame1:SetActive(false)
    self.postFrame1:SetActive(true)
    self.frontBtn1:SetActive(false)
    self.postBtn1:SetActive(true)

    self.frontFrame2:SetActive(false)
    self.postFrame2:SetActive(true)
    self.frontBtn2:SetActive(false)
    self.postBtn2:SetActive(true)

    self.bgImg.material = self.greyMat
    self.posImg.material = self.greyMat
    self.roleRootImg.material = self.greyMat
end

function TeamAIRoleItem:refreshRoleSkill()
    -- 角色改天赋时技能ai是否继承的问题
    -- local hero = GBIns:getHeroById(self.hid)
    -- local skillList = hero:getSkillList()
    -- table.insert(skillList, -1000) --加入普攻
    local sortData = CloneTable(self.data.skill)
    local tempArr = {}

    for k, v in pairs(sortData) do
        if v.order > 0 then --只显示非空置技能
            table.insert(tempArr, v)
        end
    end

    table.sort(
        tempArr,
        function(a, b)
            local valA = a.order
            local valB = b.order
            return valA < valB
        end
    )

    for k, v in pairs(tempArr) do
        self.slots[k]:setSkill({isAttack = v.id == -1000, skillId = v.id, hid = self.hid})
    end

    for i = #tempArr + 1, 4 do
        self.slots[i]:setSkill(nil)
    end
end

function TeamAIRoleItem:refreshComSkill()
    local sortData = CloneTable(self.data.common_skill)
    -- for k, v in pairs(sortData) do
    --     local si = self.itemPool:Get()
    --     si.transform:SetParent(self.root2)
    --     si:refreshMe({isAttack = false, skillId = v, hid = self.hid, isEmpty = false})
    -- end
    local max = 3
    if #sortData < 3 then
        max = #sortData
    end
    for i = 1, max do
        self.commonSlot[i]:setSkill({isAttack = false, skillId = sortData[i], hid = self.hid})
    end
    for i = max + 1, 3 do
        self.commonSlot[i]:setSkill(nil)
    end
end

function TeamAIRoleItem:refreshView(view)
    self.roleView = view
    if self.roleView ~= nil then
        self.roleView:SetParent(self.roleRootTr)
        self.roleView.localPosition = self.roleOrgPos
        self.roleView.localScale = Vector3(80, 80, 1)
    end
end

function TeamAIRoleItem:setBtnFunc(onDragStart, onDraging, onDragEnd, openSortLayer)
    local jb = self.viewBtn
    jb:SetOnDragStartLuaCallback(
        function()
            if onDragStart ~= nil then
                onDragStart(self)
            end
        end
    )
    jb:SetOnDragingLuaCallback(
        function()
            if onDraging ~= nil then
                onDraging(self)
            end
        end
    )
    jb:SetOnDragEndLuaCallback(
        function()
            if onDragEnd ~= nil then
                onDragEnd(self)
            end
        end
    )

    self.btn1:SetOnClickLuaCallback(
        function()
            openSortLayer(self, false)
        end
    )

    self.btn2:SetOnClickLuaCallback(
        function()
            openSortLayer(self, true)
        end
    )
end

return TeamAIRoleItem

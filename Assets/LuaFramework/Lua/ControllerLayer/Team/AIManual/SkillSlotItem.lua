local SkillSlotItem = {}

SkillSlotItem.__index = SkillSlotItem
local SkillItem = import(".SkillItem")

function SkillSlotItem:New(tr, onClick, slotNum)
    local self = {}
    setmetatable(self, SkillSlotItem)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.onClick = onClick

    self.skillItem = SkillItem:New(self.transform:Find("skillItem"), self.transform.parent, NOP)
    self.skillNode = self.skillItem.gameObject

    self.seatNode = self.transform:Find("seatNode").gameObject
    local numTxt = self.seatNode.transform:Find("num"):GetComponent("Text")
    numTxt.text = slotNum

    if self.transform:Find("selectGo") then
        self.selectGo = self.transform:Find("selectGo").gameObject
        self:makeSelect(false)
    end

    if self.transform:GetComponent("JButton") then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function()
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end)
    end

    return self
end

function SkillSlotItem:makeSelect(b)
    if self.selectGo then
        self.selectGo:SetActive(b)
    end
end

function SkillSlotItem:setSkill(data)
    self.data = data
    self.seatNode:SetActive(data == nil)
    self.skillNode:SetActive(data ~= nil)
    if data ~= nil then
        self.skillItem:refreshMe(data)
        self.skillId = data.skillId
        self.hid = data.hid
    else
        self.skillId = nil
        self.hid = nil
    end
end


return SkillSlotItem

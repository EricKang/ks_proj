local UltSkillItem = {}

UltSkillItem.__index = UltSkillItem

local SkillConfig = require("Config.SkillConfig")

function UltSkillItem:New(transform, idx, onUnlockClick)
    local self = {}
    setmetatable(self, UltSkillItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.idx = idx

    self.lock = self.transform:Find("lock").gameObject
    self.unlock = self.transform:Find("unlock").gameObject

    self.icon1 = self.lock.transform:Find("icon"):GetComponent("Image")
    self.icon2 = self.unlock.transform:Find("icon"):GetComponent("Image")
    self.name1 = self.lock.transform:Find("name"):GetComponent("Text")
    self.name2 = self.unlock.transform:Find("name"):GetComponent("Text")

    self.unlockFunc = onUnlockClick
    self.onLongPress = function()
        if self.skillId then
            SkillInfoBox:Show(self.hInfo.hid, self.skillId)
        end
    end

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if table.indexOf(self.hInfo.ult_skills, tostring(self.sjo.unlock_id)) ~= nil then
                self.onLongPress()
            else
                self.unlockFunc(self)
            end
        end
    )

    self.transform:GetComponent("JButton"):SetOnLongPressDownLuaCallback(self.onLongPress)
    return self
end

function UltSkillItem:refreshMe(hInfo, sjo)
    self.hInfo = hInfo
    self.sjo = sjo
    self.skillId = sjo.skill1
    local sjo = SkillConfig.instance():getConfigWithId(self.skillId)

    self.name1.text = sjo.name
    self.name2.text = sjo.name

    self.icon1.sprite = DD.SkillAtlas[sjo.icon]
    self.icon2.sprite = DD.SkillAtlas[sjo.icon]

    local unlock = false
    for k, v in pairs(self.hInfo.ult_skills) do
        if tonumber(v) == tonumber(self.sjo.unlock_id) then
            unlock = true
            break
        end
    end

    if unlock then
        self.lock:SetActive(false)
        self.unlock:SetActive(true)
    else
        self.lock:SetActive(true)
        self.unlock:SetActive(false)
    end
end

return UltSkillItem

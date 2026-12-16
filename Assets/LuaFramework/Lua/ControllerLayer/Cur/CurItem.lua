local CurItem = {}

CurItem.__index = CurItem

local User = require "Entity.User"
local ItemDic = require "Config.ItemDic"
local UnitJoConfig = require "Config.UnitConfig"

local ItemPress = import("ControllerLayer.Common.ItemPress")

function CurItem:New(transform, _ItemID, onclick)
    local self = {}
    setmetatable(self, CurItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onclick = onclick

    self:Init()

    self:SetItem(_ItemID)
    self:MakeSelected(false)

    self.gameObject:SetActive(true)

    return self
end

function CurItem:Init()
    self.Num1 = self.transform:Find("select/num"):GetComponent("Text")
    self.Num2 = self.transform:Find("notselect/num"):GetComponent("Text")
    self.Icon = self.transform:Find("icon"):GetComponent("Image")

    self.select = self.transform:Find("select").gameObject
    self.notselect = self.transform:Find("notselect").gameObject

    self.JB = self.gameObject:GetComponent("JButton")
    self.JB:SetOnClickLuaCallback(
        function(_jb)
            if self.onclick then
                self.onclick(self)
            end
        end
    )

    local btnIcon = self.Icon.transform:GetComponent("JButton")
    btnIcon:SetOnClickLuaCallback(
        function()
            InfoBox:ShowContentBig(self.ItemID)
        end
    )


    self.ShowGet = true
end

function CurItem:SetItem(_ItemID)
    self.ItemID = _ItemID
    self.ItemJO = ItemDic.instance():getItemCfgWithId(_ItemID)
    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
end

function CurItem:RefeshNum(Count)
    self.Num1.text = Count
    self.Num2.text = Count
end

function CurItem:MakeSelected(_bool)
    self.select:SetActive(_bool)
    self.notselect:SetActive(not (_bool))
end

function CurItem:showAddBtn(b)
    local add1 = self.select.transform:Find("add").gameObject
    add1:SetActive(b)
    local add2 = self.notselect.transform:Find("add").gameObject
    add2:SetActive(b)
    self.JB.enabled = b

end

function CurItem:SetNull()
    self.select:SetActive(false)
    self.notselect:SetActive(false)
    self.Icon.gameObject:SetActive(false)
    self.JB.enabled = false
end

return CurItem

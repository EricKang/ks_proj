local GuidePreviewItem = {}

GuidePreviewItem.__index = GuidePreviewItem

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"

local SkillDic = require("Config.SkillConfig")

function GuidePreviewItem:Init()
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.IsOpen = false
    self.go_select = self.transform:Find("content/select")
    self.go_select.gameObject:SetActive(false)
    self.go_null = self.transform:Find("null")
    self.go_null.gameObject:SetActive(false)

    self.go_content = self.transform:Find("content")
    self.go_content.gameObject:SetActive(false)
    self.white = self.transform:Find("content/white")
    self.white.gameObject:SetActive(false)

    self.icon = self.transform:Find("content/img"):GetComponent("Image")

    self.greyMat = self.icon.material

    if self.transform:GetComponent("JButton") then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                if self.onClick then
                    self.onClick(self.heroId or 0)
                end
            end
        )
    end

    self.IsInit = true
end

function GuidePreviewItem:SetItem(Transform, onClick)
    local self = {}
    setmetatable(self, GuidePreviewItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick

    self:Init()

    return self
end

function GuidePreviewItem:SetIcon(_type, _ID)
    self.heroId = _ID
    local spID = ""
    if _type == 1 then
        spID = "s_" .. _ID
        self:setGrey(GBIns:getHeroWithHeroId(_ID) == nil)
    elseif _type == 2 then
        spID = _ID .. "_min"
        self:setGrey(GBIns:isDressUnlock(_ID) == false)
    elseif _type == 3 then
        spID = "min_" .. _ID
    end

    
    self.icon.sprite = DD.HeroAtlas[spID]

    self.go_content.gameObject:SetActive(true)
    self.gameObject:SetActive(true)
    self.go_null.gameObject:SetActive(false)
end

function GuidePreviewItem:setGrey(isGrey)
    if isGrey then
        self.icon.material = self.greyMat
    else
        self.icon.material = nil
    end
end

function GuidePreviewItem:OnGuidePreviewItemClick()
    if self.heroId then
        self.onClick(self)
    end
end

function GuidePreviewItem:MakeSelect(b)
    self.go_select.gameObject:SetActive(b)
    -- self.go_null.gameObject:SetActive(not (b))
end

function GuidePreviewItem:MakeSelectScale(b)
    self.go_select.gameObject:SetActive(b)
    -- self.go_null.gameObject:SetActive(not (b))
    local scaleNum = 1
    if b then
        scaleNum = 1.15
    end
    self.transform.localScale = Vector3(scaleNum, scaleNum, 1)
end

function GuidePreviewItem:SetNull()
    self.heroId = nil
    self.go_content.gameObject:SetActive(false)
    self.white.gameObject:SetActive(false)
    self.go_select.gameObject:SetActive(false)
    self.go_null.gameObject:SetActive(true)
end

return GuidePreviewItem

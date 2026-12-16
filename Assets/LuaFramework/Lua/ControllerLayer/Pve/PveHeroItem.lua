local PveHeroItem = {
    isInited = false
}

PveHeroItem.__index = PveHeroItem

local User = require "Entity.User"

local ItemDic = require "Config.ItemDic"

local SimpleItem = import("..Bag.SimpleItem")

function PveHeroItem:New(Transform)
    local self = {}
    setmetatable(self, PveHeroItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self:Init()

    return self
end

function PveHeroItem:Init()
    if self.isInited then
        return
    end
    self.isInited = true
    self.head = self.transform:Find("img"):GetComponent("Image")
    self.lv = self.transform:Find("t"):GetComponent("Text")
    self.go_lvBg = self.transform:Find("bg").gameObject
    self.job = self.transform:Find("job"):GetComponent("Image")

    if self.transform:Find("element")~= nil then
        self.element = self.transform:Find("element"):GetComponent("Image")
    end
    local trEmpty = self.transform:Find("bg3")
    if trEmpty then
        self.goEmpty = trEmpty.gameObject
    end

    self.btn = self.transform:GetComponent("JButton")
    self.btn:GetComponent("JButton"):SetOnTouchDownActionLuaCallback(
        function()
            self:ShowDesc(self.btn.gameObject)
        end
    )
    self.btn:GetComponent("JButton"):SeOnTouchUpActionLuaCallback(
        function()
            self:HideDesc()
        end
    )

    self.infobox = nil
end

function PveHeroItem:SetItem(Transform, _HJO, _LV, _SKIN, showDesc)
    local self = {}
    setmetatable(self, PveHeroItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self:Init()

    self:Refesh(_HJO, _LV, _SKIN, showDesc)

    return self
end

function PveHeroItem:SetElement(element)
    if self.element~= nil then
        self.element.sprite = DD.SkillAtlas["attr_" .. element]
    end
end 

function PveHeroItem:Refesh(_HJO, _LV, _SKIN, showDesc)
    if _LV == nil then
        _LV = 0
    end

    self.HJO = _HJO

    if self.HJO == nil then
        self.UnitID = 0

        self.go_lvBg:SetActive(false)
        self.lv.gameObject:SetActive(false)
        self.job.gameObject:SetActive(false)
        self.head.gameObject:SetActive(false)
        if self.element~= nil then
            self.element.gameObject:SetActive(false)
        end
        self.btn.enabled = false
        if self.goEmpty then
            self.goEmpty:SetActive(true)
        end
    else
        self.UnitID = _HJO.id

        self.gameObject:SetActive(true)
        self.go_lvBg:SetActive(true)
        self.lv.gameObject:SetActive(true)
        self.job.gameObject:SetActive(false)
        if self.element~= nil then
            self.element.gameObject:SetActive(true)
        end
        self.head.gameObject:SetActive(true)
        if self.goEmpty then
            self.goEmpty:SetActive(false)
        end

        self.lv.text = "LV-" .. _LV

        if self.HJO.id > 20000 then
            self.btn.enabled = true
            self.txt = "<color=#ff0>" .. self.HJO.name .. ":</color>" .. self.HJO.npc_desc
        else
            if showDesc then
                self.btn.enabled = true
                self.txt = "<color=#ff0>" .. self.HJO.name .. ":</color>" .. self.HJO.short_desc
            else
                self.btn.enabled = false
                self.txt = ""
            end
        end

        self.head.sprite = self:getHeadIcon(_SKIN)

        self.job.sprite = DD.Atlas["b" .. self.HJO.job]
        if self.element~= nil then
            self.element.sprite = DD.SkillAtlas["attr_" .. self.HJO.element]
        end
    end
end

function PveHeroItem:getHeadIcon(_SKIN)
    local skin = ""

    if self.HJO.id <= 20000 then
        --pvprank才填写这个参数
        if type(_SKIN) == "number" then
            if _SKIN > 0 then
                skin = "_" .. _SKIN
            end
        else
            local hero = GBIns:getHeroWithHeroId(self.HJO.sid)
            if hero then
                if hero.skin > 0 then
                    skin = "_" .. hero.skin
                end
            end
        end
    else
        if (_SKIN or 0) > 0 then
            skin = "_" .. _SKIN
        end
        self.btn.enabled = true
    end
    local heroSp = "min_" .. self.HJO.sid .. skin
    return DD.HeroAtlas[heroSp]
end

function PveHeroItem:ShowDesc(go)
    if not string.IsNullOrEmpty(self.txt) then
        InfoBox:ShowContent(self.txt, go.transform.position - Vector3(0, -1.3, 0))
    end
end

function PveHeroItem:HideDesc()
    InfoBox:Hide()
end

function PveHeroItem:setBtnFunc(onDragStart, onDraging, onDragEnd, onLongPressDown, onLongPressUp)
    self.btn.enabled = true
    local jb = self.btn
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
end

function PveHeroItem:enableBtn(b)
    self.btn.enabled = b
end

return PveHeroItem

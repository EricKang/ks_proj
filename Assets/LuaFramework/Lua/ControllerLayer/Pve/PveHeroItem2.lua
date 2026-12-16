local PveHeroItem2 = {
    isInited = false
}

PveHeroItem2.__index = PveHeroItem2

local User = require "Entity.User"

local ItemDic = require "Config.ItemDic"

local SimpleItem = import("..Bag.SimpleItem")

function PveHeroItem2:New(Transform)
    local self = {}
    setmetatable(self, PveHeroItem2)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self:Init()

    return self
end

function PveHeroItem2:Init()
    self.isInited = true
    self.head = self.transform:Find("img"):GetComponent("Image")
    self.lv = self.transform:Find("t"):GetComponent("Text")
    self.go_lvBg = self.transform:Find("bg").gameObject
    self.job = self.transform:Find("job"):GetComponent("Image")
    local trEmpty = self.transform:Find("bg3")
    if trEmpty then
        self.goEmpty = trEmpty.gameObject
    end
    if self.transform:Find("element")~= nil then
        self.element = self.transform:Find("element"):GetComponent("Image")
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

function PveHeroItem2:SetItem(Transform, _HJO, _LV)
    local self = {}
    setmetatable(self, PveHeroItem2)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self:Init()

    self:Refesh(_HJO, _LV)

    return self
end

function PveHeroItem2:Refesh(_HJO, _LV)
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
        self.btn.enabled = false
        if self.goEmpty then
            self.goEmpty:SetActive(true)
        end
        if self.element~= nil then
            self.element.gameObject:SetActive(false)
        end
    else
        self.UnitID = _HJO.id

        self.gameObject:SetActive(true)
        self.go_lvBg:SetActive(true)
        self.lv.gameObject:SetActive(true)
        self.job.gameObject:SetActive(true)
        self.head.gameObject:SetActive(true)
        if self.goEmpty then
            self.goEmpty:SetActive(false)
        end

        self.lv.text = "LV-" .. _LV

        if self.HJO.sid > 20000 then
            self.btn.enabled = true;
            self.txt = "<color=#ff0>" .. self.HJO.name .. ":</color>" .. self.HJO.npc_desc
        end

        local skin = ""

        if self.HJO.sid <= 20000 then
            local hero = GBIns:getHeroWithHeroId(self.HJO.sid)
            if hero then
                if hero.skin > 0 then
                    skin = "_" .. hero.skin
                end
            end
        else
            self.btn.enabled = true
        end
        local heroSp = "s_" .. self.HJO.sid .. skin
        self.head.sprite = DD.HeroAtlas[heroSp]

        self.job.sprite = DD.Atlas["b" .. self.HJO.job]

        
        if self.element~= nil then
            self.element.gameObject:SetActive(true)
            self.element.sprite = DD.SkillAtlas["attr_" .. self.HJO.element]
        end
    end
end

function PveHeroItem2:ShowDesc(go)
    InfoBox:ShowContent(self.txt, go.transform.position - Vector3(0, -1.3, 0))
end

function PveHeroItem2:HideDesc()
    InfoBox:Hide()
end

return PveHeroItem2

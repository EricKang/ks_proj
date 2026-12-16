local HeroManageItem = {}
--人员管理2界面小item，用于显示所有角色以及状态

local UnitConfig = import("Config.UnitConfig")

HeroManageItem.__index = HeroManageItem

function HeroManageItem:New(tr, onclick)
    local self = {}
    setmetatable(self, HeroManageItem)

    self.gameObject = tr.gameObject
    self.transform = tr

    self.onclick = onclick

    self.go_select = tr:Find("select").gameObject

    self.img = tr:Find("img"):GetComponent("Image")

    self.inDutyGo = tr:Find("inDuty").gameObject
    self.dutyTxt = self.inDutyGo.transform:Find("t"):GetComponent("Text")

    self.nameTxt = self.transform:Find("name"):GetComponent("Text")

    self.selfBtn =
        tr:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onclick ~= nil then
                local selected = self.onclick(self)
                self:makeSelect(selected)
            end
        end
    )

    return self
end

function HeroManageItem:refreshMe(hero, bid, roomId)
    self.hero = hero
    self.hid = hero.hid
    self.bid = bid
    self.roomId = roomId

    local hjo = UnitConfig.instance():getCfgWithId(self.hid)

    self.nameTxt.text = hjo.name

    local skin = ""
    if hero.skin > 0 then
        skin = "_" .. hero.skin
    end
    local spID = "s_" .. self.hid .. skin
    self.img.sprite = DD.HeroAtlas[spID]

    local inDuty, _ = hero:getBaseDuty()

    self.inDutyGo:SetActive(inDuty ~= nil)

    local inCurDuty = hero:inBaseDuty(self.bid, self.roomId)

    local bid, rid = hero:getBaseDuty()
    if rid then
        if rid == self.roomId then
            if self.bid == 101 then
                self.dutyTxt.text = GetUITransTex(11166)
            elseif self.bid == 104 then
                self.dutyTxt.text = GetUITransTex(11161)
            elseif self.bid == 105 then
                self.dutyTxt.text = GetUITransTex(11193)
            end
        else
            if bid == 101 then
                self.dutyTxt.text = GetUITransTex(10745)
            elseif bid == 104 then
                self.dutyTxt.text = GetUITransTex(10280) .. rid % 10
            elseif bid == 105 then
                self.dutyTxt.text = GetUITransTex(10891)
            end
        end
    else
    end

    self:makeSelect(inCurDuty)
end

function HeroManageItem:makeSelect(b)
    self.go_select:SetActive(b)
end

return HeroManageItem

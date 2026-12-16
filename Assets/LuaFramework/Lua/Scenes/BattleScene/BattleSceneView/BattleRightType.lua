local BattleRightType = {}
BattleRightType.__index = BattleRightType

function BattleRightType:New(_go)
    -- body
    local self = {}
    setmetatable(self, BattleRightType)

    self.gameObject = _go
    local tr = _go.transform
    self.transform = _go.transform

    self.isSet = false

    self.set = self.transform:Find("set").gameObject
    self.notset = self.transform:Find("not").gameObject
    self.set:SetActive(true)
    self.notset:SetActive(false)

    self.t1 = self.set.transform:Find("tt"):GetComponent("Text")
    self.t2 = self.notset.transform:Find("tt"):GetComponent("Text")

    if self.notset.transform:Find("img1") then
        self.spd2 = self.notset.transform:Find("img1").gameObject
    end

    if self.notset.transform:Find("img1") then
        self.spd3 = self.notset.transform:Find("img2").gameObject
    end

    return self
end

function BattleRightType:MakeSelect()
    self.isSet = not self.isSet
    if not self.isSet then
        self.set:SetActive(false)
        self.notset:SetActive(true)
    else
        self.set:SetActive(true)
        self.notset:SetActive(false)
    end
end

function BattleRightType:changeSpd(_set, shift)
    self:MakeSelectWithPms(_set)
    local str = ""
    if shift == 1 then
        str = "X1" --GetUITransTex(11031)
    elseif shift == 2 then
        str = "X2" --GetUITransTex(10804)
        self.spd2:SetActive(true)
        self.spd3:SetActive(false)
    elseif shift == 3 then
        str = "X3" --GetUITransTex(11030)
        self.spd2:SetActive(false)
        self.spd3:SetActive(true)
    end
    self.t1.text = str
    self.t2.text = str
end

function BattleRightType:MakeSelectWithPms(_set)
    self.isSet = _set
    if not self.isSet then
        self.set:SetActive(false)
        self.notset:SetActive(true)
    else
        self.set:SetActive(true)
        self.notset:SetActive(false)
    end
end

function BattleRightType:Close()
    self.set:SetActive(true)
    self.notset:SetActive(false)
end

return BattleRightType

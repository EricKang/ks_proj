local CharPowerFetterListItem = {
    IsOpen = false
}

CharPowerFetterListItem.__index = CharPowerFetterListItem
local Relation2Config = import("Config.Relation2Config")

function CharPowerFetterListItem:New(go)
    local self = {}
    setmetatable(self, CharPowerFetterListItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.name = tr:Find("content/name"):GetComponent("Text")
    self.nowNum = tr:Find("content/nums/t2"):GetComponent("Text")
    self.needNum = tr:Find("content/nums/t1"):GetComponent("Text")
    self.costNum = tr:Find("content/num"):GetComponent("Text")
    self.cover = tr:Find("content/cover"):GetComponent("RectTransform")
    self.go_white = tr:Find("content/white").gameObject
    self.go_lock = tr:Find("content/lock").gameObject
    self.bg = tr:Find("content/coverbg"):GetComponent("Image")

    self.go_not = tr:Find("out").gameObject
    self.go_not:SetActive(false)

    self.icon = tr:Find("content/icon"):GetComponent("Image")

    local btn = tr:Find("content"):GetComponent("JButton")
    btn:SetOnClickLuaCallback(handler(self, self.onClick))

    return self
end

function CharPowerFetterListItem:onClick()
    if self.clickDelegate ~= nil then
        self.clickDelegate(self)
    end
end

function CharPowerFetterListItem:makeSelect()
    if not self.IsOpen then
        self.icon.gameObject:SetActive(false)
        self.go_not:SetActive(true)
        self.IsOpen = true
        if self.go_lock.activeSelf then
            self.go_white:SetActive(false)
        end
    else
        self.go_not:SetActive(false)
        self.IsOpen = false
        if self.go_lock.activeSelf then
            self.go_white:SetActive(false)
        end
    end
end

function CharPowerFetterListItem:SetCharPower(RJ)
    local expMax = RJ.RelationItems[4].relation_pt
    local expNow = 0

    local isHave = false
    local r = GBIns:getShiliWithId(RJ.id)
    if r ~= nil then
        isHave = true
    end

    if isHave then
        self.nowNum.text = "" .. r.exp
        expNow = r.exp

        local rjo = Relation2Config.instance():getCfgById(RJ.id)
        for i, v in ipairs(rjo.RelationItems) do
            if (v.id > r.lv and v.UnlockItem ~= nil and #v.UnlockItem > 0) or (i == #rjo.RelationItems and v.id >= r.lv) then
                expMax = v.relation_pt
                break
            end
        end
    else
        self.nowNum.text = "0"
    end
    self.needNum.text = "/" .. expMax .. ""

    local maxW = 431
    local minW = 13
    if expNow > expMax then
        expNow = expMax
    end
    local w = minW + expNow / expMax * (maxW - minW)
    self.cover.sizeDelta = Vector2(w, 122.5)

    self.name.text = RJ.name

    if GBIns:getLv() < RJ.cond then
        self.go_lock:SetActive(true)
        self.bg.sprite = DD.Atlas["fetter_bg4"]
        self.name.color = Color(1, 1, 1, 1)
    else
        self.go_lock:SetActive(false)
        self.bg.sprite = DD.Atlas["fetter_bg3"]
        self.name.color = Color(0, 0, 0, 1)
    end
end

function CharPowerFetterListItem:SetIcon(s)
    self.icon.sprite = DD.Atlas[s]
    self.icon:SetNativeSize()
end

return CharPowerFetterListItem

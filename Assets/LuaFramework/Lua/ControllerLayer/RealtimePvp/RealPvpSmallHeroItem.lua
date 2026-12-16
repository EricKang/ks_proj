local RealPvpSmallHeroItem = {}

RealPvpSmallHeroItem.__index = RealPvpSmallHeroItem

function RealPvpSmallHeroItem:New(tr)
    local self = {}
    setmetatable(self, RealPvpSmallHeroItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.lvTxt = self.transform:Find("lv"):GetComponent("Text")
    self.icon = self.transform:Find("icon"):GetComponent("Image")
    self.nullGo = self.transform:Find("null").gameObject

    return self
end

function RealPvpSmallHeroItem:refreshMe(data)
    if data then
        self.nullGo:SetActive(false)
        self.lvTxt.text = "LV." .. data.lv
        local spID = "s_" .. tostring(data.sid)
        if DD.HeroAtlas:ContainsKey(spID) then
            self.icon.gameObject:SetActive(true)
            self.icon.sprite = DD.HeroAtlas:get_Item(spID)
        else
            self.icon.gameObject:SetActive(false)
            self.icon.sprite = nil
        end
    else
        self.lvTxt.text = ""
        self.icon.gameObject:SetActive(false)
        self.nullGo:SetActive(true)
    end
end

function RealPvpSmallHeroItem:refreshMeByType(data, type)
    if data then
        self.nullGo:SetActive(false)
        if type == 0 then
            self.lvTxt.text = "LV." .. (data.lv or 0)
            local spID = "s_" .. tostring(data.sid)
            if DD.HeroAtlas:ContainsKey(spID) then
                self.icon.gameObject:SetActive(true)
                self.icon.sprite = DD.HeroAtlas:get_Item(spID)
            else
                self.icon.gameObject:SetActive(false)
                self.icon.sprite = nil
            end
        else
            self.lvTxt.text = "LV." .. (data.dlv or 0)
            local spID = tostring(data.dress) .. "_min"
            if DD.HeroAtlas:ContainsKey(spID) then
                self.icon.gameObject:SetActive(true)
                self.icon.sprite = DD.HeroAtlas:get_Item(spID)
            else
                self.icon.gameObject:SetActive(false)
                self.icon.sprite = nil
            end
        end
    else
        self.lvTxt.text = ""
        self.icon.gameObject:SetActive(false)
        self.nullGo:SetActive(true)
    end
end

return RealPvpSmallHeroItem

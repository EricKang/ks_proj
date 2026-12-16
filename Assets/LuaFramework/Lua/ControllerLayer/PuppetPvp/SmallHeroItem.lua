local SmallHeroItem = {}

SmallHeroItem.__index = SmallHeroItem

function SmallHeroItem:New(tr)
    local self = {}
    setmetatable(self, SmallHeroItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.lvTxt = self.transform:Find("lv"):GetComponent("Text")
    self.icon = self.transform:Find("icon"):GetComponent("Image")
    self.nullGo = self.transform:Find("null").gameObject

    return self
end

function SmallHeroItem:refreshMe(data)
    if data then
        self.nullGo:SetActive(false)
        self.lvTxt.text = "LV." .. data.lv
        local spID = "s_" .. tostring(data.sid)

        local skin = 0
        if data.skin ~= 0 and data.skin ~= nil and data.skin ~= "" then
            spID=spID.."_".. data.skin
        end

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

function SmallHeroItem:refreshMeByType(data, type)
    if data then
        self.nullGo:SetActive(false)
        if type == 0 then
            self.lvTxt.text = "LV." .. (data.lv or 0)
            
            local spID = "s_" .. tostring(data.sid)

            local skin = 0
            if data.skin ~= 0 and data.skin ~= nil and data.skin ~= "" then
                spID=spID.."_"..data.skin
            end
    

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

return SmallHeroItem

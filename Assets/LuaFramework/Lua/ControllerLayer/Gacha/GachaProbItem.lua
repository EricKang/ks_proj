local GachaProbItem = {}

GachaProbItem.__index = GachaProbItem

local UnitConfig = import("Config.UnitConfig")
local DressConfig = import("Config.DressConfig")
local ItemDic = import("Config.ItemDic")

function GachaProbItem:New(tr)
    local self = {}
    setmetatable(self, GachaProbItem)

    self.gameObject = tr.gameObject
    self.transform = tr

    self.line1 = tr:Find("line1").gameObject
    self.line2 = tr:Find("line2").gameObject

    self.tName = tr:Find("tname"):GetComponent("Text")
    self.tRarity = tr:Find("trarity"):GetComponent("Text")
    self.tProb = tr:Find("tprob"):GetComponent("Text")

    self.color3 = Color(191/255, 191/255, 191/255, 1)
    self.color4 = Color(21/255, 222/255, 191/255, 1)
    self.color5 = Color(134/255, 82/255, 206/255, 1)
    self.color6 = Color(255/255, 234/255, 0/255, 1)
    self.rarityStr = {"", "", "R", "SR", "UR", "MR"}
    self:Show(false)
    return self
end

function GachaProbItem:New2(tr)
    local self = {}
    setmetatable(self, GachaProbItem)

    self.gameObject = tr.gameObject
    self.transform = tr

    self.line1 = tr:Find("line1").gameObject
    self.line2 = tr:Find("line2").gameObject

    self.tName = tr:Find("tname"):GetComponent("Text")
    
    self.icon1 = tr:Find("coin1/icon"):GetComponent("Image")
    self.num1 = tr:Find("coin1/num"):GetComponent("Text")

    self.icon2 = tr:Find("coin2/icon"):GetComponent("Image")
    self.num2 = tr:Find("coin2/num"):GetComponent("Text")

    local itemJo = ItemDic.instance():getItemCfgWithId(31)
    self.icon1.sprite = DD.SkillAtlas[itemJo.icon]
    self.icon2.sprite = DD.SkillAtlas[itemJo.icon]

    self.color3 = Color(191/255, 191/255, 191/255, 1)
    self.color4 = Color(21/255, 222/255, 191/255, 1)
    self.color5 = Color(134/255, 82/255, 206/255, 1)
    self.color6 = Color(255/255, 234/255, 0/255, 1)
    self.rarityStr = {"", "", "R", "SR", "UR", "MR"}
    self.strTransIds = {10058, 10059, 10492}

    self:Show(false)
    return self
end

function GachaProbItem:Show(b)
    self.gameObject:SetActive(b)
end

function GachaProbItem:refreshItem2(data, lineType)
    if data then
        local showLine1 = (lineType == 1)
        self.line1:SetActive(showLine1)
        self.line2:SetActive(not showLine1)
    
        self.tName.text = self.rarityStr[data.rarity] .. GetUITransTex(self.strTransIds[data.itype])
        self.num1.text = "x " .. data.num1
        self.num2.text = "x " .. data.num2
        
        self.tName.color = self["color"..data.rarity]
        self.num1.color = self["color"..data.rarity]
        self.num2.color = self["color"..data.rarity]
    
        self.gameObject:SetActive(true)
    else
        self.gameObject:SetActive(false)
    end
end

function GachaProbItem:refreshItem(data, lineType)
    local cfg = nil
    if data.type == 6 then
        cfg = UnitConfig.instance():getHeroCfgById(data.id)
    elseif data.type == 7 then
        cfg = DressConfig.instance():getDressById(data.id)
    elseif data.type == 8 then
        cfg = ItemDic.instance():getItemCfgWithId(data.id)
    end

    if cfg then
        if data.type == 8 then
            local innerItem = cfg.Inners[1]
            local itemId = innerItem.id
            local count = innerItem.count
            self.tName.text = cfg.name .. " x" .. count
        else
            self.tName.text = cfg.name
        end
        self.tRarity.text = self.rarityStr[data.rarity]
        self.tProb.text = string.format("%.2f", data.prob * 100) .. "%"
        self.tName.color = self["color"..data.rarity]
        self.tRarity.color = self["color"..data.rarity]
        self.tProb.color = self["color"..data.rarity]
        local showLine1 = (lineType == 1)
        self.line1:SetActive(showLine1)
        self.line2:SetActive(not showLine1)
        self:Show(true)
    else
        self:Show(false)
    end
end

return GachaProbItem

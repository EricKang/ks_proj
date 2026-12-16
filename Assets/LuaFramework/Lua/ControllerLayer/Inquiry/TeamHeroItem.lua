local TeamHeroItem = {}

local UnitConfig = import("Config.UnitConfig")

TeamHeroItem.__index = TeamHeroItem

function TeamHeroItem:New(go)
    local self = {}
    setmetatable(self, TeamHeroItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    -- self.tr_content = self.transform:Find("content")

    -- if self.tr_content:Find("Get") ~= nil then
    --     self.go_get = self.tr_content:Find("Get").gameObject;
    --     self.go_get_ps = self.tr_content:Find("Get/qiandao_eff").gameObject;
    --     self.go_get_ps:SetActive(false)
    -- end

    -- if self.tr_content:Find("makeSelset") ~= nil then
    --     self.go_select = self.tr_content:Find("makeSelset").gameObject;
    --     if self.tr_content:Find("makeSelset/num") ~= nil then
    --         self.selectNum = self.tr_content:Find("makeSelset/num"):GetComponent("Text")
    --         self.selectNum.gameObject:SetActive(self.IsNeedSelectNum)
    --     end
    -- end

    -- if self.tr_content:Find("self") ~= nil then
    --     self.go_self = self.tr_content:Find("self").gameObject
    -- end

    -- self.go_inTeam = self.tr_content:Find("team").gameObject;
    -- self.go_inTeam:SetActive(false)

    self.img = tr:Find("img"):GetComponent("Image")
    self.job = tr:Find("job"):GetComponent("Image")
    self.lv = tr:Find("t"):GetComponent("Text")
    self.Jid = 0

    return self
end

function TeamHeroItem:SetItem(jid)
    self.img.gameObject:SetActive(true)
    self.lv.gameObject:SetActive(true)
    self.job.gameObject:SetActive(true)

    self.Jid = jid
    local hero = GBIns:getHeroWithHeroId(jid)
    self.lv.text = "LV-" .. hero.lv
    local hjo = UnitConfig.instance():getHeroCfgById(jid)
    local spID = "s_" .. tostring(hjo.sid)
    if DD.HeroAtlas:ContainsKey(spID) then
        self.img.sprite = DD.HeroAtlas:get_Item(spID)
    else
        self.img.sprite = nil
    end
    self.job.sprite = DD.Atlas:get_Item("b" .. hjo.job)
end

function TeamHeroItem:Hide()
    self.img.gameObject:SetActive(false)
    self.lv.gameObject:SetActive(false)
    self.job.gameObject:SetActive(false)
end

return TeamHeroItem

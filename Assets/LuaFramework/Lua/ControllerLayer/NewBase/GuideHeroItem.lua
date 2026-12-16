local GuideHeroItem = {}

GuideHeroItem.__index = GuideHeroItem

local UnitConfig = import("Config.UnitConfig")

function GuideHeroItem:New(tr, onClick)
    local self = {}
    setmetatable(self, GuideHeroItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.nullGo = self.transform:Find("dontHave").gameObject
    self.name = self.transform:Find("name"):GetComponent("Text")
    self.per = self.transform:Find("per"):GetComponent("Text")
    self.btn = self.transform:Find("btn").gameObject
    self.btn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onClick(self.chapterId)
        end
    )

    self.lock = self.transform:Find("lock").gameObject
    self.img = self.transform:Find("mask/img"):GetComponent("Image")
    self.progressBar = self.transform:Find("progress/bar"):GetComponent("Image")
    self.progress = self.transform:Find("progress").gameObject
    self.full = self.transform:Find("full").gameObject

    return self
end

function GuideHeroItem:refreshMe(data)
    self.hid = data.id
    self.chapterId = 3000 + self.hid % 100
    local uJo = UnitConfig.instance():getHeroCfgById(self.hid)
    self.name.text = uJo.name
    
    local userHero = GBIns:getHeroWithHeroId(self.hid)

    local count = 0
    if userHero then
        self.nullGo:SetActive(false)
        for i = 1, 4 do
            local stageId = 7000 + self.hid % 100 * 10 + i
            if not GBIns:IsStageDone(stageId) then
                count = count + 1
            end
        end
    else
        self.nullGo:SetActive(true)
    end

    self.lock:SetActive(count == 0)
    self.btn:SetActive(count > 0)
    self.per.text = count .. "/4"
    self.progressBar.fillAmount = count / 4
    
    self.progress:SetActive(count < 4)
    self.full:SetActive(count == 4)

    self.img.sprite = LG.AssetMgr.LoadAbSprite("herolist_mid_" .. self.hid, "mid_" .. self.hid, "HeroList")
end

return GuideHeroItem

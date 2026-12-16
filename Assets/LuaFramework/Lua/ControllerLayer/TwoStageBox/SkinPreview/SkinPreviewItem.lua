local SkinPreviewItem = {}


SkinPreviewItem.__index = SkinPreviewItem

function SkinPreviewItem:New(go, data, onClick) 
    local self = {};    
    setmetatable(self, SkinPreviewItem);

    self.transform = go.transform
    self.gameObject = go
    self.onClick = onClick

    self.data = data
    self.heroId = data.hero_id
    self.skinId = data.id
    self.itemId = data.item_id

    self.use = self.transform:Find("use").gameObject
    self.notOwn = self.transform:Find("notOwn").gameObject
    self.selectedGo = self.transform:Find("select").gameObject

    self.skinImg = self.transform:Find("mask/char"):GetComponent("Image")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if self.onClick then
            self.onClick(self)
        end
    end)

    local skin = ""
    if self.skinId > 1 then
        skin = "_" .. self.skinId
    end

    self.skinImg.sprite = LG.AssetMgr.LoadAbSprite("herolist_mid_" .. self.heroId .. skin, "mid_" .. self.heroId .. skin,"HeroList");

    self:refreshState()

    return self;
end

function SkinPreviewItem:refreshState()
    self.use:SetActive(false)
    self.notOwn:SetActive(false)
    self.isUsing = false
    self.owned = false
    self.heroOwned = true
    if GBIns:getHeroById(self.heroId) == nil then
        self.heroOwned = false
    end

    self.owned = true
    if self.skinId > 1 then
        local itemCount = GBIns:getItemCountById(self.data.item_id)
        if itemCount == 0 then
            self.owned = false
        end
    end
    self.notOwn:SetActive(not self.owned or not self.heroOwned)

    if self.owned and self.heroOwned then
        local hero = GBIns:getHeroById(self.heroId)
        local usingSkin = hero.skin or 0
        if tonumber(usingSkin) == tonumber(self.skinId) then
            self.isUsing = true
        end

        self.use:SetActive(self.isUsing)
    end
end

function SkinPreviewItem:makeSelected(b)
    self.selectedGo:SetActive(b)
    if b then
        self.transform.localScale = Vector3(1.1, 1.1, 1)
    else
        self.transform.localScale = Vector3(1, 1, 1)
    end
end

return SkinPreviewItem
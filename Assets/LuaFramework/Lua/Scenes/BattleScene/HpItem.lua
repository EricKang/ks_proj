local HpItem = {
    OnDone = nil
}

HpItem.__index = HpItem

function HpItem:New(gameobject)
    local self = {}

    setmetatable(self, HpItem)

    self.gameObject = gameobject
    self.transform = gameobject.transform

    -- self.anim = transform:GetComponent( 'Animator' )
    self.HpTex = self.transform:Find("t"):GetComponent("Text")
    self.HpBarImg = self.transform:Find("cover"):GetComponent("Image")
    self.HpEnergyImg = self.transform:Find("energy"):GetComponent("Image")
    self.HpBarBgImg = self.transform:Find("bg"):GetComponent("Image")
    -- self.bg = self.transform:Find("bg"):GetComponent("Image")
    -- self.energyBg = self.transform:Find("energyBg"):GetComponent("Image")

    self.element = self.transform:Find("element"):GetComponent("Image")

    return self
end

return HpItem

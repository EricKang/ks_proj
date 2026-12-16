local AsyncUI = require("Utils.AsyncUI")
local testDressItem = {}

testDressItem.__index = testDressItem

local DressConfig = import("Config.DressConfig")
local DressInfoBox = import("ControllerLayer.TwoStageBox.DressInfoBox")

function testDressItem:New(tr, onClick, onLongPress)
    local self = {}
    setmetatable(self, testDressItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.onClick = onClick
    self.onLongPress = onLongPress

    self.img = Util.FindChild(self.transform, "img"):GetComponent("Image")
    self.name = Util.FindChild(self.transform, "name"):GetComponent("Text")
    self.rarity = Util.FindChild(self.transform, "rarity"):GetComponent("Image")

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.onClick(self)
        end
    )
    self.transform:GetComponent("JButton"):SetOnLongPressDownLuaCallback(
        AsyncUI.action(function()
            local pp = AsyncUI.new(DressInfoBox)
            pp:refreshMe2({did = self.did, affix = 0})
        end, true, false)
    )
    return self
end

function testDressItem:refreshMe(cfg)
    self.did = cfg.id
    self.name.text = cfg.name
    local spID = self.did .. "_min"
    self.img.sprite = DD.HeroAtlas[spID]
    self.rarity.sprite = DD.Atlas["rrare" .. cfg.rarity - 2]
end

return testDressItem

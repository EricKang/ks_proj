local NewStarUpItem = {}

NewStarUpItem.__index = NewStarUpItem

local ItemDic = import("Config.ItemDic")

function NewStarUpItem:New(go, onAdd, onDel, onRechoose)
    local self = {}
    setmetatable(self, NewStarUpItem)

    self.gameObject = go
    self.transform = go.transform

    local tr = self.transform
    self.onAdd = onAdd
    self.onDel = onDel
    self.rechoose = onRechoose

    self.rareImg = tr:Find("rare"):GetComponent("Image")
    self.icon = tr:Find("icon"):GetComponent("Image")
    self.used = tr:Find("used").gameObject
    self.selected = tr:Find("select").gameObject
    self.num = tr:Find("num"):GetComponent("Text")
    self.btnDel = tr:Find("del").gameObject
    self.btnDel:SetActive(false)
    self.jBtnDel = self.btnDel:GetComponent("JButton")
    self.jBtnDel:SetOnClickLuaCallback(function()
        if not self.delLongPress then
            self:onRemove()
        end
    end)
    self.jBtnDel:SetOnLongPressDownLuaCallback(function()
        self.delLongPress = true
    end)
    self.jBtnDel:SetOnLongPressUpCallback(function()
        self.delLongPress = false
    end)
    self.jBtnDel:SetOnPressDownLuaCallback(
        function()
            if self.delLongPress then
                self:onRemove()
            end
        end
    )


    self.lock = tr:Find("lock").gameObject

    self.selected:SetActive(false)
    self.used:SetActive(false)

    self.useCount = 0
    self.uiType = 0

    self.jbt = self.transform:GetComponent("JButton")
    self.jbt:SetOnClickLuaCallback(function()
        if not self.addLongPress then
            self:onClick()
        end
    end)
    self.jbt:SetOnLongPressDownLuaCallback(function()
        self.addLongPress = true
    end)
    self.jbt:SetOnLongPressUpCallback(function()
        self.addLongPress = false
    end)
    self.jbt:SetOnPressDownLuaCallback(
        function()
            self.delLongPress = false
            if self.addLongPress then
                self:onClick()
            end
        end
    )

    return self
end

--uiType: 1： in cost box   2：in upItems
function NewStarUpItem:refreshMe(itemId, uiType)
    self.itemId = itemId
    local itemJo = ItemDic.instance():getItemCfgWithId(itemId)

    self.useCount = 0
    self.uiType = uiType or 0
    self.icon.sprite = DD.SkillAtlas[itemJo.icon]
    self.rareImg.sprite = DD.SkillAtlas["Item_rarity" .. itemJo.rarity]

    self.used:SetActive(false)
    self.selected:SetActive(false)
    self.btnDel:SetActive(false)

    self:showLock(false)

    self:refreshCount(0)
end

function NewStarUpItem:showLock(b)
    self.jbt.enabled = not b
    self.lock:SetActive(b)
end

function NewStarUpItem:refreshCount(count)
    if self.uiType == 1 then
        local ownNum = GBIns:getItemCountById(self.itemId)
        if self.useCount == 0 then
            self.used:SetActive(false)
            self.btnDel:SetActive(false)
            self.num.text = ownNum
        else
            self.used:SetActive(true)
            self.btnDel:SetActive(true)
            self.num.text = "<color=#F6F84F>" .. self.useCount .. "</color>" .. "/" .. ownNum
        end
    elseif self.uiType == 2 then
        self.num.text = count or 0
    end
end

function NewStarUpItem:onClick()
    if not CANCLICK then
        return
    end

    if self.uiType == 1 then
        self.onAdd(self)
    elseif self.uiType == 2 then
        self.rechoose()
    end
end

function NewStarUpItem:onRemove()
    if self.uiType == 1 then
        self.onDel(self)
    end
end

function NewStarUpItem:makeSelected(b)
    self.selected:SetActive(b)
end

function NewStarUpItem:Clone( )
    local go = newObject(self.gameObject)
    return NewStarUpItem:New(go, self.onAdd, self.onDel, self.rechoose)
end

function NewStarUpItem:onuse( )
    self.gameObject:SetActive(true)
end

function NewStarUpItem:unuse()
    self.gameObject:SetActive(false)
end

function NewStarUpItem:onDestroy()
    destroy(self.gameObject)
end

return NewStarUpItem

local AsyncUI = require("Utils.AsyncUI")
local CoreExchangeBox = {}

local ItemDic = import("Config.ItemDic")
local LuaResManager = require("Utils.LuaResManager")

CoreExchangeBox.__index = CoreExchangeBox

CoreExchange = nil

function CoreExchangeBox.instance()
    if CoreExchangeBox.__instance == nil then
        CoreExchangeBox.__instance = CoreExchangeBox:New(GameObject.Find("GB/GBCVS").transform, nil)
        CoreExchange = CoreExchangeBox.__instance
    end

    return CoreExchangeBox.__instance
end


function CoreExchangeBox:New(parent, onloadcomplete)
    local self = {}
    setmetatable(self, CoreExchangeBox)
    self.parent = parent
    self._uiClass = CoreExchangeBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.CoreExchangeBox", AsyncUI.pack(parent), onloadcomplete)
end

function CoreExchangeBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/CoreExchangeBox"
    }, oncomplete)
end

function CoreExchangeBox:afterpreload(parent)



    LuaResManager:loadRes(
        "TwoStage",
        "CoreExchangeBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    local transform = self.transform

    self.title = transform:Find("title"):GetComponent("Text")

    self.cover = transform:Find("cover"):GetComponent("JButton")
    self.cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )

    self.btnCancel = transform:Find("bot/cancelBtn"):GetComponent("JButton")
    self.btnCancel:SetOnClickLuaCallback(handler(self, self.OnCancelClick))

    self.btnConfirm = transform:Find("bot/confirmBtn"):GetComponent("JButton")
    self.btnConfirm:SetOnClickLuaCallback(handler(self, self.onConfirmClick))

    self.txtMax = transform:Find("content/num"):GetComponent("Text")
    self.txtName = transform:Find("content/name"):GetComponent("Text")
    self.txtCount = transform:Find("content/count"):GetComponent("Text")
    self.img = transform:Find("content/Icon"):GetComponent("Image")
    self.txtInfo = transform:Find("content/info"):GetComponent("Text")
    self.txtCount2 = transform:Find("content/num2"):GetComponent("Text")
    
    local coreImg = transform:Find("content/coreIcon"):GetComponent("Image")
    local coreJo = ItemDic.instance():getItemCfgWithId(2)
    coreImg.sprite = DD.SkillAtlas[coreJo.icon]

    self.slider = transform:Find("content/Slider"):GetComponent("Slider")
    self.exchangeNum = transform:Find("content/exchangeNum"):GetComponent("Text")
    registerSliderChangeFunc(self.slider, handler(self, self.onSliderChange))

    self.JB1 = transform:Find("content/add"):GetComponent("JButton")
    self.JB1:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onAddClick()
        end, true, false)
    )
    -- self.JB1:SetOnLongPressDownLuaCallback(function()
    --     self:onAddClick()
    -- end)

    self.JB2 = transform:Find("content/del"):GetComponent("JButton")
    self.JB2:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDelClick()
        end, true, false)
    )
    -- self.JB2:SetOnPressDownLuaCallback(function()
    --     self:onDelClick()
    -- end)

    self.exCount = 0

    self:Show(false)

    return self

end

function CoreExchangeBox:ShowMe(itemId)
    if itemId == nil then
        itemId = 2
    end
    local itemJo = ItemDic.instance():getItemCfgWithId(itemId)
    self.txtName.text = itemJo.name
    self.img.sprite = DD.SkillAtlas[itemJo.icon]
    self.txtInfo.text = itemJo.desc

    local count = GBIns:getItemCountById(itemId)
    local hCoreCount = GBIns:getItemCountById(32)
    self.txtCount.text = GetUITransTex(10024) .. " " .. count
    self.txtCount2.text = GetUITransTex(10781) .. "<color=#FFFB5A>" .. hCoreCount .. "</color>"
    self.txtMax.text = hCoreCount
    
    self.exCount = hCoreCount
    self.maxCount = hCoreCount
    self.slider.maxValue = hCoreCount
    self.slider.value = hCoreCount
    self.exchangeNum.text = hCoreCount
end

function CoreExchangeBox:OnCancelClick()
   self:Show(false) 
end

function CoreExchangeBox:onConfirmClick()
    GBIns:exchangeCore(self.exCount, AsyncUI.action(function()
        if self.onChangeEnd ~= nil then
            self.onChangeEnd()
            self.onChangeEnd = nil
        end
        self:Show(false)
    end, true, false), AsyncUI.action(function()
    end, true, false))
end

function CoreExchangeBox:Show(b, itemId, onChangeEnd)
    self.gameObject:SetActive(b)
    self.onChangeEnd = onChangeEnd
    if b then
        self:ShowMe(itemId)
    end
    enableUICameraBlur(b)
end

function CoreExchangeBox:onAddClick()
    if self.exCount >= self.maxCount then
        return
    end
    self.exCount = self.exCount + 1
    self.exchangeNum.text = self.exCount
    self.slider.value = self.exCount
end

function CoreExchangeBox:onDelClick()
    if self.exCount <= 0 then
        return
    end
    self.exCount = self.exCount - 1
    self.slider.value = self.exCount
    self.exchangeNum.text = self.exCount
end

function CoreExchangeBox:onSliderChange(v)
    local count = v
    self.exCount = count
    self.exchangeNum.text = count
end


AsyncUI.install(CoreExchangeBox, "ControllerLayer.TwoStageBox.CoreExchangeBox", 2, true)
return CoreExchangeBox
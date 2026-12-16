local AsyncUI = require("Utils.AsyncUI")
local ConditionGiftBox = {}

ConditionGiftBox.__index = ConditionGiftBox

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")

function ConditionGiftBox:New(cfg, onBuy, onloadcomplete)
    local self = {}
    setmetatable(self, ConditionGiftBox)
    self.cfg = cfg
    self.onBuy = onBuy
    self._uiClass = ConditionGiftBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.ConditionGiftBox", AsyncUI.pack(cfg, onBuy), onloadcomplete)
end

function ConditionGiftBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/ConditionGiftBox"
    }, oncomplete)
end

function ConditionGiftBox:afterpreload(cfg, onBuy)



    self.cfg = cfg
    LuaResManager:loadRes(
        "TwoStage",
        "ConditionGiftBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.anim = self.transform:GetComponent("Animator")
    local ld = self.transform:GetComponent("LuaDelegateBehavior")
    ld:AddFrameEvent("AnimEnd", handler(self, self.onAnimEnd))

    local buyBtn = self.transform:Find("bg/content/btnBuy"):GetComponent("JButton")
    buyBtn:SetOnClickLuaCallback(AsyncUI.action(function()
        onBuy()
        self:onCancelClick()
    end, true, false))

    local txtCost = buyBtn.transform:Find("Text"):GetComponent("Text")
    if self.cfg.money ~= nil then
        txtCost.text = CASHTAG .. self.cfg.money
    else
        txtCost.text = CASHTAG
    end

    local btnCancel = self.transform:Find("bg/content/btnCancel"):GetComponent("JButton")
    btnCancel:SetOnClickLuaCallback(AsyncUI.action(function()
        self:onCancelClick()
    end, true, false))

    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCancelClick()
        end, true, false)
    )

    self.img = self.transform:Find("bg/content/img"):GetComponent("Image")
    local imgName = self.cfg.icon or ""
    loadSprite(self.img, "eventbanner_"..imgName, imgName, "EventBanner")
    -- self.img:SetNativeSize()

    self:Show(true)
    return self

end

function ConditionGiftBox:onAnimEnd()
    self:Show(false)
    
end

function ConditionGiftBox:Show(b)
    self.gameObject:SetActive(b)
    enableUICameraBlur(b)
    if b == false then
        destroy(self.gameObject)
    end
end

function ConditionGiftBox:onCancelClick()
    print("onCancelClick")
    self.anim:SetInteger("state", 1)
end


AsyncUI.install(ConditionGiftBox, "ControllerLayer.TwoStageBox.ConditionGiftBox", 3, true)
return ConditionGiftBox
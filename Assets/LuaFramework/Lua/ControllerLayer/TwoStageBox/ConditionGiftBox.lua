local ConditionGiftBox = {}

ConditionGiftBox.__index = ConditionGiftBox

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")

function ConditionGiftBox:New(cfg, onBuy) 
    local self = {};    
    setmetatable(self, ConditionGiftBox);

    self.cfg = cfg
    LuaResManager:loadRes(
        "TwoStage",
        "ConditionGiftBox",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end
    )

    self.anim = self.transform:GetComponent("Animator")
    local ld = self.transform:GetComponent("LuaDelegateBehavior")
    ld:AddFrameEvent("AnimEnd", handler(self, self.onAnimEnd))

    local buyBtn = self.transform:Find("bg/content/btnBuy"):GetComponent("JButton")
    buyBtn:SetOnClickLuaCallback(function()
        onBuy()
        self:onCancelClick()
    end)

    local txtCost = buyBtn.transform:Find("Text"):GetComponent("Text")
    if self.cfg.money ~= nil then
        txtCost.text = CASHTAG .. self.cfg.money
    else
        txtCost.text = CASHTAG
    end

    local btnCancel = self.transform:Find("bg/content/btnCancel"):GetComponent("JButton")
    btnCancel:SetOnClickLuaCallback(function()
        self:onCancelClick()
    end)

    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onCancelClick()
        end
    )

    self.img = self.transform:Find("bg/content/img"):GetComponent("Image")
    local imgName = self.cfg.icon or ""
    self.img.sprite = LG.AssetMgr.LoadAbSprite("eventbanner_"..imgName, imgName, "EventBanner")
    -- self.img:SetNativeSize()

    self:Show(true)
    return self;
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

return ConditionGiftBox
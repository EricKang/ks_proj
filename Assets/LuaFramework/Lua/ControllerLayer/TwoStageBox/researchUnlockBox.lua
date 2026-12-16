local AsyncUI = require("Utils.AsyncUI")
local researchUnlockBox = {}

researchUnlockBox.__index = researchUnlockBox

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")

function researchUnlockBox:New(onConfirmClick, onloadcomplete)
    local self = {}
    setmetatable(self, researchUnlockBox)
    self.onConfirmClick = onConfirmClick
    self._uiClass = researchUnlockBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.researchUnlockBox", AsyncUI.pack(onConfirmClick), onloadcomplete)
end

function researchUnlockBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/researchUnlockBox"
    }, oncomplete)
end

function researchUnlockBox:afterpreload(onConfirmClick)



    self.onConfirmClick = onConfirmClick

    LuaResManager:loadRes(
        "TwoStage",
        "researchUnlockBox",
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

    self.transform:Find("btnClose"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))
    local cover = self.transform:Find("cover"):GetComponent("JButton")
    cover:SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self.Item = self.transform:Find("content/item").gameObject
    self.Item:SetActive(false)
    
    self.costGrid = self.transform:Find("content/costList/Viewport/grid")

    local btnBuy = self.transform:Find("content/btnConfirm"):GetComponent("JButton")
    btnBuy:SetOnClickLuaCallback(AsyncUI.action(function()
        if self.onConfirmClick ~= nil then
            self.onConfirmClick(handler(self, self.onCloseClick))
        end
    end, true, false))

    local globalData = import("Config.data.GameConfig")
    local costStr = globalData.ComSkillCost
    local costItems = JS2Items(costStr)
    for k, v in pairs(costItems) do
        self:newItem(v.id, v.count, self.costGrid)
    end

    self:Show(true)

    return self

end

function researchUnlockBox:newItem(id, count, parent)
    local go = newObject(self.Item)
    go.transform:SetParent(parent)
    go.transform.localScale = Vector3(1, 1, 1)
    go.transform.localPosition = Vector3(0, 0, 0)
    go:SetActive(true)

    local itemJo = ItemDic.instance():getItemCfgWithId(id)
    local num = go.transform:Find("num"):GetComponent("Text")
    local ownCount = GBIns:getItemCountById(id)
    local color = "#ff2d2d"
    if ownCount > count then
        color = "#daff00"
    end
    num.text = "<color=" .. color .. ">" .. ownCount .. "</color>" .. "/" .. count
    local icon = go.transform:Find("icon"):GetComponent("Image")
    icon.sprite = DD.SkillAtlas[itemJo.icon]
    local name = go.transform:Find("name"):GetComponent("Text")
    name.text = itemJo.name

    -- go:GetComponent("JButton"):SetOnClickLuaCallback(function()
    --     local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
    --     InfoBox:ShowContent(txt, go.transform.position)
    -- end)
end


function researchUnlockBox:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(handler(self, self.onCloseClick))
    else
        DD:DelOneBackBtn()
    end
    enableUICameraBlur(b)
end

function researchUnlockBox:onCloseClick()
    self:Show(false)
    destroy(self.gameObject)
end


AsyncUI.install(researchUnlockBox, "ControllerLayer.TwoStageBox.researchUnlockBox", 2, true)
return researchUnlockBox
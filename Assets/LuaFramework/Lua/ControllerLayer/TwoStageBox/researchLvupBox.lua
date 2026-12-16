local AsyncUI = require("Utils.AsyncUI")
local researchLvupBox = {}

researchLvupBox.__index = researchLvupBox

local LuaResManager = require("Utils.LuaResManager")
local CommonSkillConfig = import("Config.CommonSkillConfig")
local SkillConfig = import("Config.SkillConfig")
local ItemDic = import("Config.ItemDic")

function researchLvupBox:New(mid, onConfirmClick, onloadcomplete)
    local self = {}
    setmetatable(self, researchLvupBox)
    self.mid = mid
    self.onConfirmClick = onConfirmClick
    self._uiClass = researchLvupBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.researchLvupBox", AsyncUI.pack(mid, onConfirmClick), onloadcomplete)
end

function researchLvupBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/researchLvupBox"
    }, oncomplete)
end

function researchLvupBox:afterpreload(mid, onConfirmClick)



    self.mid = mid
    self.onConfirmClick = onConfirmClick

    local userModule = GBIns:getModule(self.mid)
    if userModule == nil then
        return
    end

    LuaResManager:loadRes(
        "TwoStage",
        "researchLvupBox",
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

    local skillIcon = self.transform:Find("content/skill/icon"):GetComponent("Image")
    local skillLv = self.transform:Find("content/skill/lv"):GetComponent("Text")
    local desc1 = self.transform:Find("content/descbg1/t"):GetComponent("Text")
    local desc2 = self.transform:Find("content/descbg2/t"):GetComponent("Text")

    local skillId1 = CommonSkillConfig.instance():getSkillByLv(self.mid, userModule.lv)
    local skillId2 = CommonSkillConfig.instance():getSkillByLv(self.mid, userModule.lv + 1)
    local skillJo1 = SkillConfig.instance():getConfigWithId(skillId1)
    local skillJo2 = SkillConfig.instance():getConfigWithId(skillId2)

    skillIcon.sprite = DD.SkillAtlas[skillJo1.icon]
    skillLv.text = "LV." .. userModule.lv
    local val1 = skillJo1.val1 or ""
    local ex_dmg1 = skillJo1.ex_dmg or ""
    local desc1A = skillJo1.desc
    local desc1B = string.gsub(desc1A, "{val1}", val1)
    desc1.text = string.gsub(desc1B, "{ex_dmg}", ex_dmg1)
    local val2 = skillJo2.val1 or ""
    local ex_dmg2 = skillJo2.ex_dmg or ""
    local desc2A = skillJo2.desc
    local desc2B = string.gsub(desc2A, "{val1}", val2)
    desc2.text = string.gsub(desc2B, "{ex_dmg}", ex_dmg2)

    local costStr = CommonSkillConfig.instance():getCostByLv(self.mid, userModule.lv + 1)
    if costStr ~= nil then
        local costItems = JS2Items(costStr)
        for k, v in pairs(costItems) do
            self:newItem(v.id, v.count, self.costGrid)
        end
    end

    self:Show(true)

    return self

end

function researchLvupBox:newItem(id, count, parent)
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

function researchLvupBox:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(handler(self, self.onCloseClick))
    else
        DD:DelOneBackBtn()
    end
    enableUICameraBlur(b)
end

function researchLvupBox:onCloseClick()
    self:Show(false)
    destroy(self.gameObject)
end


AsyncUI.install(researchLvupBox, "ControllerLayer.TwoStageBox.researchLvupBox", 3, true)
return researchLvupBox

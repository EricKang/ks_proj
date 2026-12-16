local AsyncUI = require("Utils.AsyncUI")
local ShowRewardBox = {}

ShowRewardBox.__index = ShowRewardBox

local LuaResManager = require("Utils.LuaResManager")
local PopItem = import("..PopItem.PopItem")
local ObjectPool = import("Utils.ObjectPool")
--[[
uiType:
    0:基础重塑
    1:深度重塑
]]
function ShowRewardBox:New(onConfirm, onHide, list, uiType, onloadcomplete)
    local self = {}
    setmetatable(self, ShowRewardBox)
    self.onConfirm = onConfirm
    self.onHide = onHide
    self.list = list
    self.uiType = uiType
    self._uiClass = ShowRewardBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.ShowRewardBox", AsyncUI.pack(onConfirm, onHide, list, uiType), onloadcomplete)
end

function ShowRewardBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/ShowRewardBox"
    }, oncomplete)
end

function ShowRewardBox:afterpreload(onConfirm, onHide, list, uiType)



    self.onConfirm = onConfirm
    self.onHide = onHide
    self.uiType = uiType
    self.ds = list

    LuaResManager:loadRes(
        "TwoStage",
        "ShowRewardBox",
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

    self.transform:Find("white"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.close))
    self.transform:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.close))
    self.transform:Find("getBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onConfirmClick))

    self.goItem = self.transform:Find("SC/Mask/List/item").gameObject
    self.goItem:SetActive(false)

    self.items = {}

    self.itemRoot = self.transform:Find("SC/Mask/List")

    self.itemPool = ObjectPool:New(self.goItem, 20, self.itemRoot, 5)

    self.noTip = self.transform:Find("noReMat").gameObject
    self.basal = self.transform:Find("basal").gameObject
    self.deep = self.transform:Find("deep").gameObject

    self:refreshMe(list, uiType)

    self:Show(true)

    return self

end

function ShowRewardBox:refreshMe(list, uiType)
    self.itemPool:RecycleAll()

    for i = #list, 1, -1 do
        local v = list[i]
        local go = self.itemPool:Get()
        local psi = PopItem:New(go.transform)
        psi:SetItem(v.id, v.count)
        psi.transform:SetAsFirstSibling()
    end

    self.noTip:SetActive(#list == 0)

    self.basal:SetActive(uiType == 0)
    self.deep:SetActive(uiType == 1)
end

function ShowRewardBox:onRefreshItem(tr, index)
    for k, v in pairs(self.items) do
        if v.transform == tr then
            v:SetItem(self.ds[index].id, self.ds[index].count)
            return
        end
    end

    local pi = PopItem:New(tr)
    pi:SetItem(self.ds[index].id, self.ds[index].count)
    table.insert(self.items, pi)
end

function ShowRewardBox:newItem()
end

function ShowRewardBox:onConfirmClick()
    if self.onConfirm ~= nil then
        self.onConfirm()
    end

    self:close()
end

function ShowRewardBox:Show(b)
    self.gameObject:SetActive(b)
    enableUICameraBlur(b)

    if b then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:close()
            end, true, false)
        )
    else
        --删除一个返回键
        if self.onHide ~= nil then
            self.onHide()
        end
        self.itemPool:RecycleAll()
        DD:DelOneBackBtn()
    end
end

function ShowRewardBox:close()
    self:Show(false)
end

function ShowRewardBox:destroyMe()
    self.itemPool:Clear()
    destroy(self.gameObject)
end


AsyncUI.install(ShowRewardBox, "ControllerLayer.TwoStageBox.ShowRewardBox", 5, true)
return ShowRewardBox

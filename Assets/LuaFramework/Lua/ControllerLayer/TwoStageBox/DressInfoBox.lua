local AsyncUI = require("Utils.AsyncUI")
local DressInfoBox = {}

DressInfoBox.__index = DressInfoBox

local DressConfig = import("Config.DressConfig")
local LuaResManager = require("Utils.LuaResManager")
local BdItemSimple = import("ControllerLayer.Dress.BdItemSimple")
local AttrItemSimple = import("ControllerLayer.Char.AttrItemSimple")

function DressInfoBox:New(onloadcomplete)
    local self = {}
    setmetatable(self, DressInfoBox)

    self._uiClass = DressInfoBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.DressInfoBox", AsyncUI.pack(), onloadcomplete)
end

function DressInfoBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/DressInfoBox"
    }, oncomplete)
end

function DressInfoBox:afterpreload()



    LuaResManager:loadRes(
        "TwoStage",
        "DressInfoBox",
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

    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.close))

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.dressImg = self.transform:Find("img"):GetComponent("Image")
    self.rarity = self.transform:Find("Rarity"):GetComponent("Image")
    self.starImgs = {}
    for i = 1, 6 do
        local pp = self.transform:Find("star/star" .. i):GetComponent("Image")
        table.insert(self.starImgs, pp)
    end

    self.tex_attrs = {}
    for i = 1, 4 do
        local pp = self.transform:Find("attrs/attr" .. i)
        local attr_num = AttrItemSimple:New(pp.gameObject)
        table.insert(self.tex_attrs, attr_num)
    end
    local pp = self.transform:Find("BdItem1")
    self.bd1 = BdItemSimple:New(pp)
    local pp = self.transform:Find("BdItem2")
    self.bd2 = BdItemSimple:New(pp)

    return self

end

function DressInfoBox:refreshMe(dInfo)
    self:Show(true)

    local dressJo = DressConfig.instance():getDressById(dInfo.did)
    self.name.text = dressJo.name
    self.rarity.sprite = DD.Atlas["rare" .. dressJo.rarity - 2]
    for i = 1, dInfo.star do
        self.starImgs[i].sprite = DD.Atlas["star2"]
    end
    for i = dInfo.star + 1, 6 do
        self.starImgs[i].sprite = DD.Atlas["star1"]
    end

    loadSprite(self.dressImg, string.format("dress_%d", dressJo.id), "" .. dressJo.id, "Dress")

    self.tex_attrs[1]:SetAttr("hp", dInfo:GetProp("hp"))
    self.tex_attrs[2]:SetAttr("atk", dInfo:GetProp("atk"))
    self.tex_attrs[3]:SetAttr("def1", dInfo:GetProp("def1"))
    self.tex_attrs[4]:SetAttr("def2", dInfo:GetProp("def2"))
    if dressJo.p1 and dressJo.p1 > 0 then
        self.bd1:SetBd(dressJo.p1_type, dressJo.p1, dressJo.p1_cons)
    end

    if dInfo.affix > 0 then
        local aff = DressConfig.instance():getAffixById(dInfo.affix)
        if aff.skill > 0 then
            self.bd2:Show(true)
            self.bd2:SetBd(1, aff.skill, 0)
        else
            self.bd2:Show(false)
        end
    else
        self.bd2:Show(false)
    end
end

function DressInfoBox:refreshMe2(dInfo)
    self:Show(true)

    local dressJo = DressConfig.instance():getDressById(dInfo.did)
    self.name.text = dressJo.name
    self.rarity.sprite = DD.Atlas["rare" .. dressJo.rarity - 2]

    loadSprite(self.dressImg, string.format("dress_%d", dressJo.id), "" .. dressJo.id, "Dress")

    if dressJo.p1 and dressJo.p1 > 0 then
        self.bd1:SetBd(dressJo.p1_type, dressJo.p1, dressJo.p1_cons)
    end

    if dInfo.affix > 0 then
        local aff = DressConfig.instance():getAffixById(dInfo.affix)
        if aff.skill > 0 then
            self.bd2:Show(true)
            self.bd2:SetBd(1, aff.skill, 0)
        else
            self.bd2:Show(false)
        end
    else
        self.bd2:Show(false)
    end
end

function DressInfoBox:Show(b)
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
        DD:DelOneBackBtn()
    end
end

function DressInfoBox:close()
    self:Show(false)
    self:destroyMe()
end

function DressInfoBox:destroyMe( )
    destroy(self.gameObject)
end


AsyncUI.install(DressInfoBox, "ControllerLayer.TwoStageBox.DressInfoBox", 1, true)
return DressInfoBox

local AsyncUI = require("Utils.AsyncUI")
local PuppetNewRecordBox = {}

PuppetNewRecordBox.__index = PuppetNewRecordBox

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")
local PuppetRewardConfig = import("Config.PuppetRewardConfig")
local PortraitConfig = require "Config.PortraitConfig"

function PuppetNewRecordBox:New(data, onloadcomplete)
    local self = {}
    setmetatable(self, PuppetNewRecordBox)
    self.data = data
    self._uiClass = PuppetNewRecordBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.PuppetNewRecordBox", AsyncUI.pack(data), onloadcomplete)
end

function PuppetNewRecordBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/PuppetNewRecord"
    }, oncomplete)
end

function PuppetNewRecordBox:afterpreload(data)



    LuaResManager:loadRes(
        "TwoStage",
        "PuppetNewRecord",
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

    self.HandblankIcon = self.transform:Find("content/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("content/Head/handicon"):GetComponent("Image")

    self.rank = self.transform:Find("content/rankNum"):GetComponent("Text")

    self.t = self.transform:Find("content/layout1/t1"):GetComponent("Text")

    self.icon1 = self.transform:Find("content/layout2/rewards/icon1"):GetComponent("Image")
    self.num1 = self.transform:Find("content/layout2/rewards/icon1/num1"):GetComponent("Text")
    self.icon2 = self.transform:Find("content/layout2/rewards/icon2"):GetComponent("Image")
    self.num2 = self.transform:Find("content/layout2/rewards/icon2/num2"):GetComponent("Text")

    self.rank.text = data.rank
    self.t.text = string.format(GetUITransTex(11067), data.origRank - data.rank, data.rank)
    local rewards = PuppetRewardConfig.instance():getSeasonRewardCountWhenUp(data.origRank, data.rank)
    local cnt = 0
    for k, v in pairs(rewards) do
        cnt = cnt + 1
        local itemJo = ItemDic.instance():getItemCfgWithId(k)
        self["icon" .. cnt].gameObject:SetActive(true)
        self["num" .. cnt].gameObject:SetActive(true)
        self["icon" .. cnt].sprite = DD.SkillAtlas[itemJo.icon]
        self["num" .. cnt].text = "x " .. v  
    end

    for i = cnt + 1 , 2 do
        self["icon" .. i].gameObject:SetActive(false)
        self["num" .. i].gameObject:SetActive(false)
    end

    --获取当前头像框
    self.HandBlankID = GBIns.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    self.HandID = GBIns.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    self.transform:Find("content/GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))
    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self:Show(true)

    return self

end

function PuppetNewRecordBox:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(handler(self, self.onCloseClick))
    else
        DD:DelOneBackBtn()
    end
    enableUICameraBlur(b)
end

function PuppetNewRecordBox:onCloseClick()
    self:Show(false)
    destroy(self.gameObject)
end


AsyncUI.install(PuppetNewRecordBox, "ControllerLayer.TwoStageBox.PuppetNewRecordBox", 2, true)
return PuppetNewRecordBox

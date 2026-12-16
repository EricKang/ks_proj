local SkillUpChooseItem = {}

SkillUpChooseItem.__index = SkillUpChooseItem
local SkillDic = require("Config.SkillConfig")
local GBLua = import("Entity.GBLua")
local NewTalentConfig = import("Config.NewTalentConfig")

function SkillUpChooseItem:New(go, idx, onChooseClick, onSetMid,onShow)
    local self = {}
    setmetatable(self, SkillUpChooseItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    self.OnChooseClick = onChooseClick
    self.OnSetMid = onSetMid
    self.onShow=onShow;

    local tr = self.transform

    self.skillID = 0
    self.Index = idx
    self.State = 0

    self.SJ = nil
    self.ID = 0

    self.skill_name = self.transform:Find("select/btn/name"):GetComponent("Text")
    self.skill_name2 = self.transform:Find("not/btn/name"):GetComponent("Text")
    self.skill_name3 = self.transform:Find("cant/btn/name"):GetComponent("Text")
    self.icon = self.transform:Find("not/btn/icon"):GetComponent("Image")
    self.icon2 = self.transform:Find("select/btn/icon"):GetComponent("Image")
    self.icon3 = self.transform:Find("cant/btn/icon"):GetComponent("Image")

    self.select = self.transform:Find("select").gameObject
    self.select:SetActive(false)
    local btn = self.select.transform:Find("btn"):GetComponent("JButton")
    btn:SetOnClickLuaCallback(
        function()
            self:OnBtnClick()
        end
    )
    btn:SetOnLongPressDownLuaCallback(handler(self, self.OnLongPressDown))
    btn:SetOnLongPressUpCallback(handler(self, self.OnLongPressUp))

    self.dont = self.transform:Find("not").gameObject
    local btnDont = self.dont.transform:Find("btn"):GetComponent("JButton")
    btnDont:SetOnClickLuaCallback(
        function()
            self:OnBtnClick()
        end
    )
    btnDont:SetOnLongPressDownLuaCallback(handler(self, self.OnLongPressDown))
    btnDont:SetOnLongPressUpCallback(handler(self, self.OnLongPressUp))

    self.dont:SetActive(false)

    self.cant = self.transform:Find("cant").gameObject
    local cantBtn = self.cant.transform:Find("btn"):GetComponent("JButton")
    cantBtn:SetOnClickLuaCallback(
        function()
            self:OnBtnClick()
        end
    )
    cantBtn:SetOnLongPressDownLuaCallback(handler(self, self.OnLongPressDown))
    cantBtn:SetOnLongPressUpCallback(handler(self, self.OnLongPressUp))
    self.cant:SetActive(false)

    self.active = {}
    self.passive = {}

    table.insert(self.active, self.select.transform:Find("btn/active").gameObject)
    table.insert(self.active, self.dont.transform:Find("btn/active").gameObject)
    table.insert(self.active, self.cant.transform:Find("btn/active").gameObject)

    table.insert(self.passive, self.select.transform:Find("btn/passive").gameObject)
    table.insert(self.passive, self.dont.transform:Find("btn/passive").gameObject)
    table.insert(self.passive, self.cant.transform:Find("btn/passive").gameObject)

    return self
end

function SkillUpChooseItem:OnBtnClick()
    if not CANCLICK then
        return
    end

    if self.State == 1 then
        self:AfterLVupClick()
    else
        if self.cant:GetComponent("CanvasGroup").alpha == 1 then
            PopBox:ShowPopID(20074)
        end
    end
end

function SkillUpChooseItem:AfterLVupClick()
    self.OnChooseClick(self)
end

function SkillUpChooseItem:SetSkillUpLvItem()
    if self.gameObject.name == "SkillUpChooseItem1" or self.gameObject.name == "SkillUpChooseItem2" then
        self.OnSetMid(1, self)
    end
    if self.gameObject.name == "SkillUpChooseItem3" or self.gameObject.name == "SkillUpChooseItem4" then
        self.OnSetMid(2, self)
    end
    if self.gameObject.name == "SkillUpChooseItem5" or self.gameObject.name == "SkillUpChooseItem6" then
        self.OnSetMid(3, self)
    end
end

function SkillUpChooseItem:SetLockState(s)
    self.State = s
    --未开放
    if self.State == 0 then
        self.cant:SetActive(true)
        self.select:SetActive(false)
        self.cant.transform:SetAsLastSibling()
        self.cant:GetComponent("CanvasGroup").alpha = 1
        self.dont:GetComponent("CanvasGroup").alpha = 0
        self.select:GetComponent("CanvasGroup").alpha = 0
    end
    --未学习
    if self.State == 1 then
        self.dont:SetActive(true)
        self.select:SetActive(false)
        self.dont.transform:SetAsLastSibling()
        self.cant:GetComponent("CanvasGroup").alpha = 0
        self.dont:GetComponent("CanvasGroup").alpha = 1
        self.select:GetComponent("CanvasGroup").alpha = 0
    end
    --已学习
    if self.State == 2 then
        self.select:SetActive(true)
        self.select.transform:SetAsLastSibling()
        self.cant:GetComponent("CanvasGroup").alpha = 0
        self.dont:GetComponent("CanvasGroup").alpha = 0
        self.select:GetComponent("CanvasGroup").alpha = 1
        self:SetSkillUpLvItem()
    end
end

function SkillUpChooseItem:SetInfo(hInfo, skill, father)
    self.hInfo = hInfo
    self.SJ = SkillDic.instance():getConfigWithId(skill)
    self.ID = skill

    self.skillID = skill
    self.FatherID = father

    self.skill_name.text = self.SJ.name
    self.skill_name2.text = self.SJ.name
    self.skill_name3.text = self.SJ.name

    self.icon.sprite = DD.SkillAtlas[self.SJ.icon]
    self.icon2.sprite = DD.SkillAtlas[self.SJ.icon]
    self.icon3.sprite = DD.SkillAtlas[self.SJ.icon]

    local cfgs = NewTalentConfig.instance():getCfgWithId(self.hInfo.hid)
    local pp = cfgs.Talent[father]

    for k, v in pairs(self.active) do
        v:SetActive(pp.type1 ~= 2)
    end

    for k, v in pairs(self.passive) do
        v:SetActive(pp.type1 == 2)
    end
end

function SkillUpChooseItem:OnLongPressDown()
    SkillInfoBox:Show(self.hInfo.hid, self.ID)
end

function SkillUpChooseItem:OnLongPressUp()
    -- SkillInfoBox:hideSelf()
end

return SkillUpChooseItem

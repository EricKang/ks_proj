local SkillSetLayer = {}

SkillSetLayer.__index = SkillSetLayer

local SkillUpLvItem = import("ControllerLayer.CharNew.SkillUpLvItem")
local SkillUpChooseItem = import("ControllerLayer.CharNew.SkillUpChooseItem")
local SkillUpStaticItem = import("ControllerLayer.CharNew.SkillUpStaticItem")
local SkillGetPopBox = import("ControllerLayer.CharNew.SkillGetPopBox")
local UltSkillItem = import("ControllerLayer.CharNew.UltSkillItem")

local NewTalentConfig = require "Config.NewTalentConfig"
function SkillSetLayer:New(tr)
    local self = {}
    setmetatable(self, SkillSetLayer)

    self.transform = tr
    self.gameObject = tr.gameObject
    self:initUI()

    return self
end

function SkillSetLayer:initUI()
    self.normalPage = self.transform:Find("normalPage")
    self.normalPageGo = self.normalPage.gameObject
    self.ultPage = self.transform:Find("ultPage")
    self.ultPageGo = self.ultPage.gameObject

    self.scrollRectNormal = self.normalPage:GetComponent("ScrollRect")

    self.transform:Find("btnReset"):GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:changeSkillLv()
    end)
    self.talentLvTxt = self.transform:Find("talentLv"):GetComponent("InputField")

    self.transform:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:Show(false)
    end)

    --技能升级
    self.lvItems = {}
    for i = 1, 3 do
        local go = self.normalPage:Find("Viewport/Content/normalPage/SkillUpLvItem" .. i).gameObject
        local sui =
            SkillUpLvItem:New(
            go,
            function()
                -- body
                -- self:UnLockSkillLv()
            end
        )
        table.insert(self.lvItems, sui)
    end

    --固定技能
    self.staticItems = {}
    for i = 1, 3 do
        local go = self.normalPage:Find("Viewport/Content/normalPage/SkillUpStaticItem" .. i).gameObject
        local sui =
            SkillUpStaticItem:New(
            go,
            function()
                -- body
                -- self:UnLockSkillLv()
            end,
            function()
                -- self:ShowPopBox()
            end
        )
        table.insert(self.staticItems, sui)
    end

    self.rect_tr = self.normalPage:Find("Viewport/Content"):GetComponent("RectTransform")
    self.img_bar = self.normalPage:Find("Viewport/Content/normalPage/dnabar"):GetComponent("Image")
    self.img_bar.fillAmount = 0
    self.rect_tr.anchoredPosition = Vector2(-633, 264)

    --技能选择
    self.chooseItems = {}
    for i = 1, 6 do
        local go = self.normalPage:Find("Viewport/Content/normalPage/SkillUpChooseItem" .. i).gameObject
        local sui =
            SkillUpChooseItem:New(
            go,
            i,
            function(sci)
                -- -- body
                -- if CANCLICK then
                self:UnlockSkillEff(sci)
                -- end
            end,
            function(idx, sci)
                -- -- bodys
                -- if CANCLICK then
                -- end
                self:OnSetChooseMid(idx, sci)
            end,
            function()
                -- self:ShowPopBox()
            end
        )
        table.insert(self.chooseItems, sui)
    end

    self.go_btns = self.transform:Find("rightbg/btns").gameObject

    --大招
    self.ultSkillItems = {}
    for i = 1, 6 do
        local pp = UltSkillItem:New(self.ultPage:Find("ult" .. i), i, handler(self, self.onUltSkillClick))
        table.insert(self.ultSkillItems, pp)
    end

    self.normalUnSelect = self.transform:Find("rightbg/btnNormal/unselect").gameObject
    self.normalSelect = self.transform:Find("rightbg/btnNormal/select").gameObject
    self.ultUnSelect = self.transform:Find("rightbg/btnUlt/unselect").gameObject
    self.ultSelect = self.transform:Find("rightbg/btnUlt/select").gameObject

    self.transform:Find("rightbg/btnNormal"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.openNormalPage))
    self.transform:Find("rightbg/btnUlt"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.openUltPage))
end

function SkillSetLayer:Show(b, roleItem)
    self.roleItem = roleItem
    self.gameObject:SetActive(b)
    if b then
        self.skillLv = roleItem.skill_level2
        self.talentLvTxt.text = roleItem.skill_level2
        self.scrollRectNormal.horizontalNormalizedPosition = 0
        self:refreshInfo()
        self:openNormalPage()
    end
end

function SkillSetLayer:openNormalPage()
    self.selectUlt = nil
    self.pageTag = 1
    self.normalPageGo:SetActive(true)
    self.ultPageGo:SetActive(false)
    self.normalUnSelect:SetActive(false)
    self.normalSelect:SetActive(true)
    self.ultUnSelect:SetActive(true)
    self.ultSelect:SetActive(false)
    self.go_btns:SetActive(true)
end

function SkillSetLayer:openUltPage()
    self.selectUlt = nil
    self.pageTag = 2
    self.normalPageGo:SetActive(false)
    self.ultPageGo:SetActive(true)
    self.normalUnSelect:SetActive(true)
    self.normalSelect:SetActive(false)
    self.ultUnSelect:SetActive(false)
    self.ultSelect:SetActive(true)
    self.go_btns:SetActive(false)
end

function SkillSetLayer:refreshInfo()
    if self.roleItem == nil then
        return
    end

    self.selectUlt = nil
    self.hid = self.roleItem.hid
    local NewTalent = NewTalentConfig.instance():getCfgWithId(self.hid)

    --最大普通技能的等级
    local maxNormalLv = #NewTalent.selectSkill + #NewTalent.staticSkill
    --最大大招技能的等级
    local maxFlnalLv = #NewTalent.finalSkil

    --选择技能等级
    local selectSkillLv = 0
    if self.skillLv > 5 then
        selectSkillLv = 3
    elseif self.skillLv > 3 then
        selectSkillLv = 2
        self.roleItem.skillid3 = 0
    elseif self.skillLv > 1 then
        selectSkillLv = 1
        self.roleItem.skillid3 = 0
        self.roleItem.skillid2 = 0
    else
        self.roleItem.skillid3 = 0
        self.roleItem.skillid2 = 0
        self.roleItem.skillid1 = 0
    end

    --固定技能等级
    local staticSkillLv = 0
    if self.skillLv > 4 then
        staticSkillLv = 3
    elseif self.skillLv > 2 then
        staticSkillLv = 2
    elseif self.skillLv > 0 then
        staticSkillLv = 1
    end

    --固定技能
    for i = 1, #self.staticItems do
        self.staticItems[i]:SetInfo({hid = self.hid, lv = 80}, NewTalent.staticSkill[i])
    end

    --设置层级（所有都没有解锁）
    for i = 1, #self.staticItems do
        self.staticItems[i]:SetLockState(0)
    end

    --选择技能
    for i = 1, #self.lvItems do
        self.lvItems[i]:SetInfo({hid = self.hid, lv = 80}, NewTalent.selectSkill[i])
    end
    --设置层级（所有都没有解锁）
    for i = 1, #self.lvItems do
        self.lvItems[i]:SetLockState(0)
    end

    local normalSkill = self.skillLv
    if normalSkill > maxNormalLv then
        normalSkill = maxNormalLv
    end
    for i = 1, normalSkill do
        if math.fmod(i, 2) == 0 then
            --选择技能
            --已经解锁的天赋
            self.lvItems[math.ceil(i / 2)]:SetLockState(2)
        else
            --静态技能
            --已经解锁的天赋
            self.staticItems[math.ceil(i / 2)]:SetLockState(2)
        end
    end

    if self.skillLv < maxNormalLv then
        normalSkill = normalSkill + 1
        if normalSkill > maxNormalLv then
            normalSkill = maxNormalLv
        end
        if math.fmod(normalSkill, 2) == 0 then
            --选择技能
            --已经解锁的天赋
            self.lvItems[math.ceil(normalSkill / 2)]:SetLockState(1)
        else
            --静态技能
            --已经解锁的天赋
            self.staticItems[math.ceil(normalSkill / 2)]:SetLockState(1)
        end
    end

    --选择天赋全部未学习
    for i = 1, #self.chooseItems do
        self.chooseItems[i]:SetLockState(0)
    end
    --开放的选择天赋未学习
    for i = 1, selectSkillLv * 2 do
        self.chooseItems[i]:SetLockState(1)
    end
    --刷新图标
    for i = 1, #self.chooseItems do
        local idx = math.ceil(i / 2)
        self.chooseItems[i]:SetInfo(self.roleItem, NewTalent.choiceSkill[i], NewTalent.selectSkill[idx].unlock_id)
    end

    --判断所有天赋
    self:CheckChooseItemLock(self.roleItem.skillid1)
    self:CheckChooseItemLock(self.roleItem.skillid2)
    self:CheckChooseItemLock(self.roleItem.skillid3)

    for k, v in pairs(self.ultSkillItems) do
        v:refreshMe(self.roleItem, NewTalent.finalSkil[k])
    end
end

function SkillSetLayer:onUltSkillClick(pp)
    self.selectUlt = pp
    local NewTalent = NewTalentConfig.instance():getCfgWithId(self.roleItem.hid)
    local nti = NewTalent.finalSkil[pp.idx]
    local index = table.indexOf(self.roleItem.ult_skills, nti.unlock_id)
    if index == nil then
        table.insert(self.roleItem.ult_skills, nti.unlock_id)
    else
        table.remove(self.roleItem.ult_skills, index)
    end
    pp:refreshMe(self.roleItem, NewTalent.finalSkil[pp.idx])
end

function SkillSetLayer:OnSetChooseMid(idx, sci)
    self.lvItems[idx]:SetSkill(sci)
end

function SkillSetLayer:UnlockSkillEff(suci)
    if suci.FatherID % 2 == 0 then
        self.roleItem["skillid" .. suci.FatherID/2] = suci.skillID
        self:refreshInfo()
    end
end

function SkillSetLayer:changeSkillLv()
    self.skillLv = tonumber(self.talentLvTxt.text) or 6
    self:refreshInfo()
    self.roleItem.skill_level2 = self.skillLv
end

function SkillSetLayer:CheckChooseItemLock(skillid)
    for i = 1, #self.chooseItems do
        if self.chooseItems[i].skillID == skillid and skillid ~= 0 then
            self.chooseItems[i]:SetLockState(2)
            local idx = math.floor((i - 1) / 2) + 1
            self.lvItems[idx]:SetLockState(3)
        end
    end
end
return SkillSetLayer

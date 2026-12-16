local SkillUpLvItem = {}

SkillUpLvItem.__index = SkillUpLvItem
local GBLua = import("Entity.GBLua")
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"

function SkillUpLvItem:New(go, onLvUp)
    local self = {}
    setmetatable(self, SkillUpLvItem)

    self.OnLvUp = onLvUp
    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.IsHaveEnoughLv = false

    self.SkillLv = 1
    self.State = 0
    self.SkillID = 0

    self.ps = self.transform:Find("ps").gameObject
    self.ps2 = self.transform:Find("ps2").gameObject

    self.cant = self.transform:Find("cant").gameObject
    self.cant:SetActive(false)

    self.tex_check = self.transform:Find("cant/check/tex"):GetComponent("Text")
    self.tex_check2 = self.transform:Find("not/check/tex"):GetComponent("Text")
    self.tex_check3 = self.transform:Find("cant/check/tex2"):GetComponent("Text")
    self.tex_check4 = self.transform:Find("not/check/tex2"):GetComponent("Text")

    self._not = self.transform:Find("not").gameObject
    self._not:SetActive(false)

    self.icon = self.transform:Find("sure/icon"):GetComponent("Image")

    --self.chose.gameObject:GetComponent<JButton>().OnLongPressDown = OnLongPressDown;

    self.chose = self.transform:Find("sure").gameObject
    self.chose:SetActive(false)

    self.ready = self.transform:Find("redy").gameObject

    self.cant:GetComponent("CanvasGroup").alpha = 0
    self._not:GetComponent("CanvasGroup").alpha = 0
    self.ready:GetComponent("CanvasGroup").alpha = 0
    self.chose:GetComponent("CanvasGroup").alpha = 0

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnClick))

    self.poptext = ""

    return self
end

function SkillUpLvItem:OnClick()
    if self.State < 2 then
        if self.poptext ~= "" then
            if not self.IsHaveEnoughLv then
                PopBox:ShowPopTex(self.poptext)
            elseif self.State == 0 then
                PopBox:ShowPopTex(self.poptext)
            else
                PopBox:ShowPopTex(GetUITransTex(10852))
            end
        end
    end
end

function SkillUpLvItem:OnLongPressDown()
    --[[

    var SJ = AssetMgr.SkillDic[SkillID];
    CharController.Instance.CantMoveLoop(null);
    Hero hInfo = CharController.Instance.CharInfo.HInfo.Hero;
    var heroJo = AssetMgr.UnitDic[hInfo.UnitID];
    if (!string.IsNullOrEmpty(SJ.Icon))
    {
        var uid = int.Parse(SJ.Icon);
        GB.ShowSkillInfo(SJ.Id, false, heroJo.SID, hInfo.UnitID);
    }
    ]]
end

function SkillUpLvItem:OnBtnClick()
    if self.State == 1 then
        if not self.IsHaveEnoughLv then
            PopBox:ShowPopTex(self.poptext)
            return
        end

        self.OnLvUp()
    end
end

function SkillUpLvItem:SetLockState(s)
    --解锁等级
    local heroId = self.hero.hid
    local hJo = UnitJoConfig.instance():getCfgWithId(heroId)
    local lv1 = self.hero.lv
    local lv2 = self.suJO.unlock_lv

    self.ps:SetActive(false)
    self.ps2:SetActive(false)
    self.State = s
    --未解锁
    if self.State == 0 then
        self.cant:SetActive(true)
        self.cant.transform:SetAsLastSibling()
        self.cant:GetComponent("CanvasGroup").alpha = 1
        self._not:GetComponent("CanvasGroup").alpha = 0
        self.ready:GetComponent("CanvasGroup").alpha = 0
        self.chose:GetComponent("CanvasGroup").alpha = 0

        if lv1 < lv2 then
            self.tex_check.text = string.format(GetUITransTex(10460), tostring(lv2))
            self.IsHaveEnoughLv = false
            self.poptext = self.tex_check.text
        else
            self.tex_check.text = ""
            self.IsHaveEnoughLv = true
            self.poptext = GetUITransTex(10461)
        end
    end
    --待解锁
    if self.State == 1 then
        self._not:SetActive(true)
        self._not.transform:SetAsLastSibling()
        self.cant:GetComponent("CanvasGroup").alpha = 0
        self._not:GetComponent("CanvasGroup").alpha = 1
        self.ready:GetComponent("CanvasGroup").alpha = 0
        self.chose:GetComponent("CanvasGroup").alpha = 0

        if lv1 < lv2 then
            self.tex_check.text = string.format(GetUITransTex(10460), tostring(lv2))
            self.IsHaveEnoughLv = false
            self.poptext = self.tex_check.text
        else
            self.tex_check.text = ""
            self.IsHaveEnoughLv = true
            self.poptext = GetUITransTex(10461)
        end
    end
    --已解锁
    if self.State == 2 then
        if self.suJO.type1 == 2 then
            self.ps2:SetActive(true)
        else
            self.ps:SetActive(true)
        end
        self.ready:SetActive(true)
        self.ready.transform:SetAsLastSibling()
        self.cant:GetComponent("CanvasGroup").alpha = 0
        self._not:GetComponent("CanvasGroup").alpha = 0
        self.ready:GetComponent("CanvasGroup").alpha = 1
        self.chose:GetComponent("CanvasGroup").alpha = 0

        if lv1 < lv2 then
            self.tex_check.text = string.format(GetUITransTex(10460), tostring(lv2))
            self.IsHaveEnoughLv = false
            self.poptext = self.tex_check.text
        else
            self.tex_check.text = ""
            self.IsHaveEnoughLv = true
            self.poptext = GetUITransTex(10461)
        end
    end
    --已选择
    if self.State == 3 then
        self.chose:SetActive(true)
        self.chose.transform:SetAsLastSibling()
        self.cant:GetComponent("CanvasGroup").alpha = 0
        self._not:GetComponent("CanvasGroup").alpha = 0
        self.ready:GetComponent("CanvasGroup").alpha = 0
        self.chose:GetComponent("CanvasGroup").alpha = 1
    end
    self.tex_check2.text = self.tex_check.text
    self.tex_check3.text = self.tex_check.text
    self.tex_check4.text = self.tex_check.text
end

function SkillUpLvItem:SetInfo(h, suJO)
    self.hero = h

    local cost_Item = suJO.UnlockItems

    self.suJO = suJO
end

function SkillUpLvItem:SetSkill(sk)
    self.icon.sprite = sk.icon.sprite
    self.SkillID = sk.ID
end

return SkillUpLvItem

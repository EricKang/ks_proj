local AttrItemRefresh = {}

AttrItemRefresh.__index = AttrItemRefresh
local DressConfig = import("Config.DressConfig")

function AttrItemRefresh:New(go, dc)
    local self = {}
    setmetatable(self, AttrItemRefresh)

    self.dc = dc

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.img_cover = self.transform:Find("hpBg/hpCover"):GetComponent("Image")

    if self.transform:Find("up") ~= nil then
        self.upArrow = self.transform:Find("up"):GetComponent("Image")
        self.greyMaterial = self.upArrow.material
        self.upArrow.gameObject:SetActive(false)
    end

    if self.transform:Find("hpBg/extraCover") ~= nil then
        self.extraBar = self.transform:Find("hpBg/extraCover"):GetComponent("Image")
    end

    if self.transform:Find("icon") ~= nil then
        self.img_icon = self.transform:Find("icon"):GetComponent("Image")
    end
    self.tex_name = self.transform:Find("t"):GetComponent("Text")
    if self.transform:Find("add") ~= nil then
        self.tex_add = self.transform:Find("add"):GetComponent("Text")
    end
    self.tex_num = self.transform:Find("num"):GetComponent("Text")
    self.tex_rank = self.transform:Find("rank/t"):GetComponent("Text")

    if self.transform:Find("change") ~= nil then
        self.img_up = self.transform:Find("change"):GetComponent("Image")
    end

    if self.transform:Find("lockBtn") ~= nil then
        self.btnLock = self.transform:Find("lockBtn"):GetComponent("JButton")
        self.btnLock:SetOnClickLuaCallback(
            function()
                self:OnLockClick()
            end
        )
        self.img_lock = self.btnLock:GetComponent("Image")
        self.IsLock = false
    end

    self.IsLock = false
    self.Num = 0
    self.Add = 0

    return self
end

function AttrItemRefresh:SetAdd(add)
    if self.tex_add ~= nil then
        self.Add = add

        if add > 0 then
            self.tex_add.gameObject:SetActive(true)
            self.tex_add.text = add
        else
            self.tex_add.gameObject:SetActive(false)
        end
    end
end

function AttrItemRefresh:SetAttr(tp, val, attrId)
    if tp == "" then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)

        local addix = DressConfig.instance():getAttrRankById(attrId)
        self.tex_rank.text = addix.level
        local f = addix.p / DressConfig.instance():getAttrRankById(4).p

        if tp == "atk" then
            self.tex_name.text = GetUITransTex(10008)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr1"]
            end
        end
        if tp == "def1" then
            self.tex_name.text = GetUITransTex(10009)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr2"]
            end
        end
        if tp == "def2" then
            self.tex_name.text = GetUITransTex(10010)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr3"]
            end
        end
        if tp == "luk" then
            self.tex_name.text = GetUITransTex(10011)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr4"]
            end
        end
        if tp == "hp" then
            self.tex_name.text = GetUITransTex(10007)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr5"]
            end
        end
        self:SetNum(val, f)
    end
end

function AttrItemRefresh:SetAttrTwoPart(tp, baseVal, totalVal, attrRank, active)
    if tp == "" then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)

        local valBase = DressConfig.instance():getAttrRankById(1).p
        local valFull = DressConfig.instance():getAttrRankById(4).p
        local attrNow = DressConfig.instance():getAttrRankById(attrRank)


        self.tex_rank.text = attrNow.level
        local per = attrNow.p / valFull
        local perBase = 0.5
        local per = 0.5 + (attrRank - 1)/(4 - 1) * 0.5

        if tp == "atk" then
            self.tex_name.text = GetUITransTex(10008)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr1"]
            end
        end
        if tp == "def1" then
            self.tex_name.text = GetUITransTex(10009)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr2"]
            end
        end
        if tp == "def2" then
            self.tex_name.text = GetUITransTex(10010)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr3"]
            end
        end
        if tp == "luk" then
            self.tex_name.text = GetUITransTex(10011)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr4"]
            end
        end
        if tp == "hp" then
            self.tex_name.text = GetUITransTex(10007)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr5"]
            end
        end

        if active then
            self.upArrow.material = nil
            self.extraBar.material = nil
            -- self.tex_add.color = Color(0, 255, 63, 255)
        else
            self.upArrow.material = self.greyMaterial
            self.extraBar.material = self.greyMaterial
            -- self.tex_add.color = Color(174, 174, 174, 255)
            -- self.tex_add.color = Color(0, 255, 63, 255)
        end

        self:SetNumTwoPart(baseVal, totalVal, perBase, per, active)
    end
end

function AttrItemRefresh:SetNumTwoPart(baseVal, totalVal, perBase, per, active)
    self.Num = baseVal + totalVal
    local extraVal = totalVal - baseVal
    self.tex_num.text = baseVal
    self.img_cover.fillAmount = perBase
    if self.extraBar ~= nil then
        self.extraBar.fillAmount = per
    end

    if self.upArrow then
        self.upArrow.gameObject:SetActive(extraVal > 0)
    end

    local color = "00FF3F"
    if active == false then
        color = "AEAEAE"
    end

    if self.tex_add then
        self.tex_add.gameObject:SetActive(extraVal > 0)
        self.tex_add.text = "<color=#"..color .. ">" .. extraVal .. "</color>"
    end
end

function AttrItemRefresh:SetNum(num, per)
    self.Num = num
    self.tex_num.text = num
    self.img_cover.fillAmount = per
end

function AttrItemRefresh:OnLockClick()
    if not self.IsLock then
        self:SetLock(true)
    else
        self:SetLock(false)
    end
end

function AttrItemRefresh:SetLock(b)
    if self.dc == nil then
        return
    end

    if b then
        if self.dc:CanAddLock() then
            self.IsLock = true
            self.img_lock.sprite = DD.Atlas["lock2"]
            self.dc:CalcRefeshPrice()
        else
            self.IsLock = false
            PopBox:ShowPopID(20019)
        end
    else
        self.IsLock = false
        self.img_lock.sprite = DD.Atlas["lock1"]
        self.dc:CalcRefeshPrice()
    end
end

function AttrItemRefresh:SetUp(num)
    self.tex_num.color = Color(1, 1, 1)
    if self.Num > num then
        -- self.tex_num.color = Color(0, 1, 0)
        self.img_up.gameObject:SetActive(true)
        self.img_up.sprite = DD.Atlas["attr_up"]
    end

    if self.Num < num then
        -- self.tex_num.color = Color(1, 0, 0)
        self.img_up.gameObject:SetActive(true)
        self.img_up.sprite = DD.Atlas["attr_down"]
    end

    if self.Num == num then
        -- self.tex_num.color = Color(1, 1, 1)
        self.img_up.gameObject:SetActive(false)
    end
end

function AttrItemRefresh:SetRefesh(air)
    self.tex_num.color = Color(1, 1, 1)
    self.tex_name.text = air.tex_name.text
    self.img_icon.sprite = air.img_icon.sprite
    self.Num = air.Num
    self.img_cover.fillAmount = air.img_cover.fillAmount
    self.extraBar.fillAmount = air.extraBar.fillAmount
    self.tex_rank.text = air.tex_rank.text
    self.tex_num.text = air.tex_num.text
    self.upArrow.material = nil
    self.upArrow.gameObject:SetActive(air.upArrow.gameObject.activeSelf)
    self.tex_add.text = air.tex_add.text
    self.tex_add.gameObject:SetActive(air.tex_add.gameObject.activeSelf)
end

return AttrItemRefresh

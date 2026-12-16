local DressItem = {}

DressItem.__index = DressItem

local LuaResManager = require("Utils.LuaResManager")
local DressJoConfig = require "Config.DressConfig"
local ActiveConfig = import("Config.ActiveConfig")
function DressItem:New(go, onClick)
    local self = {}
    setmetatable(self, DressItem)
    self.transform = go.transform
    self.gameObject = go
    self.OnClick = onClick
    self.OnLongPress = onClick

    self.tr_content = Util.FindChild(self.transform, "content")

    if Util.FindChild(self.tr_content, "Get") ~= nil then
        self.go_get = Util.FindChild(self.tr_content, "Get").gameObject
        -- self.go_get_ps = Util.FindChild(self.tr_content, "qiandao_eff").gameObject
        -- self.go_get_ps:SetActive(false)
    end

    if Util.FindChild(self.tr_content, "makeSelset") ~= nil then
        self.go_select = Util.FindChild(self.tr_content, "makeSelset").gameObject
    end

    if Util.FindChild(self.tr_content, "self") ~= nil then
        self.go_self = Util.FindChild(self.tr_content, "self"):GetComponent("Text")
    end

    if Util.FindChild(self.tr_content,"event") ~= nil then
        self.go_event = Util.FindChild(self.tr_content,"event").gameObject
        self.go_event:SetActive(false);
    end

    self.go_isSureTo = Util.FindChild(self.transform, "sure").gameObject
    self.go_isDress = Util.FindChild(self.transform, "team").gameObject
    self.tex_sureTo = Util.FindChild(self.go_isSureTo.transform, "t"):GetComponent("Text")
    self.go_isSureTo:SetActive(false)
    self.go_isDress:SetActive(false)

    self.img_icon = Util.FindChild(self.transform, "hero"):GetComponent("Image")

    self.tex_name = Util.FindChild(self.transform, "name"):GetComponent("Text")

    self.tex_lv = Util.FindChild(self.transform, "lv"):GetComponent("Text")

    self.img_rarity = Util.FindChild(self.tr_content, "rarity"):GetComponent("Image")

    self.rect_exp = Util.FindChild(self.tr_content, "cover"):GetComponent("RectTransform")
    self.exp_maxW = self.rect_exp.sizeDelta.x

    self.img_stars = {}
    for i = 1, 6 do
        local star = Util.FindChild(self.tr_content, "star_" .. i):GetComponent("Image")
        table.insert(self.img_stars, star)
    end


    if self.gameObject:GetComponent("JButton") ~= nil then
        self.ShowBtn = self.gameObject:GetComponent("JButton")
        self.ShowBtn:SetOnClickLuaCallback(
            function(_jb)
                self:OnTeamDressItemClick()
            end
        )
        self.ShowBtn:SetOnLongPressDownLuaCallback(
            function(_jb)
                self:OnTeamDressItemLongPress()
            end
        )
    end

    self.DressJoDic = DressJoConfig.instance()

    return self
end

function DressItem:Init(index)
    self.Index = index
end

function DressItem:SetItem(_Dress, _type)
    self.DressID = _Dress.did
    self.EqType = _type
    self.ID = _Dress.id

    self.isUsed = true
    self.Dress = _Dress

    self.DJO = self.DressJoDic:getDressById(self.DressID)
    self.CName = self.DJO.name
    self.Rarity = self.DJO.rarity
    self.tex_name.text = self.DJO.name


    local spID = self.DressID .. "_min"
    self.img_icon.sprite = DD.HeroAtlas[spID]

    self.tex_lv.text = "LV-" .. self.Dress.lv

    for i = 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end

    for i = 1, self.Dress.star do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end

    if self.DJO.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas["rrare1"]
    elseif self.DJO.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas["rrare2"]
    elseif self.DJO.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas["rrare3"]
    elseif self.DJO.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas["rrare4"]
    end

    --角色专属
    local SureUnitId = 0
    if self.DJO.p1_type == 2 then
        SureUnitId = self.DJO.p1_cons

    elseif self.DJO.p2_type == 2 then
        SureUnitId = self.DJO.p2_cons
   
    end

    self:SetInTeam()
    self:MakeLineSelect(false)
    self:SetSure(false)
    if self.go_event~= nil then
        self.go_event:SetActive(ActiveConfig:isEventDress(self.DressID)~=nil);
    end
end

function DressItem:SetInTeam()
    if self.EqType == nil then
        local isEquiped = false
        for i = 1, 5 do
            if self.Dress["heroid" .. i] ~= nil then
                isEquiped = true
                break
            end
        end
        self.go_isDress:SetActive(self.Dress.towerHeroId ~= nil or isEquiped)
    elseif self.EqType == 10 then
        self.go_isDress:SetActive(self.Dress.towerHeroId ~= nil)
    else
        self.go_isDress:SetActive(self.Dress["heroid" .. self.EqType] ~= nil)
    end
end

function DressItem:SetSure(_bool)
    self.go_isSureTo:SetActive(_bool)
end

function DressItem:IsEquip()
    return self.go_isDress.activeSelf
end

function DressItem:MakeLineSelect(_bool)
    if self.go_select ~= nil then
        self.go_select:SetActive(_bool)
    end
end

function DressItem:CheckState()
    self.go_isDress:SetActive(self.Dress.towerHeroId ~= nil or self.Dress.heroid ~= nil)
end

function DressItem:OnTeamDressItemClick()
    self.OnClick(self)
    -- logError("OnClick   " .. self.DressID);
end

function DressItem:OnTeamDressItemLongPress()
    self.OnLongPress(self)
    -- logError("OnLongPress   " .. self.DressID);
end

function DressItem:SetGetDress(jid)
    local drJo = self.DressJoDic:getDressById(jid)
    self.CName = drJo.name
    self.Rarity = drJo.rarity
    self.tex_name.text = drJo.name

    self.img_rarity.sprite = DD.Atlas["rrare" .. (drJo.rarity - 2)]

    local spID = jid.."_min"
    self.img_icon.sprite = DD.HeroAtlas[spID]
end

function DressItem:ShowPs()
    -- return self.go_get_ps
end

return DressItem

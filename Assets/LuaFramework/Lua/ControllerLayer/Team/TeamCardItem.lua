local AsyncUI = require("Utils.AsyncUI")
local TeamCardItem = {}

TeamCardItem.__index = TeamCardItem

local User = require "Entity.User"
local GBLua = import("Entity.GBLua")

local ItemDic = require "Config.ItemDic"
local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local SkillJoConfig = require "Config.SkillConfig"
local StarUpConfig = import("Config.StarUpConfig")
local LuaResManager = require("Utils.LuaResManager")
local AttrItemSimple = import("..Char.AttrItemSimple")
local NewTalentConfig = require "Config.NewTalentConfig"
local GConfig = require("Config.data.GameConfig")

function TeamCardItem:Init()
    self.tr_null = Util.FindChild(self.transform, "null")
    self.tr_content = Util.FindChild(self.transform, "content")

    self.go_lock = self.transform:Find("null/lock").gameObject
    self.tex_lock = self.transform:Find("null/lock/tt"):GetComponent("Text")
    self.go_empty = self.transform:Find("null/e1").gameObject

    self.rare_ps = {}
    local ps1 = self.transform:Find("content/hide/Troop_Effect_White").gameObject
    table.insert(self.rare_ps, ps1)
    local ps2 = self.transform:Find("content/hide/Troop_Effect_Blue").gameObject
    table.insert(self.rare_ps, ps2)
    local ps3 = self.transform:Find("content/hide/Troop_Effect_Violet").gameObject
    table.insert(self.rare_ps, ps3)
    local ps4 = self.transform:Find("content/hide/Troop_Effect_Glod").gameObject
    table.insert(self.rare_ps, ps4)

    self.btnInfo =
        Util.FindChild(self.transform, "searchBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:ClickSearch()
        end
    )

    self.img_hero = Util.FindChild(self.tr_content, "hero"):GetComponent("Image")

    self.top = Util.FindChild(self.tr_content, "bg2").gameObject
    self.top:SetActive(false)
    --self.bot = Util.FindChild(self.tr_content ,"bgbot").gameObject;
    --self.bot:SetActive(false);

    --正常礼装
    self.tr_lizhuang_info = self.tr_content:Find("hide/equip2/mask/lizhuang")
    self.tr_lizhuang_info.gameObject:SetActive(false)
    self.name_lizhuang = Util.FindChild(self.tr_lizhuang_info, "name_lizhuang"):GetComponent("Text")
    self.img_lizhuang = Util.FindChild(self.tr_lizhuang_info, "img_lizhuang"):GetComponent("Image")
    Util.FindChild(self.transform, "equip2"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:ClickDress()
        end
    )
    --专属礼装
    self.tr_lizhuang_info2 = self.tr_content:Find("hide/equip/mask/lizhuang")
    self.tr_lizhuang_info2.gameObject:SetActive(false)
    self.name_lizhuang2 = Util.FindChild(self.tr_lizhuang_info2, "name_lizhuang"):GetComponent("Text")
    self.img_lizhuang2 = Util.FindChild(self.tr_lizhuang_info2, "img_lizhuang"):GetComponent("Image")
    Util.FindChild(self.transform, "equip"):GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self.OnDressClick2(self.HJO.my_dress_id, self.HJO.name, self.HJO.sid)
        end
    )

    Util.FindChild(self.transform, "equip2"):GetComponent("JButton"):SetOnLongPressDownLuaCallback(
        function()
            if self.Dress ~= nil then
                self.OnDressPress(self.Dress)
            end
        end
    )
    Util.FindChild(self.transform, "equip"):GetComponent("JButton"):SetOnLongPressDownLuaCallback(
        function()
            if self.Dress2 ~= nil then
                self.OnDressPress(self.Dress2)
            end
        end
    )

    if self.transform:Find("content/hide/BtnLeader") ~= nil then
        self.transform:Find("content/hide/BtnLeader"):GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                if self.leaderTex ~= nil then
                    self.onLeaderClick(self.leaderTex)
                end
            end
        )
    end

    self.dress_ps = self.transform:Find("content/biandui_huanka").gameObject
    self.dress_ps:SetActive(false)

    self.img_stars = {}
    self.oldStar = self.transform:Find("content/hide/stars").gameObject
    for i = 1, 6 do
        local star = self.transform:Find("content/hide/stars/star (" .. (i - 1) .. ")"):GetComponent("Image")
        table.insert(self.img_stars, star)
    end

    self.newStar = self.transform:Find("content/hide/newStar").gameObject
    self.starItems = {}
    for i = 1, 4 do
        table.insert(self.starItems, self.newStar.transform:Find("starItem" .. i).gameObject)
    end

    self.attr = {}

    for i = 1, 5 do
        local ai1 = AttrItemSimple:New(self.transform:Find("content/info/attr" .. i).gameObject)
        table.insert(self.attr, ai1)
    end


    self.tex_buffs = Util.FindChild(self.transform, "buff"):GetComponent("Text")
    self.go_info = Util.FindChild(self.transform, "info").gameObject
    self.go_info:SetActive(false)

    self.go_hide = Util.FindChild(self.transform, "hide").gameObject
    self.go_hide:SetActive(false)

    self.name = Util.FindChild(self.tr_content, "name"):GetComponent("Text")
    self.lv = Util.FindChild(self.tr_content, "lv"):GetComponent("Text")

    self.img_rarity = Util.FindChild(self.tr_content, "Rarity"):GetComponent("Image")
    self.img_rarity.gameObject:SetActive(false)

    self.img_element = Util.FindChild(self.tr_content, "element"):GetComponent("Image")

    self.img_job = Util.FindChild(self.tr_content, "job"):GetComponent("Image")

    self.originImgX = self.img_hero.transform.localPosition.x

    self.jb =
        self.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:ClickCardBtn()
        end
    )

    self.anim = self.transform:GetComponent("Animator")

    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()
    self.SkillJoDic = SkillJoConfig.instance()

        --欧美文字适配 属性与纪年效果
        if isENChannel() then
            self.go_attrs = {}
            for i = 1, 5 do
                local go_attr = self.transform:Find("content/info/attr" .. i).gameObject
                table.insert(self.go_attrs, go_attr)
            end
    
            for k, v in pairs(self.go_attrs) do
                v.transform.localPosition = Vector3(v.transform.localPosition.x + 22.8, v.transform.localPosition.y + 170.8, v.transform.localPosition.z)
            end
            self.go_buffs = Util.FindChild(self.transform, "buff")
            self.go_buffs.transform.localPosition =  Vector3(self.go_buffs.transform.localPosition.x + 21.6, self.go_buffs.transform.localPosition.y + 183, self.go_buffs.transform.localPosition.z)
        end
end

function TeamCardItem:ShowRarePs(rare)
    for i = 1, #self.rare_ps do
        self.rare_ps[i]:SetActive(false)
    end

    self.rare_ps[rare - 2]:SetActive(true)
end

function TeamCardItem:CheckLock()
    local unlockLv = 0

    local teamNum = GBIns:getMaxTeamNum()

    if self.isPvp ~= nil then
        self.go_lock:SetActive(false)
        self.go_empty:SetActive(true)
    else
        if teamNum == 2 then
            if self.Index == 3 then
                unlockLv = GConfig.team3_unlock
                self.go_lock:SetActive(true)
                self.go_empty:SetActive(false)
                self.tex_lock.text = "LV." .. GConfig.team3_unlock .. " " .. GetUITransTex(10041)
            elseif self.Index == 4 then
                unlockLv = GConfig.team4_unlock
                self.go_lock:SetActive(true)
                self.go_empty:SetActive(false)
                self.tex_lock.text = "LV." .. GConfig.team4_unlock .. " " .. GetUITransTex(10041)
            else
                self.go_lock:SetActive(false)
                self.go_empty:SetActive(true)
            end
        elseif teamNum == 3 and self.Index == 4 then
            unlockLv = GConfig.team4_unlock
            self.go_lock:SetActive(true)
            self.go_empty:SetActive(false)
            self.tex_lock.text = "LV." .. GConfig.team4_unlock .. " " .. GetUITransTex(10041)
        else
            self.go_lock:SetActive(false)
            self.go_empty:SetActive(true)
        end
    end
end

function TeamCardItem:UnLoadHeroFg()
    if self.QHero ~= nil then
        destroy(self.QHero)
        self.QHero = nil
        self.qSpine = nil
    end
end

function TeamCardItem:SetItem(Transform, Index, onClick, onSearchClick, OnDressClick, OnDressClick2, OnDressPress, onLeaderClick, isPvp)
    local self = {}
    setmetatable(self, TeamCardItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick
    self.onSearchClick = onSearchClick
    self.OnDressClick = OnDressClick
    self.OnDressClick2 = OnDressClick2
    self.onLeaderClick = onLeaderClick

    self.OnDressPress = OnDressPress
    self.isHaveHero = false
    self.Index = Index
    self.isPvp = isPvp

    self:Init()

    self.OldEDressID = nil

    self:CheckLock()

    return self
end

function TeamCardItem:ShowCard(_ID, teamIndex, forceRefesh)
    return AsyncUI.run(function()
    local oldID = self.HeroID

    self.HeroID = _ID

    self.Hero = GBLua.Instance():getHeroWithHeroId(_ID)
    self.isHaveHero = true
    self.tr_null.gameObject:SetActive(false)
    self.tr_content.gameObject:SetActive(true)

    self.HJO = self.UnitJoDic:getCfgWithId(self.HeroID)

    --获得角色属性(加礼装)
    local atk = self.Hero:CalcHeroProp("atk")
    local def1 = self.Hero:CalcHeroProp("def1")
    local def2 = self.Hero:CalcHeroProp("def2")
    local luk = self.Hero:CalcHeroProp("luk")
    local hp = self.Hero:CalcHeroProp("hp")

    local jobid = self.HJO.job
    local exAttrs = GBIns:getStonesAttrByJob(jobid)
    hp = hp + exAttrs[1]
    atk = atk + exAttrs[2]
    def1 = def1 + exAttrs[3]
    def2 = def2 + exAttrs[4]
    luk = luk + exAttrs[5]

    self.attr[1]:SetAttr("atk", atk, self.HJO.attr)
    self.attr[2]:SetAttr("def1", def1, self.HJO.attr)
    self.attr[3]:SetAttr("def2", def2, self.HJO.attr)
    self.attr[4]:SetAttr("luk", luk, self.HJO.attr)
    self.attr[5]:SetAttr("hp", hp, self.HJO.attr)

    local EDressID = self.Hero["did" .. teamIndex]

    local addHp = 0
    local addAtk = 0
    local addDef1 = 0
    local addDef2 = 0
    local affixStarLimit = 5
    self.tex_buffs.text = ""
    if EDressID ~= nil then
        if self.OldEDressID ~= EDressID then
            self.dress_ps:SetActive(false)
            self.dress_ps:SetActive(true)
            self.OldEDressID = EDressID
        end

        self.tr_lizhuang_info.gameObject:SetActive(true)

        self.Dress = GBLua.Instance():getDressById(EDressID)
        local spID = self.Dress.did .. "_min"
        self.img_lizhuang.sprite = DD.HeroAtlas[spID]

        self.DJO = self.DressJoDic:getDressById(self.Dress.did)
        self.name_lizhuang.text = self.DJO.name

        if self.DJO.p1 > 0 then
            local SJO = self.SkillJoDic:getConfigWithId(self.DJO.p1)
            self.tex_buffs.text = "<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc
        elseif self.DJO.p2 > 0 then
            local SJO = self.SkillJoDic:getConfigWithId(self.DJO.p2)
            self.tex_buffs.text = "\n<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc
        end
        --词缀
        if self.Dress.affix > 0 then
            local aff = self.DressJoDic:getAffixById(self.Dress.affix)

            if aff.skill > 0 then
                local skillJo = self.SkillJoDic:getConfigWithId(aff.skill)
                -- local color = "#ff0"
                if self.Dress.star < affixStarLimit then
                    self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#AEAEAE>" .. skillJo.name .. ":" .. skillJo.desc .. "</color>"
                else
                    self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc
                end
            end
        end

        --加属性
        addHp = self.Dress:GetProp("hp")
        addAtk = self.Dress:GetProp("atk")
        addDef1 = self.Dress:GetProp("def1")
        addDef2 = self.Dress:GetProp("def2")
    else
        self.Dress = nil
        self.tr_lizhuang_info.gameObject:SetActive(false)
    end

    --专属纪年
    local dressId = self.HJO.my_dress_id
    local my_dress = GBIns:getDressByDId(dressId)
    self.Dress2 = my_dress
    if my_dress ~= nil then
        self.tr_lizhuang_info2.gameObject:SetActive(true)

        local spID = my_dress.did .. "_min"
        self.img_lizhuang2.sprite = DD.HeroAtlas[spID]

        local DJO = self.DressJoDic:getDressById(my_dress.did)
        self.name_lizhuang2.text = DJO.name

        if DJO.p1 > 0 then
            local SJO = self.SkillJoDic:getConfigWithId(DJO.p1)
            self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc
        elseif self.DJO.p2 > 0 then
            local SJO = self.SkillJoDic:getConfigWithId(DJO.p2)
            self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#ff0>" .. SJO.name .. "</color>:" .. SJO.desc
        end

        --词缀
        if my_dress.affix > 0 then
            local aff = self.DressJoDic:getAffixById(my_dress.affix)
            if aff.skill > 0 then
                local skillJo = self.SkillJoDic:getConfigWithId(aff.skill)
                if my_dress.star < affixStarLimit then
                    self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#AEAEAE>" .. skillJo.name .. ":" .. skillJo.desc .. "</color>"
                else
                    self.tex_buffs.text = self.tex_buffs.text .. "\n<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc
                end
            end
        end

        --加属性
        addHp = addHp + my_dress:GetProp("hp")
        addAtk = addAtk + my_dress:GetProp("atk")
        addDef1 = addDef1 + my_dress:GetProp("def1")
        addDef2 = addDef2 + my_dress:GetProp("def2")
    else
        self.tr_lizhuang_info2.gameObject:SetActive(false)
    end

    if addHp > 0 then
        self.attr[5].tex_num.text = self.attr[5].tex_num.text .. "+<color=#0f0>" .. addHp .. "</color>"
    end
    if addAtk > 0 then
        self.attr[1].tex_num.text = self.attr[1].tex_num.text .. "+<color=#0f0>" .. addAtk .. "</color>"
    end
    if addDef1 > 0 then
        self.attr[2].tex_num.text = self.attr[2].tex_num.text .. "+<color=#0f0>" .. addDef1 .. "</color>"
    end
    if addDef2 > 0 then
        self.attr[3].tex_num.text = self.attr[3].tex_num.text .. "+<color=#0f0>" .. addDef2 .. "</color>"
    end

    self.lv.text = self.Hero.lv

    if self.HJO.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas["rare1"]
    elseif self.HJO.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas["rare2"]
    elseif self.HJO.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas["rare3"]
    elseif self.HJO.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas["rare4"]
    end

    self.img_element.sprite = DD.SkillAtlas["attr_" .. self.HJO.element]

    local skin = ""
    if self.Hero.skin > 0 then
        skin = "_" .. self.Hero.skin
    end
    loadSprite(self.img_hero, "herolist_mid_" .. self.HJO.sid .. skin, "mid_" .. self.HJO.sid .. skin, "HeroList", function(image, sprite)
        image:SetNativeSize()
    end)
    self.img_job.sprite = DD.Atlas["b" .. self.HJO.job]

    self.img_job:SetNativeSize()


    self.newStar:SetActive(false)
    self.oldStar:SetActive(true)

    for i = 1, self.Hero.star2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = self.Hero.star2 + 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end

    --[[
    if forceRefesh then
        self:ShowRarePs(self.HJO.rarity);
    end
    ]]
    --如果是相同的就不变
    if (oldID ~= _ID) or forceRefesh then
        self:ShowRarePs(self.HJO.rarity)

        self.transform:DOScaleZ(1, 0):SetDelay(1.5):OnComplete(
            funcToTweenAction(
                function()
                    ChongnengGo:SetActive(false)
                end
            )
        )

        self:UnLoadHeroFg()
        local fgName = self.HJO.sid
        if self.Hero.skin > 0 then
            fgName = fgName .. "_" .. self.Hero.skin
        end

        --异步加载spine
        --[[
        resMgr:LoadGameResAnsy("spinehero_hero"..fgName,"Hero"..fgName,"SpineHero", function(_prefab)
            self.QHero = _prefab
            self.QHero.transform:SetParent(self.transform)
            self.QHero.transform.localScale = Vector3(75, 75, 1)
            self.QHero.transform.localPosition = Vector3(-50, -266, -1)

            self.QHero.transform:SetParent(self.go_hide.transform)

            local spine = self.QHero.transform:Find("Spine"):GetComponent("SkeletonAnimation")
            self.qSpine = spine
            spine:GetComponent("Renderer").sortingOrder = 12
            self.QHero.transform:Find("Shadow"):GetComponent("SpriteRenderer").sortingOrder = 12
            spine.state:SetAnimation(0, "idle", true)
        end) 
        ]]
        newSpine("battle", fgName,
            function(spineObject)
                self.QHero = spineObject
                self.QHero.transform:SetParent(self.transform)
                self.QHero.transform.localScale = Vector3(75, 75, 1)
                self.QHero.transform.localPosition = Vector3(-50, -266, -1)

                self.QHero.transform:SetParent(self.go_hide.transform)

                local spine = self.QHero.transform:Find("Spine"):GetComponent("SkeletonAnimation")
                self.qSpine = spine
                spine:GetComponent("Renderer").sortingOrder = 12
                self.QHero.transform:Find("Shadow"):GetComponent("SpriteRenderer").sortingOrder = 12
                spine.state:SetAnimation(0, "idle", true)
            end
        )

        if self.QHero ~= nil then
            local ChongnengGo = nil
            LuaResManager:loadRes(
                "hero_show",
                "heroShow",
                function(_prefab)
                    ChongnengGo = newObject(_prefab)
                    ChongnengGo.transform:SetParent(self.QHero.transform)
                    ChongnengGo.transform.localPosition = Vector3(0, 0, 0)
                    ChongnengGo.transform.localScale = Vector3(1, 1, 1)
                end
            )

            self.transform:DOScaleZ(1, 0):SetDelay(1.5):OnComplete(
                funcToTweenAction(
                    function()
                        ChongnengGo:SetActive(false)
                    end
                )
            )
        end
    end

    --队长技能
    if self.HJO.leader_passive and self.HJO.leader_passive > 0 then
        --self.leaderTex
        if self.Hero.skill_level2 >= self.HJO.leader_passive then
            local NewTalent = NewTalentConfig.instance():getCfgWithId(_ID)
            local nti = NewTalent.Talent[self.HJO.leader_passive]
            local SJO = self.SkillJoDic:getConfigWithId(nti.skill1)
            self.leaderTex = SJO.desc
        else
            self.leaderTex = string.format(GetUITransTex(11121), self.HJO.leader_passive)
        end
    else
        self.leaderTex = GetUITransTex(11120)
    end

    self.name.text = self.HJO.name

    end)
end

function TeamCardItem:HideChar(b)
    if self.QHero ~= nil then
        self.QHero.gameObject:SetActive(not b)
    end
end

function TeamCardItem:HideCard()
    self.Hero = nil
    self.Dress = nil
    self.HeroID = 0

    self.isHaveHero = false
    self.tr_null.gameObject:SetActive(true)
    self.tr_content.gameObject:SetActive(false)

    self:UnLoadHeroFg()
end

--显示详细信息
function TeamCardItem:ShowInfo(b)
    self.go_info:SetActive(b)
    self.go_hide:SetActive(not b)
    --self.img_rarity.gameObject:SetActive(not(b));
    self.top:SetActive(not (b))

    if self.QHero ~= nil then
        self.QHero.gameObject:SetActive(not b)
    end
end

function TeamCardItem:SetCardImgOffset(offx)
    local tr = self.img_hero.transform
    tr.localPosition = Vector3(self.originImgX + offx, tr.localPosition.y, tr.localPosition.z)

    local alpha = 1 - (math.abs(offx) / (UnityEngine.Screen.width * 0.2))

    self.img_hero.color = Color(1, 1, 1, alpha)
end

--点击查找
function TeamCardItem:ClickSearch()
    self.onSearchClick(self)
end

--点击纪年
function TeamCardItem:ClickDress()
    self.OnDressClick(self)
end

function TeamCardItem:ClickCardBtn()
    self:onClick(self)
end

function TeamCardItem:doEnterAnim()
    self.anim:SetInteger("state", 1)
    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            function()
                self.anim.enabled = true
            end
        )
    ):Play()
end

return TeamCardItem

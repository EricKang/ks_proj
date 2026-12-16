local AsyncUI = require("Utils.AsyncUI")
local DressControllerLayer = {
    --角色列表
    tr_heroRoot = nil,
    hero_item = nil,
    heroItems = {},
    --纪年列表
    tr_dressRoot = nil,
    dress_item = nil,
    dressItems = {},
    --无限列表
    inf = nil,
    scrollRect = nil,
    inf2 = nil,
    scrollRect2 = nil,
    --私有变量
    lvUp_price = 0,
    AddLv = 0,
    tws = {},
    CanCheck = true,
    inStarPanel = false
}

DressControllerLayer.__index = DressControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local AttrItemRefresh = import(".Char.AttrItemRefresh")
local AttrItemSimple = import(".Char.AttrItemSimple")
local BdItemSimple = import(".Dress.BdItemSimple")
local StarUpItem = import(".Dress.StarUpItem")
local StarUpDress = import(".Dress.StarUpDress")
local DressConfig = import("Config.DressConfig")
local SkillConfig = import("Config.SkillConfig")
local BuffConfig = import("Config.BuffConfig")
local ActiveConfig = import("Config.ActiveConfig")
local TileObjConfig = import("Config.TileObjConfig")
local ItemDic = import("Config.ItemDic")
local CardBuff = import("Scenes.BattleScene.BattleSceneView.CardBuff")
local StarUpDressConfig = import("Config.StarUpDressConfig")
local LuaGameObject = import("Utils.LuaGameObject")
local ItemPress = import(".Common.ItemPress")
local DressSelectControllerLayer = import(".DressSelectControllerLayer")
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local GBLua = import("Entity.GBLua")

--local HeroItem = import (".HeroItem.HeroItem");

function DressControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, DressControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = DressControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.DressControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function DressControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Dress/DressController"
    }, oncomplete)
end

function DressControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Dress",
        "DressController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    self.anim = self.transform:GetComponent("Animator")
    self.lists = {}

    self.tr_upRoot = self.transform:Find("Up")

    --标题栏货币
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self.Cur:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        nil,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false)
    )

    --标题
    -- local tr_p = self.tr_upRoot:Find("title/title1")
    -- local tr_g = self.tr_upRoot:Find("title/title2")
    -- local tr_d = self.tr_upRoot:Find("title/title3")
    -- self.title = TitleComponent:New(tr_p, tr_g, tr_d)

    self.backBtn = self.transform:Find("title/backBtn"):GetComponent("JButton")
    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    self.backHomeBtn = self.transform:Find("title/backHome"):GetComponent("JButton")
    self.backHomeBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.btn_info = self.transform:Find("title/RuleBtn"):GetComponent("JButton")
    self.btn_info:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleClick()
        end, true, false)
    )

    --左側菜单栏
    self.infoTags = {}
    self.infoTags_img = {}
    self.infoTags_img2 = {}

    local jbtn = nil
    local tags = {"dressLvUp", "dressEnhance", "dressAtr", "dressAffix"}
    for i = 1, 6 do
        jbtn = self.tr_upRoot:Find("menu/btns/Mask/List/TypeItems" .. i):GetComponent("JButton")
        table.insert(self.infoTags, jbtn)
        table.insert(self.infoTags_img, jbtn.transform:Find("select").gameObject)
        table.insert(self.infoTags_img2, jbtn.transform:Find("notselect").gameObject)
        if i >= 3 then
            SystemLock:New(jbtn.transform:Find("sysLock"), tags[i - 2], jbtn)
        end
    end

    self.infoTags[1]:SetOnClickLuaCallback(handler(self, self.onDescClick)) --描述
    self.infoTags[2]:SetOnClickLuaCallback(handler(self, self.onBgClick)) --背景
    self.infoTags[3]:SetOnClickLuaCallback(handler(self, self.onLvUpClick)) --升级
    self.infoTags[4]:SetOnClickLuaCallback(handler(self, self.onStarUpClick)) --升星
    self.infoTags[5]:SetOnClickLuaCallback(handler(self, self.onRefreshClick)) --属性
    self.infoTags[6]:SetOnClickLuaCallback(handler(self, self.onRefreshZClick)) --词缀

    --菜单
    self.go_desc = self.tr_upRoot:Find("Base").gameObject
    self.go_desc:SetActive(false)
    self.go_common = self.tr_upRoot:Find("Common").gameObject
    self.go_common:SetActive(false)
    self.go_bg = self.tr_upRoot:Find("Background").gameObject
    self.go_bg:SetActive(false)
    self.go_starUp = self.tr_upRoot:Find("StarUp").gameObject
    self.go_starUp:SetActive(false)
    self.particularGo = self.tr_upRoot:Find("particular").gameObject
    self.particularGo:SetActive(false)

    --英文版适配
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.point = self.tr_upRoot:Find("particular/point")
            self.point.transform.localPosition = Vector3(-133.1,56.2, 0)
        end
    end
    self.go_lvUp = self.tr_upRoot:Find("LvUp").gameObject
    self.go_lvUp:SetActive(false)
    self.go_refesh = self.tr_upRoot:Find("Refesh").gameObject
    self.go_refesh:SetActive(false)

    self.refreshAttrEff = self.go_refesh.transform:Find("effect").gameObject
    self.refreshAttrEff:SetActive(false)

    self.go_name = self.tr_upRoot:Find("name").gameObject
    self.go_name:SetActive(false)
    self.go_refeshCZ = self.tr_upRoot:Find("RefeshCZ").gameObject
    self.go_refeshCZ:SetActive(false)

    self.refreshCZEff = self.go_refeshCZ.transform:Find("effect").gameObject
    self.refreshCZEff:SetActive(false)

    self.particularGo.transform:Find("goBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.jumpToDorm))

    self.go_attrs = self.tr_upRoot:Find("Common/attrs").gameObject
    --预览下个等级的属性
    self.go_attrsLv = self.tr_upRoot:Find("Common/attrNextLv").gameObject
    --预览下个星级的属性
    self.go_attrsUp = self.tr_upRoot:Find("Common/attrUp").gameObject

    self.Icon = self.tr_upRoot:Find("Refesh/icon"):GetComponent("Image")

    --通用
    self.img_Rarity = self.go_common.transform:Find("Rarity"):GetComponent("Image")
    self.img_Rarity2 = self.go_refesh.transform:Find("Rarity"):GetComponent("Image")
    self.img_Rarity3 = self.go_refeshCZ.transform:Find("rate/Rarity"):GetComponent("Image")

    self.img_card = self.tr_upRoot:Find("lizhuang"):GetComponent("Image")

    self.btn_L_Arr = self.tr_upRoot:Find("lizhuang/L_Arrow"):GetComponent("JButton")
    self.btn_R_Arr = self.tr_upRoot:Find("lizhuang/R_Arrow"):GetComponent("JButton")
    self.btn_L_Arr:SetOnClickLuaCallback(handler(self, self.OnLBtnClick))
    self.btn_R_Arr:SetOnClickLuaCallback(handler(self, self.OnRBtnClick))

    self.passivebtn = self.transform:Find("Up/Base/showbtn"):GetComponent("JButton")
    self.tr_passive = self.transform:Find("Up/passives").gameObject
    self.passivebtn:SetOnLongPressDownLuaCallback(handler(self, self.OnPassiveBtnLongpress))
    self.passivebtn:SetOnLongPressUpCallback(handler(self, self.OnPassiveBtnUp))

    self.name = self.tr_upRoot:Find("name/name"):GetComponent("Text")
    self.lv = self.tr_upRoot:Find("Common/Lv"):GetComponent("Text")
    self.lv2 = self.tr_upRoot:Find("Refesh/Lv"):GetComponent("Text")
    self.lv3 = self.go_refeshCZ.transform:Find("exp/Lv"):GetComponent("Text")
    self.maxLv = self.tr_upRoot:Find("Common/maxLv"):GetComponent("Text")

    self.rect_exp = self.tr_upRoot:Find("Common/expBg/cover"):GetComponent("RectTransform")
    self.rect_exp_2 = self.tr_upRoot:Find("Refesh/expBg/cover"):GetComponent("RectTransform")
    self.rect_exp_3 = self.tr_upRoot:Find("RefeshCZ/exp/expBg/cover"):GetComponent("RectTransform")
    self.rect_exp2 = self.tr_upRoot:Find("Common/expBg/cover1"):GetComponent("RectTransform")
    self.rect_exp2_2 = self.tr_upRoot:Find("Refesh/expBg/cover1"):GetComponent("RectTransform")
    self.rect_exp3_2 = self.tr_upRoot:Find("RefeshCZ/exp/expBg/cover1"):GetComponent("RectTransform")
    self.img_exp_cover = self.tr_upRoot:Find("Common/expBg/expBgCover"):GetComponent("Image")
    self.img_exp_cover_2 = self.tr_upRoot:Find("Refesh/expBg/expBgCover"):GetComponent("Image")
    self.img_exp_cover_3 = self.tr_upRoot:Find("RefeshCZ/exp/expBg/expBgCover"):GetComponent("Image")
    self.exp_maxW = self.rect_exp.sizeDelta.x
    self.exp_maxW2 = self.rect_exp_2.sizeDelta.x
    self.exp_maxW3 = self.rect_exp_2.sizeDelta.x

    self.tex_attrs = {}
    local attr_num = nil
    local tr = nil
    for i = 1, 4 do
        tr = self.tr_upRoot:Find(string.format("Common/attrs/attr%d", i))
        attr_num = AttrItemSimple:New(tr.gameObject)
        table.insert(self.tex_attrs, attr_num)
    end
    self.tex_attrLv = {}
    local attrLv_num = nil
    local lvtr = nil
    for i = 1, 4 do
        lvtr = self.tr_upRoot:Find(string.format("Common/attrNextLv/attr%d", i))
        attrLv_num = AttrItemSimple:New(lvtr.gameObject)
        table.insert(self.tex_attrLv, attrLv_num)
    end

    self.tex_attrUP = {}
    local attrUp_num = nil
    local uptr = nil
    for i = 1, 4 do
        uptr = self.tr_upRoot:Find(string.format("Common/attrUp/attr%d", i))
        attrUp_num = AttrItemSimple:New(uptr.gameObject)
        table.insert(self.tex_attrUP, attrUp_num)
    end

    self.img_stars = {}
    self.img_stars2 = {}
    self.img_stars3 = {}
    local star = nil
    local star2 = nil
    local star3 = nil
    for i = 0, 5 do
        star = self.tr_upRoot:Find(string.format("Common/rate/star (%d)", i)):GetComponent("Image")
        star2 = self.tr_upRoot:Find(string.format("Refesh/rate/star (%d)", i)):GetComponent("Image")
        star3 = self.go_refeshCZ.transform:Find(string.format("rate/rate (1)/star (%d)", i)):GetComponent("Image")
        table.insert(self.img_stars, star)
        table.insert(self.img_stars2, star2)
        table.insert(self.img_stars3, star3)
    end

    --通用 end

    --升级
    self.btn_lvUp = self.tr_upRoot:Find("LvUp/lvUpBtn"):GetComponent("JButton")
    self.btn_lvUp:SetOnClickLuaCallback(handler(self, self.OnLvUpBtnClick))

    self.lv_jinbi_use_num = self.tr_upRoot:Find("LvUp/num1"):GetComponent("Text")
    self.lv_jinbi_max_num = self.tr_upRoot:Find("LvUp/num2"):GetComponent("Text")

    self.lv_Now = self.tr_upRoot:Find("LvUp/Lv2"):GetComponent("Text")

    self.addLv = self.tr_upRoot:Find("LvUp/addBtn"):GetComponent("JButton")
    self.delLv = self.tr_upRoot:Find("LvUp/delBtn"):GetComponent("JButton")

    self.addLv:SetOnPressDownLuaCallback(handler(self, self.OnAddLvBtnClick))
    self.addLv:SetOnLongPressDownLuaCallback(handler(self, self.OnAddLvBtnClick))

    self.delLv:SetOnPressDownLuaCallback(handler(self, self.OnDelLvBtnClick))
    self.delLv:SetOnLongPressDownLuaCallback(handler(self, self.OnDelLvBtnClick))
    --升级end

    --升星
    self.btn_starUp = self.tr_upRoot:Find("StarUp/starUpBtn"):GetComponent("JButton")
    self.btn_starUp:SetOnClickLuaCallback(handler(self, self.OnStarUpBtnClick))
    self.go_max = self.tr_upRoot:Find("StarUp/max").gameObject
    self.go_max:SetActive(false)

    self.go_shengxing_eff = self.tr_upRoot:Find("StarUp/shengxingchangtai_eff").gameObject

    self.go_shengxing_chenggong_eff = self.tr_upRoot:Find("StarUp/shengxing_eff").gameObject
    local btn = self.go_shengxing_chenggong_eff.transform:Find("cover"):GetComponent("JButton")
    btn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.go_shengxing_chenggong_eff:SetActive(false)
        end, true, false)
    )
    self.go_shengxing_chenggong_eff:SetActive(false)

    self.goStarupEff = self.tr_upRoot:Find("StarUp/starUpEff").gameObject
    self.goStarupEff:SetActive(false)

    --升星end

    --词缀
    self.tex_attrs_refesh = {}

    for i = 1, 4 do
        local tr = self.tr_upRoot:Find(string.format("Refesh/attr%d", i))
        attr_num = AttrItemRefresh:New(tr.gameObject, self)
        table.insert(self.tex_attrs_refesh, attr_num)
    end

    self.tex_fenchen_use_num = self.tr_upRoot:Find("Refesh/num1"):GetComponent("Text")
    self.tex_fenchen_max_num = self.tr_upRoot:Find("Refesh/num2"):GetComponent("Text")
    self.tex_jinbi_use_num = self.tr_upRoot:Find("Refesh/num3"):GetComponent("Text")

    self.btn_refesh = self.tr_upRoot:Find("Refesh/refeshBtn"):GetComponent("JButton")
    self.btn_refesh:SetOnClickLuaCallback(handler(self, self.OnRefeshBtnClick))
    self.refreshAttrBtnGo = self.btn_refesh.gameObject
    self.AttrLock = self.tr_upRoot:Find("Refesh/lock").gameObject
    self.attrCondtion = self.tr_upRoot:Find("Refesh/condtion").gameObject

    self.greyMat = self.btn_refesh.transform:Find("starUpBtn"):GetComponent("Image").material
    self.refreshBtnImg = self.btn_refesh.transform:Find("starUpBtn/bg"):GetComponent("Image")

    local tr = self.go_refeshCZ.transform:Find("StarUpItem")
    self.CZitem = StarUpItem:New(tr, self)
    self.rfeshCZBtn = self.go_refeshCZ.transform:Find("lvUpBtn"):GetComponent("JButton")
    self.rfeshCZBtn:SetOnClickLuaCallback(handler(self, self.OnRefeshCZBtnClick))
    self.refreshCZBtnGo = self.rfeshCZBtn.gameObject
    self.CZLock = self.go_refeshCZ.transform:Find("lock").gameObject
    self.CZCondtion = self.go_refeshCZ.transform:Find("CZ/condtion").gameObject

    self.havenum = self.go_refeshCZ.transform:Find("num2"):GetComponent("Text")
    self.costnum = self.go_refeshCZ.transform:Find("num1"):GetComponent("Text")

    self.maxLv2 = self.tr_upRoot:Find("Refesh/maxLv"):GetComponent("Text")
    self.maxLv3 = self.tr_upRoot:Find("RefeshCZ/exp/maxLv"):GetComponent("Text")
    --词缀end

    --BUFF
    self.bufflists = {}
    local bs = nil
    local tr = nil
    for i = 0, self.tr_passive.transform.childCount - 1 do
        tr = self.tr_passive.transform:GetChild(i)
        bs = CardBuff:New(tr)
        bs.gameObject:SetActive(false)
        table.insert(self.bufflists, bs)
    end
    bs = nil
    tr = nil

    self.skipBtn = self.tr_upRoot:Find("LvUp/SkipBtn"):GetComponent("JButton")
    -- skipBtn:SetOnClickLuaCallback(handler(self, self.OnSkipClick));

    self.LvUpEff_go = self.tr_upRoot:Find("LvUp/nengliangcao1").gameObject

    self.shengji_eff = self.tr_upRoot:Find("LvUp/shengji_eff").gameObject
    self.shengji_eff:SetActive(false)

    self.lizhuang_eff = self.transform:Find("lizhuang_eff").gameObject
    self.lizhuang_eff:SetActive(false)

    tr = self.tr_upRoot:Find("Base/BdItem1")
    self.bd1 = BdItemSimple:New(tr)
    tr = self.tr_upRoot:Find("Base/BdItem2")
    self.bd2 = BdItemSimple:New(tr)
    tr = self.tr_upRoot:Find("RefeshCZ/CZ/BdItem1")
    self.bd3 = BdItemSimple:New(tr)

    self.tex_info = self.tr_upRoot:Find("Background/bg/bottom/ph/List/Mask/List/info/bginfo"):GetComponent("Text")

    self.tr_starUpItemsRoot = self.tr_upRoot:Find("StarUp/grid").transform
    tr = self.tr_starUpItemsRoot:Find("StarUpDress")
    self.starUpDress =
        StarUpDress:New(
        tr,
        AsyncUI.action(function()
            -- body
            self:OnShowDressClick()
        end, true, false)
    )
    self.go_starUpItem = self.tr_starUpItemsRoot:Find("StarUpItem").gameObject
    local go = LuaGameObject:New(self.go_starUpItem)
    local compnent1 = StarUpItem:New(self.go_starUpItem.transform, self)
    local compnent2 = ItemPress:New(self.go_starUpItem.transform)
    go:AddLuaComponent("StarUpItem", compnent1)
    go:AddLuaComponent("ItemPress", compnent2)
    self.starUpItems = {}
    table.insert(self.starUpItems, go)
    go:SetActive(false)
    for i = 1, 4 do
        go = LuaGameObject:New(self.go_starUpItem, true)
        go.transform:SetParent(self.tr_starUpItemsRoot, false)
        go.transform.localScale = Vector3(0.7, 0.7, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        go:SetActive(false)
        compnent1 = StarUpItem:New(go.transform, self)
        --compnent2 = ItemPress:New(go.transform)
        go:AddLuaComponent("StarUpItem", compnent1)
        --go:AddLuaComponent("ItemPress", compnent2)
        table.insert(self.starUpItems, go)
    end
    go = nil
    compnent1 = nil
    compnent2 = nil

    -- self.tr_upRoot:Find("title/title2/add"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.AddJinbi;
    -- self.tr_upRoot:Find("title/title3/add"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.AddZuanshi;

    --角色锁按钮
    self.lockBtn = self.transform:Find("Up/name/lockBtn"):GetComponent("JButton")
    self.lockBtn:SetOnClickLuaCallback(handler(self, self.OnLockBtnClick))
    self.lockicon = self.transform:Find("Up/name/lockBtn/lock"):GetComponent("Image")
    self.lockBtnbg = self.transform:Find("Up/name/lockBtn/bluebg"):GetComponent("Image")
    self.lockBtnbg.gameObject:SetActive(false)
    self.name2 = self.transform:Find("Up/name/lockBtn/name"):GetComponent("Text")

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_lockBtnbg = self.transform:Find("Up/name/lockBtn/bluebg")
            self.tr_lockicon = self.transform:Find("Up/name/lockBtn/lock")
            self.tr_lockName = self.transform:Find("Up/name/lockBtn/name")
            --self.tr_Name = self.transform:Find("Up/name")
            self.rect_lockBtnbg = self.transform:Find("Up/name/lockBtn/bluebg"):GetComponent("RectTransform")
            self.tr_lockBtnbg.transform.localPosition = Vector3(-159.7,-0.2,0)
            self.tr_lockicon.transform.localPosition = Vector3(1,-2.3,0)
            self.tr_lockName.transform.localPosition = Vector3(-185.6,1,0)
            self.rect_lockBtnbg.sizeDelta = Vector2(459.9,83.4)
        end
    end

    self:Show(true)

    return self

end

function DressControllerLayer:OnShowDressClick()
    return AsyncUI.run(function()
    -- body
    local dr =
        AsyncUI.new(DressSelectControllerLayer, getRootPos(), AsyncUI.action(function()
            -- body
        end, true, false), AsyncUI.action(function()
            -- body
        end, true, false))
    dr:LoadSameNameDress(self.starUpDress, self.DInfo)

    end)
end

function DressControllerLayer:OnStarUpBtnClick()
    local dressJo = DressConfig.instance():getDressById(self.DInfo.did)

    --专属纪年无法强化
    if dressJo.p1_type == 2 or dressJo.p2_type == 2 then
        PopBox:ShowPopID(20112)
        return
    end

    if not self.CanCheck then
        return
    end

    if self.DInfo.star == 6 then
        PopBox:ShowPopID(20032)
        return
    end

    local its = {}
    local canSendReq = true
    for k, v in ipairs(self.starUpItems) do
        if v.gameObject.activeSelf and not v:GetLuaComponent("StarUpItem"):IsHaveEnoughItem() then
            canSendReq = false
            break
        end
    end

    if self.starUpDress:IsHaveItem() then
        table.insert(its, self.starUpDress.DInfo.id)
    end

    if #its > 0 and canSendReq then
        self.CanCheck = false
        self.go_shengxing_chenggong_eff:SetActive(false)
        self.go_shengxing_chenggong_eff:SetActive(true)
        self.go_shengxing_chenggong_eff.transform.position = self.img_stars[self.DInfo.star + 1].transform.position

        self.goStarupEff:SetActive(false)
        self.goStarupEff:SetActive(true)

        local onloading = AsyncUI.action(function()
        end, true, false)

        local onsuccess = AsyncUI.action(function()
            local useId = its[1]
            for k, v in pairs(self.lists) do
                if v and v ~= -1 and v.id == useId then
                    self.lists[k] = -1
                    break
                end
            end
            useId = nil
            self:onStarUpSuccess()
        end, true, false)

        local onfaild = AsyncUI.action(function()
            self.CanCheck = true
        end, true, false)

        local pms = {
            id = self.DInfo.id,
            useId = its[1]
        }

        -- 如果强化材料（纪年）有等级
        local lv = self.starUpDress.DInfo.lv
        local star = self.starUpDress.DInfo.star

        if lv > 1 or star > 1 then
            PopTalkBox:ShowContent(
                10045,
                AsyncUI.action(function()
                    -- body
                    self.CanCheck = false
                    GBLua.Instance():upgradeDressStar(onloading, onsuccess, onfaild, pms)
                end, true, false)
            )
            self.CanCheck = true
        else
            GBLua.Instance():upgradeDressStar(onloading, onsuccess, onfaild, pms)
        end
    else
        PopBox:ShowPopID(20033)
    end
end

function DressControllerLayer:onStarUpSuccess()
    self.go_shengxing_eff:SetActive(false)

    local waitTime = 2
    if self.tw1 then
        self.tw1:Kill()
    end
    self.tw1 =
        self.transform:DOScaleZ(1, 0):SetDelay(waitTime):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.go_shengxing_chenggong_eff:SetActive(false)
                self.goStarupEff:SetActive(false)
                self:RefeshInfo()
                -- PopTalkBox:SetAttrR(self.tex_attrs)
                -- PopTalkBox:SetStarR(self.DInfo.star, true)
                -- PopTalkBox:ShowContentTitle(
                --     10018,
                --     3,
                --     function()
                --         self:SetL_Info()
                --         --刷新
                --         self.CanCheck = true
                --         self:RefeshStarUpItems()
                --         PopTalkBox:SetStarL(self.DInfo.star, true)
                --         if self.DInfo.star >= MaxDressStar then
                --             self.go_attrsUp:SetActive(false)
                --             self.go_attrs:SetActive(true)
                --         else
                --             self.go_attrsUp:SetActive(true)
                --             self.go_attrs:SetActive(false)
                --         end
                --     end,
                --     false
                -- )
            end, true, false)
        )
    )

    self.CanCheck = true
    self:RefeshStarUpItems()
    -- PopTalkBox:SetStarL(self.DInfo.star, true)
    if self.DInfo.star >= MaxDressStar then
        self.go_attrsUp:SetActive(false)
        self.go_attrs:SetActive(true)
    else
        self.go_attrsUp:SetActive(true)
        self.go_attrs:SetActive(false)
    end
end

function DressControllerLayer:OnLvUpBtnClick()
    if self.lvUp_price > GBLua.Instance():getGold() then
        PopBox:ShowPopID(20031)
        return
    end

    self.AddLv = self.aim_lv - self.DInfo.lv

    if self.AddLv <= 0 and self.aim_lv >= self.lvLimit then
        PopBox:ShowPopID(20030)
        return
    end

    if self.AddLv <= 0 then
        PopBox:ShowPopID(20029)
        return
    end

    self.shengji_eff:SetActive(false)

    local pms = {
        id = self.DInfo.id,
        aimLv = self.aim_lv
    }

    local onloading = AsyncUI.action(function()
    end, true, false)

    local onfaild = AsyncUI.action(function()
    end, true, false)

    local onsuccess = AsyncUI.action(function()
        self:OnSkipClick()
    end, true, false)
    GBLua.Instance():upgradeDressLv(onloading, onsuccess, onfaild, pms)
end

function DressControllerLayer:OnSkipClick()
    self.shengji_eff:SetActive(false)
    self.shengji_eff:SetActive(true)
    --self.lv.text = self.aim_lv

    -- self.lv2.text = self.aim_lv
    self.rect_exp2.sizeDelta = Vector2(0, 0)

    self:RefeshInfo()
    -- local attrTag = {"hp", "atk", "def1", "def2"}

    -- self.tex_attrs[1]:SetAttr("hp", self.DInfo:GetProp("hp"), nil)
    -- self.tex_attrs[2]:SetAttr("atk", self.DInfo:GetProp("atk"), nil)
    -- self.tex_attrs[3]:SetAttr("def1", self.DInfo:GetProp("def1"), nil)
    -- self.tex_attrs[4]:SetAttr("def2", self.DInfo:GetProp("def2"), nil)

    -- for i = 1, 4 do
    --     self.tex_attrLv[i]:SetAttr(attrTag[i], self.DInfo:GetProp("hp"))
    -- end

    -- self.tex_attrs[1]:SetAdd(0)
    -- self.tex_attrs[2]:SetAdd(0)
    -- self.tex_attrs[3]:SetAdd(0)
    -- self.tex_attrs[4]:SetAdd(0)

    -- PopTalkBox:SetAttrR(self.tex_attrs)
    -- PopTalkBox:SetLvR(self.aim_lv)
    -- PopTalkBox:SetExpR(0)
    -- PopTalkBox:ShowContentTitle(
    --     10017,
    --     2,
    --     function()
    --         self:RefeshInfo()
    --         self:SetL_Info()
    --         --自动往上升一级
    --     end,
    --     false
    -- )

    self:autoClickAddBtn()
    if self.DInfo.lv == self.lvLimit then
        self.go_attrsLv:SetActive(false)
        self.go_attrs:SetActive(true)
    end
    self.skipBtn.gameObject:SetActive(false)
end

function DressControllerLayer:AfterDressLvUPReq()
    self.img_exp_cover.fillAmount = 1
    self.img_exp_cover_2.fillAmount = 1
    self.img_exp_cover_3.fillAmount = 1

    self.rect_exp.sizeDelta = Vector2(0, self.rect_exp.sizeDelta.y)
    self.rect_exp2.sizeDelta = Vector2(0, self.rect_exp.sizeDelta.y)
    self.rect_exp_2.sizeDelta = Vector2(0, self.rect_exp_2.sizeDelta.y)
    self.rect_exp2_2.sizeDelta = Vector2(0, self.rect_exp_2.sizeDelta.y)
    self.rect_exp_3.sizeDelta = Vector2(0, self.rect_exp_3.sizeDelta.y)
    self.rect_exp3_2.sizeDelta = Vector2(0, self.rect_exp_3.sizeDelta.y)

    local lv = tonumber(self.DInfo.lv)
    self.AddLv = self.aim_lv - lv

    local perTime = 0.2
    self.waitTime = 0

    for k, v in ipairs(self.tws) do
        v:Kill()
    end

    local tw = nil
    if self.AddLv == 0 then
        self:ShootLvUpEff()

        tw = self.img_exp_cover_3:DOFillAmount(0, perTime)
        tw = self.img_exp_cover_2:DOFillAmount(0, perTime)
        tw = self.img_exp_cover:DOFillAmount(0, perTime)

        table.insert(self.tws, tw)

        self.waitTime = self.waitTime + 1
    elseif self.AddLv == 1 then
        self:ShootLvUpEff()

        tw =
            self.img_exp_cover:DOFillAmount(0, perTime):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_exp_cover.fillAmount = 1
                    self.img_exp_cover_2.fillAmount = 1
                    self.img_exp_cover_3.fillAmount = 1

                    self:ShootLvUpEff()

                    lv = lv + 1
                    --self.lv.text = lv
                    -- self.lv2.text = lv
                end, true, false)
            )
        )
        table.insert(self.tws, tw)

        self.waitTime = self.waitTime + perTime

        tw = self.img_exp_cover_3:DOFillAmount(0, perTime):SetDelay(self.waitTime)
        tw = self.img_exp_cover_2:DOFillAmount(0, perTime):SetDelay(self.waitTime)
        tw = self.img_exp_cover:DOFillAmount(0, perTime):SetDelay(self.waitTime)

        table.insert(self.tws, tw)

        self.waitTime = self.waitTime + 1
    else
        --self.lvself.lv.text = ""
        -- self.lv2.text = ""

        self:ShootLvUpEff()

        tw =
            self.img_exp_cover:DOFillAmount(0, perTime):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    lv = lv + 1
                    --self.lv.text = lv
                    -- self.lv2.text = lv

                    self.img_exp_cover.fillAmount = 1
                    self.img_exp_cover_2.fillAmount = 1
                    self.img_exp_cover_3.fillAmount = 1

                    self:ShootLvUpEff()
                end, true, false)
            )
        )

        table.insert(self.tws, tw)
        self.waitTime = self.waitTime + perTime

        for i = 0, self.AddLv - 2 do
            tw =
                self.img_exp_cover:DOFillAmount(0, perTime):SetDelay(self.waitTime):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.img_exp_cover.fillAmount = 1
                        self.img_exp_cover_2.fillAmount = 1
                        self.img_exp_cover_3.fillAmount = 1

                        self:ShootLvUpEff()

                        lv = lv + 1
                        --self.lv.text = lv
                        -- self.lv2.text = lv
                    end, true, false)
                )
            )

            table.insert(self.tws, tw)

            self.waitTime = self.waitTime + perTime
        end

        tw = self.img_exp_cover_3:DOFillAmount(0, perTime):SetDelay(self.waitTime)
        tw = self.img_exp_cover_2:DOFillAmount(0, perTime):SetDelay(self.waitTime)
        tw = self.img_exp_cover:DOFillAmount(0, perTime):SetDelay(self.waitTime)

        table.insert(self.tws, tw)

        self.waitTime = self.waitTime + 1
    end
end

function DressControllerLayer:ShootLvUpEff()
    --self.LvUpEff_go:GetComponent("ParticleSystem"):Play()
end

function DressControllerLayer:setAimLv(num)
    self.aim_lv = self.aim_lv + num
    if self.aim_lv < self.DInfo.lv then
        self.aim_lv = self.DInfo.lv
    elseif self.aim_lv > self.lvLimit then
        self.aim_lv = self.lvLimit
    end
    local addLv = self.aim_lv - self.DInfo.lv
    self.btn_lvUp.enabled = addLv > 0
end

function DressControllerLayer:OnDelLvBtnClick()
    if self.aim_lv == self.DInfo.lv then
        -- print("can't below old lv")
        self.shengji_eff:SetActive(false)
        return
    end

    self:setAimLv(-1)
    local add_Lv = self.aim_lv - self.DInfo.lv
    local gbl = GBLua.Instance()

    -- local hp1 = self.DInfo:GetProp("hp", add_Lv, 0)
    -- local hp2 = self.DInfo:GetProp("hp")

    -- local add_hp = self.DInfo:GetProp("hp", add_Lv, 0) - self.DInfo:GetProp("hp")
    -- local add_atk = self.DInfo:GetProp("atk", add_Lv, 0) - self.DInfo:GetProp("atk")
    -- local add_def1 = self.DInfo:GetProp("def1", add_Lv, 0) - self.DInfo:GetProp("def1")
    -- local add_def2 = self.DInfo:GetProp("def2", add_Lv, 0) - self.DInfo:GetProp("def2")

    self.tex_attrs[1]:SetAdd(add_hp)
    self.tex_attrs[2]:SetAdd(add_atk)
    self.tex_attrs[3]:SetAdd(add_def1)
    self.tex_attrs[4]:SetAdd(add_def2)

    if add_Lv ~= 0 then
        self.tex_attrLv[1]:SetAttrUp("hp", self.DInfo:GetNextLvProp("hp", add_Lv))
        self.tex_attrLv[2]:SetAttrUp("atk", self.DInfo:GetNextLvProp("atk", add_Lv))
        self.tex_attrLv[3]:SetAttrUp("def1", self.DInfo:GetNextLvProp("def1", add_Lv))
        self.tex_attrLv[4]:SetAttrUp("def2", self.DInfo:GetNextLvProp("def2", add_Lv))
    else
        self.tex_attrLv[1]:ShowAdd(false)
        self.tex_attrLv[2]:ShowAdd(false)
        self.tex_attrLv[3]:ShowAdd(false)
        self.tex_attrLv[4]:ShowAdd(false)
    end

    self:CalcLvUpJibbi(self.DInfo.lv, self.aim_lv)

    self:AfterDressLvUPReq()
end

function DressControllerLayer:autoClickAddBtn()
    local nextCost = self:calcLvUpCost(self.DInfo.lv, self.DInfo.lv + 1)
    local goldNow = GBIns:getGold()
    if nextCost > goldNow then
        return
    else
        self:OnAddLvBtnClick()
    end
end

function DressControllerLayer:OnAddLvBtnClick()
    if not self.go_lvUp.activeSelf then
        return
    end

    if self.aim_lv >= self.lvLimit then
        -- print("can't beyond user's level")
        self.shengji_eff:SetActive(false)
        return
    end
    --max lv
    if self.aim_lv == DressConfig.instance():getLvUpCount() then
        -- print("had up to the max level")
        self.shengji_eff:SetActive(false)
        return
    end

    local nextCost = self:calcLvUpCost(self.DInfo.lv, self.aim_lv + 1)
    local goldNow = GBIns:getGold()
    if nextCost > goldNow then
        PopBox:ShowPopID(20031)
        return
    end

    self:setAimLv(1)
    local add_Lv = self.aim_lv - self.DInfo.lv
    -- local add_hp = self.DInfo:GetProp("hp", add_Lv, 0) - self.DInfo:GetProp("hp")
    -- local add_atk = self.DInfo:GetProp("atk", add_Lv, 0) - self.DInfo:GetProp("atk")
    -- local add_def1 = self.DInfo:GetProp("def1", add_Lv, 0) - self.DInfo:GetProp("def1")
    -- local add_def2 = self.DInfo:GetProp("def2", add_Lv, 0) - self.DInfo:GetProp("def2")

    -- self.tex_attrs[1]:SetAdd(add_hp)
    -- self.tex_attrs[2]:SetAdd(add_atk)
    -- self.tex_attrs[3]:SetAdd(add_def1)
    -- self.tex_attrs[4]:SetAdd(add_def2)

    self.tex_attrLv[1]:SetAttrUp("hp", self.DInfo:GetNextLvProp("hp", add_Lv))
    self.tex_attrLv[2]:SetAttrUp("atk", self.DInfo:GetNextLvProp("atk", add_Lv))
    self.tex_attrLv[3]:SetAttrUp("def1", self.DInfo:GetNextLvProp("def1", add_Lv))
    self.tex_attrLv[4]:SetAttrUp("def2", self.DInfo:GetNextLvProp("def2", add_Lv))

    self:CalcLvUpJibbi(self.DInfo.lv, self.aim_lv)

    self:AfterDressLvUPReq()
end

function DressControllerLayer:OnPassiveBtnLongpress()
    self.tr_passive:SetActive(true)
end

function DressControllerLayer:OnPassiveBtnUp()
    self.tr_passive:SetActive(false)
end

function DressControllerLayer:OnRBtnClick()
    self.anim:SetInteger("state", 0)
    self.anim:SetTrigger("change")
    self.anim.enabled = false
    self.anim:Update(0)
    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end
    self.coroutine =
        coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.step(1) then return end
            self.anim.enabled = true
        end, true, false),
        self.transform
    )

    local dinfo = nil
    for i, v in ipairs(self.lists) do
        if v and v ~= -1 and self.DInfo.id == v.id then
            repeat
                if i == #self.lists then
                    i = 1
                else
                    i = i + 1
                end
                self.DInfo = self.lists[i]
            until self.DInfo ~= -1
            break
        end
    end

    dinfo = self.DInfo

    if dinfo then
        self:resetTexAttrRefesh()

        self:ShowInfo(self.lists, dinfo, self.DressIndex)
        self:SetL_Info()

        self:RefeshStarUpItems()

        --自动往上升一级
        self:autoClickAddBtn()
    else
        self:OnRBtnClick()
    end
end

function DressControllerLayer:OnLBtnClick()
    self.anim:SetInteger("state", 0)
    self.anim:SetTrigger("change")
    self.anim.enabled = false
    self.anim:Update(0)
    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end
    self.coroutine =
        coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.step(1) then return end
            self.anim.enabled = true
        end, true, false),
        self.transform
    )

    local dinfo = nil
    for i, v in ipairs(self.lists) do
        if v and v ~= -1 and self.DInfo.id == v.id then
            repeat
                if i <= 1 then
                    i = #self.lists
                else
                    i = i - 1
                end
                self.DInfo = self.lists[i]
            until self.DInfo ~= -1
            break
        end
    end

    dinfo = self.DInfo

    if dinfo then
        self:resetTexAttrRefesh()

        self:ShowInfo(self.lists, dinfo, self.DressIndex)
        self:SetL_Info()
        self:RefeshStarUpItems()

        --自动往上升一级
        self:autoClickAddBtn()
    else
        self:OnLBtnClick()
    end
end

function DressControllerLayer:SetL_Info()
    PopTalkBox:SetAttrL(self.tex_attrs)
    PopTalkBox:SetLvL(self.DInfo.lv)
    PopTalkBox:SetExpL(0)
    PopTalkBox:SetAttrL(self.tex_attrs)
    PopTalkBox:SetStarL(self.DInfo.star, true)
    PopTalkBox:SetRarity(self.img_Rarity.sprite)

    PopTalkBox:SetRefeshL(self.tex_attrs_refesh)
end

function DressControllerLayer:RefeshStarUpItems()
    for k, v in ipairs(self.starUpItems) do
        v:SetActive(false)
    end

    if self.DInfo.star < MaxDressStar then
        local starUpJo = StarUpDressConfig.instance():getCfgById(self.DInfo.star)
        self.btn_starUp.gameObject:SetActive(true)
        self.go_max:SetActive(false)

        if self.go_starUp.activeSelf then
        -- local add_hp = self.DInfo:GetProp("hp", 0, 1) - self.DInfo:GetProp("hp")
        -- local add_atk = self.DInfo:GetProp("atk", 0, 1) - self.DInfo:GetProp("atk")
        -- local add_def1 = self.DInfo:GetProp("def1", 0, 1) - self.DInfo:GetProp("def1")
        -- local add_def2 = self.DInfo:GetProp("def2", 0, 1) - self.DInfo:GetProp("def2")

        -- if add_hp > 0 then
        --     self.tex_attrs[1]:SetAdd(add_hp)
        -- end
        -- if add_atk > 0 then
        --     self.tex_attrs[2]:SetAdd(add_atk)
        -- end
        -- if add_def1 > 0 then
        --     self.tex_attrs[3]:SetAdd(add_def1)
        -- end
        -- if add_def2 > 0 then
        --     self.tex_attrs[4]:SetAdd(add_def2)
        -- end
        end

        local starUpNeedItems = StarUpDressConfig.instance():getNeedItems(self.DInfo.star)
        for k, v in ipairs(starUpNeedItems) do
            local item = ItemDic.instance():getItemCfgWithId(v.ItemID)
            local psi = self.starUpItems[k]:GetLuaComponent("StarUpItem")
            local go = self.starUpItems[k]
            go:SetActive(true)

            local ifs = self.starUpItems[k]:GetLuaComponent("ItemPress")
            ifs.ItemID = v.ItemID

            psi:SetItem(item)

            psi:SetNum(GBLua.Instance():getItemCountById(v.ItemID), v.Count)
        end

        self.starUpDress.gameObject:SetActive(true)
        self.starUpDress:SetNull(self.DInfo)
    else
        self.btn_starUp.gameObject:SetActive(false)
        self.go_max:SetActive(true)
        self.starUpDress.gameObject:SetActive(false)
    end
end

function DressControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        --self:RefeshHero();
        self.btn_L_Arr.gameObject:SetActive(true)
        self.btn_R_Arr.gameObject:SetActive(true) --(not GachaController.Instance.gameObject.activeSelf);

        self.anim:SetInteger("state", 1)
        self.anim.enabled = false
        self.anim:Update(0)
        if self.coroutine2 ~= nil then
            coroutine.stop(self.coroutine2)
            self.coroutine2 = nil
        end
        self.coroutine2 =
            coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.step(1) then return end
                self.anim.enabled = true
            end, true, false),
            self.transform
        )

        self.skipBtn.gameObject:SetActive(false)
        self.Cur:RefeshTitle()

        self.Icon.sprite = DD.SkillAtlas:get_Item("jiyisuipian")

        self.backHomeBtn.gameObject:SetActive(true)

        self.infoTags[2].gameObject:SetActive(false)
    else
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.coroutine = nil
        end
        if self.coroutine2 ~= nil then
            coroutine.stop(self.coroutine2)
            self.coroutine2 = nil
        end
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function DressControllerLayer:resetTexAttrRefesh()
    self.tex_attrs_refesh[1]:SetLock(false)
    self.tex_attrs_refesh[2]:SetLock(false)
    self.tex_attrs_refesh[3]:SetLock(false)
    self.tex_attrs_refesh[4]:SetLock(false)

    self.tex_fenchen_max_num.text = GBIns:getFenchen()
    self.refesh_price = DressConfig.instance():getAttrPriceByLockNum(0).price
    self.tex_fenchen_use_num.text = self.refesh_price
end

function DressControllerLayer:ShowInfo(dressitems, dInfo, index)
    self.lists = dressitems
    self.DInfo = dInfo
    self.DressIndex = index or 0

    self:RefeshInfo()
end

function DressControllerLayer:RefeshInfo()
    local dInfo = GBIns:getDressById(self.DInfo.id)
    self.DInfo = dInfo

    self.lvLimit = GBIns:getDressMaxLv(dInfo.id)
    self.maxLv.text = self.lvLimit
    self.maxLv2.text = self.lvLimit
    self.maxLv3.text = self.lvLimit

    self.particularGo:SetActive(false)

    local dressJo = DressConfig.instance():getDressById(dInfo.did)
    if (dressJo.p1_type == 2 or dressJo.p2_type == 2) then
        self.name2.gameObject:SetActive(true)
        self.lockBtnbg.gameObject:SetActive(true)
        self.lockicon.sprite = DD.Atlas["lock3"]
        self.lockicon:SetNativeSize()
        self.go_starUp:SetActive(false)
        self.particularGo:SetActive(self.inStarPanel)
    else
        self.go_starUp:SetActive(self.inStarPanel)
    end

    local attrUnlock = 3
    local CZUnlock = 5

    self.refreshAttrBtnGo:SetActive(self.DInfo.star >= DressAttrUnlock)
    self.AttrLock:SetActive(self.DInfo.star < DressAttrUnlock)
    self.attrCondtion:SetActive(self.DInfo.star < DressAttrUnlock)

    self.refreshCZBtnGo:SetActive(self.DInfo.star >= DressCZUnlock)
    self.CZLock:SetActive(self.DInfo.star < DressCZUnlock)
    self.CZCondtion:SetActive(self.DInfo.star < DressCZUnlock)

    self.tex_info.text = dressJo.desc

    self.lv.text = "Lv." .. self.DInfo.lv .. "/"
    self.lv2.text = "Lv." .. self.DInfo.lv .. "/"
    self.lv3.text = "Lv." .. self.DInfo.lv .. "/"

    self.aim_lv = self.DInfo.lv
    self:setAimLv(0)

    self:CalcLvUpJibbi(self.DInfo.lv, self.aim_lv)

    self:SetDressLock()

    self:Refeshbuff()

    self:RefeshCZItems()

    --被动
    self.bd1:Show(false)
    self.bd2:Show(false)
    self.bd3:Show(false)

    if dressJo.p1 and dressJo.p1 > 0 then
        self.bd1:Show(true)
        self.bd1:SetBd(dressJo.p1_type, dressJo.p1, dressJo.p1_cons)
    end

    if dressJo.p2 and dressJo.p2 > 0 then
        self.bd2:Show(true)
        self.bd3:Show(true)
        self.bd2:SetBd(dressJo.p2_type, dressJo.p2, dressJo.p2_cons)
        self.bd3:SetBd(dressJo.p2_type, dressJo.p2, dressJo.p2_cons)
    end

    if dInfo.affix > 0 then
        local aff = DressConfig.instance():getAffixById(dInfo.affix)
        if aff.skill > 0 then
            self.bd2:Show(true)
            self.bd3:Show(true)
            self.bd2:SetBd(1, aff.skill, 0, nil, dInfo.star >= DressCZUnlock)
            self.bd3:SetBd(1, aff.skill, 0, nil, dInfo.star >= DressCZUnlock)
        else
            self.bd2:Show(false)
            self.bd3:Show(false)
        end
    else
        self.bd2:Show(false)
        self.bd3:Show(false)
    end

    self.rect_exp.sizeDelta = Vector2(0, self.rect_exp.sizeDelta.y)
    self.rect_exp2.sizeDelta = Vector2(0, self.rect_exp.sizeDelta.y)
    self.rect_exp_2.sizeDelta = Vector2(0, self.rect_exp_2.sizeDelta.y)
    self.rect_exp2_2.sizeDelta = Vector2(0, self.rect_exp_2.sizeDelta.y)
    self.rect_exp_3.sizeDelta = Vector2(0, self.rect_exp_3.sizeDelta.y)
    self.rect_exp3_2.sizeDelta = Vector2(0, self.rect_exp_3.sizeDelta.y)

    self.img_exp_cover.fillAmount = 0
    self.img_exp_cover_2.fillAmount = 0
    self.img_exp_cover_3.fillAmount = 0

    self.tex_attrs[1]:SetAttr("hp", self.DInfo:GetProp("hp"))
    self.tex_attrs[2]:SetAttr("atk", self.DInfo:GetProp("atk"))
    self.tex_attrs[3]:SetAttr("def1", self.DInfo:GetProp("def1"))
    self.tex_attrs[4]:SetAttr("def2", self.DInfo:GetProp("def2"))

    --预览下个等级的属性
    self.tex_attrLv[1]:SetAttr("hp", self.DInfo:GetProp("hp"))
    self.tex_attrLv[2]:SetAttr("atk", self.DInfo:GetProp("atk"))
    self.tex_attrLv[3]:SetAttr("def1", self.DInfo:GetProp("def1"))
    self.tex_attrLv[4]:SetAttr("def2", self.DInfo:GetProp("def2"))
    if self.DInfo.lv < self.lvLimit then
        self.tex_attrLv[1]:SetAttrUp("hp", self.DInfo:GetNextLvProp("hp"))
        self.tex_attrLv[2]:SetAttrUp("atk", self.DInfo:GetNextLvProp("atk"))
        self.tex_attrLv[3]:SetAttrUp("def1", self.DInfo:GetNextLvProp("def1"))
        self.tex_attrLv[4]:SetAttrUp("def2", self.DInfo:GetNextLvProp("def2"))
    end

    --预览下个星级的属性
    self.tex_attrUP[1]:SetAttr("hp", self.DInfo:GetProp("hp"))
    self.tex_attrUP[2]:SetAttr("atk", self.DInfo:GetProp("atk"))
    self.tex_attrUP[3]:SetAttr("def1", self.DInfo:GetProp("def1"))
    self.tex_attrUP[4]:SetAttr("def2", self.DInfo:GetProp("def2"))
    if self.DInfo.star < MaxDressStar then
        self.tex_attrUP[1]:SetAttrUp("hp", self.DInfo:GetNextStarProp("hp"))
        self.tex_attrUP[2]:SetAttrUp("atk", self.DInfo:GetNextStarProp("atk"))
        self.tex_attrUP[3]:SetAttrUp("def1", self.DInfo:GetNextStarProp("def1"))
        self.tex_attrUP[4]:SetAttrUp("def2", self.DInfo:GetNextStarProp("def2"))
    end

    self.tex_attrs_refesh[1]:SetAttrTwoPart("hp", self.DInfo:GetPropForceRank("hp", 1), self.DInfo:GetProp("hp", true), dInfo.h_rank, dInfo.star >= DressAttrUnlock)
    self.tex_attrs_refesh[2]:SetAttrTwoPart("atk", self.DInfo:GetPropForceRank("atk", 1), self.DInfo:GetProp("atk", true), dInfo.a_rank, dInfo.star >= DressAttrUnlock)
    self.tex_attrs_refesh[3]:SetAttrTwoPart("def1", self.DInfo:GetPropForceRank("def1", 1), self.DInfo:GetProp("def1", true), dInfo.d_rank, dInfo.star >= DressAttrUnlock)
    self.tex_attrs_refesh[4]:SetAttrTwoPart("def2", self.DInfo:GetPropForceRank("def2", 1), self.DInfo:GetProp("def2", true), dInfo.d2_rank, dInfo.star >= DressAttrUnlock)

    local attrMax = false
    if dInfo.h_rank + dInfo.a_rank + dInfo.d_rank + dInfo.d2_rank == 16 then
        attrMax = true
    end
    if attrMax then
        --self.btn_refesh.enabled = false
        self.refreshBtnImg.material = self.greyMat
    else
        --self.btn_refesh.enabled = true
        self.refreshBtnImg.material = nil
    end

    self.tex_jinbi_use_num.text = ""

    self.go_shengxing_eff:SetActive(self.DInfo.star < MaxHeroStar)
    if (self.DInfo.star < MaxHeroStar) then
        self.go_shengxing_eff.transform.position = self.img_stars[self.DInfo.star + 1].transform.position
    end

    if dressJo.rarity == 3 then
        self.img_Rarity.sprite = DD.Atlas["rare1"]
        self.img_Rarity2.sprite = DD.Atlas["rare1"]
        self.img_Rarity3.sprite = DD.Atlas["rare1"]
    elseif dressJo.rarity == 4 then
        self.img_Rarity.sprite = DD.Atlas["rare2"]
        self.img_Rarity2.sprite = DD.Atlas["rare2"]
        self.img_Rarity3.sprite = DD.Atlas["rare2"]
    elseif dressJo.rarity == 5 then
        self.img_Rarity.sprite = DD.Atlas["rare3"]
        self.img_Rarity2.sprite = DD.Atlas["rare3"]
        self.img_Rarity3.sprite = DD.Atlas["rare3"]
    elseif dressJo.rarity == 6 then
        self.img_Rarity.sprite = DD.Atlas["rare4"]
        self.img_Rarity2.sprite = DD.Atlas["rare4"]
        self.img_Rarity3.sprite = DD.Atlas["rare4"]
    end

    for i = 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
        self.img_stars2[i].sprite = DD.Atlas["star1"]
        self.img_stars3[i].sprite = DD.Atlas["star1"]
    end

    for i = 1, self.DInfo.star do
        self.img_stars[i].sprite = DD.Atlas["star2"]
        self.img_stars2[i].sprite = DD.Atlas["star2"]
        self.img_stars3[i].sprite = DD.Atlas["star2"]
    end

    self.name.text = dressJo.name
    self.name2.text = dressJo.name

    if self.dressIdNow ~= dressJo.id then
        self.dressIdNow = dressJo.id
        loadSprite(self.img_card, string.format("dress_%d", dressJo.id), "" .. dressJo.id, "Dress")
    end
end

function DressControllerLayer:CalcLvUpJibbi(lv, aimLv)
    self.lv_Now.text = aimLv
    --self.lv.text = aimLv

    local goldCount = GBLua.Instance():getGold()
    self.Cur:RefeshTitle()

    self.lvUp_price = self:calcLvUpCost(lv, aimLv)

    if self.lvUp_price > goldCount then
        self.lv_jinbi_use_num.color = Color(1, 0, 0)
    else
        self.lv_jinbi_use_num.color = Color(1, 1, 1)
    end

    self.lv_jinbi_use_num.text = self.lvUp_price
    self.lv_jinbi_max_num.text = goldCount
end

function DressControllerLayer:calcLvUpCost(lv, aimLv)
    local cost = 0
    for i = lv, aimLv - 1 do
        cost = cost + DressConfig.instance():getLvUpPriceByLv(i)
    end

    return cost
end

function DressControllerLayer:SetDressLock()
    if self.DInfo.isLock > 0 then
        --锁定
        self.name2.gameObject:SetActive(true)
        self.lockBtnbg.gameObject:SetActive(true)
        self.lockicon.sprite = DD.Atlas["lock3"]
        self.lockicon:SetNativeSize()
    else
        --未锁定
        self.name2.gameObject:SetActive(false)
        self.lockBtnbg.gameObject:SetActive(false)
        self.lockicon.sprite = DD.Atlas["lock4"]
        self.lockicon:SetNativeSize()
    end

    local dressJo = DressConfig.instance():getDressById(self.DInfo.did)

    if dressJo.p1_type == 2 or dressJo.p2_type == 2 then
    -- self.name2.gameObject:SetActive(true);
    -- self.lockBtnbg.gameObject:SetActive(true);
    -- self.lockicon.sprite = DD.Atlas["lock3"];
    -- self.lockicon:SetNativeSize()
    end
end

function DressControllerLayer:RefeshCZItems()
    local dressJo = DressConfig.instance():getDressById(self.DInfo.did)

    local costJo = DressConfig.instance():getAffixCostByRarity(dressJo.rarity)
    if costJo then
        local itemJo = ItemDic.instance():getItemCfgWithId(costJo.currency)
        self.CZitem:SetItem(itemJo)
        local haveCount = GBLua.Instance():getItemCountById(costJo.currency)
        self.CZitem:SetNum(haveCount, costJo.price)

        -- enough color : E6F402FF

        -- color of not enough or 0 : f00
        local goldCount = GBLua.Instance():getGold()
        if goldCount >= costJo.money_count then
            self.havenum.text = "<color=#E6F402FF>" .. goldCount .. "</color>"
        else
            self.havenum.text = "<color=#f00>" .. goldCount .. "</color>"
        end

        self.costnum.text = tostring(costJo.money_count)
    end
end

function DressControllerLayer:Refeshbuff()
    local dressJo = DressConfig.instance():getDressById(self.DInfo.did)
    local bufflist = SkillConfig.instance():getDressBuffListById(dressJo.p1)

    for k, v in ipairs(self.bufflists) do
        v.gameObject:SetActive(false)
    end

    local index = 1
    for k, v in ipairs(bufflist) do
        if v ~= nil and v ~= "" then
            local id = tonumber(v)
            local buff = BuffConfig.instance():getCfgWithId(id)
            if buff then
                self.bufflists[index].gameObject:SetActive(true)
                self.bufflists[index]:SetBuff(buff)
            else
                local tileObj = TileObjConfig.instance():getCfgWithId(id)
                if tileObj then
                    self.bufflists[index].gameObject:SetActive(true)
                    self.bufflists[index]:SetTileObj(tileObj)
                end
            end
            index = index + 1
        end
    end
end

function DressControllerLayer:onDestroy()
    if self.tw1 then
        self.tw1:Kill()
    end

    for k, v in pairs(self.tws) do
        v:Kill()
    end

    if self.tw2 then
        self.tw2:Kill()
    end
end

function DressControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end
function DressControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

function DressControllerLayer:onRuleClick()
    TutoInfoBox:ShowMultiTutoImg({32, 33, 34, 35, 36}, nil)
end

--刷新角色
function DressControllerLayer:RefeshHero()
    --self.hero_item.transform:SetAsLastSibling();
    self.rIndex = 1

    for i = 1, 30 do
        --角色数据
        --[[local HJO = ItemDic.instance():getItemCfgWithId(v.ItemID);--]]
        local _hi = self:GetHeroItem(self.rIndex)
        _hi:SetUpgItem(i)
        _hi.gameObject:SetActive(true)
        self.rIndex = self.rIndex + 1
    end

    --筛选角色
    self:ScreenHero()
end

--从表里拿，没有了就加
function DressControllerLayer:GetHeroItem(index)
    for i = self.rIndex, table.getn(self.heroItems) - 1 do
        return self.heroItems[i]
    end

    local _hi = HeroItem:New(self.tr_heroRoot, nil, nil)

    table.insert(self.heroItems, _hi)

    return _hi
end

--筛选角色
function DressControllerLayer:ScreenHero()
    self:SortHero()
end

--排序
function DressControllerLayer:SortHero()
    self.inf = self.tr_heroRoot:GetComponent("Infinite")
    self.inf:ClearShowList()
    for i = 1, self.rIndex - 1 do
        self.inf:AddShowList(self.heroItems[i].gameObject)
    end
    self.inf:RePosition()
end

function DressControllerLayer:OnHeroClick(_hi)
    local HeroID = _hi.HeroID
    --打开角色面板
    self:Show(true, HeroID)
end

--刷新纪年
function DressControllerLayer:RefeshDress()
    --self.hero_item.transform:SetAsLastSibling();
    self.rIndex = 1

    for i = 1, 30 do
        --纪年数据
        --[[local HJO = ItemDic.instance():getItemCfgWithId(v.ItemID);--]]
        local _hi = self:GetDressItem(self.rIndex)
        _hi:SetUpgItem(i)
        _hi.gameObject:SetActive(true)
        self.rIndex = self.rIndex + 1
    end

    --筛选纪年
    self:ScreenDress()
end

--从表里拿，没有了就加
function DressControllerLayer:GetDressItem(index)
    for i = self.rIndex, table.getn(self.heroItems) - 1 do
        return self.heroItems[i]
    end

    local _hi = HeroItem:New(self.tr_dressRoot, nil, nil)

    table.insert(self.heroItems, _hi)

    return _hi
end

--筛选纪年
function DressControllerLayer:ScreenDress()
    self:SortDress()
end

--排序纪年
function DressControllerLayer:SortDress()
    self.inf = self.tr_heroRoot:GetComponent("Infinite")
    self.inf:ClearShowList()
    for i = 1, self.rIndex - 1 do
        self.inf:AddShowList(self.heroItems[i].gameObject)
    end
    self.inf:RePosition()
end

function DressControllerLayer:OnDressClick(_di)
    local ID = _di.DressID
end

function DressControllerLayer:SetTags(tag)
    for i = 1, #self.infoTags do
        self.infoTags_img[i]:SetActive(false)
        self.infoTags_img2[i]:SetActive(true)
    end
    self.infoTags_img[tag]:SetActive(true)
    self.infoTags_img2[tag]:SetActive(false)
end

function DressControllerLayer:onDescClick()
    self.inStarPanel = false
    self.go_attrs:SetActive(true)
    self.go_attrsUp:SetActive(false)
    self.go_attrsLv:SetActive(false)
    self.go_common:SetActive(true)
    self.go_lvUp:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_starUp:SetActive(false)
    self.go_desc:SetActive(true)
    self.go_bg:SetActive(false)
    self.go_name:SetActive(true)
    self.go_refeshCZ:SetActive(false)
    self.go_name.transform.localPosition = Vector3(135, 0, 0)
    self.img_card.transform.localPosition = Vector3(-139, 0, 0)
    self.lizhuang_eff.transform.localPosition = Vector3(-140, 15, 0)
    self:SetTags(1)
    self:RefeshInfo()
end

function DressControllerLayer:onBgClick()
    self.inStarPanel = false
    self.go_common:SetActive(false)
    self.go_lvUp:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_starUp:SetActive(false)
    self.go_desc:SetActive(false)
    self.go_bg:SetActive(true)
    self.go_name:SetActive(true)
    self.go_refeshCZ:SetActive(false)
    self.go_name.transform.localPosition = Vector3(135, 0, 0)
    self.img_card.transform.localPosition = Vector3(343, 0, 0)
    self.lizhuang_eff.transform.localPosition = Vector3(440, 40, 0)

    self:SetTags(2)

    self:RefeshInfo()
end

function DressControllerLayer:onLvUpClick()
    self.inStarPanel = false
    self.go_common:SetActive(true)
    self.go_attrs:SetActive(false)
    self.go_attrsUp:SetActive(false)
    if self.DInfo.lv < self.lvLimit then
        self.go_attrsLv:SetActive(true)
    else
        self.go_attrs:SetActive(true)
        self.go_attrsLv:SetActive(false)
    end

    self.skipBtn.gameObject:SetActive(false)

    self.shengji_eff:SetActive(false)
    self.go_starUp:SetActive(false)
    self.go_lvUp:SetActive(true)
    self.go_refesh:SetActive(false)
    self.go_desc:SetActive(false)
    self.go_bg:SetActive(false)
    self.go_name:SetActive(true)
    self.go_refeshCZ:SetActive(false)
    self.go_name.transform.localPosition = Vector3(135, 0, 0)
    self.img_card.transform.localPosition = Vector3(-139, 0, 0)
    self.lizhuang_eff.transform.localPosition = Vector3(-140, 15, 0)

    self:SetTags(3)

    self:RefeshInfo()
    self:SetL_Info()
    --自动往上升一级
    self:autoClickAddBtn()
end

function DressControllerLayer:onStarUpClick()
    self.inStarPanel = true
    local dressJo = DressConfig.instance():getDressById(self.DInfo.did)

    --专属纪年无法强化
    self.go_common:SetActive(true)
    self.go_attrs:SetActive(true)

    self.go_attrsLv:SetActive(false)
    if self.DInfo.star >= MaxDressStar then
        self.go_attrsUp:SetActive(false)
        self.go_attrs:SetActive(true)
    else
        self.go_attrsUp:SetActive(true)
        self.go_attrs:SetActive(false)
    end

    if dressJo.p1_type == 2 or dressJo.p2_type == 2 then
        self.go_starUp:SetActive(false)
    else
        self.go_starUp:SetActive(true)
    end
    self.go_lvUp:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_desc:SetActive(false)
    self.go_bg:SetActive(false)
    self.go_name:SetActive(true)
    self.go_refeshCZ:SetActive(false)
    self.go_name.transform.localPosition = Vector3(135, 0, 0)
    self.img_card.transform.localPosition = Vector3(-139, 0, 0)
    self.lizhuang_eff.transform.localPosition = Vector3(-140, 15, 0)

    self:SetTags(4)

    self.go_shengxing_chenggong_eff:SetActive(false)
    self.goStarupEff:SetActive(false)

    self:RefeshInfo()
    self:SetL_Info()
    --刷新
    self:RefeshStarUpItems()
end

function DressControllerLayer:onRefreshClick()
    self.inStarPanel = false
    self.go_common:SetActive(false)
    self.go_attrs:SetActive(false)
    self.go_attrsUp:SetActive(false)
    self.go_attrsLv:SetActive(false)
    self.go_starUp:SetActive(false)
    self.go_lvUp:SetActive(false)
    self.go_refesh:SetActive(true)
    self.go_desc:SetActive(false)
    self.go_bg:SetActive(false)
    self.go_name:SetActive(true)
    self.go_refeshCZ:SetActive(false)
    self.go_name.transform.localPosition = Vector3(135, 0, 0)
    self.img_card.transform.localPosition = Vector3(-139, 0, 0)
    self.lizhuang_eff.transform.localPosition = Vector3(-140, 15, 0)

    self:SetTags(5)

    self:resetTexAttrRefesh()

    self:RefeshInfo()
    self:SetL_Info()
end

function DressControllerLayer:onRefreshZClick()
    self.inStarPanel = false
    self.go_common:SetActive(false)
    self.go_attrs:SetActive(false)
    self.go_attrsLv:SetActive(false)
    self.go_attrsUp:SetActive(false)
    self.go_starUp:SetActive(false)
    self.go_lvUp:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_desc:SetActive(false)
    self.go_bg:SetActive(false)
    self.go_name:SetActive(true)
    self.go_refeshCZ:SetActive(true)
    self.go_name.transform.localPosition = Vector3(135, 0, 0)
    self.img_card.transform.localPosition = Vector3(-139, 0, 0)
    self.lizhuang_eff.transform.localPosition = Vector3(-140, 15, 0)

    self:SetTags(6)

    self:resetTexAttrRefesh()

    self:RefeshInfo()
    self:SetL_Info()
end
--属性刷新
function DressControllerLayer:getAttrLockNum()
    local lockNum = 0
    for i, v in ipairs(self.tex_attrs_refesh) do
        if v.IsLock then
            lockNum = lockNum + 1
        end
    end

    return lockNum
end

function DressControllerLayer:CanAddLock()
    local lockNum = self:getAttrLockNum()

    if lockNum >= 3 then
        return false
    end

    return true
end

function DressControllerLayer:CalcRefeshPrice()
    local lockNum = self:getAttrLockNum()

    self.refesh_price = DressConfig.instance():getAttrPriceByLockNum(lockNum).price
    self.tex_fenchen_use_num.text = self.refesh_price
    self.tex_fenchen_max_num.text = GBIns:getFenchen()
end

function DressControllerLayer:OnRefeshBtnClick()
    if self.refesh_price > GBIns:getFenchen() then
        PopBox:ShowPopID(20034)
        return
    end

    --全s
    local alls = true
    for i = 1, #self.tex_attrs_refesh do
        if self.tex_attrs_refesh[i].tex_rank.text ~= "S" then
            alls = false
        end
    end

    if alls then
        PopBox:ShowPopID(20210)
        return
    end

    local b = {}
    for i, v in ipairs(self.tex_attrs_refesh) do
        if v.IsLock then
            if i == 1 then
                b["hp"] = 1
            end
            if i == 2 then
                b["atk"] = 1
            end
            if i == 3 then
                b["def1"] = 1
            end
            if i == 4 then
                b["def2"] = 1
            end
        else
            if i == 1 then
                b["hp"] = 0
            end
            if i == 2 then
                b["atk"] = 0
            end
            if i == 3 then
                b["def1"] = 0
            end
            if i == 4 then
                b["def2"] = 0
            end
        end
    end

    local pms = {
        lockstate = b,
        id = self.DInfo.id,
        is_affix = 1
    }

    local onloading = AsyncUI.action(function()
    end, true, false)

    local onsuccess = AsyncUI.action(function()
        self:onRefreshAttrSuccess()
    end, true, false)

    local onfaild = AsyncUI.action(function()
    end, true, false)

    GBIns:refreshDressAttr(onloading, onsuccess, onfaild, pms)
    -- local attr =
end

function DressControllerLayer:onRefreshAttrSuccess()
    self.tex_fenchen_max_num.text = GBIns:getFenchen()

    self:RefeshInfo()

    PopTalkBox:SetRefeshR(self.tex_attrs_refesh)

    self.refreshAttrEff:SetActive(false)
    self.refreshAttrEff:SetActive(true)

    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.3) then return end
            self.refreshAttrEff:SetActive(false)
            PopTalkBox:ShowContentTitleWithCancel(
                10019,
                1,
                AsyncUI.action(function()
                    -- self:SetL_Info()
                    self:chooseAttr(1)
                end, true, false),
                AsyncUI.action(function()
                    self:chooseAttr(2)
                end, true, false),
                false,
                false
            )
        end, true, false)
    )
end

--[[
    @desc: 选择属性
    --@index: 1：刷新后的属性；2：刷新前的属性
]]
function DressControllerLayer:chooseAttr(index, isAffix)
    local pms = {
        dress_id = self.DInfo.id,
        confirm = index,
        is_affix = isAffix
    }
    local onsuccess = AsyncUI.action(function()
        self:RefeshInfo()
        self:SetL_Info()
        self:RefeshCZItems()
        PopTalkBox:SetRCZ(self.bd1, self.DInfo)
    end, true, false)

    local onfaild = AsyncUI.action(function()
    end, true, false)

    GBIns:chooseAttr(pms, onsuccess, onfaild)
end

--词缀刷新
function DressControllerLayer:OnRefeshCZBtnClick()
    if tonumber(self.costnum.text) > GBIns:getGold() then
        PopBox:ShowPopID(20031)
        return
    end

    local onloading = AsyncUI.action(function()
    end, true, false)

    local onsuccess = AsyncUI.action(function()
        self:onRefreshCZSuccess()
    end, true, false)

    local onfaild = AsyncUI.action(function()
    end, true, false)

    local pms = {
        id = self.DInfo.id
    }
    PopTalkBox:SetLCZ(self.bd1, self.DInfo)
    GBIns:refreshDressCZ(onloading, onsuccess, onfaild, pms)
end

function DressControllerLayer:onRefreshCZSuccess()
    self:ConfirmCZRefeshClick()
end

function DressControllerLayer:ConfirmCZRefeshClick()
    if self.tw2 then
        self.tw2:Kill()
    end

    self.refreshCZEff:SetActive(false)
    self.refreshCZEff:SetActive(true)

    self.tw2 =
        self.transform:DOScaleZ(1, 0.3):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.refreshCZEff:SetActive(false)
                PopTalkBox:SetRCZ(self.bd1, self.DInfo)
                PopTalkBox:ShowContentTitleWithCancel(
                    10020,
                    4,
                    AsyncUI.action(function()
                        self:chooseAttr(1, 1)
                    end, true, false),
                    AsyncUI.action(function()
                        self:chooseAttr(2, 1)
                    end, true, false),
                    false,
                    false
                )
            end, true, false)
        )
    )
end

function DressControllerLayer:AfterConfirmRefeshCizui()
    self:RefeshInfo()
    self:RefeshCZItems()

    PopTalkBox:SetRCZ(self.bd1, self.DInfo)
end

--词缀end

--锁定纪年
function DressControllerLayer:OnLockBtnClick()
    local dressJo = DressConfig.instance():getDressById(self.DInfo.did)
    if dressJo.p1_type == 2 or dressJo.p2_type == 2 then
        PopBox:ShowPopID(20114)
        return
    end

    local hids = {}
    table.insert(hids, self.DInfo.id)

    local onloading = AsyncUI.action(function()
    end, true, false)

    local onsuccess = AsyncUI.action(function()
        self:SetDressLock()
    end, true, false)

    local onfaild = AsyncUI.action(function()
    end, true, false)

    local pms = {
        id = self.DInfo.id
    }
    GBIns:lockDress(onloading, onsuccess, onfaild, pms)
end

--设置所有分解
function DressControllerLayer:SetAllFenjie()
    self:ResetFenjieSelect()

    --for
end

function DressControllerLayer:jumpToDorm()
    return AsyncUI.run(function()
    local dressJo = DressConfig.instance():getDressById(self.DInfo.did)
    local heroId = dressJo.p1_cons
    if heroId then

        local DormControllerLayer = import("ControllerLayer.DormControllerLayer")
        local dormLayer =
            AsyncUI.new(DormControllerLayer, getRootPos(), AsyncUI.action(function()
                self:Show(true)
                self:RefeshInfo()
            end, true, false), handler(self, self.onBackHomeBtnClick))
    self:Show(false)

        dormLayer:ForceJumpToHeroRoom(heroId)
    end

    end)
end


AsyncUI.install(DressControllerLayer, "ControllerLayer.DressControllerLayer", 4, true)
return DressControllerLayer

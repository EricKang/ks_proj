local AsyncUI = require("Utils.AsyncUI")
local DormControllerLayer = {
    --背包列表
    tr_HeroRoot = nil,
    go_Heroitem = nil,
    HeroItems = {},
    ShowList_Hero = {},
    --背包列表
    tr_GiftRoot = nil,
    go_Giftitem = nil,
    GiftItems = {},
    ShowList_Gift = {},
    --无限列表
    SCView_Hero = nil,
    SCView_Gift = nil
}

DormControllerLayer.__index = DormControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"

local ItemDic = require "Config.ItemDic"
local UnitConfig = import("Config.UnitConfig")
local FavorConfig = import("Config.FavorConfig")
local RoleCvConfig = import("Config.RoleCvConfig")
local ChapterConfig = import("Config.ChapterConfig")
local FavorSkillConfig = import("Config.FavorSkillConfig")
local DressConfig = import("Config.DressConfig")

local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")
local NewTipsBox = import(".TwoStageBox.NewTipsBox")

local HeroItem = import(".Dorm.HeroCardItem")
local DormSkillItem = import(".Dorm.DormSkillItem")
local DormDressItem = import(".Dorm.DormDressItem")
local SimpleItem = import(".Bag.SimpleItem")
local CostItem = import(".Bag.CostItem")
local EventDispatcher = require("Common.EventDispatcher")
local PveControllerLayer = import(".PveControllerLayer")

local GBLua = import("Entity.GBLua")

local SoundUtil = import("Utils.SoundUtil")

function DormControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, DormControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = DormControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.DormControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function DormControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Dorm/DormController",
        "UI/Dorm/GiftItem",
        "UI/Dorm/HeroCardItem"
    }, oncomplete)
end

function DormControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Dorm",
        "DormController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3(0, 0, 0)
            _go.transform.localScale = Vector3.one
        end, true, false)
    )

    self.lastBGM = SoundUtil.instance().curMusicName
    local ggc = import("Config/data/GameConfig")
    SoundUtil.instance():playBGM(ggc.dormitory_bgm)

    self.ItemDic = ItemDic.instance()
    self.UnitDic = UnitConfig.instance()
    self.FavorDic = FavorConfig.instance()
    self.RoleCvDic = RoleCvConfig.instance()
    self.ChapterDic = ChapterConfig.instance()
    self.FavorSkillDic = FavorSkillConfig.instance()

    self.BigBG = Util.FindChild(self.transform, "BigBG").gameObject

    --标题栏货币
    self.tex_jinbi = Util.FindChild(self.gameObject.transform, "jinbi"):GetComponent("Text")
    local tr_g = self.transform:Find("Canvas/SkillType/jb")
    self.title = TitleComponent:New(nil, tr_g, nil)

    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(handler(self, self.onRuleBtnClick))

    self.go_HeroType = Util.FindChild(self.transform, "HeroType").gameObject
    self.go_GiftType = Util.FindChild(self.transform, "GiftType").gameObject
    self.go_GiftType:SetActive(false)
    self.go_SkillType = Util.FindChild(self.transform, "SkillType").gameObject
    self.go_SkillType:SetActive(false)

    self.GiftLine = Util.FindChild(self.transform, "GiftLine").gameObject
    self.GiftLine:SetActive(false)
    self.tr_GiftLine = Util.FindChild(self.transform, "GiftLine")
    self.go_noGift = self.tr_GiftLine:Find("noGift").gameObject
    self.go_noGift:SetActive(false)
    self.HaoGan = Util.FindChild(self.transform, "HaoGan").gameObject

    self.backBtn = Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton")
    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )

    self.coverBtn = self.transform:Find("Cover"):GetComponent("JButton")
    self.coverBtn.gameObject:SetActive(false)

    local backHomeBtn =
        Util.FindChild(self.gameObject.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.anim = self.transform:GetComponent("Animator")

    self.tr_HeroRoot = Util.FindChild(self.transform, "Heros")
    self.SCView_Hero = self.tr_HeroRoot:GetComponent("SuperScrollViewController")
    LuaResManager:loadRes(
        "Dorm",
        "HeroCardItem",
        AsyncUI.action(function(_prefab)
            self.go_Heroitem = newObject(_prefab)
        end, true, false)
    )
    self.go_Heroitem.transform:SetParent(self.tr_HeroRoot.transform)
    self.go_Heroitem:SetActive(false)
    self.SortHeroBtn = Util.FindChild(self.transform, "SortHeroBtn").gameObject
    self.SortHeroBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onSortHeroBtnClick()
        end, true, false)
    )

    self.tr_GiftRoot = Util.FindChild(self.transform, "Gifts")
    self.SCView_Gift = self.tr_GiftRoot:GetComponent("SuperScrollViewController")
    LuaResManager:loadRes(
        "Dorm",
        "GiftItem",
        AsyncUI.action(function(_prefab)
            self.go_Giftitem = newObject(_prefab)
        end, true, false)
    )
    self.go_Giftitem.transform:SetParent(self.tr_GiftRoot.transform)
    self.go_Giftitem:SetActive(false)

    self.GiftBtn = Util.FindChild(self.transform, "GiftBtn").gameObject
    self.GiftBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            --返回键注册
            DD:AddBackBtn(AsyncUI.action(function (  )
                self:onClosefGiftBtnClick();
            end, true, false));

            self:OnGiftBtnClick()
        end, true, false)
    )
    self.SkillBtn = Util.FindChild(self.transform, "SkillBtn").gameObject
    self.SkillBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()

            --返回键注册
            DD:AddBackBtn(AsyncUI.action(function (  )
                self:onClosefSkillBtnClick()
            end, true, false));

            self:OnSkillBtnClick()
        end, true, false)
    )
    self.Warning_S = Util.FindChild(self.SkillBtn.transform, "red").gameObject

    self.PveBtn = Util.FindChild(self.transform, "PveBtn").gameObject
    self.PveBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onPveBtnClick()
        end, true, false)
    )
    self.Warning_P = Util.FindChild(self.PveBtn.transform, "red").gameObject

    self.GiftSortBtn = Util.FindChild(self.transform, "GiftSortBtn").gameObject
    self.GiftSortBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onGiftSortBtnClick()
        end, true, false)
    )
    self.SortGift = 0

    self.ShowTip = {0, 0, 0}
    self.AddGiftNum = 0
    self.cantGive = false
    self.CanAddExpPosion = true
    self.AddGift_Tag = Util.FindChild(self.transform, "GiftTag").gameObject
    self.AddGift_Img = Util.FindChild(self.transform, "giftimg"):GetComponent("Image")
    self.AddGift_Num = Util.FindChild(self.transform, "giftnum"):GetComponent("Text")
    self.Love = Util.FindChild(self.transform, "Love"):GetComponent("Text")
    self.GiveGiftBtn = Util.FindChild(self.transform, "GiveGiftBtn").gameObject
    self.inLongPress = false
    self.GiveGiftBtn:GetComponent("JButton"):SetOnLongPressDownLuaCallback(
        AsyncUI.action(function()
            self.inLongPress = true            
        end, true, false)
    )
    self.GiveGiftBtn:GetComponent("JButton"):SetOnLongPressUpCallback(
        AsyncUI.action(function()
            self.inLongPress = false
            self:onConfGiftBtnClick()         
        end, true, false)
    )

    self.GiveGiftBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if not self.inLongPress then
                self:CanGiveGift()
                self:onConfGiftBtnClick()
            end
        end, true, false)
    )
    self.GiveGiftBtn:GetComponent("JButton"):SetOnPressDownLuaCallback(
        AsyncUI.action(function()
            if self.inLongPress then
                self:CanGiveGift()
            end
        end, true, false)
    )
    -- self.GiveGiftBtn:GetComponent("JButton"):SeOnTouchUpActionLuaCallback(
    --     function()
    --         if self.inLongPress then
    --             self:onConfGiftBtnClick()
    --         end
    --     end
    -- )
    self.GiveGiftBtn_can = Util.FindChild(self.GiveGiftBtn.transform, "haveGiftbg").gameObject
    self.GiveGiftBtn_no = Util.FindChild(self.GiveGiftBtn.transform, "noGiftbg").gameObject
    self.CanGive = Util.FindChild(self.GiveGiftBtn.transform, "haveGiftbg").gameObject

    self.LvUpEff = Util.FindChild(self.transform, "ShengJi_eff").gameObject
    self.GiveGiftEff = Util.FindChild(self.transform, "ZengJia_eff").gameObject
    self.LvUpEff:SetActive(false)
    self.GiveGiftEff:SetActive(false)

    local ChoseHeroBtn =
        Util.FindChild(self.transform, "ChoseHeroBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            --返回键注册
            DD:AddBackBtn(AsyncUI.action(function (  )
                --删除一个返回键
                DD:DelOneBackBtn()
                self:ContiRefeshHero()
                self:UnLoadHeroFg()
            end, true, false));

            self:onConfHeroBtnClick()
        end, true, false)
    )

    self.HeroNum = Util.FindChild(self.transform, "HeroNum"):GetComponent("Text")
    self.AddLove = Util.FindChild(self.transform, "AddLove"):GetComponent("Text")
    self.hLv = Util.FindChild(self.transform, "HLV"):GetComponent("Text")
    self.Love = Util.FindChild(self.transform, "Love"):GetComponent("Text")
    self.LvCover = Util.FindChild(self.transform, "LvCover")
    self.LvCover.localScale = Vector3(0, 1, 1)
    self.LastLv = 0

    local SpineClick =
        Util.FindChild(self.transform, "SpineClick"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSpineClick()
        end, true, false)
    )
    self.anim_sayBox = Util.FindChild(self.transform, "talkBox"):GetComponent("Animation")
    self.tex_say = Util.FindChild(self.anim_sayBox.transform, "Text"):GetComponent("Text")
    self.rectTalkBg = self.anim_sayBox.transform:Find("bg"):GetComponent("RectTransform")
    self.rectTalkSay = self.tex_say.transform:GetComponent("RectTransform")
    self.anim_sayBox.gameObject:SetActive(false)

    --------------------------------------------------------------------------------------好感度技能
    self.SkillInfoType = Util.FindChild(self.transform, "SkillInfo").gameObject
    self.DressInfoType = Util.FindChild(self.transform, "DressInfo").gameObject

    self.NextInfo = Util.FindChild(self.transform, "SkillNetInfo").gameObject
    self.NextInfo2 = Util.FindChild(self.transform, "DressNextInfo").gameObject
    self.CostItem = Util.FindChild(self.transform, "CostItem").gameObject
    self.nowSkillIndex = 0
    self.SkillCheckOut = Util.FindChild(self.transform, "CheckOut").gameObject
    self.SkillCheckOut:SetActive(false)
    self.DormDressItem = DormDressItem:Init(Util.FindChild(self.transform, "Dress"))
    self.SkillItems = {}
    for i = 0, 2 do
        local skillitem = DormSkillItem:Init(Util.FindChild(self.transform, "Skills"):GetChild(i))
        table.insert(self.SkillItems, skillitem)
    end
    self.EnableCost = Util.FindChild(self.go_SkillType.transform, "cost"):GetComponent("Text")
    self.EnableCostImg = Util.FindChild(self.go_SkillType.transform, "costimg"):GetComponent("Image")
    self.Info1 = Util.FindChild(self.go_SkillType.transform, "info1"):GetComponent("Text")
    self.Info2 = Util.FindChild(self.go_SkillType.transform, "info2"):GetComponent("Text")
    self.CheckOut_Lv = Util.FindChild(self.go_SkillType.transform, "outlv"):GetComponent("Text")
    self.CheckOut_LvMax = Util.FindChild(self.go_SkillType.transform, "outlvmax"):GetComponent("Text")
    self.CheckOut_Name = Util.FindChild(self.go_SkillType.transform, "outname"):GetComponent("Text")
    self.CostItems = {}
    for i = 1, 3 do
        table.insert(self.CostItems, Util.FindChild(self.transform, "items" .. i))
    end

    self.EnableBtn = Util.FindChild(self.transform, "EnableBtn").gameObject
    self.EnableBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onEnableBtnClick()
        end, true, false)
    )
    self.EnableBtn_can = Util.FindChild(self.EnableBtn.transform, "HaveBg").gameObject
    self.EnableBtn_no = Util.FindChild(self.EnableBtn.transform, "NoBg").gameObject
    self.EnableBtn_tex = Util.FindChild(self.EnableBtn.transform, "title"):GetComponent("Text")
    self.CanEnable1 = Util.FindChild(self.transform, "CanEnable1"):GetComponent("Text")
    self.CanEnable2 = Util.FindChild(self.transform, "CanEnable2"):GetComponent("Text")

    self.NowStarts = {}
    self.NextStarts = {}
    for i = 1, MaxDressStar do
        table.insert(self.NowStarts, Util.FindChild(self.transform, "NowStars" .. i):GetComponent("Image"))
    end
    for i = 1, MaxDressStar do
        table.insert(self.NextStarts, Util.FindChild(self.transform, "NextStars" .. i):GetComponent("Image"))
    end

    self.Tws = {}

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self:Show(true)

    return self

end

function DormControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self:RefeshHero()
    end
    if not (bool) then
        --卸载spine
        self:UnLoadHeroFg()
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onBackBtnClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--刷新标题栏
function DormControllerLayer:RefeshTitle()
    -- self.tex_jinbi.text = GBIns:getGold();
    self.title:refreshTitle()
end

--显示系统规则
function DormControllerLayer:onRuleBtnClick()
    --local RuleBox = RuleBoxLayer:New(getRootPos(), 7)
    --RuleBox.gameObject.layer = 5
    TutoInfoBox:ShowMultiTutoImg({40, 41, 42, 43, 44, 45}, nil)
end

function DormControllerLayer:onBackBtnClick()
    self:Show(false)
    --清理内存
    self.ShowList = nil
    self.HeroItems = nil

    self.onfinished()
    SoundUtil.instance():playBGM(self.lastBGM)
    destroy(self.gameObject)

    EventDispatcher.instance():dispatchEvent("OnDormUIEnd")
end
function DormControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self.onAllfinish()
    SoundUtil.instance():playBGM(self.lastBGM)
end

function DormControllerLayer:CloseType()
    self.go_HeroType:SetActive(false)
    self.go_GiftType:SetActive(false)
    self.go_SkillType:SetActive(false)

    self:SetAllTag(true)
end

function DormControllerLayer:SetAllTag(_bool)
    self.GiftBtn:SetActive(_bool)
    self.SkillBtn:SetActive(_bool)
    self.PveBtn:SetActive(_bool)
end

function DormControllerLayer:ContiRefeshHero()
    self.go_HeroType:SetActive(true)
    self.SortHeroBtn:SetActive(true)
    self.HaoGan:SetActive(false)
    self:SetAllTag(false)

    self:GetHeroList()
    self.SCView_Hero:ContinueScroll(#self.ShowList_Hero)

    for i = 1, #self.HeroItems do
        if self.HeroItems[i].HeroId == self.HeroNow.Hero.hid then
            self:MakeSelectHero(self.HeroItems[i])
        end
    end

    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
end

--显示角色选择
function DormControllerLayer:RefeshHero()
    self.go_HeroType:SetActive(true)
    self.HaoGan:SetActive(false)
    self:SetAllTag(false)

    self:GetHeroList()
    self.SCView_Hero:NewScroll(
        self.go_Heroitem,
        #self.ShowList_Hero,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:_onRefesh(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self:MakeSelectHero(self.HeroItems[1])

    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
end

function DormControllerLayer:_onRefesh(_transform, ID)
    local bi =
        HeroItem:SetItem(
        _transform,
        self.ShowList_Hero[ID],
        AsyncUI.action(function(_hi)
            self:MakeSelectHero(_hi)
        end, true, false)
    )

    table.insert(self.HeroItems, bi)

    if self.HeroNow ~= nil and self.HeroNow.Hero.hid == self.ShowList_Hero[ID].hid then
        bi:MakeSelect(true)
        bi.transform:DOScale(Vector3(1.1, 1.1, 1), 0.2)
    end
end
--选择角色
function DormControllerLayer:MakeSelectHero(_hi)
    if self.HeroNow ~= nil then
        if self.HeroNow == _hi then
            return
        else
            self.HeroNow.transform:DOScale(Vector3(1, 1, 1), 0.2)
        end
    end
    for k, v in pairs(self.HeroItems) do
        v:MakeSelect(false)
    end
    _hi:MakeSelect(true)

    self.HeroNow = _hi
    self.HeroNow.transform:DOScale(Vector3(1.1, 1.1, 1), 0.3)
end

--获取角色列表
function DormControllerLayer:GetHeroList()
    --获取道具列表
    self.ShowList_Hero = {}
    self.HeroItems = {}

    local HeroList = GBLua.Instance():getHeroList()

    for k, v in pairs(HeroList) do
        table.insert(self.ShowList_Hero, v)
    end

    --按ID排序
    table.sort(
        self.ShowList_Hero,
        AsyncUI.action(function(a, b)
            return a.hid < b.hid
        end, true, false)
    )

    local HeroNum = self.UnitDic.heroCount

    self.HeroNum.text = #HeroList .. "/" .. HeroNum

    self:SortHero()
end

--获取角色列表
function DormControllerLayer:SortHero()
    self.ShowList_Hero = SortScreenBox:screenHero(self.ShowList_Hero)
    self.ShowList_Hero =
        SortScreenBox:sortHero(
        self.ShowList_Hero,
        AsyncUI.action(function(v)
            do
                return false
            end
        end, true, false)
    )

    -- LG.LocalInfoMgr.Info:Awake();
    -- local ScreenTable = LG.LocalInfoMgr.Info.UG_ScreenH;
    -- local SoetH = LG.LocalInfoMgr.Info.UG_SortH
    -- local UDD = LG.LocalInfoMgr.Info.UG_SortUD

    -- local newList = {}

    --筛选
    -- for i=0,ScreenTable.Count - 1 do
    --     if ScreenTable[i] == 1 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.Hero.UnitID);
    --             if heroJo.Job == 202 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 2 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Job == 203 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 3 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Job == 204 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 4 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Job == 206 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 5 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Job == 205 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 6 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Job == 201 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     end
    -- end
    -- self.ShowList_Hero = newList;
    -- newList = {}

    -- for i=0,ScreenTable.Count - 1 do
    --     if ScreenTable[i] == 7 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Rarity == 3 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 8 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Rarity == 4 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 9 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Rarity == 5 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 10 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Rarity == 6 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     end
    -- end
    -- self.ShowList_Hero = newList;
    -- newList = {}

    -- for i=0,ScreenTable.Count - 1 do
    --     if ScreenTable[i] == 11 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             if v.Hero.Star == 1 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 12 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             if v.Hero.Star == 2 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 13 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             if v.Hero.Star == 3 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 14 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             if v.Hero.Star == 4 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 15 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             if v.Hero.Star == 5 then
    --                 table.insert( newList, v )
    --                 table.remove( self.ShowList_Hero, i )   i = i - 1
    --             end
    --         end
    --     elseif ScreenTable[i] == 16 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             if v.Hero.Star == 6 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     end
    -- end
    -- self.ShowList_Hero = newList;
    -- newList = {}

    -- for i=0,ScreenTable.Count - 1 do
    --     if ScreenTable[i] == 17 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Camp_ID == 2 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 18 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Camp_ID == 3 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 19 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Camp_ID == 1 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     elseif ScreenTable[i] == 20 then
    --         for i,v in ipairs(self.ShowList_Hero) do
    --             local heroJo = self.UnitDic:getCfgWithId(v.hid);
    --             if heroJo.Camp_ID == 4 then
    --                 table.insert( newList, v )
    --             end
    --         end
    --     end
    -- end

    -- -- --最先根据稀有度排序
    -- -- table.sort(newList, function(a,b)
    -- --     local ajo = self.UnitDic:getCfgWithId[a.Hero.UnitID];
    -- --     local bjo = self.UnitDic:getCfgWithId[b.Hero.UnitID];
    -- --     return ajo.Rarity < bjo.Rarity
    -- -- end)

    -- --排序
    -- if SoetH == 1 then
    --     table.sort(newList, function(a,b)
    --         if a.Hero.LoveLv == b.Hero.LoveLv then
    --             local ajo = self.UnitDic:getCfgWithId[a.Hero.UnitID];
    --             local bjo = self.UnitDic:getCfgWithId[b.Hero.UnitID];
    --             return ajo.Rarity < bjo.Rarity
    --         else
    --             return a.Hero.LoveLv < b.Hero.LoveLv
    --         end

    --     end)
    -- elseif SoetH == 2 then
    --     table.sort(newList, function(a,b)
    --         local ajo = self.UnitDic:getCfgWithId[a.Hero.UnitID];
    --         local bjo = self.UnitDic:getCfgWithId[b.Hero.UnitID];
    --         if ajo.Name == bjo.Name then
    --             local ajo = self.UnitDic:getCfgWithId[a.Hero.UnitID];
    --             local bjo = self.UnitDic:getCfgWithId[b.Hero.UnitID];
    --             return ajo.Rarity < bjo.Rarity
    --         else
    --             return ajo.Name < bjo.Name
    --         end
    --     end)
    -- elseif SoetH == 3 then
    --     table.sort(newList, function(a,b)
    --         local ajo = self.UnitDic:getCfgWithId[a.Hero.UnitID];
    --         local bjo = self.UnitDic:getCfgWithId[b.Hero.UnitID];
    --         if ajo.Rarity == bjo.Rarity then
    --             return a.Hero.LoveLv < b.Hero.LoveLv
    --         else
    --             return ajo.Rarity < bjo.Rarity
    --         end
    --     end)
    -- elseif SoetH == 4 then
    --     table.sort(newList, function(a,b)
    --         if a.Hero.UnitID == b.Hero.UnitID then
    --             local ajo = self.UnitDic:getCfgWithId[a.Hero.UnitID];
    --             local bjo = self.UnitDic:getCfgWithId[b.Hero.UnitID];
    --             return ajo.Rarity < bjo.Rarity
    --         else
    --             return a.Hero.UnitID < b.Hero.UnitID
    --         end
    --     end)
    -- end

    -- --正倒序
    -- if UDD == 1 then

    -- else
    --     newList = self:reverseTable(newList)
    -- end

    -- self.ShowList_Hero = newList;
end

function DormControllerLayer:reverseTable(tab)
    local tmp = {}
    for i = 1, #tab do
        local key = #tab
        tmp[i] = table.remove(tab)
    end

    return tmp
end

--确认选择角色
function DormControllerLayer:onConfHeroBtnClick()
    if self.HeroNow == nil then
        return
    end
    self:IntoHeroRoom(self.HeroNow.Hero.hid)
end

function DormControllerLayer:ForceJumpToHeroRoom(hid)
    self.HeroNow.Hero = GBIns:getHeroWithHeroId(hid)

    self.go_HeroType:SetActive(false)
    self.SortHeroBtn:SetActive(false)
    self.HaoGan:SetActive(true)
    self:SetAllTag(true)
    self:RefeshHeroFg(hid)

    self.anim:Play("Dorm_home", 0, 0)
end

function DormControllerLayer:JumpToHeroRoom(hid)
    self.HeroNow.Hero = GBIns:getHeroWithHeroId(hid)

    self:IntoHeroRoom(hid)
end

function DormControllerLayer:IntoHeroRoom(hid)
    self.go_HeroType:SetActive(false)
    self.SortHeroBtn:SetActive(false)
    self.HaoGan:SetActive(true)
    self:SetAllTag(true)
    self:RefeshHeroFg(hid)

    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            --删除一个返回键
            DD:DelOneBackBtn()
            self:ContiRefeshHero()
            self:UnLoadHeroFg()
        end, true, false)
    )

    self.anim:Play("Dorm_home", 0, 0)
end

--刷新角色信息
function DormControllerLayer:RefeshHeroInfo()
    local Hero = nil

    for i, v in pairs(GBIns:getHeroList()) do
        if v.hid == self.HeroNow.Hero.hid then
            Hero = v
        end
    end

    self.AddLove.gameObject:SetActive(false)

    local Love = self.FavorDic:getCfgById(Hero.love_lv)

    self.Exp = Hero.love_exp
    self.ExpNum = Love.favorable
    self.LoveLv = Hero.love_lv
    self.LoveSLv = Hero.love_slevel
    self.LastLv = Hero.love_lv

    if self.LoveLv == self.FavorDic.lvMax then
        self.Love.text = "MAX"
        self.hLv.text = self.FavorDic.lvMax
    else
        self.Love.text = Hero.love_exp .. "/" .. Love.favorable
        self.Love.color = Color(255, 255, 255, 255)
    end

    if self.ExpNum == 0 then
        self.LvCover:DOScaleX(0, 0.2)
    else
        self.LvCover:DOScaleX((self.Exp / self.ExpNum), 0.2)
    end

    if self.LoveLv < 10 then
        self.hLv.text = "0" .. self.LoveLv
    else
        self.hLv.text = self.LoveLv
    end

    self:SetWarning()
end

--加载角色spine
function DormControllerLayer:RefeshHeroFg(sid)
    if self.NowFg ~= nil and self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = self.NowFg
    --加载spine
    if GBIns:getHeroWithHeroId(self.NowFg).skin ~= 0 then
        fgName = self.NowFg .. "_" .. GBIns:getHeroWithHeroId(self.NowFg).skin
    end

    local _prefab = newSpine("home", fgName)
    if _prefab then
        self.Spine = _prefab
        self.Spine.transform:SetParent(self.transform)
        self.Spine.transform.localPosition = Vector3.zero
        self.Spine.transform.localScale = Vector3(1, 1, 1)
        self.Spine.transform.localPosition = Vector3(400, -50, 0)
        self.Spine.transform:SetSiblingIndex(1)
        if self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation") ~= nil then
            -- local sp = self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation")
            -- self.Spine.layer = 5;
            -- sp.gameObject.layer = 5;
        else
            -- local sp = self.Spine.transform:GetChild(0):GetComponent("SpriteRenderer")
            -- sp.gameObject.layer = 5;
        end
    end


    self:RefeshHeroInfo()
end

--卸载spine
function DormControllerLayer:UnLoadHeroFg()
    self.NowFg = 0
    if self.Spine ~= nil then
        destroy(self.Spine)
    end
    self.Spine = nil
end

--点击Spine
function DormControllerLayer:OnSpineClick()
    self:ShowTalk()

    if self.Spine ~= nil then
        local Spine = self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation")
        if Spine then
            local te = Spine.state:SetAnimation(0, "idle2", false)
            te:ClearComplete()

            te.Complete =
                te.Complete +
                Util.ToSpineEntryDelegate(
                    AsyncUI.action(function(_te)
                        self:BackToIdle()
                    end, true, false)
                )
        end
    end
end

--显示对话
function DormControllerLayer:ShowTalk()
    self.CVs = {}
    for i = 1, 7 do
        local cv = self.RoleCvDic:getCfgWithId(self.NowFg .. "_click" .. i)
        if cv ~= nil then
            table.insert(self.CVs, self.NowFg .. "_click" .. i)
        end
    end

    for i = 1, self.LoveLv do
        local cv = self.FavorDic:getCfgById(i).hero_sound
        if cv ~= "" then
            table.insert(self.CVs, self.NowFg .. cv)
        end
    end

    local ShowCV = self.CVs[math.random(#self.CVs)]

    if self.RoleCvDic:getCfgWithId(ShowCV) then
        self.anim_sayBox.gameObject:SetActive(false)
        self.anim_sayBox.gameObject:SetActive(true)
        LuaResManager:PlayVoice(ShowCV)
        self.tex_say.text = self.RoleCvDic:getCfgWithId(ShowCV).desc
        coroutine.start(AsyncUI.action(function()
            if not AsyncUI.step(1) then return end
            local height = self.rectTalkSay.sizeDelta.y + 40
            if height < 90 then
                height = 90
            end
            self.rectTalkBg.sizeDelta = Vector2(518, height)
            self.anim_sayBox:Play()
        end, true, false))
    end
end

function DormControllerLayer:BackToIdle()
    local te = self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation").state:SetAnimation(0, "idle1", true)
end

--筛选角色
function DormControllerLayer:onSortHeroBtnClick()
    -- SortScreenBoxLayer:New(1, self.transform, function()
    -- end)
    SortScreenBox:Show(
        true,
        0,
        AsyncUI.action(function()
            self:ContiRefeshHero()
        end, true, false),
        true
    )
end

---------------------------------------------------------------------------------------------礼物
---------------------------------------------------------------------------------------------礼物
---------------------------------------------------------------------------------------------礼物

--显示送礼按钮
function DormControllerLayer:OnGiftBtnClick()
    self.go_GiftType:SetActive(true)
    self.GiftLine:SetActive(true)
    self.coverBtn.gameObject:SetActive(true)
    self:SetAllTag(false)

    self:GetGiftList()
    self.SCView_Gift:NewScroll(
        self.go_Giftitem,
        #self.ShowList_Gift,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:_onRefeshGift(Tr_item, _ItemId + 1)
            
        end, true, false)
    )
    if #self.ShowList_Gift>0 then
        self.go_noGift:SetActive(false)
    else
        self.go_noGift:SetActive(true)
    end
    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onClosefGiftBtnClick()
        end, true, false)
    )

    self.coverBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onClosefGiftBtnClick()
        end, true, false)
    )

    self.AddGift_Tag:SetActive(false)
    self.GiveGiftBtn_can:SetActive(false)
    self.GiveGiftBtn_no:SetActive(true)

    self.Spine.transform:DOLocalMoveX(250, 0.5)
    -- self.BigBG.transform:DOLocalMoveX(-160, 0.5)

    --self.anim:Play("Dorm_Gift", 0, 0)
    self.anim:Play("Dorm_Skill", 0, 0)
end

--检查是否能送礼物

function DormControllerLayer:CanGiveGift()
    if self.LoveLv == nil or self.FavorDic.lvMax == nil then
        return
    end

    if self.LoveLv >= self.FavorDic.lvMax then
        PopBox:ShowPopID(20116)
        return
    end

    if self.GiftNow == nil then
        PopBox:ShowPopID(20122)
        return
    end

    if not (self.CanAddExpPosion) then
        PopBox:ShowPopID(20116)
        return
    end

    if self.cantGive then
        return
    end

    self:AddGift()
end

--确认赠送礼物
function DormControllerLayer:onConfGiftBtnClick()
    if self.GiftNow == nil then
        return
    end
    if self.LoveLv >= self.FavorDic.lvMax then
        return
    end
    if self.cantGive then
        return
    end

    if self.AddGiftNum == 0 then
        return
    end

    local items = {}
    items["" .. self.GiftNow.ItemId] = self.AddGiftNum
    GBIns:UseGiftItem(
        items,
        self.HeroNow.Hero.hid,
        AsyncUI.action(function()
            self.AddGift_Tag:SetActive(false)
            self:ShowTalk()
            self:RefeshHeroInfo()
            self:ContiRefeshGift()
            self:ShowTips(1.3)
            self.AddGiftNum = 0
            self.CanAddExpPosion = true
            self.LastLv = self.LoveLv
        end, true, false),
        AsyncUI.action(function()
            self.AddGift_Tag:SetActive(false)
            -- self:ShowTalk();
            self:RefeshHeroInfo()
            self:ContiRefeshGift()
            self.AddGiftNum = 0
            self.CanAddExpPosion = true
            self.LastLv = self.LoveLv
            self.cantGive = false
        end, true, false)
    )

    -- end,function()
    --     logError("购买失败")
    -- end)

end

function DormControllerLayer:ContiRefeshGift()
    local curItemId = 0
    if self.GiftNow ~= nil then
        curItemId = self.GiftNow.ItemId
    end

    self:GetGiftList()
    self.SCView_Gift:ContinueScroll(#self.ShowList_Gift)
        self.cantGive = true
    if #self.GiftItems>0 then
        self.go_noGift:SetActive(false)
    else
        self.go_noGift:SetActive(true)
    end

    if self.GiftNow ~= nil then
        if GBIns:getItemCountById(curItemId) == 0 then
            self.GiftNow = nil
            self.AddLove.text = ""
            self.GiveGiftBtn_can:SetActive(false)
            self.GiveGiftBtn_no:SetActive(true)
        else
            local bi = nil
            for k, v in pairs(self.GiftItems) do
                if v.ItemId ~= curItemId then
                    v:MakeSelect(false)
                else
                    v:MakeSelect(true)
                    bi = v
                end
            end
            self.GiftNow = bi
            if self.GiftNow then
                if self.GiftNow.OtherImg ~= nil and self.GiftNow.OtherImg.activeSelf then
                    self.AddLove.gameObject:SetActive(true)
                    self.AddLove.text = "+" .. self.GiftNow.ItemJO.value2
                else
                    self.AddLove.gameObject:SetActive(true)
                    self.AddLove.text = "+" .. self.GiftNow.ItemJO.value
                end
            else
                self.AddLove.text = ""
            end
        end
    else
        self.AddLove.text = ""
    end
end

--关闭赠送礼物
function DormControllerLayer:onClosefGiftBtnClick()

    --删除一个返回键
    DD:DelOneBackBtn()

    self.HaoGan:SetActive(true)
    self.go_GiftType:SetActive(false)
    self.GiftLine:SetActive(false)
    self.coverBtn.gameObject:SetActive(false)
    self:SetAllTag(true)

    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ContiRefeshHero()
        end, true, false)
    )

    self.GiftNow = nil

    self:RefeshHeroInfo()

    self.Spine.transform:DOLocalMoveX(400, 0.5)
    -- self.BigBG.transform:DOLocalMoveX(160, 0.5)

    self.anim:Play("Dorm_GiftBack", 0, 0)
end

--获取礼物列表
function DormControllerLayer:GetGiftList()
    --获取道具列表
    self.ShowList_Gift = {}
    self.GiftItems = {}

    local ItemDic = ItemDic.instance()

    for k, v in pairs(ItemDic.cfgs) do
        if GBIns:getItemCountById(v.id) > 0 then
            if v.type == 21 then
                local item = {
                    ItemID = v.id,
                    Count = GBIns:getItemCountById(v.id)
                }
                table.insert(self.ShowList_Gift, item)
            end
        end
    end

    --按ID排序
    table.sort(
        self.ShowList_Gift,
        AsyncUI.action(function(a, b)
            return a.ItemID < b.ItemID
        end, true, false)
    )

    --正倒序
    if self.SortGift == 1 then
        self.ShowList_Gift = self:reverseTable(self.ShowList_Gift)
    end

    local HeroJo = self.UnitDic:getCfgWithId(self.HeroNow.Hero.hid)
    local favorGift = {}

    for i, v in ipairs(self.ShowList_Gift) do
        for _i, _v in pairs(HeroJo.Gifts) do
            if _v == v.ItemID then
                table.insert(favorGift, v)
            end
        end
    end

    for i, v in ipairs(self.ShowList_Gift) do
        for j = 1, #favorGift do
            if favorGift[j].ItemID == v.ItemID then
                table.remove(self.ShowList_Gift, i)
            end
        end
    end

    for i, v in ipairs(self.ShowList_Gift) do
        table.insert(favorGift, v)
    end

    self.ShowList_Gift = favorGift
end

--排序礼物
function DormControllerLayer:onGiftSortBtnClick()
    self.GiveGiftBtn_can:SetActive(false)
    self.GiveGiftBtn_no:SetActive(true)
    self.GiftNow = nil
    if self.SortGift == 0 then
        self.SortGift = 1
    else
        self.SortGift = 0
    end

    self.GiftNow = nil
    self:ContiRefeshGift()
    self.cantGive = false
end

function DormControllerLayer:_onRefeshGift(_transform, ItemId)
    if #self.ShowList_Gift>0 then
        self.go_noGift:SetActive(false)
    else
        self.go_noGift:SetActive(true)
    end
    local item = self.ShowList_Gift[ItemId]
    local bi = SimpleItem:SetItem(_transform, item.Count, item.ItemID, 0)

    bi:setClickFunc(
        AsyncUI.action(function(_bi)
            self:MakeSelectGift(_bi)
        end, true, false)
    )

    bi:setLongPressFunc(
        AsyncUI.action(function(_bi)
            local itemJo = self.ItemDic:getItemCfgWithId(item.ItemID)
            local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc
            InfoBox:ShowContent(txt, _bi.transform.position)
        end, true, false)
    )

    table.insert(self.GiftItems, bi)

    if self.GiftNow ~= nil and self.GiftNow.ItemId == bi.ItemId then
        bi:MakeSelect(true)
    else
        bi:MakeSelect(false)
    end

    local HeroJo = self.UnitDic:getCfgWithId(self.HeroNow.Hero.hid)

    for _i, _v in pairs(HeroJo.Gifts) do
        if _v == item.ItemID then
            bi:SetOtherImg(true)
        end
    end

end

function DormControllerLayer:MakeSelectGift(_bi)
    for k, v in pairs(self.GiftItems) do
        v:MakeSelect(false)
    end
    _bi:MakeSelect(true)

    if self.GiftNow ~= nil then
        if self.GiftNow == _bi then
            _bi:MakeSelect(false)
            self.GiftNow = nil
            self.GiveGiftBtn_can:SetActive(false)
            self.GiveGiftBtn_no:SetActive(true)
            self.AddLove.gameObject:SetActive(false)
        else
            self.GiftNow = _bi
            self.GiveGiftBtn_can:SetActive(true)
            self.GiveGiftBtn_no:SetActive(false)
            if self.GiftNow.OtherImg ~= nil and self.GiftNow.OtherImg.activeSelf then
                self.AddLove.gameObject:SetActive(true)
                self.AddLove.text = "+" .. self.GiftNow.ItemJO.value2
            else
                self.AddLove.gameObject:SetActive(true)
                self.AddLove.text = "+" .. self.GiftNow.ItemJO.value
            end
        end
    else
        self.GiftNow = _bi
        self.GiveGiftBtn_can:SetActive(true)
        self.GiveGiftBtn_no:SetActive(false)
        if self.GiftNow.OtherImg ~= nil and self.GiftNow.OtherImg.activeSelf then
            self.AddLove.gameObject:SetActive(true)
            self.AddLove.text = "+" .. self.GiftNow.ItemJO.value2
        else
            self.AddLove.gameObject:SetActive(true)
            self.AddLove.text = "+" .. self.GiftNow.ItemJO.value
        end
    end
end

--增加送礼物数，动态算等级
function DormControllerLayer:AddGift()
    local itemOwnCount = GBIns:getItemCountById(self.GiftNow.Item.itemId)
    if self.AddGiftNum >= itemOwnCount then
        PopBox:ShowPopID(20157)
        return
    end
    self.AddGift_Tag:SetActive(true)
    self.AddGiftNum = self.AddGiftNum + 1 --使用的道具数

    if self.AddGiftNum >= itemOwnCount then
        self.AddGiftNum = itemOwnCount
    end

    self.GiftNow:refreshCount(itemOwnCount - self.AddGiftNum)

    self.AddGift_Img.sprite = self.GiftNow.Icon.sprite
    self.AddGift_Num.text = "x" .. self.AddGiftNum

    local OneExp = 0
    if self.GiftNow.OtherImg ~= nil and self.GiftNow.OtherImg.activeSelf then
        OneExp = self.GiftNow.ItemJO.value2
    else
        OneExp = self.GiftNow.ItemJO.value
    end

    local leftExp = self.AddGiftNum * OneExp
    self.AddLove.text = "+" .. leftExp

    local perTime = 0.1
    self.waitTime = 0
    if self.Tws ~= nil then
        for i, v in ipairs(self.Tws) do
            v:Kill()
        end
    end
    self.Tws = {}
    local tw = nil

    local addLv = 0
    local e_now = self.Exp
    local e_max = self.FavorDic:getCfgById(self.LoveLv + addLv).favorable
    while leftExp + e_now >= e_max do
        addLv = addLv + 1

        leftExp = leftExp - (e_max - e_now)

        e_now = 0
        --判断是否超过等级上限
        if self.LoveLv + addLv == self.FavorDic.lvMax then
            self.CanAddExpPosion = false
            self.Love.text = "MAX"
            self.hLv.text = self.FavorDic.lvMax
            leftExp = 0
            break
        end

        e_max = self.FavorDic:getCfgById(self.LoveLv + addLv).favorable
    end

    if not (self.GiveGiftEff.activeSelf) then
        self.GiveGiftEff:SetActive(true)
        if self.co ~= nil then
            coroutine.stop(self.co)
            self.co = nil
        end
        self.co =
            coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(1) then return end
                self.GiveGiftEff:SetActive(false)
            end, true, false),
            self.transform
        )
    end

    if addLv == 0 then
        if self.LoveLv < 10 then
            self.hLv.text = "0" .. self.LoveLv
        else
            self.hLv.text = self.LoveLv
        end

        local tw = self.LvCover:DOScaleX(((e_now + leftExp) / e_max), perTime)
        table.insert(self.Tws, tw)
        self.waitTime = self.waitTime + perTime + 0.1
    else
        for i = self.LastLv, self.LoveLv + addLv - 1 do
            self.LastLv = self.LastLv + 1
            local tw =
                self.LvCover:DOScaleX(1, perTime):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.LvCover:DOScaleX(0, 0.001)
                        if self.LastLv < 10 then
                            self.hLv.text = "0" .. self.LastLv
                        else
                            if self.LoveLv + addLv == self.FavorDic.lvMax then
                                self.hLv.text = self.FavorDic.lvMax
                            else
                                self.hLv.text = self.LastLv
                            end
                        end
                        if not (self.LvUpEff.activeSelf) then
                            self.LvUpEff:SetActive(true)
                            self.LvUpEff:SetActive(true)
                            if self.coroutine ~= nil then
                                coroutine.stop(self.coroutine)
                                self.coroutine = nil
                            end
                            self.coroutine =
                                coroutine.start(
                                AsyncUI.action(function()
                                    if not AsyncUI.wait(1.5) then return end
                                    self.LvUpEff:SetActive(false)
                                end, true, false),
                                self.transform
                            )
                        end
                        --加入升级提示
                        if self.FavorDic:getCfgById(self.LastLv - 1).hero_stage == 0 then
                            self.ShowTip[1] = 1
                        else
                            self.ShowTip[2] = 1
                            self.ShowTip[3] = 1
                        end

                        -- PopBox:ShowPopID(20126)
                    end, true, false)
                )
            )
            table.insert(self.Tws, tw)
            self.waitTime = self.waitTime + perTime + 0.1
        end

        local tw = self.LvCover:DOScaleX((leftExp / e_max), perTime):SetDelay(self.waitTime)
        table.insert(self.Tws, tw)
        self.waitTime = self.waitTime + perTime + 0.1
    end

    if self.LoveLv + addLv == self.FavorDic.lvMax then
        self.hLv.text = self.FavorDic.lvMax
        self.Love.text = "MAX"
    else
        if self.LoveLv + addLv < 10 then
            self.hLv.text = "0" .. self.LoveLv + addLv
        else
            self.hLv.text = self.LoveLv + addLv
        end
        self.Love.text = e_now + leftExp .. "/" .. e_max
        self.Love.color = Color(255, 255, 255, 255)
    end
end

---------------------------------------------------------------------------------------------好感技能
---------------------------------------------------------------------------------------------好感技能
---------------------------------------------------------------------------------------------好感技能

--显示好感技能按钮
function DormControllerLayer:OnSkillBtnClick()
    self.go_SkillType:SetActive(true)
    self.coverBtn.gameObject:SetActive(true)
    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onClosefSkillBtnClick()
        end, true, false)
    )

    self.coverBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onClosefSkillBtnClick()
        end, true, false)
    )

    self:SetAllTag(false)

    self:RefeshSkill()

    self.Spine.transform:DOLocalMoveX(250, 0.5)
    -- self.BigBG.transform:DOLocalMoveX(-160, 0.5)

    self.anim:Play("Dorm_Skill", 0, 0)

    self.ContinueChose = false
end

--关闭好感技能按钮
function DormControllerLayer:onClosefSkillBtnClick()

    --删除一个返回键
    DD:DelOneBackBtn()

    self.coverBtn.gameObject:SetActive(false)

    self.backBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ContiRefeshHero()
        end, true, false)
    )

    self.HaoGan:SetActive(true)
    self.go_SkillType:SetActive(false)
    self.SkillCheckOut:SetActive(false)
    self:SetAllTag(true)

    self.Spine.transform:DOLocalMoveX(400, 0.5)
    -- self.BigBG.transform:DOLocalMoveX(160, 0.5)

    self:RefeshHeroInfo()

    self.anim:Play("Dorm_home", 0, 0)
end

--刷新好感技能页面
function DormControllerLayer:RefeshSkill()
    self:RefeshTitle()
    local Hero = nil

    local heroList = GBIns:getHeroList()
    for k, v in pairs(heroList) do
        if self.HeroNow.Hero.hid == v.hid then
            Hero = v
        end
    end
    --专属纪年配置
    local properDress = DressConfig.instance():getProperDressByHeroid(self.HeroNow.Hero.hid)

    self.DormDressItem:SetItem(
        self.HeroNow.Hero.hid,
        self.LoveLv,
        self.LoveSLv,
        properDress,
        AsyncUI.action(function()
            self:CheckOutSkill(4)
        end, true, false)
    )
    self.DormDressItem:SetCheck(false)

    for i, v in ipairs(self.SkillItems) do
        v:SetItem(
            i,
            self.LoveLv,
            self.LoveSLv,
            AsyncUI.action(function(_DS)
                if _DS then
                    self:CheckOutSkill(_DS.Index)
                end
            end, true, false)
        )
        v:SetCheck(false)
    end
end

--点击技能展开
function DormControllerLayer:CheckOutSkill(index)
    self.DormDressItem:SetCheck(false)

    for i, v in ipairs(self.SkillItems) do
        v:SetCheck(false)
    end

    if index ~= nil then
        if self.nowSkillIndex == index and not (self.ContinueChose) then
            if self.SkillCheckOut.activeSelf then
                self.SkillCheckOut:SetActive(false)
                self.HaoGan:SetActive(true)
                self.anim:Play("Dorm_SkilClose", 0, 0)
                return
            end
        end

        self.nowSkillIndex = index
    end

    if self.SkillCheckOut.activeSelf then
        self.anim:Play("Dorm_SkillChange", 0, 0)
    else
        self.anim:Play("Dorm_SkillOut", 0, 0)
    end

    self.SkillCheckOut:SetActive(true)
    self.HaoGan:SetActive(false)
    self.CanEnable1.gameObject:SetActive(false)
    self.CanEnable2.gameObject:SetActive(false)

    for i, v in ipairs(self.CostItems) do
        v.gameObject:SetActive(false)
    end

    if self.nowSkillIndex == 4 then
        self.SkillInfoType:SetActive(false)
        self.DressInfoType:SetActive(true)

        local NowDressItem = self.DormDressItem
        NowDressItem:SetCheck(true)
        self.CheckOut_Lv.text = NowDressItem.DressLV
        self.CheckOut_LvMax.text = MaxDressStar

        for i = 1, MaxDressStar do
            self.NowStarts[i].sprite = DD.Atlas:get_Item("star1")
            self.NextStarts[i].sprite = DD.Atlas:get_Item("star1")
        end

        if NowDressItem.NextDress ~= nil then
            self.NextInfo2:SetActive(true)
            self.CostItem:SetActive(true)

            if NowDressItem.NowDress == nil then
                self.CheckOut_Name.text = NowDressItem.Name.text
            else
                self.CheckOut_Name.text = NowDressItem.Name.text
                for i = 1, NowDressItem.DressLV do
                    self.NowStarts[i].sprite = DD.Atlas:get_Item("star2")
                end
            end

            local num = 0
            if NowDressItem.DressLV + 1 <= MaxDressStar then
                num = NowDressItem.DressLV + 1
            else
                num = NowDressItem.DressLV
            end

            for i = 1, num do
                self.NextStarts[i].sprite = DD.Atlas:get_Item("star2")
            end

            local costInfo = NowDressItem.NextDress.Costs[1]

            if GBIns:getGold() >= costInfo.count then
                self.EnableCost.text = "<color=#ff0>" .. costInfo.count .. "</color>"
            else
                self.EnableCost.text = "<color=#f00>" .. costInfo.count .. "</color>"
            end

            local ItemDic = ItemDic.instance()
            local IJO = ItemDic:getItemCfgWithId(costInfo.itemId)
            if DD.SkillAtlas:ContainsKey(IJO.icon) then
                self.EnableCostImg.sprite = DD.SkillAtlas:get_Item(IJO.icon)
                self.EnableCostImg:SetNativeSize()
            end

            -- for i=1,NowDressItem.NextDress.Costs.Count - 1 do
            for i, item in ipairs(NowDressItem.NextDress.Costs) do
                if item.itemId ~= 1 then
                    local hideJumpPms = nil
                    --各种协议
                    if item.itemId > 2200 and item.itemId < 2230 then
                        hideJumpPms = {"16|1"}
                    end
                    local bi =
                        CostItem:SetItem(
                        self.CostItems[i],
                        item.count,
                        item.itemId,
                        AsyncUI.action(function(_bi)
                            --点击
                            -- InfoBox:ShowContentBig(item.itemId)
                            local count = GBIns:getItemCountById(item.itemId)
                            ItemGetBoxD:RefeshInfo(item.itemId, count, AsyncUI.action(function()
                                _bi:refreshCount(GBIns:getItemCountById(item.itemId))
                            end, true, false), AsyncUI.action(function(  )
                                self:onBackHomeBtnClick()
                            end, true, false), AsyncUI.action(function(b)
                                self.gameObject:SetActive(b)
                            end, true, false), hideJumpPms)
                        end, true, false),
                        AsyncUI.action(function(_bi)
                            local itemJo = self.ItemDic:getItemCfgWithId(item.itemId)
                            local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc
                            InfoBox:ShowContent(txt, _bi.transform.position)
                        end, true, false)
                    )
                    bi.gameObject:SetActive(true)
                end
            end

            if NowDressItem.select.gameObject.activeSelf then
                self.EnableBtn_can:SetActive(true)
                self.EnableBtn_no:SetActive(false)
                self.EnableBtn_tex.text = GetUITransTex(10346)
            else
                self.EnableBtn_can:SetActive(false)
                self.EnableBtn_no:SetActive(true)
                self.EnableBtn_tex.text = GetUITransTex(10347)
                if self.LoveLv >= NowDressItem.NextDress.cond then
                    self.CanEnable2.gameObject:SetActive(true)
                    self.CanEnable2.text = GetUITransTex(10353)
                else
                    self.CanEnable1.gameObject:SetActive(true)
                    local str = GetUITransTex(10470)
                    if not string.IsNullOrEmpty(str) then
                        self.CanEnable1.text = string.format(str, NowDressItem.NextDress.cond)
                    end
                end
            end
        else
            self.CheckOut_Name.text = NowDressItem.Name.text
            for i = 1, NowDressItem.DressLV do
                self.NowStarts[i].sprite = DD.Atlas:get_Item("star2")
            end
            self.NextInfo2:SetActive(false)
            self.CostItem:SetActive(false)
            self.EnableBtn_can:SetActive(false)
            self.EnableBtn_no:SetActive(true)
            self.EnableBtn_tex.text = GetUITransTex(10471)
        end
    else
        self.SkillInfoType:SetActive(true)
        self.DressInfoType:SetActive(false)

        local NowSkillItem = self.SkillItems[self.nowSkillIndex]

        self.CheckOut_Lv.text = NowSkillItem.SkillLV
        self.CheckOut_LvMax.text = #NowSkillItem.Skills

        NowSkillItem:SetCheck(true)

        if NowSkillItem.NextSkill ~= nil then
            self.NextInfo:SetActive(true)
            self.CostItem:SetActive(true)

            if NowSkillItem.NowSkill == nil then
                self.CheckOut_Name.text = NowSkillItem.NextSkill.DescInfos[1]
                self.Info1.text = GetUITransTex(10323)
            else
                self.CheckOut_Name.text = NowSkillItem.NowSkill.DescInfos[1]
                self.Info1.text = NowSkillItem.NowSkill.DescInfos[2]
            end

            self.Info2.text = NowSkillItem.NextSkill.DescInfos[2]

            if GBIns:getGold() >= NowSkillItem.NextSkill.Costs[1].count then
                self.EnableCost.text = "<color=#ff0>" .. NowSkillItem.NextSkill.Costs[1].count .. "</color>"
            else
                self.EnableCost.text = "<color=#f00>" .. NowSkillItem.NextSkill.Costs[1].count .. "</color>"
            end
            local ItemDic = ItemDic.instance()
            local IJO = ItemDic:getItemCfgWithId(NowSkillItem.NextSkill.Costs[1].itemId)
            if DD.SkillAtlas:ContainsKey(IJO.icon) then
                self.EnableCostImg.sprite = DD.SkillAtlas:get_Item(IJO.icon)
                self.EnableCostImg:SetNativeSize()
            end

            local indexCost = 1
            for i, item in ipairs(NowSkillItem.NextSkill.Costs) do
                if item.itemId ~= 1 then
                    local hideJumpPms = nil
                    --各种协议
                    if item.itemId > 2200 and item.itemId < 2230 then
                        hideJumpPms = {"16|1"}
                    end
                    local bi =
                        CostItem:SetItem(
                        self.CostItems[i],
                        item.count,
                        item.itemId,
                        AsyncUI.action(function(_bi)
                            --点击
                            -- InfoBox:ShowContentBig(item.itemId)
                            local count = GBIns:getItemCountById(item.itemId)
                            ItemGetBoxD:RefeshInfo(item.itemId, count, AsyncUI.action(function()
                                _bi:refreshCount(GBIns:getItemCountById(item.itemId))
                            end, true, false), AsyncUI.action(function(  )
                                self:onBackHomeBtnClick()
                            end, true, false), AsyncUI.action(function(b)
                                self.gameObject:SetActive(b)
                            end, true, false), hideJumpPms)
                        end, true, false),
                        AsyncUI.action(function(_bi)
                            local itemJo = self.ItemDic:getItemCfgWithId(item.itemId)
                            local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc
                            InfoBox:ShowContent(txt, _bi.transform.position)
                        end, true, false)
                    )

                    bi.gameObject:SetActive(true)
                    indexCost = indexCost + 1
                end
            end

            if NowSkillItem.select.gameObject.activeSelf then
                self.EnableBtn_can:SetActive(true)
                self.EnableBtn_no:SetActive(false)
                self.EnableBtn_tex.text = GetUITransTex(10346)
            else
                self.EnableBtn_can:SetActive(false)
                self.EnableBtn_no:SetActive(true)
                self.EnableBtn_tex.text = GetUITransTex(10347)
                if self.LoveLv >= NowSkillItem.NextSkill.cond then
                    self.CanEnable2.gameObject:SetActive(true)
                    self.CanEnable2.text = GetUITransTex(10353)
                else
                    self.CanEnable1.gameObject:SetActive(true)
                    self.CanEnable1.text = string.format(GetUITransTex(10470), NowSkillItem.NextSkill.cond)
                end
            end
        else
            self.CheckOut_Name.text = NowSkillItem.NowSkill.DescInfos[1]
            self.Info1.text = NowSkillItem.NowSkill.DescInfos[2]
            self.NextInfo:SetActive(false)
            self.CostItem:SetActive(false)
            self.EnableBtn_can:SetActive(false)
            self.EnableBtn_no:SetActive(true)
            self.EnableBtn_tex.text = GetUITransTex(10471)
        end
    end
end

--点击激活好感度技能按钮
function DormControllerLayer:onEnableBtnClick()
    if self.EnableBtn_can.activeSelf then
        GBIns:lvupFavorSkill(
            self.HeroNow.Hero.hid,
            AsyncUI.action(function()
                PopBox:ShowPopID(20126)
                self:RefeshTitle()
                self:RefeshHeroInfo()
                self:RefeshSkill()
                -- self:CheckOutSkill(nil)
                self:ContinueCheckSkill()
            end, true, false),
            AsyncUI.action(function()
                PopBox:ShowPopID(20115)
            end, true, false)
        )
    else
        if self.EnableBtn_tex.text == GetUITransTex(10471) then
            PopBox:ShowPopID(20117)
        else
            -- PopBox:ShowPopID(20118)
            local NowSkillItem = self.SkillItems[self.nowSkillIndex]
            if NowSkillItem then
                local str = string.format(GetUITransTex(10470), NowSkillItem.NextSkill.cond)
                PopBox:ShowPopTex(str)
            end
            if self.nowSkillIndex == 4 then
                if self.DormDressItem.NextDress ~= nil then
                    if self.LoveLv > self.DormDressItem.NextDress.cond then
                        PopBox:ShowPopID(20124)
                        return
                    end
                elseif self.LoveLv == self.FavorDic.lvMax then
                    PopBox:ShowPopID(20124)
                    return
                end
            else
                if self.SkillItems[self.nowSkillIndex].NextSkill ~= nil then
                    if self.LoveLv > self.SkillItems[self.nowSkillIndex].NextSkill.cond then
                        PopBox:ShowPopID(20124)
                        return
                    end
                elseif self.LoveLv == self.FavorDic.lvMax then
                    PopBox:ShowPopID(20124)
                    return
                end
            end
        end
    end
end

--继续选择可升级按钮
function DormControllerLayer:ContinueCheckSkill()
    self.ContinueChose = true
    if self.LoveSLv == self.FavorSkillDic.lvMax then
        self:CheckOutSkill(4)
        return
    end

    if self.DormDressItem.select.activeSelf then
        self:CheckOutSkill(4)
        return
    else
        for i, v in ipairs(self.SkillItems) do
            if v.select.activeSelf then
                self:CheckOutSkill(v.Index)
                return
            end
        end
    end
end

---------------------------------------------------------------------------------------------个人副本
---------------------------------------------------------------------------------------------个人副本
---------------------------------------------------------------------------------------------个人副本

--点击个人副本按钮
function DormControllerLayer:onPveBtnClick()
    return AsyncUI.run(function()
    -- if true then
    --     PopBox:ShowPopID(20123)
    --     return
    -- end

    local HeroJO = self.UnitDic:getCfgWithId(self.HeroNow.Hero.hid)

    for i = 1, self.FavorDic.lvMax do
        if self.FavorDic:getCfgById(i).hero_stage ~= nil then
            if self.LoveLv < i then
                PopBox:ShowPopID(20123)
            else

                FavorFrom = self.HeroNow.Hero.hid .. "|" .. HeroJO.hero_story
                local pveController =
                    AsyncUI.new(PveControllerLayer, getRootPos(), 1, AsyncUI.action(function()
                        FavorFrom = nil
                        self.NowFg = nil
                        self.gameObject:SetActive(true)
                        self.anim:Play("Dorm_home", 0, 0)
                        self:onConfHeroBtnClick()
                    end, true, false), AsyncUI.action(function()
                        FavorFrom = nil
                        self:onBackHomeBtnClick()
                    end, true, false))
    self.gameObject:SetActive(false)
                pveController.RuleBtnType = 7
                break
            end
        end
    end

    end)
end

--设置提醒
function DormControllerLayer:SetWarning()
    local HeroJO = self.UnitDic:getCfgWithId(self.HeroNow.Hero.hid)
    local Stages = self.ChapterDic:getCfgWithId(HeroJO.hero_story).StageIds

    self.Warning_S:SetActive(false)
    self.Warning_P:SetActive(false)

    local loveSkillCfgs = self.FavorSkillDic:getCfgs()

    for itemk, itemv in pairs(loveSkillCfgs) do
        if itemv.cond == self.LoveLv then
            if self.LoveSLv < itemv.id then
                local skillCfg = self.FavorSkillDic:getCfgById(self.LoveSLv + 1)
                if skillCfg then
                    local showNew = true
                    for k, v in pairs(skillCfg.Costs) do
                        local ownCnt = GBIns:getItemCountById(v.itemId)
                        if ownCnt < v.count then
                            showNew = false
                            break
                        end
                    end
                    self.Warning_S:SetActive(showNew)
                end
            end
            break
        end
    end

    local cfgs = self.FavorDic.cfgs

    -- while iter:MoveNext() do
    for itemk, itemv in pairs(cfgs) do
        if self.LoveLv >= itemv.id then
            if itemv.hero_stage ~= nil then
                local Stage = GBIns:getStageWithSId(Stages[itemv.hero_stage])
                if Stage ~= nil then
                    if Stage.cond1 <= 0 then
                        self.Warning_P:SetActive(true)
                        return
                    end
                end
            end
        end
    end
end

--弹框解锁新功能
function DormControllerLayer:ShowTips(wait)
    if true then
        self.cantGive = false
        return
    end

    if self.co2 ~= nil then
        coroutine.stop(self.co2)
        self.co2 = nil
    end
    self.co2 =
        coroutine.start(
        AsyncUI.action(function()
            if #self.ShowTip ~= 0 then
                if not AsyncUI.wait(wait) then return end
            end
            for i, v in ipairs(self.ShowTip) do
                if v == 1 then
                    if i == 1 then
                        --好感技能
                        self.ShowTip[i] = 0
                        AsyncUI.new(NewTipsBox, self.transform, GetUITransTex(10516), AsyncUI.action(function()
                                self:ShowTips(0)
                            end, true, false))
                        return
                    elseif i == 2 then
                        --个人副本
                        self.ShowTip[i] = 0
                        AsyncUI.new(NewTipsBox, self.transform, GetUITransTex(10517), AsyncUI.action(function()
                                self:ShowTips(0)
                            end, true, false))
                        return
                    elseif i == 3 then
                        --个人语音
                        self.ShowTip[i] = 0
                        AsyncUI.new(NewTipsBox, self.transform, GetUITransTex(10518), AsyncUI.action(function()
                                self:ShowTips(0)
                            end, true, false))
                        return
                    end
                end
                self.cantGive = false
            end
        end, true, false),
        self.transform
    )
end

function DormControllerLayer:onDestroy()
    if self.co then
        coroutine.stop(self.co)
        self.co = nil
    end

    if self.co2 then
        coroutine.stop(self.co2)
        self.co2 = nil
    end

    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end

    if self.Tws ~= nil then
        for i, v in ipairs(self.Tws) do
            v:Kill()
        end
    end
end


AsyncUI.install(DormControllerLayer, "ControllerLayer.DormControllerLayer", 4, true)
return DormControllerLayer

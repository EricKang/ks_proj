local AsyncUI = require("Utils.AsyncUI")
local CharControllerLayerNew = {}

CharControllerLayerNew.__index = CharControllerLayerNew

local LuaResManager = require("Utils.LuaResManager")
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"
local MenuTagItem = import(".MenuTag.MenuTagItem")
local GBLua = import("Entity.GBLua")
local UnitJoConfig = require "Config.UnitConfig"
local SystemInfoBoardLayer = import(".TwoStageBox.SystemInfoBoardLayer")

local SkinUI = import(".Char.SkinUI")
local CharFgUI = import(".Char.CharFgUI")

local CharBase = import(".CharNew.CharBase")
local CharFetter = import(".CharNew.CharFetter")
local CharLvUp = import(".CharNew.CharLvUp")
-- local CharStarUp= import(".CharNew.CharStarUp");
local CharSkillUp = import(".CharNew.CharSkillUp")
local StarUpPanel = import(".Char.StarUpPanel")

function CharControllerLayerNew:New(parentTransform, hlist, hidx, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, CharControllerLayerNew)
    self.parentTransform = parentTransform
    self.hlist = hlist
    self.hidx = hidx
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = CharControllerLayerNew
    return AsyncUI.begin(self, "ControllerLayer.CharControllerLayerNew", AsyncUI.pack(parentTransform, hlist, hidx, onfinished, onAllfinish), onloadcomplete)
end

function CharControllerLayerNew:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Char/CharControllerNew",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function CharControllerLayerNew:afterpreload(parentTransform, hlist, hidx, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Char",
        "CharControllerNew",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            --copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)

            local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
            self.gameObject.name = "CharController(Clone)"

            local jbs = self.transform:GetComponentsInChildren(typeof(LG.JButton))
            for i = 0, jbs.Length - 1 do
                local jb = jbs:GetValue(i)
                jb:SetOnTouchDownActionLuaCallback(
                    AsyncUI.action(function()
                        self.DragEnable = false
                    end, true, false)
                )
                jb:SeOnTouchUpActionLuaCallback(
                    AsyncUI.action(function()
                        self.DragEnable = true
                    end, true, false)
                )
            end
        end, true, false)
    )

    --返回按钮
    local backBtn =
        Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.gameObject.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    --标题栏货币
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title/curRoot"),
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

    self.logoImg = self.transform:Find("logo"):GetComponent("Image")

    -- local mat1 = self.transform:Find("mat1")
    -- self.colorAdjustMat = self.transform:Find("mat1"):GetComponent("Image").material
    -- mat1.gameObject:SetActive(false)

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    --角色spine预览
    self.charFgUI = CharFgUI:New(self.transform:Find("FgUI").gameObject, self)

    --角色皮肤预览
    self.skinUI =
        SkinUI:New(
        self.transform:Find("SkinUI").gameObject,
        AsyncUI.action(function()
            -- body
            self:OnCloseSkinClick()
        end, true, false),
        AsyncUI.action(function(id)
            -- body
            self:ForceLoadHeroFg(id)
        end, true, false),
        AsyncUI.action(function()
            -- body
            self:ReLoadHeroFg()
        end, true, false)
    )

    --Tag页
    local trTag = self.transform:Find("menu/btns/Mask/List")
    local infoTags1 = MenuTagItem:SetItem(trTag:Find("TypeItems1").gameObject)
    local infoTags2 = MenuTagItem:SetItem(trTag:Find("TypeItems2").gameObject)
    local infoTags3 = MenuTagItem:SetItem(trTag:Find("TypeItems3").gameObject)
    local infoTags4 = MenuTagItem:SetItem(trTag:Find("TypeItems4").gameObject)
    local infoTags5 = MenuTagItem:SetItem(trTag:Find("TypeItems5").gameObject)
    infoTags1.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
            self:ShowFg(false)
        end, true, false)
    )
    infoTags2:setRedPointCheckFunc(AsyncUI.action(function ()
       return GBIns:CheckShiliRewardRedPoint()
    end, true, false))
    infoTags2:checkRedPoint()
    infoTags2.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
            self:ShowFg(false)
        end, true, false)
    )
    infoTags3.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
            self:ShowFg(false)
        end, true, false)
    )
    infoTags4.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(4)
            self:ShowFg(false)
        end, true, false)
    )
    infoTags5.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(5)
           
        end, true, false)
    )
    SystemLock:New(infoTags2.transform:Find("sysLock"), "fetter", infoTags2.gameObject:GetComponent("JButton"))
    SystemLock:New(infoTags3.transform:Find("sysLock"), "roleLvUp", infoTags3.gameObject:GetComponent("JButton"))
    SystemLock:New(infoTags4.transform:Find("sysLock"), "roleStarUp", infoTags4.gameObject:GetComponent("JButton"))
    SystemLock:New(infoTags5.transform:Find("sysLock"), "talent", infoTags5.gameObject:GetComponent("JButton"))
    self.MenuTags = {}
    table.insert(self.MenuTags, infoTags1)
    table.insert(self.MenuTags, infoTags2)
    table.insert(self.MenuTags, infoTags3)
    table.insert(self.MenuTags, infoTags4)
    table.insert(self.MenuTags, infoTags5)
    self.NowSelectTagIndex = 0

    self.UnitJoDic = UnitJoConfig.instance()
    self.cherolist = hlist --需要传参进来
    self.ShowIndex = hidx --需要传参进来
    if #self.cherolist > 1 then
        self.onlyone = false
    else
        self.onlyone = true
    end
    local hid = self.cherolist[self.ShowIndex]
    local hinfo = GBIns:getHeroById(hid)
    self.HInfo = hinfo
    self.FristIn = true
    self.isupdown = false
    self.movepos = 0
    self.LoopShowold = Vector3(0, 0, 0)
    self.Spine = nil

    self.charInfoRoot = self.transform:Find("Up").gameObject
    self.spineRoot = self.transform:Find("Up/Mask/INFO")
    self.charBase =
        CharBase:New(
        self.transform:Find("Up/Mask/INFO/Base").gameObject,
        AsyncUI.action(function(h)
            self:OnSkinClick(h)
        end, true, false),
        AsyncUI.action(function(hid)
            self:onViewClick(hid)
        end, true, false),
        AsyncUI.action(function(hid)
            self:onCharmClick(hid)
        end, true, false)
    )
    self.CharFetter = CharFetter:New(self.transform:Find("Up/Mask/INFO/Fetter").gameObject,AsyncUI.action(function (  )
        self.gameObject:SetActive(true)
        infoTags2:checkRedPoint()
    end, true, false),AsyncUI.action(function ()
        --destroy(self.gameObject)
        self:onAllfinish()
    end, true, false),AsyncUI.action(function ()
        self:Show(false)
    end, true, false))
    self.CharLvUp = CharLvUp:New(self.transform:Find("Up/Mask/INFO/LvUp").gameObject, self)
    self.CharStarUp = StarUpPanel:New(self.transform:Find("Up/Mask/INFO/StarUp"), self)
    self.CharSkillUp = CharSkillUp:New(self.transform:Find("Up/Mask/INFO/SkillUp").gameObject, self,handler(self,self.HideFg),handler(self,self.ShowFg))
    self.goTitle = self.transform:Find("title").gameObject
    self.goMenu = self.transform:Find("menu").gameObject
    self.skillbg = self.transform:Find("bg/skillbg").gameObject
    self.skillbg:SetActive(false)

    self.bg1 = self.transform:Find("bg").gameObject
    self.bg2 = self.transform:Find("bg_2").gameObject
    self.bg3 = self.transform:Find("bg_3").gameObject
    self.bg4 = self.transform:Find("bg_4").gameObject

    --[[
    self.tr_upRoot = self.transform:Find("Up/Mask/INFO")
    self.charInfo=CharInfo:New(self.tr_upRoot.gameObject,self.HInfo,function( hero )
        -- body
        self:OnSkinClick(hero);
    end,function (  )
        -- body
        self.Cur:RefeshTitle();
    end,function (  )
        -- body
        self:SetSpine();
    end, self);
    ]]
    self.fgPosNow = Vector3(40, -21, 0)
    self.BasefgPosNow = Vector3(40, -21, 0)
    self.go_fg = nil
    self.TwHeroFg = nil
    self.SelectSpineId = 0
    self.canDrag = true
     --用于升星动画

    self.DragEnable = true

    self:Show(true)

    return self

end

--显示系统规则
function CharControllerLayerNew:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg({27, 28, 29, 30, 31}, nil)
end

function CharControllerLayerNew:OnSkinClick(h)
    self.skinUI:Show(true)
    self.skinUI:ShowAllSkin(h)
    self.charBase:ShowElement(false)
end

function CharControllerLayerNew:OnCloseSkinClick()
    self.charBase:ShowElement(true)
end

--Tag页切换
function CharControllerLayerNew:MakeSelect(index)
    if self.NowSelectTagIndex == index then
        return
    end

    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self.Cur:RefeshTitle()


    self.bg1:SetActive(false)
    self.bg2:SetActive(false)
    self.bg3:SetActive(false)
    self.bg4:SetActive(false)

    self.charBase:Show(false)
    self.CharFetter:Show(false)
    self.CharLvUp:Show(false)
    self.CharStarUp:Show(false)
    self.CharSkillUp:Show(false)
    self.skillbg:SetActive(false)
    self.logoImg.gameObject:SetActive(false)
    if index == 1 then
        
        self.bg1:SetActive(true)
        self.charBase:Show(true)
        self.logoImg.gameObject:SetActive(true)
        self.BasefgPosNow = Vector3(-202, -119, 1)
        self:ResetSpinePos()
    elseif index == 2 then
        self.bg1:SetActive(true)
        self.CharFetter:Show(true)
        self.BasefgPosNow = Vector3(-352, -119, 1)
        self:ResetSpinePos()
    elseif index == 3 then
        self.bg3:SetActive(true)
        self.CharLvUp:Show(true)
        self.BasefgPosNow = Vector3(305, -119, 1)
        self:ResetSpinePos()
    elseif index == 4 then
        self.bg2:SetActive(true)
        self.CharStarUp:Show(true)
        --self.logoImg.gameObject:SetActive(true)
        self.BasefgPosNow = Vector3(-202, -119, 1)
        self:ResetSpinePos()
    elseif index == 5 then
        self.bg4:SetActive(true)
        self.CharSkillUp:Show(true)
        self.BasefgPosNow = Vector3(385, -119, 1)
        self:ResetSpinePos()
        self.skillbg:SetActive(true)
    end

    self:Refeshitems()
    self.NowSelectTagIndex = index
end

function CharControllerLayerNew:ResetSpinePos()
    if self.go_fg ~= nil then
        if self.TwHeroFg ~= nil then
            self.TwHeroFg:Kill()
        end

        local unitJo = self.UnitJoDic:getCfgWithId(self.SelectSpineId)
        local x = 0
        local y = 0
        if unitJo then
            x = unitJo.Pos1.x
            y = unitJo.Pos1.y
        end
        local addPos = Vector3(x, y, 0)
        self.fgPosNow = self.BasefgPosNow + addPos
        self.go_fg.transform.localPosition = self.fgPosNow
    end
    self.LoopShowold = self.fgPosNow
end

function CharControllerLayerNew:ForceLoadHeroFg(skinid)
    --加载spine
    local fgName = self.SelectSpineId
    if skinid > 0 then
        fgName = fgName .. "_" .. skinid
    end

    resMgr:LoadFgHeroSelectAysn(
        fgName,
        AsyncUI.action(function(go)
            -- body
            self:AfterLoadSelectFg(go)
        end, true, false)
    )
end

function CharControllerLayerNew:HideFg()
    if self.go_fg ~= nil then
        self.go_fg:SetActive(false)
    end
end

function CharControllerLayerNew:ShowFg(b)
    self.transform.gameObject:SetActive(not b)
    if self.go_fg ~= nil then
        self.go_fg:SetActive(not b)
        --print(self.go_fg.name)
    end
end

function CharControllerLayerNew:RefeshInfo()
    if self.HInfo == nil then
        return
    end
   
    local hInfo = self.HInfo

    local heroJo = self.UnitJoDic:getCfgWithId(hInfo.hid)

    self:LoadHeroFg(heroJo.sid)
    self.CharSkillUp:ShowSkillHero(self.SelectSpineId,self.HInfo.skin)
    --self:LoadSkillHero()
    self.Jid = heroJo.sid

    self.charBase:SetHeroInfo(hInfo)
    self.CharFetter:SetHeroInfo(hInfo)
    self.CharLvUp:SetHeroInfo(hInfo)
    self.CharStarUp:refreshMe(hInfo)
    self.CharSkillUp:SetHeroInfo(hInfo)
   

    -- self.logoImg.sprite = DD.SkillAtlas["Family_" .. heroJo.influence_id]
    self.logoImg.sprite = DD.Atlas["Camp_" .. heroJo.influence_id]
    self.logoImg:SetNativeSize()
end
--[[function CharControllerLayerNew:LoadSkillHero()
    local fgName = self.SelectSpineId
    if self.HInfo.skin > 0 then
        fgName = fgName .. "_" .. self.HInfo.skin
    end
     self.CharSkillUp:ShowSkillHero(self.HInfo.skin)
end
--]]

function CharControllerLayerNew:ReLoadHeroFg()
    local fg = self.SelectSpineId
    self.SelectSpineId = 0
    self:LoadHeroFg(fg, true)
end

function CharControllerLayerNew:LoadHeroFg(sid, isSwitch)
    --这里要改造
    if not isSwitch then
        if self.SelectSpineId == sid then
            if self.transform:GetChild(0) ~= nil and self.transform:GetChild(0).name ~= "FgUI" then
                self.transform:GetChild(0).gameObject:SetActive(true)
            end
            return
        end
    end

    self.SelectSpineId = sid

    --加载spine
    local fgName = self.SelectSpineId
    if self.HInfo.skin > 0 then
        fgName = fgName .. "_" .. self.HInfo.skin
    end

    resMgr:LoadFgHeroSelectAysn(
        fgName,
        AsyncUI.action(function(go)
            -- body
            self:AfterLoadSelectFg(go)
        end, true, false)
    )
end

function CharControllerLayerNew:ReloadSpine()
    self:LoadHeroFg(self.Jid, false)
end

function CharControllerLayerNew:UnLoadHeroFg()
    if self.go_fg ~= nil then
        destroy(self.go_fg)
    end
    self.go_fg = nil
end

function CharControllerLayerNew:AfterLoadSelectFg(go)
    self:UnLoadHeroFg()

    if self.TwHeroFg ~= nil then
        self.TwHeroFg:Kill()
        self.TwHeroFg = nil
    end

    if go ~= nil then
        self.go_fg = go
        self.go_fg:SetActive(true)
        self.go_fg.transform:SetParent(self.spineRoot)
        local unitJo = self.UnitJoDic:getCfgWithId(self.SelectSpineId)
        local x = 0
        local y = 0
        if unitJo then
            x = unitJo.Pos1.x
            y = unitJo.Pos1.y
        end
        local z = unitJo.Pos1.z
        local addPos = Vector3(x, y, 0)
        self.fgPosNow = self.BasefgPosNow + addPos
        self.go_fg.transform.localPosition = self.fgPosNow
        self.go_fg.transform.localScale = Vector3(1, 1, 1) * z
        self.go_fg.transform:SetAsFirstSibling()

        -- self.go_fg:GetComponent("Image").material = self.colorAdjustMat
        self.heroMat = self.go_fg:GetComponent("Image").material

        self:SetSpine()
    end
end

function CharControllerLayerNew:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self.FristIn = true
        self:MakeSelect(1)
        self.Cur:RefeshTitle()
    end
    if not (bool) then

    -- self.CharStarUp:StopCo();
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

function CharControllerLayerNew:onViewClick(hid)
    self:IsView(false)
    self.charFgUI:Show(true)
    self.charFgUI:LoadHeroFg(hid)
end



function CharControllerLayerNew:onCharmClick(hid)
    self:IsView(false)

    self.gameObject:SetActive(false);
    local dorm = import("ControllerLayer.DormControllerLayer"):New(getRootPos(), AsyncUI.action(function()
        self.gameObject:SetActive(true);
        self:IsView(true)
    end, true, false), AsyncUI.action(function (  )
        self:onBackHomeBtnClick();
    end, true, false))
    dorm:ForceJumpToHeroRoom(hid)

end



function CharControllerLayerNew:IsView(b)
    self.charInfoRoot:SetActive(b)
    self.goTitle:SetActive(b)
    self.goMenu:SetActive(b)
end

function CharControllerLayerNew:onDestroy()
end

function CharControllerLayerNew:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function CharControllerLayerNew:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self.onAllfinish()
end

function CharControllerLayerNew:OnLBtnClick()

    --技能不切换
    if self.NowSelectTagIndex == 5 then
        return
    end


    if #self.cherolist <= 0 then
        return
    end

    SeManager.Instance:PlaySe("ui_left")
    if self.ShowIndex > 1 then
        self.ShowIndex = self.ShowIndex - 1
    else
        self.ShowIndex = #self.cherolist
    end
    local hid = self.cherolist[self.ShowIndex]
    local hinfo = GBIns:getHeroById(hid)
    self.HInfo = hinfo

    self:Refeshitems()
end

function CharControllerLayerNew:Refeshitems()
    if self.HInfo ~= nil then
        self:RefeshInfo()
    --[[
        self:SetL_Info()
        self:RefeshLvUpItems()
        self:ResetStarUpItems()
        self:RefeshAllLvItems(nil)
        self:RefeshSkillUpInfo()
        self:RefeshFetterInfo()
        self:SetHreoLock()
        if self.go_max.activeSelf or self.go_starUp.activeSelf then
            self:RefeshIsMax()
        end
        ]]
    end
end

function CharControllerLayerNew:OnRBtnClick()
    --技能不切换
    if self.NowSelectTagIndex == 5 then
        return
    end

    if #self.cherolist <= 0 then
        return
    end

    SeManager.Instance:PlaySe("ui_right")
    if self.ShowIndex < #self.cherolist then
        self.ShowIndex = self.ShowIndex + 1
    else
        self.ShowIndex = 1
    end
    local hid = self.cherolist[self.ShowIndex]
    local hinfo = GBIns:getHeroById(hid)
    self.HInfo = hinfo

    self:Refeshitems()
end

function CharControllerLayerNew:SetSpine()
    self.Spine = self.go_fg.transform
    self.LoopShowold = self.fgPosNow
end

function CharControllerLayerNew:CantMoveLoop()
    self.isupdown = true
end

function CharControllerLayerNew:leftmove(x)
    self.charBase:leftmove(x)
    self.CharFetter:leftmove(x)
    self.CharLvUp:leftmove(x)
    -- self.CharStarUp:leftmove(x)
    self.CharSkillUp:leftmove(x)
end

function CharControllerLayerNew:returninit()
    self.charBase:returninit()
    self.CharFetter:returninit()
    self.CharLvUp:returninit()
    -- self.CharStarUp:returninit()
    self.CharSkillUp:returninit()
end

function CharControllerLayerNew:onUpdate()
    if SECOND_LAYER_OPEN then
        return
    end

    if LG.GB.LockUINum > 0 or LOCK_SCROLL_NUM > 0 then
        return
    end

    if self.charFgUI.gameObject.activeSelf then
        return
    end

    if not self.DragEnable then
        return
    end

    if not self.canDrag then
        return
    end

    if SkillInfoBox:IsOpen() then
        return
    end

    if UnityEngine.Input.GetMouseButtonUp(0) then
        self.isupdown = false
        self.FristIn = false
    end

    if PopTalkBox.gameObject.activeSelf then
        self.Spine.transform.localPosition = self.LoopShowold
        self:returninit()
        self:CantMoveLoop()
        return
    end

    if self.isupdown then
        return
    end
    if self.FristIn then
        return
    end

    if self.Spine == nil then
        return
    end

    if self.skinUI.gameObject.activeSelf then
        return
    end

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.movepos = self.LoopShowold.x - UnityEngine.Input.mousePosition.x
    end
    if UnityEngine.Input.GetMouseButton(0) then
        local p = self.Spine.localPosition
        p.x = UnityEngine.Input.mousePosition.x + self.movepos
        self.Spine.localPosition = p
        local x = self.Spine.localPosition.x - self.LoopShowold.x
        local sensitive = UnityEngine.Screen.width * 0.02
        -- print("offsetThreshold " .. sensitive .. " now x is " .. x)
        if math.abs(x) > sensitive then
            CANCLICK = false
        end
        self:leftmove(x)
    end
    if UnityEngine.Input.GetMouseButtonUp(0) then
        CANCLICK = true
        if Vector3.Distance(self.Spine.localPosition, self.LoopShowold) < UnityEngine.Screen.width * 0.08 then
            self.Spine.localPosition = self.LoopShowold
            self:returninit()
        elseif self.onlyone then
            self.Spine.localPosition = self.LoopShowold
            self:returninit()
            --PopBox:ShowPopID(20021)
        elseif self.Spine.localPosition.x < self.LoopShowold.x then
            self.Spine.localPosition = self.LoopShowold
            self:OnRBtnClick()
            self:returninit()
        elseif self.Spine.localPosition.x > self.LoopShowold.x then
            self.Spine.localPosition = self.LoopShowold
            self:OnLBtnClick()
            self:returninit()
        end
    end
end


AsyncUI.install(CharControllerLayerNew, "ControllerLayer.CharControllerLayerNew", 6, true)
return CharControllerLayerNew

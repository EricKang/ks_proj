local ChangeDressControllerLayer = {}

ChangeDressControllerLayer.__index = ChangeDressControllerLayer
local User = require "Entity.User"
local GBLua = import("Entity.GBLua")

local LuaResManager = require("Utils.LuaResManager")

local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"

local DressControllerLayer = require "ControllerLayer.DressControllerLayer"

local SelectDressInfo = import(".ChangeDress.SelectDressInfo")
local DressItem = import(".ChangeDress.TeamDressItem")
local ActiveConfig = import("Config.ActiveConfig")
function ChangeDressControllerLayer:New(parentTransform, Hero, onfinished, onAllfinish, fromType)
    local self = {}
    setmetatable(self, ChangeDressControllerLayer)
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.Hero = Hero

    self.fromType = fromType or 1

    LuaResManager:loadRes(
        "ChangeDress",
        "ChangeDressController",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            --copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end
    )

    --返回
    local backBtn =
        Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBackBtnClick()
        end
    )

    -- self.anim = self.transform:GetComponent("Animator")
    -- self.anim_card = Util.FindChild(self.anim.transform,"cards"):GetComponent("Animator");
    local btnScreen = self.transform:Find("bg/UIDropDown"):GetComponent("JButton")
    btnScreen:SetOnClickLuaCallback(handler(self, self.onScreenClick))


    

    self.tr_DressRoot = self.transform:Find("bg/Dress/ListDresss").gameObject
    self.SCView = self.tr_DressRoot:GetComponent("SuperScrollViewController")
    LuaResManager:loadRes(
        "ChangeDress",
        "ChangeDressItem",
        function(_prefab)
            self.go_DressItem = newObject(_prefab)
        end
    )
    self.go_DressItem.transform:SetParent(self.tr_DressRoot.transform)
    self.go_DressItem:SetActive(false)

    local unequipBtn =
        self.transform:Find("left/SelectDressInfo1/info/BtnRemove").gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnUnequipBtnClick()
        end
    )

    local confirmDressBtn =
        self.transform:Find("left/confirmBtn").gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnConfirmDressClick()
        end
    )

    local LvUpBtn =
        self.transform:Find("left/SelectDressInfo2/info/BtnUp"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:ShowCharCon(2)
        end
    )

    local heightenBtn = self.transform:Find("left/SelectDressInfo1/info/BtnUp")
    heightenBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:ShowCharCon(1)
        end
    )
    heightenBtn.gameObject:SetActive(false)

    self.sDressInfo1 = SelectDressInfo:SetItem(self.transform:Find("left/SelectDressInfo1"))
    self.sDressInfo2 = SelectDressInfo:SetItem(self.transform:Find("left/SelectDressInfo2"))

    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()

    self:Show(true)
    -- SortScreenBox:resetDressScreen()

    return self
end

function ChangeDressControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        if self.fromType == 10 then
            self.DressID = self.Hero.towerUdid
        else
            self.DressID = self.Hero["did" .. self.fromType]
        end
        self.Dress = GBLua.Instance():getDressById(self.DressID)
        self.sDressInfo1:SetDress(self.Dress)
        self.sDressInfo1:MakeSelect(true)
        self.sDressInfo2.gameObject:SetActive(false)
        --刷新纪年
        self:RefeshListDress()
    end
    if not (bool) then
        DD.isFromEvent=false;--是否是从调查活动进来的
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(
            function()
                self:onBackBtnClick()
            end
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function ChangeDressControllerLayer:onScreenClick()
    SortScreenBox:Show(
        true,
        1,
        function()
            self:screenAndSortDress()
        end,
        nil, true
    )
end

function ChangeDressControllerLayer:onBackBtnClick()
    destroy(self.gameObject)
    self:onfinished()
end

function ChangeDressControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    destroy(self.gameObject)
    self:onAllfinish()
end

function ChangeDressControllerLayer:screenAndSortDress()
    self:GetDressList()

    self:sortDress()

    self:refreshScroll()
end

function ChangeDressControllerLayer:sortDress()
     local list=
        SortScreenBox:sortDress(
        self.ShowList_Dress,
        function(dress)
            if self.fromType == 10 then
                return dress.towerHeroId ~= nil
            else
                return dress["heroid" .. self.fromType] ~= nil
            end
        end
    )

    self.ShowList_Dress ={}
    if not DD.isFromEvent then
        self.ShowList_Dress =list;
    else
        for i=1,#list do
            local dd=list[i];
            if ActiveConfig:isEventDress(dd.did)~=nil then
                table.insert( self.ShowList_Dress, dd)
            end
        end
        for i=1,#list do
            if ActiveConfig:isEventDress(list[i].did)==nil then
                table.insert( self.ShowList_Dress, list[i])
            end
        end
    end

end

--刷新里面列表纪年
function ChangeDressControllerLayer:RefeshListDress()
    self:GetDressList()
    self:sortDress()

    self:refreshScroll()
end

function ChangeDressControllerLayer:refreshScroll()
    self.SCView:NewScroll(
        self.go_DressItem,
        #self.ShowList_Dress,
        function(Tr_item, _ItemId)
            self:OnRefeshDress(Tr_item, _ItemId + 1)
        end
    )
end

--刷新纪年(不删除原有任务,切Tag的时候用)
function ChangeDressControllerLayer:ContiRefeshDress()
    self:GetDressList()
    self:sortDress()

    self.SCView:ContinueScroll(#self.ShowList_Dress)
end

--刷新单个纪年
function ChangeDressControllerLayer:OnRefeshDress(_transform, ID)
    local qi =
        DressItem:SetItem(
        _transform,
        self.ShowList_Dress[ID],
        self.fromType,
        function(_hi)
            self:ChoseDress(_hi)
        end,
        function(_hi)
            self:ShowCharCon(2)
        end
    )
    table.insert(self.DressItems, qi)

    --是否装备中
end

--从表里拿纪年
function ChangeDressControllerLayer:GetDressList()
    self.ShowList_Dress = {} --
    self.DressItems = {}

    local DressList = GBLua.Instance():getDressList()

    for k, v in pairs(DressList) do
        local DJO = self.DressJoDic:getDressById(v.did)
        if not isCnChannel() then
            if DJO.p1_type == 2 then
                --[[
                if DJO.p1_cons == self.Hero.hid then
                    table.insert(self.ShowList_Dress, v)
                end
                ]]

            else
                table.insert(self.ShowList_Dress, v)
            end
        else
            if DJO.p1_type ~= 2 then
                table.insert(self.ShowList_Dress, v)
            end
        end
    end

    self.ShowList_Dress = SortScreenBox:screenDress(self.ShowList_Dress, true)
end

--点击纪年小卡选择纪年
function ChangeDressControllerLayer:ChoseDress(_hi)
    self.SelectCard2 = _hi

    for i, v in ipairs(self.DressItems) do
        v:MakeLineSelect(false)
    end
    _hi:MakeLineSelect(true)

    --刷新第二面板
    self.sDressInfo2:SetDress(_hi.Dress)

    self.sDressInfo1:CheckUp(self.sDressInfo2)

    self.sDressInfo2.gameObject:SetActive(true)
    self.sDressInfo2:MakeSelect(true)
    self.sDressInfo1:MakeSelect(false)
end

--显示纪年详情页面
function ChangeDressControllerLayer:ShowCharCon(index)
    local dressInfo = self["sDressInfo" .. index]
    local anotherIndex = index % 2 + 1
    local otherDressInfo = self["sDressInfo" .. anotherIndex]
    --打开纪年面板
    local Dress = GBLua.Instance():getDressById(dressInfo.ID)

    self.gameObject:SetActive(false)
    --打开纪年面板
    self:Show(false)
    local ccl =
        DressControllerLayer:New(
        getRootPos(),
        function()
            self.gameObject:SetActive(true)
            self:ContiRefeshDress()
            dressInfo:SetDress(dressInfo.Dress)
            self.sDressInfo1:CheckUp(self.sDressInfo2)
        end,
        function()
            self:onBackHomeBtnClick()
        end
    )
    ccl:Show(true)
    ccl:ShowInfo(self.ShowList_Dress, Dress, Dress.did)
    ccl:onDescClick(nil)
end

--点击确认更换纪年
function ChangeDressControllerLayer:OnConfirmDressClick()
    if not (self.sDressInfo2.gameObject.activeSelf) then
        self:onBackBtnClick()
        return
    end

    self.Hero:equipDress(
        self.SelectCard2.ID,
        self.fromType,
        function()
            self:onBackBtnClick()
        end,
        function(msg)
            -- PopBox:ShowPopTex(msg)
        end
    )
end

--移除纪年
function ChangeDressControllerLayer:OnUnequipBtnClick()
    self.Hero:equipDress(
        nil,
        self.fromType,
        function()
            self:onBackBtnClick()
        end,
        function()
        end
    )
end

--刷新选中的纪年信息
function ChangeDressControllerLayer:RefeshSelectheroInfo()
    self.sDressInfo1:RefeshDress()
    self.sDressInfo2:RefeshDress()
end

function ChangeDressControllerLayer:RefeshTitle()
    -- self.tex_jinbi.text = GBIns:getGold();
    -- self.tex_zuanshi.text = GBIns:getGem();
    -- self.tex_tili.text = GBIns:getTili();
end

return ChangeDressControllerLayer

local AsyncUI = require("Utils.AsyncUI")
local BathroomControllerLayer = {}

BathroomControllerLayer.__index = BathroomControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local BaseBuildingDic = require "Config.BaseBuildingConfig"
local BuildItem = import("ControllerLayer.Bathroom.BuildItem")

local InBathManager = import("ControllerLayer.Bathroom.InBathManager")
local BathRoomManager = import("ControllerLayer.NewBase.BathRoomManager")
local BathGirl = import(".BathGirl")
local SelectBathHero = import("ControllerLayer.Bathroom.SelectBathHero")
local ItemDic = require "Config.ItemDic"
local SoundUtil = import("Utils.SoundUtil")

local HeroManage = import("ControllerLayer.NewBase.HeroManage")
local BuildingUpPanel = import("ControllerLayer.NewBase.BuildingUpPanel")
local Building = import("Entity.Building")
local PortraitConfig = import("Config.PortraitConfig")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")
local EventDispatcher = import("Common.EventDispatcher")

local BaseDecorateData = import("Config.data.BaseDecorate")

function BathroomControllerLayer:New(parentTransform, onfinished, onAllfinish, uid, rid, list, initData, onloadcomplete)
    local self = {}
    setmetatable(self, BathroomControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.uid = uid
    self.rid = rid
    self.list = list
    self.initData = initData
    self._uiClass = BathroomControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.NewBase.NewBathroomControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, uid, rid, list, initData), onloadcomplete)
end

function BathroomControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Bathroom/NewBathroomController",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function BathroomControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, uid, rid, list, initData)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    self.uid = uid
    self.visitRoom = rid
    self.friendList = list
    self.building = GBIns:getBuildingByBid(104)

    self.updateTick = 0
    self.heroOwnCount = 0

    local isMe = self.uid == nil or self.uid == GBIns.id
    self.isMe = isMe

    LuaResManager:loadRes(
        "Bathroom",
        "NewBathroomController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)

            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
            -- copyBlackBorder(_go.transform)
            local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    self.lastBGM = SoundUtil.instance().curMusicName
    local ggc = import("Config/data/GameConfig")
    SoundUtil.instance():playBGM(ggc.bathroom_bgm)

    self.transform:Find("CVS/title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    self.transform:Find("CVS/title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.ambientEffect = {}
    for k, v in pairs(BaseDecorateData) do
        if Util.FindChild(self.transform, "ambient_" .. v.id) then
            self.ambientEffect["ambient_" .. v.id] = Util.FindChild(self.transform, "ambient_" .. v.id).gameObject
            self.ambientEffect["ambient_" .. v.id]:SetActive(false)
        end
    end

    self.transform = self.gameObject.transform
    self.go_room = self.transform:Find("room").gameObject

    self.uiCvsGo = self.transform:Find("CVS").gameObject

    self.buildBg = self.transform:Find("bg"):GetComponent("Image")
    self.decorateGo = self.transform:Find("decorate").gameObject
    self.isu = self.transform:Find("decorate/isu"):GetComponent("Image")
    self.pullDownArrow1 = self.transform:Find("CVS/xiala/head/arrow1").gameObject
    self.pullDownArrow2 = self.transform:Find("CVS/xiala/head/arrow2").gameObject

    self.pullDownArrow1:SetActive(false)
    self.pullDownArrow2:SetActive(true)

    self.pulldown = self.transform:Find("CVS/xiala/xialaBg")
    self.pulldown.gameObject:SetActive(false)
    self.btn_pulldown =
        self.transform:Find("CVS/xiala/head"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.pulldown.gameObject.activeSelf then
                self.pulldown.gameObject:SetActive(false)
                self.pullDownArrow1:SetActive(false)
                self.pullDownArrow2:SetActive(true)
            else
                self.pulldown.gameObject:SetActive(true)
                self.pullDownArrow1:SetActive(true)
                self.pullDownArrow2:SetActive(false)
            end
        end, true, false)
    )

    self.roomIndexTxt = self.transform:Find("CVS/xiala/head/tbg/t"):GetComponent("Text")

    self.roomSelectBtns = {}
    self:initDropDownBox()

    local itemCfg = ItemDic.instance():getItemCfgWithId(302)
    local itemIcon = self.transform:Find("CVS/contribution/icon"):GetComponent("Image")
    itemIcon.sprite = DD.SkillAtlas[itemCfg.icon]
    self.itemCount = self.transform:Find("CVS/contribution/count"):GetComponent("Text")
    self.transform:Find("CVS/contribution"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            InfoBox:ShowContentBig(302)
        end, true, false)
    )
    self.itemCount.text = GBIns:getItemCountById(302)

    self.currencyListener =
        EventDispatcher.instance():addEvent(
        "RefreshCurrency",
        AsyncUI.action(function()
            self.itemCount.text = GBIns:getItemCountById(302)
        end, true, false)
    )

    self.btnBg = self.transform:Find("CVS/btnbg").gameObject
    self.btnBg:SetActive(true)
    self.showMenuBtn = self.transform:Find("CVS/showBtn").gameObject
    self.showMenuBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.btnBg.activeSelf then
                self.btnBg:SetActive(false)
            else
                self.btnBg:SetActive(true)
            end
        end, true, false)
    )

    self.btnGetAll = self.transform:Find("CVS/btnbg/btnGetAll").gameObject
    self.btnGetAll:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:getReward(nil)
        end, true, false)
    )

    self.clickTimesGo = self.transform:Find("CVS/clickTimes").gameObject
    self.tex_clickTime = self.clickTimesGo.transform:Find("Text"):GetComponent("Text")
    local times = GBIns.base_visit_num
    self.tex_clickTime.text = "<color=#FC525A>" .. times .. "</color>" .. "/" .. 10

    -- self:InitBuilding()
    --池子
    self.tr_room = self.go_room.transform
    self.go_room:SetActive(true)

    self.selectbathheros = {}
    self.notinpoolgirls = 0
    --水池里的角色
    self.bathgirlitems = {}
    self.selectIndex = 0
    --好感度
    self.HappyTex = self.tr_room:Find("ClickTimes/times"):GetComponent("Text")
    self.HappyNum = 0
    self.MaxHappyNum = 0
    --好感度表现池
    self.HappyPool = {}
    self.go_happy = self.tr_room:Find("AddHappy/AddPoint").gameObject
    self.go_happy:SetActive(false)
    self.tw_happy = {}

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    --管理角色
    self.Manager =
        HeroManage:New(
        self.transform:Find("manager"),
        104,
        10401,
        NOP,
        AsyncUI.action(function(data)
            self:refreshMyRoom(self.roomId)
        end, true, false)
    )
    if isMe then
        self.Manager:setBuildingAndRoom(104, 10401)
    end

    self.Manager.gameObject:SetActive(false)

    self.time1Go = self.transform:Find("CVS/time1").gameObject
    self.time2Go = self.transform:Find("CVS/time2").gameObject
    self.xialaGo = self.transform:Find("CVS/xiala").gameObject
    self.time1 = self.time1Go.transform:Find("t"):GetComponent("Text")
    self.time2 = self.time2Go.transform:Find("t"):GetComponent("Text")

    --好友头像
    self.Head = self.transform:Find("CVS/Head").gameObject
    -- self.Head:SetActive(GBIns.id ~= self.uid)
    self.HandblankIcon = self.transform:Find("CVS/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("CVS/Head/handicon"):GetComponent("Image")
    self.HandName = self.transform:Find("CVS/Head/name"):GetComponent("Text")

    --上一个好友的按钮
    self.PreBtnGo = self.transform:Find("CVS/btnPre").gameObject
    self.PreBtnGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFriendClick(-1)
        end, true, false)
    )
    -- self.PreBtnGo:SetActive(GBIns.id ~= self.uid)
    --下一个好友的按钮
    self.NextBtnGo = self.transform:Find("CVS/btnNext").gameObject
    self.NextBtnGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFriendClick(1)
        end, true, false)
    )
    -- self.NextBtnGo:SetActive(GBIns.id ~= self.uid)
    if list ~= nil then
        for i = 1, #list do
            if list[i].uid == uid then
                self.friendIdx = i
                self:RefeshFriendInfo(list[i])
            end
        end
    end

    --进入角色管理的按钮
    self.MgrBtnGo = self.transform:Find("CVS/btnbg/btnMgr").gameObject
    self.MgrBtnGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.Manager:Show(true)
            self.Manager:setBuildingAndRoom(104, self.roomId)
            self.Manager:openPage(1)
        end, true, false)
    )

    --升级管理
    self.infoPanel =
        BuildingUpPanel:New(
        self.transform:Find("Info"),
        104,
        AsyncUI.action(function()
        end, true, false),
        AsyncUI.action(function()
            self:refreshMyRoom(self.roomId)
            self:initDropDownBox()
        end, true, false)
    )
    self.btnInfoGo = self.transform:Find("CVS/btnbg/btnInfo").gameObject
    self.btnInfoGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.infoPanel:Show(true)
        end, true, false)
    )

    self.lvTxt = self.btnInfoGo.transform:Find("lv"):GetComponent("Text")
    self.infoPanel.gameObject:SetActive(false)

    --房间管理
    if isMe then
        self.roomManager =
            BathRoomManager:New(
            self.transform:Find("roomManager"),
            AsyncUI.action(function()
            end, true, false)
        )
    else
        self.roomManager = self.transform:Find("roomManager")
    end
    self.roomManager.gameObject:SetActive(false)
    self.btnRoomGo = self.transform:Find("CVS/btnbg/btnRoom").gameObject
    self.btnRoomGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if isMe then
                self.roomManager:Show(true)
            end
        end, true, false)
    )

    self.tr_xiala_head_t = self.transform:Find("CVS/xiala/head/t")
    self.tr_btninfo_t = self.transform:Find("CVS/btnbg/btnInfo/Text")
    self.tr_btninfo_en = self.transform:Find("CVS/btnbg/btnInfo/t1")
    self.tr_btninfo_lv = self.transform:Find("CVS/btnbg/btnInfo/lv")
    self.tr_btnMgr = self.transform:Find("CVS/btnbg/btnMgr")
    self.tr_btnMgr_t = self.transform:Find("CVS/btnbg/btnMgr/Text")
    self.tr_btnMgr_en = self.transform:Find("CVS/btnbg/btnMgr/t1")
    self.tr_btnRoom = self.transform:Find("CVS/btnbg/btnRoom")
    self.tr_btnRoom_t = self.transform:Find("CVS/btnbg/btnRoom/Text")
    self.tr_btnRoom_en = self.transform:Find("CVS/btnbg/btnRoom/t1")

    self.tr_manage_en = self.transform:Find("manager/page1/bg1/t1")
    --泰文适配
    if isENChannel() then
        --self.btnRoomGo:SetActive(false)
        if getCurrentLan() == "English" then
            self.tr_xiala_head_t.transform.localPosition = Vector3(2,-1,0)
            self.tr_btninfo_t.transform.localPosition = Vector3(37.8,-0.9,0)
            self.tr_btninfo_en.gameObject:SetActive(false)
            self.tr_btnMgr_t.transform.localPosition = Vector3(14.8,-2,0)
            self.tr_btnMgr_en.gameObject:SetActive(false)
            self.tr_btnRoom.transform.localPosition = Vector3(199.6,-6.2,0)
            self.tr_btnRoom_t.transform.localPosition = Vector3(34.9,-2,0)
            self.tr_btnRoom_en.gameObject:SetActive(false)   
            self.tr_manage_en.gameObject:SetActive(false) 
        end
        if getCurrentLan() == "Thai" then
            self.tr_btninfo_t.transform.localPosition = Vector3(self.tr_btninfo_t.transform.localPosition.x + 82, self.tr_btninfo_t.transform.localPosition.y, 0)
            self.tr_btninfo_lv.transform.localPosition = Vector3(self.tr_btninfo_lv.transform.localPosition.x + 168, self.tr_btninfo_lv.transform.localPosition.y, 0)
            self.tr_btnMgr.transform.localPosition = Vector3(self.tr_btnMgr.transform.localPosition.x + 151, self.tr_btnMgr.transform.localPosition.y, 0)
            self.tr_btnMgr_t.transform.localPosition = Vector3(self.tr_btnMgr_t.transform.localPosition.x + 10, self.tr_btnMgr_t.transform.localPosition.y, 0)
            self.tr_btnRoom.transform.localPosition = Vector3(self.tr_btnRoom.transform.localPosition.x + 173, self.tr_btnRoom.transform.localPosition.y, 0)
            self.tr_btnRoom_t.transform.localPosition = Vector3(self.tr_btnRoom_t.transform.localPosition.x + 10, self.tr_btnRoom_t.transform.localPosition.y, 0)
    
            self.tr_xiala_head_t.sizeDelta = Vector2(self.tr_xiala_head_t.sizeDelta.x, self.tr_xiala_head_t.sizeDelta.y + 10)
            self.tr_xiala_head_t.transform.localPosition = Vector3(self.tr_xiala_head_t.transform.localPosition.x - 36, self.tr_xiala_head_t.transform.localPosition.y, 0)
    
            local cells = {}
            for i = 1, 3 do
                local cell = self.transform:Find("CVS/xiala/xialaBg/cell"..i.."/Text")
                table.insert(cells,cell)
            end
            for i=1,3 do
                cells[i].sizeDelta = Vector2(cells[i].sizeDelta.x,cells[i].sizeDelta.y+6)
            end
        end
    end
   

    for i = 1, 8 do
        --创建新的对象
        local _go = self.tr_room:Find("girls/BathGirlItem" .. i).gameObject
        local bgi = BathGirl:New(_go, handler(self, self.onGirlClick))
        table.insert(self.bathgirlitems, bgi)
    end

    self:refreshUI()
    if self.isMe then
        self:changeRoom(10401)
    else
        self:initRoomByData(initData, self.visitRoom)
    end

    self.gameObject:SetActive(true)

    return self

end

function BathroomControllerLayer:initDropDownBox()
    if self.isMe then
        local building = GBIns:getBuildingByBid(104)
        table.Clear(self.roomSelectBtns)
        for i = 1, 4 do
            local roomId = 10400 + i
            local btn = {}
            local tr = self.pulldown:Find("cell" .. i)
            btn.gameObject = tr.gameObject
            btn.roomId = roomId
            btn.select = tr:Find("select").gameObject
            tr:GetComponent("JButton"):SetOnClickLuaCallback(
                AsyncUI.action(function()
                    self:changeRoom(roomId)
                    self.pulldown.gameObject:SetActive(false)
                    self.pullDownArrow1:SetActive(false)
                    self.pullDownArrow2:SetActive(true)
                end, true, false)
            )
            table.insert(self.roomSelectBtns, btn)
        end

        self:refreshDropDownBox()
    end
end

function BathroomControllerLayer:refreshDropDownBox()
    local building = GBIns:getBuildingByBid(104)
    local max = 0
    local cur = 0
    for k, v in pairs(self.roomSelectBtns) do
        local room = building:getRoomByRid(v.roomId)
        if room then
            max = max + 1
        end
        v.gameObject:SetActive(room ~= nil)
        v.select:SetActive(v.roomId == self.roomId)
        if v.roomId == self.roomId then
            cur = k
        end
    end
    self.roomIndexTxt.text = cur .. "/" .. max
end

function BathroomControllerLayer:refreshUI()
    local isMe = self.isMe

    self.btnBg:SetActive(isMe)
    self.showMenuBtn:SetActive(isMe)
    self.time1Go:SetActive(isMe)
    self.time2Go:SetActive(isMe)
    self.xialaGo:SetActive(isMe)
    self.btnGetAll:SetActive(isMe)
    self.clickTimesGo:SetActive(not isMe)
    self.Head:SetActive(not isMe)
    local friendListCount = 0
    if self.friendList ~= nil then
        friendListCount = #self.friendList
    end
    self.PreBtnGo:SetActive(friendListCount > 1)
    self.NextBtnGo:SetActive(friendListCount > 1)
end

function BathroomControllerLayer:getReward(hid)
    if self.heroOwnCount > 0 then
        GBIns:getBuildingReward(
            hid,
            104,
            self.roomId,
            AsyncUI.action(function(data)
                local hero_rewards = data.hero_rewards
                if hero_rewards ~= nil then
                    for k, v in pairs(hero_rewards) do
                        for _, girl in pairs(self.bathgirlitems) do
                            if girl.hid == v.hid then
                                self:ShowHappyAnim(girl.transform.position, v.add_exp or v.add_favor)
                            end
                        end
                    end
                end
            end, true, false),
            NOP
        )
    end
end

function BathroomControllerLayer:initRoomByData(data, rid)
    local building = Building:New(data)
    if building then
        self:refreshSeat(building)
        local room = building:getRoomByRid(rid)
        if room then
            self:refreshRoomByRoomEntity(room)
        end
    end
end

function BathroomControllerLayer:refreshSeat(building)
    local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, building.lv)
    for k, v in pairs(self.bathgirlitems) do
        v.gameObject:SetActive(false)
        v:SetItem(0, nil)
    end

    for i = 1, lvFuncCfg.heroes do
        self.bathgirlitems[i].gameObject:SetActive(true)
        self.bathgirlitems[i]:SetArrow()
    end
end

function BathroomControllerLayer:toFriendRoom(uid, rid)
    GBIns:getBuildInfo(
        uid,
        101,
        AsyncUI.action(function(data)
            --GBIns.click_time=data.data.click_time;
            self.uid = uid
            self:initRoomByData(data, rid)
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

function BathroomControllerLayer:OnFriendClick(add)
    if #self.friendList > 1 then
        local idx = self.friendIdx + add
        if idx < 1 then
            idx = #self.friendList
        end
        if idx > #self.friendList then
            idx = 1
        end
        self.friendIdx = idx

        self.uid = self.friendList[idx].uid
        self:RefeshFriendInfo(self.friendList[idx])

        self:toFriendRoom(self.uid, self.visitRoom)
    end
end

--刷新好友的信息
function BathroomControllerLayer:RefeshFriendInfo(info)
    self.HandName.text = info.nickname

    --获取当前头像框
    local HandBlankID = info.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    local HandID = info.head
    local questJo = PortraitConfig.instance():getCfgWithId(HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
end

--显示系统规则
function BathroomControllerLayer:onRuleBtnClick()
    --TutoInfoBox:ShowMultiTutoImg({46, 47, 48}, nil)

    TutoInfoBox:ShowMultiTutoImg2({"bathroom1", "bathroom2", "bathroom3"}, nil)
end

function BathroomControllerLayer:StopHappyAnim(go)
    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(1.5):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                go:SetActive(false)
            end, true, false)
        )
    )
    table.insert(self.tw_happy, tw)
end

function BathroomControllerLayer:ShowHappyAnim(pos, point)
    for i = 1, #self.HappyPool do
        local hgo = self.HappyPool[i]
        if not hgo.activeSelf then
            hgo:SetActive(true)
            hgo.transform.position = pos
            hgo.transform:Find("root/add"):GetComponent("Text").text = "+" .. point
            local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, 5)
            local outPuts = JS2Items(lvFuncCfg.output)
            local index = self.roomId % 10
            local outPutItem = outPuts[index]
            local itemCfg = ItemDic.instance():getItemCfgWithId(outPutItem.id)
            hgo.transform:Find("root/img"):GetComponent("Image").sprite = DD.SkillAtlas[itemCfg.icon]
            self:StopHappyAnim(hgo)
            return
        end
    end

    --创建新的对象
    local _go = newObject(self.go_happy)
    _go:SetActive(true)
    _go.transform:SetParent(self.go_happy.transform.parent)
    _go.transform.position = pos
    _go.transform.localScale = Vector3(1, 1, 1)
    _go.transform:Find("root/add"):GetComponent("Text").text = "+" .. point

    local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, 5)
    local outPuts = JS2Items(lvFuncCfg.output)
    local index = self.roomId % 10
    local outPutItem = outPuts[index]
    local itemCfg = ItemDic.instance():getItemCfgWithId(outPutItem.id)
    _go.transform:Find("root/img"):GetComponent("Image").sprite = DD.SkillAtlas[itemCfg.icon]
    self:StopHappyAnim(_go)
    table.insert(self.HappyPool, _go)
end
--管理的返回快捷键
function BathroomControllerLayer:SetManagerBackBtn(b)
    if b then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:SetManagerBackBtn(false)
                self.InBathMgr:Show(false)
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--选人的返回快捷键
function BathroomControllerLayer:SetSelectherosBackBtn(b)
    if b then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:SetSelectherosBackBtn(false)
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--点击妹子拉出角色列表
function BathroomControllerLayer:onGirlClick(girl)
    if self.isMe then
        if girl.hid == 0 then
            -- self.Manager:Show(true)
            -- self.Manager:setBuildingAndRoom(104, self.roomId)
            -- self.Manager:openPage(1)
        else
            if self.heroOwnCount <= 0 then
                girl:showEmoj()
            else
                self:getReward(girl.hid)
            end
        end
    else
        GBIns:getFriendClickReward(
            girl.hid,
            self.visitRoom,
            self.uid,
            AsyncUI.action(function()
                --这个好友不能再点击了
                -- self.onFinishClick()
                girl:setVisitItem(false)
                self:RefeshClickTimes()
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )
    end
end

function BathroomControllerLayer:ChangeBg(skin)
    local skinId = 2001
    if skin > 0 then
        skinId = skin
    end
    local img_name = "bathBig" .. skinId
    loadSprite(self.buildBg, "eventbanner_" .. img_name, img_name, "EventBanner")
    self.SkinNow = skinId
end

function BathroomControllerLayer:refreshDecoration(room)
    for k, v in pairs(self.ambientEffect) do
        v:SetActive(false)
    end

    for i = 1, 3 do
        self:resetDecorationByDtype(room, i)
    end
end

function BathroomControllerLayer:resetDecorationByDtype(room, dtype)
    local decorate = room:getUsingDecorate(dtype)
    local cfg = nil
    if decorate then
        cfg = self:getDecorateCfg(room.rid, dtype, decorate.id)
    else
        cfg = self:getDecorateCfg(room.rid, dtype, nil)
    end

    if cfg ~= nil then
        local img_name = cfg.file_name

        if dtype == 1 then
            loadSprite(self.buildBg, "eventbanner_" .. img_name, img_name, "EventBanner")
        elseif dtype == 3 then
            self.isu.gameObject:SetActive(true)
            loadSprite(self.isu, "eventbanner_" .. img_name, img_name, "EventBanner", AsyncUI.action(function(image, sprite)
                image:SetNativeSize()
            end, true, false))
            local posArr = string.split(cfg.pos, "|")
            self.isu.transform.localPosition = Vector3(tonumber(posArr[1]), tonumber(posArr[2]), 0)
            self.isu.transform.localScale = Vector3(tonumber(posArr[3]), tonumber(posArr[3]), 1)
        elseif dtype == 2 then
        end

        if self.ambientEffect["ambient_" .. cfg.id] ~= nil then
            self.ambientEffect["ambient_" .. cfg.id]:SetActive(true)
        end
    else
        if dtype == 3 then
            self.isu.gameObject:SetActive(false)
        end
    end
end

function BathroomControllerLayer:getDecorateCfg(rid, dtype, did)
    for k, v in pairs(BaseDecorateData) do
        if did == nil then
            if v.bud_room == rid and v.type == dtype and v.is_default == 1 then
                return v
            end
        else
            if v.id == did then
                return v
            end
        end
    end

    return nil
end

function BathroomControllerLayer:RefeshBuildTime()
    for i = 1, #self.builds do
        self.builds[i]:SetLeftTime()
    end
end

function BathroomControllerLayer:CheckIfInBath(jid)
    local room_list = GBIns.room_list
    for k, v in pairs(room_list) do
        local room = v
        for k2, v2 in pairs(room.bathinfo) do
            local jid_ = tonumber(v2.hid)
            if jid_ == jid then
                return true
            end
        end
    end

    return false
end

function BathroomControllerLayer:changeRoom(rid)
    if self.roomId ~= rid then
        self:refreshMyRoom(rid)
    end
end

function BathroomControllerLayer:refreshMyRoom(rid)
    self.building = GBIns:getBuildingByBid(104)
    self.lvTxt.text = "LV-" .. self.building.lv
    self.roomId = rid
    self:refreshDropDownBox()
    self:refreshSeat(self.building)
    local room = self.building:getRoomByRid(rid)
    self:refreshRoomByRoomEntity(room)
end

function BathroomControllerLayer:refreshRoomByRoomEntity(room)
    -- self:ChangeBg(room.rid % 10 + 2000)
    self:refreshDecoration(room)

    local index = 1
    local showIndex = math.random(#room.heros)

    for k, v in pairs(room.heros) do
        self.bathgirlitems[index]:SetItem(v.hid, index)
        self.bathgirlitems[index].gameObject:SetActive(true)
        if self.isMe then
            --[[
            local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, self.building.lv)
            local capacity = 0
            if index == 4 then
                capacity = 0
            else
                local index = room.rid % 10
                local capacityStr = lvFuncCfg.hero_capacity
                local arr = string.split(capacityStr, "|")

                capacity = tonumber(arr[index])
            end
            self.bathgirlitems[index]:refreshCount(v.item_id, v.item_count, v.item_count >= capacity)
            ]]
        else
            local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, room.building.lv)
            local items = JS2Items(lvFuncCfg.visit_rew)
            local visitReward = items[index]
            if visitReward then
                local canClick = room.is_click
                if canClick == nil then
                    canClick = true
                end
                self.bathgirlitems[index]:setVisitItem(canClick and index == showIndex, visitReward)
            end
        end
        index = index + 1
    end
end

function BathroomControllerLayer:StopEmojTime()
    for i = 1, #self.bathgirlitems do
        self.bathgirlitems[i]:StopAnim()
    end
end

function BathroomControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if not (bool) then
        for i = 1, #self.tw_happy do
            self.tw_happy[i]:Kill()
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

function BathroomControllerLayer:onBackBtnClick()
    self:Show(false)
    self.onfinished()
    SoundUtil.instance():playBGM(self.lastBGM)
    destroy(self.gameObject)
end
function BathroomControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self.onAllfinish()
    SoundUtil.instance():playBGM(self.lastBGM)
end

function BathroomControllerLayer:onDestroy()
    for i = 1, #self.tw_happy do
        self.tw_happy[i]:Kill()
    end
    if self.tw ~= nil then
        self.tw:Kill()
    end

    EventDispatcher.instance():removeEvent(self.currencyListener.ename, self.currencyListener.el)
end

function BathroomControllerLayer:RefeshClickTimes()
    local times = GBIns.base_visit_num
    self.tex_clickTime.text = "<color=#FC525A>" .. times .. "</color>" .. "/" .. 10
end

function BathroomControllerLayer:onUpdate()
    if self.isMe then
        -- self.updateTick = self.updateTick + 1
        -- if self.updateTick < 30 then
        --     return
        -- else
        --     self.updateTick = 0
        -- end
        local building = GBIns:getBuildingByBid(104)
        local room = nil
        if building then
            room = building:getRoomByRid(self.roomId)
        end
        if room == nil then
            return
        end

        local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, building.lv)
        local outPuts = JS2Items(lvFuncCfg.output)
        local index = self.roomId % 10
        local outPutItem = outPuts[index]
        local rewTime = room.rew_time or 0

        local capacityStr = lvFuncCfg.hero_capacity
        local arr = string.split(capacityStr, "|")
        local capacity = 0
        if index == 4 then
            self.time1.text = ""
            self.time2.text = ""
            return
        else
            capacity = tonumber(arr[index])
        end
        local maxTime = rewTime + lvFuncCfg.output_interval * capacity / outPutItem.count
        local now = GBIns:GetServerTime()
        local left1 = 0
        local left2 = maxTime - now
        local heroOwnCount = 0
        if left2 < 0 then
            left2 = 0
            left1 = 0
            if rewTime > 0 then
                heroOwnCount = capacity
            end
        else
            local passTime = now - rewTime
            if passTime < 0 then
                passTime = 0
            end
            local rewardCounter = FloorNum(passTime / lvFuncCfg.output_interval)
            heroOwnCount = rewardCounter * outPutItem.count
            local nextTime = rewTime + lvFuncCfg.output_interval * (rewardCounter + 1)
            left1 = nextTime - now
        end

        self.heroOwnCount = heroOwnCount

        for k, v in pairs(self.bathgirlitems) do
            if v.hid and v.hid > 0 then
                v:refreshCount(outPutItem.id, heroOwnCount, heroOwnCount >= capacity)
            end
        end

        local rs1 = timestamp2CommonMaxHour(left1)
        local rs2 = timestamp2CommonMaxHour(left2)
        self.time1.text = formatNum(rs1.hour) .. ":" .. formatNum(rs1.minute) .. ":" .. formatNum(rs1.second)
        self.time2.text = formatNum(rs2.hour) .. ":" .. formatNum(rs2.minute) .. ":" .. formatNum(rs2.second)
    end
end


AsyncUI.install(BathroomControllerLayer, "ControllerLayer.NewBase.NewBathroomControllerLayer", 8, true)
return BathroomControllerLayer

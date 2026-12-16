local AsyncUI = require("Utils.AsyncUI")
local CommandCenter = {}

CommandCenter.__index = CommandCenter

local LuaResManager = require("Utils.LuaResManager")

local ParlorRole = import("ControllerLayer.Parlor.ParlorRole")
local HeroManage = import("ControllerLayer.NewBase.HeroManage")

local PortraitConfig = require "Config.PortraitConfig"
local UserParlorExp = require "Entity.UserParlorExp"
local EventDispatcher = import("Common.EventDispatcher")
local GameConfig = require "Config.data.GameConfig"
local RuleBoxLayer = import("ControllerLayer.TwoStageBox.RuleBoxLayer")
local BuildingUpPanel = import("ControllerLayer.NewBase.BuildingUpPanel")
local Building = import("Entity.Building")
local ItemDic = import("Config.ItemDic")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")

function CommandCenter:New(uid, parentTransform, onfinished, onAllfinish, friendList, onloadcomplete)
    local self = {}
    setmetatable(self, CommandCenter)
    self.uid = uid
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.friendList = friendList
    self._uiClass = CommandCenter
    return AsyncUI.begin(self, "ControllerLayer.NewBase.CommandCenter", AsyncUI.pack(uid, parentTransform, onfinished, onAllfinish, friendList), onloadcomplete)
end

function CommandCenter:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/ParlorController/ParlorControllerLayer"
    }, oncomplete)
end

function CommandCenter:afterpreload(uid, parentTransform, onfinished, onAllfinish, friendList)



    --ParlorController
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.updateTick = 0
    self.heroOwnCount = 0
    LuaResManager:loadRes(
        "ParlorController",
        "ParlorControllerLayer",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            --self.parentTransform = parentTransform
            --_go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
            copyBlackBorder(self.transform)
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

            self.luadelegate = ld
        end, true, false)
    )

    --玩家id
    self.uid = uid
    self.isMe = self.uid == GBIns.id

    self.refresh_handler = EventDispatcher.instance():addEvent("OnParlorExpChange", handler(self, self.OnParlorExpChange))
    self.currencyListener =
        EventDispatcher.instance():addEvent(
        "RefreshCurrency",
        AsyncUI.action(function()
            self.itemCount.text = GBIns:getItemCountById(302)
        end, true, false)
    )

    --移动区域
    self.moving_area = Util.FindChild(self.transform, "Bg0")

    self.CVS = self.transform:Find("CVS")
    --好友头像
    self.Head = self.transform:Find("CVS/Head").gameObject
    self.Head:SetActive(GBIns.id ~= self.uid)
    self.HandblankIcon = self.transform:Find("CVS/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("CVS/Head/handicon"):GetComponent("Image")
    self.HandName = self.transform:Find("CVS/Head/name"):GetComponent("Text")

    --UI摄像机
    self.UICam = self.transform:Find("UICam"):GetComponent("Camera")
    self.UICamBlur = self.transform:Find("UICam"):GetComponent("SuperBlur")
    self.UICamBlur.enabled = false
    --角色摄像机
    self.BGCam = self.transform:Find("BGCam"):GetComponent("Camera")

    --表情气泡
    self.emojGo = self.transform:Find("CVS/pos/emoj").gameObject
    self.emojGo:SetActive(false)

    --可以领取的道具
    self.getitemGo = self.transform:Find("CVS/pos/item").gameObject
    self.getitemGo:SetActive(false)

    --角色头上的道具
    self.ownItemGo = self.transform:Find("CVS/pos/ownItem").gameObject
    self.ownItemGo:SetActive(false)

    --今日点击次数
    self.tex_clickTime = self.transform:Find("CVS/ClickTimes/times"):GetComponent("Text")
    self.clickTimesGo = self.transform:Find("CVS/ClickTimes").gameObject

    self.CanDrag = true

    --底部菜单
    self.btnbg = self.transform:Find("CVS/btnbg").gameObject
    self.btnbg:SetActive(true)
    self.showBtn = self.transform:Find("CVS/showBtn").gameObject
    self.showBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.btnbg.activeSelf then
                self.btnbg:SetActive(false)
            else
                self.btnbg:SetActive(true)
            end
        end, true, false)
    )

    local itemCfg = ItemDic.instance():getItemCfgWithId(302)
    local itemIcon = self.transform:Find("CVS/contribution/icon"):GetComponent("Image")
    itemIcon.sprite = DD.SkillAtlas[itemCfg.icon]
    self.itemCount = self.transform:Find("CVS/contribution/count"):GetComponent("Text")
    self.itemCount.text = GBIns:getItemCountById(302)

    self.lvTxt = self.btnbg.transform:Find("btnInfo/lv"):GetComponent("Text")

    self.transform:Find("CVS/contribution"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            InfoBox:ShowContentBig(302)
        end, true, false)
    )
    --管理角色
    self.Manager =
        HeroManage:New(
        self.transform:Find("PopCVS/manager"),
        101,
        10101,
        AsyncUI.action(function()
            EasyTouch.SetEnabled(true)
            self.UICamBlur.enabled = false
            self.CanDrag = true
        end, true, false),
        AsyncUI.action(function(data)
            self:RefeshHeros(data)
        end, true, false)
    )

    self.Manager.gameObject:SetActive(false)

    --进入角色管理的按钮
    self.MgrBtnGo = self.transform:Find("CVS/btnbg/btnMgr").gameObject
    self.transform:Find("CVS/btnbg/btnMgr"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            EasyTouch.SetEnabled(false)
            self.UICamBlur.enabled = true
            self.Manager:setBuildingAndRoom(101, 10101)
            self.Manager:Show(true)
            self.CanDrag = false
        end, true, false)
    )
    --英文版适配
    if isENChannel() then
        self.tr_Mgr = self.transform:Find("CVS/btnbg/btnMgr")
        self.Mgr_t = self.MgrBtnGo.transform:Find("Text")
        self.Mgr_ent = self.MgrBtnGo.transform:Find("t1")
        self.btninfo = self.btnbg.transform:Find("btnInfo")
        self.info_lv = self.btninfo:Find("lv")
        self.info_t = self.btninfo:Find("Text")
        self.info_ent = self.btninfo.transform:Find("t1")
        self.contribution_rect = self.transform:Find("CVS/contribution/count"):GetComponent("RectTransform")

        
        if getCurrentLan() == "English" then
            self.Mgr_t.transform.localPosition = Vector3(-4.5,-2,0)
            self.Mgr_ent.gameObject:SetActive(false)
            self.info_ent.gameObject:SetActive(false)
            self.Mgr_ent.transform.localPosition = Vector3(self.Mgr_ent.transform.localPosition.x + 34.4, self.Mgr_ent.transform.localPosition.y, self.Mgr_ent.transform.localPosition.z)
        end

        if getCurrentLan() == "Thai" then
            self.rect_itemCount = self.transform:Find("CVS/contribution/count"):GetComponent("RectTransform")
            self.rect_itemCount.sizeDelta = Vector2(self.rect_itemCount.sizeDelta.x,36)
            self.rect_clickTime = self.transform:Find("CVS/ClickTimes/times"):GetComponent("RectTransform")
            self.rect_clickTime.sizeDelta = Vector2(self.rect_clickTime.sizeDelta.x,36)
            self.info_t.transform.localPosition = Vector3(106,-1.7,0)
            self.info_lv.transform.localPosition = Vector3(275.1,-2.9,0)
            self.Mgr_t.transform.localPosition = Vector3(17.9,-2,0)
            self.tr_Mgr.transform.localPosition = Vector3(-50,-3.6,0)
            self.contribution_rect.sizeDelta = Vector2(91.92,40)
        end
    end
    self.btnGetAllGo = self.transform:Find("CVS/btnGetAll").gameObject
    self.btnGetAllGo:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.getReward))

    --升级管理
    self.infoPanel =
        BuildingUpPanel:New(
        self.transform:Find("PopCVS/Info"),
        101,
        AsyncUI.action(function()
            EasyTouch.SetEnabled(true)
            self.UICamBlur.enabled = false
            self.CanDrag = true
        end, true, false),
        handler(self, self.afterLvUp)
    )
    self.btnInfoGo = self.transform:Find("CVS/btnbg/btnInfo").gameObject
    self.btnInfoGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            EasyTouch.SetEnabled(false)
            self.infoPanel:Show(true)
            self.UICamBlur.enabled = true
            self.CanDrag = false
        end, true, false)
    )
    self.infoPanel.gameObject:SetActive(false)

    --上一个好友的按钮
    self.PreBtnGo = self.transform:Find("CVS/btnPre").gameObject
    self.PreBtnGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFriendClick(-1)
        end, true, false)
    )
    self.PreBtnGo:SetActive(GBIns.id ~= self.uid)
    --下一个好友的按钮
    self.NextBtnGo = self.transform:Find("CVS/btnNext").gameObject
    self.NextBtnGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFriendClick(1)
        end, true, false)
    )
    self.friendList = friendList
    self.NextBtnGo:SetActive(GBIns.id ~= self.uid)
    if friendList ~= nil then
        for i = 1, #friendList do
            if friendList[i].uid == uid then
                self.friendIdx = i
                self:RefeshFriendInfo(friendList[i])
            end
        end

        self.NextBtnGo:SetActive(#friendList > 1)
        self.PreBtnGo:SetActive(#friendList > 1)
    else
        self.NextBtnGo:SetActive(false)
        self.PreBtnGo:SetActive(false)
    end

    self.headGo = self.transform:Find("CVS/Head").gameObject
    self.time1Go = self.transform:Find("CVS/time1").gameObject
    self.time2Go = self.transform:Find("CVS/time2").gameObject

    self.time1 = self.time1Go.transform:Find("t"):GetComponent("Text")
    self.time2 = self.time2Go.transform:Find("t"):GetComponent("Text")

    self.heros = {}

    self:GetRoomInfo()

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

    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )
    self.RuleBtn.gameObject:SetActive(true)

    --管理UI是否显示
    self.MgrBtnGo:SetActive(GBIns.id == self.uid)

    --center_node
    self.center_node = Util.FindChild(self.transform, "Bg0")
    self:SetEasyTouch()

    self:Show(true)

    DD.UICam.enabled = false

    return self

end

function CommandCenter:getReward()
    if self.heroOwnCount > 0 then
        GBIns:getBuildingReward(
            nil,
            101,
            10101,
            AsyncUI.action(function()
            end, true, false),
            NOP
        )
    end
end

--刷新好友的信息
function CommandCenter:RefeshFriendInfo(info)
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

function CommandCenter:OnFriendClick(add)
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

    self:GetRoomInfo()
end

--刷新角色气泡坐标
function CommandCenter:RefeshEmojPos()
    for k, v in pairs(self.heros) do
        if v ~= nil then
            v:SyncPos()
        end
    end
end

--刷新我方角色
function CommandCenter:refreshRoomGirls(data, isMe)
    local hData = {}

    local building = nil
    local room = nil
    if isMe then
        building = GBIns:getBuildingByBid(101)
        room = building:getRoomByRid(10101)
    else
        building = Building:New(data)
        room = building:getRoomByRid(10101)
    end
    --上阵的角色
    for k, v in pairs(room.heros) do
        hData["id_" .. v.hid] = v
    end
    --新增的角色
    local selectIndex = math.random(#hData)

    local index = 1
    for k, v in pairs(hData) do
        local isIn = false
        local pr = nil
        for k2, v2 in pairs(self.heros) do
            if v2.hid == v.hid then
                isIn = true
                pr = v2
                break
            end
        end
        if not isIn then
            local hid = v.hid
            if isMe then
                local hero = GBIns:getHeroWithHeroId(hid)
                v.skin = hero.skin
            end
            pr = ParlorRole:New(v, self.moving_area, self.emojGo, self.getitemGo, self.ownItemGo, self.UICam, self.BGCam)
            pr.gameObject.name = "hero_" .. v.hid
            self.heros[pr.gameObject.name] = pr
        end

        if not isMe then
            --新上的人
            local canClick = data.is_click
            if canClick == nil then
                canClick = true
            end
            canClick = canClick and index == selectIndex

            pr:SetUserId(
                data.uid,
                canClick,
                AsyncUI.action(function()
                    self:RefeshClickTimes()
                    for k3, v3 in pairs(self.heros) do
                        --所有的该好友角色不能再点击了
                        v3:RefeshCanClick(false)
                    end
                end, true, false)
            )
        else
            pr:SetUserId(GBIns.id, false, NOP)
        end
        index = index + 1
    end

    --删除不在里面的角色
    for k, v in pairs(self.heros) do
        local isIn = false
        for k2, v2 in pairs(hData) do
            if v2.hid == v.hid then
                isIn = true
                break
            end
        end
        if not isIn then
            self.heros[k] = nil
            destroy(v.gameObject)
        end
    end
end

--刷新角色
function CommandCenter:RefeshHeros(data)
    self:refreshRoomGirls(data, self.uid == GBIns.id)
end

--刷新房间
function CommandCenter:GetRoomInfo()
    self:refreshUI()
    self:RefeshClickTimes()

    GBIns:getBuildInfo(
        self.uid,
        101,
        AsyncUI.action(function(data)
            --GBIns.click_time=data.data.click_time;
            self:refreshRoom(data)

            self:RefeshClickTimes()
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
    -- end
end

function CommandCenter:refreshUI()
    self.btnbg:SetActive(self.uid == GBIns.id)
    self.showBtn:SetActive(self.uid == GBIns.id)
    self.time1Go:SetActive(self.uid == GBIns.id)
    self.time2Go:SetActive(self.uid == GBIns.id)
    self.btnGetAllGo:SetActive(self.uid == GBIns.id)
    self.headGo:SetActive(self.uid ~= GBIns.id)
    self.clickTimesGo:SetActive(self.uid ~= GBIns.id)
end

--刷新点击次数
function CommandCenter:RefeshClickTimes()
    local times = GBIns.base_visit_num
    self.tex_clickTime.text = "<color=#FC525A>" .. times .. "</color>" .. "/" .. 10
end

--刷新房间
function CommandCenter:refreshRoom(data)
    self.building = Building:New(data)
    self.lvTxt.text = "Lv-" .. self.building.lv

    --刷新Q版小人
    self:RefeshHeros(data)
end

function CommandCenter:afterLvUp()
    self.building = GBIns:getBuildingByBid(101)
    self.lvTxt.text = "Lv-" .. self.building.lv
end

--设置easytouch
function CommandCenter:SetEasyTouch()
    EasyTouch.SetEnabled(true)

    self.easy_touchstart = Util.EasyTouchTouchStartCallback(handler(self, self.OnFingerDown))
    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart + self.easy_touchstart
end

--点击
function CommandCenter:OnFingerDown(gesture)
    if gesture ~= nil then
        if gesture.pickedObject ~= nil then
            local go_name = gesture.pickedObject.name

            local pr = self.heros[go_name]
            if pr ~= nil then
                pr:OnClick()
            end
        end
    end
end

function CommandCenter:onUpdate()
    if self.CanDrag then
        if UnityEngine.Input.GetMouseButtonDown(0) then
            --记录鼠标按下的位置
            self.movepos = self.center_node.localPosition * 100 - UnityEngine.Input.mousePosition
        end

        --按下移动
        if UnityEngine.Input.GetMouseButton(0) then
            --记录鼠标按下的位置
            if UnityEngine.Input.mousePosition == nil then
                print("UnityEngine.Input.mousePosition is nil")
                return
            end
            if self.movepos == nil then
                print("self.movepos is nil")
                return
            end

            local p = UnityEngine.Input.mousePosition + self.movepos

            local screenwidth = UnityEngine.Screen.width
            local screenheight = UnityEngine.Screen.height

            local pct = screenwidth / screenheight
            local org_pct = pct

            local num = 450

            local width = pct * 720
            local tmp = (width - 1280) / 2.0 * 1.38
            num = 450 - tmp

            -- num = 450 - (UnityEngine.Screen.width - 1280)
            if p.x < -1 * num then
                p.x = -1 * num
            end
            if p.x > num then
                p.x = num
            end
            self.center_node.localPosition = Vector3(p.x / 100, 0, 0)

            self:RefeshEmojPos()
        end
    end

    if self.isMe then
        self.updateTick = self.updateTick + 1
        if self.updateTick < 30 then
            return
        else
            self.updateTick = 0
        end
        local building = GBIns:getBuildingByBid(101)
        local room = nil
        if building then
            room = building:getRoomByRid(10101)
        end
        if room == nil then
            return
        end

        local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(101, building.lv)
        local outPutItem = JSToItem(lvFuncCfg.output)
        local rewTime = room.rew_time or 0
        local capacity = lvFuncCfg.hero_capacity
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
            heroOwnCount = FloorNum(passTime / lvFuncCfg.output_interval) * outPutItem.count
            local nextTime = rewTime + lvFuncCfg.output_interval * (rewardCounter + 1)
            left1 = nextTime - now
        end
        self.heroOwnCount = heroOwnCount
        for k, v in pairs(self.heros) do
            if v.hid and v.hid > 0 then
                v:refreshCount(outPutItem.id, heroOwnCount, heroOwnCount >= capacity)
            end
        end
        local rs1 = timestamp2Common(left1)
        local rs2 = timestamp2Common(left2)
        self.time1.text = formatNum(rs1.hour) .. ":" .. formatNum(rs1.minute) .. ":" .. formatNum(rs1.second)
        self.time2.text = formatNum(rs2.hour) .. ":" .. formatNum(rs2.minute) .. ":" .. formatNum(rs2.second)
    end
end

function CommandCenter:onDestroy()
    self.luadelegate:SetOnUpdateDelegate(nil)
end

function CommandCenter:Show(bool)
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

function CommandCenter:onBackBtnClick()
    self:Show(false)
    self:Close()
    self.onfinished()
    destroy(self.gameObject)
end
function CommandCenter:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Close()
    destroy(self.gameObject)
    self.onAllfinish()
end

function CommandCenter:Close()
    DD.UICam.enabled = true
    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart - self.easy_touchstart
    EventDispatcher.instance():removeEvent("OnParlorExpChange", self.refresh_handler)
    EventDispatcher.instance():removeEvent(self.currencyListener.ename, self.currencyListener.el)
end

--显示系统规则
function CommandCenter:onRuleBtnClick()
    --[[
    local RuleBox = RuleBoxLayer:New(self.CVS, 13)
    RuleBox.gameObject.layer = 11
    ]]
    TutoInfoBox:ShowMultiTutoImg2({"center1", "center2", "center3"}, nil)
end


AsyncUI.install(CommandCenter, "ControllerLayer.NewBase.CommandCenter", 6, true)
return CommandCenter

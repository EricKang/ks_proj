local AsyncUI = require("Utils.AsyncUI")
local FriendControllerLayer = {
    --Tag页
    MenuTags = {},
    --好友、成就列表
    tr_FriendRoot = nil,
    Friend_item = nil,
    --无限列表
    SCView = nil
}

FriendControllerLayer.__index = FriendControllerLayer

local LuaResManager = require("Utils.LuaResManager")

local MenuTagItem = import(".MenuTag.MenuTagItem")
local FriendItem = import(".Friend.FriendItem")
local FriendInfo = import(".Friend.FriendInfo")
local EventDispatcher = require("Common.EventDispatcher")
local CommandCenter = require "ControllerLayer.NewBase.CommandCenter"
local GameConfig = require "Config.data.GameConfig"

function FriendControllerLayer:New(parentTransform, onfinished, onAllfinish, afterInit, onloadcomplete)
    local self = {}
    setmetatable(self, FriendControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.afterInit = afterInit
    self._uiClass = FriendControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.FriendControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, afterInit), onloadcomplete)
end

function FriendControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Friend/FriendController",
        "UI/Friend/FriendItem"
    }, oncomplete)
end

function FriendControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, afterInit)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform

    self.ShowList_Friend = {}

    self.afterInit = afterInit

    GBIns:getFriendList(
        nil,
        0,
        AsyncUI.action(function(data)
            -- self:AfertPullPvpRank()
            local lst = data.list --好友列表 state 状态：（0.待确认，1.已添加，2.已拒绝，3.删除好友）
            self.pushlist = data.push --推荐列表
            self.applylist = data.apply --申请列表
            self.alllist = lst --全部列表
            self.friendlist = {} --好友列表
            self.confirmlist = {} --待确认列表
            for i = 1, #lst do
                local friendIt = lst[i]
                if friendIt.state == 1 then
                    table.insert(self.friendlist, friendIt)
                end
                if friendIt.state == 0 then
                    table.insert(self.confirmlist, friendIt)
                end
            end

            self.friendNum = #self.friendlist

            self:Init()
        end, true, false),
        AsyncUI.action(function()
            --logError("拉取好友列表")
            self.onfinished()
        end, true, false)
    )

end

function FriendControllerLayer:Init()
    return AsyncUI.run(function()
    LuaResManager:loadRes(
        "Friend",
        "FriendController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(self.parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

            if self.afterInit ~= nil then
                self.afterInit()
            end
        end, true, false)
    )

    --Tag页
    local Tag_Friend = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "Tag_Friend").gameObject)
    local Tag_Request = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "Tag_Request").gameObject)
    local Tag_Recommend = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "Tag_Recommend").gameObject)
    local Tag_Blank = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "Tag_Blank").gameObject)
    Tag_Friend.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    Tag_Request.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    Tag_Recommend.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    Tag_Blank.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(4)
        end, true, false)
    )
    self.MenuTags = {}
    table.insert(self.MenuTags, Tag_Friend)
    table.insert(self.MenuTags, Tag_Request)
    table.insert(self.MenuTags, Tag_Recommend)
    table.insert(self.MenuTags, Tag_Blank)

    --好友小红点
    self.go_redpoint = Tag_Request.transform:Find("notselect/redpoint").gameObject
    self.go_redpoint_recive = Tag_Friend.transform:Find("notselect/redpoint").gameObject

    --无好友
    self.go_null = self.transform:Find("Empty").gameObject

    --返回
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

    --好友
    self.tr_FriendRoot = Util.FindChild(self.gameObject.transform, "Friend")
    LuaResManager:loadRes(
        "Friend",
        "FriendItem",
        AsyncUI.action(function(_prefab)
            self.Friend_item = newObject(_prefab)
        end, true, false)
    )
    self.Friend_item.transform:SetParent(self.tr_FriendRoot.transform)
    self.Friend_item:SetActive(false)

    self.SCView = self.tr_FriendRoot:GetComponent("SuperScrollViewController")

    self.SCView:NewScroll(
        self.Friend_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshFriend(Tr_item, _ItemId + 1)
        end, true, false)
    )
    self.ShowList_Friend = {}

    -- 左下按键、人数
    self.srerchFriend = Util.FindChild(self.transform, "SearchFriend").gameObject

    self.srerchBtn = Util.FindChild(self.srerchFriend.transform, "searchBtn")
    self.srerchBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnSrerchFriendClick()
        end, true, false)
    )
    self.allrejectBtn = Util.FindChild(self.transform, "allrejectBtn")
    self.allrejectBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnAllRejectClick()
        end, true, false)
    )
    self.allconfirmBtn = Util.FindChild(self.transform, "allconfirmBtn")
    self.allconfirmBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnAllConfirmClick()
        end, true, false)
    )
    self.refeshBtn = Util.FindChild(self.transform, "refeshBtn")
    self.refeshBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnRefeshRecommondClick()
        end, true, false)
    )
    self.refesh_tex = self.refeshBtn.transform:Find("title"):GetComponent("Text")
    self.refesh_tex.text = GetUITransTex(10170)

    self.alladdBtn = Util.FindChild(self.transform, "alladdBtn")
    self.alladdBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnAllAddClick()
        end, true, false)
    )

    self.allgetBtn = Util.FindChild(self.transform, "allgetBtn")
    self.allgetBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnAllGetClick()
        end, true, false)
    )
    self.allgiveBtn = Util.FindChild(self.transform, "allgiveBtn")
    self.allgiveBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnAllGiveClick()
        end, true, false)
    )

    --信息
    local finfo_tr = self.transform:Find("FriendInfo")
    self.friendInfo =
        FriendInfo:New(
        finfo_tr,
        AsyncUI.action(function(it)
            self:OnClickItem(it)
        end, true, false),
        AsyncUI.action(function(it)
            self:OnClickItem(it)
        end, true, false)
    )

    self.tex_FriendNum = self.transform:Find("FriendNum/num"):GetComponent("Text")

    --搜索框
    self.searchTex = self.transform:Find("SearchFriend/searchinput"):GetComponent("InputField")

    --是否允许邀请
    self.inviteBtn = Util.FindChild(self.transform, "inviteBtn")
    self.inviteBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnInviteStateClick()
        end, true, false)
    )
    self.inviteSelect = self.transform:Find("inviteBtn/inviteGo/select").gameObject

    --友情点
    self.friendpoint = self.transform:Find("GiveNum/num"):GetComponent("Text")
    self.continue = nil

    self.onFriend_handler = EventDispatcher.instance():addEvent("onFriend", handler(self, self.onFriend))

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    if not GBIns:isTutoEnd("FriendLayer") then
        TutoInfoBox:ShowMultiTutoImg({9, 10, 11}, nil)
        GBIns:saveTuto(
            "FriendLayer",
            AsyncUI.action(function()
            end, true, false),
            AsyncUI.action(function()
            end, true, false),
            true
        )
    end

    --排序
    self.sortType = 0
    self.sortString = {GetUITransTex(10047), GetUITransTex(11013)}

    local sortBtn = self.transform:Find("sortBtn")
    sortBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onSortClick))
    self.sortTxt = sortBtn:Find("title"):GetComponent("Text")
    self.sortTxt.text = self.sortString[self.sortType + 1]

    self:Show(true)

    return self

    end)
end

function FriendControllerLayer:onSortClick()
    self.sortType = (self.sortType + 1) % 2
    self.sortTxt.text = self.sortString[self.sortType + 1]
    self:sortList()
    self.SCView:ContinueScroll(#self.ShowList_Friend)
end

--改变邀请状态
function FriendControllerLayer:OnInviteStateClick()
    local invite = 1
    if GBIns.friend_invite == 1 then
        invite = 2
    end
    GBIns:changeFriendInvite(
        invite,
        AsyncUI.action(function()
            self:setInviteState()
        end, true, false),
        AsyncUI.action(function()
            logError("改变状态失败")
        end, true, false)
    )
end

--设置邀请状态
function FriendControllerLayer:setInviteState()
    self.inviteSelect:SetActive(GBIns.friend_invite == 1)
end

--显示系统规则
function FriendControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg({9, 10, 11}, nil)
end

function FriendControllerLayer:StartCD()
    if self.continue ~= nil then
        coroutine.stop(self.continue)
        self.continue = nil
    end

    self.continue =
        coroutine.start(
        AsyncUI.action(function()
            self.refesh_tex.text = self.CD
            for i = 1, math.ceil(self.CD) do
                self.refesh_tex.text = self.CD
                if not AsyncUI.wait(1) then return end
                self.CD = self.CD - 1
            end

            self.refesh_tex.text = GetUITransTex(10170)
        end, true, false),
        self.transform
    )
end

function FriendControllerLayer:CheckCD()
    self.CD = RefreshFriendCDStick - os.time()
    if self.CD > 0 then
        self:StartCD()
    end
end

--刷新推荐按钮
function FriendControllerLayer:OnRefeshRecommondClick()
    if self.CD > 0 then
        do
            return
        end
    end

    RefreshFriendCDStick = os.time() + 30
    self:CheckCD()
    GBIns:getFriendList(
        nil,
        1,
        AsyncUI.action(function(data)
            -- self:AfertPullPvpRank()
            local lst = data.list --好友列表 state 状态：（0.待确认，1.已添加，2.已拒绝，3.删除好友）
            self.pushlist = data.push --推荐列表
            self.applylist = data.apply --申请列表
            self.alllist = lst --全部列表
            self.friendlist = {} --好友列表
            self.confirmlist = {} --待确认列表
            for i = 1, #lst do
                local friendIt = lst[i]
                if friendIt.state == 1 then
                    table.insert(self.friendlist, friendIt)
                end
                if friendIt.state == 0 then
                    table.insert(self.confirmlist, friendIt)
                end
            end

            self:RefeshFriend(self.NowSelectTagIndex)
        end, true, false),
        AsyncUI.action(function()
            logError("拉取好友列表失败")
        end, true, false)
    )
    --logError("刷新推荐")
end

function FriendControllerLayer:Show(bool)
    if bool then
        self:MakeSelect(1)

        self:CheckCD()

        self.refesh_tex.text = GetUITransTex(10170)
    end
    if not (bool) then
        if self.continue ~= nil then
            coroutine.stop(self.continue)
            self.continue = nil
        end
    end
    self.gameObject:SetActive(bool)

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

function FriendControllerLayer:RefeshFriendPoint()
    self.friendpoint.text = GBIns.daily_fship_point .. "/" .. GameConfig.max_friendpt
end

function FriendControllerLayer:ClearGC()
    EventDispatcher.instance():removeEvent(self.onFriend_handler.ename, self.onFriend_handler.el)
end

function FriendControllerLayer:onDestroy()
    self:ClearGC()
end

--Tag页切换
function FriendControllerLayer:MakeSelect(index)
    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self.allrejectBtn.gameObject:SetActive(false)
    self.refeshBtn.gameObject:SetActive(false)
    self.alladdBtn.gameObject:SetActive(false)
    self.allconfirmBtn.gameObject:SetActive(false)
    self.allgetBtn.gameObject:SetActive(false)
    self.allgiveBtn.gameObject:SetActive(false)

    self:RefeshFriend(index)

    if index == 1 then
        --好友
        self.allgetBtn.gameObject:SetActive(true)
        self.allgiveBtn.gameObject:SetActive(true)
    elseif index == 2 then
        --申请
        self.allrejectBtn.gameObject:SetActive(true)
        self.allconfirmBtn.gameObject:SetActive(true)
    elseif index == 3 then
        --推荐
        self.refeshBtn.gameObject:SetActive(true)
        self.alladdBtn.gameObject:SetActive(true)
    elseif index == 4 then
    --黑名单
    end

    self:setInviteState()

    self.NowSelectTagIndex = index
end

function FriendControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function FriendControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

---------------------------------------------------------------------------好友部分
---------------------------------------------------------------------------好友部分
---------------------------------------------------------------------------好友部分

--好友监听
function FriendControllerLayer:onFriend(msg)
    --logError("新的好友监听2")
    local temp = {}
    table.insert(temp, msg.data)

    if msg.data.state == 3 then --删除
        self:refeshFriendDelState(temp)
    elseif msg.data.state == 2 then --拒绝
        --self:refeshFriendDelState(temp)
    elseif msg.data.state == 1 then --同意
        self:refeshFriendState(temp)
    elseif msg.data.state == 0 then --申请
        self:addFriend(temp)
        self:refeshFriendState(temp)
    end
end

--刷新好友
function FriendControllerLayer:RefeshFriend(index)
    self.index = index
    GBIns.friend_apply = (#self.confirmlist > 0)
    self.go_redpoint:SetActive(GBIns.friend_apply)

    self.go_redpoint_recive:SetActive(false)
    --好友列表的可领取小红点
    for i = 1, #self.friendlist do
        if self.friendlist[i].gain_point == 1 then
            GBIns.friend_apply = true
            self.go_redpoint_recive:SetActive(true)
        end
    end
    if GameConfig.max_friendpt <= GBIns.daily_fship_point then
        self.go_redpoint_recive:SetActive(false)
        --GBIns.friend_apply = false
    end

    self:GetFriendList(index)

    local num = #self.ShowList_Friend
    self.go_null:SetActive(num == 0)

    self.friendNum = #(self.friendlist)
    self.tex_FriendNum.text = self.friendNum .. "/" .. GameConfig.max_friends

    self:RefeshFriendPoint()

    self.SCView:ContinueScroll(#self.ShowList_Friend)
end

--刷新单个好友
function FriendControllerLayer:OnRefeshFriend(_transform, ID)
    local qi =
        FriendItem:SetItem(
        self.index,
        _transform,
        self.ShowList_Friend[ID],
        AsyncUI.action(function(_qi)
            self:OnClickItem(_qi)
        end, true, false)
    )
end

--添加好友
function FriendControllerLayer:addFriend(data)
    for p = 1, #data do
        --往全部中添加
        --table.insert( self.alllist,data[p] );

        --往申请列表中添加
        --table.insert( self.confirmlist,data[p] );

        --从推荐里删除
        for i = #self.pushlist, 1, -1 do
            if self.pushlist[i].uid == data[p].uid then
                table.remove(self.pushlist, i)
                break
            end
        end
    end

    --刷新列表
    self:RefeshFriend(self.NowSelectTagIndex)
end

--刷新状态
function FriendControllerLayer:refeshFriendState(data)
    table.Clear(self.friendlist)
    --好友列表
    table.Clear(self.confirmlist)
    --待确认列表

    --刷新全部列表

    for p = 1, #data do
        local inlist = false
        for i = 1, #self.alllist do
            local friendIt = self.alllist[i]
            if friendIt.id == data[p].id then
                inlist = true
                self.alllist[i] = data[p]
                break
            end
        end
        if not inlist then
            table.insert(self.alllist, data[p])
        end
    end

    for i = 1, #self.alllist do
        local friendIt = self.alllist[i]
        if friendIt.state == 1 then
            table.insert(self.friendlist, friendIt)
        end
        if friendIt.state == 0 then
            table.insert(self.confirmlist, friendIt)
        end
    end

    --刷新列表
    self:RefeshFriend(self.NowSelectTagIndex)
end

--删除好友
function FriendControllerLayer:refeshFriendDelState(data)
    table.Clear(self.friendlist)
    --好友列表
    table.Clear(self.confirmlist)
    --待确认列表

    --刷新全部列表
    for p = 1, #data do
        for i = 1, #self.alllist do
            local friendIt = self.alllist[i]
            if friendIt.id == data[p].id then
                table.remove(self.alllist, i)
                break
            end
        end
    end

    for i = 1, #self.alllist do
        local friendIt = self.alllist[i]
        if friendIt.state == 1 then
            table.insert(self.friendlist, friendIt)
        end
        if friendIt.state == 0 then
            table.insert(self.confirmlist, friendIt)
        end
    end

    --刷新列表
    self:RefeshFriend(self.NowSelectTagIndex)
end

function FriendControllerLayer:checkCanAddFriend()
    if self.friendNum >= GameConfig.max_friends then
        PopBox:ShowPopID(20092) --好友已满
        return false
    end

    return true
end

--点击回调
function FriendControllerLayer:OnClickItem(info)
    return AsyncUI.run(function()
    --申请单个好友
    if info.type == "addfriend" then
        --同意单个好友
        if not self:checkCanAddFriend() then
            do
                return
            end
        end

        local ids = {}
        table.insert(ids, info.uid)
        GBIns:applyFriend(
            ids,
            AsyncUI.action(function(data)
                self:addFriend(data.add)
            end, true, false),
            AsyncUI.action(function()
                logError("申请好友失败")
            end, true, false)
        )
    elseif info.type == "confirmfriend" then
        --拒绝单个好友
        if not self:checkCanAddFriend() then
            do
                return
            end
        end

        local ids = {}
        table.insert(ids, info.id)
        GBIns:setFriendApply(
            ids,
            1,
            AsyncUI.action(function(data)
                self:refeshFriendState(data.list)
            end, true, false),
            AsyncUI.action(function()
                logError("同意好友失败")
            end, true, false)
        )
    elseif info.type == "rejectfriend" then
        --删除单个好友
        local ids = {}
        table.insert(ids, info.id)
        GBIns:setFriendApply(
            ids,
            2,
            AsyncUI.action(function(data)
                self:refeshFriendDelState(data.list)
            end, true, false),
            AsyncUI.action(function()
                logError("拒绝好友失败")
            end, true, false)
        )
    elseif info.type == "delfriend" then
        PopTalkBox:ShowContentWithIdAndItemifno4(
            10047,
            info.nickname,
            "",
            "",
            "",
            AsyncUI.action(function()
                -- body
                GBIns:deleteFriend(
                    info.id,
                    AsyncUI.action(function(data)
                        self:refeshFriendDelState(data)
                    end, true, false),
                    AsyncUI.action(function()
                        logError("删除好友失败")
                    end, true, false)
                )
            end, true, false)
        )
    end

    --好友详细
    if info.type == "showinfo" then
        --赠送友情点单个好友
        if self.NowSelectTagIndex == 1 then
            self.friendInfo:Show(info.item, 2)
        else
            self.friendInfo:Show(info.item, 1)
        end
    elseif info.type == "givepoint" then
        --领取友情点单个好友
        local ids = {}
        table.insert(ids, info.id)
        GBIns:giveFriendShipPoint(
            ids,
            AsyncUI.action(function(data)
                self:refeshFriendState(data.list)
            end, true, false),
            AsyncUI.action(function()
                logError("赠送友情点失败")
            end, true, false)
        )
    elseif info.type == "receivepoint" then
        --点击pvp
        if GameConfig.max_friendpt <= GBIns.daily_fship_point then
            PopBox:ShowPopID(20192)
        else
            local ids = {}
            table.insert(ids, info.id)
            GBIns:gainFriendShipPoint(
                ids,
                AsyncUI.action(function(data)
                    self:refeshFriendState(data.list)
                end, true, false),
                AsyncUI.action(function()
                    logError("领取友情点失败")
                end, true, false)
            )
        end
    elseif info.type == "makepvp" then
        --进入好友房间
        BattleSceneFrom = "pvpcontroller" .. "|" .. 3
        GBIns:inviteFriendPvp(
            info.id,
            AsyncUI.action(function(data)
                FriendPvpPopBox:Show(true, 1, data)
            end, true, false),
            AsyncUI.action(function()
                logError("邀请pvp失败")
            end, true, false)
        )
    elseif info.type == "visitroom" then
        local fList = {}
        for i = 1, #self.friendlist do
            if self.friendlist[i].parlor_state then
                table.insert(fList, self.friendlist[i])
            end
        end


        AsyncUI.new(CommandCenter, info.id, self.uiroot, AsyncUI.action(function()
                --self.gameObject:SetActive(true)
                self:Show(true)
            end, true, false), AsyncUI.action(function()
                --self.gameObject:SetActive(true)
                self:Show(true)
            end, true, false), fList)
    self:Show(false)
    end

    end)
end

--从表里拿好友
function FriendControllerLayer:GetFriendList(index)
    table.Clear(self.ShowList_Friend)

    if index == 1 then
        --好友
        for i = 1, #self.friendlist do
            table.insert(self.ShowList_Friend, self.friendlist[i])
        end
    elseif index == 2 then
        --申请
        for i = 1, #self.confirmlist do
            table.insert(self.ShowList_Friend, self.confirmlist[i])
        end
    elseif index == 3 then
        --推荐
        for i = 1, #self.pushlist do
            --可添加
            self.pushlist[i].recomendType = 0

            --查看是否是被申请中
            for j = 1, #self.confirmlist do
                local f = self.confirmlist[j]
                if f.uid == self.pushlist[i].uid then
                    self.pushlist[i].recomendType = 1
                end
            end

            --查看是否是申请中
            for j = 1, #self.applylist do
                local f = self.applylist[j]
                if tonumber(f) == self.pushlist[i].uid then
                    self.pushlist[i].recomendType = 1
                end
            end

            --查看是否是已添加
            for j = 1, #self.friendlist do
                local f = self.friendlist[j]
                if f.uid == self.pushlist[i].uid then
                    self.pushlist[i].recomendType = 2
                end
            end

            table.insert(self.ShowList_Friend, self.pushlist[i])
        end
    elseif index == 4 then
    --黑名单
    end

    self:sortList()
end

function FriendControllerLayer:sortList()
    table.sort(
        self.ShowList_Friend,
        AsyncUI.action(function(a, b)
            if self.sortType == 0 then
                if a.lv == b.lv then
                    return a.login_time > b.login_time
                else
                    return a.lv > b.lv
                end
            else
                local aWeight = a.login_time
                local bWeight = b.login_time
                if a.online then
                    aWeight = aWeight + 864000
                end
                if b.online then
                    bWeight = bWeight + 864000
                end

                return aWeight > bWeight
            end

            return a.lv > b.lv
        end, true, false)
    )
end

--查找按钮
function FriendControllerLayer:OnSrerchFriendClick()
    --logError("查找好友")

    local content = string.trim(self.searchTex.text)
    if string.IsNullOrEmpty(content) then
        PopBox:ShowPopID(20180)
        return
    end

    GBIns:getFriendList(
        content,
        0,
        AsyncUI.action(function(data)
            -- self:AfertPullPvpRank()
            local lst = data.push --好友列表 state 状态：（0.待确认，1.已添加，2.已拒绝，3.删除好友）

            if #lst > 0 then
                self.pushlist = lst
                if data.apply ~= nil then
                    self.applylist = data.apply
                end
                self:MakeSelect(3)
            else
                PopBox:ShowPopID(20100)
            end
        end, true, false),
        AsyncUI.action(function()
            logError("查找好友失败")
        end, true, false)
    )
end
--移除所有按钮
function FriendControllerLayer:OnAllDelClick()
    --logError("移除所有")
end

--添加所有推荐按钮
function FriendControllerLayer:OnAllAddClick()
    if not self:checkCanAddFriend() then
        do
            return
        end
    end

    local ids = {}
    for i = 1, #self.pushlist do
        if self.pushlist[i].recomendType == 0 then
            table.insert(ids, self.pushlist[i].uid)
        end
    end

    if #ids > 0 then
        GBIns:applyFriend(
            ids,
            AsyncUI.action(function(data)
                self:addFriend(data.add)
            end, true, false),
            AsyncUI.action(function()
                logError("一键申请好友失败")
            end, true, false)
        )
    end
end

--一键同意
function FriendControllerLayer:OnAllConfirmClick()
    if not self:checkCanAddFriend() then
        do
            return
        end
    end

    local ids = {}
    for i = 1, #self.confirmlist do
        table.insert(ids, self.confirmlist[i].id)
    end

    if #ids > 0 then
        GBIns:setFriendApply(
            ids,
            1,
            AsyncUI.action(function(data)
                self:refeshFriendState(data.list)
            end, true, false),
            AsyncUI.action(function()
                logError("一键同意好友失败")
            end, true, false)
        )
    end
end

--一键拒绝
function FriendControllerLayer:OnAllRejectClick()
    local ids = {}
    for i = 1, #self.confirmlist do
        table.insert(ids, self.confirmlist[i].id)
    end

    if #ids > 0 then
        GBIns:setFriendApply(
            ids,
            2,
            AsyncUI.action(function(data)
                self:refeshFriendDelState(data.list)
            end, true, false),
            AsyncUI.action(function()
                logError("一键拒绝好友失败")
            end, true, false)
        )
    end
end

--一键获取
function FriendControllerLayer:OnAllGetClick()
    if GameConfig.max_friendpt <= GBIns.daily_fship_point then
        PopBox:ShowPopID(20192)
        do
            return
        end
    end

    --领取友情点单个好友
    local ids = {}
    for i = 1, #self.friendlist do
        if self.friendlist[i].gain_point == 1 then
            table.insert(ids, self.friendlist[i].id)
        end
    end

    if #ids > 0 then
        GBIns:gainFriendShipPoint(
            ids,
            AsyncUI.action(function(data)
                self:refeshFriendState(data.list)
            end, true, false),
            AsyncUI.action(function()
                logError("领取友情点失败")
            end, true, false)
        )
    end
end

--一键赠送
function FriendControllerLayer:OnAllGiveClick()
    local ids = {}
    for i = 1, #self.friendlist do
        if self.friendlist[i].give_point == 0 then
            table.insert(ids, self.friendlist[i].id)
        end
    end

    if #ids > 0 then
        GBIns:giveFriendShipPoint(
            ids,
            AsyncUI.action(function(data)
                self:refeshFriendState(data.list)
            end, true, false),
            AsyncUI.action(function()
                logError("赠送友情点失败")
            end, true, false)
        )
    end
end


AsyncUI.install(FriendControllerLayer, "ControllerLayer.FriendControllerLayer", 5, true)
return FriendControllerLayer

local AsyncUI = require("Utils.AsyncUI")
local ParlorControllerLayer = {}

ParlorControllerLayer.__index = ParlorControllerLayer

local LuaResManager = require("Utils.LuaResManager")

local ParlorRole = import(".Parlor.ParlorRole")
local InParlorItem = import(".Parlor.InParlorItem")
local ParlorProgress = import(".Parlor.ParlorProgress")
local ParlorManager = import(".Parlor.ParlorManager")

local PortraitConfig = require "Config.PortraitConfig"
local UserParlorExp = require "Entity.UserParlorExp"
local EventDispatcher = import("..Common.EventDispatcher")
local GameConfig = require "Config.data.GameConfig"
local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")

function ParlorControllerLayer:New(uid, parentTransform, onfinished, onAllfinish, friendList, onloadcomplete)
    local self = {}
    setmetatable(self, ParlorControllerLayer)
    self.uid = uid
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.friendList = friendList
    self._uiClass = ParlorControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.ParlorControllerLayer", AsyncUI.pack(uid, parentTransform, onfinished, onAllfinish, friendList), onloadcomplete)
end

function ParlorControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/ParlorController/ParlorControllerLayer"
    }, oncomplete)
end

function ParlorControllerLayer:afterpreload(uid, parentTransform, onfinished, onAllfinish, friendList)




    --ParlorController
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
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
            copyBlackBorder(self.transform);
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate)) 
            
            self.luadelegate = ld
        end, true, false)
    )


    --玩家id
    self.uid=uid;

    self.refresh_handler=EventDispatcher.instance():addEvent("OnParlorExpChange", handler(self, self.OnParlorExpChange))

    --移动区域
    self.moving_area = Util.FindChild(self.transform,"Bg0")

    self.CVS = self.transform:Find("CVS")
    --好友头像
    self.Head=self.transform:Find("CVS/Head").gameObject;
    self.Head:SetActive( GBIns.id~=self.uid)
    self.HandblankIcon = self.transform:Find("CVS/Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("CVS/Head/handicon"):GetComponent("Image")
    self.HandName =self.transform:Find("CVS/Head/name"):GetComponent("Text")

    --UI摄像机
    self.UICam=self.transform:Find("UICam"):GetComponent("Camera");
    --角色摄像机
    self.BGCam=self.transform:Find("BGCam"):GetComponent("Camera");

    --表情气泡
    self.emojGo=self.transform:Find("CVS/pos/emoj").gameObject;
    self.emojGo:SetActive(false);

    --可以领取的道具
    self.getitemGo=self.transform:Find("CVS/pos/item").gameObject;
    self.getitemGo:SetActive(false);

    --今日点击次数
    self.tex_clickTime=self.transform:Find("CVS/ClickTimes/times"):GetComponent("Text");

    self.CanDrag=true;
    --当前进度开始
    self.Progress=ParlorProgress:New(self.transform:Find("CVS/progress").gameObject,self);
    --管理角色
    self.Manager=ParlorManager:New(self.transform:Find("CVS/manager").gameObject,AsyncUI.action(function (  )
        self.Progress:Show(true);
    end, true, false),AsyncUI.action(function ( data )
        self:RefeshRoomHeros(data);
    end, true, false),AsyncUI.action(function (  )
        EasyTouch.SetEnabled(true)
        self.CanDrag=true;
    end, true, false));
    --进入管理的按钮
    self.MgrBtnGo=self.transform:Find("CVS/btnMgr").gameObject;
    self.transform:Find("CVS/btnMgr"):GetComponent("JButton"):SetOnClickLuaCallback(
    AsyncUI.action(function()
        EasyTouch.SetEnabled(false)
        self.Manager:Show(true);
        self.CanDrag=false;
    end, true, false)
    )

    --上一个好友的按钮
    self.PreBtnGo=self.transform:Find("CVS/btnPre").gameObject;
    self.PreBtnGo:GetComponent("JButton"):SetOnClickLuaCallback(
    AsyncUI.action(function()
        self:OnFriendClick(-1)
    end, true, false)
    )
    self.PreBtnGo:SetActive( GBIns.id~=self.uid)
    --下一个好友的按钮
    self.NextBtnGo=self.transform:Find("CVS/btnNext").gameObject;
    self.NextBtnGo:GetComponent("JButton"):SetOnClickLuaCallback(
    AsyncUI.action(function()
        self:OnFriendClick(1)
    end, true, false)
    )
    self.friendList=friendList;
    self.NextBtnGo:SetActive( GBIns.id~=self.uid)
    if friendList~= nil then
        for i=1,#friendList do
            if friendList[i].uid==uid then
                self.friendIdx=i;
                self:RefeshFriendInfo(friendList[i]);
            end
        end
    end





    self.heros={}

    self:GetRoomInfo();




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

    self.RuleBtn = Util.FindChild(self.gameObject.transform,"RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onRuleBtnClick()
    end, true, false));
    self.RuleBtn.gameObject:SetActive(true)


    --管理UI是否显示
    self.MgrBtnGo:SetActive( GBIns.id==self.uid)

    --center_node
    self.center_node = Util.FindChild(self.transform,"Bg0")
    self:SetEasyTouch();

    self:Show(true)
    DD.UICam.enabled=false;
    return self

end

--刷新好友的信息
function ParlorControllerLayer:RefeshFriendInfo(info)

    self.HandName.text=info.nickname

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

function ParlorControllerLayer:OnFriendClick(add)
    local idx=self.friendIdx+add;
    if idx<1 then
        idx=#self.friendList;
    end
    if idx>#self.friendList then
        idx=1;
    end
    self.friendIdx=idx;

    self.uid=self.friendList[idx].uid;
    self:RefeshFriendInfo(self.friendList[idx]);

    self:GetRoomInfo();

end

--显示进度条
function ParlorControllerLayer:ShowProgress(b)
    
    self.go_progress:SetActive(b);

end

--刷新进度条
function ParlorControllerLayer:OnParlorExpChange(data)

    --刷新进度条
    self.Progress:RefeshOneItem(data.data)

end


--刷新角色气泡坐标
function ParlorControllerLayer:RefeshEmojPos()
    
    
    for k,v in pairs(self.heros) do
        if v~= nil then
            v:SyncPos();
        end
    end

end

--刷新我方角色
function ParlorControllerLayer:RefeshMyHeros(data)
    
    local hData={};

    --上阵的角色
    for k,v in pairs(data.heros) do
        if v.isselect then
            hData["id_"..v.hid]=v;
        end
    end
    


    --新增的角色
    for k,v in pairs(hData) do
        local isIn=false;
        for k2,v2 in pairs(self.heros) do
            if v2.hid==v.hid then
                isIn=true;
                break;
            end
        end
        if not isIn then
            local pr=ParlorRole:New(v , self.moving_area ,self.emojGo,self.getitemGo,self.UICam,self.BGCam)
            pr.gameObject.name="hero_"..v.hid
            self.heros[pr.gameObject.name]=pr;

            if data.data~= nil and data.data.id ~= nil then
                pr:SetUserId(data.data.id,data.click,AsyncUI.action(function (  )
                    self:RefeshClickTimes();
                    for k3,v3 in pairs(self.heros) do
                        --所有的该好友角色不能再点击了
                        v3:RefeshCanClick(false);
                    end
                end, true, false));
            --新上的人
            else
                pr:SetUserId(GBIns.id,false,AsyncUI.action(function (  )
                    self:RefeshClickTimes();
                    for k3,v3 in pairs(self.heros) do
                        --所有的该好友角色不能再点击了
                        v3:RefeshCanClick(false);
                    end
                end, true, false));
            end
        end
    end

    --删除不在里面的角色
    for k,v in pairs(self.heros) do
        local isIn=false;
        for k2,v2 in pairs(hData) do
            if v2.hid==v.hid then
                isIn=true;
                break;
            end
        end
        if not isIn then
            self.heros[k]=nil;
            destroy(v.gameObject)
        end
    end





    self.Progress:RefeshHeros();
end
--刷新好友角色
function ParlorControllerLayer:RefeshFriendHeros(data)


    --删除所有的角色
    for k,v in pairs(self.heros) do
        self.heros[k]=nil;
        destroy(v.gameObject)
    end
    self.heros={}


    local hData={};

    --上阵的角色
    for k,v in pairs(data.heros) do
        if v.isselect then
            hData["id_"..v.hid]=v;
        end
    end
    


    --新增的角色
    for k,v in pairs(hData) do

        local pr=ParlorRole:New(v , self.moving_area ,self.emojGo,self.getitemGo,self.UICam,self.BGCam)
        pr.gameObject.name="hero_"..v.hid
        self.heros[pr.gameObject.name]=pr;

        pr:SetUserId(data.data.id,data.click,AsyncUI.action(function (  )
            self:RefeshClickTimes();
            for k3,v3 in pairs(self.heros) do
                --所有的该好友角色不能再点击了
                v3:RefeshCanClick(false);
            end
        end, true, false));

    end


    --只要有一个被领取全部不可以领取
    local canGet=true;
    for k3,v3 in pairs(self.heros) do
        --所有的该好友角色不能再点击了
        if not v3.canClick then
            canGet=false;
        end
    end
    if not canGet then
        for k3,v3 in pairs(self.heros) do
            --所有的该好友角色不能再点击了
            v3:RefeshCanClick(false);
        end
    end

    self.Progress:RefeshHeros();
end


--刷新角色
function ParlorControllerLayer:RefeshHeros(data)
    if self.uid==GBIns.id then
        self:RefeshMyHeros(data)
    else
        self:RefeshFriendHeros(data)
    end

end

--刷新房间
function ParlorControllerLayer:GetRoomInfo()
    
    GBIns:getParlorRoomData(self.uid,AsyncUI.action(function(data)


        self.ParlorList=data;

        --GBIns.click_time=data.data.click_time;

        self:RefeshRoomHeros(data);

        self.Progress:RefeshItems(data);

        self:RefeshClickTimes();


    end, true, false),AsyncUI.action(function ()
        
    end, true, false))

end

--刷新点击次数
function ParlorControllerLayer:RefeshClickTimes()
    

    local times=GBIns.click_time;
    self.tex_clickTime.text="<color=#FC525A>"..times.."</color>".."/"..GameConfig.click_hero_rew;

end

--刷新房间
function ParlorControllerLayer:RefeshRoomHeros(data)
    

    --刷新选择列表
    self.Manager:RefeshItems(data);

    --刷新Q版小人
    self:RefeshHeros(data);


end



--设置easytouch
function ParlorControllerLayer:SetEasyTouch()
    EasyTouch.SetEnabled(true)


    self.easy_touchstart = Util.EasyTouchTouchStartCallback(handler(self, self.OnFingerDown))
    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart + self.easy_touchstart
end

--点击
function ParlorControllerLayer:OnFingerDown(gesture)

    if gesture ~= nil then
        if gesture.pickedObject ~= nil then
            local go_name = gesture.pickedObject.name

            local pr=self.heros[go_name];
            if pr~= nil then
                pr:OnClick();
            end
            
        end
    end
end

function ParlorControllerLayer:onUpdate( )
    

    if self.CanDrag then

        if UnityEngine.Input.GetMouseButtonDown(0) then
            --记录鼠标按下的位置
            self.movepos = self.center_node.localPosition*100 - UnityEngine.Input.mousePosition
        end


        --按下移动
        if UnityEngine.Input.GetMouseButton(0) then


            self:RefeshEmojPos();

            --记录鼠标按下的位置
            local p = UnityEngine.Input.mousePosition + self.movepos

            local screenwidth = UnityEngine.Screen.width
            local screenheight = UnityEngine.Screen.height

            local pct = screenwidth/screenheight
            local org_pct = pct;

            local num = 450

            local width = pct * 720;
            local tmp = (width - 1280)/2.0 * 1.38;
            num = 450 - tmp

            
            
            -- num = 450 - (UnityEngine.Screen.width - 1280)
            if p.x<-1 * num then
                p.x=-1 * num 
            end
            if p.x>num  then
                p.x=num 
            end
            self.center_node.localPosition = Vector3(p.x/100 , 0 , 0)
            
        end
    end
end

function ParlorControllerLayer:onDestroy( )
    
    self.luadelegate:SetOnUpdateDelegate(nil)

end

function ParlorControllerLayer:Show(bool)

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

function ParlorControllerLayer:onBackBtnClick()
    self:Show(false)
    self:Close();
    self.onfinished()
    destroy(self.gameObject)
end
function ParlorControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Close();
    destroy(self.gameObject)
    self.onAllfinish()
end

function ParlorControllerLayer:Close()
    DD.UICam.enabled=true;
    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart - self.easy_touchstart
    EventDispatcher.instance():removeEvent("OnParlorExpChange",self.refresh_handler)  
end

--显示系统规则
function ParlorControllerLayer:onRuleBtnClick()
    --[[
    local RuleBox = RuleBoxLayer:New(self.CVS, 13)
    RuleBox.gameObject.layer = 11
    ]]

    TutoInfoBox:ShowMultiTutoImg2({"center1","center2","center3"}, nil)
end


AsyncUI.install(ParlorControllerLayer, "ControllerLayer.ParlorControllerLayer", 6, true)
return ParlorControllerLayer
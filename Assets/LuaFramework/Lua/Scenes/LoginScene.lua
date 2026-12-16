local AsyncUI = require("Utils.AsyncUI")

local LoginScene = {}

--这句是重定义元表的索引，就是说有了这句，这个才是一个类。
LoginScene.__index = LoginScene
local BattleData = require "Scenes.BattleScene.BattleData"
-- local LoadingViewLayer = require "Common.LoadingViewLayer";
local CommonListener = require("Common.CommonListener")
local LuaResManager = require("Utils.LuaResManager");
local SoundUtil = require("Utils.SoundUtil");
local GBLua = require("Entity.GBLua")
local GameConfig = require("Common.GameConfig")
local SDKManager = require("Utils.SDKManager")
local DontDestroy = import(".DontDestroy")
local ActiveConfig = require "Config.ActiveConfig"
local ServerListLayer = require("ControllerLayer.ServerListLayer")
local JPAccountControllerLayer = import("ControllerLayer.TwoStageBox.JPAccountControllerLayer")
local StaticListener = require("Common.StaticListener")
local NetMgr = require("Utils.NetMgr")
local SoundUtil = import("Utils.SoundUtil")
local UdpLuaDelegate = require("Utils.UdpLuaDelegate")
local EventDispatcher = require("Common.EventDispatcher")
local LawKrBox= require("ControllerLayer.TwoStageBox.LawKrBox")
local MaintenanceBox= require("ControllerLayer.TwoStageBox.MaintenanceBox")
local ActiveCodeBox = import("ControllerLayer.TwoStageBox.ActiveCodeBox")
local BindControllerLayer = import("ControllerLayer.BindAccount.BindControllerLayer")
local Ver = require("Scenes.BattleScene.Ver")

--构造体，构造体的名字是随便起的，习惯性改为New()
function LoginScene:New(onloadcomplete)
    local self = {}
    setmetatable(self, LoginScene)

    self._uiClass = LoginScene
    return AsyncUI.begin(self, "Scenes.LoginScene", AsyncUI.pack(), onloadcomplete)
end

function LoginScene:preload(oncomplete)
    AsyncUI.preload(self, {
        AsyncUI.atlas("atlas"),
        AsyncUI.atlas("heroatlas"),
        AsyncUI.atlas("skillatlas"),
        "UI/Cover/blankborder",
        "UI/Cur/CurController",
        "UI/TwoStage/BulletinBox",
        "UI/TwoStage/FinishBox",
        "UI/TwoStage/FriendPvpPopBox",
        "UI/TwoStage/InfoBox",
        "UI/TwoStage/PopBox",
        "UI/TwoStage/PopRewardBox",
        "UI/TwoStage/PopTalkBox",
        "UI/TwoStage/PvpWaitRoom",
        "UI/TwoStage/RealPvpBox",
        "UI/TwoStage/ShopBox",
        "UI/TwoStage/SkillInfo",
        "UI/TwoStage/TutoInfoBox",
        "UI/TwoStage/TutoInfoBoxNew",
        "UI/click/dianji",
        "UI/loadingview/LoadingView",
        "UI/logo/LogoController"
    }, oncomplete)
end

function LoginScene:afterpreload()
        --初始化self，如果没有这句，那么类所建立的对象改变，其他对象都会改变
      --将self的元表设定为Class

    
    if Util.GetRunningPlatform() == "IOS" then
        JP_ACCOUNTSYSTEM = "GameCenter"

    elseif isJPChannel() then
        --print 'isJPChannelisJPChannelisJPChannel';
        --local moduleName = SDKManager.instance():GetModuleName();
        --print('moduleName:'..moduleName)
        --GetModelName()
    end

    --string.splitCurrency("US$2.99")
    
    --JP_ACCOUNTSYSTEM
    NetMgr.API_QUEUE = {} --网络访问重置
    StaticListener.instance();
    --NetMgr:InitBehaviorDelegate();
    BattleSceneFrom = nil
    FavorFrom = nil
    InfinityFrom = nil
    GBIns = nil
    GBLua._instance = nil
    --[[
    UdpLuaDelegate.instance()
    UdpLuaDelegate.instance():InitSocket("192.168.2.73",1800);
    UdpLuaDelegate.instance():sendMsg("UdpLuaDelegate");
    UdpLuaDelegate.instance():sendMsg("UdpLuaDelegate1");
    UdpLuaDelegate.instance():sendMsg("UdpLuaDelegate2");
    UdpLuaDelegate.instance():sendMsg("UdpLuaDelegate3");
    UdpLuaDelegate.instance():sendMsg("UdpLuaDelegate4");
    UdpLuaDelegate.instance():sendMsg("UdpLuaDelegate5");
    UdpLuaDelegate.instance():sendMsg("UdpLuaDelegate6"); 
    ]]


    local ggc = import("Config/data/GameConfig")
    SoundUtil.instance():playBGM(ggc.login_bgm)
    
    if not UnityEngine.Application.isEditor then
        --GameConfig.BG_API_ADDRESS = LuaFramework.AppConst.WebUrl;
        GameConfig.BG_API_ADDRESS = Util.GetWebUrl().."/index.php/Index/Api";--国内后台管理
        GameConfig.channel=Util.GetChannel();

    end

    
    
    SDKManager.instance();

    self.isNotFinish = true;

    -- LG.GB.ChangeBGM("logo")
    --SoundUtil.instance():playBGM("logo")

    UnityEngine.Application.targetFrameRate = 30;

    local highFR = UnityEngine.PlayerPrefs.GetInt("framerate_60", 0)
    if highFR == 1 then
        UnityEngine.Application.targetFrameRate = 60;
    end

    local cleandata = "CLEAN_DATA_"..UnityEngine.Application.version
    --UnityEngine.PlayerPrefs.SetInt(cleandata, 0)

    -- LoadingViewLayer:createNode();

    LuaResManager:loadRes("logo",'LogoController'  ,AsyncUI.action(function ( _prefab )
        --print("res manager load prefab ");
        --TODO 菊花取消
        -- LoadingViewLayer:removeNode()
        -- print("User.id:"..User.id);
        local _go = newObject(_prefab);
        self.gameObject = _go
        self.transform = _go.transform
        self.transform:SetParent(getRootPos());

        self.transform.localPosition = Vector3.zero
        self.transform.localScale = Vector3.one

        self.transform.localPosition = Vector3(0,0,0)

        self.commonListener=CommonListener:New(self.transform);

        self.animtor = self.gameObject:GetComponent('Animator');

        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

        self.onsdkloginsuccesshandler = EventDispatcher.instance():addEvent("OnSDKLoginSuccess", handler(self,self.onSDKLoginSuccess) )

        self.onsdklogoutsuccesshandler = EventDispatcher.instance():addEvent("OnLogoutSuccess", handler(self, self.onSDKLogoutSuccess))

        self.onsdkIsloginhandler = EventDispatcher.instance():addEvent("OnSDKIsLogin", handler(self,self.onSDKIsLogin) )

        self.onResetPasswordHandler = EventDispatcher.instance():addEvent("ResetPassword", handler(self,self.onResetPass) )

        self.sdk_data = {} --sdk 登录信息
        --self.animtor:SetInteger("state",1)
        --使用全局变量保存unity枚举，临时方案
        local textWrap0 = self.transform:Find("textWrap0"):GetComponent("Text")
        local textWrap1 = self.transform:Find("textWrap1"):GetComponent("Text")
        UnityEngineEnum.horizontalOverflow_0 = textWrap0.horizontalOverflow
        UnityEngineEnum.horizontalOverflow_1 = textWrap1.horizontalOverflow
        UnityEngineEnum.verticalOverflow_0 = textWrap0.verticalOverflow
        UnityEngineEnum.verticalOverflow_1 = textWrap1.verticalOverflow

        --判断是否已经登录
        SDKManager.instance():IsLogin();

    end, true, false));
    --[[
    LuaResManager:loadRes("ServerListPanel",'ServerListPanel'  ,function ( _prefab )
        --print("res manager load prefab ");
        --TODO 菊花取消
        -- LoadingViewLayer:removeNode()
        -- print("User.id:"..User.id);
        local _go = newObject(_prefab);
        --self.gameObject = _go
        --self.transform = _go.transform
        _go.transform:SetParent(getRootPos());

        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

        _go.transform.localPosition = Vector3(0,0,0)



    end);]]


    --ServerListPanel

    LuaResManager:LoadFilesTxt();

    AsyncUI.instance(DontDestroy, "instance", false):resetUICam()
    FinishBox:closeMe()

    self.trJp = self.transform:Find("bg/JPObject")
    self.trJp.gameObject:SetActive(false)  

    self.loginPanel = self.transform:Find("bg/Login").gameObject
    self.loginPanel:SetActive(false)
    self.bgBtn = self.transform:Find("bg"):GetComponent("JButton")

    --日本法律
    self.LawPanel = self.transform:Find("bg/Law").gameObject
    self.LawPanel:SetActive(false)

    --韩国法律
    self.LawPanel_Btn= self.transform:Find("bg/Law_kr_Btn"):GetComponent("JButton")
    self.LawPanel_Btn.gameObject:SetActive(false)
    self.LawPanel_Kr = LawKrBox:New(self.transform:Find("bg/Law_kr")) 
    self.LawPanel_Kr:Show(false)

    
    local go_vivo = self.transform:Find("go_vivo").gameObject
    go_vivo:SetActive(false);

    if isShowCNLaw() then
        go_vivo:SetActive(true);
    end
    local yszc_btn = go_vivo.transform:Find("btn_ys"):GetComponent("JButton")
    yszc_btn:SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        print 'yszc_btn click';
        local VivoLawLayer = require("ControllerLayer.VivoLawLayer")
        local pbname = "VivoLaw"
        if isCnBiliBiliChannel() then
            pbname = "BiliBiliLaw"
        end
        AsyncUI.new(VivoLawLayer, self.transform, pbname)
    end, true, false));
    local btn_yhxd = go_vivo.transform:Find("btn_yhxd"):GetComponent("JButton")
    btn_yhxd:SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        print 'btn_yhxd click';
        local VivoLawLayer = require("ControllerLayer.VivoLawLayer")
        local pbname = "VivoYhxy"
        if isCnBiliBiliChannel() then
            pbname = "BiliBiliYhxy"
        end
        AsyncUI.new(VivoLawLayer, self.transform, pbname)
    end, true, false));
    self.CheckmarkVivo = go_vivo.transform:Find("ToggleVivo/Background/Checkmark")
    self:updateVivoLawState()

    local toggleVivo = go_vivo.transform:Find("ToggleVivo"):GetComponent("JButton")
    toggleVivo:SetOnClickLuaCallback(AsyncUI.action(function ()
        local lawState = UnityEngine.PlayerPrefs.GetInt("VivoLaw", 0)
        if lawState == 0 then
            lawState = 1
        else
            lawState = 0
        end
        UnityEngine.PlayerPrefs.SetInt("VivoLaw", lawState)
        self:updateVivoLawState()
    end, true, false))
    --ToggleVivo

    --维护
    self.MaintenBox=MaintenanceBox:New(self.transform:Find("bg/Maintenance"));

    --拉取公告按钮
    self.BulletinBtn = Util.FindChild(self.transform,"NoticeBtn") -- _go.transform:Find("loginBtn");
    local jb2 = self.BulletinBtn:GetComponent("JButton");
    jb2:SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        self.isNotFinish=true;
        self:pullBulletin();
    end, true, false));
    self.BulletinBtn.gameObject:SetActive(false);

    --切换语言
    local btn_lan = Util.FindChild(self.transform,"btn_lan")
    local jb_btn_lan = btn_lan.gameObject:GetComponent("JButton");
    jb_btn_lan:SetOnClickLuaCallback(handler(self,self.onLanSelectClick))


    --客服中心按钮
    self.HelpBtn = Util.FindChild(self.transform,"HelpBtn") -- _go.transform:Find("loginBtn");
    local jb3 = self.HelpBtn:GetComponent("JButton");
    jb3:SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        --打开客服中心
        if not UnityEngine.Application.isEditor then
            if isBiliBiliChannel() then
                SDKManager:LoadBilibiliCustomerPage();
            elseif isENChannel() then

                
            end
        end
        if isENChannel() then
            --openAIHelpElva
            --SDKManager:openENCustomerPage()
            --SDKManager:openAIHelp()
            --[[self.onSDKLoginSuccessDelegate = function ()
                SDKManager:openAIHelp()
            end]]
            
            --SDKManager.instance():Login()
   
        end
    end, true, false));
    --self.HelpBtn.gameObject:SetActive(false);

    if isENChannel() then
        if getCurrentLan() == "English" then
           self.help_t = self.HelpBtn:Find("Image/t (1)"):GetComponent("Text")
           self.help_t.lineSpacing = 0.8
        end
        self.HelpBtn.gameObject:SetActive(true);
    end
    

    --loginBtn
    local _behaviordelegate = self.gameObject:GetComponent('LuaDelegateBehavior');

    local loginBtn = Util.FindChild(self.transform,"loginBtn_panel") -- _go.transform:Find("loginBtn");
    loginBtn = loginBtn.gameObject;
    local jb = loginBtn:GetComponent("JButton");
    jb:SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        self:onLoginClick()
    end, true, false));


    local regBtn = Util.FindChild(self.transform,"regBtn")
    regBtn = regBtn.gameObject
    local jb_regbtn = regBtn:GetComponent("JButton")
    jb_regbtn:SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        self:onRegClick()
    end, true, false));

    local loginBtnTest = Util.FindChild(self.transform,"loginBtn_Test")
    local jbTest = loginBtnTest:GetComponent("JButton");
    jbTest:SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        FORCE_SCENE = "PVPTestScene"
        self:onLoginClick("PVPTestScene")
    end, true, false));
    self.jbTest = jbTest
    if UnityEngine.Application.isEditor then
        jbTest.gameObject:SetActive(true);
    else
        jbTest.gameObject:SetActive(false);
    end

    self.anim = self.gameObject:GetComponent("Animator")
    --暂时隐藏  self.anim。:SetInteger("state",1);

    local id_input = Util.FindChild(self.transform,"id_input");
    id_input = id_input.gameObject;

    self.id_input = id_input:GetComponent("InputField");

    self.id_input.text = UnityEngine.PlayerPrefs.GetString("account")

    local pwd_input = Util.FindChild(self.transform,"pwd_input");
    local id_pwd = pwd_input.gameObject;
    self.pwd_input = id_pwd:GetComponent("InputField");
    self.pwd_input.text = UnityEngine.PlayerPrefs.GetString("password")

    self.devMod= Util.FindChild(self.transform,"dev").gameObject;
    self.devMod:SetActive(false);
    --[[_behaviordelegate:AddClick(loginBtn,function ( _clickobj )
        -- body
        print("self.onLoginClick self.onLoginClick self.onLoginClick ");
    end);]] 

    Util.FixABSpineShaderBug(self.gameObject);
    if self.onloaded ~= nil then
        self.onloaded(self.gameObject)
    end

    --User:login("2211" ,"efg", onsuccess , onfaild)


    --初始化渠道信息
    self:initChannelInfo();

    local verTex = self.trJp:Find("ver"):GetComponent("Text")
    verTex.text="v"..UnityEngine.Application.version.."."..Ver.version()

    self.trJp:Find("version_txt").gameObject:SetActive(isCnChannel());
    


    return self    --返回自身

end

function LoginScene:onLanSelectClick()
    return AsyncUI.run(function()
    --print 'onLanSelectClick'
    
    local LanSelectControllerLayer = require("ControllerLayer.LanSelectControllerLayer")
    AsyncUI.new(LanSelectControllerLayer, self.transform, AsyncUI.action(function ()
        
    end, true, false))

    end)
end

function LoginScene:onJpSwitchClick( )
    return AsyncUI.run(function()
    
    if isBiliBili() then
        if not UnityEngine.Application.isEditor then

            --if self.isBilibiSDKLogin==1 then
                SDKManager:switchAccount()  --切换账号
            --else
            --    SDKManager.instance():Login()  --登录
            --end
        end
    elseif isCnChannel() then
            
        if not UnityEngine.Application.isEditor then
            SDKManager.instance():Logout() --登出
        end
    elseif isENChannel() then
        --SDKManager.instance():Logout() --登出
        self.onSDKLoginSuccessDelegate = AsyncUI.action(function ()
            SDKManager:openENUserCenter() 
        end, true, false)
        SDKManager.instance():Login()
    elseif isJP() then
        self:BindUser()
    else

        
        AsyncUI.new(JPAccountControllerLayer, getRootPos(), AsyncUI.action(function()
            SwitchToScene("LoginScene")
        end, true, false), AsyncUI.action(function()
            self.pwd_input.text = UnityEngine.PlayerPrefs.GetString("password", "");
        end, true, false))

    end

    end)
end




function LoginScene:onRegClick( )
    --print 'onRegClick';


    

end

function LoginScene:DelayInitChannelInfo( )
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(2) then return end
            self:initChannelInfo()
        end, true, false)
    )
end

function LoginScene:initChannelInfo()
    

    if UnityEngine.Application.isEditor then

    else

    end

    if UnityEngine.Application.isEditor or ACCOUNT_SYS == SysEnum.default  then
        self.loginPanel:SetActive(true)
    else
        if isTapChannel() then
            self.transform:Find("bg/s1").gameObject:SetActive(false)
            self.transform:Find("bg/s2").gameObject:SetActive(false)
            self.transform:Find("bg/t").gameObject:SetActive(false)
        end
    end



    print(GameConfig.BG_API_ADDRESS.."/getGameConfig")
    Util.CreateHttpDelegate(GameConfig.BG_API_ADDRESS.."/getGameConfig",{channel_key=GameConfig.channel},nil,AsyncUI.action(function ( req,resp )
        if resp == nil or resp.StatusCode ~= 200 then
            --print(resp.DataAsText);
            local str="Network Error.";
            PopTalkBox:ShowContentNoCancelTex("", str, AsyncUI.action(function()
                
                self:DelayInitChannelInfo()
                
            end, true, false))

        else
            print(resp.DataAsText);
            local channel_info = json.decode(resp.DataAsText);
            local obj = channel_info.obj;


            local proj_ver = UnityEngine.Application.version
            if obj.check_status == 1 and proj_ver == obj.check_version  then --审核状态
                
                local cnname = NativeCenter.Instance:ReadMeta("IsChannelName");
                if (obj.SubReview ~= nil and obj.SubReview ~= "" and cnname ~= "" ) then -- 如果有子渠道配置
                
                    local SubReview = obj.SubReview;

                    local arr_sub = string.split(SubReview,',')
                    for subi,sub_v in ipairs(arr_sub) do
                        if sub_v == SubReview then
                            self.isCheckingState = 1;
                            IS_REVIEW = true
                        end
                    end
                else 
                    self.isCheckingState = 1;
                    IS_REVIEW = true
                end
                
            else
                self.isCheckingState = 0;
            end



            --[[
            临时审核状态
            if isHWChannel() then
                self.isCheckingState = 1;
            end
            ]]

            
            --维护中
            if obj and obj.is_maintain == 1 and self.isCheckingState == 0 then --审核中不显示维护中状态
                local str = obj.maintain_info
                if isENChannel() then
                    local curLan = getCurrentLan()
                    if curLan == "English" then
                        str = obj.maintain_info_en or str
                    elseif curLan == "Chinese" then
                        str = obj.maintain_info_cn or str
                    elseif curLan == "Thai" then
                        str = obj.maintain_info_tl or str
                    end
                end
                self.MaintenBox:Show(true, str)
                do return end
            end

            --分享URL
            ShareURl=obj.share_url;
            if ShareURl== nil then
                ShareURl="";
            end

            MinVersionNum = obj.MinVersion;

            local gbl = GBLua.Instance()
            if obj.is_tuto == 0 then
                gbl.skip_tutorial = true
            end
             --gbl.skip_tutorial = false
             --gbl.skip_tutorial = true

            ACCOUNT_SYS = obj.account_sys
            
            CFG_LAN = obj.lan

            PRESTATE=obj.pre_state
            CHANNELKEY=obj.channel_key

            if PRESTATE == 1 then
                self.devMod:SetActive(true);
                self.jbTest.gameObject:SetActive(true)
                self.jbTest.gameObject.transform:SetParent(self.devMod.transform.parent);
            end

            local afterLawConfirm = AsyncUI.action(function()
                if isCN() or isJP() or ACCOUNT_SYS == SysEnum.default or ACCOUNT_SYS == SysEnum.en then --默认和日区开放引继功能
                --if true then
                    self.trJp.gameObject:SetActive(true)
                    local btnSwitch = self.trJp:Find("SwitchBtn"):GetComponent("JButton")
                    btnSwitch:SetOnClickLuaCallback(handler(self, self.onJpSwitchClick))
                    local jpAccountTex = self.trJp:Find("jpIdText"):GetComponent("Text")
                    self.jpAccountTex = jpAccountTex
                    local UID = UnityEngine.PlayerPrefs.GetString("UserId", "")
                    local tr_jptex = self.trJp:Find("jpIdText")
                    if isENChannel() then    
                        tr_jptex.gameObject:SetActive(false)
                    end
                    if not string.IsNullOrEmpty(UID) then
                        jpAccountTex.text = "RID: " .. UID
                    else
                        jpAccountTex.text = ""
                    end
                    self.loginPanel:SetActive(false)


                    --btnSwitch.gameObject:SetActive(not IsChinaTest)
                    --账号切换也先关掉
                    btnSwitch.gameObject:SetActive(true)

                else
                    self.loginPanel:SetActive(true)
                end

                if UnityEngine.Application.isEditor or ACCOUNT_SYS == SysEnum.default  then
                    self.loginPanel:SetActive(true)
                else
                    if isTapChannel() then
                        self.loginPanel:SetActive(false)
                        local btnTapLogin = self.transform:Find("TapTap/btn"):GetComponent("JButton");
                        btnTapLogin:SetOnClickLuaCallback(handler(self, self.onLoginClick))
                        self.transform:Find("TapTap").gameObject:SetActive(true)
                    end
                end

 



                self.BulletinBtn.gameObject:SetActive(isBiliBiliChannel());
                --self.HelpBtn.gameObject:SetActive(isBiliBiliChannel());

                self.defaultSid = obj.default_server


                --print('proj_ver:'..proj_ver)


                NetMgr:LockUI();
                self:initServerList(obj.group_key,AsyncUI.action(function(  )
                    NetMgr:UnLockUI();
                    self:pullBulletin();
                end, true, false));

                
            end, true, false)

            local lawState = UnityEngine.PlayerPrefs.GetInt("LawState", 0)
            if lawState == 0 then
                if isJP() then
                    self.LawPanel:SetActive(true)
                    local lawConfirm = self.LawPanel.transform:Find("confirm"):GetComponent("JButton")
                    lawConfirm:SetOnClickLuaCallback(AsyncUI.action(function()
                        self.LawPanel:SetActive(false)
                        UnityEngine.PlayerPrefs.SetInt("LawState", 1)
                        afterLawConfirm()
                    end, true, false))
                elseif isBiliBili() then
                    self.LawPanel_Btn.gameObject:SetActive(false)
                    self.LawPanel_Kr:Show(true)
                    --CHECK POINT 43
                    SDKManager.instance():TrackEvent({event = "gameevent_43"})
                    self.LawPanel_Kr:SetOnFinishClick(AsyncUI.action(function (  )
                        --CHECK POINT 44
                        SDKManager.instance():TrackEvent({event = "gameevent_44"})
                        UnityEngine.PlayerPrefs.SetInt("LawState", 1)
                        afterLawConfirm()
                    end, true, false),AsyncUI.action(function (  )
                        self.LawPanel_Btn.gameObject:SetActive(true)
                        self.LawPanel_Btn:SetOnClickLuaCallback(AsyncUI.action(function()
                            self.LawPanel_Btn.gameObject:SetActive(false)
                            self.LawPanel_Kr:Show(true)
                        end, true, false))
                    end, true, false))
                else
                    afterLawConfirm()
                end
            else
                afterLawConfirm()
            end
        end
	end, true, false),nil);

end

function LoginScene:pullBulletin()
    --拉去渠道公告
    --CHECK POINT 45
    SDKManager.instance():TrackEvent({event = "gameevent_45"})
    self:getBulletinInfo(PRESTATE,CHANNELKEY, AsyncUI.action(function(gonggao)
        --CHECK POINT 46
        SDKManager.instance():TrackEvent({event = "gameevent_46"})
        if #gonggao>0 then
            --公告
            BulletinBox:SetTonggao(gonggao,AsyncUI.action(function()
                self:onBulletEnd();
            end, true, false));
        else
            
            self:onBulletEnd();
        end

    end, true, false),AsyncUI.action(function()
        self:onBulletEnd();
    end, true, false) )
end

function LoginScene:onBulletEnd()
    self.isNotFinish = false;

    self.bgBtn:SetOnClickLuaCallback(AsyncUI.action(function()
        self:onLoginClick()
    end, true, false))
    --自动点击登录
    self:AutoClickLogin();
end


function LoginScene:getBulletinInfo(_pre_state,_channel_key, onsuccess,onfaild)
    -- body
    Util.CreateHttpDelegate(GameConfig.BG_API_ADDRESS  .."/getBulletinInfo",{pre_state = _pre_state,channel_key=_channel_key},nil,AsyncUI.action(function ( req,resp )
        if resp == nil or resp.StatusCode ~= 200 then
            if onfaild ~= nil then
                onfaild();
            end
        else
            local data_txt = resp.DataAsText;
            --print("data_txt:"..data_txt)
            local data = json.decode(data_txt)

            if data.code == 0 then 
                local obj = data.obj

                if onsuccess ~= nil then
                    onsuccess(obj.bulletin_list);
                end
            else
                --发送消息错误消息
                EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                if onfaild ~= nil then
                    onfaild(data.code);
                end
            end
        end
    end, true, false),nil);
end


function LoginScene:initServerList(server_key,onfinish)
    -- body
    
    Util.CreateHttpDelegate(GameConfig.BG_API_ADDRESS  .."/getServerGroup",{group_key=server_key},nil,AsyncUI.action(function ( req,resp )
        if resp == nil or resp.StatusCode ~= 200 then
            self:initChannelInfo()
        else
            print(resp.DataAsText);
            local serverInfo = json.decode(resp.DataAsText);
            local obj = serverInfo.obj;
            GameConfig.server_list = obj;--设置服务器状态
            --self:initServerList(obj.group_key);
            if isJP() or isBiliBili() or isCN() or isENChannel() then
                for i,v in ipairs(GameConfig.server_list) do
                    if self.isCheckingState == 1 then
                        if v.status == 3 then --审核状态用审核服 
                            self:initServerDataWithData(v)
                        end
                    else
                        
                        if v.sid == self.defaultSid then
                            self:initServerDataWithData(v)
                        end
                    end
                end
            end
            onfinish();
        end
	end, true, false),nil);

end

function LoginScene:AutoClickLogin(  )
    if isBiliBili() then
        --还没有登录
     
        --判断是否需要自动点击下登录
        local FirstLogin = UnityEngine.PlayerPrefs.GetInt("FirstLogin", 0)
        if FirstLogin==0 then
            UnityEngine.PlayerPrefs.SetInt("FirstLogin", 1)
            IsNeedAutoClickLogin=true;
        end
        
        if IsNeedAutoClickLogin then
            IsNeedAutoClickLogin=false;
            self:onLoginClick()
        end
            



        --[[
        if self.isBilibiSDKLogin==0 then
            self:onLoginClick()
        end
        ]]

    end
end

function LoginScene:onSDKLoginSuccess(data)
    --print ('data: onSDKLoginSuccess' )
    if data == nil or data.uid == nil then
        return
    end
    SDK_LOGINID = data.uid
    if self.onSDKLoginSuccessDelegate ~= nil then
        local onSDKLoginSuccessDelegate = self.onSDKLoginSuccessDelegate
        self.onSDKLoginSuccessDelegate = nil
        onSDKLoginSuccessDelegate();
        return
    end
    --CHECK POINT 52
    SDKManager.instance():TrackEvent({event = "gameevent_52"})

    self.sdk_data = data
    -- {"cmd":"OnSDKLoginSuccess","uid":1223849506810888192,"userName":"user_6965706814","nickname":"user_6965706814","access_token":"bf382a6266b225a76bc18a1f61f0b1ab","expire_times":1582351435141,"login_type":3,"refresh_token":"bf382a6266b225a76bc18a1f61f0b1ab"}

    if isBiliBiliChannel() then
        
        self.id_input.text = "SDK"..data.uid
        self.pwd_input.text = "SDK"..data.uid
    elseif isCnChannel() then
            
        self.id_input.text = "CNSDK"..data.uid
        self.pwd_input.text = "CNSDK"..data.uid
    elseif isENChannel() then
        
        self.id_input.text = "ENSDK"..data.uid
        self.pwd_input.text = "ENSDK"..data.uid
    end
    --SDK_THIRD_ID = data.uid
    --[[self.id_input.text = "SDK"..data.uid
    self.pwd_input.text = "SDK"..data.uid]]
    UnityEngine.Debug.Log("GameConfig.API_ADDRESS:"..GameConfig.API_ADDRESS); 
    if FORCE_SCENE == nil then
        self:afterLoginClick("MainScene")
    else
        --self:afterLoginClick(FORCE_SCENE)

        
        local json_str = json.decode( '[]');
        local battle_data = json.decode( '{"my_team_pms":[{"lv":80,"star":1,"star2":6,"hp":4496,"atk":2604,"luk":2028,"job":204,"ele":1,"def1":2175,"def2":1437,"name":"unit_name_10010","attr":1,"move":3,"ai_order":401,"db_id":161778500204,"cfg_id":10010,"skinid":1004,"skills":[50060,20070,20032],"crtdmg":0,"manaup":220,"dressid":null,"passive":[20075,40010,70101,50058,70102,70103,60001,60101,60103,60105,60104,60102],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10010,"exc_dressid":20010,"attack_range":3,"hval":null,"obs_hp":null,"x":0,"y":0,"leader":1}],"my_common_skills":[10005],"customer_ai_myteam":null,"NpcLv":72,"NpcStar":1,"NpcDress":1,"NpcDressStar":1,"p2":1,"p1":16344300204,"p1_name":"啊是对的","map":"1","ball":6,"seed":60,"buff":[],"isPVP":false,"cond1":10002,"first":1,"summon":"8070","stageID":"807","weather":"1001","win_cond":10007,"isEnemyAI":true,"attr_rate":"0|0|0|0|0","map_max_x":9,"map_max_y":5,"is_bigmap":false,"tile_config":263,"lineup_allow":413,"miss_ref":null,"value_factor":41,"enemy_team_pms":[{"isNPC":true,"attack_range":2,"luk":2309,"passive":[70133,31010,20026],"lv":72,"avatarid":30002,"attr":1,"def1":2784,"atk":1899,"id":30560,"name":"铁壁","isStand":0,"fix_skills":[],"move":-10,"def2":864,"job":201,"ele":4,"skills":[],"hp":5567,"cfg_id":30560,"x":8,"y":4},{"isNPC":true,"attack_range":4,"luk":2115,"passive":[31010],"lv":72,"avatarid":30006,"attr":1,"def1":2201,"atk":2180,"id":30547,"name":"队长","isStand":0,"fix_skills":[30004],"move":-10,"def2":2158,"job":202,"ele":6,"skills":[],"hp":4273,"cfg_id":30547,"x":4,"y":4},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":8,"y":3},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":7,"y":3},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":5,"y":3},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":4,"y":3},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":3,"y":3},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":2,"y":3},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":1,"y":3},{"isNPC":true,"attack_range":2,"luk":2309,"passive":[31001],"lv":72,"avatarid":30002,"attr":1,"def1":2784,"atk":1899,"id":30546,"name":"铁壁","isStand":0,"fix_skills":[],"move":-10,"def2":864,"job":201,"ele":6,"skills":[],"hp":5567,"cfg_id":30546,"x":0,"y":3},{"isNPC":true,"attack_range":4,"luk":2115,"passive":[31010],"lv":72,"avatarid":30006,"attr":1,"def1":2201,"atk":2180,"id":30547,"name":"队长","isStand":0,"fix_skills":[30004],"move":-10,"def2":2158,"job":202,"ele":6,"skills":[],"hp":4273,"cfg_id":30547,"x":4,"y":2},{"isNPC":true,"attack_range":2,"luk":2309,"passive":[31001],"lv":72,"avatarid":30002,"attr":1,"def1":2784,"atk":1899,"id":30546,"name":"铁壁","isStand":0,"fix_skills":[],"move":-10,"def2":864,"job":201,"ele":6,"skills":[],"hp":5567,"cfg_id":30546,"x":8,"y":1},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":7,"y":1},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":6,"y":1},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":5,"y":1},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":4,"y":1},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":3,"y":1},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":1,"y":1},{"isNPC":true,"attack_range":0,"luk":2115,"passive":[],"lv":72,"avatarid":41001,"attr":1,"def1":2201,"atk":2180,"id":41001,"isBlock":1,"name":"合金障碍","isStand":0,"fix_skills":[],"move":-10,"def2":2158,"job":202,"ele":0,"skills":[],"hp":9494,"cfg_id":41001,"x":0,"y":1}],"is_boss":false,"boss_id":0,"hurt_add":0,"max_round":null,"max_cost ":null,"lose_cond":20001,"pre_warning_cfg":null,"outer_npc":"9|2|42003#-1|0|42004#-1|4|42004","tuto_draw":null,"mirror":null,"enemy_drawcard":null,"enemy_buff":null,"no_action":null,"no_ref":null,"scheck":false,"teamidx":"2","max_boss_hp":0}');

        BattleData.pms = battle_data
        BattleData.cmds = json_str

        SwitchToScene("BattleScene");--跳转到战斗场景
        
    end
    

end

function LoginScene:onSDKLogoutSuccess()
    self.isLogOut = true
    EventDispatcher.instance():removeEvent("OnSDKLoginSuccess", self.onsdkloginsuccesshandler)
    SwitchToScene("LoginScene");
end

function LoginScene:onResetPass()
    self.id_input.text = UnityEngine.PlayerPrefs.GetString("account", "");
    self.pwd_input.text = UnityEngine.PlayerPrefs.GetString("password", "");
end

function LoginScene:onSDKIsLogin(data)

    self.isBilibiSDKLogin=data.islogin;

end



function LoginScene:onLoginClick(nextscene)
    return AsyncUI.run(function()
    print("onLoginClick");

    self.onSDKLoginSuccessDelegate = nil
    
    if isShowCNLaw() then
        local lawState = UnityEngine.PlayerPrefs.GetInt("VivoLaw", 0)
        if lawState == 0 then
            PopBox:ShowPopTex("请先同意隐保护协议和用户协定")
            return
        end
    end

    --[[if true then
        
        ActiveConfig:initCfg();
        return
    end]]

    if nextscene == nil then
        nextscene = "MainScene"
    end
    --print("self.id_input.text:"..self.id_input.text); 
    if GameConfig.server_list == nil or self.isNotFinish == true then
        PopBox:ShowPopTex(GetUITransTex(10773))
        --10705
        return
    else
        if  not UnityEngine.Application.isEditor  then

            local doLogin = AsyncUI.action(function ( )
                
                if isJP() then
                    
                    self:afterLoginClick(nextscene)

                    --self:BindUser()

                elseif isBiliBili() or ACCOUNT_SYS == SysEnum.cn or ACCOUNT_SYS == SysEnum.en then--B站 或者国内

                    SDKManager.instance():Login()
                else
                    local sl = AsyncUI.new(ServerListLayer, AsyncUI.action(function (serverdata)
                        self:initServerDataWithData(serverdata)
                        self:afterLoginClick(nextscene)
                    end, true, false));
                end    
            end, true, false)
            if MinVersionNum ~= nil and MinVersionNum ~= "" then
                local app_ver = UnityEngine.Application.version
                local app_ver_arr = string.split(app_ver,'.')
                local app_ver_num = tonumber(app_ver_arr[1])*10000 + tonumber(app_ver_arr[2])*100 + tonumber(app_ver_arr[3])
                local min_ver_arr = string.split(MinVersionNum,'.')
                local min_ver_num = tonumber(min_ver_arr[1])*10000 + tonumber(min_ver_arr[2])*100 + tonumber(min_ver_arr[3])
                --最低版本号
                if min_ver_num > app_ver_num then
                    PopBox:ShowPopID(20227)
                    return
                end

            end

            if PRESTATE == 1 then
                local sl = AsyncUI.new(ServerListLayer, AsyncUI.action(function (serverdata)
                    self:initServerDataWithData(serverdata)
                    doLogin()
                end, true, false));
            else
                doLogin()
            end

        else

            
            
            local sl = AsyncUI.new(ServerListLayer, AsyncUI.action(function (serverdata)
                self:initServerDataWithData(serverdata)
                self:afterLoginClick(nextscene)
            end, true, false));
        end



    end


    end)
end

function LoginScene:BindUser()
    return AsyncUI.run(function()

    AsyncUI.new(BindControllerLayer, getRootPos(), AsyncUI.action(function (rs)
        local UID = UnityEngine.PlayerPrefs.GetString("UserId", "")
        if not string.IsNullOrEmpty(UID) then
            self.jpAccountTex.text = "UID: " .. UID
        else
            self.jpAccountTex.text = ""
        end

        
        self.id_input.text = UnityEngine.PlayerPrefs.GetString("account","")
        self.pwd_input.text = UnityEngine.PlayerPrefs.GetString("password","")
        
        if rs == 2 then

            self:afterLoginClick("MainScene")  
        end
        
    end, true, false));

    

    end)
end


function LoginScene:updateVivoLawState()
    
    local lawState = UnityEngine.PlayerPrefs.GetInt("VivoLaw", 0)
    self.CheckmarkVivo.gameObject:SetActive( lawState == 1 )

end

function LoginScene:initServerDataWithData(serverdata)
    
    GameConfig.SID = serverdata.sid
    GameConfig.SOCKET_ADDRESS = serverdata.lhost;
    GameConfig.API_ADDRESS = "http://"..serverdata.shost.."/index.php/Api/";

    SELECTED_SERVER_ID = ""..GameConfig.SID
    SELECTED_SERVER_NAME = serverdata.name
end


function LoginScene:afterLoginClick(nextscene)
    -- body

    ActiveConfig:initCfg(AsyncUI.action(function ()

        SoundUtil.instance():stopBGM();

        local _account = self.id_input.text
        local _password = self.pwd_input.text
        
        if isJP() then
            -- _account = UnityEngine.PlayerPrefs.GetString("account")
            -- _password = UnityEngine.PlayerPrefs.GetString("password")
        end

        if _account == "" and _password == "" then
            UnityEngine.PlayerPrefs.SetInt("JPSwitchCodeFlag", 0)
        end

        local afterJPSDKLogin = AsyncUI.action(function ()
                
            GBLua.Instance():login({account = _account, password = _password },AsyncUI.action(function ( )
                --SceneManager.LoadScene("MainScene")
                if self.isLogOut == true then
                    return
                end
                
                UnityEngine.PlayerPrefs.SetString("account", GBLua.Instance().account);
                UnityEngine.PlayerPrefs.SetString("password", GBLua.Instance().password);

                local afterActive = AsyncUI.action(function()
                    if GBLua.Instance():isRunningShowTuto() then
                        self:switchToBattleShow()
                        --SwitchToScene(nextscene);
                    else
                        SwitchToScene(nextscene);
                    end
                end, true, false)

                if (isCnChannel() or isENChannel()) and GBIns.is_activation ~= 0 and GBIns.activation == 0 then
                -- if true then
                    AsyncUI.new(ActiveCodeBox, afterActive)
                else
                    afterActive()
                end
                
                
                
            end, true, false),AsyncUI.action(function (code)
                --[[if msg == nil then
                    msg = "网络错误"
                end
                PopBox:ShowPopTex(msg)]]
                if tonumber(code) == 20009 then
                    -- self.id_input.text = UnityEngine.PlayerPrefs.GetString("account", "")
                    -- self.pwd_input.text = UnityEngine.PlayerPrefs.GetString("password", "")
                    self.id_input.text = ""
                    self.pwd_input.text = ""
                end
            end, true, false),self.sdk_data );
            
        end, true, false)

        
        
        local tar_platform = nil

        if isJPChannel() then
        	
        	local _bindplatform = SDKManager.instance():GetDefaultJPSDKPlatForm()

	        if string.find(_account, _bindplatform) == 1 then
	            tar_platform = _bindplatform
	        elseif SDKManager.instance():isSubMarketEnable() then

	            local _bindplatform = SDKManager.instance():GetModuleName()
	            if string.find(_account, _bindplatform) == 1 then
	                tar_platform = _bindplatform
	            end
	        end
        end


        if tar_platform ~= nil then


            SDKManager.instance():LoginToPlatform(tar_platform , AsyncUI.action(function (sdkcode , sdkdata)
                if sdkcode ~= 0 then
                    PopBox:ShowPopID(20239)
                else
                    self.sdk_data = json.decode(sdkdata)
                    self.id_input.text = tar_platform.."_"..self.sdk_data.unid
                    self.pwd_input.text = tar_platform.."_"..self.sdk_data.unid
                    afterJPSDKLogin()
                end
            end, true, false))
            
        else
            afterJPSDKLogin();
        end


    end, true, false));

    
end


function LoginScene:switchToBattleShow()

    
    BattleData.pms = { 
        show_chapter = 1,--第几场演出
        map=12,
        weather = 1002,
        my_team_pms = {
        },
        enemy_team_pms = {
            {x = 5, y = 1,  skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 5, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 4, y = 0, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 6, y = 1, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 3, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 6, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 3, y = 1, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 5, y = 2, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 7, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30023, attack_range = 1},
            {x = 4, y = 1, hp = 800, skills = {}, passive = {}, attr = 1, avatarid = 30023, attack_range = 1},
            {x = 4, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 5, y = 0, hp = 400, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 6, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 7, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30023, attack_range = 1},
            {x = 8, y = 1 , hp = 2600, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 8, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1}
        }
    }
    SwitchToScene("BattleScene") --跳转到战斗场景

end


function LoginScene:onDestroy( )
    
    --self.onsdkloginsuccesshandler
    EventDispatcher.instance():removeEvent("OnSDKLoginSuccess", self.onsdkloginsuccesshandler)

    EventDispatcher.instance():removeEvent("OnLogoutSuccess", self.onsdklogoutsuccesshandler)
    

    EventDispatcher.instance():removeEvent("OnSDKIsLogin", self.onsdkIsloginhandler)

    EventDispatcher.instance():removeEvent("ResetPassword", self.onResetPasswordHandler)




    self.commonListener:destroy();
end

--测试打印方法--
function LoginScene:test() 
    logWarn("x:>" .. self.x .. " y:>" .. self.y);
end


AsyncUI.install(LoginScene, "Scenes.LoginScene", 1, true)
return LoginScene

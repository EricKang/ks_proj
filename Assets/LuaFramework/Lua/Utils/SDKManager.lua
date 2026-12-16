local SDKManager = {}


SDKManager.__index = SDKManager;
local NetMgr = require("Utils.NetMgr")
local PurchaseConfig = import("Config.PurchaseConfig")
local EventDispatcher = import("Common.EventDispatcher")
local GameConfig = require("Common.GameConfig")
local MsgboxDic = require("Config.MsgboxDic")
local TapDBDelegate = import(".TapDBDelegate")

function SDKManager.instance()
	-- body
	if SDKManager.__instance == nil then
		SDKManager.__instance = SDKManager:New();
	end

	return SDKManager.__instance;
end

--音效文件
function SDKManager:New()
    local self = {}
    setmetatable(self, SDKManager)

    --[[
    if NativeCenter.Instance:IsNotifiAllow() then
        print('NativeCenter.Instance:IsNotifiAllow()');
    else
        print('NativeCenter.Instance:IsNotifiAllow() not');
    end]]
    --明天晚上6天让玩家回来登录
    --self:localNotificationCancel(9999)
    
    if LocalNotification ~= nil then
        LocalNotification.ClearNotifications()
    end

    local now = os.time()
    local now_time = timeToDate( now );
    local tgt_time = os.time({day=now_time.day+1, month=now_time.month, year=now_time.year, hour=18, minute=0, second=0})
    local next_noti=tgt_time-now;
    local msg = MsgboxDic.instance():getItemCfgWithId(50004)
    if Util.GetRunningPlatform() ~= "Android" then
        self:localNotification(9999  , next_noti , msg.title , msg.text )    
    end
    
    --local cn_channel = NativeCenter.Instance:ReadMeta("appsflyer_dev_key");
    --print('cn_channel:'..cn_channel)
    --[[
    if isTapChannel() then
        print('isTapChannel : true')
    else
        print('isTapChannel : false')
    end
    ]]
    EventDispatcher.instance():addEvent("OnProductCallback",handler(self,self.OnProductCallback))

    EventDispatcher.instance():addEvent("OnPaySuccess", handler(self,self.onBilibiliPaySuccess) )
    EventDispatcher.instance():addEvent("OnPayFaild", handler(self,self.onBilibiliPayFaild) )
    if isJPChannel() then
        print('init menjoy global')
        self.mEnjoyGlobal = Enjoy.SDK.EnjoyGlobal.New()

    else
        --print('is not jp channel')
    end
    --Adjust 接口
    if false and isJPChannel() and com ~= nil and com.adjust ~= nil then
        Adjust = com.adjust.sdk.Adjust
        AdjustConfig = com.adjust.sdk.AdjustConfig
        AdjustLogLevel = com.adjust.sdk.AdjustLogLevel
        AdjustAttribution = com.adjust.sdk.AdjustAttribution
        AdjustEnvironment = com.adjust.sdk.AdjustEnvironment
        AdjustEvent = com.adjust.sdk.AdjustEvent
        AdjustEventFailure = com.adjust.sdk.AdjustEventFailure
        AdjustEventSuccess = com.adjust.sdk.AdjustEventSuccess 
        AdjustSessionFailure = com.adjust.sdk.AdjustSessionFailure
        AdjustSessionSuccess = com.adjust.sdk.AdjustSessionSuccess
        AdjustUtils = com.adjust.sdk.AdjustUtils


        local cfg_key = "l6e6jzjbo0zk"

        --if UnityEngine.Application.platform == 

        --local adjustConfig = AdjustConfig.New("2fm9gkqubvpc", AdjustEnvironment.Sandbox);
        local adjustConfig = AdjustConfig.New( cfg_key , AdjustEnvironment.Production);
        adjustConfig:setLogLevel(AdjustLogLevel.Warn);
        adjustConfig:setLogDelegate( LuaFunctionToDeferredDeeplinkCallback(function(msg)
            print(msg);
        end) );
        adjustConfig:setEventSuccessDelegate(LuaFunctionToAdjustEventSuccess(function()
            print('setEventSuccessDelegate')
        end));
        
        
        adjustConfig:setEventFailureDelegate(LuaFunctionToAdjustEventFailure(function()
            print('LuaFunctionToAdjustEventFailure');
        end));
        adjustConfig:setSessionSuccessDelegate(LuaFunctionToAdjustSessionSuccess(function() 
            print('LuaFunctionToAdjustSessionSuccess');
        end));
        adjustConfig:setSessionFailureDelegate(LuaFunctionToAdjustSessionFailure(function()
            print('LuaFunctionToAdjustSessionFailure')
        end));
        adjustConfig:setDeferredDeeplinkDelegate(LuaFunctionToDeferredDeeplinkCallback(function()
            print('LuaFunctionToDeferredDeeplinkCallback');
        end));
        adjustConfig:setAttributionChangedDelegate(LuaFunctionToAttributionChangedDelegate(function()
            print('LuaFunctionToAttributionChangedDelegate');
        end));
        Adjust.start(adjustConfig);

    end

    --[[
    local pcs_list = PurchaseConfig.instance().cfgs;
    local pcs = {}
    local _platform = Util.GetRunningPlatform()
    local tmp = false;
    for k,pv in pairs(pcs_list) do

        if _platform == "Android" and pv.billing_and ~= nil and pv.billing_and ~= "" then
            --SDKManager.instance():pay(stockid , pv.billing_and )
            pcs[pv.billing_and] = "GooglePlay"; -- Google Play

            tmp = true;
        elseif _platform == "IOS" and pv.billing_ios ~= nil and pv.billing_ios ~= "" then
            --SDKManager.instance():pay(stockid , pv.billing_ios )

            pcs[pv.billing_ios] = "AppleAppStore";

            tmp = true;

        end
        if tmp == true then
            break
        end
    end

    if tmp then
        
        if isJPChannel() and _platform == "IOS" then --日服渠道 IOS 用UnityPurchase
            Purchaser.Instance():InitPurchasing(pcs);
            Purchaser.Instance():InitCallback( handler(self, self.onPaySuccess) , handler(self,self.onPayFaild) )     
        end
        
    end
    ]]
    
    --OnPayFaild

    return self
end


function SDKManager:initPurchaseList()
    if self.isPcsInited == true then
        return
    end
    self.isPcsInited = true



    local pcs_list = PurchaseConfig.instance().cfgs;
    local pcs = {}
    local _platform = Util.GetRunningPlatform()
    local tmp = false;
    for k,pv in pairs(pcs_list) do

        if _platform == "Android" and pv.billing_and ~= nil and pv.billing_and ~= "" then
            --SDKManager.instance():pay(stockid , pv.billing_and )
            pcs[pv.billing_and] = "GooglePlay"; -- Google Play

            tmp = true;
        elseif _platform == "IOS" and pv.billing_ios ~= nil and pv.billing_ios ~= "" then
            --SDKManager.instance():pay(stockid , pv.billing_ios )

            pcs[pv.billing_ios] = "AppleAppStore";

            tmp = true;

        end
        if tmp == true then
            --break
        end
    end

    
    if tmp then
        
        if isJPChannel() and _platform == "IOS" then --日服渠道 IOS 用UnityPurchase
            Purchaser.Instance():InitPurchasing(pcs);
            Purchaser.Instance():InitCallback( handler(self, self.onPaySuccess) , handler(self,self.onPayFaild) )     
        end
        
    end
    
end


function SDKManager:Login()
    --CHECK POINT 51
    self:TrackEvent({event = "gameevent_51"})
    if Util.GetRunningPlatform() == "Android" then
        NativeCenter.Instance:Login()
    else
        NativeCenter.Instance:CallIosNative("{\"cmd\":\"Login\"}")
    end
end



function SDKManager:GetDefaultJPSDKPlatForm()
    local _platform = Util.GetRunningPlatform()
    if _platform == "IOS" then
        return "GameCenter"
    else
        return "GooglePlay"
    end
end


--绑定账号 平台
function SDKManager:LoginToPlatform( _platform , oncallback)
    
    --UnityEngine.PlayerPrefs.GetString("account", "")
    --UnityEngine.PlayerPrefs.GetString("password", "") 
    if UnityEngine.Application.isEditor then

        coroutine.start(function()
            coroutine.step(0.1)
            --UnityEngine.Debug.Log('WWWW');
            --self.aiguild_cor = nil;
            oncallback(0,'{"accessToken":"2747f800-5862-4da0-8c2e-6da21d25d7c0","picture":"https://lh5.googleusercontent.com/-jBfCTg6Rssk/AAAAAAAAAAI/AAAAAAAAAAA/AMZuuckPCscoGacgFr7QTt6GceseFJXGgQ/s96-c/photo.jpg","create_time":1605779437,"login_id":"113685120269415857655","login_type":"google","nick_name":"Eric Kang","unid":"DGEFGUNB6ALYXB394LQCHQ638V"}')
        end);
    else

        if _platform == "GooglePlay" then
            self:LoginToGoogle(oncallback)
        elseif _platform == "MARKET_HUAWEI" or  _platform == "MARKET_AMAZON" then
            self:LoginWithHuaWeiPlatform(oncallback)
        else
            self:LoginGameCenter(oncallback)
        end
        --MARKET_HUAWEI
    end
    --self.mEnjoyGlobal:LoginWithGoogle(LuaFunctionToEnjoyLoginCallback( oncallback ))
end

function SDKManager:GetModuleName()
    if UnityEngine.Application.isEditor then
        return "MARKET_GOOGLEPLAY"
    end
    return self.mEnjoyGlobal:GetModuleName ();
end

function SDKManager:isSubMarketEnable()
    return self:GetModuleName() == "MARKET_HUAWEI" or self:GetModuleName() == "MARKET_AMAZON"
end

function SDKManager:isAccountBind()

    local account = UnityEngine.PlayerPrefs.GetString("password", "");
    local _aname = self:GetDefaultJPSDKPlatForm();
    if string.find(account, _aname) == 1 then
        return true
    end
    if self:isSubMarketEnable() then
        local _subname = self:GetModuleName()
        if string.find(account, _subname) == 1 then
            return true
        end 
    end
    return false
end

--[[]]

function SDKManager:LoginToGoogle(oncallback)

    if UnityEngine.Application.isEditor then

        coroutine.start(function()
            coroutine.step(0.1)
            --UnityEngine.Debug.Log('WWWW');
            --self.aiguild_cor = nil;
            oncallback(0,'{"accessToken":"2747f800-5862-4da0-8c2e-6da21d25d7c0","picture":"https://lh5.googleusercontent.com/-jBfCTg6Rssk/AAAAAAAAAAI/AAAAAAAAAAA/AMZuuckPCscoGacgFr7QTt6GceseFJXGgQ/s96-c/photo.jpg","create_time":1605779437,"login_id":"113685120269415857655","login_type":"google","nick_name":"Eric Kang","unid":"DGEFGUNB6ALYXB394LQCHQ638V3"}')
        end);
    else
        self.mEnjoyGlobal:LoginWithGoogle(LuaFunctionToEnjoyLoginCallback( oncallback ))    
    end

end

function SDKManager:LoginWithHuaWeiPlatform(oncallback)
    
    if UnityEngine.Application.isEditor then

        coroutine.start(function()
            coroutine.step(0.1)
            --UnityEngine.Debug.Log('WWWW');
            --self.aiguild_cor = nil;
            oncallback(0,'{"accessToken":"2747f800-5862-4da0-8c2e-6da21d25d7c0","picture":"https://lh5.googleusercontent.com/-jBfCTg6Rssk/AAAAAAAAAAI/AAAAAAAAAAA/AMZuuckPCscoGacgFr7QTt6GceseFJXGgQ/s96-c/photo.jpg","create_time":1605779437,"login_id":"113685120269415857655","login_type":"google","nick_name":"Eric Kang","unid":"DGEFGUNB6ALYXB394LQCHQ638V2"}')
        end);
    else
        self.mEnjoyGlobal:LoginWithPlatform(LuaFunctionToEnjoyLoginCallback( oncallback ))    
    end
end


function SDKManager:LoginGameCenter(oncallback)

    if UnityEngine.Application.isEditor then

        coroutine.start(function()
            coroutine.step(0.1)
            --UnityEngine.Debug.Log('WWWW');
            --self.aiguild_cor = nil;
            oncallback(0,'{"accessToken":"2747f800-5862-4da0-8c2e-6da21d25d7c0","picture":"https://lh5.googleusercontent.com/-jBfCTg6Rssk/AAAAAAAAAAI/AAAAAAAAAAA/AMZuuckPCscoGacgFr7QTt6GceseFJXGgQ/s96-c/photo.jpg","create_time":1605779437,"login_id":"113685120269415857655","login_type":"google","nick_name":"Eric Kang","unid":"DGEFGUNB6ALYXB394LQCHQ638V3"}')
        end);
    else
        --self.mEnjoyGlobal:LoginWithGoogle(LuaFunctionToEnjoyLoginCallback( oncallback ))    
        --[[GameCenterManager.GetInstance():Start(function ()
            oncallback(0,'{"unid":"DGEFGUNB6ALYXB394LQCHQ638V3CC"}')
        end)]]
        GameCenterManager.GetInstance():Start(function (_id)
            oncallback(0,'{"unid":"'.._id..'"}')
        end)
    end

end


--账号绑定信息
function SDKManager:getAccountBindState(_account,callback)
    local GameConfig = require("Common.GameConfig")
    --GameConfig.API_ADDRESS
    NetMgr:LockUI()
    Util.CreateHttpDelegate(GameConfig.API_ADDRESS.."/Login/getAccountState",{account=_account},nil,function ( req,resp )
        NetMgr:UnLockUI()
        if resp == nil   then 

        else
            print(resp.DataAsText);

            local account_info = json.decode(resp.DataAsText);
            callback(account_info)
        end
    end);
end

--绑定到平台
function SDKManager:bindToPlatform(_account,_isCover,platformdata,callback)
    
    local GameConfig = require("Common.GameConfig")
    --GameConfig.API_ADDRESS
    NetMgr:LockUI()
    local org_account = UnityEngine.PlayerPrefs.GetString("account")
    local org_pass = UnityEngine.PlayerPrefs.GetString("password")
    Util.CreateHttpDelegate(GameConfig.API_ADDRESS.."/Login/bindAccount",{new_account=_account,org_account = org_account , org_pass = org_pass , isCover = _isCover, platformdata = json.encode( platformdata )},nil,function ( req,resp )
        NetMgr:UnLockUI()
        if resp == nil   then 

        else
            print(resp.DataAsText);

            local data = json.decode(resp.DataAsText);
            if data.code == 0 then
                
                local account = data.obj.account
                local password = data.obj.password
                UnityEngine.PlayerPrefs.SetString("account",account)
                UnityEngine.PlayerPrefs.SetString("password",password) 
            end
            callback(data)
        end
    end);
    --inheritAccount
end


--继承账号
function SDKManager:inheritAccount(_account,platformdata,callback)
    local GameConfig = require("Common.GameConfig")
    --GameConfig.API_ADDRESS
    NetMgr:LockUI()
    
    Util.CreateHttpDelegate(GameConfig.API_ADDRESS.."/Login/inheritAccount",{ account = _account , platformdata = json.encode( platformdata )},nil,function ( req,resp )
        NetMgr:UnLockUI()
        if resp == nil   then 

        else
            print(resp.DataAsText);

            local data = json.decode(resp.DataAsText);

            local account = data.obj.account
            local password = data.obj.password
            UnityEngine.PlayerPrefs.SetString("account",account)
            UnityEngine.PlayerPrefs.SetString("password",password)
            UnityEngine.PlayerPrefs.SetString("UserId", data.obj.id )
            callback(data)
        end
    end);
end


function SDKManager:IsLogin()
    if Util.GetRunningPlatform() == "Android" then
        --NativeCenter.Instance:IsLogin()
    else
        --NativeCenter.Instance:CallIosNative("{\"cmd\":\"IsLogin\"}")
    end
end


function SDKManager:Logout()
    if Util.GetRunningPlatform() == "Android" then
        NativeCenter.Instance:LogOut()
    else
        NativeCenter.Instance:CallIosNative("{\"cmd\":\"logout\"}")
    end
end


function SDKManager:CreateRole(  role,  role_id)

    
    if isBiliBili() then
        if Util.GetRunningPlatform() == "Android" then
            NativeCenter.Instance:CreateRole(role,role_id)
        else
            NativeCenter.Instance:CallIosNative("{\"cmd\":\"createRole\",\"role\":\""..role.."\",\"role_id\":\""..role_id.."\"}")
        end
    elseif isENChannel() then
        
        local _platform = Util.GetRunningPlatform()
        if _platform == "IOS" then
            NativeCenter.Instance:CallIosNative( json.encode({
                cmd = "trackEventRoleCreate",
                roleId = tostring(role_id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = "1",
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )
        else
            
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventRoleCreate",
                roleId = tostring(role_id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = "1",
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )
        end

    elseif isCnChannel() then
        
        --self:NotyfyZone("" , "" , id ,name);
        --[[
        NativeCenter.Instance:CallIosNative("{\"cmd\":\"NotyfyZone\",\"server_id\":\"1\",\"server_name\":\"1\",\"guildname\":\"guildname\",\"rolebalance\":\"1\",\"role_id\":\""..id.."\",\"level\":\"1\",\"roleName\":\""..name.."\",\"roleName\":\""..name.."\"}")
        ]]
        
        local _platform = Util.GetRunningPlatform()
        local loginpms = {
            cmd = "NotyfyZone",
            server_id = SELECTED_SERVER_ID,
            server_name = SELECTED_SERVER_NAME,
            guildname = "",
            rolebalance = ""..GBIns:getGem(),
            role_id = ""..role_id.."",
            level = ""..GBIns.lv,
            roleName = ""..role_id.."",
            guildid = "1",
            submit_type = "2",
            server_time = ""..GBIns:GetServerTime(),
            vip = "0"
        }
        if _platform == "IOS" then
                
            
            NativeCenter.Instance:CallIosNative( json.encode(loginpms) )
        elseif _platform == "Android" then
            NativeCenter.Instance:CallAndroidNative( json.encode(loginpms) )
        end
    end
    

end

function SDKManager:CheckStoragePermission()

    if isBiliBili() then
        if Util.GetRunningPlatform() == "Android" then
            return NativeCenter.Instance:CheckStoragePermission()
        else
            return true;
        end
    end

end

function SDKManager:RequestStoragePermission()

    if isBiliBili() then
        if Util.GetRunningPlatform() == "Android" then
            return NativeCenter.Instance:RequestStoragePermission()
        else
            
        end
    end

end



function SDKManager:localNotification(id , delay , title , content )
        if LocalNotification ~= nil then
            local tm = timestamp2Common(delay);
            --LocalNotification.
            LocalNotification.SendNotificationSimple( id , System.TimeSpan.New( tm.hour ,tm.minute,tm.second) ,title,content,Util.GetColor32(255,255,255,255) , "app_icon" );
            --LocalNotification.SendRepeatingNotificationSimple()
        end
end

function SDKManager:localNotificationRepeat(id , delay , delay2 , title , msg )
        if LocalNotification ~= nil then
            local tm1 = timestamp2Common(delay);
            local tm2 = timestamp2Common(delay2);
            LocalNotification.SendRepeatingNotificationSimple(id , System.TimeSpan.New( tm1.hour ,tm1.minute,tm1.second)  , System.TimeSpan.New( tm2.hour ,tm2.minute,tm2.second),  title,  msg, Util.GetColor32(255,255,255,255))
            --localNotification(id , delay , title , content )
        end
end

function SDKManager:localNotificationCancel(id)
        LocalNotification.CancelNotification(id);
end

-- _enable: 0 表示 不开启， 1 表示开启
function SDKManager:setLocalNotificationEnable(_enable)
        UnityEngine.PlayerPrefs.SetInt("LocalNotiEnable", _enable)
        self:initNormalNotification()
end
-- _enable: 0 表示 不开启， 1 表示开启
function SDKManager:setNightLocalNotificationEnable(_enable)
        UnityEngine.PlayerPrefs.SetInt("NightLocalNotiEnable", _enable)
        self:setPhysicNotification()
end

function SDKManager:setPhysicNotification(_GBIns)
    if UnityEngine.PlayerPrefs.GetInt("LocalNotiEnable",1) == 0 then
        self:localNotificationCancel(1000)
        return;
    end
    if _GBIns ~= nil then
        
        local next_noti = _GBIns:getAllPhysicLeftTime()
        if next_noti > 0 then
            if UnityEngine.PlayerPrefs.GetInt("NightLocalNotiEnable",1) == 1 then
                local msg = MsgboxDic.instance():getItemCfgWithId(50003)
                self:localNotification(1000  , next_noti , msg.title , msg.text )
            else
                local now = _GBIns:GetServerTime()
                local noti_time = now + next_noti;
                local noti_time_format = timeToDate( noti_time )
                if noti_time_format.hour >= 21 or noti_time_format.hour <= 8 then
                    local next_notitime = os.time({day=noti_time_format.day, month=noti_time_format.month, year=noti_time_format.year, hour=9, minute=0, second=0})
                    next_noti = (next_notitime + 86400) - now;
                    local msg = MsgboxDic.instance():getItemCfgWithId(50003)
                    self:localNotification(1000  , next_noti , msg.title , msg.text )
                end
            end
        else
            self:localNotificationCancel(1000)
        end 
    end
end

--日常消息推送
function SDKManager:initNormalNotification()
    --苏苏酱应援
    if UnityEngine.PlayerPrefs.GetInt("LocalNotiEnable",1) == 1 then
        if false then
            self:localNotificationCancel(101)
            self:localNotificationCancel(102)
            self:localNotificationCancel(103)
            self:localNotificationCancel(201)
            self:localNotificationCancel(202)
            self:localNotificationCancel(203)
        else
            --50001 50002 50003
            local ActiveConfig = require("Config.ActiveConfig")
            local now = GBIns:GetServerTime()
            if ActiveConfig.Cfgs.yy ~= nil and ActiveConfig.Cfgs.yy.start < now and ActiveConfig.Cfgs.yy["end"] > now then
                --self:localNotificationRepeat(101,10,86400,"苏苏酱应援提醒","苏苏酱应援内容")
                -- [ 12 , 18, 21 ]
                local noti_time = {11}
                for k,v in pairs(noti_time) do
                    local now_time = timeToDate( now )
                    if now_time.hour < v then
                        --os.time()
                        local tgt_time = os.time({day=now_time.day, month=now_time.month, year=now_time.year, hour=v, minute=0, second=0})
                        local tmp = tgt_time - now;
                        local msg = MsgboxDic.instance():getItemCfgWithId(50001)
                        self:localNotificationRepeat(100 + k,tmp,86400,msg.title,msg.text)
                    else
                        local tgt_time = os.time({day=now_time.day, month=now_time.month, year=now_time.year, hour=v, minute=0, second=0})
                        local tmp = tgt_time - now;
                        tmp = 86400 + tmp;
                        local msg = MsgboxDic.instance():getItemCfgWithId(50001)
                        self:localNotificationRepeat(100 + k,tmp,86400,msg.title,msg.text)
                    end
                end
            else
                self:localNotificationCancel(101)
                self:localNotificationCancel(102)
                self:localNotificationCancel(103)
            end
            --行动力补给
            if ActiveConfig:isActiveOpen(ActiveEnum.XDL) then
                --[6 12 18]
                local noti_time = {11}
                for k,v in pairs(noti_time) do
                    local now_time = timeToDate( now )
                    if now_time.hour < v then
                        --os.time()
                        local tgt_time = os.time({day=now_time.day, month=now_time.month, year=now_time.year, hour=v, minute=0, second=0})
                        local tmp = tgt_time - now;
                        local msg = MsgboxDic.instance():getItemCfgWithId(50002)
                        self:localNotificationRepeat(200 + k,tmp,86400,msg.title,msg.text)
                    else
                        local tgt_time = os.time({day=now_time.day, month=now_time.month, year=now_time.year, hour=v, minute=0, second=0})
                        local tmp = tgt_time - now;
                        tmp = 86400 + tmp;
                        local msg = MsgboxDic.instance():getItemCfgWithId(50002)
                        self:localNotificationRepeat(200 + k,tmp,86400,msg.title,msg.text)
                    end
                end
            else
                self:localNotificationCancel(201)
                self:localNotificationCancel(202)
                self:localNotificationCancel(203)
            end
        end
    else

        self:localNotificationCancel(101)
        self:localNotificationCancel(102)
        self:localNotificationCancel(103)

        self:localNotificationCancel(201)
        self:localNotificationCancel(202)
        self:localNotificationCancel(203)

        self:localNotificationCancel(1000)--体力
    end

end


function SDKManager:TrackEvent(pms)
    if NativeCenter ~= nil then 
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then
            NativeCenter.Instance:TrackEvent(json.encode(pms))
        elseif _platform == "IOS" then
            pms.cmd = "TrackEvent";
            NativeCenter.Instance:CallIosNative(json.encode(pms))
        end 
    end
end

function SDKManager:onRegister()
    if isBiliBili() then
        self:TrackEvent({event = "af_complete_registration"})
    elseif isENChannel() then
        --[[
        NativeCenter.Instance:CallAndroidNative( json.encode({
            cmd = "trackEventAD",
            eventName = "Create_role",
            hash = {}
        }) )
        ]]
--[[
        local _platform = Util.GetRunningPlatform()
        if _platform == "IOS" then
            
        else

            
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventRoleCreate",
                roleId = tostring(GBIns.id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = tostring(GBIns.lv),
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )
        end
        
    ]]
        self:onTotuStart();--新手引导结束
    end
end

function SDKManager:onLogin(id,name)

    --TapDB 统计
    local _id = id;
    if SDK_THIRD_ID ~= nil and tonumber(SDK_THIRD_ID) ~= 0 then
        _id = SDK_THIRD_ID
    end
    print('id:'..id.."   _id".._id)
    TapDBDelegate.instance():setUser("".._id)
    TapDBDelegate.instance():setName(""..name)
    --TapDBDelegate.instance():setUser(""..GBIns.lv)
    TapDBDelegate.instance():setLevel(GBIns.lv)
    TapDBDelegate.instance():setServer(""..SELECTED_SERVER_ID)
    if UnityEngine.Application.isEditor then
        return
    end
    
    if isBiliBili() then
        self:TrackEvent({event = "af_login"})
        local _platform = Util.GetRunningPlatform()
        if _platform == "IOS" then
            self:NotyfyZone("3349" , "ksserver" , id ,name);
        else
            self:NotyfyZone("3348" , "ksserver" , id ,name);
        end
    elseif isCnChannel() then 
        
        local _platform = Util.GetRunningPlatform()
        local loginpms = {
            cmd = "NotyfyZone",
            server_id = SELECTED_SERVER_ID,
            server_name = SELECTED_SERVER_NAME,
            guildname = "",
            rolebalance = ""..GBIns:getGem(),
            role_id = ""..id.."",
            level = ""..GBIns.lv,
            roleName = ""..GBIns.id,
            guildid = "1",
            submit_type = "1",
            server_time = ""..GBIns:GetServerTime(),
            vip = "0"
        }
        if _platform == "IOS" then
                
            
            NativeCenter.Instance:CallIosNative( json.encode(loginpms) )
        elseif _platform == "Android" then
            NativeCenter.Instance:CallAndroidNative( json.encode(loginpms) )
        end
    elseif isENChannel() then
        self:registerPush(GBIns.id)
        local _platform = Util.GetRunningPlatform()
        if _platform == "IOS" then

            NativeCenter.Instance:CallIosNative(json.encode({
                cmd = "trackEventRoleLogin",
                roleId = tostring(GBIns.id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = tostring(GBIns.lv),
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }))
        else
            
            --[[NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventAD",
                eventName = "RoleLogin",
                hash = {}
            }) )
            ]]

            
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventRoleLogin",
                roleId = tostring(GBIns.id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = tostring(GBIns.lv),
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )
        end
    elseif Adjust ~= nil then
        --[[
        local adjustEvent = AdjustEvent.New("zc8fdn")
        Adjust.trackEvent(adjustEvent);
        ]]
    end

end

function SDKManager:onLogout()
    if isENChannel() and not UnityEngine.Application.isEditor then

        

        local _platform = Util.GetRunningPlatform()
        if _platform == "IOS" then
            
            NativeCenter.Instance:CallIosNative( json.encode({
                cmd = "trackEventAD",
                eventName = "RoleLogout",
                hash = {}
            }) )
            NativeCenter.Instance:CallIosNative( json.encode({
                cmd = "trackEventRoleLogout",
                roleId = tostring(GBIns.id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = tostring(GBIns.lv),
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )

        else

                
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventAD",
                eventName = "RoleLogout",
                hash = {}
            }) )

            
                
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventRoleLogout",
                roleId = tostring(GBIns.id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = tostring(GBIns.lv),
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )
        end
    end
end

function SDKManager:registerPush(id)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        NativeCenter.Instance:CallAndroidNative( json.encode({ cmd = "RegisterSDKPush" , roleid = tostring(id) , serverid = tostring(SELECTED_SERVER_ID) }) )
    elseif _platform == "IOS" then
        NativeCenter.Instance:CallIosNative( json.encode({ cmd = "RegisterSDKPush" , roleid = tostring(id) , serverid = tostring(SELECTED_SERVER_ID) }) )
    end
end

function SDKManager:openWanmeiUserCenter()
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        NativeCenter.Instance:CallAndroidNative( json.encode({ cmd = "openUserCenterBySdkView" }) )
    elseif _platform == "IOS" then
        NativeCenter.Instance:CallIosNative( json.encode({ cmd = "openUserCenterBySdkView" }) )
    end
end


function SDKManager:onPay(stockId)
    --[[
    local tokens = {
        s2001 = "eftf0o",
        s2002 = "scz64m",
        s2003 = "aev99r",
        s2004 = "1fspcl",
        s2005 = "r6owik",
        s2006 = "dff61f",
        s2007 = "bu94ti",
        s3003 = "lqgrij",
        s3006 = "bzga5e",
        s6001 = "jrazx8",
        s6002 = "q5u2z9",
        s6003 = "5vayzx",
        s6004 = "eiigkm",
        s6005 = "wild53"
    }
    if Adjust ~= nil and stockId and tokens["s"..stockId] ~= nil then
        local adjustEvent = AdjustEvent.New(tokens["s"..stockId])
        local cStr = "JPY"
        if not isJP() then
            cStr = "CNY"
        end
        local cfg = PurchaseConfig.instance():getItemCfgWithId(stockId)
        if cfg then
            adjustEvent:setRevenue(cfg.cost_pay, cStr);
        end
        Adjust.trackEvent(adjustEvent);
    end
    ]]
end

function SDKManager:onGetHero(trigger)
    --[[
    local token = ""

    if trigger == 5 then
        token = "v1mzjz"
    elseif trigger == 4 then
        token = "62hlu5"
    elseif trigger == 3 then
        token = "bq3fhr"
    elseif trigger == 2 then
        token = "i9y3sh"
    elseif trigger == 1 then
        token = "7mlgg6"
    end
    if Adjust ~= nil and token ~= "" then
        local adjustEvent = AdjustEvent.New(token)
        Adjust.trackEvent(adjustEvent);
    end
    ]]
end

function SDKManager:onLvUp(trigger)

    TapDBDelegate.instance():setLevel(GBIns.lv)

    if isBiliBili() then
        if trigger == 7 then
            self:TrackEvent({event = "af_level_achieved"}) 
        end
        return
    --升级上报
    elseif isCnChannel() then
        
        local _platform = Util.GetRunningPlatform()
        local loginpms = {
            cmd = "NotyfyZone",
            server_id = SELECTED_SERVER_ID,
            server_name = SELECTED_SERVER_NAME,
            guildname = "",
            rolebalance = ""..GBIns:getGem(),
            role_id = ""..GBIns.id.."",
            level = ""..GBIns.lv,
            roleName = GBIns.name,
            guildid = "1",
            submit_type = "3",
            server_time = ""..GBIns:GetServerTime(),
            vip = "0"
        }
        if _platform == "IOS" then
                
            
            NativeCenter.Instance:CallIosNative( json.encode(loginpms) )
        elseif _platform == "Android" then
            NativeCenter.Instance:CallAndroidNative( json.encode(loginpms) )
        end
    elseif isENChannel() then
        local _platform = Util.GetRunningPlatform()
        if _platform == "IOS" then

            NativeCenter.Instance:CallIosNative( json.encode({
                cmd = "trackEventRoleUpdate",
                roleId = tostring(GBIns.id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = tostring(GBIns.lv),
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )
        elseif _platform == "Android" then
                
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventRoleUpdate",
                roleId = tostring(GBIns.id),
                serverId = tostring(SELECTED_SERVER_ID),
                level = tostring(GBIns.lv),
                vip = "0",
                ip = tostring( GetServerIP()),
                port = tostring( GetServerPort()) 
            }) )
        end
        
    end
    --[[
    local token = ""

    if trigger == 5 then
        token = "5tqmzu"
    elseif trigger == 4 then
        token = "h9xzef"
    elseif trigger == 3 then
        token = "krvb9u"
    elseif trigger == 2 then
        token = "f4j360"
    elseif trigger == 1 then
        token = "8nf33z"
    end
    if Adjust ~= nil and token ~= "" then
        local adjustEvent = AdjustEvent.New(token)
        Adjust.trackEvent(adjustEvent);
    end
    ]]
end

function SDKManager:onUseBath()
    --[[
    if Adjust ~= nil then
        local adjustEvent = AdjustEvent.New("pdj81c")
        Adjust.trackEvent(adjustEvent);
    end
    ]]
end

function SDKManager:onPvePass(stageid)
    --[[
    local tokens = {
        s115 = "thzp9q",
        s215 = "y8mv7k",
        s315 = "31jl0y",
        s415 = "9jucx4",
        s5011 = "dtpxuj",
        s5012 = "kbtwb2",
        s5013 = "mbti46",
        s5014 = "kaudbg",
        s5015 = "oieppo"
    }
    if Adjust ~= nil and stageid and tokens["s"..stageid] ~= nil then
        local adjustEvent = AdjustEvent.New(tokens["s"..stageid])
        Adjust.trackEvent(adjustEvent);
    end
    ]]
end

function SDKManager:onGacha(poolType)
    --[[
    local tokens = {
        p2 = "53uijy",
        p4 = "rxammr"
    }
    if Adjust ~= nil and poolType and tokens["p"..poolType] ~= nil then
        local adjustEvent = AdjustEvent.New(tokens["p"..poolType])
        Adjust.trackEvent(adjustEvent);
    end
    ]]
end


function SDKManager:onCGBegin()
    if isENChannel() then
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then


            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "sdkTrackEvent",
                eventName = "gameBeginCG",
                hash = {}
            }) )
        else

        end

    end
end

function SDKManager:onCGSkip()
    if isENChannel() then
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then

            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "sdkTrackEvent",
                eventName = "gameSkipCG",
                hash = {}
            }) )
        else

        end

    end
end

function SDKManager:onCGEnd()
    if isENChannel() then
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then

            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "sdkTrackEvent",
                eventName = "gameEndCG",
                hash = {}
            }) )
            
        else

        end

    end
end

function SDKManager:onTotuStart()

    if isENChannel() then
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then
                
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventAD",
                eventName = "Toturial_begin",
                hash = {}
            }) )

            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "sdkTrackEvent",
                eventName = "Toturial_begin",
                hash = {}
            }) )
            --sdkTrackEvent

            
        else
            
            NativeCenter.Instance:CallIosNative( json.encode({
                cmd = "trackEventAD",
                eventName = "Toturial_begin",
                hash = {}
            }) )

        end
    end
end


function SDKManager:onTotuEnd()
    if isENChannel() then

        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then
            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "trackEventAD",
                eventName = "Toturial_complete",
                hash = {}
            }) )

            

            NativeCenter.Instance:CallAndroidNative( json.encode({
                cmd = "sdkTrackEvent",
                eventName = "Toturial_complete",
                hash = {}
            }) )
        else

            NativeCenter.Instance:CallIosNative( json.encode({
                cmd = "trackEventAD",
                eventName = "Toturial_complete",
                hash = {}
            }) )
        end
        
    end
    --[[
    if isBiliBili() then
        self:TrackEvent({event = "af_tutorial_completion"})
        
    elseif Adjust ~= nil then
        -- local adjustEvent = AdjustEvent.New("mkw88v")
        local adjustEvent = AdjustEvent.New("6d14h7")
        Adjust.trackEvent(adjustEvent);
    end
    ]]
end

function SDKManager:openUrlWebview(_url)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        --if Jing ~= nil then
            --[[
            Jing.ULiteWebView.ULiteWebView.Ins:Show(50,50,100,100)
            Jing.ULiteWebView.ULiteWebView.Ins:LoadUrl(_url)]]
            NativeCenter.Instance:OpenWebviewUrl(_url)
        --end
    else
        NativeCenter.Instance:CallIosNative("{\"cmd\":\"OpenWebviewUrl\",\"url\":\"".._url.."\"}")
    end
end

--评分
function SDKManager:openResponds()
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        --if Jing ~= nil then
            --[[
            Jing.ULiteWebView.ULiteWebView.Ins:Show(50,50,100,100)
            Jing.ULiteWebView.ULiteWebView.Ins:LoadUrl(_url)]]
            
            local androidAddr="https://play.google.com/store/apps/details?id=com.biligamekr.kingsensegp";
            --NativeCenter.Instance:OpenWebviewUrl(androidAddr)--android评分地址

            UnityEngine.Application.OpenURL(androidAddr);
        --end
    else
        local appid="1494653205";
        NativeCenter.Instance:CallIosNative("{\"cmd\":\"Responds\",\"appid\":\""..appid.."\"}")
    end
end


function SDKManager:LoadBilibiliCustomerPage()
    if NativeCenter ~= nil then 
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then
            NativeCenter.Instance:LoadBilibiliCustomerPage()
        else
            NativeCenter.Instance:CallIosNative("{\"cmd\":\"LoadBilibiliCustomerPage\"}")
        end 
    end
end

function SDKManager:openENUserCenter()
    --openAIHelpElva
    if NativeCenter ~= nil then 
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then
            --NativeCenter.Instance:LoadBilibiliCustomerPage()
            NativeCenter.Instance:CallAndroidNative( json.encode({cmd = "openUserCenterBySdkView" }) )
        else
            NativeCenter.Instance:CallIosNative( json.encode({cmd = "openUserCenterBySdkView" }) )
            --NativeCenter.Instance:CallIosNative("{\"cmd\":\"LoadBilibiliCustomerPage\"}")
        end 
    end
end

function SDKManager:openCommunity()
    --openCommunity
    --print 'openCommunity';
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        --NativeCenter.Instance:LoadBilibiliCustomerPage()
        NativeCenter.Instance:CallAndroidNative( json.encode({cmd = "openCommunity" }) )
        --
    else
        NativeCenter.Instance:CallIosNative( json.encode({cmd = "openCommunity" }) )
        --NativeCenter.Instance:CallIosNative("{\"cmd\":\"LoadBilibiliCustomerPage\"}")
    end 
end

function SDKManager:openAIHelp()

    --openAIHelpElva
    
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        --NativeCenter.Instance:LoadBilibiliCustomerPage()
        NativeCenter.Instance:CallAndroidNative( json.encode({
            cmd = "openAIHelpElva",
            roleId = ""..SDK_LOGINID,
            roleName = "",
            serverId = tostring(SELECTED_SERVER_ID.."")
        }) )

    else

    end
    
end


function SDKManager:OnProductCallback(data)
    --PRODUCT_CURRENCY = data.currency
    local PurchaseConfig = require("Config.PurchaseConfig")
    PurchaseConfig.instance():onSDKProductCallback(data)
end

--获取列表代码
function SDKManager:getProductCurrency()

    if isENChannel() then
        
        if PRODUCT_CURRENCY == nil then
            
            
            local PurchaseConfig = require("Config.PurchaseConfig")
            local pcs_list = PurchaseConfig.instance().cfgs;
            local _tier_list = {}
            for k,v in pairs(pcs_list) do
                if v.status_switch == nil or v.status_switch ~= 0  then
                    if v.billing_and ~= "" and v.billing_and ~= nil then
                        table.insert(_tier_list,v.billing_and)
                    end
                end
            end
            
            local pcs_str = json.encode({
                cmd = "getProductList",
                tier = "com.superprism.kingsense.gem1",
                tier_list = _tier_list
            })
            print('pcs_str:'..pcs_str)
        
            local _platform = Util.GetRunningPlatform()
            if _platform == "Android" then
                NativeCenter.Instance:CallAndroidNative( pcs_str )
            else

            end


            
            if UnityEngine.Application.isEditor then

                coroutine.start(function()
                    coroutine.step(1)
                    

                    local jdata = json.decode( '{"cmd":"OnProductCallback","currency":"USD","data":{"com.superprism.kingsense.gem1":{"currency":"USD","price":"990000","symbolPrice":"$0.99"},"com.superprism.kingsense.gem2":{"currency":"USD","price":"990000","symbolPrice":"$0.99"},"com.superprism.kingsense.gem3":{"currency":"USD","price":"990000","symbolPrice":"$0.99"}}}');
                    --{ cmd = "OnProductCallback" , currency = "CNY"  } 
                    EventDispatcher.instance():dispatchEvent("OnProductCallback" , jdata )
                    
                end);
            end
            
        end

    end

end


function SDKManager:showServeyUrl(_url)

    if UnityEngine.Application.isEditor then

        coroutine.start(function()
            coroutine.step(1)
            --UnityEngine.Debug.Log('WWWW');
            --self.aiguild_cor = nil;
            --oncallback(0,'{"accessToken":"2747f800-5862-4da0-8c2e-6da21d25d7c0","picture":"https://lh5.googleusercontent.com/-jBfCTg6Rssk/AAAAAAAAAAI/AAAAAAAAAAA/AMZuuckPCscoGacgFr7QTt6GceseFJXGgQ/s96-c/photo.jpg","create_time":1605779437,"login_id":"113685120269415857655","login_type":"google","nick_name":"Eric Kang","unid":"DGEFGUNB6ALYXB394LQCHQ638V"}')
            EventDispatcher.instance():dispatchEvent("onSurverFinish")
            
        end);
        return
    end
    
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        NativeCenter.Instance:CallAndroidNative( json.encode({
            cmd = "showServeyUrl",
            appId = "1000108",
            uid =  ""..GBIns.sdk_data.uid,
            token =  ""..GBIns.sdk_data.token,
            serviceId = tostring(SELECTED_SERVER_ID..""),
            serviceName = tostring(SELECTED_SERVER_NAME..""),
            roleId = ""..GBIns.id,
            roleName = ""..GBIns.nickname,
            roleLevel = tostring(GBIns.lv..""),
            roleVip = "0",
            url = _url
        }))
    else
        --NativeCenter.Instance:CallIosNative( json.encode({cmd = "openCommunity" }) )
    end 
end


function SDKManager:joinQQGroup(_qq)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        NativeCenter.Instance:CallAndroidNative( json.encode({cmd = "JoinQQGroup" , key = tostring(_qq)}) )
    else

    end
end

function SDKManager:bindUser()
    if NativeCenter ~= nil then
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then
            NativeCenter.Instance:BindUser()
        else
            NativeCenter.Instance:CallIosNative("{\"cmd\":\"BindUser\"}")
        end
    end
end

function SDKManager:switchAccount()
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        NativeCenter.Instance:SwitchAccount()
    else
        NativeCenter.Instance:CallIosNative("{\"cmd\":\"SwitchAccount\"}")
    end
    
end

function SDKManager:onPaySuccess(e)
    --UnityEngine.Purchasing

    --print (e.purchasedProduct.receipt)
    --[[
        {
            "Store":"AppleAppStore",
            "TransactionID":"1000000567035431",
            "Payload":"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"
        }
    ]]

    
    --local receipt = '{"Store":"AppleAppStore","TransactionID":"1000000567035431","Payload":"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"}';
    
    local receipt = '';
    if e ~= nil then
        receipt = e.purchasedProduct.receipt;
    end

    --print ('receipt:'..receipt);

    local GameConfig = require("Common.GameConfig")
    Util.CreateHttpDelegate(
        GameConfig.BG_API_ADDRESS.."/onGamePurchaseEnd",
        {
            data = (receipt) , 
            uid = GBIns.id
        },nil,function ( req,resp )

        NetMgr:UnLockUI()
        if resp == nil   then 

        else
            print(resp.DataAsText);
            EventDispatcher.instance():dispatchEvent("paySuccessFromDevice")
            
            local billing_data = json.decode(resp.DataAsText);

            if billing_data.code == 0 then

                
                
            end

        end
    end,nil);
end


function SDKManager:onPayFaild( )
    NetMgr:UnLockUI()
end

function SDKManager:NotyfyZone(server_id , server_name , role_id ,role_name)
    if NativeCenter == nil then
        return
    end
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        NativeCenter.Instance:NotyfyZone(server_id , server_name , role_id ,role_name)
    else
        NativeCenter.Instance:CallIosNative("{\"cmd\":\"NotyfyZone\",\"server_id\":\""..server_id.."\",\"server_name\":\""..server_name.."\",\"role_id\":\""..role_id.."\",\"role_name\":\""..role_name.."\"}")
    end
end

function SDKManager:readMeta(_metaname)

end

--支付
function SDKManager:pay(cfgid  , productid ,cfginfo)

    --af_initiated_checkout
    if isBiliBili() then
        self:TrackEvent({event = "af_initiated_checkout"}) --付款按钮
    end

    local _platform = Util.GetRunningPlatform()
    
    local GameConfig = require("Common.GameConfig")

    NetMgr:LockUI()

    local pms = {cfg_id = cfgid , product_id = productid ,  server = GameConfig.API_ADDRESS , uid = GBIns.id  }
    
    local bilibilipms = {}
    local cnpms = {}
    if isBiliBili() then
        bilibilipms = {
            uid = tostring( GBIns.sdk_data.uid ),
            username = GBIns.sdk_data.userName,
            role = GBIns.nickname,
            serverId = "3348",
            total_fee = cfginfo.cost_pay*100,
            game_money = cfginfo.cost_pay, 
            subject = cfginfo.name,
            body = cfginfo.name,
            extension_info = GBIns.id,
            notify_url = GameConfig.BG_API_ADDRESS.."/onBiliBiliPurchaseEnd",
            product_id = productid

        }
        if _platform == "IOS" then
            bilibilipms.serverId = "3349";
        end
        bilibilipms.platform = _platform;
        pms.bilibili = json.encode( bilibilipms );
    elseif isCnChannel() then
        local cnroleid = tostring(GBIns.id.."")
        local cnrolelv = tostring(GBIns.lv.."")
        local cnproduct_id = tostring(productid.."")
        local cntotal_fee = tostring(cfginfo.cost_pay.."")
        local cngameZoneId = tostring(SELECTED_SERVER_ID.."")
        cnpms = {
            roleId = cnroleid,
            notifyUrl = GameConfig.BG_API_ADDRESS.."/onCnPurchaseEnd",
            roleName = ""..GBIns.id,
            cpPrivateInfo = "",
            lv = cnrolelv,
            product_id = cnproduct_id,
            total_fee = cntotal_fee,
            gameZoneId =  cngameZoneId,
            excode =  10,
            rolebalance = tostring( ""..GBIns:getGem() ),
            vip = "0",
            guild = "无" ,
            subject = tostring(cfginfo.name),
            body = tostring(cfginfo.name),
        }
        
    end
    
    Util.CreateHttpDelegate(
        GameConfig.BG_API_ADDRESS.."/initPay",
        pms,nil,function ( req,resp )
        if resp == nil or resp.StatusCode ~= 200 then
            
        else
            print(resp.DataAsText);
            
            
            local billing_data = json.decode(resp.DataAsText);

            if billing_data.code == 0 then

                --self:onPaySuccess();
                if _platform == "IOS" then
                    
                    if isBiliBili() then
                        

                        bilibilipms.out_trade_no = billing_data.obj.order_id
                        bilibilipms.order_sign = billing_data.obj.sign
                        bilibilipms.accessKey = GBIns.sdk_data.access_token
                        bilibilipms.cmd = "DoCash";
                        NativeCenter.Instance:CallIosNative(json.encode(bilibilipms))
                        --NativeCenter.Instance:DoCash(json.encode(bilibilipms))
                    elseif isCnChannel() then
                        cnpms.out_trade_no = billing_data.obj.order_id
                        cnpms.cmd = "DoCash";
                        NativeCenter.Instance:CallIosNative(json.encode(cnpms))
                        
                    elseif isJP() then
                        Purchaser.Instance():BuyProduct(productid);
                        
                    elseif isENChannel() then

                        
                        bilibilipms.gameOrderId = tostring(billing_data.obj.order_id)
                        bilibilipms.product_id = tostring( productid )
                        bilibilipms.gameRoleId = tostring( GBIns.id )
                        bilibilipms.gameServerId = tostring( SELECTED_SERVER_ID )
                        bilibilipms.gameExtraInfo = ""
                        bilibilipms.gamePaySuccessUrl = tostring( GameConfig.BG_API_ADDRESS.."/onENPurchaseEnd" )
                        bilibilipms.cmd = "DoCash";
                        
                        NativeCenter.Instance:CallIosNative(json.encode(bilibilipms))

                        NetMgr:UnLockUI()
                    end

                elseif _platform == "Android" then
                    if isBiliBili() then 

                        bilibilipms.out_trade_no = billing_data.obj.order_id
                        bilibilipms.order_sign = billing_data.obj.sign 
                        NativeCenter.Instance:DoCash(json.encode(bilibilipms))
                    elseif isCnChannel() then
                        cnpms.out_trade_no = tostring( billing_data.obj.order_id )
                        cnpms.cmd = "CashPay";
                        NativeCenter.Instance:CallAndroidNative( json.encode(cnpms) )

                        NetMgr:UnLockUI()

                    elseif isJP() then
                        --安卓日服用 EnjoySDK
                        --Purchaser.Instance():BuyProduct(productid);

                        self.mEnjoyGlobal:ProductPay( productid , tostring(billing_data.obj.order_id) , tostring(GBIns.id) ,LuaFunctionToEnjoyBuyProductCallback( function (code,payrs)
                            print('code'..code..' rs:'..payrs)
                            NetMgr:UnLockUI()
                        end )) 
                    elseif isENChannel() then

                        
                        bilibilipms.gameOrderId = tostring(billing_data.obj.order_id)
                        bilibilipms.product_id = tostring( productid )
                        bilibilipms.gameRoleId = tostring( GBIns.id )
                        bilibilipms.gameServerId = tostring( SELECTED_SERVER_ID )
                        bilibilipms.gameExtraInfo = ""
                        bilibilipms.gamePaySuccessUrl = tostring( GameConfig.BG_API_ADDRESS.."/onENPurchaseEnd" )
                        
                        
                        NativeCenter.Instance:DoCash(json.encode(bilibilipms))

                        NetMgr:UnLockUI()
                        
                    end
                    
                else
                    NetMgr:UnLockUI()
                end
            else
                NetMgr:UnLockUI()
            end

        end
    end,nil);

end
--Bilibili 支付成功
function SDKManager:onBilibiliPaySuccess( )
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" and isCnChannel() then

    else
        NetMgr:UnLockUI() 
    end
end
--Bilibili 支付失败
function SDKManager:onBilibiliPayFaild( )
    
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" and isCnChannel() then
        
    else
        NetMgr:UnLockUI() 
    end
    
end


return SDKManager;

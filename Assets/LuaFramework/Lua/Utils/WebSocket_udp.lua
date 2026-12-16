local WebSocket = {}
WebSocket.__index = WebSocket;
--local json = require "cjson"
local GameConfig = require("Common.GameConfig");
local EventDispatcher = require("Common.EventDispatcher")
local UdpLuaDelegate = require("Utils.UdpLuaDelegate")
--音效文件
function WebSocket.Instance()
	-- body
    if WebSocket._instance == nil then
        WebSocket._instance = WebSocket:New( GameConfig.SOCKET_ADDRESS )
    end
    return WebSocket._instance
end

WebSocket.current_pkg = 0; --当前的包数量 防止丢包
WebSocket.cache_pkgs = {}

WebSocket.current_send_pkg = 0;
WebSocket.cache_send_pkgs = {}
WebSocket.noti_time = 0

function WebSocket:New(url)
    local self = {}
    setmetatable(self, WebSocket)
    self.cache_msg = {};
    self.msg = ""
    --self.socket =  LuaFramework.TcpSocketDelegate.InstanceDelegate(handler(self,self.onOpen),handler(self,self.onClose),handler(self,self.onMessage),handler(self,self.onError)) --BestHTTP.WebSocket.WebSocket.New( Util.StringToURI( url ) )
    self.url = url

    local arr = string.split(self.url , ':')

    UdpLuaDelegate.instance():InitSocket(tostring(arr[1]) , tonumber( arr[2] ))

    UdpLuaDelegate.instance():setUDPMsgDelegate(handler(self,self.onMessage));

    --print("ws:"..self.url);
    self._isLogin = false

    self.ping_time = 0 

    self.gameObject = UnityEngine.GameObject.New("WebSocket");
    --self.transform = self.gameObject.transform;
    GameObject.DontDestroyOnLoad(self.gameObject);

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
    
    EventDispatcher.instance():addEvent("UdpMsgGet", handler(self, self.onUdpMsgGet))

    --[[
    if self.socket then
        self.socket.OnOpen = Util.ToWSOpenDelegate(function (ws )
            self:onOpen(ws)
        end)
        self.socket.OnClosed = Util.ToWSCloseDelegate(function ()
            self:onClose();
        end)
        self.socket.OnMessage = Util.ToWSMessageDelegate(handler(self,self.onMessage))
        self.socket.OnError = Util.ToWSErrorDelegate(handler(self,self.onError))
        --self.socket.OnMessage = Util.ToWSMessageDelegate(handler(self,self.onMessage))
        --self.socket:registerScriptHandler(handler(self, self.onOpen_), cc.WEBSOCKET_OPEN)
        --self.socket:registerScriptHandler(handler(self, self.onMessage_), cc.WEBSOCKET_MESSAGE)
        --self.socket:registerScriptHandler(handler(self, self.onClose_), cc.WEBSOCKET_CLOSE)
        --self.socket:registerScriptHandler(handler(self, self.onError_), cc.WEBSOCKET_ERROR)

    end]]
    
    --[[local arr = string.split(self.url,":")
    self.socket:BeginConnect(arr[1],tonumber(arr[2]));]]
    return self;
end


function WebSocket:isReady()
    return self.socket and self.isOpen;
end

function WebSocket:login( id,loginToken )
    -- body
    
    WebSocket._loginid = id
    WebSocket._loginToken = loginToken

    --[[
    if self:isReady() then
        self:doLogin(id,loginToken )
    else

    end]]

    self.last_postlogin = os.time()
    self:doLogin(id,loginToken )

end

function WebSocket:isLogin()
    return self._isLogin;
end

function WebSocket:doLogin(id,loginToken )
    -- body

    local data = {}
    data.cmd = "login"
    data.id = id
    data.loginToken = loginToken
    self:SendMsg( (data))

    --self:send()
end

function WebSocket:SendMsg( msg_json  , force_check )
    msg_json.cuid = WebSocket._loginid
    if force_check ~= nil then
        WebSocket.current_send_pkg = WebSocket.current_send_pkg + 1
        msg_json.force_inc = WebSocket.current_send_pkg
        table.insert( WebSocket.cache_send_pkgs, msg_json )

    else
        UdpLuaDelegate.instance():sendMsg( json.encode(msg_json) ); 
    end
    
end

--发送队列
function WebSocket:SendMsgQueue()
    if #WebSocket.cache_send_pkgs > 0 then
        local first_msg = WebSocket.cache_send_pkgs[1];
        if first_msg.ts == nil then
            first_msg.ts = os.time()
            --if math.random( 0 , 100 ) < 50 then --模拟丢包
                UdpLuaDelegate.instance():sendMsg( json.encode(first_msg) ); 
            --end
            --UdpLuaDelegate.instance():sendMsg( json.encode(first_msg) ); 
        else
            --2秒没有回音， 重新发送
            if os.time() - first_msg.ts > 1 then
                first_msg.ts = os.time()
                --if math.random( 0 , 100 ) < 50 then --模拟丢包
                    UdpLuaDelegate.instance():sendMsg( json.encode(first_msg) ); 
                --end
            end
        end
    end
end

function WebSocket:onUdpMsgGet(data)
    local force_inc = data.id;

    for k,v in pairs(WebSocket.cache_send_pkgs) do
        if v.force_inc == force_inc then
            table.remove( WebSocket.cache_send_pkgs, k )
            break;
        end
    end
    self:SendMsgQueue();
end

function WebSocket:onUpdate()
    if self.last_postlogin ~= nil then
        if os.time() - self.last_postlogin > 10 then --10秒上传一次登录信息
            self.last_postlogin = os.time();
            self:doLogin(WebSocket._loginid,WebSocket._loginToken )
        end
    end
    self:SendMsgQueue();


    if WebSocket.cache_pkgs['msg_'.. WebSocket.current_pkg] ~= nil  then
        local json_data = WebSocket.cache_pkgs['msg_'.. WebSocket.current_pkg];

        --WebSocket.cache_pkgs['msg_'..json_data.inc_id] = json_data;
        
        WebSocket.current_pkg = WebSocket.current_pkg + 1;

        self:doOnMessage(json_data);

    end
    


    if GBIns ~= nil and os.time() - WebSocket.noti_time > 20 then
        WebSocket.noti_time = os.time();
        GBIns:refreshNotification();--刷新数据包
    end
    --refreshNotification

    if WebSocket.cache_pkgs[ 'msg_'..(WebSocket.current_pkg ) ] ~= nil then --如果有缓存好的消息未执行， 就下次执行
        --self:onMessage(WebSocket.cache_pkgs[ 'msg_'..(WebSocket.current_pkg  ) ]);
    end

    if not self:canSend( ) then
        return;
    end
    local pt = os.time();
    if pt - self.ping_time > 10 then
        self.ping_time = pt;
        self.socket:SendMsg(json.encode({cmd="check_pkg",pkg=WebSocket.current_pkg}))--心跳
    end

    if #self.cache_msg > 0 then
        for i,v in ipairs(self.cache_msg) do
            self.socket:SendMsg(json.encode(v))
        end
        self.cache_msg = {};
    end
    --[[]]
end
function WebSocket:canSend( )
    -- body
    if not self:isReady() or self._isLogin == false then
        return false
    end
    return true;
end
function WebSocket:send(data)
    table.insert( self.cache_msg,data );
    self:onUpdate( );
end

function WebSocket:onOpen(ws)
    print("WebSocket:onOpen()");
    self.isOpen = true;

    
    if WebSocket._loginid ~= nil and WebSocket._loginToken ~= nil then
        self:login(WebSocket._loginid,WebSocket._loginToken);
    end
    --[[]]
    
end
function WebSocket:onClose()
    print("WebSocket:onClose() ");
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end
    if self.socket then
        local arr = string.split(self.url,":")
        self.socket:BeginConnect(arr[1],tonumber(arr[2]));
    end
    
    
    --[[
    WebSocket._instance = nil
    WebSocket.Instance()
    ]]
end

function WebSocket:doOnMessage(json_data)
    
    
    local cmd = json_data.cmd
    
    

    if cmd == "loginrs" then
        --todo
        if tonumber(json_data.rs ) == 1 then
            --todo
            self._isLogin = true
            self.ping_time = 3600;--设置下一帧去拿消息
            EventDispatcher.instance():dispatchEvent("loginsuccess" ) --登录成功消息
        else
            
        end

        return
    end

    if cmd ~= nil then
        EventDispatcher.instance():dispatchEvent(cmd , json_data )
    end

end
function WebSocket:onMessage( message)
    --print("WebSocket:onMessage() ");
    logWarn("message:"..message);
    local json_data = json.decode(message)

    if json_data.inc_id ~= nil then
        WebSocket.cache_pkgs['msg_'..json_data.inc_id] = json_data; --保存起来， 下一帧执行
        return;
    else
        self:doOnMessage(json_data);
    end


    
end

function WebSocket:onError()
    --print("WebSocket:onError() ");
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end
    self.continue =coroutine.start(
        function()
            -- body
            coroutine.wait(1)

            self:onClose()
        end
    )
    
end

return WebSocket;

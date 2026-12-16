local WebSocket = {}
WebSocket.__index = WebSocket;
--local json = require "cjson"
local GameConfig = require("Common.GameConfig");
local EventDispatcher = require("Common.EventDispatcher")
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
WebSocket.noti_time = 0

function WebSocket:New(url)
    local self = {}
    setmetatable(self, WebSocket)
    self.cache_msg = {};
    self.msg = ""
    self.socket =  LuaFramework.TcpSocketDelegate.InstanceDelegate(handler(self,self.onOpen),handler(self,self.onClose),handler(self,self.onMessage),handler(self,self.onError)) --BestHTTP.WebSocket.WebSocket.New( Util.StringToURI( url ) )
    self.url = url
    print("ws:"..self.url);
    self._isLogin = false

    self.ping_time = 0 
    
    self.recieve_ping = os.time()

    self.gameObject = UnityEngine.GameObject.New("WebSocket");
    --self.transform = self.gameObject.transform;
    GameObject.DontDestroyOnLoad(self.gameObject);

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
    
    EventDispatcher.instance():addEvent("OnRecieveServerPing", handler(self,self.OnRecieveServerPing) )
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
    
    local arr = string.split(self.url,":")
    self.socket:BeginConnect(arr[1],tonumber(arr[2]));
    return self;
end

function WebSocket:OnRecieveServerPing()
    self.recieve_ping = os.time()
end

function WebSocket:isReady()
    return self.socket and self.isOpen;
end

function WebSocket:login( id,loginToken )
    -- body
    
    WebSocket._loginid = id
    WebSocket._loginToken = loginToken

    if self:isReady() then
        self:doLogin(id,loginToken )
    else
		
    end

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
    self.socket:SendMsg(json.encode(data))
    --self:send()
end

function WebSocket:onUpdate()

    if os.time() - self.recieve_ping >= 30 then
        self.recieve_ping = os.time() + 15
        self:onClose()
    end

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
        --self.socket:SendMsg(json.encode({cmd="check_pkg",pkg=WebSocket.current_pkg}))--心跳
        self.socket:SendMsg(json.encode({cmd="ping"}))--心跳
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

function WebSocket:SendMsg(data , force_to )
    self:send(data)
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
    
    self.isOpen = false;
    self._isLogin = false
    
    if self.socket then
        self.socket:StopTcp();

        self.socket:EmptyDelegate();
        
        destroy(self.socket.gameObject)--销毁
        self.socket = nil;
        
        coroutine.start(
            function()
                -- body
                coroutine.wait(15)
                self:reConnect()
            end
        )

    end
    
end

function WebSocket:reConnect()

        self.socket =  LuaFramework.TcpSocketDelegate.InstanceDelegate(handler(self,self.onOpen),handler(self,self.onClose),handler(self,self.onMessage),handler(self,self.onError))
        local arr = string.split(self.url,":")
        self.socket:BeginConnect(arr[1],tonumber(arr[2]));
end

function WebSocket:forceClose()
	--WebSocket.Instance()
	
    self.isOpen = false;
    self._isLogin = false
	WebSocket._loginid = nil
    WebSocket._loginToken = nil
    WebSocket._instance = nil
	if self.socket then
		
		self.socket:StopTcp();

		self.socket:EmptyDelegate();
		destroy(self.socket.gameObject)--销毁
	end
	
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
        if json_data.inc_id ~= WebSocket.current_pkg then--如果丢包了， 不执行
            --WebSocket.cache_pkgs['msg_'..json_data.inc_id] = message; --保存起来， 下一帧执行



        else
            --WebSocket.current_pkg = WebSocket.current_pkg + 1;--增加ID
        end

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

local UdpLuaDelegate = {
}


UdpLuaDelegate.__index = UdpLuaDelegate;


function UdpLuaDelegate.instance()
	if UdpLuaDelegate.__instance == nil then
        UdpLuaDelegate.__instance = UdpLuaDelegate:New()
    end
    return UdpLuaDelegate.__instance
end


function UdpLuaDelegate:New()
	local self = {}
    setmetatable(self, UdpLuaDelegate)

    if UdpDelegate ~= nil and not UdpDelegate.IsInited() then
        local ud = UdpDelegate.Instance()
        UdpDelegate.InitLuaCallback(function ( )
            
        end,function ( )
            
        end,
        handler(self,self.onUdpMessage),function ()
            
        end)
        
        --ud:InitSocket("127.0.0.1",1314)
    end

	return self
end


function UdpLuaDelegate:InitSocket(server_ip , port)
    if not UdpDelegate.IsInited() then
        UdpDelegate.Instance():InitSocket(server_ip,port)
    end
end

function UdpLuaDelegate:sendMsg(msg)
    UdpDelegate.Instance():SendMsg(msg);
end

function UdpLuaDelegate:onUdpMessage( msg )
    --print('udpmsg:'..msg)
    if self.onUdpMsgDelegate ~= nil then
        self.onUdpMsgDelegate(msg);
    end
end

function UdpLuaDelegate:setUDPMsgDelegate(_func)
    self.onUdpMsgDelegate = _func
end


return UdpLuaDelegate;
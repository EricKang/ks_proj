--EventDispatcher.lua
local EventDispatcher = {
	
	m_listeners = nil
}
EventDispatcher.__index = EventDispatcher
function EventDispatcher:new()
    local self = {};
    
    setmetatable(self , EventDispatcher);

    self.m_listeners = {}

    --[[return function(self)
        if store then return store end
        local o =  {}
        setmetatable(o, self)
        self.__index = self
        store = o
        self.m_listeners = {}
        return o
    end]]
    return self;
end

G_EventDispatcher = nil
function EventDispatcher.instance()
	if EventDispatcher._ins == nil then
        EventDispatcher._ins = EventDispatcher:new()
        G_EventDispatcher = EventDispatcher._ins
	end
	return EventDispatcher._ins;
end

function EventDispatcher:addEvent(name,listener)
    -- 先看看事件是否存在
    local index = 1
    if self.m_listeners[name] == nil then
        self.m_listeners[name] = {}
    else
        local existIndex = self:getEventIndex(name,listener)
        if existIndex ~= -1 then
            return
        end
        index = #self.m_listeners[name] + 1
    end
    --cclog("EventDispatcher:addEvent %s,index = %d",name,index)
    self.m_listeners[name][index] = listener
    return { ename=name,el = listener };
end

function EventDispatcher:removeEvent(name,listener)
    if self.m_listeners[name] == nil then
        return
    end
    
    if type(listener) == "table" then
        listener = listener.el
    end

    local existIndex = self:getEventIndex(name,listener)
    if existIndex == -1 then return end
    table.remove(self.m_listeners[name],existIndex)
end

function EventDispatcher:dispatchEvent(name,...)
    if self.m_listeners[name] == nil then
        return
    end
    for k,v in pairs(self.m_listeners[name]) do
        --v(...)
        --[[if xpcall(a) then

        else
            logError("监听未移除:"..name.." ")
        end]]

        local pms = ...
        xpcall( function ()
            -- body
            v(pms)
            
        end, function (msg)
            -- body
            __G__TRACKBACK__(msg)
            logError("监听未移除:"..name.." ")
            self:removeEvent(name,v)
        end)


    end    
end

function EventDispatcher:getEventIndex(name,listener)
    if self.m_listeners[name] == nil then
        return -1
    end
    for i=1,#self.m_listeners[name] do
        if self.m_listeners[name][i] == listener then
            return i
        end
    end
    return -1
end

return EventDispatcher
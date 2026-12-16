--[[
    luaide  模板位置位于 Template/FunTemplate/NewFileTemplate.lua 其中 Template 为配置路径 与luaide.luaTemplatesDir
    luaide.luaTemplatesDir 配置 https://www.showdoc.cc/web/#/luaide?page_id=713062580213505
    author:{author}
    time:2019-01-23 20:13:37
]]
local LuaQueue = {}
LuaQueue.__index = LuaQueue

function LuaQueue:New()
    local self = {}
    setmetatable(self, LuaQueue)
    self.tab = {}
    self.tail = 0
    self.head = -1
    return self
end

function LuaQueue:Enqueue(val)
    if self.tail == 0 then
        self.head = 1
    end
    table.insert(self.tab, val)
    self.tail = self.tail + 1
end

function LuaQueue:Dequeue()
    if self.head > self.tail then
        return nil
    else
        local val = self.tab[1]
        table.remove(self.tab,1) --当table的最后一个位置设置为nil表中就不会存在这个key
        self.head = self.head + 1
        return val
    end
    
end

function LuaQueue:Peek()
    if self.head > self.tail then
        return nil
    else
        return self.tab[1]
    end
end

function LuaQueue:Count()
    if self.head == -1 then --head 是0,代表内部没有
        return 0
    end
    return self.tail - self.head + 1
end

function LuaQueue:Clear()
    for i = self.tail, 1, -1 do
        table.remove(self.tab)
    end
end

return LuaQueue

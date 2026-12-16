local Pool = {}

local LuaQueue = import(".LuaQueue")
local List = import(".List")

Pool.__index = Pool
--[[
    @desc: 通用对象池，ObjectPool只能传入gameObject,这个池子可以传入任意类型对象
    必须实现的几个方法：Clone,onuse,unuse
    author:{author}
    time:2019-02-27 17:51:01
    --@obj:
	--@capcity: 
    @return:
]]
function Pool:New(obj, capcity, prewarm) 
    local self = {};    
    setmetatable(self, Pool);

    self.obj = obj
    self.queue = LuaQueue.New()
    self.usedItems = List.New()
    self.capcity = capcity

    if obj.unuse ~= nil then
        obj:unuse()
    end

    self.queue:Enqueue(self.obj)

    if capcity == nil then
        self.capcity = 20
    end

    if prewarm ~= nil then
        self:Prewarm(prewarm)
    end

    return self;
end

-- count 需要生成的个数，最大不能超过池大小，若为空则表示直接将池填充满
function Pool:Prewarm(count)
    if count == nil then
        if self.capcity == nil then
            error("[ObjectPool]invalid state")
        else
            count = self.capcity
        end
    elseif count > self.capcity then
        count = self.capcity
    end

    for i = 1, count do
        local obj = self:getNewObject()
        if obj.unuse ~= nil then
            obj.unuse(obj)
        end
        self.queue:Enqueue(obj)
    end
end

function Pool:getNewObject()
    local obj = nil
    if self.obj.Clone ~= nil then
        obj = self.obj:Clone()
    else
        error("[POOL]Please implement obj.Clone function")
    end
    return obj
end

function Pool:Put(obj)
    if self.usedItems:Contains(obj) then
        self.usedItems:Remove(obj)
        if obj.unuse ~= nil then
            obj.unuse(obj)
        end
        self.queue:Enqueue(obj)
    else
        error("[POOL]invalid state")
    end
end

-- 从对象池中获取一个对象，若池为空的，则从Prefab创建一个新的
-- 当对象到达池上限时，会把最早使用的对象回收并作为新对象返回
function Pool:Get()
    local obj = nil
    if self.queue:Count() == 0 then
        if self.usedItems:Count() == self.capcity then
            obj = self.usedItems[1]
            self.usedItems:RemoveAt(1)
        else
            obj = self:getNewObject()
        end
    else
		obj = self.queue:Dequeue()
		if obj == nil then
			obj = self:getNewObject()
		end
    end
    if obj then
        self.usedItems:Add(obj)
        if obj.onuse ~= nil then
            obj:onuse()
        end
    else
        -- print("don't get the obj")
    end
    return obj
end

-- 将所有被使用的对象全部回收
function Pool:RecycleAll()
    local count = self.usedItems:Count()
    for i = count, 1, -1 do
        local item = self.usedItems[i]
        self:Put(item)
    end
    self.usedItems:Clear()
end

--清空对象池Destroy
function Pool:Clear()
    self:RecycleAll()

    for i = 1, self.queue:Count() do
        -- GameObject.Destroy(self.queue:Dequeue())
        local obj = self.queue:Dequeue()
        if obj.onDestroy ~= nil then
            obj:onDestroy()
        end
        obj = nil
    end

    self.queue:Clear()

    self.obj = nil
end

--清理引用
function Pool:destruct( )
    self.usedItems:Clear()
    self.usedItems = nil
    self.queue:Clear()
    self.queue = nil
    self.obj = nil
end

return Pool
--[[
    luaide  模板位置位于 Template/FunTemplate/NewFileTemplate.lua 其中 Template 为配置路径 与luaide.luaTemplatesDir
    luaide.luaTemplatesDir 配置 https://www.showdoc.cc/web/#/luaide?page_id=713062580213505
    author:{author}
    time:2019-01-23 20:09:43
]]
local ObjectPool = {}
ObjectPool.__index = ObjectPool

local LuaQueue = import(".LuaQueue")
local List = import(".List")

-- capcity: 池子上限 默认20
-- prewarm: 预生成数量
function ObjectPool:New(prefab, capcity, parent, prewarm)
    if prefab == nil then
        error("[ObjectPool]prefab should not be nil")
    end
    local self = {}
    setmetatable(self, ObjectPool)
    self.prefab = prefab
    self.queue = LuaQueue.New()
    self.usedItems = List.New()
    self.capcity = capcity
    if (self.prefab ~= nil) then
        self.prefab.gameObject:SetActive(false)
        self.queue:Enqueue(self.prefab.gameObject)
    end
    
    if capcity == nil then
        self.capcity = 20
    end
    self.parent = parent
    if prewarm ~= nil then
        self:Prewarm(prewarm)
    end

    return self
end

-- 预先生成指定个数的对象
-- count 需要生成的个数，最大不能超过池大小，若为空则表示直接将池填充满
function ObjectPool:Prewarm(count)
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
        obj:SetActive(false)
        self.queue:Enqueue(obj)
    end
end

-- 回收一个对象到对象池
function ObjectPool:Put(obj)
    -- print("Object pool recycle obj");
    if self.usedItems:Contains(obj) then
        self.usedItems:Remove(obj)
        obj:SetActive(false)
        self.queue:Enqueue(obj)
    else
        error("[ObjectPool]invalid state")
    end
end

-- 从对象池中获取一个对象，若池为空的，则从Prefab创建一个新的
-- 当对象到达池上限时，会把最早使用的对象回收并作为新对象返回
function ObjectPool:Get(goname)
    local obj = nil
    if self.queue:Count() == 0 then
        if self.usedItems:Count() == self.capcity then
            obj = self.usedItems[1]
            obj:SetActive(false)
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
        obj:SetActive(true)
        if goname then
            obj.name = goname
        end
    else
        -- print("don't get the obj")
    end
    return obj
end

function ObjectPool: getNewObject()
	local obj = GameObject.Instantiate(self.prefab)
	if self.parent ~= nil then
		obj.transform:SetParent(self.parent, false)
	end
	return obj;
end

-- 将所有被使用的对象全部回收
function ObjectPool:RecycleAll()
    local count = self.usedItems:Count()
    for i = count, 1, -1 do
        local item = self.usedItems[i]
        self:Put(item)
    end
    self.usedItems:Clear()
end

--清空对象池Destroy
function ObjectPool:Clear()
    self:RecycleAll()

    for i = 1, self.queue:Count() do
        GameObject.Destroy(self.queue:Dequeue())
    end

    self.queue:Clear()
    self.prefab = nil
end

function ObjectPool:destruct( )
    self.usedItems:Clear()
    self.usedItems = nil
    self.queue:Clear()
    self.queue = nil
    self.prefab = nil
end

return ObjectPool

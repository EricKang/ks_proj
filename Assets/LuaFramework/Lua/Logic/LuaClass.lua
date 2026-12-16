--Author : Administrator
--Date   : 2014/11/25
--声明，这里声明了类名还有属性，并且给出了属性的初始值。
LuaClass = {x = 0, y = 0}

--这句是重定义元表的索引，就是说有了这句，这个才是一个类。
LuaClass.__index = LuaClass

-- function decorator(wrapfunc, func)
--     return function(...)
--         wrapfunc(func, ...)
--     end
-- end

function handler(obj, method)
    return function(...)
        return method(obj, ...)
    end
end

--构造体，构造体的名字是随便起的，习惯性改为New()
function LuaClass:New(x, y)
    local self = {} --初始化self，如果没有这句，那么类所建立的对象改变，其他对象都会改变
    setmetatable(self, LuaClass) --将self的元表设定为Class
    self.x = x
    self.y = y
    -- self.another_test =
    self.afterWrap = decorator(self.wrapTest, self.test)
    return self --返回自身
end

--测试打印方法--
function LuaClass:test(a)
    print("x:>" .. self.x .. " y:>" .. self.y)
    print("arg is :" .. a)
end

function LuaClass:wraptest(func)
    return function()
        print("this is wrap test")
        func()
    end
end

function LuaClass:wrapTest(func, a)
    print("this is wrap test")
    if a == 123 then
        print("not continue")
        return
    end
    func(a)
end

-- local a = LuaClass:New(0,0);
-- -- a:test();
-- a.afterWrap(132)

--endregion

-- fruits = {{name = "banana"},{name = "orange"},{name = "apple"},{name = "grapes"}}
-- print("before sort")
-- for k,v in ipairs(fruits) do
--         print(k,v.name)
-- end

-- table.sort(fruits, function(a, b)
--     return a.name < b.name
-- end)
-- print("after sort")
-- for k,v in ipairs(fruits) do
--         print(k,v.name)
-- end

-- local content = "[1|1800]"
-- local bool = 0
-- local s = string.find(content, "%d+|%d+")
-- content = string.gsub(content, "{1}", "x 1")
-- print(string.sub(content,string.find(content, "%d+|%d+")))
-- print(string.match(content, "%d+|%d+"))
-- print(tostring(bool))
-- local testFunc = function ()
--     local a = nil
--     print("a:"..a)
-- end

-- xpcall(testFunc, function (msg)
--     -- print(msg)
--     __G__TRACKBACK__(msg)
-- end)

--test lua table
-- local a = {id = 1}
-- local b = {id = 2}
-- local h1 = {a, b}
-- local h2 = {a, b}

-- function test(h)
--     for i,v in ipairs(h) do
--         if v.id == 1 then
--             return v
--         end
--     end
-- end

-- local testT = test(h)
-- testT.id = 3
-- h1[1].id = 3
-- print(a.id)
-- print(h2[1].id)


--@region
-- local str = "[1001|1#60]"
-- for word in string.gmatch(str, "%d+|%d+") do
--     print(word)
-- end
--@regionend

--@region 
local arr = {1, 2, 3, 4, 5 ,6}
print("arr length"..#arr)
print("arr index 3: "..arr[3])
table.remove(arr, 3)
print("arr length"..#arr)
print("arr index 3: "..arr[3])
table.remove(arr, 3)
print("arr length"..#arr)
print("arr index 3: "..arr[3])

--@endregion
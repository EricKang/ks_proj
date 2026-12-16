local ComponentBase = import("Others.ComponentBase");

local {moduleName} = {}

{moduleName}.__index = {moduleName}

function {moduleName}:New(tr) 
    local self = ComponentBase:New(tr, "{moduleName}");
    local super_mt = getmetatable(self);
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable({moduleName}, super_mt);
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt);
    
    setmetatable(self, {moduleName});
    self.transform = tr;
    self.gameObject = tr.gameObject

    return self
end

return {moduleName}
local RetimeItem = {}

--这句是重定义元表的索引，就是说有了这句，这个才是一个类。
RetimeItem.__index = RetimeItem

--构造体，构造体的名字是随便起的，习惯性改为New()
function RetimeItem:New(type,data) 
    local self = {};    --初始化self，如果没有这句，那么类所建立的对象改变，其他对象都会改变
    setmetatable(self, RetimeItem);  --将self的元表设定为Class

    self.Type=type;
    self.Data=data;

    return self;    --返回自身
end

return RetimeItem;
local Border = {}


Border.__index = Border

function Border:New() 
    local self = {};    
    setmetatable(self, Border);

    self.spriteName = ""
    self.rotate = 0
    self.go = nil
    self.color = Color.white

    return self;
end

function Border:Reset(sname, r)
    self.spriteName = sname
    self.rotate = r
end

return Border
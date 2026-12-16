local ComponentBase = {}


ComponentBase.__index = ComponentBase

function ComponentBase:New(tr, name) 
    local self = {};    
    setmetatable(self, ComponentBase);

    self.gameObject = tr.gameObject;
    self.transform = tr;
    self.name = name;
    self.enable = true;

    return self;
end

function ComponentBase:SetEnable(b)
    self.enable = b;
end

function ComponentBase:isEnabel()
    return self.enable;
end

return ComponentBase
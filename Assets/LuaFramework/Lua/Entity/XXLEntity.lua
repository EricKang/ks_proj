local XXLEntity = {}


XXLEntity.__index = XXLEntity

function XXLEntity:New(data) 
    local self = {};    
    setmetatable(self, XXLEntity);

    self:refreshMe(data)
    return self;
end

function XXLEntity:refreshMe(data)
    self.id = data.id
    self.uid = data.uid
    self.xid = data.xid
    self.seed = data.seed
    self.state = data.state
    self.steps = json.decode(data.steps)
    self.stepAdd = data.step_add
    self.addCnt = data.add_scnt
end

return XXLEntity
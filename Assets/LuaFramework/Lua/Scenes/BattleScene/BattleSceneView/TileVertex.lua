local TileVertex = {}

TileVertex.__index = TileVertex

local Border = import(".Border")

function TileVertex:New(x, y, tilemgr, isBigMap) 
    local self = {};    
    setmetatable(self, TileVertex);

    self.x = x
    self.y = y
    self.tileManager = tilemgr

    self.uid = x.."_"..y
    self.border = Border:New()
    self.workBorder = Border:New()
    self.warnningBorder = Border:New()
    self.restraintBorder = Border:New()


    local dir = 1
    if not tilemgr:ImP1() then
        dir = -1
    end
    if isBigMap then
        local __x = ((x * 1.37 - 5.57) - 0.69) * dir
        local __y = (y * 1.37 - 2.44) - 0.69
        self.pos = Vector3(__x, __y, 0.5 - 13)
    else
        self.pos = Vector3((x * 1.08 - 4.86) * dir, y * 1.08 - 0.88, 0.5 - 13 )
    end
    return self;
end

function TileVertex:getWarnningBorder(obj)
    return obj.warnningBorder
end

return TileVertex
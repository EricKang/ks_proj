local EdgeVrticesView = {}
EdgeVrticesView.__index = EdgeVrticesView

local BorderView = import(".BorderView")

function EdgeVrticesView:New(_x, _y, pms)
    -- body
    local self = {}
    setmetatable(self, EdgeVrticesView)

    self.x = _x
    self.y = _y

    self.flag = 0

    self.border = BorderView:New({name = "border_" .. _x .. "_" .. _y})
    self.workborder = BorderView:New({name = "workborder_" .. _x .. "_" .. _y})
    self.workborder2 = BorderView:New({name = "workborder2_" .. _x .. "_" .. _y})
    -- self.constraintBorder = BorderView:New({name = "constraint_" .. _x .. "_" .. _y})

    self.border_1 = self.border
    self.border_2 = self.workborder
    self.border_3 = self.workborder2

    local x = _x
    if pms and not pms.isP1 then
        x = pms.maxX - _x - 1
    end

    if pms and pms.isBigMap == true then
        
        local __x = (_x * 1.37 - 5.57) - 0.69
        local __y = (_y * 1.37 - 2.44) - 0.69

        self.pos = Vector3(  __x,  __y, 0.5 - 13) 
    else
        self.pos = Vector3((x * 1.08 - 4.86), _y * 1.08 - 0.88, 0.5 - 13)
    end
    --self.pos = Vector3((x * 1.08 - 4.86), _y * 1.08 - 0.88, 0.5 - 13)

    return self
end

function EdgeVrticesView:NOP()
end

return EdgeVrticesView

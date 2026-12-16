local RealPVPController = {}
RealPVPController.__index = RealPVPController

function RealPVPController:New(parentTransform, onfinished, onAllfinish, beforeInit)

    local self = {}
    setmetatable(self,RealPVPController)
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    self.beforeInit = beforeInit
end

return RealPVPController
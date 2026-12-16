local FloorPos = {
}

FloorPos.__index = FloorPos



function FloorPos:New(transform,tr_,bpy_,per_,perX_)
    local self = {}
    setmetatable(self, FloorPos)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.basePosY = bpy_;
    self.per =per_;
    self.perX = perX_;
    self.tr=tr_;

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self
end

function FloorPos:onUpdate()
    local pos = self.tr.localPosition +  Vector3(150 * self.perX+ self.tr.position.x*100, self.basePosY, 0);
    --Vector3 pos = tr.localPosition + new Vector3(PveController.Instance.Big_Event.EDPanel.XOffSet* perX,  basePosY,0);
    local pos2 =  Vector3(pos.x, pos.y* self.per, pos.z);
    self.transform.localPosition= pos2;
end


return FloorPos

local DragGirl = {}


DragGirl.__index = DragGirl

function DragGirl:New(go) 
    local self = {};    
    setmetatable(self, DragGirl);
    self.gameObject = go
    self.transform = go.transform

    self.dir = -1
    self.alpha = 0.7

    self.spine = self.transform:GetComponent("SkeletonAnimation")
    self.spine.AnimationName = "laqi"
    self:SetAlpha(0.7)
    self.gameObject:SetActive(false)

    return self;
end

function DragGirl:MakeDrag(dir)
    if self.dir ~= dir then
        self.dir = dir
        
        if dir == 0 then
           self.spine.AnimationName = "laqi" 
        elseif dir == 1 then
            self.spine.AnimationName = "houla"
        elseif dir == 2 then
            self.spine.AnimationName = "qianla"
        end
    end
end

function DragGirl:EndDrag()
    self.gameObject:SetActive(false)
end

function DragGirl:SetAlpha(a)
    if self.spine.skeleton ~= nil and self.alpha ~= a then
        self.alpha = a
        self.spine.skeleton:SetColor(Color(1, 1, 1, self.alpha))
    end
end

function DragGirl:Drag(pos)
    if not self.gameObject.activeSelf then
        self.gameObject:SetActive(true)
    end

    self.transform.position = pos
end

return DragGirl
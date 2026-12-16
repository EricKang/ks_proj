local Loading = {}


Loading.__index = Loading

function Loading:New(go) 
    local self = {};    
    setmetatable(self, Loading);

    self.gameObject = go
    local transform = go.transform

    self.anim = go:GetComponent("Animator")
    self.spine_go = transform:Find("logo").gameObject
    self.spine = self.spine_go:GetComponent("SkeletonAnimation")

    local luaDelegate = go:GetComponent("LuaDelegateBehavior")

    luaDelegate:AddFrameEvent("PlaySpine", handler(self, self.PlaySpine))
    luaDelegate:AddFrameEvent("AfterPlay", handler(self, self.AfterPlay))
    luaDelegate:AddFrameEvent("FinishPlay", handler(self, self.FinishPlay))

    return self;
end
--开始播放
function Loading:ShowLoading(  )


    self.gameObject:SetActive(true)
    self.anim:SetInteger("state", 1)
    self.spine_go:SetActive(true)
end
--播放logo
function Loading:PlaySpine( )
    self.spine_go:SetActive(true)
    local sk = self.spine.skeleton
    sk:SetToSetupPose()
    self.spine:ClearState()
    local te = self.spine.state:SetAnimation(0, "logo", false)
end

function Loading:AfterPlay()
    if self.onAfterPlayDelegate ~= nil then
        self.spine_go:SetActive(false)
        self.onAfterPlayDelegate()
        self.onAfterPlayDelegate = nil
    end
end

function Loading:FinishPlay()
    self.gameObject:SetActive(false)
end


return Loading
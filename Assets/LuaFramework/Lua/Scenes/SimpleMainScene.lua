local SimpleMainScene = {}
local EventDispatcher = import("..Common.EventDispatcher")

SimpleMainScene.__index = SimpleMainScene

function SimpleMainScene:New()
    
    local self = {}
    setmetatable(self, SimpleMainScene)

    local root = UnityEngine.GameObject.New()

    --print("SimpleMainScene");

    local ld = root:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    --ld:SetOnUpdateDelegate(handler(self, self.onUpdate))]]
    -- FriendMatch

    self.match_msg = EventDispatcher.instance():addEvent("friend_match", handler(self, self.onGetFriendMatch))

    return self
end


function SimpleMainScene:onGetFriendMatch( msg )
    --print("onGetFriendMatch")


end

function SimpleMainScene:onDestroy()
    EventDispatcher.instance():removeEvent("friend_match", self.match_msg )
end

return SimpleMainScene
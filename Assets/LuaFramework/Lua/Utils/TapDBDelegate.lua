local TapDBDelegate = {}


TapDBDelegate.__index = TapDBDelegate;

function TapDBDelegate.instance()
	-- body
	if TapDBDelegate.__instance == nil then
		TapDBDelegate.__instance = TapDBDelegate:New();
	end

	return TapDBDelegate.__instance;
end

--音效文件
function TapDBDelegate:New()
    local self = {}
    setmetatable(self, TapDBDelegate)

    
    if ENABLE_TAPDB == true then

        self.gameObject = UnityEngine.GameObject.New("TapDBDelegate");
        self.transform = self.gameObject.transform;

        GameObject.DontDestroyOnLoad(self.gameObject);
        local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        --ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        ld:SetOnResumeDelegate(handler(self, self.onResume))
        ld:SetOnPauseDelegate(handler(self, self.onPause))
        ld:SetOnQuiteDelegate(handler(self, self.onQuite))
        --SetOnQuiteDelegate

        --local GameConfig = require("Common.GameConfig")
        --local Ver = require("Scenes.BattleScene.Ver")
        local _channel = "CN"
        if isCnBiliBiliChannel() then 
            _channel = _channel.."_BiliBili"
        elseif isTapChannel() then
            _channel = _channel.."_TapTap"
        end
        TapDB.onStart("rk83v84j6g2dhko1", _channel , "v"..UnityEngine.Application.version );
    end

    return self
end


function TapDBDelegate:onResume()
    
    if ENABLE_TAPDB == true then
        TapDB.onResume();
    end
end
function TapDBDelegate:onPause()
    
    if ENABLE_TAPDB == true then
        TapDB.onStop();
    end
end
function TapDBDelegate:onQuite()

    if ENABLE_TAPDB == true then
        TapDB.onStop();
    end
end

function TapDBDelegate:setUser(userId)
    if ENABLE_TAPDB == true then
        TapDB.setUser(userId);
    end
end
function TapDBDelegate:setName(name)
    if ENABLE_TAPDB == true then
        TapDB.setName(name);
    end
end
function TapDBDelegate:setLevel(_level)
    if ENABLE_TAPDB == true then
        TapDB.setLevel(_level);
    end
end
function TapDBDelegate:setServer(server)
    if ENABLE_TAPDB == true then
        TapDB.setServer(server);
    end
end
function TapDBDelegate:onChargeRequest(server)
    if ENABLE_TAPDB == true then
        TapDB.onChargeRequest(server);
    end
end

return TapDBDelegate;
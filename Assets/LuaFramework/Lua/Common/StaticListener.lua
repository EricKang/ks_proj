local StaticListener = { 
}

StaticListener.__index = StaticListener
local EventDispatcher = require("Common.EventDispatcher")
local BattleData = require "Scenes.BattleScene.BattleData"


function StaticListener.instance()
	-- body
	if StaticListener.__instance == nil then
		StaticListener.__instance = StaticListener:New();
	end

	return StaticListener.__instance;
end


function StaticListener:New()
    local self = {}
    setmetatable(self, StaticListener)

    EventDispatcher.instance():addEvent(
        "start_pvp",
        function(msg)
            -- body
            self:onstartPvP(msg)
    end)

    return self
end


function StaticListener:onstartPvP(msg)
    print("on start pvp")


    --WebSocket.Instance():

    local _data = msg.data

    --1.排位 2.休闲 3.好友
    local pvp_type = _data.stageID
    BattleSceneFrom = "pvpcontroller" .. "|" .. pvp_type

    BattleData.isPVP = true
    BattleData.roomid = msg.roomid
    BattleData.seed = _data.seed

    BattleData.cache_msg = msg.cache_msg --断线重连部分

    BattleData.pms = _data
    BattleData.pms.flag = msg.isEnemy or false

    LG.GB.LockUINum = LG.GB.LockUINum + 1
    --print("LG.GB.LockUINum:"..LG.GB.LockUINum)
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end
    self.coroutine=coroutine.start(
        function()
            -- body
            coroutine.wait(1)

            LG.GB.LockUINum = LG.GB.LockUINum - 1

            SwitchToScene("BattleScene")
         --跳转到战斗场景
        end
    )
end
 
return StaticListener

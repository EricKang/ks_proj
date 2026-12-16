local AsyncUI = require("Utils.AsyncUI")
local CommonListener = {}

local EventDispatcher = require("Common.EventDispatcher")
CommonListener.__index = CommonListener
local ServerErrorConfig = import("Config.ServerErrorConfig")
local QuestJoDic = require "Config.QuestConfig"
local BattleData = require "Scenes.BattleScene.BattleData"
local ActiveConfig = import("Config.ActiveConfig")
local GBLua = import("Entity.GBLua")
local ItemDic = require "Config.ItemDic"
local PuppetNewRecordBox = import("ControllerLayer.TwoStageBox.PuppetNewRecordBox")

G_CommonListener = nil
function CommonListener:New(parent)
    if CommonListener._instance ~= nil then
        return CommonListener._instance
    end

    local self = {}
    setmetatable(self, CommonListener)

    self.listeners = {}

    table.insert(self.listeners, EventDispatcher.instance():addEvent("ShowErrorBox", handler(self, self.onShowErrorBox)))
    table.insert(self.listeners, EventDispatcher.instance():addEvent("popMessage", handler(self, self.popMessage)))
    -- if not isLoginScene then
        --boss死亡发现者消息
        table.insert(self.listeners, EventDispatcher.instance():addEvent("onBossFindRews", handler(self, self.onBossFindRews)))
        --boss自选邀请
        table.insert(self.listeners, EventDispatcher.instance():addEvent("onBossHelp", handler(self, self.onBossHelp)))
        --好友请求
        table.insert(self.listeners, EventDispatcher.instance():addEvent("onFriend", handler(self, self.onFriend)))
    
        table.insert(self.listeners, EventDispatcher.instance():addEvent("ShowRewards", handler(self, self.onShowRewards)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("onHireUnlock", handler(self, self.onMercenaryUnlock)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("onPaySuccess", handler(self, self.onPaySuccess)))
        --table.insert(self.listeners, EventDispatcher.instance():addEvent("onUserLvChange", handler(self, self.onUserLvMsg)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("onQuestComplete", handler(self, self.AchiGoOn)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("show_finish", handler(self, self.showFinishBox)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("onOffline", handler(self, self.onForceOffline)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("ShowBuyRMBItemBox", handler(self, self.onShowBuyRMBItemBox)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("showItemNotEnough", handler(self, self.showItemNotEnough)))
        table.insert(self.listeners, EventDispatcher.instance():addEvent("ShowPuppetNewRecord", handler(self, self.ShowPuppetNewRecord)))
        table.insert(self.listeners, 
            EventDispatcher.instance():addEvent(
            "start_pvp",
            function(msg)
                -- body
                self:onstartPvP(msg)
            end
        ))
    -- end
    if GBIns ~= nil and GBIns.id ~= nil then
        self.lastPower = GBIns:getPhysic()
        self.timer = Timer.New(handler(self, self.onUpdate), 1, -1, true)
        self.timer:Start()
    end

    local requestEnd = true

    self.timerCo = coroutine.start(function()
        while true do
            if not AsyncUI.wait(60 * UnityEngine.Time.timeScale) then return end
            if GBIns then
                requestEnd = false
                GBIns:addOnlineTime(function()
                    requestEnd = true
                end)
            end
            coroutine.waitWhile(function()
                return requestEnd == false
            end)
        end
    end, parent)


    self.temp = 0

    CommonListener._instance = self
    G_CommonListener = self

    return self
end

function CommonListener:ShowPuppetNewRecord(data)
    return AsyncUI.run(function()
    AsyncUI.new(PuppetNewRecordBox, data)

    end)
end

--刷新
function CommonListener:onUpdate()
    -- print("COMMON LISTENER DIDADIDA")
    if GBIns~=nil and GBIns:getPhysic() ~= self.lastPower then
        self.lastPower = GBIns:getPhysic()
        G_EventDispatcher:dispatchEvent("RefreshPhysical")
    end
    --WebSocket.Instance():onUpdate();
    -- self:test()
end


function CommonListener:onPaySuccess(  )

    --PopBox:ShowPopTex("购买成功。");

    --PopBox:ShowPopID(20191);
    
end

function CommonListener:onShowBuyRMBItemBox(  )

    --PopBox:ShowPopTex("购买请求已发送请稍后确认。");
    PopBox:ShowPopID(20190);
    
end


function CommonListener:onFriend(msg)
    
end


function CommonListener:onBossHelp()
    GBIns.isHaveNewBossHelp=true;
end

function CommonListener:onBossFindRews()
    GBIns.isHaveNewBossReward=true;
end


function CommonListener:onMercenaryUnlock(msg)
    GBIns:unlockMercenary(msg.data)
end

function CommonListener:test()
    GBIns:setTili(self.temp)
    self.temp = self.temp + 1
    G_EventDispatcher:dispatchEvent("RefreshPhysical")
end

function CommonListener:onShowRewards(data)
    PopRewardBox:ShowPopItems(data)
end

function CommonListener:onShowErrorBox(code)


    if code==20047 or code == 20048 or code == 20010 then
        local error = ServerErrorConfig.instance():getCfgById(code)
        local str=""..code;
        if error and not string.IsNullOrEmpty(error.desc) then
            str=error.desc
        end
        if GBIns and GBIns.id ~= nil then
            GBIns:offline()
        end
        PopTalkBox:ShowContentNoCancelTex("", str, function()
            DD:HideAllPopBox();
            SwitchToScene("LoginScene")
        end)
    elseif code == 9016 then
        local error = ServerErrorConfig.instance():getCfgById(9016)
        local str=""..code;
        if error and not string.IsNullOrEmpty(error.desc) then
            str=error.desc
        end
        if GBIns and GBIns.id ~= nil then
            GBIns:offline()
        end
        PopTalkBox:ShowContentNoCancelTex("" ,str, function()
            SwitchToScene("LoginScene")
            DD:HideAllPopBox();
        end)
    else
        PopBox:ShowPopServerErrorId(code)
    end

    
end

function CommonListener:AchiGoOn(Quests)
    --弹多个
    FinishBox:ShowContent(Quests, 1)
end
function CommonListener:onstartPvP(msg)
    print("on start pvp")


end

function CommonListener:showFinishBox(data)
    FinishBox:Show(data)
end

--[[function CommonListener:onUserLvMsg(msg)
    local _data = msg.data
    GBIns:resetLv(_data)
end]]

function CommonListener:destroy()
    for i, v in pairs(self.listeners) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end

    table.clearDic(self.listeners)

    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end

    CommonListener._instance = nil
    G_CommonListener = nil
    if self.timer ~= nil then
        
        self.timer:Stop()
        self.timer = nil
        
    end

    if self.timerCo ~= nil then
        coroutine.stop(self.timerCo)
        self.timerCo = nil
    end

end

function CommonListener:onForceOffline()

    PopTalkBox:ShowContentNoCancelTex("", GetUITransTex(10545), function()
        DD:HideAllPopBox();
        if GBIns and GBIns.id ~= nil then
            GBIns:offline()
        end
        SwitchToScene("LoginScene")
    end)

end

function CommonListener:showItemNotEnough(msg)
    local itemId = msg.itemId
    -- 万能密钥 back
    if exchangeCoreOpen() and itemId == 2 then
        local needCount = msg.needCount
        -- if GBIns:getItemCountById(0) then
        --     PopBox:ShowPopID(20054)
        -- end
        if GBIns:getItemCountById(32) > 0 then
            CoreExchange:Show(true, 32)
        else
            local IJO = ItemDic.instance():getItemCfgWithId(2)
            PopBox:ShowPopIDAddTex(20075, IJO.name)
        end
    else
        local IJO = ItemDic.instance():getItemCfgWithId(itemId)
        PopBox:ShowPopIDAddTex(20075, IJO.name)
    end
end

function CommonListener:popMessage(msg)
    PopBox:ShowPopID(msg.id)
end

return CommonListener

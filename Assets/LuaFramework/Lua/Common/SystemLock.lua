local AsyncUI = require("Utils.AsyncUI")
SystemLock = {}

local EventDispatcher = import(".EventDispatcher")
local ActiveConfig = import("Config.ActiveConfig")
local StageConfig = import("Config.StageConfig")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")
local ItemDic = import("Config.ItemDic")
local UnlockRoomBox = import("ControllerLayer.NewBase.UnlockRoomBox")
SystemLock.__index = SystemLock
SYSTAG = {}
BASE_TAGS = {dorm = 103, bath = 104, restaurant = 105, entrust = 106, guide = 102, livingroom = 101, goldshop = 107, research = 108}
--达成条件不现实
function SystemLock:New(tr, tag, jbutton, boxtr, antiTrs,playunlock)
    local self = {}
    setmetatable(self, SystemLock)

    if tr == nil then
        return
    end
    self.boxtr = boxtr
    self.playunlock= playunlock
    self:Init(tr, tag)

    local btn = tr:GetComponent("JButton")
    btn:SetOnClickLuaCallback(
        function()
            if self.tag == "livingroom" then
                self:unlockBaseBuilding(101)
            elseif self.tag == "RTA" then
                PopBox:ShowPopID(20066);
            elseif self.tag == "NRTA" then
                PopBox:ShowPopTex(string.format(GetUITransTex(11068), "2-15"))
            elseif BASE_TAGS[self.tag] ~= nil then
                local unlockLv = NewBaseBuildConfig.instance():getUnlockLvById(BASE_TAGS[self.tag], 1)
                local center = GBIns:getBuildingByBid(101)
                local centerLv = 0
                if center then
                    centerLv = center.lv
                end
                if centerLv < unlockLv then
                    PopBox:ShowPopTex(string.format(GetUITransTex(11222), unlockLv))
                else
                    self:unlockBaseBuilding(BASE_TAGS[self.tag])
                end
            else
                PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(self.unlockLv)))
            end
        end
    )

    self.bg1 = nil
    if jbutton.transform:Find("btn/bg") ~= nil then
        self.bg1 = jbutton.transform:Find("btn/bg").gameObject
        self.bg1:SetActive(true)
    end
    self.bg2 = nil
    if jbutton.transform:Find("btn/bg2") ~= nil then
        self.bg2 = jbutton.transform:Find("btn/bg2").gameObject
        self.bg2:SetActive(false)
    end
    if jbutton.transform:Find("btn/bg2/ui_jidishengjitishi") ~= nil then
        self.ui_jidishengjitishi = jbutton.transform:Find("btn/bg2/ui_jidishengjitishi").gameObject
        self.ui_jidishengjitishi:SetActive(false)
    end

    self.checkFunc = function()
        if self:checkLv() and self:specialCheck()  then
            self.gameObject:SetActive(false)
            if jbutton then
                jbutton.enabled = true
            end

            if antiTrs and type(antiTrs) == "table" then
                for k, v in pairs(antiTrs) do
                    if v.gameObject then
                        v.gameObject:SetActive(true)
                    end
                end
            end

            if self.bg1 ~= nil then
                self.bg1:SetActive(false)
            end
            if self.bg2 ~= nil then
                self.bg2:SetActive(true)
                if self.ui_jidishengjitishi ~=nil then
                    if self.tw~=nil then
                        self.tw:Kill()
                    end
                    self.tw = self.transform:DOScaleZ(1, 0):SetDelay(1):OnComplete(
                        funcToTweenAction(
                            function()
                                self.ui_jidishengjitishi:SetActive(true)
                            end
                        )
                    )
                end
                
            end
        else
            self:bindListener()
            self.gameObject:SetActive(true)
            if jbutton then
                jbutton.enabled = false
            end

            if antiTrs and type(antiTrs) == "table" then
                for k, v in pairs(antiTrs) do
                    if v.gameObject then
                        v.gameObject:SetActive(false)
                    end
                end
            end

            if self.bg1 ~= nil and self.bg2 ~= nil then
                if BASE_TAGS[self.tag] ~= nil then
                    local unlockLv = NewBaseBuildConfig.instance():getUnlockLvById(BASE_TAGS[self.tag], 1)
                    local center = GBIns:getBuildingByBid(101)
                    local centerLv = 0
                    if center then
                        centerLv = center.lv
                    end
                    if centerLv >= unlockLv then
                        for i = 1, self.gameObject.transform.childCount do
                            self.gameObject.transform:GetChild(i - 1).gameObject:SetActive(false)
                        end
                    end
                end
            end
        end
    end

    self:Check()

    return self
end

function SystemLock:unlockBaseBuilding(bid)
    return AsyncUI.run(function()
    local cost = NewBaseBuildConfig.instance():getUnlockCostByBidAndLv(bid, 1)
    local buildingCfg = NewBaseBuildConfig.instance():getCfgWithId(bid)
    if type(cost) == "string" then
        local item = JSToItem(cost)
        local itemCfg = ItemDic.instance():getItemCfgWithId(item.id)
        local ofbox = AsyncUI.new(UnlockRoomBox, self.boxtr, bid, self.tag, function()
            self.checkFunc()
        end, function (bid)
            self.playunlock(bid)
        end)
        ofbox:SetBox()
    --[[PopTalkBox:ShowContentTex(
            "",
            "是否花费" .. itemCfg.name .. "*" .. item.count .. "解锁" .. buildingCfg.name,
            function()
                GBIns:unlockBuilding(
                    bid,
                    function()
                        self.checkFunc()
                    end,
                    NOP
                )
            end,
            NOP
        )]]
     --
    end

    end)
end

function SystemLock:Init(tr, tag)
    self.transform = tr
    self.gameObject = tr.gameObject

    self.tag = tag
    self.unlockLv = 0
    if tag then
        if BASE_TAGS[tag] == nil then
            self.unlockLv = SYSLOCK[tag] or 0
        else
            self.unlockLv = SYSLOCK.base
        end
    end
end

function SystemLock:specialCheck()
    if self.tag == "NRTA" then
        return GBIns:doesPuppetOpen()
    end

    return true
end

function SystemLock:specialPVPCheck()
    if self.tag == "RTA" then
        return GBIns:doesPVPOpen()
    end

    return true
end


function SystemLock:bindListener()
    if self.binded == true then
        return
    end

    if self.listener ~= nil then
        return
    end

    self.binded = true
    -- table.insert(SYSTAG, self.tag)
    -- luaIdePrintWarn("+++++SYSLOCK ADD LISTENER " .. self.tag ..  " no." .. #SYSTAG)
    -- self.idx = #SYSTAG
    self.gameObject:SetActive(true)
    self.listener = EventDispatcher.instance():addEvent("playerLvUp", handler(self, self.Check))
    self.listener2 = EventDispatcher.instance():addEvent("centerLvUp", handler(self, self.Check))
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
end

--达成条件显示
function SystemLock:New2(tr, tag)
    local self = {}
    setmetatable(self, SystemLock)

    if tr == nil then
        return
    end

    self:Init(tr, tag)

    self.checkFunc = function()
        if self:checkLv() and self:checkActive() then
            self.gameObject:SetActive(true)
        else
            self:bindListener()
            if self.coroutine ~= nil then
                coroutine.stop(self.coroutine)
                self.coroutine = nil
            end
            self.coroutine =
                coroutine.start(
                function()
                    if not AsyncUI.step(1) then return end
                    self.gameObject:SetActive(false)
                end,
                self.transform
            )
        end
    end

    self:Check()

    return self
end

function SystemLock:Check()
    if self.checkFunc ~= nil then
        self.checkFunc()
    end
end

function SystemLock:checkActive()
    if self.tag == "novice" then
        if ActiveConfig:isActiveOpen(ActiveEnum.XB) then
            return true
        else
            return false
        end
    end
    return true
end

function SystemLock:checkLv()
    if GBIns:getLv() >= self.unlockLv then
        if self.tag == "livingroom" then
            --指挥中心
            local center = GBIns:getBuildingByBid(101)
            if center == nil or center.lv == 0 then
                return false
            else
                return true
            end
        elseif BASE_TAGS[self.tag] ~= nil then
            local unlockLv = NewBaseBuildConfig.instance():getUnlockLvById(BASE_TAGS[self.tag], 1)
            local center = GBIns:getBuildingByBid(101)
            local centerLv = 0
            if center then
                centerLv = center.lv
            end
            if centerLv < unlockLv then
                return false
            else
                local build = GBIns:getBuildingByBid(BASE_TAGS[self.tag])
                if build then
                    return true
                else
                    return false
                end
            end
        else
            return true
        end
    else
        return false
    end
end

function SystemLock:onDestroy()
    EventDispatcher.instance():removeEvent(self.listener.ename, self.listener.el)
    if self.listener2 then
        EventDispatcher.instance():removeEvent(self.listener2.ename, self.listener2.el)
    end
    -- SYSTAG[self.idx] = "removed"
    -- luaIdePrintWarn("------SYSLOCK REMOVE LISTENER " .. self.tag)
    -- luaIdePrintWarn("^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^")
    -- for k, v in pairs(SYSTAG) do
    --     if v ~= "removed" then
    --         luaIdePrintWarn(k .. "   " .. v)
    --     end
    -- end
    -- luaIdePrintWarn("$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$")
    self.listener = nil
    self.listener2 = nil

    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end
end

return SystemLock

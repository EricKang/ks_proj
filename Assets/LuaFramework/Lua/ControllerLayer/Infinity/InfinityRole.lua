local InfinityRole = {}

InfinityRole.__index = InfinityRole

local LuaResManager = require("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")
local GameConfig = require "Config.data.GameConfig"

function InfinityRole:New(data, parentTransform, index, total)
    local self = {}
    setmetatable(self, InfinityRole)

    local hid = data.hid
    self.hid = data.hid
    if data.skin ~= nil and data.skin > 0 then
        hid = data.hid .. "_" .. data.skin
    end

    self.ROLESCALENUM = 80

    local offsetX = 10
    self.MAX_X = -550 + 1100 / total * index - offsetX
    self.MIN_X = -550 + 1100 / total * (index - 1) + offsetX
    self.MAX_Y = 30
    self.MIN_Y = -20
    LuaResManager:loadHeroRes(
        hid,
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3(0, -1.78, 0)
            _go.transform.localScale = Vector3(self.ROLESCALENUM, self.ROLESCALENUM, 1)

            local x = math.random(self.MIN_X, self.MAX_X)
            local y = math.random(self.MIN_Y, self.MAX_Y)
            _go.transform.localPosition = Vector3(x, y, 20 + y)

            local spine_go = Util.FindChild(_go.transform, "Spine")
            self.spin_anim = spine_go:GetComponent("SkeletonAnimation")
            self.spine_go = spine_go

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end
    )

    self.state = "idle"
    self.tw_move = nil

    self:SetDir(math.random(0, 1))
    self:readyToMove()

    return self
end

function InfinityRole:pay()
end

function InfinityRole:SyncPos()
end

function InfinityRole:moveToPos(topos, onend)
    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.hid)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd
    end

    self:SetDir(topos.x > self.transform.localPosition.x)

    if self.spin_anim.skeleton.Data:FindAnimation("run") then
        -- ]]
        -- self.transform.localPosition = Vector3(topos.x, topos.y, 0)
        -- self:backToIdle()
        -- [[
        self.spin_anim.state:SetAnimation(0, "run", true)
        self.transform:DOKill()
        self.tw_move =
            self.gameObject.transform:DOLocalMove(Vector3(topos.x, topos.y, 20 + topos.y), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnComplete(
            funcToTweenAction(
                function()
                    self:backToIdle()
                    if onend ~= nil then
                        onend()
                    end
                end
            )
        )
    else
        self:backToIdle()
        if onend ~= nil then
            onend()
        end
    end
end

function InfinityRole:SetDir(dir)
    if dir == 1 or dir == true then
        self.spine_go.transform.localEulerAngles = Vector3(0, 0, 0)
    else
        self.spine_go.transform.localEulerAngles = Vector3(0, 180, 0)
    end
end

function InfinityRole:readyToMove()
    local waitTime = math.random(3, 10)
    local x = math.random(self.MIN_X, self.MAX_X)
    local y = math.random(self.MIN_Y, self.MAX_Y)
    local topos = Vector3(x, y, 1)

    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end
    self.coroutine =
        coroutine.start(
        function()
            -- body
            coroutine.wait(waitTime)

            self:moveToPos(topos, nil)
        end
    )
end

function InfinityRole:backToIdle()
    self.transform:DOKill()
    self.spin_anim.state:SetAnimation(0, "idle", true)
    self:readyToMove()
end

function InfinityRole:OnClick()
end

function InfinityRole:StopAnim()
    if self.cor2 ~= nil then
        coroutine.stop(self.cor2)
        self.co2 = nil
    end
end

function InfinityRole:onUpdate()
end

function InfinityRole:onDestroy()
    self:StopAnim()
    if self.tw_move ~= nil then
        self.tw_move:Kill()
        self.tw_move = nil
    end
    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end
end

return InfinityRole

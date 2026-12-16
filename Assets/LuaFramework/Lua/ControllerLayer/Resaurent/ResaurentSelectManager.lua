local ResaurentSelectManager = {}

ResaurentSelectManager.__index = ResaurentSelectManager

local ResaurentSelectHero = import(".ResaurentSelectHero")

local LuaResManager = require("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")
local GameConfig = require "Config.data.GameConfig"

function ResaurentSelectManager:New(tr, rc)
    local self = {}
    setmetatable(self, ResaurentSelectManager)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.resaurentCtrl = rc

    self.go_selecHero = self.transform:Find("List/Mask/grid/SelectResaurentHero").gameObject
    self.go_selecHero:SetActive(false)
    self.selectHeros = {}

    self.hideBtn = self.transform:Find("cover"):GetComponent("JButton")
    self.hideBtn:SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    self.cancelBtn = self.transform:Find("btncancel"):GetComponent("JButton")
    self.cancelBtn:SetOnClickLuaCallback(
        function()
            self.resaurentCtrl:CancelCookFood(self.idx, nil)
            self:Show(false)
        end
    )

    self:Init()

    return self
end

function ResaurentSelectManager:Init()
    local GBHeros = GBIns:getHeroList()
    
    local HeroList = {}
    for k, v in pairs(GBHeros) do
        local _, rid = v:getBaseDuty()
        if rid == nil then
            table.insert(HeroList, v)
        end
    end
    --初始化选择角色
    for i = 1, #HeroList do
        local hero = HeroList[i]

        --创建新的对象
        local _go = newObject(self.go_selecHero)
        _go:SetActive(true)
        _go.transform:SetParent(self.go_selecHero.transform.parent)
        _go.transform.localPosition = Vector3(0, 0, 0)
        _go.transform.localScale = Vector3(1.47344, 1.47344, 1)
        local ibi =
            ResaurentSelectHero:New(
            _go,
            function(hid)
                if not self.isLeave then
                    --上人
                    self.resaurentCtrl:CookFood(self.idx, hid)
                else
                    --换人
                    self.resaurentCtrl:CancelCookFood(self.idx, hid)
                end
                self:Show(false)
            end
        )
        ibi:SetItem(hero)
        table.insert(self.selectHeros, ibi)
    end
    self.gameObject:SetActive(false)
end

--刷新
function ResaurentSelectManager:Show(b, idx, isLeave)
    self.gameObject:SetActive(b)
    if b then
        self.cancelBtn.gameObject:SetActive(isLeave)
        self.isLeave = isLeave
        self.idx = idx
        self:RefeshSelect()
    end
end

--刷新
function ResaurentSelectManager:RefeshSelect()
    --刷新可以选择的角色
    for i = 1, #self.selectHeros do
        self.selectHeros[i].gameObject:SetActive(not self:CheckIfInResaurent(self.selectHeros[i].Jid))
    end
end

function ResaurentSelectManager:CheckIfInResaurent(jid)
    local heros = self.resaurentCtrl.heros
    for k, v in pairs(heros) do
        if tonumber(v.hid) == tonumber(jid) and v.isCooker then
            return true
        end
    end
    return false
end

return ResaurentSelectManager

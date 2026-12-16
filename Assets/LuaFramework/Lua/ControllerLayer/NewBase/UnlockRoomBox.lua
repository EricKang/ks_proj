local AsyncUI = require("Utils.AsyncUI")
local UnlockRoomBox = {}
UnlockRoomBox.__index = UnlockRoomBox
local LuaResManager = require("Utils.LuaResManager")
local NewBaseBuildConfig = require "Config.NewBaseBuildConfig"
local ItemDic = import("Config.ItemDic")

function UnlockRoomBox:New(parent, bid, tag, check, playunlock, onloadcomplete)
    local self = {}
    setmetatable(self, UnlockRoomBox)
    self.parent = parent
    self.bid = bid
    self.tag = tag
    self.check = check
    self.playunlock = playunlock
    self._uiClass = UnlockRoomBox
    return AsyncUI.begin(self, "ControllerLayer.NewBase.UnlockRoomBox", AsyncUI.pack(parent, bid, tag, check, playunlock), onloadcomplete)
end

function UnlockRoomBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/OpenFacilitiesBox"
    }, oncomplete)
end

function UnlockRoomBox:afterpreload(parent, bid, tag, check, playunlock)


    self.bid = bid
    self.tag = tag
    self.playunlock = playunlock
    LuaResManager:loadRes(
        "TwoStage",
        "OpenFacilitiesBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObjet = _go
            self.transform = _go.transform
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )
    self.checkFunc = check
    self.cover =
        self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onDestroy()
        end, true, false)
    )
    --介绍
    self.t_desc = self.transform:Find("t1"):GetComponent("Text")
    --标题
    self.title = self.transform:Find("title"):GetComponent("Text")
    self.tbg = self.transform:Find("tbg")
    --解锁前置
    self.conditions = self.transform:Find("tbg/t"):GetComponent("Text")
    --需要的钱数
    self.needcoin = self.transform:Find("line3/t"):GetComponent("Text")
    --金币图标
    self.icon = self.transform:Find("line3/icon"):GetComponent("Image")
    --确认
    self.go_confirmBtn = self.transform:Find("confirmBtn").gameObject
    self.confirmBtn = self.transform:Find("confirmBtn"):GetComponent("JButton")
    self.confirmBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirm()
        end, true, false)
    )
    self.go_cancelBtn = self.transform:Find("cantunlock").gameObject
    self.go_cancelBtn:SetActive(false)
    self.go_confirmBtn:SetActive(false)

    return self

end
function UnlockRoomBox:SetBox()
    local itemCfg = ItemDic.instance():getItemCfgWithId(302)
    local cfg = NewBaseBuildConfig.instance():getCfgWithId(self.bid)
    local unlockLv = NewBaseBuildConfig.instance():getUnlockLvById(self.bid, 1)
    local cost = NewBaseBuildConfig.instance():getUnlockCostByBidAndLv(self.bid, 1)

    local CostItem = JSToItem(cost)
    local cc = GBIns:getBuildingByBid(101)
    local ccLv = 0
    if cc then
        ccLv = cc.lv
    end

    self.title.text = cfg.name
    self.t_desc.text = cfg.desc
    -- if cfg.id==101 then
    if self.bid == 101 then
        self.tbg.gameObject:SetActive(false)
    elseif self.bid == 106 then
        -- 106  委托中心解锁前置条件为1. 指挥中心等级达到， 2. 餐厅解锁
        self.tbg.gameObject:SetActive(true)
        self.icon.sprite = DD.SkillAtlas[itemCfg.icon]
        if ccLv >= unlockLv then
            self.conditions.text = string.format(GetUITransTex(10832), GetUITransTex(10891), 1)
        else
            self.conditions.text = string.format(GetUITransTex(10832), GetUITransTex(10745), unlockLv)
        end
    else
        self.tbg.gameObject:SetActive(true)
        self.icon.sprite = DD.SkillAtlas[itemCfg.icon]
        self.conditions.text = string.format(GetUITransTex(10832), GetUITransTex(10745), unlockLv)
    end

    --self.conditions.text = string.format(GetUITransTex(10832),GetUITransTex(10745),unlockLv)--"需要指挥中心Lv - " .. unlockLv
    -- end
    local color = "<color=#66FF07>"
    if self.bid == 101 then
        if CostItem.count > GBIns:getItemCountById(1) then
            color = "<color=#FF345F>"
            self.go_cancelBtn:SetActive(true)
        else
            self.go_confirmBtn:SetActive(true)
        end
        self.needcoin.text = color .. GBIns:getItemCountById(1) .. "</color>/" .. CostItem.count
    else
        local canUnlock = false
        if CostItem.count > GBIns:getItemCountById(302) then
            color = "<color=#FF345F>"
        else
            canUnlock = true
            if self.bid == 106 then
                local diner = GBIns:getBuildingByBid(105)
                canUnlock = diner ~= nil
            end
        end
        self.go_cancelBtn:SetActive(not canUnlock)
        self.go_confirmBtn:SetActive(canUnlock)
        self.needcoin.text = color .. GBIns:getItemCountById(302) .. "</color>/" .. CostItem.count
    end
end

function UnlockRoomBox:Show(b)
    self.gameObjet:SetActive(b)
end

function UnlockRoomBox:OnConfirm()
    GBIns:unlockBuilding(
        self.bid,
        AsyncUI.action(function()
            self.checkFunc()
            self.playunlock(self.bid)
            self:onDestroy()
        end, true, false),
        NOP
    )
end

function UnlockRoomBox:onDestroy()
    destroy(self.gameObjet)
end


AsyncUI.install(UnlockRoomBox, "ControllerLayer.NewBase.UnlockRoomBox", 6, true)
return UnlockRoomBox

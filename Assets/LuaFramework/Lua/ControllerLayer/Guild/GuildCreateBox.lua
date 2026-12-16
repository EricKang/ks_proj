local GuildCreateBox = {}

GuildCreateBox.__index = GuildCreateBox

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")

function GuildCreateBox:New(onCreateSuccess)
    local self = {}
    setmetatable(self, GuildCreateBox)

    self.onCreateSuccess = onCreateSuccess

    LuaResManager:loadRes(
        "guild",
        "GuildCreateBox",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end
    )

    local content = self.transform:Find("content")

    self.nameInput = content:Find("nameInput"):GetComponent("InputField")
    self.introInput = content:Find("introInput"):GetComponent("InputField")

    local bot = content:Find("bot")
    bot:Find("confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCreateClick))

    bot:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self:Show(true)

    return self
end

function GuildCreateBox:onCreateClick()
    local name = string.trim(self.nameInput.text)
    local desc = self.introInput.text

    if string.IsNullOrEmpty(name) then
        PopBox:ShowPopID(20214)
        return
    end

    self:Show(false)

    local onYesClick = function()
        GBIns:createGuild(name, desc, function()
            if self.onCreateSuccess ~= nil then
                self.onCreateSuccess()
            end
            self:Show(true)
            self:onCloseClick()
        end, function()
            self:Show(true)
        end)
    end

    local onNoClick = function()
        self:Show(true)
    end

    local ggc = import("Config/data/GameConfig")
    local cost = JSToItem(ggc.NewGuildCost)
    local itemJo = ItemDic.instance():getItemCfgWithId(cost.id or 2)
    PopTalkBox:ShowContentWithIdAndItemifno(10049, cost.count or 300, itemJo.name or "", onYesClick)
end

function GuildCreateBox:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(handler(self, self.onCloseClick))
    else
        DD:DelOneBackBtn()
    end
    enableUICameraBlur(b)
end

function GuildCreateBox:onCloseClick()
    self:Show(false)
    destroy(self.gameObject)
end

return GuildCreateBox

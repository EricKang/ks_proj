local AsyncUI = require("Utils.AsyncUI")
local GuildCreateBox = {}

GuildCreateBox.__index = GuildCreateBox

local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")

function GuildCreateBox:New(onCreateSuccess, onloadcomplete)
    local self = {}
    setmetatable(self, GuildCreateBox)
    self.onCreateSuccess = onCreateSuccess
    self._uiClass = GuildCreateBox
    return AsyncUI.begin(self, "ControllerLayer.Guild.GuildCreateBox", AsyncUI.pack(onCreateSuccess), onloadcomplete)
end

function GuildCreateBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/guild/GuildCreateBox"
    }, oncomplete)
end

function GuildCreateBox:afterpreload(onCreateSuccess)



    self.onCreateSuccess = onCreateSuccess

    LuaResManager:loadRes(
        "guild",
        "GuildCreateBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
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

    local onYesClick = AsyncUI.action(function()
        GBIns:createGuild(name, desc, AsyncUI.action(function()
            if self.onCreateSuccess ~= nil then
                self.onCreateSuccess()
            end
            self:Show(true)
            self:onCloseClick()
        end, true, false), AsyncUI.action(function()
            self:Show(true)
        end, true, false))
    end, true, false)

    local onNoClick = AsyncUI.action(function()
        self:Show(true)
    end, true, false)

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


AsyncUI.install(GuildCreateBox, "ControllerLayer.Guild.GuildCreateBox", 2, true)
return GuildCreateBox

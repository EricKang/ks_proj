local AsyncUI = require("Utils.AsyncUI")
local GuildUpdateIconBox = {}

GuildUpdateIconBox.__index = GuildUpdateIconBox

local LuaResManager = require("Utils.LuaResManager")
local GuildIcon = import(".GuildIcon")

function GuildUpdateIconBox:New(onend, onloadcomplete)
    local self = {}
    setmetatable(self, GuildUpdateIconBox)
    self.onend = onend
    self._uiClass = GuildUpdateIconBox
    return AsyncUI.begin(self, "ControllerLayer.Guild.GuildUpdateIconBox", AsyncUI.pack(onend), onloadcomplete)
end

function GuildUpdateIconBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/guild/GuildIconUpdate"
    }, oncomplete)
end

function GuildUpdateIconBox:afterpreload(onend)



    self.onend = onend

    LuaResManager:loadRes(
        "guild",
        "GuildIconUpdate",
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

    self.content = self.transform:Find("content")

    --滚动列表
    self.scollTr = self.content:Find("IconList")
    local item = self.content:Find("guildIcon").gameObject
    item.transform:SetParent(self.Scroll)
    item:SetActive(false)

    self.items = {}
    self.ds = {}
    self.scroll = self.content:Find("IconList"):GetComponent("SuperScrollViewController")
    self.scroll:NewScroll(
        item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.idx = 1

    local bot = self.content:Find("bot")

    bot:Find("confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onConfirmClick))
    self.cover = self.content:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCloseClick))

    self.NowIndex = 0

    self:Show(true)

    return self

end

function GuildUpdateIconBox:getIconIndex(index)
    self.iconIdx = index
end

function GuildUpdateIconBox:onChooseClick()
end

function GuildUpdateIconBox:makeSelect(index)
    if self.NowIndex == index then
        return
    end
    for k, v in pairs(self.items) do
        v:showSelect(false)
    end

    self.items[index]:showSelect(true)
end

function GuildUpdateIconBox:onConfirmClick()
    if self.iconIdx ~= nil then
        GBIns:GuildUpdateIcon(
            self.iconIdx,
            AsyncUI.action(function(data)
                --self.icon = data
                self:onCloseClick()
                self.onend()
            end, true, false),
            NOP
        )
    end
end

function GuildUpdateIconBox:refreshMe()
    self.scroll:ContinueScroll(#self.ds)
end

function GuildUpdateIconBox:onRefreshItem(_tr, _id)
    for k, v in pairs(self.items) do
        if v.transform == _tr then
            v:refreshMe(self.ds[_id])
            return
        end
    end
    local item = GuildIcon:New(_tr, self.idx, self)
    item:refreshMe(self.ds[_id])
    table.insert(self.items, item)
    self.idx = self.idx + 1
end

function GuildUpdateIconBox:Show(b)
    self.gameObject:SetActive(b)
    enableUICameraBlur(b)
    if b then
        self.ds = {1, 2, 3, 4, 5, 6, 7, 8}
        self:refreshMe()

        DD:AddBackBtn(handler(self, self.onCloseClick))
    else
        DD:DelOneBackBtn()
    end
end

function GuildUpdateIconBox:onCloseClick()
    self:Show(false)
    destroy(self.gameObject)
end


AsyncUI.install(GuildUpdateIconBox, "ControllerLayer.Guild.GuildUpdateIconBox", 2, true)
return GuildUpdateIconBox

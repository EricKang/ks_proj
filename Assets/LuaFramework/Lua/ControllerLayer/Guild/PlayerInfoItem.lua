local PlayerInfoItem = {}

PlayerInfoItem.__index = PlayerInfoItem

local PortraitConfig = import("Config.PortraitConfig")

function PlayerInfoItem:New(transform, onInvite, onAgree, onReject)
    local self = {}
    setmetatable(self, PlayerInfoItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.onAgree = onAgree
    self.onReject = onReject
    self.onInvite = onInvite

    self.btnAgree = self.transform:Find("btnAgree").gameObject
    self.btnReject = self.transform:Find("btnReject").gameObject
    self.btnInvite = self.transform:Find("btnInvite").gameObject
    self.invited = self.transform:Find("invited").gameObject
    self.btnAgree:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if onAgree then
            onAgree(self)
        end
    end)

    self.btnReject:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if onReject then
            onReject(self)
        end
    end)

    self.btnInvite:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if onInvite then
            onInvite(self)
        end
    end)

    self.headBlank = transform:Find("Head/blank"):GetComponent("Image")
    self.headIcon = transform:Find("Head/handicon"):GetComponent("Image")

    self.name = transform:Find("name"):GetComponent("Text")
    self.score = transform:Find("score"):GetComponent("Text")
    self.lv = transform:Find("lv"):GetComponent("Text")
    self.go_online =self.transform:Find("online").gameObject
    self.go_outline =self.transform:Find("outline").gameObject
    self.lastTime = self.go_outline.transform:Find("t"):GetComponent("Text")
    return self
end

function PlayerInfoItem:refreshMe(data, uiType)
    self.data = data

    self.btnAgree:SetActive(uiType == 2)
    self.btnReject:SetActive(uiType == 2)
    self.btnInvite:SetActive(uiType == 1 and not data.is_invite)
    self.invited:SetActive(data.is_invite and uiType == 1)

    self.name.text = self.data.nickname or ""
    self.lv.text = self.data.lv
    self.score.text = self.data.score
    
    if data.online then
        self.go_online:SetActive(true)
        self.go_outline:SetActive(false)
    else
        self.go_online:SetActive(false)
        self.go_outline:SetActive(true)
        local offlineInterval = GBIns:GetServerTime() - (self.data.login_time or 0)
        local rs = timestamp2Common(offlineInterval)
        local str = ""
        if rs.day < 1 then
            if rs.hour < 1 then
                str = string.format(GetUITransTex(10175), "" .. rs.minute)
            else
                str = string.format(GetUITransTex(10176), "" .. rs.hour)
            end
        else
            if rs.day >= 7 then
                str = GetUITransTex(10731)
            else
                str = string.format(GetUITransTex(10177), "" .. rs.day)
            end
        end
        self.lastTime.text = str
    end

    --获取当前头像框
    local HandBlankID = data.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(HandBlankID)
    self.headBlank.sprite = DD.HeroAtlas[questJo.icon]

    --获取当前头像
    local HandID = data.head
    local questJo2 = PortraitConfig.instance():getCfgWithId(HandID)
    self.headIcon.sprite = DD.HeroAtlas[questJo2.icon]
end

return PlayerInfoItem

local GuildInfoItem = {}

GuildInfoItem.__index = GuildInfoItem

local GuildConfig = import("Config.GuildConfig")

function GuildInfoItem:New(transform, onAgree, onReject, onApply, onCancel)
    local self = {}
    setmetatable(self, GuildInfoItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onAgree = onAgree
    self.onReject = onReject
    self.onApply = onApply
    self.onCancel = onCancel

    self.nameTxt = self.transform:Find("name"):GetComponent("Text")
    self.lvTxt = self.transform:Find("lvBg/t2"):GetComponent("Text")
    self.memberNum = self.transform:Find("member/num"):GetComponent("Text")
    self.activeNum = self.transform:Find("active/num"):GetComponent("Text")
    self.pointNum = self.transform:Find("point/num"):GetComponent("Text")

    self.applied = self.transform:Find("applying").gameObject
    self.btnAgree = self.transform:Find("btnAgree").gameObject
    self.btnApply = self.transform:Find("btnApply").gameObject
    self.btnReject = self.transform:Find("btnReject").gameObject
    self.btnAgree:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onAgreeClick))
    self.btnApply:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onApplyClick))
    self.btnReject:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onRejectClick))

    self.btnCancel = self.applied.transform:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onCancelClick))

    return self
end

function GuildInfoItem:refreshMe(data, uiType)
    --when uitype == 2 data.id is guild's id
    --when uitype == 1 data.id is invitation data id
    self.data = data

    local inGuild = GBIns:inGuild()

    self.btnAgree:SetActive(uiType == 1 and not inGuild)
    self.btnReject:SetActive(uiType == 1 and not inGuild)
    self.btnApply:SetActive(uiType == 2 and not inGuild and not data.is_apply)
    self.applied:SetActive(uiType == 2 and not inGuild and data.is_apply)

    self.nameTxt.text = data.name
    self.lvTxt.text = data.lv
    self.memberNum.text = data.players .. "/" .. GuildConfig.instance():getMaxPlayerByLv(data.lv)
    self.activeNum.text = data.active
    self.pointNum.text = data.score
end

function GuildInfoItem:onAgreeClick()
    if self.onAgree ~= nil then
        self.onAgree(self)
    end
end

function GuildInfoItem:onRejectClick()
    if self.onReject ~= nil then
        self.onReject(self)
    end
end

function GuildInfoItem:onApplyClick()
    if self.onApply ~= nil then
        self.onApply(self)
    end
end

function GuildInfoItem:onCancelClick( )
    if self.onCancel ~= nil then
        self.onCancel(self)
    end
end

return GuildInfoItem

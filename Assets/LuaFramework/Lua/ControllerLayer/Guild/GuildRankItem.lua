local GuildRankItem = {}

GuildRankItem.__index = GuildRankItem

local GuildConfig = import("Config.GuildConfig")

function GuildRankItem:New(transform, onapply, oncancel)
    local self = {}
    setmetatable(self, GuildRankItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.lv = self.transform:Find("lv/t"):GetComponent("Text")
    self.rank = self.transform:Find("rank/t"):GetComponent("Text")
    self.member = self.transform:Find("member/num"):GetComponent("Text")
    self.active = self.transform:Find("inNode/active/num"):GetComponent("Text")
    self.active2 = self.transform:Find("noNode/active/num"):GetComponent("Text")
    self.point = self.transform:Find("inNode/point/num"):GetComponent("Text")
    self.point2 = self.transform:Find("noNode/point/num"):GetComponent("Text")
    self.president = self.transform:Find("president/t"):GetComponent("Text")

    self.noNode = self.transform:Find("noNode").gameObject
    self.inNode = self.transform:Find("inNode").gameObject

    self.appling = self.noNode.transform:Find("applying").gameObject

    self.applyBtn = Util.FindChild(self.transform, "applyBtn").gameObject
    self.applyBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if onapply then
            onapply(self)
        end
    end)

    self.appling.transform:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function()
        if oncancel then
            oncancel(self)
        end
    end)

    return self
end

function GuildRankItem:refreshMe(data, rank)
    self.data = data
    --LogError(#data)
    if data ~= nil then
        self.name.text = data.name
        self.lv.text = data.lv
        self.point.text = GetUITransTex(10922) .. (data.score or 0)
        self.member.text = GetUITransTex(10920) .. (data.players or 0) .. "/" .. GuildConfig.instance():getMaxPlayerByLv(data.lv)
        self.active.text = GetUITransTex(10921) ..  (data.active or 0)
        self.point2.text = GetUITransTex(10922) .. (data.score or 0)
        self.active2.text = GetUITransTex(10921) .. (data.active or 0)
        self.president.text = GetUITransTex(10937) .. " : "..(data.master or "")
        self.rank.text = rank

        if not GBIns:inGuild() then
            self.appling:SetActive(data.is_apply)
            self.applyBtn:SetActive(not data.is_apply)
        end

    else 
        self.gameObject:SetActive(false)
    end

    self.noNode:SetActive(not GBIns:inGuild())
    self.inNode:SetActive(GBIns:inGuild())
end

function GuildRankItem:onClick()
end

return GuildRankItem

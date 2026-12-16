local GuildLevelInfoItem = {}

GuildLevelInfoItem.__index = GuildLevelInfoItem
local GuildConfig = import("Config.GuildConfig")

function GuildLevelInfoItem:New(transform)
    local self = {}
    setmetatable(self, GuildLevelInfoItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    local bg = self.transform:Find("bg")
    self.hp = bg:Find("hp/num"):GetComponent("Text")
    self.atk = bg:Find("atk/num"):GetComponent("Text")
    self.def1 = bg:Find("def1/num"):GetComponent("Text")
    self.def2 = bg:Find("def2/num"):GetComponent("Text")

    self.cur = bg:Find("cur").gameObject
    self.lock = bg:Find("lock").gameObject

    self.lvTxt = bg:Find("lv"):GetComponent("Text")

    self.color1 = Color32(255, 255, 255, 255)
    self.color2 = Color32(0, 255, 6, 255)

    return self
end

function GuildLevelInfoItem:refreshMe(data)
    local lv = data.level

    self.lvTxt.text = "Lv-" .. lv

    self.hp.text = GetUITransTex(10007) .. "  +  ".. data.hp
    self.atk.text = GetUITransTex(10008) .. "  +  ".. data.atk
    self.def1.text = GetUITransTex(10009) .. "  +  ".. data.def1
    self.def2.text = GetUITransTex(10010) .. "  +  ".. data.def2

    local guildLv = (GBIns:inGuild() and {(GBIns.guildInfo.lv or 0)} or {0})[1]

    local isCur = lv == guildLv


    self.hp.color = (isCur and {self.color2} or {self.color1})[1]
    self.atk.color = (isCur and {self.color2} or {self.color1})[1]
    self.def1.color = (isCur and {self.color2} or {self.color1})[1]
    self.def2.color = (isCur and {self.color2} or {self.color1})[1]

    self.cur:SetActive(isCur)
    self.lock:SetActive(lv > guildLv)
end

return GuildLevelInfoItem

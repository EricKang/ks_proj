local PuppetRankItem = {}

PuppetRankItem.__index = PuppetRankItem

local SmallHeroItem = import(".SmallHeroItem")
local PortraitConfig = require "Config.PortraitConfig"

function PuppetRankItem:New(transform)
    local self = {}
    setmetatable(self, PuppetRankItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.guildName = self.transform:Find("guildName"):GetComponent("Text")
    self.victory = self.transform:Find("victory"):GetComponent("Text")

    self.rank = self.transform:Find("rankbg/rank"):GetComponent("Text")

    self.heros = {}
    for i = 1, 4 do
        local pi = SmallHeroItem:New(self.transform:Find("teams/h" .. i))
        table.insert(self.heros, pi)
    end

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")
    self.go_head = self.transform:Find("Head").gameObject

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onClick))
    return self
end

function PuppetRankItem:onClick()
    self.item.showType = (self.item.showType + 1) % 2
    self:refreshTeam()
end

function PuppetRankItem:refreshMe(item, idx)
    self.item = item
    if self.item.showType == nil then
        self.item.showType = 0
    end
    self.name.text = item.uname
    self.guildName.text = item.guild_name
    self.victory.text = item.defend_winner
    --获取当前头像框
    self.HandBlankID = item.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()

    --获取当前头像
    self.HandID = item.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    if questJo ~= nil then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
    end

    self.rank.text = idx

    self:refreshTeam()
end

function PuppetRankItem:refreshTeam()
    if self.item.team ~= nil then
        for i = 1, 4 do
            self.heros[i]:refreshMeByType(self.item.team[i], self.item.showType)
        end
    else
        for i = 1, 4 do
            self.heros[i]:refreshMe(nil)
        end
    end
end

return PuppetRankItem

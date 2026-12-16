local InfinityRankItem = {}

InfinityRankItem.__index = InfinityRankItem

local PortraitConfig = require "Config.PortraitConfig"

function InfinityRankItem:New(transform)
    local self = {}
    setmetatable(self, InfinityRankItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.ranknum = transform:Find("ranknum"):GetComponent("Text")
    self.name = transform:Find("name"):GetComponent("Text")
    self.score = transform:Find("score"):GetComponent("Text")
    self.lv = transform:Find("lv"):GetComponent("Text")

    self.headBlank = transform:Find("Head/blank"):GetComponent("Image")
    self.headIcon = transform:Find("Head/handicon"):GetComponent("Image")

    return self
end

function InfinityRankItem:refreshMe(data, rankno)
    self.name.text = data.uname
    self.lv.text = data.lv
    self.score.text = tonumber(data.level) - 1
    self.ranknum.gameObject:SetActive(tonumber(rankno) ~= 0)
    self.ranknum.text = rankno

    --获取当前头像框
    local fhead = data.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(fhead)
    self.headBlank.sprite = DD.HeroAtlas[questJo.icon]

    --获取当前头像
    local head = data.head
    local questJo = PortraitConfig.instance():getCfgWithId(head)
    self.headIcon.sprite = DD.HeroAtlas[questJo.icon]
end

return InfinityRankItem

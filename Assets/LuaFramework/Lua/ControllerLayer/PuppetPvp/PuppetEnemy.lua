local PuppetEnemy = {}

PuppetEnemy.__index = PuppetEnemy

local QuestJODic = require "Config.QuestConfig"
local PortraitConfig = require "Config.PortraitConfig"
local ItemDic = require "Config.ItemDic"
local SmallHeroItem = import(".SmallHeroItem")

function PuppetEnemy:New(transform, func)
    local self = {}
    setmetatable(self, PuppetEnemy)

    self.transform = transform
    self.gameObject = transform.gameObject

    local btn = self.transform:GetComponent("JButton")
    btn:SetOnClickLuaCallback(
        function(_jb)
            func(self.data)
        end
    )

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.nameTxt = self.transform:Find("Name"):GetComponent("Text")
    self.guildNameTxt = self.transform:Find("GuildName"):GetComponent("Text")
    self.victoryTxt = self.transform:Find("victory"):GetComponent("Text")
    self.rankTxt = self.transform:Find("rank"):GetComponent("Text")

    self.heros = {}
    for i = 1, 4 do
        table.insert(self.heros, SmallHeroItem:New(self.transform:Find("team/h" .. i)))
    end

    return self
end

function PuppetEnemy:refreshMe(data)
    self.data = data
    self.nameTxt.text = data.uname
    self.victoryTxt.text = data.defend_winner or ""
    self.rankTxt.text = data.rank or ""
    self.guildNameTxt.text = data.guild_name or GetUITransTex(10909)

    --获取当前头像框
    self.HandBlankID = data.fhead
    if self.HandBlankID == nil then
        self.HandBlankID = 22001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    if questJo then
        self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    end

    --获取当前头像
    self.HandID = data.head
    if self.HandID == nil then
        self.HandID = 10001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    if questJo then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
    end

    local team = data.team or {}

    for i = 1, 4 do
        self.heros[i]:refreshMe(team[i])
    end
end

return PuppetEnemy

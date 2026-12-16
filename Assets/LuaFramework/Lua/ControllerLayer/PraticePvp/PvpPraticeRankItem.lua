local PvpPraticeRankItem = {}

PvpPraticeRankItem.__index = PvpPraticeRankItem

local PveHeroItem = import("..Pve.PveHeroItem")
local PortraitConfig = require "Config.PortraitConfig"

function PvpPraticeRankItem:New(Transform)
    local self = {}
    setmetatable(self, PvpPraticeRankItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.lv = self.transform:Find("lv"):GetComponent("Text")
    self.score = self.transform:Find("score"):GetComponent("Text")

    self.rank = self.transform:Find("rankbg/rank"):GetComponent("Text")

    if self.transform:GetComponent("JButton") ~= nil then
        self.jb = self.transform:GetComponent("JButton")
        self.jb:SetOnClickLuaCallback(
            function()
                --self:OnShowTeamClick();
            end
        )
        self.go_Team = self.transform:Find("Teams").gameObject
        self.heros = {}
        for i = 0, 3 do
            local pi = self.transform:Find("Teams/teams/h" .. i)
            table.insert(self.heros, pi)
        end
    end

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")
    self.go_head = self.transform:Find("Head").gameObject

    return self
end
function PvpPraticeRankItem:OnShowTeamClick()
    self.go_Team:SetActive(not self.go_Team.activeSelf)
    if self.onTeamClick then
        self.onTeamClick(self.go_Team.activeSelf)
    end
    self.go_head:SetActive(not self.go_Team.activeSelf)
end
function PvpPraticeRankItem:RefeshTeamInfo(teams)
    --队伍
    local team = teams
    for i = 1, 4 do
        local unitjo = nil
        local lv = 0
        local skin = 0
        if team[i] ~= nil then
            unitjo = UnitDic.instance():getCfgWithId(team[i].hid)
            lv = team[i].lv
            skin = team[i].skin or 0
        end
        PveHeroItem:SetItem(self.heros[i], unitjo, lv, skin)
    end
end

function PvpPraticeRankItem:SetItem(item, idx)
    self.name.text = item.uname
    self.lv.text = item.lv
    self.score.text = item.score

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

    --[[
            
    --获取当前称号
    local hid = item.title
    if hid == nil then
        self.info_title.text = GetUITransTex(10086);
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.info_title.text = questJo.name;
    end
    ]]
    self.rank.text = idx

    if self.jb ~= nil then
        --刷新编队信息
        if item.heros ~= nil then
            self:RefeshTeamInfo(item.heros)
        end
    end
    if self.go_Team then
        self.go_Team:SetActive(false)
    end
end

return PvpPraticeRankItem

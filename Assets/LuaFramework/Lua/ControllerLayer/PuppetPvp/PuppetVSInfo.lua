local PuppetVSInfo = {}

PuppetVSInfo.__index = PuppetVSInfo

local UnitDic = require "Config.UnitConfig"
local PuppetTeamItem = import(".PuppetTeamItem")

function PuppetVSInfo:New(tr, onHeroClick, onDressClick, heroPick, heroDrag, heroPut, dressPick, dressDrag, dressPut)
    local self = {}
    setmetatable(self, PuppetVSInfo)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.heroClickFunc = onHeroClick
    self.dressClickFunc = onDressClick
    -- self.heroPick = heroPick
    -- self.heroDrag = heroDrag
    -- self.heroPut = heroPut
    -- self.dressPick = dressPick
    -- self.dressDrag = dressDrag
    -- self.dressPut = dressPut

    self.teams = {}
    for i = 1, 4 do
        local tg = self.transform:Find("PvpTeamCardItem" .. i)
        local tt = PuppetTeamItem:New(tg.transform, handler(self, self.onHeroClick), handler(self, self.onDressClick), i, heroPick, heroDrag, heroPut, dressPick, dressDrag, dressPut)
        table.insert(self.teams, tt)
    end

    if self.transform:Find("rank") then
        self.rank = self.transform:Find("rank"):GetComponent("Text")
    end

    return self
end

function PuppetVSInfo:refreshMe(team, rank)
    for i = 1, 4 do
        if team[i] and team[i].sid then
            self.teams[i]:SetHero(team[i])
        else
            self.teams[i]:SetNull()
        end
    end

    if rank and self.rank then
        self.rank.text = rank
    end
end

function PuppetVSInfo:onHeroClick(pp)
    if self.heroClickFunc then
        self.heroClickFunc(pp)
    end
end

function PuppetVSInfo:onDressClick(pp)
    if self.dressClickFunc then
        self.dressClickFunc(pp)
    end
end

return PuppetVSInfo

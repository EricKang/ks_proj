local BossAttackListItem = {
}

BossAttackListItem.__index = BossAttackListItem;

local PortraitConfig = require "Config.PortraitConfig"
local PveHeroItem = import("..Pve.PveHeroItem")
local UnitDic = require "Config.UnitConfig"

function BossAttackListItem:New(go)
    local self = {}; 
    setmetatable(self, BossAttackListItem); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;

    self.name = self.transform:Find("Name"):GetComponent("Text")
    self.dmg = self.transform:Find("Dmg"):GetComponent("Text")
    self.num = self.transform:Find("Num"):GetComponent("Text")


    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.go_Team = self.transform:Find("teams").gameObject;
    self.heros = {};
    for i = 0,3 do
        local pi = self.transform:Find("teams/h".. i);
        table.insert( self.heros, pi);
    end

    return self;
end

function BossAttackListItem:RefeshTeamInfo(teams)
    --队伍
    local team = teams;
    for i = 1, 4 do
        local unitjo =nil;
        local lv=0;
        local skin = 0
        if team[i]~= nil then
            unitjo = UnitDic.instance():getCfgWithId(team[i].hid)     
            lv=team[i].lv;
            skin = team[i].skin or 0
        end
        PveHeroItem:SetItem(self.heros[i], unitjo, lv, skin)
    end
end

function BossAttackListItem:SetItem(info)
    self.info=info;
    self:RefeshTeamInfo(info.team_heros)

    --获取当前头像框
    self.HandBlankID = info.fhead
    if self.HandBlankID == nil then
        self.HandBlankID = 22001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    self.HandID = info.head
    if self.HandID == nil then
        self.HandID = 10001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    self.name.text=info.uname;
    self.dmg.text=info.hurt;
    self.num.text=info.challenges;
end

return BossAttackListItem
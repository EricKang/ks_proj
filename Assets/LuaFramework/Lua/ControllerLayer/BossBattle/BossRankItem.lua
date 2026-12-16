local BossRankItem = {
}

BossRankItem.__index = BossRankItem;

local PortraitConfig = require "Config.PortraitConfig"
local PveHeroItem = import("..Pve.PveHeroItem")
local UnitDic = require "Config.UnitConfig"

local StageDic = require "Config.StageConfig"

function BossRankItem:New(go)
    local self = {}; 
    setmetatable(self, BossRankItem); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.lv = self.transform:Find("lv"):GetComponent("Text")
    self.score = self.transform:Find("score"):GetComponent("Text")
    self.no = self.transform:Find("rankbg/rank"):GetComponent("Text")

    self.socreIcon = self.transform:Find("icon"):GetComponent("Image")
    self.socreIcon.sprite=DD.SkillAtlas:get_Item("bosspt");
    self.socreIcon:SetNativeSize();

    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.bossList = {};
    for i = 0,2 do
        local pi = self.transform:Find("boss/h".. i);
        local boss={};
        boss.gameObject=pi.gameObject;
        boss.icon=pi:Find("img"):GetComponent("Image")
        boss.lv=pi:Find("t"):GetComponent("Text")
        table.insert( self.bossList, boss);
    end

    return self;
end


function BossRankItem:SetItem(info,no)
    self.info=info;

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
    self.score.text=info.score;
    self.lv.text="LV. "..info.lv;

    for i=1,3 do
        self.bossList[i].gameObject:SetActive(false);
    end

    for i=1,#info.boss do
        self.bossList[i].gameObject:SetActive(true);
        local boss=info.boss[i];
        self.bossList[i].lv.text="Lv "..boss.boss_lv;
        local stageid=boss.stage_id --关卡id
        local sjo = self.StageDic:getCfgWithId(stageid)
        local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
        local sid=bossjo.sid;
        self.bossList[i].icon.sprite=DD.HeroAtlas:get_Item("min_"..sid);
    end

    if no==0 then
        self.no.text= GetUITransTex(11015);
    else
        self.no.text=no;
    end

end


return BossRankItem
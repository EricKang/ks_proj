local PvpVsInfo = {
}

PvpVsInfo.__index = PvpVsInfo;

local PortraitConfig = require "Config.PortraitConfig"
local PraticePvpTeamItem = import(".PraticePvpTeamItem")
local UnitDic = require "Config.UnitConfig"

function PvpVsInfo:New(Transform)
    local self = {}; 
    setmetatable(self, PvpVsInfo); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;




    self.name=self.transform:Find("Name/lv"):GetComponent("Text") ;
    self.lv=self.transform:Find("Lv/lv"):GetComponent("Text") ;
    self.teamlv=self.transform:Find("TeamLv/lv"):GetComponent("Text") ;
    self.score=self.transform:Find("Score/lv"):GetComponent("Text") ;


    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")
    self.info_title=self.transform:Find("Title/lv"):GetComponent("Text") ;


    self.teams={};
    for i=1,4 do
        local tg=self.transform:Find("PvpTeamCardItem"..i);
        local tt=PraticePvpTeamItem:New(tg.transform);
        table.insert( self.teams, tt);
    end




    return self; 
end


function PvpVsInfo:SetItem(item,isme)
    

    --获取当前头像框
    self.HandBlankID = item.fhead
    if self.HandBlankID==nil then
        self.HandBlankID=22001;
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    
    --获取当前头像
    self.HandID = item.head
    if self.HandID==nil then
        self.HandID=10001;
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    --获取当前称号
    local hid = item.title
    if hid == nil then
        self.info_title.text = GetUITransTex(10086);
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.info_title.text = questJo.name;
    end

    self.name.text=item.name;
    self.lv.text=item.lv;
    self.teamlv.text=item.tlv;
    self.score.text=item.score;


    --队伍
    if isme then
        local team = GBIns.cur_team;
        local team = GBIns:getCurTeam()
        for i = 1, 4 do
            local t=self.teams[i];
            local unitjo = UnitDic.instance():getCfgWithId(team[i])
            local hero = GBIns:getHeroById(team[i])
            local lv = 0
            if hero ~= nil then
                t:SetMyTeam(hero);
            else
                t:SetNull();
            end
        end
    else

        for i=1,4 do 
            local t=self.teams[i];
            t:SetNull();
        end
        local enemys=item.team;
        for i=1,#enemys do
            local t=self.teams[i];
            t:SetEnemyTeam(enemys[i]);
        end

    end

end


return PvpVsInfo
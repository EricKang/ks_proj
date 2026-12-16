local PvpRealtimeRankItem = {
}

PvpRealtimeRankItem.__index = PvpRealtimeRankItem;


local PortraitConfig = require "Config.PortraitConfig"
local PveHeroItem = import("..Pve.PveHeroItem")
local UnitDic = require "Config.UnitConfig"


function PvpRealtimeRankItem:New(Transform, onTeamClick)
    local self = {}; 
    setmetatable(self, PvpRealtimeRankItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onTeamClick = onTeamClick
    self.name=self.transform:Find("name"):GetComponent("Text");
    self.title=self.transform:Find("title"):GetComponent("Text");
    self.lv=self.transform:Find("lv"):GetComponent("Text");
    self.score=self.transform:Find("score"):GetComponent("Text");

    self.rank=self.transform:Find("rankbg/rank"):GetComponent("Text");

    if self.transform:GetComponent("JButton") ~= nil then
    
        self.jb = self.transform:GetComponent("JButton");
        self.jb:SetOnClickLuaCallback(function ()
            self:OnShowTeamClick();
        end); 
        self.go_Team = self.transform:Find("Teams").gameObject;
        self.heros = {};
        for i = 0,3 do
            local pi = self.transform:Find("Teams/teams/h".. i);
            table.insert( self.heros, pi);
        end
    end

    self.go_star = {};
    self.go_stars = self.transform:Find("stars").gameObject;
    self.go_stars:SetActive(true);

    for i = 0,4 do
        local img = self.transform:Find("stars/star ("..i..")"):GetComponent("Image");
        table.insert( self.go_star, img);
    end
    
    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.go_head=self.transform:Find("Head").gameObject;
    self.Duanwei = self.transform:Find("rankbg/duanwei"):GetComponent("Image");

    return self; 
end

function PvpRealtimeRankItem:OnShowTeamClick() 
    self.go_Team:SetActive(not self.go_Team.activeSelf);
    if self.onTeamClick then
        self.onTeamClick(self.go_Team.activeSelf)
    end 
    self.go_head:SetActive(not self.go_Team.activeSelf);
end

function PvpRealtimeRankItem:RefeshTeamInfo(teams)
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



function PvpRealtimeRankItem:SetItem(item,idx)
   
    self.name.text=item.uname;
    self.lv.text=item.lv;
    self.score.text=item.score;



    --获取当前头像框
    self.HandBlankID = item.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    
    --获取当前头像
    self.HandID = item.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]


            
    --获取当前称号
    local hid = item.title
    if hid == nil then
        self.title.text = GetUITransTex(10086);
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.title.text = questJo.name;
    end




    self.rank.text=idx;

end

function PvpRealtimeRankItem:SetRank(rankno, rank)

    self.rank.text = tostring(rankno);

    --前10名
    local idx=rankno;
    if idx>0 and idx<=1 then
        self.Duanwei.sprite = DD.SkillAtlas["pvptop_1"]
    elseif idx<=5 then
        self.Duanwei.sprite = DD.SkillAtlas["pvptop_5"]
    elseif idx<=10 then
        self.Duanwei.sprite = DD.SkillAtlas["pvptop_10"]
    else
    --10名以后的段位
        local rankid=rank;
        self.Duanwei.sprite = DD.SkillAtlas["pvprank_0"..rankid];
    end
    self.Duanwei:SetNativeSize();

end

function PvpRealtimeRankItem:SetItem( info,  rankno,  isme, showTeam )

    self.PVPRankInfo = info;
    self.name.text = info.nickname;
    
    if isme then
        self.lv.text =  GBIns:getLv();
        self.name.text = GBIns:getUserName();
    else
        self.lv.text =  info.lv;
    end



    --获取当前头像框
    self.HandBlankID = info.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    
    --获取当前头像
    self.HandID = info.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    if questJo~= nil then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
    end


            
    --获取当前称号
    local hid = info.title
    if hid == nil then
        self.title.text = GetUITransTex(10086);
    else
        local questJo = PortraitConfig.instance():getCfgWithId(hid)
        self.title.text = questJo.name;
    end
    



    self:SetRank(rankno, info.rank)

    --霸主段位
    if info.rank == 1 then
    
        self.go_stars:SetActive(false);
        self.score.gameObject:SetActive(true);
        self.score.text = info.bscore;
    
    else
    
        self.score.gameObject:SetActive(false);
        self.go_stars:SetActive(true);
        for i = 1,#self.go_star do
           self.go_star[i].sprite=DD.SkillAtlas["pvpstar1"];
        end
        for i = 1,info.rstar do
            self.go_star[i].sprite=DD.SkillAtlas["pvpstar2"];
        end
    end

    if self.jb ~= nil then
        --刷新编队信息
        self:RefeshTeamInfo(info.heros);
    end
    if self.go_Team then
        self.go_Team:SetActive(showTeam)
    end
end

function PvpRealtimeRankItem:InRank( b)

    self.rank.gameObject:SetActive(b);
    if not b then

        self.name.text = GBIns:getUserName();
        self.lv.text = "LV-" .. GBIns:getLv();
        self.score.text = GBIns.pvp.bscore;

        self.score.gameObject:SetActive(false);
        self.go_stars:SetActive(true);
        for i = 1,#self.go_star do
            self.go_star[i].sprite=DD.SkillAtlas["pvpstar1"];
        end

        self.Duanwei.sprite = DD.SkillAtlas["pvprank_04"];
        self.Duanwei:SetNativeSize();
    end
end

function PvpRealtimeRankItem:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
    	
    end
    if not(bool) then
        
    end
end


return PvpRealtimeRankItem
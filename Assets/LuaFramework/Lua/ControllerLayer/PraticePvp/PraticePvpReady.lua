local PraticePvpReady = {
}

PraticePvpReady.__index = PraticePvpReady;
local BattleData = require "Scenes.BattleScene.BattleData"

local PvpVsInfo = import(".PvpVsInfo")
local UnitDic = require "Config.UnitConfig"

function PraticePvpReady:New(Transform,onMaketeamClick)
    local self = {}; 
    setmetatable(self, PraticePvpReady); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.btn = self.transform:Find("startBtn"):GetComponent("JButton");
    self.btn:SetOnClickLuaCallback(function (_jb)
        self:OnStartClick();
    end);

    self.btn2 = self.transform:Find("autoBtn"):GetComponent("JButton");
    self.btn2:SetOnClickLuaCallback(function (_jb)
        self:OnAutoClick();
    end);

    self.btn3 = self.transform:Find("backBtn"):GetComponent("JButton");
    self.btn3:SetOnClickLuaCallback(function (_jb)
        self:Show(false);
    end);

    self.isAuto=false;
    self.autoTxt=self.transform:Find("autoBtn/title"):GetComponent("Text") ;
    self:SetAutoBtn();

    local goL=self.transform:Find("Linfo").gameObject;
    self.pvpVsInfoL=PvpVsInfo:New(goL.transform);

    local goR=self.transform:Find("Rinfo").gameObject;
    self.pvpVsInfoR=PvpVsInfo:New(goR.transform);


    self.teambtn = self.transform:Find("TeamBtn"):GetComponent("JButton");
    self.teambtn:SetOnClickLuaCallback(function (_jb)
        onMaketeamClick();
    end);

    self.Item=nil;
    self.isRev=false;

    return self; 
end


function PraticePvpReady:Show(b,isRev,item,myscore)
    self.gameObject:SetActive(b);
    self.isRev=isRev;
    if b then
        self.Item=item;
        self.pvpVsInfoR:SetItem(item,false);


        --我方信息
        self:RefeshMyTeam(myscore);

        --返回键注册
        DD:AddBackBtn(function (  )
            self:OnCloseClick();
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function PraticePvpReady:RefeshMyTeam(myscore)

    --我方信息
    local info={};
    info.name=GBIns.nickname;
    info.lv=GBIns.lv;
    info.score=myscore;
    info.fhead=GBIns.fhead;
    info.head=GBIns.head;
    info.title=GBIns.title;

    --队伍等级
    --礼装
    local totalDressLv=0;
    --队伍
    local totalTeamLv=0;
    local teamid = GBIns.cur_team;
    local team = GBIns:getCurTeam()
    for i = 1, 4 do
        local unitjo = UnitDic.instance():getCfgWithId(team[i])
        local hero = GBIns:getHeroById(team[i])
        local lv = 0
        if hero ~= nil then
            lv = hero.lv;
            local EDressID = hero["did" .. teamid];
            if EDressID ~= nil then
                local dress = GBIns:getDressById(EDressID);
                totalDressLv=totalDressLv+dress.lv;
            end
        end
        totalTeamLv=totalTeamLv+lv;
    end
    local tlv=math.ceil(( totalDressLv*0.3+  totalTeamLv*0.7 )*0.25);
    info.tlv=tlv;
    self.pvpVsInfoL:SetItem(info,true);

end


function PraticePvpReady:OnStartClick()
    local asyn_pms={};


    if self.isRev then
        asyn_pms.target=self.Item.winner;
        asyn_pms.rev_id=self.Item.rev_id;
    else    
        asyn_pms.target=self.Item.id;
    end

    asyn_pms.hand=1;
    if self.isAuto then
        asyn_pms.hand=0;
    end

    local teamIdx = GBIns.cur_team

    GBIns:startBattle(
        teamIdx,
        4,
        function(data)
            -- body
            BattleSceneFrom = "pvecontroller" .. "|" .. 4
            BattleData.pms = data
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function()
            -- body
        end,asyn_pms
    );
end

function PraticePvpReady:OnAutoClick()
    if self.isAuto then
        self.isAuto=false;
    else
        self.isAuto=true;
    end
    self:SetAutoBtn();
end
function PraticePvpReady:SetAutoBtn()
    if self.isAuto then
        self.autoTxt.text=GetUITransTex(10569);
    else
        self.autoTxt.text=GetUITransTex(10570);
    end
end


return PraticePvpReady
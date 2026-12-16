local BossBattle = {
}

BossBattle.__index = BossBattle;

local BossItem=require "ControllerLayer.BossBattle.BossItem";

local EventDispatcher = require("Common.EventDispatcher")
function BossBattle:New(go,onclick,onInviteClick,onHelpClick,onRankClick,onRewardClick,onShopClick)
    local self = {}; 
    setmetatable(self, BossBattle); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;



    local tr=self.transform;

    self.BossItems={};
    for i=1,3 do
        local bItemGo=self.transform:Find("Boss3/BossItem"..i).gameObject;
        bItemGo:SetActive(false);
        local bi=BossItem:New(bItemGo,function ( info )
            --开始挑战
            onclick(info)
        end,function (idx )
            --点击居中
            self.indexMid=idx;
            self:refeshBossInfo();
        end)
        table.insert(self.BossItems,bi)    
    end

    local bItem1Go=self.transform:Find("Boss1/BossItem1").gameObject;
    self.BossItemOne=BossItem:New(bItem1Go,function ( info )
        --开始挑战
        onclick(info)
    end,function (idx )
        --点击居中
        self.indexMid=idx;
        self:refeshBossInfo();
    end)

    self.go_boss3=self.transform:Find("Boss3").gameObject;
    self.go_boss1=self.transform:Find("Boss1").gameObject;
    self.go_arrow=self.transform:Find("arrow").gameObject;


    self.bossNow=nil;--当前的boss

    self.difficult=0;

    self.transform:Find("BtnHard"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:OnHardClick();
    end);

    self.go_normal=self.transform:Find("BtnHard/normal").gameObject;
    self.go_hard=self.transform:Find("BtnHard/hard").gameObject;
    self.go_hell=self.transform:Find("BtnHard/hell").gameObject;

    self.transform:Find("BtnShop"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onShopClick()
    end);

    self.transform:Find("helpBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onInviteClick(self.bossNow.info.id)
    end);

    self.transform:Find("helplistBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onHelpClick()
    end);

    self.transform:Find("BtnRank"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onRankClick()
    end);

    self.transform:Find("BtnReward"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onRewardClick()
    end);

    self.indexMid=1;
    self.transform:Find("arrow/ArrowL"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onClickDir(1)
    end);

    self.transform:Find("arrow/ArrowR"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onClickDir(2)
    end);

    self.redPoint_reward=self.transform:Find("BtnReward/redPoint").gameObject
    self.redPoint_reward:SetActive(false);
    self.redPoint_help=self.transform:Find("helplistBtn/redPoint").gameObject
    self.redPoint_help:SetActive(false);

    self.gameObject:SetActive(false);

    self.listeners = {}
    --boss死亡发现者消息
    table.insert(self.listeners, EventDispatcher.instance():addEvent("onBossFindRews", handler(self, self.onBossFindRews)))
    --boss自选邀请
    table.insert(self.listeners, EventDispatcher.instance():addEvent("onBossHelp", handler(self, self.onBossHelp)))


    return self;
end

function BossBattle:destroy()
    for i, v in ipairs(self.listeners) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end


function BossBattle:onClickDir(dir)
    --往左
    if dir==1 then
        self.indexMid=self.indexMid-1;
        if self.indexMid<1 then
            self.indexMid=#self.Infos;
        end
    end

    --往右
    if dir==2 then
        self.indexMid=self.indexMid+1;
        if self.indexMid>#self.Infos then
            self.indexMid=1;
        end
    end

    self:refeshBossInfo()

end

function BossBattle:refeshBossInfo()
    if #self.Infos==1 then
        self.go_boss1:SetActive(true);
        self.go_boss3:SetActive(false);
        self.BossItemOne:SetInfo(self.Infos[1],1)
        self.bossNow=self.BossItemOne;
        self.go_arrow:SetActive(false);
    else
        self.go_boss1:SetActive(false);
        self.go_boss3:SetActive(true);
        self.go_arrow:SetActive(true);
        for i=1,3 do
            self.BossItems[i].gameObject:SetActive(false);
        end

        local maxNum=#self.Infos;
        if maxNum>3 then
            maxNum=3;
        end

        for i=self.indexMid,self.indexMid+2 do

            local idx=i;
            if idx> #self.Infos  then
                idx=idx-#self.Infos;
            end

            self.BossItems[i-self.indexMid+1].gameObject:SetActive(true);
            self.BossItems[i-self.indexMid+1]:SetInfo(self.Infos[idx],idx)
        end
        self.bossNow= self.BossItems[1];
    end

    self:SetHard(self.bossNow.info.difficult)

    self:RefeshRedPoint();

end


function BossBattle:onBossHelp()
    GBIns.isHaveNewBossHelp=true;
    self:RefeshRedPoint()
end

function BossBattle:onBossFindRews()
    GBIns.isHaveNewBossReward=true;
    self:RefeshRedPoint()
end

function BossBattle:RefeshRedPoint()
    self.redPoint_reward:SetActive(GBIns.isHaveNewBossReward or GBIns:IsHaveUnGetBossQuest());
    self.redPoint_help:SetActive(GBIns.isHaveNewBossHelp);
end

--设置
function BossBattle:OnHardClick()

    if self.bossNow.info.battle_count>0 then
        PopBox:ShowPopID(20221);
        return;
    end


    self.difficult=self.difficult+1;

    if self.difficult>3 then
        self.difficult=1;
    end


    self:SetHard(self.difficult)
end
--设置
function BossBattle:SetHard(dif)

    if dif==0 then
        dif=1;
    end

    self.go_normal:SetActive(false);
    self.go_hard:SetActive(false);
    self.go_hell:SetActive(false);
    if dif==1 then
        self.go_normal:SetActive(true);
    end
    if dif==2  then
        self.go_hard:SetActive(true);
    end
    if dif==3  then
        self.go_hell:SetActive(true);
    end
    self.difficult=dif
    self.bossNow:ChangeDifficult(self.difficult)
end

--设置
function BossBattle:Show(b,infos)
    self.gameObject:SetActive(b);
    if b then

        if infos==nil then
            return;
        end
        self.Infos=infos;
        self.indexMid=1;
        self:refeshBossInfo();

        self.difficult=self.bossNow.info.difficult;
        self:SetHard(self.difficult);

    end

end




return BossBattle
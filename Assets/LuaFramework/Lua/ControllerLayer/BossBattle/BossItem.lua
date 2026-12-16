local BossItem = {
}

BossItem.__index = BossItem;

local StageDic = require "Config.StageConfig"
local UnitDic = require "Config.UnitConfig"
local EventDispatcher = require("Common.EventDispatcher")
local GConfig = require("Config.data.GameConfig")

function BossItem:New(go,onBattleclick,onSelfclick)
    local self = {}; 
    setmetatable(self, BossItem); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    self.idx=1;

    local tr=self.transform;


    self.name = self.transform:Find("Name"):GetComponent("Text")
    self.time = self.transform:Find("time"):GetComponent("Text")
    self.lv = self.transform:Find("lv"):GetComponent("Text")
    self.hp = self.transform:Find("hp"):GetComponent("Text")
    self.users = self.transform:Find("users"):GetComponent("Text")
    self.hpImg = self.transform:Find("hpCover"):GetComponent("Image")
    self.head = self.transform:Find("head/img"):GetComponent("Image")

    self.info=nil;

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onBattleclick(self)--两个作用
        onSelfclick(self.idx)
    end);

    self.transform:Find("battleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onBattleclick(self)
    end);


    self.bgs={}
     for i=1,4 do
        local bg={}
        for j=1,3 do
            local go=self.transform:Find(string.format("bg%d_%d",i,j)).gameObject;
            table.insert( bg,go )
        end
        table.insert( self.bgs,bg );
     end

     self.UnitDic = UnitDic.instance()
     self.StageDic = StageDic.instance()


     self.timeIcon=self.transform:Find("timeIcon").gameObject;

     local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
     ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self;
end


--刷新
function BossItem:onUpdate( )
    self:RefeshLeftTime( );
end


function BossItem:RefeshLeftTime()

    if self.starttime==nil or self.starttime==0 then
        return
    end

    local bt = GBIns:GetServerTime() -  self.starttime;
    local leftTime = self.bossAllTime-bt;

    if leftTime <= 0 then
        leftTime = 0
        self.time.text =GetUITransTex(11014)
        --重新拉取一下

        EventDispatcher.instance():dispatchEvent("RefeshBossInfo")

        self.starttime=0;
    else
        self.time.text = timestampToDate(leftTime)
    end

end

--设置
function BossItem:SetInfo(info,idx)

    self.info=info;

    self.idx=idx;

    self.bossAllTime=GConfig.sboss_resettime;

    --local id=info.id --唯一id
    local difficult=info.difficult --boss难度
    --local uid=info.uid --用户id
    --local die=info.die --四否死了
    --local style=info.style --boss风格
    local stageid=info.stage_id --关卡id

    self.starttime=info.boss_time;

    local sjo = self.StageDic:getCfgWithId(stageid)
    local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
    local sid=bossjo.sid;

    local bossMaxHp=info.max_hp;

    self:ChangeDifficult(difficult)

    self.name.text = bossjo.name

    
    self.lv.text ="Lv " .. info.boss_lv
    self.hp.text = "HP:".. info.boss_hp
    self.users.text =GetUITransTex(10986) ..":".. info.battle_count.."/"..GConfig.sboss_atktimes;

    self.hpImg.fillAmount=info.boss_hp/bossMaxHp;

    --self.head.sprite =DD.HeroAtlas:get_Item("min_30001");


    if self.starttime==0 then
        self.timeIcon:SetActive(false);
        self.time.gameObject:SetActive(false);
    else
        self.timeIcon:SetActive(true);
        self.time.gameObject:SetActive(true);
        self:RefeshLeftTime( );
    end
end

--设置
function BossItem:ChangeDifficult(dif)
    self.info.difficult=dif;

    for i=1,4 do
        for j=1,3 do
            self.bgs[i][j]:SetActive(false)
        end
    end

    if dif==0 then
        dif=1 
    end
    for i=1,4 do
        self.bgs[i][dif]:SetActive(true)
    end
end

return BossItem
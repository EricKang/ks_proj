local BossRecordItem = {
}

BossRecordItem.__index = BossRecordItem;
local StageDic = require "Config.StageConfig"
local UnitDic = require "Config.UnitConfig"
local GConfig = require("Config.data.GameConfig")

function BossRecordItem:New(go,onbattleclick,oninfoclick)
    local self = {}; 
    setmetatable(self, BossRecordItem); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;



    local tr=self.transform;

    self.img_help= self.transform:Find("battleBtn/help"):GetComponent("Image");
    self.from=self.transform:Find("battleBtn/help/from"):GetComponent("Text");

    self.name = self.transform:Find("Name"):GetComponent("Text")
    self.lv = self.transform:Find("Lv/lv"):GetComponent("Text")
    self.time=self.transform:Find("Time"):GetComponent("Text");
    self.difficult=self.transform:Find("Type"):GetComponent("Text");
    self.cost=self.transform:Find("battleBtn/bp"):GetComponent("Text");
    self.cost_icon=self.transform:Find("battleBtn/icon"):GetComponent("Image");
    self.cost_icon.sprite=DD.SkillAtlas:get_Item("BPpt");

    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")


    self.hpCover= self.transform:Find("hp"):GetComponent("Image")
    self.hp= self.transform:Find("hpleft"):GetComponent("Text")
    self.hpper= self.transform:Find("hpper"):GetComponent("Text")

    self.go_fail1= self.transform:Find("cant1").gameObject;
    self.go_fail2= self.transform:Find("cant2").gameObject;
    self.go_failType1= self.transform:Find("cant1/type1").gameObject;
    self.go_failType2= self.transform:Find("cant1/type2").gameObject;

    self.tex_btn=self.transform:Find("battleBtn/title"):GetComponent("Text")

    self.info=nil;
    self.transform:Find("battleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        onbattleclick(self.info)
    end);


    self.transform:Find("infoBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        --查看信息
        oninfoclick(self.info);
    end);

    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()

    self.isKill=false;

    local update=self.gameObject:GetComponent(typeof(LuaFramework.LuaDelegateBehavior))
    if update~=nil then
        --destroy(update);
        GameObject.Destroy(update,0.3)
    end
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self;
end


--刷新
function BossRecordItem:onUpdate( )
    --if not self.isKill then
    self:RefeshLeftTime( );
    --end
end


function BossRecordItem:RefeshLeftTime()

    if self.isKill then
        self.time.text = "";
        return
    end

    if self.starttime==nil or self.starttime==0 then
        self.time.text =GetUITransTex(11017)
        return
    end

    local bt = GBIns:GetServerTime() -  self.starttime;
    local leftTime = self.bossAllTime-bt;

    if leftTime <= 0 then
        leftTime = 0
        self.time.text =GetUITransTex(11017)
        self.starttime=0;

        --已超时
        if not self.go_failType2.activeSelf then
            self.go_fail1:SetActive(true);
            self.go_fail2:SetActive(true);
            self.go_failType1:SetActive(true);
        end

    else    
        self.time.text =GetUITransTex(11016)..  timestampToDate(leftTime) --挑战时间
    end

end


function BossRecordItem:Show(b)
    self.gameObject:SetActive(b);
end

function BossRecordItem:RefeshCost(style)


    local needBp=1;
    if style==2 then
        needBp=2;
    elseif style==3 then
        needBp=3;
    end

    local is_battle=self.info.is_battle;

    --是否可以优惠
    local is_cheep=0;
    if is_battle==0 and self.info.help_type>0 then
        is_cheep=1;
    end
    if is_cheep==1 then
        needBp=needBp-1;
    end

    self.cost.text="BP -"..needBp;
end

--设置
function BossRecordItem:SetInfo(info,style,idx)

    if idx==1 then
        self.tex_btn.text=GetUITransTex(11010);
    else
        self.tex_btn.text=GetUITransTex(10406);
    end

    self.bossAllTime=GConfig.sboss_resettime ;
    self.starttime=info.boss_time --挑战时间
    
    local stageid=info.stage_id --关卡id
    local id=info.id --求助id
    local difficult=info.difficult --boss难度
    local uid=info.uid --用户id
    local opt_uid=info.opt_uid --自选的用户ID
    
    local type=info.help_type --求助类型
    local boss_id=info.boss_id; --bossid
    local help_time=info.help_time --求助时间戳

    local hp=info.boss_hp--boss剩余血量
    if hp<0 then
        hp=0;
    end



    

    if stageid== nil then
        stageid=30001
    end
    local sjo = self.StageDic:getCfgWithId(stageid)
    local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
    local sid=bossjo.sid;
    local bossMaxHp=info.max_hp;

    
    self.go_fail1:SetActive(false);
    self.go_fail2:SetActive(false);
    self.go_failType1:SetActive(false);
    self.go_failType2:SetActive(false);

    --已击杀
    if hp<=0 then
        self.isKill=true;
        self.time.text = "";
        self.go_fail1:SetActive(true);
        self.go_fail2:SetActive(true);
        self.go_failType2:SetActive(true);
    end

    if difficult==0 or difficult==1 then
        self.difficult.text=GetUITransTex(10982)
    elseif difficult==2 then
        self.difficult.text=GetUITransTex(10983)
    elseif  difficult==3 then
        self.difficult.text=GetUITransTex(10984)
    end

    if type==1 then
        --好友
        self.img_help.gameObject:SetActive(true);
        self.img_help.color=Color(255/255,243/255,71/255);
        self.from.text=GetUITransTex(11001);
    elseif type==2 then
        --工会
        self.img_help.gameObject:SetActive(true);
        self.img_help.color=Color(254/255,102/255,113/255);
        self.from.text=GetUITransTex(11002);
    elseif type==3 then
        --自选
        self.img_help.gameObject:SetActive(true);
        self.img_help.color=Color(0/255,195/255,255/255);
        self.from.text=GetUITransTex(11000);
    else
        --所有
        self.img_help.gameObject:SetActive(false);
    end


    self.name.text = info.uname --所有着名称
    self.lv.text ="Lv " .. info.boss_lv  --boss_lv

    self.hpCover.fillAmount = hp/bossMaxHp --boss血量
    self.hp.text ="BOSS HP:" .. hp

    self.hpper.text=""..math.ceil(hp/bossMaxHp*100).."%"

    self.HandIcon.sprite=DD.HeroAtlas:get_Item("min_"..sid);

    self.info=info;

    if self.starttime==nil or self.starttime==0 then
        self.time.text =""
        --已超时
        if not self.go_failType2.activeSelf then
            self.go_fail1:SetActive(true);
            self.go_fail2:SetActive(true);
            self.go_failType1:SetActive(true);
        end
    end

    self:RefeshLeftTime( );
    self:RefeshCost(style);

    if self.isKill then
        self.time.text = "";
    end

end

return BossRecordItem
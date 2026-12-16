local BossBattleControllerLayer = {}

BossBattleControllerLayer.__index = BossBattleControllerLayer

local GBLua = require "Entity.GBLua"
local GConfig = require("Config.data.GameConfig")
local LuaResManager = require("Utils.LuaResManager")

local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local BossBattle =import(".BossBattle/BossBattle");
local BossReady =import(".BossBattle/BossReady");
local BossInvite =import(".BossBattle/BossInviteController");
local BossRecord =import(".BossBattle/BossRecord");
local BossRank =import(".BossBattle/BossRank");
local BossReward =import(".BossBattle/BossReward");
local BossConfirmBox =import(".BossBattle/BossConfirmBox");
local BossBuyBox =import(".BossBattle/BossBuyBox");
local BossShopPage=require "ControllerLayer.BossBattle.BossShopPage";

local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")


local EventDispatcher = require("Common.EventDispatcher")

local ActiveConfig = import("Config.ActiveConfig")
local BattleData = require "Scenes.BattleScene.BattleData"

local StageDic = require "Config.StageConfig"
local UnitDic = require "Config.UnitConfig"

local ItemDic = require "Config.ItemDic"

function BossBattleControllerLayer:New(parentTransform, onfinished, onAllfinish,binfo,jumpIdx)
    local self = {}

    setmetatable(self, BossBattleControllerLayer)
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.isReady=isReady;

    self.jumpIdx=jumpIdx;

    LuaResManager:loadRes(
        "BossBattle",
        "BossBattleController",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end
    )

    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()
    
    --标题栏货币
    self.Cur = CurControllerLayer:New(GameObject.Instantiate(DD.Cur),self.transform:Find("title"),
    function ()
        self.Cur:RefeshTitle()
        self.gameObject:SetActive(true)
    end,function ()
        self:onBackHomeBtnClick()
    end,{2,32},5,function (  )
        self.gameObject:SetActive(false)
    end)

    self.backBtn = self.transform:Find("title/backBtn"):GetComponent("JButton");
    self.backBtn:SetOnClickLuaCallback(function ()
        self:onBackBtnClick()
    end);

    local backHomeBtn =  self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onBackHomeBtnClick()
    end);


    self.bossRecord=BossRecord:New(self.transform:Find("Record").gameObject,function (info )
        --点击对战
        
        local boss_pms={};
        boss_pms.boss_id=info.boss_id;
        boss_pms.diff=info.difficult;
        boss_pms.style=self.bossReady.battleType;
        boss_pms.help_type=info.help_type;
        boss_pms.is_battle=info.is_battle;

        self.bossFrom=self.bossRecord.NowSelectTagIndex
        self:CheckBattle(boss_pms);

    end);

    self.bossInvite=BossInvite:New(self.transform);

    self.bossBuy=BossBuyBox:New(self.transform,function ( num )
        self:BuyEnergy(num);
    end);
    
    self.bossReady=BossReady:New(self.transform:Find("Ready").gameObject,self,function ()

        local pms={};
        pms.price=( math.floor(self.bossInfo.buy_energy  / 20) + 1 )* 10;
        pms.maxBuyNum=( math.floor(self.bossInfo.buy_energy  / 20) + 1 )*20-self.bossInfo.buy_energy;

        self.bossBuy:Show(true,pms);
    end,function ( style )
        self.bossRecord:RefeshCost(style);
    end);

    self.bossRank=BossRank:New(self.transform:Find("Rank").gameObject);
    
    self.bossReward=BossReward:New(self.transform:Find("Reward").gameObject,function (  )
        self.bossBattle:RefeshRedPoint();
    end,self);

    self.bossConfirmBox=BossConfirmBox:New(self.transform:Find("ConfirmBox").gameObject);


    self.bossBattle=BossBattle:New(self.transform:Find("Battle").gameObject,function ( data )
        --点击战斗

        local boss_pms={};

        

        boss_pms.boss_id=data.info.id;

        if data.info.difficult==0 then
            boss_pms.diff=1;
        else
            boss_pms.diff=data.info.difficult;
        end
        boss_pms.style=self.bossReady.battleType;
        boss_pms.help_type=0;
        boss_pms.is_battle=1;
    
        self.bossFrom=0;
        self:CheckBattle(boss_pms);


    end,function (bossId)
        --点击邀请

        --没有打的时候不让邀请
        if self.bossBattle.bossNow.info.battle_count<=0 then
            PopBox:ShowPopID(20215);
        else

           
            --重新拉去一次boss的信息
            GBIns:getBossInfo(bossId,function (bossInfo)

                --是否超时了
                local isOverTime=false;
                if bossInfo.boss_time>0 then
                    local bt = GBIns:GetServerTime() -  bossInfo.boss_time;
                    local leftTime = GConfig.sboss_resettime-bt;
                    if leftTime<=0 then
                        isOverTime=true;
                    end
                end

                --boss已经死了
                if bossInfo.die==1 then
                    PopBox:ShowPopID(20216);
                elseif isOverTime then
                    PopBox:ShowPopID(20217);
                else
                    self.bossInvite:Show(true,bossInfo);
                end

            end, function (  )
                
            end)

            


        end

    end,function (  )
        --查看列表
        GBIns:getBossHelpList(function ( data )
            self.bossBattle:Show(false);
            self.bossRecord:Show(true,data,self.bossReady.battleType);
            self.bossReady:SetPos(2);
            self.bossReady:Show(true);
            

            --返回键注册
            DD:AddBackBtn(function (  )
                --删除一个返回键
                DD:DelOneBackBtn()
                self:ShowBattleInfo()
            end);

            self.backBtn:SetOnClickLuaCallback(function ()
                --删除一个返回键
                DD:DelOneBackBtn()
                self:ShowBattleInfo();
            end);


        end, function (  )
            self:ShowBattleInfo();
        end)
    end,function (  )
        --点击排行
        GBIns:getRanking(function ( data )
            
            self.bossRank:Show(true,data);

        end, function (  )
            self:ShowBattleInfo();
        end)
    end,function (  )
        self.bossReward:Show(true);
    end,function(  )
        --点击商店
        self.bossShopPage:SetActive(true);
    end);

    self.bossShopPage=BossShopPage:New(self.transform:Find("shopPage"),self);
    self.bossShopPage:SetActive(false)

    self.bossInfo=nil;


    self.refeshBossInfoHandler = EventDispatcher.instance():addEvent("RefeshBossInfo",handler(self, self.onRefeshBossInfo))

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))


    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform,"RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(function ()
        self:onRuleBtnClick()
    end);

    self:SetInfo(binfo);
    self:Show(true);

    return self
end

--显示系统规则
function BossBattleControllerLayer:onRuleBtnClick()
    local RuleBox = RuleBoxLayer:New(getRootPos(), 19)
end


function BossBattleControllerLayer:BuyEnergy(num)

    local useNum=(( math.floor(self.bossInfo.buy_energy  / 20) + 1 )* 10)*num;

    local name1=ItemDic.instance():getItemCfgWithId(2).name;
    local name2=ItemDic.instance():getItemCfgWithId(215).name;

    PopTalkBox:ShowContentWithIdAndItemifno4(
        10014,
        useNum,
        name1,
        num,
        name2,
        function()
            local haveNum=GBIns:getItemCountById(2);
            if useNum>haveNum then
                PopBox:ShowPopID(20218);
            else

                GBIns:buyEnergy(num,function (data)
                    self.bossInfo.buy_energy=data.buy_energy;
                    self.bossInfo.energy=data.energy;
                    self.bossInfo.energy_time=data.energy_time;
                    self.bossReady:RefeshBp();
                    PopBox:ShowPopID(20219);
                end,function (  )
                    
                end)
            end
        end
    )

end

function BossBattleControllerLayer:CheckBattle(boss_pms)

    local needBp=1;

    local is_battle=boss_pms.is_battle;

    local style=boss_pms.style;
    if style==2 then
        needBp=2;
    elseif style==3 then
        needBp=3;
    end

    --是否可以优惠
    local is_cheep=0;
    if is_battle==0 and boss_pms.help_type>0 then
        is_cheep=1;
    end
    if is_cheep==1 then
        needBp=needBp-1;
    end


    if self.bossReady:getBp( )<needBp then
        PopBox:ShowPopID(20220);

        --显示购买
        local pms={};
        pms.price=( math.floor(self.bossInfo.buy_energy  / 20) + 1 )* 10;
        pms.maxBuyNum=( math.floor(self.bossInfo.buy_energy  / 20) + 1 )*20-self.bossInfo.buy_energy;
        self.bossBuy:Show(true,pms);

        return 
    end
    


    --重新拉去一次boss的信息
    GBIns:getBossInfo(boss_pms.boss_id,function (bossInfo)


        --是否超时了
        local isOverTime=false;
        if bossInfo.boss_time>0 then
            local bt = GBIns:GetServerTime() -  bossInfo.boss_time;
            local leftTime = GConfig.sboss_resettime-bt;
            if leftTime<=0 then
                isOverTime=true;
            end
        end

        --boss已经死了
        if bossInfo.die==1 then
            PopBox:ShowPopID(20216);
        elseif isOverTime then
            PopBox:ShowPopID(20217);
        else
            local sjo = self.StageDic:getCfgWithId(bossInfo.stage_id)
            local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
            local b_info={};
            b_info.style=style;
            b_info.boss_lv=bossInfo.boss_lv;
            b_info.diff=boss_pms.diff;
            b_info.boss_name=bossjo.name;
            b_info.boss_hp=bossInfo.boss_hp;
            b_info.boss_Maxhp=bossInfo.max_hp;
            b_info.cost_bp=needBp;

            self.bossConfirmBox:Show(true,b_info,function (  )

                --传参给再次战斗
                BattleData.boss_id=boss_pms.boss_id;
                BattleData.boss_pms=boss_pms;

                GBIns:startBattle(
                    GBIns.cur_team,
                    bossInfo.stage_id,
                    function(data)
                        -- body
                        BattleSceneFrom = "bossbattle" .. "|" .. self.bossFrom
                        BattleData.pms = data
                        SwitchToScene("BattleScene") --跳转到战斗场景
                    end,
                    function()
                        -- body
                    end,nil,boss_pms
                );
            end)
        end

    end, function (  )
        
    end)

end

function BossBattleControllerLayer:ShowJump(idx)




   self.bossBattle:Show(false);
   self.bossRecord:OnJump(idx,self.bossReady.battleType);
   self.bossReady:SetPos(2);
   self.bossReady:Show(true);
   
   --返回键注册
   DD:AddBackBtn(function (  )
       --删除一个返回键
       DD:DelOneBackBtn()
       self:ShowBattleInfo()
   end);

   self.backBtn:SetOnClickLuaCallback(function ()
       --删除一个返回键
       DD:DelOneBackBtn()
       self:ShowBattleInfo();
   end);

end

function BossBattleControllerLayer:SetInfo(info)
   

    if info==nil then
        self:ShowBattleInfo()
    else

        self.bossInfo=info.info;
        self.bossRecord:Show(false);
        self.bossBattle:Show(true,info.boss);
        self.bossReady:SetPos(1);
        self.bossReady:Show(true);
        GBIns.boss_score=self.bossInfo.score

    end

    self.backBtn:SetOnClickLuaCallback(function ()
        self:onBackBtnClick()
    end);
end

function BossBattleControllerLayer:ShowBattleInfo()
    GBIns:getInfo(function (data)
        local info=data;
        self:SetInfo(info);

        if self.jumpIdx ==0 then
            self.jumpIdx=nil;
        end

        if self.jumpIdx~= nil then
            self:ShowJump(self.jumpIdx)
            self.jumpIdx=nil;
        end
    end,function (  )
        
    end)
end

function BossBattleControllerLayer:onRefeshBossInfo()
    
    GBIns:getInfo(function (data)
        local info=data;
        self.bossInfo=info.info;
        self.bossBattle:Show(true,info.boss);
        self.bossReady:RefeshBp();
    end,function (  )
        
    end)
end


function BossBattleControllerLayer:onBackBtnClick()
    self:Show(false)
    self.bossBattle:destroy();
    destroy(self.gameObject)
    self:onfinished()
end

function BossBattleControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    self.bossBattle:destroy();
    destroy(self.gameObject)
    self:onAllfinish()
end

function BossBattleControllerLayer:Show(bool)
    self.gameObject:SetActive(bool);

    if bool then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:onBackBtnClick()
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function BossBattleControllerLayer:onDestroy( )
    EventDispatcher.instance():removeEvent(self.refeshBossInfoHandler.ename, self.refeshBossInfoHandler.el)
    self.gameObject = nil
end

return BossBattleControllerLayer
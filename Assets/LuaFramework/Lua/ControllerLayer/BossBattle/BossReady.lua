local AsyncUI = require("Utils.AsyncUI")
local BossReady = {
}

BossReady.__index = BossReady;
local GConfig = require("Config.data.GameConfig")
local TeamControllerLayer = import("ControllerLayer.TeamControllerLayer")
local UnitDic = require "Config.UnitConfig"
local PveHeroItem2 = require("ControllerLayer.Pve.PveHeroItem2")
function BossReady:New(go,bossBattle,buyEnergy,onChangeType)
    local self = {}; 
    setmetatable(self, BossReady); 

    self.gameObject = go;
    self.transform = self.gameObject.transform;

    self.bossBattle=bossBattle;

    local tr=self.transform;

    self.onChangeType=onChangeType;

    --编队
    self.teamBtn = self.transform:Find("Team/teamBtn"):GetComponent("JButton")
    self.teamBtn:SetOnClickLuaCallback(
        function()
            self:OnTeamClick()
        end
    )
    --编队
    self.heros = {}
    for i = 0, 3 do
        table.insert(self.heros, self.transform:Find("Team/teams/h" .. i))
    end

    --剩余挑战次数
    self.energy = self.transform:Find("left/num"):GetComponent("Text")
    self.time = self.transform:Find("left/time"):GetComponent("Text")
    self.energy_icon = self.transform:Find("left/bp"):GetComponent("Image")
    self.energy_icon.sprite=DD.SkillAtlas:get_Item("BPpt");

    self.energy_icon2 = self.transform:Find("BattleType/bpicon"):GetComponent("Image")
    self.energy_icon2.sprite=DD.SkillAtlas:get_Item("BPpt");

    self.use_energy = self.transform:Find("BattleType/useBp"):GetComponent("Text")

    self.tex_teamName = self.transform:Find("Team/teamname"):GetComponent("Text")


    self.transform:Find("left/addBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        -- 购买bp
        buyEnergy();
    end);

    --战斗类型
    self.battleType=1;
    self.go_Types={};
    for i=1,3 do 
        local typeGo=self.transform:Find("BattleType/battleType"..i.."/Background/Checkmark").gameObject;
        table.insert( self.go_Types, typeGo);
        self.transform:Find("BattleType/battleType"..i):GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:ChanegTypeClick(i)
        end);
    end

    self.tr_battleType=self.transform:Find("BattleType"):GetComponent("RectTransform");
    self.tr_team=self.transform:Find("Team"):GetComponent("RectTransform");

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))


    self.gameObject:SetActive(false);
    
    return self
end



function BossReady:RefeshTeamInfo()
    --队伍
    local team = GBIns.cur_team
    self.tex_teamName.text = GBIns.teamnames[team]


    local team = GBIns:getCurTeam()
    for i = 1, 4 do
        local unitjo = UnitDic.instance():getCfgWithId(team[i])
        local hero = GBIns:getHeroById(team[i])
        local lv = 0
        if hero ~= nil then
            lv = hero.lv
        end
        PveHeroItem2:SetItem(self.heros[i], unitjo, lv)
    end
end

function BossReady:ChanegTypeClick(idx)

    for i = 1, #self.go_Types do
        self.go_Types[i]:SetActive(false);
    end

    self.go_Types[idx]:SetActive(true);
    self.battleType=idx;

    self.use_energy.text="-"..self.battleType;

    self.onChangeType(idx);

end

function BossReady:OnTeamClick()
    return AsyncUI.run(function()

    local tl =
        AsyncUI.new(TeamControllerLayer, getRootPos(), function()
            self.bossBattle:Show(true)
            self:RefeshTeamInfo()
        end, function()
            self.bossBattle:onBackHomeBtnClick()
        end, true, false, true)
    self.bossBattle:Show(false)

    end)
end

--
function BossReady:getMaxBp()
    return GConfig.max_bp
end

function BossReady:getBpLeftTime()
    
    --判断是否已满
    if (self.bp >= self:getMaxBp() ) then
        return 0
    end

    local cost_time   = ( GBIns:GetServerTime() - self.bp_time );
    local add_bp  = math.floor(  cost_time / self.bp_resume_time );
    local less_bp =  self:getMaxBp() - self.bp 

    if add_bp >= less_bp then
        return 0
    else
        return self.bp_resume_time - (cost_time - add_bp*self.bp_resume_time)
    end
    
end

function BossReady:getBpNextTime()
    local Time = self:getBpLeftTime();
    return timestampToDateTime(Time)
end

function BossReady:getBp( )

    -- 判断是否已满
    if ( self.bp >= self:getMaxBp( ) ) then
        return self.bp
    end
    
    local cost_time   = ( GBIns:GetServerTime() - self.bp_time );
    local add_bp  = math.floor(  cost_time / self.bp_resume_time );
    local less_bp =  self:getMaxBp() - self.bp 

    local bp = 0;
    if add_bp >= less_bp then

        bp = self:getMaxBp()
    else

        bp = self.bp + add_bp;
    end
    if bp < 0 then
        bp = 0
    end
    return bp
end

function BossReady:RefeshBp(  )

    self.bp=self.bossBattle.bossInfo.energy;
    self.bp_time=self.bossBattle.bossInfo.energy_time;
    self.bp_resume_time=GConfig.max_bp_rectime;

    self:UpdateBp(  );
    
end


function BossReady:UpdateBp(  )

    local time_tex ="";
    if self:getBp( )< self:getMaxBp() then
        local T1 = self:getBpNextTime()
        time_tex = " (" ..T1.Min .. ":" .. T1.Sec..")"
    end
    self.time.text=time_tex;
    self.energy.text=""..self:getBp( ).."/"..self:getMaxBp();
end

--刷新
function BossReady:onUpdate( )
    self:UpdateBp();
end


--设置
function BossReady:Show(b)
    self.gameObject:SetActive(b);
    if b then
        self:RefeshTeamInfo();
        self:ChanegTypeClick(1);
        self:RefeshBp();
    end
end

--设置坐标
function BossReady:SetPos(type)

    if type==1 then
        --战斗
        self.tr_team.anchoredPosition=Vector2(-243,-296);
        self.tr_battleType.anchoredPosition=Vector2(-581,-301);
    else
        --协助列表
        self.tr_team.anchoredPosition=Vector2(-109,-296);
        self.tr_battleType.anchoredPosition=Vector2(-432,-301);
    end
end

return BossReady
local BossRecord = {
}

BossRecord.__index = BossRecord;

local BossRecordItem=require "ControllerLayer.BossBattle.BossRecordItem";
local MenuTagItem = import ("ControllerLayer.MenuTag.MenuTagItem");
local BossAttackList=require "ControllerLayer.BossBattle.BossAttackList";
local BattleData = require "Scenes.BattleScene.BattleData"
local EventDispatcher = require("Common.EventDispatcher")
local StageDic = require "Config.StageConfig"
local UnitDic = require "Config.UnitConfig"
local GConfig = require("Config.data.GameConfig")

function BossRecord:New(go,onclick)
    local self = {}; 
    setmetatable(self, BossRecord); 

    self.Onclick=onclick;
    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_recordItem=self.transform:Find("RecordItem").gameObject;
    self.go_recordItem:SetActive(false);


    self.isCanSelect=false;--是否是可选列表


    local trTag = self.transform:Find("menu/btns/Mask/List")
    local infoTags1 = MenuTagItem:SetItem(trTag:Find("TypeItems1").gameObject)
    local infoTags2 = MenuTagItem:SetItem(trTag:Find("TypeItems2").gameObject)
    local infoTags3 = MenuTagItem:SetItem(trTag:Find("TypeItems3").gameObject)
    infoTags1.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeSelect(1)
        end
    )
    infoTags2.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeSelect(2)
        end
    )
    infoTags3.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeSelect(3)
        end
    )
    self.MenuTags = {}
    table.insert(self.MenuTags, infoTags1)
    table.insert(self.MenuTags, infoTags2)
    table.insert(self.MenuTags, infoTags3)


    self.sortIdx=1;
    self.go_sort=self.transform:Find("Sort").gameObject;
    self.go_sort:SetActive(false);

    self.btn_sort=self.transform:Find("SortBtn"):GetComponent("JButton")
    self.btn_sort:SetOnClickLuaCallback(function ()
        -- 排序
        self.go_sort:SetActive(true);
    end);

    --关闭排序
    self.transform:Find("Sort/Close"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        -- 排序
        self.go_sort:SetActive(false);
    end);

    self.selects={}
    for i=1,3 do
        local select_go=self.transform:Find("Sort/select"..i.."/selected").gameObject;
        table.insert( self.selects, select_go );
        select_go:SetActive(false);

        self.transform:Find("Sort/select"..i):GetComponent("JButton"):SetOnClickLuaCallback(function ()
            -- 排序
            self:OnSelectClick(i);
            self.go_sort:SetActive(false);
        end);

    end

    self.select_tex=self.transform:Find("SortBtn/title"):GetComponent("Text")
    self.select_tex.text=GetUITransTex(11003)

    self.go_redPoint=trTag:Find("TypeItems1/redPoint").gameObject;
    self.go_redPoint:SetActive(false);

    self.gameObject:SetActive(false);

    self.BossAttackList=BossAttackList:New(self.transform:Find("AttackList").gameObject);

    
    self.nextRefeshTime=nil;
    self.refest_CD=self.transform:Find("refeshTime"):GetComponent("Text")
    self.refest_Cover=self.transform:Find("refeshBtn/cover").gameObject;
    self.refestbtn=self.transform:Find("refeshBtn"):GetComponent("JButton");
    self.refestbtn:SetOnClickLuaCallback(function ()
        -- 点击刷新
        local idx=self.NowSelectTagIndex;
        self.NowSelectTagIndex=-1;
        self:MakeSelect(idx)
    end);

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()

    return self;
end

--刷新
function BossRecord:onUpdate( )
    if self.nextRefeshTime~= nil then
        local leftTime=self.nextRefeshTime-GBIns:GetServerTime();
        if leftTime>0 then
            self.refest_CD.text=string.format(GetUITransTex(11012),leftTime);
            self.refest_Cover:SetActive(true);
            self.refestbtn.enabled=false;
        else
            self.refest_CD.text="";
            self.refest_Cover:SetActive(false);
            self.refestbtn.enabled=true;
            self.nextRefeshTime=nil;
        end
    end
end

function BossRecord:GetMaxHp(stage_id,lv,max_hp)
    local stageid=stage_id --关卡id
    if stageid== nil then
        stageid=30001
    end
    local sjo = self.StageDic:getCfgWithId(stageid)
    local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
    local sid=bossjo.sid;
    local bossMaxHp=max_hp;
    return bossMaxHp;
end

function BossRecord:OnSelectClick(idx)

    self.sortIdx=idx;

    for i=1,3 do
        self.selects[i]:SetActive(false);
    end
    self.selects[idx]:SetActive(true);

    local list=self.DataList;
    if idx==1 then
        self.select_tex.text=GetUITransTex(11003)
        table.sort(
            list,
            function(a, b)

                if a.help_type== b.help_type then
                    return a.boss_hp/self:GetMaxHp(a.stage_id,a.boss_lv,a.max_hp) < b.boss_hp/self:GetMaxHp(b.stage_id,b.boss_lv,b.max_hp)
                else
                    return a.help_type> b.help_type 
                end
            end
        )
    elseif idx==2 then
        self.select_tex.text=GetUITransTex(11004)
        table.sort(
            list,
            function(a, b)
                if a.help_type== b.help_type then
                    return a.boss_time < b.boss_time
                else
                    return a.help_type> b.help_type 
                end
            end
        )
    elseif idx==3 then
        self.select_tex.text=GetUITransTex(11005)
        table.sort(
            list,
            function(a, b)

                if a.help_type== b.help_type then
                    return a.boss_lv < b.boss_lv
                else
                    return a.help_type> b.help_type 
                end
                
            end
        )
    end
  
    local list2={}
    for i=1,#list do
        if list[i].boss_hp>0 then
            table.insert( list2, list[i])
        end
    end

    --battle_time
    local list3={}
    for i=1,#list do
        if list[i].boss_hp<=0 then
            table.insert( list3, list[i])
        end
    end
    table.sort(
        list3,
        function(a, b)
            return a.battle_time > b.battle_time
        end
    )

    for i=1,#list3 do
        table.insert( list2, list3[i])
    end

    self:SetItems(list2)

end

function BossRecord:RefeshCost(style)

    if self.DataList~= nil then
        self.battle_style=style
        self:OnSelectClick(self.sortIdx)
    end
end


--设置
function BossRecord:OnJump(idx,style)
    self:Show(true,nil,style);
    self.NowSelectTagIndex=-1;
    self:MakeSelect(idx)
end

--设置
function BossRecord:MakeSelect(idx)
    



    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[idx]:MakeSelected(true)

    if self.NowSelectTagIndex == idx then
        return
    end

    if idx==1 then
        self.refest_CD.gameObject:SetActive(true);
        self.refestbtn.gameObject:SetActive(true);

        --可选列表
        GBIns:getBossHelpList(function ( data )
            self.DataList=data.list;
            self.nextRefeshTime=data.refresh+20;

            self:OnSelectClick(self.sortIdx)
        end, function (  )
            
        end)

    elseif idx==2 then
        self.refest_CD.gameObject:SetActive(false);
        self.refestbtn.gameObject:SetActive(false);

        --可选列表
        GBIns:getUserBattleList(1,function ( data )
            self.DataList=data;
            self:OnSelectClick(self.sortIdx)
        end, function (  )
            
        end)

    elseif idx==3 then
        self.refest_CD.gameObject:SetActive(false);
        self.refestbtn.gameObject:SetActive(false);

        --丢失目标
        GBIns:getUserBattleList(2,function ( data )
            self.DataList=data;
            self:OnSelectClick(self.sortIdx)
        end, function (  )
            
        end)
    end

    self.NowSelectTagIndex = idx;

end

--设置
function BossRecord:Show(b,infos,style)
    self.gameObject:SetActive(b);
    if b then
        GBIns.isHaveNewBossHelp=false;
        self.refest_CD.gameObject:SetActive(true);
        self.refestbtn.gameObject:SetActive(true);
        self.battle_style=style
        self.NowSelectTagIndex=1;
        self:MakeSelect(1);

        if infos~= nil then
            self.DataList=infos.list;
            self.nextRefeshTime=infos.refresh+20;
            self:OnSelectClick(self.sortIdx)
        end
    end
end



function BossRecord:OnRefeshRecordItem(_transform, ID)
    local info =self.infos[ID]
    local it = BossRecordItem:New(_transform.gameObject, function(info)
        --点击挑战
        self.Onclick(info);

    end,function ( info )
        --点击信息
        GBIns:getBossBattleList(info.boss_id,function (data)
            self.BossAttackList:Show(true,data,info);
        end,function (  )
            logError("拉取信息错误");
        end)
    end)


    it:Show(true)
    it:SetInfo(info,self.battle_style,self.NowSelectTagIndex);
end


function BossRecord:SetItems(infos)
    self.infos=infos;

    self.SCView:NewScroll(self.go_recordItem, #self.infos, function(Tr_item, _ItemId)
        self:OnRefeshRecordItem(Tr_item, _ItemId + 1)
    end)

end




return BossRecord
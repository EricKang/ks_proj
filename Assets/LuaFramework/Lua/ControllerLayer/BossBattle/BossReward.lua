local BossReward = {
}

BossReward.__index = BossReward;

local BossRewardItem=require "ControllerLayer.BossBattle.BossRewardItem";
local BossAchieveItem=require "ControllerLayer.BossBattle.BossAchieveItem";
local MenuTagItem = import ("ControllerLayer.MenuTag.MenuTagItem");
local ActiveConfig = import("Config.ActiveConfig")

local QuestJODic = require "Config.QuestConfig"
function BossReward:New(go,onClose,control)
    local self = {}; 
    setmetatable(self, BossReward); 


    self.control=control;
    self.gameObject = go;
    self.transform = self.gameObject.transform;

    self.onClose=onClose;

    local tr=self.transform;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_achiListItem=self.transform:Find("AchiListItem").gameObject;
    self.go_achiListItem:SetActive(false);

    self.SCView2 = self.transform:Find("Scroll View2"):GetComponent("SuperScrollViewController")
    self.go_bossRewardItem=self.transform:Find("BossRewardItem").gameObject;
    self.go_bossRewardItem:SetActive(false);

    self.title=self.transform:Find("tt1"):GetComponent("Text")
    self.title2=self.transform:Find("tt2"):GetComponent("Text")


    local backBtn = self.transform:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false)
    end);

    self.time=self.transform:Find("EventTime"):GetComponent("Text");

    
    local trTag = self.transform:Find("menu/btns/Mask/List")
    local infoTags1 = MenuTagItem:SetItem(trTag:Find("TypeItems1").gameObject)
    local infoTags2 = MenuTagItem:SetItem(trTag:Find("TypeItems2").gameObject)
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
    self.MenuTags = {}
    table.insert(self.MenuTags, infoTags1)
    table.insert(self.MenuTags, infoTags2)

    self.roleRoot=self.transform:Find("roleRoot"):GetComponent("Image");


    
    self.gameObject:SetActive(false);

    return self;
end



--设置
function BossReward:MakeSelect(idx)
    
    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[idx]:MakeSelected(true)

    if self.NowSelectTagIndex == idx then
        return
    end

    if idx==1 then
        self:LoadHeroFg(10004)
        self.title.text=GetUITransTex(10994)
        self.title2.text="achievement"
        self.SCView.gameObject:SetActive(true);
        self.SCView2.gameObject:SetActive(false);
        --成就
        self:RefeshAchieve();
        
    elseif idx==2 then

        self:getBossRewardList(function (  )
            --奖励
            self:LoadHeroFg(10008)
            self.title.text= GetUITransTex(10995)
            self.title2.text="rewards"
            self.SCView.gameObject:SetActive(false);
            self.SCView2.gameObject:SetActive(true);
        end);

    end

    self.NowSelectTagIndex = idx;

end

function BossReward:RefeshAchieve()
    self.ShowList_Achi=self:getQuestList();

    self.SCView:NewScroll(self.go_achiListItem, #self.ShowList_Achi, function(Tr_item, _ItemId)
        self:OnRefeshAchieveListItem(Tr_item, _ItemId + 1)
    end)

end


function BossReward:getQuestList()
    local list = {}
    local questCfgs =  self.bossCfg.quests
    for i, cfg in ipairs(questCfgs) do
        local item = {}
        local gbQuest = GBIns:getQuestWithQid(cfg.cid)
        if gbQuest == nil then
            if GBIns:isQuestFinished(cfg.cid) then
                gbQuest = {
                    id = cfg.cid,
                    qid = cfg.cid,
                    num = 1,
                    state = 2
                }
            else
                gbQuest = {
                    id = cfg.cid,
                    qid = cfg.cid,
                    num = 0,
                    state = 0
                }
            end
        end
        item.cfg = cfg
        item.gbQuest = gbQuest
        table.insert(list, item)
    end

    table.sort(
        list,
        function(a, b)
            local getPriority = function(state)
                if state == 0 then
                    return 1
                elseif state == 1 then
                    return 0
                else
                    return 2
                end
            end

            local aPrio = getPriority(a.gbQuest.state)
            local bPrio = getPriority(b.gbQuest.state)
            return aPrio < bPrio
        end
    )

    return list
end


function BossReward:getBossRewardList(finish)
    
    --刷新奖励列表
    GBIns:getBossRewsList(function ( data )

        local list=data;

        table.sort(
            list,
            function(a, b)

                if a.state== b.state then
                    return a.boss_lv > b.boss_lv
                else
                    return a.state< b.state 
                end
                
            end
        )

        self:SetRewardItems(list)
        if finish~= nil then
            finish();
        end
    end, function (  )

    end)
end

--设置
function BossReward:Show(b,infos)
    self.gameObject:SetActive(b);
    if b then

        self.bossCfg= ActiveConfig.Cfgs.boss_cfg;
        local startTime = ActiveConfig:getStartTime(self.bossCfg)
        local endTime = ActiveConfig:getEndTime(self.bossCfg)
        if tonumber(startTime) == 0 or tonumber(endTime) == 0 then
            self.time.text = ""
        else
            local d1 = timeStampToDay(startTime , ".")
            local d2 = timeStampToDay(endTime, ".")
            self.time.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2;
        end

        self:MakeSelect(1);
    end

    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:Show(false)
        end);
    else
        self.onClose();
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end

function BossReward:OnRefeshRewardListItem(_transform, ID)
    local info =self.infos[ID]
    local it = BossRewardItem:New(_transform.gameObject,function (score)

        GBIns.boss_score=score;

        self:getBossRewardList(nil)
    end)
    it:SetItem(info,ID);
end

function BossReward:SetRewardItems(infos)
    self.infos=infos;

    --判断是否有新的boss被击杀
    GBIns.isHaveNewBossReward=false;
    for i=1,#self.infos do
        if self.infos[i].state==0 then
            GBIns.isHaveNewBossReward=true;
            break;
        end
    end


    self.SCView2:NewScroll(self.go_bossRewardItem, #self.infos, function(Tr_item, _ItemId)
        self:OnRefeshRewardListItem(Tr_item, _ItemId + 1)
    end)
end

function BossReward:OnRefeshAchieveListItem(_transform, ID)
    local info =self.ShowList_Achi[ID]
    local it = BossAchieveItem:New(_transform.gameObject,function (  )
        self:RefeshAchieve();
    end)
    it:SetItem(info.gbQuest,info.cfg);
end


--加载spine
function BossReward:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = self.NowFg

    --加载spine
    resMgr:LoadFgHeroSelectAysn(
        fgName,
        function(go)
            self.roleRoot.sprite=go:GetComponent("Image").sprite
        end
    )
end

--卸载spine
function BossReward:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine)
    end

    self.Spine = nil
end

return BossReward
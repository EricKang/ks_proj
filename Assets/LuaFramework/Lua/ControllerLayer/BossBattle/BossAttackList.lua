local BossAttackList = {
}

BossAttackList.__index = BossAttackList;

local BossAttackListItem=require "ControllerLayer.BossBattle.BossAttackListItem";

local StageDic = require "Config.StageConfig"
local UnitDic = require "Config.UnitConfig"
local GConfig = require("Config.data.GameConfig")

function BossAttackList:New(go)
    local self = {}; 
    setmetatable(self, BossAttackList); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;



    local tr=self.transform;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_attackItem=self.transform:Find("AttackItem").gameObject;
    self.go_attackItem:SetActive(false);


    self.boss_img=self.transform:Find("BossHead"):GetComponent("Image");


        
    self.name=self.transform:Find("tag1/name"):GetComponent("Text");
    self.lv=self.transform:Find("tag2/lv"):GetComponent("Text");
    self.dif=self.transform:Find("tag3/dif"):GetComponent("Text");
    self.num=self.transform:Find("tag4/num"):GetComponent("Text");

    
    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()

    local backBtn = self.transform:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false)
    end);

    self.gameObject:SetActive(false);

    return self;
end


--设置
function BossAttackList:Show(b,infos,binfo)
    self.gameObject:SetActive(b);
    if b then
        self:SetItems(infos)
        self:SetInfo(binfo)

        self.num.text=""..#infos.."/"..GConfig.sboss_atktimes;
    end

    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:Show(false)
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end


function BossAttackList:SetInfo(info)

    local stageid=info.stage_id --关卡id
    local difficult=info.difficult --boss难度


    if stageid== nil then
        stageid=30001
    end
    local sjo = self.StageDic:getCfgWithId(stageid)
    local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
    local sid=bossjo.sid;

    if difficult==0 or difficult==1 then
        self.dif.text=GetUITransTex(10982)
    elseif difficult==2 then
        self.dif.text=GetUITransTex(10983)
    elseif  difficult==3 then
        self.dif.text=GetUITransTex(10984)
    end

    self.name.text = bossjo.name --boss名称
    self.lv.text ="Lv " .. info.boss_lv  --boss_lv

    self.boss_img.sprite=DD.HeroAtlas:get_Item("min_"..sid);

end

function BossAttackList:OnRefeshAttackListItem(_transform, ID)
    local info =self.infos[ID]
    local it = BossAttackListItem:New(_transform.gameObject)
    it:SetItem(info);
end


function BossAttackList:SetItems(infos)
    self.infos=infos;

    self.SCView:NewScroll(self.go_attackItem, #self.infos, function(Tr_item, _ItemId)
        self:OnRefeshAttackListItem(Tr_item, _ItemId + 1)
    end)

end

return BossAttackList
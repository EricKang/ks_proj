local BossRewardItem = {
}

BossRewardItem.__index = BossRewardItem;


local UnitDic = require "Config.UnitConfig"
local StageDic = require "Config.StageConfig"
local SimpleItem = import("..Bag.SimpleItem")

function BossRewardItem:New(go,afterGetClick)
    local self = {}; 
    setmetatable(self, BossRewardItem); 

    self.afterGetClick=afterGetClick;
    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;

    self.name = self.transform:Find("content/Name"):GetComponent("Text")
    self.lv = self.transform:Find("content/Lv/lv"):GetComponent("Text")
    self.dif = self.transform:Find("content/Type"):GetComponent("Text")

    self.HandIcon = self.transform:Find("content/Head/handicon"):GetComponent("Image")


    self.UnitDic = UnitDic.instance()
    self.StageDic = StageDic.instance()

    self.go_got = tr:Find("content/get").gameObject
    self.go_got:SetActive(false)

    self.go_get = tr:Find("content/getBtn").gameObject
    self.go_get:SetActive(false)

    --获取
    tr:Find("content/getBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnGetClick()
        end
    )

    --奖励
    self.items = {}

    return self;
end

function BossRewardItem:OnGetClick()
    local tb={}
    table.insert(tb,self.info.id)
    GBIns:gainBossRewards(
        tb,
        function(obj)
            self.afterGetClick(obj.score)
        end,
        function()
        end
    )
end

function BossRewardItem:SetItem(info)
    self.info=info;

    local stageid=info.stage_id --关卡id
    local difficult=info.difficult --boss难度


    if stageid== nil then
        stageid=30001
    end
    local sjo = self.StageDic:getCfgWithId(stageid)
    local bossjo = self.UnitDic:getCfgWithId(sjo.Npc[1])
    local sid=bossjo.sid;
    self.HandIcon.sprite=DD.HeroAtlas:get_Item("min_"..sid);

    self.name.text=info.uname;
    self.lv.text="LV. "..info.boss_lv;


    if difficult==0 or difficult==1 then
        self.dif.text=GetUITransTex(10982)
    elseif difficult==2 then
        self.dif.text=GetUITransTex(10983)
    elseif  difficult==3 then
        self.dif.text=GetUITransTex(10984)
    end


    if info.state==0 then
        self.go_got:SetActive(false)
        self.go_get:SetActive(true)
    else
        self.go_got:SetActive(true)
        self.go_get:SetActive(false)
    end

    --道具
    self.items = {}
    for i = 1, 3 do
        local _go = self.transform:Find("content/item" .. i).gameObject
        local si = SimpleItem:SetItem(_go.transform, 0, 0, nil, nil)
        si.gameObject:SetActive(false)
        table.insert(self.items, si)
    end

    local rewards = info.rewards
    local idx=1;
    for k, v in pairs(rewards) do
        local si = self.items[idx]
        idx=idx+1
        si.gameObject:SetActive(true)
        si:RefeshItem(v, tonumber(k))
    end

end


return BossRewardItem
local BossRank = {
}

BossRank.__index = BossRank;

local BossRankItem=require "ControllerLayer.BossBattle.BossRankItem";
local BossRewardPage=require "ControllerLayer.BossBattle.BossRewardPage";


function BossRank:New(go)
    local self = {}; 
    setmetatable(self, BossRank); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rankItem=self.transform:Find("RankItem").gameObject;
    self.go_rankItem:SetActive(false);

    self.my_rank= BossRankItem:New(self.transform:Find("MyRank").gameObject);


    self.bossRewardPage=BossRewardPage:New(self.transform:Find("RewardPage").gameObject);

    self.transform:Find("BtnRankReward"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self.bossRewardPage:Show(true)
    end);

    local backBtn = self.transform:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false)
    end);

    self.gameObject:SetActive(false);

    return self;
end


--设置
function BossRank:Show(b,infos)
    self.gameObject:SetActive(b);
    if b then
        self:SetItems(infos)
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



function BossRank:OnRefeshRankListItem(_transform, ID)
    local info =self.infos[ID]
    local it = BossRankItem:New(_transform.gameObject)
    it:SetItem(info,ID);
end


function BossRank:SetItems(infos)
    self.infos=infos.list;

    self.my_rank:SetItem(infos.mydata,infos.myrank);

    self.SCView:NewScroll(self.go_rankItem, #self.infos, function(Tr_item, _ItemId)
        self:OnRefeshRankListItem(Tr_item, _ItemId + 1)
    end)
end



return BossRank
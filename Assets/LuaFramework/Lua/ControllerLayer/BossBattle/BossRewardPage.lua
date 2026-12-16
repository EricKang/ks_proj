local BossRewardPage = {
}

BossRewardPage.__index = BossRewardPage;

local BossRewardPageItem=require "ControllerLayer.BossBattle.BossRewardPageItem";
local ActiveConfig = import("Config.ActiveConfig")

function BossRewardPage:New(go)
    local self = {}; 
    setmetatable(self, BossRewardPage); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rankItem=self.transform:Find("RankItem").gameObject;
    self.go_rankItem:SetActive(false);


    local backBtn = self.transform:Find("click"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:Show(false)
    end);

    self.gameObject:SetActive(false);

    return self;
end


--设置
function BossRewardPage:Show(b)
    self.gameObject:SetActive(b);
    if b then
        self:SetItems()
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



function BossRewardPage:OnRefeshRankListItem(_transform, ID)
    local info =self.infos[ID]
    local it = BossRewardPageItem:New(_transform.gameObject)
    it:SetItem(info);
end


function BossRewardPage:SetItems()

    local bossCfg= ActiveConfig.Cfgs.boss_cfg;


    local infos={}

    for k,v in pairs(bossCfg.rank_rews) do
        local kk=string.split(k,"|");
        local item={};
        if #kk>1 then
            item.idx1=tonumber(kk[1]);
            item.idx2=tonumber(kk[2]);
        else
            item.idx1=tonumber(kk[1]);
            item.idx2=tonumber(kk[1]);
        end
        item.its=v
        table.insert( infos, item)
    end

    table.sort(
        infos,
        function(a, b)
            return a.idx1 < b.idx1
        end
    )

    self.infos=infos;

    self.SCView:NewScroll(self.go_rankItem, #self.infos, function(Tr_item, _ItemId)
        self:OnRefeshRankListItem(Tr_item, _ItemId + 1)
    end)
end



return BossRewardPage
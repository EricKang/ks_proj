local PraticePvpRewardList = {
}

PraticePvpRewardList.__index = PraticePvpRewardList;

local PvpPraticeRewardItem = import(".PvpPraticeRewardItem")
local RankRewConfig = require "Config.RankRewConfig"

function PraticePvpRewardList:New(Transform)
    local self = {}; 
    setmetatable(self, PraticePvpRewardList); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rewardItem = self.transform:Find("RewardItem").gameObject
    self.go_rewardItem:SetActive(false);

    self.rewardItems={};



    return self; 
end


function PraticePvpRewardList:OnRefeshRankItem(_transform, ID)
    local info = self.rewardItems[ID]
    local it = PvpPraticeRewardItem:New(_transform);
    it:SetItem(info);
end


function PraticePvpRewardList:SetItems()

    table.Clear(self.rewardItems);
    local cfgsNum= table.length(RankRewConfig.instance().cfgs);
    for i=1,cfgsNum do
        local v=RankRewConfig.instance():getCfgWithId(i);
        table.insert( self.rewardItems,v )
        --logError(items[i].id)
    end

    self.SCView:NewScroll(self.go_rewardItem, #self.rewardItems, function(Tr_item, _ItemId)
        self:OnRefeshRankItem(Tr_item, _ItemId + 1)
    end)

end




return PraticePvpRewardList
local RealtimePvpRewardList = {
}

RealtimePvpRewardList.__index = RealtimePvpRewardList;

local PvpRealtimeRewardItem = import(".PvpRealtimeRewardItem")
local PvpRankConfig = require "Config.PvpRankConfig"

function RealtimePvpRewardList:New(Transform)
    local self = {}; 
    setmetatable(self, RealtimePvpRewardList); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rewardItem = self.transform:Find("RewardItem").gameObject
    self.go_rewardItem:SetActive(false);

    self.rewardItems={};



    return self; 
end


function RealtimePvpRewardList:OnRefeshRankItem(_transform, ID)
    local info = self.rewardItems[ID]
    local it = PvpRealtimeRewardItem:New(_transform);
    it:SetItem(info);
end


function RealtimePvpRewardList:SetItems()

    table.Clear(self.rewardItems);
    local cfgsNum= table.length(PvpRankConfig.instance().cfgs);
    for i=1,cfgsNum do
        local v=PvpRankConfig.instance():getCfgWithId(i);
        table.insert( self.rewardItems,v )
        --logError(items[i].id)
    end

    self.SCView:NewScroll(self.go_rewardItem, #self.rewardItems, function(Tr_item, _ItemId)
        self:OnRefeshRankItem(Tr_item, _ItemId + 1)
    end)

end




return RealtimePvpRewardList
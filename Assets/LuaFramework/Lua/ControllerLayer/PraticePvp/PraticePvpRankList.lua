local PraticePvpRankList = {
}

PraticePvpRankList.__index = PraticePvpRankList;

local PvpPraticeRankItem = import(".PvpPraticeRankItem")


function PraticePvpRankList:New(Transform)
    local self = {}; 
    setmetatable(self, PraticePvpRankList); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rankItem = self.transform:Find("PvpRankItem").gameObject
    self.go_rankItem:SetActive(false);

    self.rankItems={};


    self.myRankIdx=-1;

    local marankTr=self.transform:Find("MyRank")
    self.myRank=PvpPraticeRankItem:New(marankTr);


    return self; 
end


function PraticePvpRankList:OnRefeshRankItem(_transform, ID)
    local info = self.rankItems[ID]
    local it = PvpPraticeRankItem:New(_transform);
    it:SetItem(info,ID);
end


function PraticePvpRankList:SetItems(ranks)


    self.myRankIdx=ranks.myrank;

    local items=ranks.data;

    
    local info={};
    info.uname=GBIns.nickname;
    info.lv=GBIns.lv;
    info.score=ranks.mdata.score;
    info.fhead=GBIns.fhead;
    info.head=GBIns.head;
    self.myRank:SetItem(info,self.myRankIdx);



    table.Clear(self.rankItems);
    for i=1,#items do
        table.insert( self.rankItems, items[i] )
        --logError(items[i].id)
    end

    self.SCView:NewScroll(self.go_rankItem, #self.rankItems, function(Tr_item, _ItemId)
        self:OnRefeshRankItem(Tr_item, _ItemId + 1)
    end)

end




return PraticePvpRankList
local RealtimePvpRankList = {
}

RealtimePvpRankList.__index = RealtimePvpRankList;

local PvpRealtimeRankItem = import(".PvpRealtimeRankItem")


function RealtimePvpRankList:New(Transform)
    local self = {}; 
    setmetatable(self, RealtimePvpRankList); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rankItem = self.transform:Find("PvpRankItem").gameObject
    self.go_rankItem:SetActive(false);

    self.rankItems={};
    self.openFlag = {}


    self.myRankIdx=-1;

    local marankTr=self.transform:Find("MyRank")
    self.myRank=PvpRealtimeRankItem:New(marankTr);


    return self; 
end


function RealtimePvpRankList:OnRefeshRankItem(_transform, ID)
    local info = GBIns.pvpRankInfoList[ID]
    local it = PvpRealtimeRankItem:New(_transform, function(flag)
        self.openFlag[info.rankno] = flag
    end)
    it:Show(true)
    it:SetItem(info,info.rankno,false, self.openFlag[info.rankno]);
end


function RealtimePvpRankList:SetItems()


    --绑我的信息
    GBIns.pvp.title=GBIns.title;
    GBIns.pvp.fhead=GBIns.fhead;
    GBIns.pvp.head=GBIns.head;
    self.myRank:SetItem(GBIns.pvp, GBIns.myPvpRank or 0, true);
    if GBIns.pvpRankInfoList==nil then 
        self.myRank:InRank(false);
        return;
    end

    local myRank =-1;
    local ui = nil;

    self.SCView:NewScroll(self.go_rankItem, #GBIns.pvpRankInfoList, function(Tr_item, _ItemId)
        self:OnRefeshRankItem(Tr_item, _ItemId + 1)
    end)

    for i = 1,#GBIns.pvpRankInfoList do
        self.openFlag[i] = false;
        local info = GBIns.pvpRankInfoList[i];
        if info.uid == GBIns.id then
            myRank = i;
            ui = info;
        end
    end


    self.myRank:InRank(myRank > -1);
    --刷新自己的
    if myRank > -1 then
        self.myRank:SetRank(myRank, GBIns.pvp.rank);
    end


end




return RealtimePvpRankList
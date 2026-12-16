local PuppetRankPage = {}

PuppetRankPage.__index = PuppetRankPage

local PuppetRankItem = import(".PuppetRankItem")
local PuppetRewardPage = import(".PuppetRewardPage")

function PuppetRankPage:New(transform)
    local self = {}
    setmetatable(self, PuppetRankPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_rankItem = self.transform:Find("PvpRankItem").gameObject
    self.go_rankItem:SetActive(false)

    self.rankItems = {}

    self.ds = {}

    self.SCView:NewScroll(
        self.go_rankItem,
        0,
        function(Tr_item, _ItemId)
            self:OnRefeshRankItem(Tr_item, _ItemId + 1)
        end
    )

    self.victory = self.transform:Find("victory/num"):GetComponent("Text")
    self.history = self.transform:Find("history/num"):GetComponent("Text")

    self.transform:Find("rewardBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.showRewardPage))

    self.rewardPage = PuppetRewardPage:New(self.transform:Find("rewardNode"))

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_victory = self.transform:Find("victory/num")
            self.tr_victory.transform.localPosition = Vector3(49.8,-2,0)
        end
    end


    return self
end

function PuppetRankPage:OnRefeshRankItem(tr, ID)
    for k, v in pairs(self.rankItems) do
        if v.transform == tr then
            v:refreshMe(self.ds[ID], ID)
            return
        end
    end

    local pipi = PuppetRankItem:New(tr)
    pipi:refreshMe(self.ds[ID], ID)
    table.insert(self.rankItems, pipi)
end

function PuppetRankPage:SetItems(ranks)
    table.clearDic(self.ds)
    self.ds = ranks.data

    self.SCView:ContinueScroll(#self.ds)

    self.myRankIdx = ranks.myrank.rank

    self.victory.text = ranks.myrank.defend_winner
    self.history.text = ranks.myrank.rank_max or "0"
end

function PuppetRankPage:showRewardPage()
    self.rewardPage:openMe(self.myRankIdx)
end

function PuppetRankPage:SetActive(b)
    self.gameObject:SetActive(b)
end

return PuppetRankPage

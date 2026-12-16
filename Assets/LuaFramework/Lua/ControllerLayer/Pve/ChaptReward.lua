local ChaptReward = {}

ChaptReward.__index = ChaptReward

local ActiveConfig = import("Config.ActiveConfig")
local ChaptRewardBox = import(".ChaptRewardBox")


function ChaptReward:New(tr,afterReward)
    local self = {}
    setmetatable(self, ChaptReward)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.afterReward =afterReward


    self.Per=tr:Find("progress"):GetComponent("Text");




    local tr = self.transform:Find("Rewards");
    local rewardsTr = self.transform;
    self.rewSlider = rewardsTr:Find("Background/Time"):GetComponent("Slider")
    local rewardBack = rewardsTr:Find("Background")
    local boxTr = rewardsTr:Find("Background/NumRewardItem")
    boxTr.gameObject:SetActive(false)
    self.rewardBoxes = {}
    self.startX = -3.7
    self.dailyLength = 565


    for i=1,3 do
        local go =  self.transform:Find("Rewards/NumRewardItem"..i);                ---newObject(boxTr.gameObject)
        local box = ChaptRewardBox:New(go.transform, handler(self, self.refreshReward))
        box.transform:SetParent(tr)
        box.gameObject:SetActive(true)
        box.transform.localScale = Vector3(1, 1, 1)
        table.insert(self.rewardBoxes, box)
    end

    self:Show(false)

    return self
end

function ChaptReward:Show(b)


    self.gameObject:SetActive(b)
end

function ChaptReward:InitRewards(chaptJo)


    self.ChapterJO=chaptJo;

    --[[
    if self.rewardBoxes~= nil and #self.rewardBoxes>0 then
        for i=1,#self.rewardBoxes do
            destroy(self.rewardBoxes[i].gameObject)
        end
    end
    ]]


    local gs=string.split(chaptJo.cond,"|");

    local goals={} 
    for i=1,#gs do
        local g={};
        g.goal_val=tonumber(gs[i]);
        if i==1 then
            g.rewards=chaptJo.rewards;
        elseif i==2 then
            g.rewards=chaptJo.rewards2;
        elseif i==3 then
            g.rewards=chaptJo.rewards3;
        end
        table.insert( goals,g)
    end
    


    local maxPt = goals[#goals].goal_val
    self.maxDailyPt = maxPt

    self:refreshReward()


    for i=1,3 do
        local box = self.rewardBoxes[i]
        box:setItem(goals[i],self.dailyPt,self.ChapterJO.id)
        box.transform.localPosition = Vector3(self.startX + self.dailyLength * (goals[i].goal_val / maxPt), 0, 0)
    end

end

function ChaptReward:refreshReward()

    --统计所有的关卡星数
    self.dailyPt=0;
    --刷新关卡地图Item
    for i = 1, #self.ChapterJO.StageIds do

        local st = GBIns:getStageWithSId(self.ChapterJO.StageIds[i]);
        if st then
            if st.cond1 > 0  then
                self.dailyPt=self.dailyPt+1
            end
            if st.cond2 > 0  then
                self.dailyPt=self.dailyPt+1
            end
        end

    end
    

    if self.dailyPt > self.maxDailyPt then
        self.dailyPt = self.maxDailyPt
    end
    local per = self.dailyPt / self.maxDailyPt

    self.rewSlider.value = per

    self.Per.text = self.dailyPt .. "/" .. self.maxDailyPt
    if self.afterReward then
        self.afterReward()
    end
end

return ChaptReward

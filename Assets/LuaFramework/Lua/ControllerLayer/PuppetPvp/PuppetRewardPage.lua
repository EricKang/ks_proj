local PuppetRewardPage = {}

PuppetRewardPage.__index = PuppetRewardPage

local PuppetRewardConfig = import("Config.PuppetRewardConfig")
local SmallItem = import(".SmallItem")
local ItemDic = import("Config.ItemDic")
local MenuTagItem = import("..MenuTag.MenuTagItem")

function PuppetRewardPage:New(transform)
    local self = {}
    setmetatable(self, PuppetRewardPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.itemGo = self.transform:Find("item").gameObject
    self.itemGo:SetActive(false)

    self.dailyGo = self.transform:Find("daily").gameObject
    self.seasonGo = self.transform:Find("season").gameObject

    self.rewardCfg = PuppetRewardConfig.instance().cfgs

    local count1 = 0
    local count2 = 0
    for k, v in pairs(self.rewardCfg) do
        if v.dailyReward ~= nil and v.dailyReward.id ~= nil then
            count1 = count1 + 1
        end
        if v.seasonReward ~= nil and v.seasonReward.id ~= nil then
            count2 = count2 + 1
        end
    end

    self.dailySC = self.transform:Find("daily/SC"):GetComponent("SuperScrollViewController")
    self.dailySC:NewScroll(
        self.itemGo,
        count1,
        function(tr, ID)
            self:onRefreshDailyItem(tr, ID + 1)
        end
    )

    -- self.seasonSC = self.transform:Find("season/SC"):GetComponent("SuperScrollViewController")
    -- self.seasonSC:NewScroll(
    --     self.itemGo,
    --     count2,
    --     function(tr, ID)
    --         self:onRefreshSeasonItem(tr, ID + 1)
    --     end
    -- )

    for i = 1, 7 do
        local tr = self.transform:Find("season/item" .. i)
        self:onRefreshSeasonItem(tr, i)
    end

    local defendItem = SmallItem:New(self.transform:Find("daily/single"))
    defendItem:setItem(211, 5)
    local limitItem = SmallItem:New(self.transform:Find("daily/limit"))
    limitItem:setItem(211, 50)

    self.hourItemNum = self.transform:Find("daily/hour/num"):GetComponent("Text")
    self.hourItemIcon = self.transform:Find("daily/hour/icon"):GetComponent("Image")

    local dailyBtn = MenuTagItem:SetItem(self.transform:Find("dailyBtn").gameObject)
    local seasonBtn = MenuTagItem:SetItem(self.transform:Find("seasonBtn").gameObject)
    dailyBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:makeSelect(1)
    end)

    seasonBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:makeSelect(2)
    end)

    self.menuTags = {}
    table.insert(self.menuTags, dailyBtn)
    table.insert(self.menuTags, seasonBtn)

    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.closeMe))

    self.gameObject:SetActive(false)
    return self
end

function PuppetRewardPage:makeSelect(index)
    for k, v in pairs(self.menuTags) do
        v:MakeSelected(k == index)
    end

    self.dailyGo:SetActive(index == 1)
    self.seasonGo:SetActive(index == 2)
end

function PuppetRewardPage:onRefreshDailyItem(tr, ID)
    local pp = SmallItem:New(tr)
    local cfg = self.rewardCfg[ID]
    local reward = cfg.dailyReward
    local title = ""
    -- if ID == #self.rewardCfg then
    --     title = cfg.top .. " ~"
    -- else
    if cfg.top == cfg.bot then
        title = string.format(GetUITransTex(11056), cfg.top)
    else
        title = cfg.top .. " ~ " .. cfg.bot .. GetUITransTex(11055)
    end
    
    pp:refreshMe(reward.id, reward.count, title, ID)
end

function PuppetRewardPage:onRefreshSeasonItem(tr, ID)
    local pp = SmallItem:New(tr)
    local cfg = self.rewardCfg[ID]
    local reward = cfg.seasonReward
    local title = ""
    -- if ID == #self.rewardCfg then
    --     title = cfg.top .. " ~"
    -- else
    if cfg.top == cfg.bot then
        title = string.format(GetUITransTex(11056), cfg.top)
    else
        title = cfg.top .. " ~ " .. cfg.bot .. GetUITransTex(11055)
    end
    
    if reward.id ==0 then
        pp.gameObject:SetActive(false);
    else
        pp.gameObject:SetActive(true);
        pp:refreshMe(reward.id, reward.count, title, ID)
    end
end

function PuppetRewardPage:openMe(rankNum)
    local cfg = PuppetRewardConfig.instance():getCfgByRank(rankNum)
    if cfg then
        self.hourItemNum.text = cfg.hourReward.count
        local itemJo = ItemDic.instance():getItemCfgWithId(cfg.hourReward.id)
        self.hourItemIcon.sprite = DD.SkillAtlas[itemJo.icon]
    else
        self.hourItemNum.text = 0
        local itemJo = ItemDic.instance():getItemCfgWithId(211)
        self.hourItemIcon.sprite = DD.SkillAtlas[itemJo.icon]
    end

    self:Show(true)
    self:makeSelect(1)
end

function PuppetRewardPage:Show(b)
    self.gameObject:SetActive(b)
    if b then
        DD:AddBackBtn(
            function()
                self:closeMe()
            end
        )
    else
        DD:DelOneBackBtn()
    end
end

function PuppetRewardPage:closeMe()
    self:Show(false)
end

return PuppetRewardPage

local GuildMissionItem = {}

GuildMissionItem.__index = GuildMissionItem

local GuildRewardItem = import(".GuildRewardItem")
local QuestConfig = import("Config.QuestConfig")

function GuildMissionItem:New(transform, onRefresh, onGet)
    local self = {}
    setmetatable(self, GuildMissionItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.onRefresh = onRefresh
    self.onGet = onGet

    self.items = {}
    for i = 1, 3 do
        table.insert(self.items, GuildRewardItem:New(self.transform:Find("itemroot/item" .. i)))
    end

    self.nameTxt = self.transform:Find("name"):GetComponent("Text")
    self.descTxt = self.transform:Find("desc"):GetComponent("Text")

    self.btnRefresh = self.transform:Find("btnRefresh").gameObject
    self.btnRefresh:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if onRefresh ~= nil then
                onRefresh(self)
            end
        end
    )

    self.btnGet = self.transform:Find("canGet").gameObject
    self.btnGet:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if onGet ~= nil then
                onGet(self)
            end
        end
    )

    self.notFinish = self.transform:Find("notFinish").gameObject
    self.finish = self.transform:Find("finish").gameObject

    self.progress = self.transform:Find("progress"):GetComponent("Text")
    return self
end

function GuildMissionItem:refreshMe(data)
    self.data = data
    local cfg = QuestConfig.instance():getCfgWithId(data.qid)
    local leftRefreshNum = GUILD_DAILY_LIMIT - (tonumber(GBIns.myGuildInfo.ref_dailyquest) or 0)
    self.btnRefresh:SetActive(leftRefreshNum > 0 and cfg.type == 16 and data.num < cfg.goal_val)

    self.nameTxt.text = cfg.name;
    self.descTxt.text = cfg.desc;
    local rewards = cfg.Rewards
    local max = #rewards
    if max > 3 then
        max = 3
    end
    for i = 1, max do
        self.items[i].gameObject:SetActive(true)
        self.items[i]:refreshMe(rewards[i], data.state > 1)
    end

    for i = max + 1, 3 do
        self.items[i].gameObject:SetActive(false)
    end

    self.finish:SetActive(false)
    self.notFinish:SetActive(false)
    self.btnGet:SetActive(false)
    if data.state > 1 then
        self.finish:SetActive(true)
    else
        if data.num < cfg.goal_val then
            self.notFinish:SetActive(true)
        else
            self.btnGet:SetActive(true)
        end
    end

    local now = data.num
    if data.num > cfg.goal_val then
        now = cfg.goal_val
    end

    self.progress.text = now .. "/" .. cfg.goal_val
end

return GuildMissionItem

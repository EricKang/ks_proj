local GuildMissionPage = {}

GuildMissionPage.__index = GuildMissionPage

local MenuTagItem = import("ControllerLayer.MenuTag.MenuTagItem")
local GuildMissionItem = import(".GuildMissionItem")
local MoudleLineItem = import("ControllerLayer.NoviceEvent.MoudleLineItem")
local ObjectPool = import("Utils.ObjectPool")
local ProgressConfig = import("Config.ProgressConfig")
local GuildConfig = import("Config.GuildConfig")
local EventDispatcher = require("Common.EventDispatcher")
local QuestConfig = import("Config.QuestConfig")

function GuildMissionPage:New(transform, control)
    local self = {}
    setmetatable(self, GuildMissionPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.title = self.transform:Find("title"):GetComponent("Text")

    self.control = control
    self.strs = {GetUITransTex(10963), GetUITransTex(10964), GetUITransTex(10965)}

    self.tagItems = {}
    for i = 1, 3 do
        local tr = MenuTagItem:SetItem(self.transform:Find("tags/tag" .. i))
        tr:setRedPointCheckFunc(
            function()
                return self:checkTagRedPoint(i)
            end
        )
        table.insert(self.tagItems, tr)
        tr.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self:onTagClick(i)
            end
        )
    end

    self.missions = {}
    for i = 1, 5 do
        local mi = GuildMissionItem:New(self.transform:Find("content/mission" .. i), handler(self, self.changeMission), handler(self, self.finishQuest))
        table.insert(self.missions, mi)
    end

    self.slider = self.transform:Find("slider"):GetComponent("Slider")

    self.starX = -220
    self.lineLength = 650
    self.lineItem = self.transform:Find("lines/line")
    self.lineY = self.lineItem.localPosition.y
    self.linePool = ObjectPool:New(self.lineItem.gameObject, 10, self.transform:Find("lines"), 4)

    self.boxNormal = self.transform:Find("reward/normal").gameObject
    self.boxOpened = self.transform:Find("reward/open").gameObject
    self.boxEnable = self.transform:Find("reward/canGet").gameObject
    self.boxEnable:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBoxGet))

    local dailyGo = self.transform:Find("daily").gameObject
    local personalGo = self.transform:Find("personal").gameObject
    local guildGo = self.transform:Find("guild").gameObject

    self.dailyRefreshT = dailyGo.transform:Find("refreshT"):GetComponent("Text")

    self.infos = {dailyGo, personalGo, guildGo}

    self.guildExpNum = guildGo.transform:Find("exp"):GetComponent("Text")
    self.guildLvNum = guildGo.transform:Find("lv"):GetComponent("Text")

    self.personalNum = personalGo.transform:Find("num"):GetComponent("Text")

    self.guildPoint = self.transform:Find("guildPoint/num"):GetComponent("Text")
    self.personalPoint = self.transform:Find("personalPoint/num"):GetComponent("Text")

    self.qList = {}

    return self
end

function GuildMissionPage:finishQuest(mi)
    local id = mi.data.id
    GBIns:completeQuest(
        id,
        function(obj)
            if self.qList[tostring(self.tag)] then
                for k, v in pairs(self.qList[tostring(self.tag)]) do
                    if v.id == id then
                        v.state = 4
                        break
                    end
                end
            end
            self:refreshMe()
            EventDispatcher.instance():dispatchEvent("ShowRewards", obj)
        end,
        NOP
    )
end

function GuildMissionPage:changeMission(mi)
    local qid = mi.data.qid
    GBIns:changeGuildMission(
        qid,
        function(data)
            local index = nil
            if self.qList[tostring(self.tag)] then
                for k, v in pairs(self.qList[tostring(self.tag)]) do
                    if v.qid == qid then
                        v.id = data.id
                        v.qid = data.qid
                        v.num = data.num
                        v.state = data.state
                        break
                    end
                end
            end
            self:refreshMe()
        end,
        NOP
    )
end

function GuildMissionPage:onBoxGet()
    if self.tag == 3 then
        GBIns:guildSign(
            function()
                self:refreshBox()
            end,
            NOP
        )
    else
        GBIns:openGuildPhasedBox(
            self.tag,
            function()
                self:refreshProgress()
                self:refreshBox()
            end,
            NOP
        )
    end
end

function GuildMissionPage:onTagClick(index)
    self.tag = index
    for k, v in pairs(self.tagItems) do
        v:MakeSelected(k == index)
        v:checkRedPoint()
    end

    for k, v in pairs(self.infos) do
        v:SetActive(k == index)
    end

    self.title.text = self.strs[self.tag]

    self:refreshMe()
end

function GuildMissionPage:refreshDailyLeftNum( )
    
end

function GuildMissionPage:refreshMe()
    self.guildPoint.text = GBIns.guildInfo.score or 0
    self.personalPoint.text = GBIns.myGuildInfo.guild_score or 0
    local leftRefreshNum = GUILD_DAILY_LIMIT - (tonumber(GBIns.myGuildInfo.ref_dailyquest) or 0)
    self.dailyRefreshT.text = GetUITransTex(10194) .. ": <color=#f00>" .. leftRefreshNum .. "</color>/" .. GUILD_DAILY_LIMIT
    self:refreshMission()
    self:refreshProgress()
    self:refreshBox()
end

function GuildMissionPage:refreshMission()
    for k, v in pairs(self.missions) do
        v.gameObject:SetActive(false)
    end

    local onRequestEnd = function(data)
        local list = clone(data)
        if self.tag == 2 or self.tag == 3 then
            table.sort(
                list,
                function(a, b)
                    return a.qid < b.qid
                end
            )
        end

        local max = #list
        if max > 5 then
            max = 5
        end

        for i = 1, max do
            self.missions[i].gameObject:SetActive(true)
            self.missions[i]:refreshMe(list[i])
        end
    end

    if self.qList[tostring(self.tag)] ~= nil then
        onRequestEnd(self.qList[tostring(self.tag)])
    else
        if self.tag == 3 then
            GBIns:getGuildQuestList(
                function(data)
                    self.qList[tostring(self.tag)] = data
                    onRequestEnd(data)
                end,
                NOP
            )
        elseif self.tag == 1 then
            local list = clone(GBIns:getQuestListByType(15 + self.tag))
            self.qList[tostring(self.tag)] = list
            onRequestEnd(list)
        else
            onRequestEnd(GBIns:getQuestListByType(15 + self.tag))
        end
    end
end

function GuildMissionPage:refreshProgress()
    self.linePool:RecycleAll()
    if self.tag == 1 then
        local cfg = ProgressConfig.instance():getCfgWithId(1002)
        local max = cfg.progress[#cfg.progress].goal_val
        local offset = self.lineLength / max

        local userProgress = GBIns.myGuildInfo.daily_progress or 0

        local finished = 0
        for k, v in pairs(cfg.progress) do
            if userProgress >= v.goal_val then
                finished = finished + 1
            else
                break
            end
        end

        for i = 1, #cfg.progress do
            local go = self.linePool:Get()
            go:SetActive(true)
            go.transform.localPosition = Vector3(self.starX + offset * cfg.progress[i].goal_val, self.lineY, 0)
            go.transform.localScale = Vector3.one
            local ml = MoudleLineItem:New(go)
            ml:SetExp(cfg.progress[i].goal_val)
            if i <= finished then
                ml:SetNoviceLineColor(0)
            else
                ml:SetNoviceLineColor(1)
            end
        end

        self.slider.value = userProgress / cfg.progress[#cfg.progress].goal_val
    elseif self.tag == 2 then
        local got = GBIns.myGuildInfo.achieve_receive or 0
        local progress = GBIns.myGuildInfo.achieve_progress or 0
        local cfg = ProgressConfig.instance():getCfgWithId(1003)

        local finished = 0
        for k, v in pairs(cfg.progress) do
            if got >= v.goal_val then
                finished = finished + 1
            else
                break
            end
        end
        local nowIndex = finished + 1
        if nowIndex > #cfg.progress then
            nowIndex = #cfg.progress
        end
        local nowCfg = cfg.progress[nowIndex]
        self.slider.value = progress / nowCfg.goal_val

        self.personalNum.text = progress .. "/" .. nowCfg.goal_val
    elseif self.tag == 3 then
        local expNow = (GBIns:inGuild() and {(GBIns.guildInfo.score or 0)} or {0})[1]
        local lv = (GBIns:inGuild() and {(GBIns.guildInfo.lv or 0)} or {0})[1]
        local cfg = GuildConfig.instance():getCfgByLv(lv)

        if cfg then
            if expNow > cfg.guild_exp then
                expNow = cfg.guild_exp
            end
            self.guildLvNum.text = lv
            self.guildExpNum.text = expNow .. "/" .. cfg.guild_exp
            self.slider.value = expNow / cfg.guild_exp
        else
            self.guildLvNum.text = ""
            self.guildExpNum.text = ""
            self.slider.value = 0
        end
    end
end

function GuildMissionPage:refreshBox()
    self.boxEnable:SetActive(false)
    self.boxOpened:SetActive(false)
    self.boxNormal:SetActive(false)

    if self.tag == 1 then
        if GBIns:canGuildDailyBoxGet() then
            self.boxEnable:SetActive(true)
        else
            local cfg = ProgressConfig.instance():getCfgWithId(1002)
            local got = GBIns.myGuildInfo.daily_receive or 0
            local progress = GBIns.myGuildInfo.daily_receive or 0
            if got >= cfg.progress[#cfg.progress].goal_val then
                self.boxOpened:SetActive(true)
            else
                self.boxNormal:SetActive(true)
            end
        end
    elseif self.tag == 2 then
        if GBIns:canGuildPersonalBoxGet() then
            self.boxEnable:SetActive(true)
        else
            local got = GBIns.myGuildInfo.achieve_receive or 0
            local progress = GBIns.myGuildInfo.achieve_progress or 0
            local cfg = ProgressConfig.instance():getCfgWithId(1003)

            if got >= cfg.progress[#cfg.progress].goal_val then
                self.boxOpened:SetActive(true)
            else
                self.boxNormal:SetActive(true)
            end
        end
    elseif self.tag == 3 then
        if GBIns:canGuildSign() then
            self.boxEnable:SetActive(true)
        else
            self.boxOpened:SetActive(true)
        end
    end
end

function GuildMissionPage:checkTagRedPoint(tag)
    if tag == 1 then
        if GBIns:canGuildDailyBoxGet() then
            return true
        end

        local list = GBIns:getQuestListByType(16)
        for k, v in pairs(list) do
            local qCfg = QuestConfig.instance():getCfgWithId(v.qid)
            if v.num >= qCfg.goal_val and v.state == 1 then
                return true
            end
        end

        return false
    elseif tag == 2 then
        if GBIns:canGuildPersonalBoxGet() then
            return true
        end

        local list = GBIns:getQuestListByType(17)
        for k, v in pairs(list) do
            local qCfg = QuestConfig.instance():getCfgWithId(v.qid)
            if v.num >= qCfg.goal_val and v.state == 1 then
                return true
            end
        end

        return false
    elseif tag == 3 then
        return GBIns:canGuildSign()
    end

    return false
end

function GuildMissionPage:SetActive(b)
    self.gameObject:SetActive(b)

    if b then
        self:onTagClick(1)
    else
        self.qList = {}
    end
end

return GuildMissionPage

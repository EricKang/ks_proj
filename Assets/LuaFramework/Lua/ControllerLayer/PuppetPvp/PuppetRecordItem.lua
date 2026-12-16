local PuppetRecordItem = {}

PuppetRecordItem.__index = PuppetRecordItem

local PortraitConfig = require "Config.PortraitConfig"
local ItemDic = require "Config.ItemDic"
local SmallHeroItem = import(".SmallHeroItem")

function PuppetRecordItem:New(tr, onReplay)
    local self = {}
    setmetatable(self, PuppetRecordItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.onReplay = onReplay

    self.transform:Find("btn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onReplay then
                self.onReplay(self.data)
            end
        end
    )

    self.result = self.transform:Find("result"):GetComponent("Text")
    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.name = self.transform:Find("name"):GetComponent("Text")
    self.guildName = self.transform:Find("guildName"):GetComponent("Text")
    self.lv = self.transform:Find("lv"):GetComponent("Text")

    self.timeTxt = self.transform:Find("outline/t"):GetComponent("Text")

    self.heros = {}
    for i = 1, 4 do
        table.insert(self.heros, SmallHeroItem:New(self.transform:Find("teams/h" .. i)))
    end

    return self
end

function PuppetRecordItem:refreshMe(item)
    local isWiner = false
    local isP1 = false
    local myId = GBIns.id

    self.data = item
    --获取当前头像框
    self.HandBlankID = item.fhead
    if self.HandBlankID == nil then
        self.HandBlankID = 22001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    self.HandID = item.head
    if self.HandID == nil then
        self.HandID = 10001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    if GBIns.id == item.p1_id then
        isP1 = true
    end

    if GBIns.id == item.winner then
        isWiner = true
        -- self.go_win:SetActive(true)
        if isP1 then
            self.result.text = GetUITransTex(10581)
        else
            self.result.text = GetUITransTex(10582)
        end
    else
        if isP1 then
            self.result.text = GetUITransTex(10583)
        else
            self.result.text = GetUITransTex(10584)
        end
    end

    local team = nil
    if isP1 then
        team = json.decode(item.p2_team)
        self.guildName.text = item.p2_guild_name or GetUITransTex(10909)
        self.name.text = item.p2_name
        self.lv.text = item.p2_lv
    else
        team = json.decode(item.p1_team)
        self.guildName.text = item.p1_guild_name or GetUITransTex(10909)
        self.name.text = item.p1_name
        self.lv.text = item.p1_lv
    end

    for k, v in pairs(team) do
        v.sid = v.rid
    end

    for i = 1, 4 do
        self.heros[i]:refreshMe(team[i])
    end

    local time = item.createtime
    if time ~= nil then
        local timeInterval = GBIns:GetServerTime() - (time or 0)
        local rs = timestamp2Common(timeInterval)
        local str = ""

        if rs.day < 1 then
            if rs.hour < 1 then
                str = GetUITransTex(10886)
            else
                str = string.format(GetUITransTex(10885), rs.hour)
            end
        else
            if rs.day <= 30 then
                str = string.format(GetUITransTex(10883), rs.day)
            else
                str = timeStampToDay(time, "-")
            end
        end

        self.timeTxt.text = str
    else
        self.timeTxt.text = ""
    end
end

return PuppetRecordItem

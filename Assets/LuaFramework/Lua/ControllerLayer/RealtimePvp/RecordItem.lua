local RecordItem = {}
RecordItem.__index = RecordItem
local RealPvpSmallHeroItem = import(".RealPvpSmallHeroItem")
local PortraitConfig = require "Config.PortraitConfig"
--local PortraitConfig = require "Config.PortraitConfig"
local BattleData = require "Scenes.BattleScene.BattleData"
local Ver = require "Scenes.BattleScene.Ver"

function RecordItem:init()
    self.lv = self.transform:Find("lv"):GetComponent("Text")
    self.result = self.transform:Find("result"):GetComponent("Text")
    self.name = self.transform:Find("name"):GetComponent("Text")
    self.time = self.transform:Find("outline/t"):GetComponent("Text")
    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self.lookBtn =
        self.transform:Find("btn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onLookClick()
        end
    )
    self.heros = {}
    for i = 1, 4 do
        table.insert(self.heros, RealPvpSmallHeroItem:New(self.transform:Find("teams/h" .. i)))
    end
end

--SetBuff(cfg,t,ceng)
function RecordItem:SetItem(Transform, data)
    local self = {}
    setmetatable(self, RecordItem)
    self.transform = Transform
    self:init()
    self:refreshMe(data)
    return self
end

function RecordItem:refreshMe(item)
    local isWiner = false
    local isP1 = false
    local myId = GBIns.id
    self.data = item
    self.ver = item.ver
    self.detail_id = item.id
    self.HandBlankID = item.fhead
    if self.HandBlankID == nil then
        self.HandBlankID = 22001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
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
            self.result.text = GetUITransTex(10304)
    else
            self.result.text = GetUITransTex(10305)
    end
    local team = nil
    if isP1 then
        team = json.decode(item.p2_team)
        --self.guildName.text = item.p2_guild_name or GetUITransTex(10909)
        self.name.text = item.p2_name
        self.lv.text = item.p2_lv
    else
        team = json.decode(item.p1_team)
        --self.guildName.text = item.p1_guild_name or GetUITransTex(10909)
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

        self.time.text = str
    else
        self.time.text = ""
    end
end

function RecordItem:onLookClick()
    local snum = Ver.version()
    if not (UnityEngine.Application.isEditor and IS_EDITING == true) then
        local arr_ver = string.split(self.ver,'.')
        local diff = math.abs( Ver.fix - tonumber(arr_ver[#arr_ver]) )
        if diff > 60 then
            PopBox:ShowPopID(20189)
            do
                return
            end
        end
    end

    GBIns:getPvpRecordDetail(
        self.detail_id,
        function (data)
            BattleData.pms = data.record.battledata

            BattleData.asyn_cmds = data.record.cmds
            BattleData.recorddata = data.record
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function ()
            
        end
    )

end

return RecordItem

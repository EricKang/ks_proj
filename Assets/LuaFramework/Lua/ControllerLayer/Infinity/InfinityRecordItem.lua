local InfinityRecordItem = {}

InfinityRecordItem.__index = InfinityRecordItem

local PveHeroItem = import("..Pve.PveHeroItem")
local PortraitConfig = import("Config.PortraitConfig")
local UnitConfig = require "Config.UnitConfig"
local BattleData = require "Scenes.BattleScene.BattleData"

function InfinityRecordItem:New(transform, onclick)
    local self = {}
    setmetatable(self, InfinityRecordItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.onClick = onclick

    self.nameTxt = self.transform:Find("txtName"):GetComponent("Text")

    self.teamHeads = {}
    for i = 0, 3 do
        local head = self.transform:Find("teams/h" .. i):GetComponent("Image")
        table.insert(self.teamHeads, head)
    end

    self.headIcon = self.transform:Find("Head/handicon"):GetComponent("Image")
    self.headFrame = self.transform:Find("Head/blank"):GetComponent("Image")

    self.avgLvTxt = self.transform:Find("avgLv"):GetComponent("Text")

    self.transform:Find("check"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.checkRecord))

    return self
end

function InfinityRecordItem:refreshMe(data)
    self.data = data
    self.nameTxt.text = data.uname

    --获取当前头像框
    local HandBlankID = data.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(HandBlankID)
    self.headFrame.sprite = DD.HeroAtlas[questJo.icon]

    --获取当前头像
    local HandID = data.head
    local questJo2 = PortraitConfig.instance():getCfgWithId(HandID)
    self.headIcon.sprite = DD.HeroAtlas[questJo2.icon]

    local sumLv = 0
    local avgLv = 0
    --刷新编队信息
    local heros = data.heros or {}
    local index = 1
    local count = 0

    for k, v in pairs(heros) do
        if v.rid > 0 then
            local unitjo = UnitConfig.instance():getCfgWithId(v.rid)
            local heroSp = "min_" .. v.rid
            self.teamHeads[index].gameObject:SetActive(true)
            self.teamHeads[index].sprite = DD.HeroAtlas[heroSp]
            local lv = v.lv or 0
            sumLv = sumLv + lv
            count = count + 1
            -- local skin = v.skin or 0
            -- self.teamHeads[1]:Refesh(unitjo, lv, skin)
        else
            self.teamHeads[index].gameObject:SetActive(false)
            self.teamHeads[index].sprite = nil
        end
        index = index + 1
    end

    avgLv = math.floor(sumLv / count)

    for i = index, 4 do
        self.teamHeads[i].gameObject:SetActive(false)
        self.teamHeads[i].sprite = nil
    end

    self.avgLvTxt.text = avgLv
end

function InfinityRecordItem:checkRecord()
    --local snum = Ver.version()
    local Ver = require "Scenes.BattleScene.Ver"
    local remote_ver = string.split( self.data.ver , '.')
    local end_ver = remote_ver[#remote_ver]
    --20分钟内的补丁
    if Ver.fix - tonumber(end_ver) > 20 then
        PopBox:ShowPopID(20189);
        return
    end

    --[[if Ver.fix -  then
        
    end]]
    -- if item.ver~=snum then
    --     PopBox:ShowPopID(20189);
    --     do return; end
    -- end

    -- do return end



    GBIns:replayInfinityStage(
        self.data.id,
        function(data)
            -- body
            InfinityFrom = "record"
            BattleData.pms = data.record.battledata;
            
            BattleData.asyn_cmds=data.record.cmds;
            BattleData.recorddata=data.record;
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function()
            -- body
        end
    );
end

function InfinityRecordItem:getHeadIcon(_SKIN)
    
end

return InfinityRecordItem

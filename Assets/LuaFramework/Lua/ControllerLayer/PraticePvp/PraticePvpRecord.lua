local PraticePvpRecord = {}

PraticePvpRecord.__index = PraticePvpRecord
local BattleData = require "Scenes.BattleScene.BattleData"
local PvpReplayItem = import(".PvpReplayItem")
local Ver = require "Scenes.BattleScene.Ver"

function PraticePvpRecord:New(Transform, onRevengeClick)
    local self = {}
    setmetatable(self, PraticePvpRecord)
    self.transform = Transform
    self.gameObject = Transform.gameObject

    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_replayItem = self.transform:Find("RecordItem").gameObject
    self.go_replayItem:SetActive(false)

    self.replayItems = {}

    self.onRevengeClick = onRevengeClick

    return self
end

function PraticePvpRecord:OnRefeshRecordItem(_transform, ID)
    local info = self.replayItems[ID]
    local it = PvpReplayItem:New(_transform, info)
    it.revengeFunc = function(item)
        self:OnRevengeClick(item)
    end

    it.replayFunc = function(item)
        self:OnReplayClick(item)
    end
end

function PraticePvpRecord:SetItems(items)
    self.Items = items

    table.Clear(self.replayItems)
    for i = 1, #items do
        table.insert(self.replayItems, items[i])
        --logError(items[i].id)
    end

    self.SCView:NewScroll(
        self.go_replayItem,
        #self.replayItems,
        function(Tr_item, _ItemId)
            self:OnRefeshRecordItem(Tr_item, _ItemId + 1)
        end
    )
end

--复仇
function PraticePvpRecord:OnRevengeClick(enemy)
    local enemyId = enemy.p1_id

    if GBIns.id == enemy.p2_id then
        enemyId = enemy.p1_id
    else
        enemyId = enemy.p2_id
    end

    GBIns:getEnemyDataWithID(
        enemyId,
        function(data)
            data.winner = enemyId
            data.rev_id = enemy.id
            self.onRevengeClick(data)
        end,
        function()
            -- body
        end
    )
end

--回放
function PraticePvpRecord:OnReplayClick(item)
    local snum = Ver.version()
    if not (UnityEngine.Application.isEditor and IS_EDITING == true) then
        local arr_ver = string.split(item.ver,'.')
        local diff = math.abs( Ver.fix - tonumber(arr_ver[#arr_ver]) )
        if diff > 60 then
            PopBox:ShowPopID(20189)
            do
                return
            end
        end
    end

    GBIns:getAsyncPVPRecordDetail(
        item.id,
        function(data)
            -- body
            BattleSceneFrom = "pvecontroller" .. "|" .. 4
            BattleData.pms = data.record.battledata

            BattleData.asyn_cmds = data.record.cmds
            BattleData.recorddata = data.record
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function()
            -- body
        end
    )
end

return PraticePvpRecord

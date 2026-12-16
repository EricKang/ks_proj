local PuppetRecordPage = {}

PuppetRecordPage.__index = PuppetRecordPage

local PuppetRecordItem = import(".PuppetRecordItem")
local Ver = require "Scenes.BattleScene.Ver"
local BattleData = require "Scenes.BattleScene.BattleData"

function PuppetRecordPage:New(tr)
    local self = {}
    setmetatable(self, PuppetRecordPage)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.SCView = self.transform:Find("Scroll"):GetComponent("SuperScrollViewController")
    self.go_replayItem = self.transform:Find("recordItem").gameObject
    self.go_replayItem:SetActive(false)
    self.SCView:NewScroll(
        self.go_replayItem,
        0,
        function(Tr_item, _ItemId)
            self:OnRefreshRecordItem(Tr_item, _ItemId + 1)
        end
    )

    self.items = {}
    self.ds = {}

    return self
end

function PuppetRecordPage:OnRefreshRecordItem(tr, ID)
    for k, v in pairs(self.items) do
        if v.transform == tr then
            v:refreshMe(self.ds[ID])
            return
        end
    end

    local pp = PuppetRecordItem:New(tr, handler(self, self.OnReplayClick))
    pp:refreshMe(self.ds[ID])
    table.insert(self.items, pp)
end

function PuppetRecordPage:setItems(items)
    self.ds = items
    self.SCView:ContinueScroll(#self.ds)
end

--回放
function PuppetRecordPage:OnReplayClick(item)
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

function PuppetRecordPage:SetActive(b)
    self.gameObject:SetActive(b)
end

return PuppetRecordPage

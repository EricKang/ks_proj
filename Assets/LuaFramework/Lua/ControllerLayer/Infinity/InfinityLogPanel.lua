local AsyncUI = require("Utils.AsyncUI")
local InfinityLogPanel = {}
local LuaResManager = require("Utils.LuaResManager")
local InfinityRankPanel = import(".InfinityRankPanel")
local ServerRecordItem = import(".ServerRecordItem")
local PRRecordItem = import(".PRRecordItem")
local StageConfig = import("Config.StageConfig")
InfinityLogPanel.__index = InfinityLogPanel

function InfinityLogPanel:New(transform, onBack, onBackHome, afterRequest, onloadcomplete)
    local self = {}
    setmetatable(self, InfinityLogPanel)
    self.transform = transform
    self.onBack = onBack
    self.onBackHome = onBackHome
    self.afterRequest = afterRequest
    self._uiClass = InfinityLogPanel
    return AsyncUI.begin(self, "ControllerLayer.Infinity.InfinityLogPanel", AsyncUI.pack(transform, onBack, onBackHome, afterRequest), onloadcomplete)
end

function InfinityLogPanel:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/infinity/PRecordItem",
        "UI/infinity/RecordItem"
    }, oncomplete)
end

function InfinityLogPanel:afterpreload(transform, onBack, onBackHome, afterRequest)



    self.transform = transform
    self.gameObject = transform.gameObject

    self.onBack = onBack
    self.onHomeBack = onBackHome
    self.afterRequest = afterRequest

    self.MsgRoot = self.transform:Find("LevelRecord/WorldRewardList")

    self.PRecordRoot = self.transform:Find("PRecord/PRecordList")

    self.SCView_Record = self.MsgRoot:GetComponent("SuperScrollViewController")

    self.SCView_PRecord = self.PRecordRoot:GetComponent("SuperScrollViewController")
    --rank返回
    self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackClick()
        end, true, false)
    )
    self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeClick()
        end, true, false)
    )

    LuaResManager:loadRes(
        "infinity",
        "RecordItem",
        AsyncUI.action(function(_prefab)
            self.Record_item = newObject(_prefab)
            self.Record_item.transform:SetParent(self.MsgRoot.transform)
        end, true, false)
    )

    LuaResManager:loadRes(
        "infinity",
        "PRecordItem",
        AsyncUI.action(function(_prefab)
            self.PRecord_item = newObject(_prefab)
            self.PRecord_item.transform:SetParent(self.PRecordRoot.transform)
        end, true, false)
    )

    self.SCView_Record:NewScroll(
        self.Record_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefreshMsg(Tr_item, _ItemId + 1)
        end, true, false)
    )
    self.SCView_PRecord:NewScroll(
        self.PRecord_item,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnPRMsg(Tr_item, _ItemId + 1)
        end, true, false)
    )
    self.PRecord_item:SetActive(false)

    self.Record_item:SetActive(false)

    self.PRItem = {}

    self.serRankItems = {}

    local perChest = self.transform:Find("SpecialChest")
    perChest:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onPerChestClick))
    self.perLight = perChest:Find("light").gameObject

    local serChest = self.transform:Find("AllServerChest")
    serChest:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onSerChestClick))
    self.serLight = serChest:Find("light").gameObject

    self.gameObject:SetActive(false)

    if isENChannel() then
        if getCurrentLan() == "English" then
            local rect_perChest = self.transform:Find("SpecialChest/tt"):GetComponent("RectTransform")
            local rect_serChest = self.transform:Find("AllServerChest/tt"):GetComponent("RectTransform")
            rect_perChest.sizeDelta = Vector2(190,56.86)
            rect_serChest.sizeDelta = Vector2(190,56.86 )
            local tr_prt =self.transform:Find("PRecord/tt/Text")
            local tr_lvrecord = self.transform:Find("LevelRecord/RecordBg/Bgtt/t")
            tr_prt.transform.localPosition = Vector3(-183.6,0.4,0)
            tr_lvrecord.transform.localPosition = Vector3(-182.2,1,0)
        end
    end

    return self

end

function InfinityLogPanel:Show(b)
    if b then
        GBIns:getInfinityLog(
            AsyncUI.action(function(data)
                self.gameObject:SetActive(true)

                self.PerList = data.user_logs
                self.SerList = data.logs
                DD:AddBackBtn(handler(self, self.onBackClick))
                if self.afterRequest ~= nil then
                    self.afterRequest()
                end
                self:refreshMe()
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )
    else
        self.gameObject:SetActive(false)
        DD:DelOneBackBtn()
    end
end

function InfinityLogPanel:refreshMe()
    self:refreshSerList()
    self:refreshPrList()
    self:refreshPersonalChest()
    self:refreshServerChest()
end

function InfinityLogPanel:refreshPersonalChest()
    self.perLight:SetActive(GBIns:checkInfinityPersonalReward())
end

function InfinityLogPanel:refreshServerChest()
    self.serLight:SetActive(GBIns:checkInfinityServerReward())
end

function InfinityLogPanel:onPerChestClick()
    if not GBIns:checkInfinityPersonalReward() then
        PopBox:ShowPopID(20205)
        return
    end

    local Rews = nil
    if GBIns.infinityInfo then
        Rews = GBIns.infinityInfo.stage_rews
    end
    local minId = 20000
    if type(Rews) == "table" then
        for k, v in pairs(Rews) do
            if tonumber(k) > minId then
                minId = tonumber(k)
            end
        end
    end
    local rewards = StageConfig.instance():getInfinityPersonalReward(minId + 1, GBIns.infinityInfo.level + 20000 - 1)
    if table.length(rewards) == 0 then
        PopBox:ShowPopID(20205)
    else
        local onConfirm = AsyncUI.action(function()
            GBIns:getPersonalInfinityReward(AsyncUI.action(function()
                self:refreshPersonalChest()
            end, true, false), AsyncUI.action(function()
            end, true, false))
        end, true, false)

        PopRewardBox:ShowRewards({rewards = rewards}, onConfirm)
    end
end

function InfinityLogPanel:onSerChestClick()
    if not GBIns:checkInfinityServerReward() then
        PopBox:ShowPopID(20205)
        return
    end

    local Rews = nil
    if GBIns.infinityInfo then
        Rews = GBIns.infinityInfo.server_rews
    end
    local minId = 20000
    if type(Rews) == "table" then
        for k, v in pairs(Rews) do
            if tonumber(k) > minId then
                minId = tonumber(k)
            end
        end
    end
    local rewards = StageConfig.instance():getInfinityServerReward(minId + 1, GBIns.infinitySerMax)
    if table.length(rewards) == 0 then
        PopBox:ShowPopID(20205)
    else
        local onConfirm = AsyncUI.action(function()
            GBIns:getServerInfinityReward(AsyncUI.action(function()
                self:refreshServerChest()
            end, true, false), AsyncUI.action(function()
            end, true, false))
        end, true, false)

        PopRewardBox:ShowRewards({rewards = rewards}, onConfirm)
    end
end

function InfinityLogPanel:refreshPrList()
    self.SCView_PRecord:ContinueScroll(#self.PerList)
end
function InfinityLogPanel:onBackClick()
    self:Show(false)
    if self.onBack ~= nil then
        self.onBack()
    end
end

function InfinityLogPanel:onBackHomeClick()
    if self.onHomeBack ~= nil then
        self.onHomeBack()
    end
end

function InfinityLogPanel:refreshSerList()
    self.SCView_Record:ContinueScroll(#self.SerList)
end

--刷新单个Item
function InfinityLogPanel:OnRefreshMsg(_transform, ID)
    for k, v in pairs(self.serRankItems) do
        if v.transform == _transform then
            v:refreshMe(self.SerList[ID])
            return
        end
    end

    local qi = ServerRecordItem:New(_transform)
    qi:refreshMe(self.SerList[ID])

    table.insert(self.serRankItems, qi)
end

function InfinityLogPanel:OnPRMsg(_transform, ID)
    for k, v in pairs(self.PRItem) do
        if v.transform == _transform then
            v:refreshMe(self.PerList[ID])
            return
        end
    end

    local qi = PRRecordItem:New(_transform)
    qi:refreshMe(self.PerList[ID])

    table.insert(self.PRItem, qi)
end


AsyncUI.install(InfinityLogPanel, "ControllerLayer.Infinity.InfinityLogPanel", 5, true)
return InfinityLogPanel

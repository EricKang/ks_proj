local ConsumeEvent = {}

ConsumeEvent.__index = ConsumeEvent

local ActiveConfig = import("Config.ActiveConfig")
local ItemDic = import("Config.ItemDic")
local consumeEventItem = import(".consumeEventItem")

function ConsumeEvent:New(tr)
    local self = {}
    setmetatable(self, ConsumeEvent)

    self.transform = tr
    self.gameObject = tr.gameObject

    local itemGo = self.transform:Find("item").gameObject
    itemGo:SetActive(false)

    self.scroll = self.transform:Find("scroll"):GetComponent("SuperScrollViewController")
    self.scroll:NewScroll(
        itemGo,
        0,
        function(Tr_item, _ItemId)
            self:onRefreshItem(Tr_item, _ItemId + 1)
        end
    )

    self.t1 = self.transform:Find("t1"):GetComponent("Text")
    self.t2 = self.transform:Find("t2"):GetComponent("Text")

    self.dataList = {}
    self:getList()
    self.items = {}

    return self
end

function ConsumeEvent:Show(b)
    if b then
        GBIns:getTotalCumulative(function()
            self.gameObject:SetActive(true)
            self:refreshPage()
        end, NOP)
    else
        self.gameObject:SetActive(b)
    end
end

function ConsumeEvent:refreshPage()
    self.scroll:ContinueScroll(#self.dataList)

    local gemCfg = ItemDic.instance():getItemCfgWithId(2)

    local evt = ActiveConfig.totalConsume
    local nextNum = 0
    if evt and evt.quests then
        nextNum = evt.quests[#evt.quests].goal_val
        for k, v in pairs(evt.quests) do
            if v.goal_val > GBIns.total_consume then
                nextNum = v.goal_val
                break
            end
        end
    end

    self.t1.text = GetUITransTex(11337) .. "<color=#FF3700>[" .. gemCfg.name .. "] x " .. GBIns.total_consume .. "</color>"
    local nextReq = nextNum - GBIns.total_consume
    if nextReq < 0 then
        nextReq = 0
    end
    self.t2.text = GetUITransTex(11338) .. "<color=#FF3700>[" .. gemCfg.name .. "] x " .. nextReq .. "</color>"
end

function ConsumeEvent:getList()
    table.Clear(self.dataList)
    local evt = ActiveConfig.totalConsume
    if evt and evt.quests then
        for k, v in pairs(evt.quests) do
            table.insert(self.dataList, v)
        end
    end
end

function ConsumeEvent:onRefreshItem(tr, id)
    for k, v in pairs(self.items) do
        if v.transform == tr then
            v:refreshMe(self.dataList[id])
            return
        end
    end

    local pp = consumeEventItem:New(tr, handler(self, self.getReward))
    pp:refreshMe(self.dataList[id])
    table.insert(self.items, pp)
end

function ConsumeEvent:getReward(pp)
    local userQuest = GBIns:getQuestWithQid(pp.data.cid)
    GBIns:completeQuest(
        userQuest.id,
        function(obj)
            PopRewardBox:ShowPopItems(
                obj,
                NOP
                --[[
                -- function()
                --     if obj.lvup ~= nil then
                --         local info = obj.lvup
                --         local team_lvupdata = {
                --             lv = info.lvupinfo.data.data.lv,
                --             exp = info.lvupinfo.data.data.exp,
                --             oldlv = info.lvupinfo.data.orginfo.oldlv,
                --             oldexp = info.lvupinfo.data.orginfo.oldexp,
                --             physic_old = info.org_physic,
                --             physic = info.new_physic
                --         }

                --         if team_lvupdata.lv > team_lvupdata.oldlv then --升级了
                --             TeamLvupAnimLayer:New(
                --                 self.parentTransform,
                --                 team_lvupdata,
                --                 function()
                --                     if GBIns:isRunningAnyLvupTuto() then --如果升级了，到了教程，跳转场景
                --                         SwitchToScene("MainScene")
                --                     end
                --                 end
                --             )
                --         end
                --     else
                --         EventDispatcher.instance():dispatchEvent("OnQuestCompleteUIEnd")
                --     end
                -- end
                ]]
            )

            self:refreshPage()
            --TeamLvupAnimLayer
        end,
        function()
            -- logError("领取失败")
        end
    )
end

return ConsumeEvent

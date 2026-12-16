local BossAchieveItem = {}

BossAchieveItem.__index = BossAchieveItem

local SimpleItem = import("..Bag.SimpleItem")
local EventDispatcher = require("Common.EventDispatcher")
function BossAchieveItem:New(go, afterGetClick)
    local self = {}
    setmetatable(self, BossAchieveItem)

    self.gameObject = go
    self.transform = self.gameObject.transform
    local tr = self.transform

    self.go_get = tr:Find("content/getBtn").gameObject
    self.go_get:SetActive(false)

    self.go_got = tr:Find("content/get").gameObject
    self.go_got:SetActive(false)

    self.go_notfinish = tr:Find("content/notGet").gameObject
    self.go_notfinish:SetActive(false)

    self.Name = tr:Find("content/title"):GetComponent("Text")
    
    self.Progress = tr:Find("content/per"):GetComponent("Text")

    self.Bar = tr:Find("content/cover"):GetComponent("Image")

    self.afterGetClick = afterGetClick

    --奖励
    self.items = {}

    self.questId = 0

    --获取
    tr:Find("content/getBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnGetClick()
        end
    )

    return self
end

function BossAchieveItem:SetItem(quest, questJo)
    self.go_get:SetActive(false)
    self.go_got:SetActive(false)
    self.go_notfinish:SetActive(false)

    self.quest = quest
    self.questJo = questJo

    self.questId = questJo.cid

    self.Name.text = questJo.name

    local v = questJo.goal_val
    if v == 0 then
        v = 1
    end

    

    --道具
    self.items = {}
    for i = 1, 3 do
        local _go = self.transform:Find("content/item" .. i).gameObject
        local si = SimpleItem:SetItem(_go.transform, 0, 0, nil, nil)
        si.gameObject:SetActive(false)
        table.insert(self.items, si)
    end

    local rewards = JS2Items(questJo.rewards)

    for i, item in ipairs(rewards) do
        local si = self.items[i]
        si.gameObject:SetActive(true)
        si:RefeshItem(item.count, item.id)
    end

    local progress = quest.num
    if progress > v then
        progress = v
    end

    if quest.state >= 2 then
        --已经领取
        self.go_got:SetActive(true)
        progress = v
    elseif quest.num >= v then
        --达成
        --未领取
        self.go_get.gameObject:SetActive(true)
    else
        --未达成
        self.go_notfinish:SetActive(true)
    end
    self.Progress.text = "" .. progress .. "/" .. v

    local perf = progress / v
    self.Bar.fillAmount = perf
end

function BossAchieveItem:OnGetClick()
    GBIns:completeQuest(
        self.quest.id,
        function(obj)

            --发送消息， 显示ui
            EventDispatcher.instance():dispatchEvent("ShowRewards",obj);
            self.afterGetClick()
        end,
        function()
        end
    )
end

return BossAchieveItem

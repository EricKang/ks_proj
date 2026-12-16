local CashRewardItem = {}

CashRewardItem.__index = CashRewardItem
--local LuaResManager = require("Utils.LuaResManager")

--local QuestJoDic = require "Config.QuestConfig"
local ItemDic = require "Config.ItemDic"
--local SimpleItem = import("..Bag.SimpleItem")

function CashRewardItem:New(Transform, data, quests, index, onclick)
    local self = {}
    setmetatable(self, CashRewardItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.data = data
    self.quests = quests
    self.onClick = onclick
    self.tr_content = self.transform:Find("content")
    --self.title = self.tr_content:Find("name"):GetComponent("Text")
    self.go_canOpen = self.tr_content:Find("canOpen").gameObject
    self.go_Opened = self.tr_content:Find("Opened").gameObject
    self.icon = self.tr_content:Find("img"):GetComponent("Image")
    --self.money = self.tr_content:Find("money"):GetComponent("Text")
    self.price = self.tr_content:Find("price"):GetComponent("Text")
    self.go_Choose = self.tr_content:Find("Choose").gameObject
    self.go_Choose:SetActive(false)
    
    self.itemBtn =
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnGetClick()
        end
    )

    self:refeshMe(self.data, self.quests, index)
  
end

function CashRewardItem:refeshMe(data, quests, index)
    self.go_canOpen:SetActive(false)
    self.go_Opened:SetActive(false)
    self.index = index
    local state = 0
    local total = 0
    if data ~= nil then
        --self.title.text = data.qdesc
        self.price.text = string.format(GetUITransTex(11342),data.goal_val)
        --self.money.text = CASHTAG)
        --[[for k,v in pairs(quests) do
            
        end
        --]]
       --[[ local userQuset = GBIns:getQuestWithQid(self.qid)
        if userQuset == nil then
            local isFinish = GBIns:getFinishedQuestWithQid(self.qid)
            if isFinish then
                userQuset = {}
                userQuset.num = goalVal
                userQuset.state = 2
            else
                userQuset = {}
                userQuset.num = 0
                userQuset.state = 1
            end
        end
        --]]

        if #quests >= 1 then
             for k, v in pairs(quests) do
                 if data.cid == v.qid then
                    state = v.state
                     self.quest_id = v.id
                     break
                end
             end
    
            if state == 1 then
                if self.data.icon < 10 then
                    self.icon.sprite = DD.SkillAtlas:get_Item("recharge_0" .. self.data.icon)
                else
                    self.icon.sprite = DD.SkillAtlas:get_Item("recharge_" .. self.data.icon)
                end
                self.go_canOpen:SetActive(true)
                self.go_Opened:SetActive(false)
                self.isCanOpen = true
                self.isAllBtnHide = false
            elseif state == 3 then
                if self.data.icon < 10 then
                    self.icon.sprite = DD.SkillAtlas:get_Item("recharge_open_0" .. self.data.icon)
                else
                    self.icon.sprite = DD.SkillAtlas:get_Item("recharge_open_" .. self.data.icon)
                end
                self.go_canOpen:SetActive(false)
                self.go_Opened:SetActive(true)
                self.isCanOpen = false
                self.isAllBtnHide = true
            else
                if self.data.icon < 10 then
                    self.icon.sprite = DD.SkillAtlas:get_Item("recharge_0" .. self.data.icon)
                else
                    self.icon.sprite = DD.SkillAtlas:get_Item("recharge_" ..self.data.icon)
                end
                self.go_canOpen:SetActive(false)
                self.go_Opened:SetActive(false)
                self.isCanOpen = false
                self.isAllBtnHide = false
            end
        else
            if self.data.icon < 10 then
                self.icon.sprite = DD.SkillAtlas:get_Item("recharge_0" .. self.index)
            else
                self.icon.sprite = DD.SkillAtlas:get_Item("recharge_" .. self.index)
            end
            self.go_canOpen:SetActive(false)
            self.go_Opened:SetActive(false)
            self.isCanOpen = false
            self.isAllBtnHide = false
        end
    end
    return self
end


function CashRewardItem:OnGetClick()
    self.onClick(self)
end

return CashRewardItem

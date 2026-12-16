local consumeEventItem = {}

consumeEventItem.__index = consumeEventItem

local ItemDic = import("Config.ItemDic")

function consumeEventItem:New(tr, onGetClick) 
    local self = {};    
    setmetatable(self, consumeEventItem);

    self.transform = tr
    self.gameObject = tr.gameObject
    self.onGetClick = onGetClick

    self.closeGo = self.transform:Find("close").gameObject
    self.canGo = self.transform:Find("can").gameObject
    self.openGo = self.transform:Find("open").gameObject

    self.t = self.transform:Find("t"):GetComponent("Text")

    self.canGo:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if self.onGetClick ~= nil then
            self.onGetClick(self)
        end
    end)
    return self;
end

function consumeEventItem:refreshMe(data)
    self.data = data
    if data then
        self.gameObject:SetActive(true)
        self.closeGo:SetActive(false)
        self.canGo:SetActive(false)
        self.openGo:SetActive(false)

        self.qid = data.cid

        local gemCfg = ItemDic.instance():getItemCfgWithId(2)

        local goalVal = data.goal_val
        local userQuset = GBIns:getQuestWithQid(self.qid)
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

        local num = GBIns.total_consume

        if num >= goalVal then
            if userQuset.state == 1 then
                --未领取
                self.canGo:SetActive(true)
                self.t.text = GetUITransTex(10033) .. "[" .. gemCfg.name .. "] x " .. goalVal
                self.t.color = Color(0, 255, 255, 255)
            else
                --已领取
                self.openGo:SetActive(true)
                self.t.text = GetUITransTex(11339)
                self.t.color = Color(161, 161, 161, 255)
            end
        else
            --未达成
            self.closeGo:SetActive(true)
            self.t.text = GetUITransTex(10033) .. "[" .. gemCfg.name .. "] x " .. goalVal
            self.t.color = Color(255, 255, 255, 255)
        end
    else
        self.gameObject:SetActive(false)
    end
end



return consumeEventItem
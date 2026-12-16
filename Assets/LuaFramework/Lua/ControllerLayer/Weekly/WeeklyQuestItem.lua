local WeeklyQuestItem = {}


WeeklyQuestItem.__index = WeeklyQuestItem

function WeeklyQuestItem:New(transform, onJump) 
    local self = {};    
    setmetatable(self, WeeklyQuestItem);

    self.transform = transform
    self.gameObject = transform.gameObject

    self.onJump = onJump

    local content = transform:Find("content")
    self.titleTxt = content:Find("title"):GetComponent("Text")
    self.infoTxt = content:Find("info"):GetComponent("Text")
    self.perTxt = content:Find("per"):GetComponent("Text")

    self.notGetGo = content:Find("notGet").gameObject
    self.goBtn = content:Find("goBtn").gameObject
    self.goFinish = content:Find("finish").gameObject

    self.goBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if self.onJump ~= nil then
            self.onJump(self.qData)
        end
    end)

    self.slider = content:Find("cover"):GetComponent("Image")

    return self;
end

function WeeklyQuestItem:refreshMe(data)
    self.qData = data

    self.qid = self.qData.cid
    local gbq = GBIns:getQuestWithQid(self.qid)
    
    local nowNum = 0
    if gbq ~= nil then
        nowNum = gbq.num
    end

    self.perTxt.text = nowNum .. "/" .. self.qData.goal_val
    self.slider.fillAmount = nowNum / self.qData.goal_val

    self.titleTxt.text = data.name
    self.infoTxt.text = data.qdesc

    self.notGetGo:SetActive(false)
    self.goBtn:SetActive(false)
    self.goFinish:SetActive(false)

    if nowNum >= self.qData.goal_val then
        self.goFinish:SetActive(true)
    else
        local canJump = false
        if not string.IsNullOrEmpty(self.qData.skip_to) then
            local SkipInfo = {}
            local src_arr = string.split(self.qData.skip_to, "|")
            for k2, v2 in pairs(src_arr) do
                table.insert(SkipInfo, tonumber(v2))
            end

            local ItemGet = import("ControllerLayer/TwoStageBox/ItemGet/ItemGet")
            canJump = ItemGet.checkCanJump({source_type = SkipInfo[1], source_par = SkipInfo[2]})
        end

        if canJump then
            self.goBtn:SetActive(true)
        else
            self.notGetGo:SetActive(true)
        end
    end
end

return WeeklyQuestItem
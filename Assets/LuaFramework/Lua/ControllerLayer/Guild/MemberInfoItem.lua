local MemberInfoItem = {}

MemberInfoItem.__index = MemberInfoItem

local PortraitConfig = import("Config.PortraitConfig")

function MemberInfoItem:New(transform, onClickEvent)
    local self = {}
    setmetatable(self, MemberInfoItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onClickEvent = onClickEvent

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onClick))

    self.name = transform:Find("name"):GetComponent("Text")
    self.score = transform:Find("score"):GetComponent("Text")
    self.lv = transform:Find("lv"):GetComponent("Text")
    self.go_online =self.transform:Find("online").gameObject
    self.go_outline =self.transform:Find("outline").gameObject
    self.lastTime = self.go_outline.transform:Find("t"):GetComponent("Text")
    self.job = transform:Find("job"):GetComponent("Text")

    self.headBlank = transform:Find("Head/blank"):GetComponent("Image")
    self.headIcon = transform:Find("Head/handicon"):GetComponent("Image")

    self.jobStr = {GetUITransTex(10939), "", "", GetUITransTex(10938), GetUITransTex(10937)}
    return self
end

function MemberInfoItem:refreshMe(data)
    self.data = data
    self.id = data.id

    self.name.text = data.nickname or ""
    self.lv.text = "Lv-" .. data.lv
    self.score.text = data.guild_score
    self.job.text = self.jobStr[data.job + 1]

    if data.online then
        self.go_online:SetActive(true)
        self.go_outline:SetActive(false)
    else
        self.go_online:SetActive(false)
        self.go_outline:SetActive(true)
        local offlineInterval = GBIns:GetServerTime() - (self.data.login_time or 0)
        local rs = timestamp2Common(offlineInterval)
        local str = ""
        if rs.day < 1 then
            if rs.hour < 1 then
                str = string.format(GetUITransTex(10175), "" .. rs.minute)
            else
                str = string.format(GetUITransTex(10176), "" .. rs.hour)
            end
        else
            if rs.day >= 7 then
                str = GetUITransTex(10731)
            else
                str = string.format(GetUITransTex(10177), "" .. rs.day)
            end
        end
        self.lastTime.text = str
    end

    --获取当前头像框
    local HandBlankID = data.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(HandBlankID)
    self.headBlank.sprite = DD.HeroAtlas[questJo.icon]

    --获取当前头像
    local HandID = data.head
    local questJo2 = PortraitConfig.instance():getCfgWithId(HandID)
    self.headIcon.sprite = DD.HeroAtlas[questJo2.icon]
end

function MemberInfoItem:onClick()
    if self.onClickEvent ~= nil then
        self.onClickEvent(self)
    end
end

return MemberInfoItem

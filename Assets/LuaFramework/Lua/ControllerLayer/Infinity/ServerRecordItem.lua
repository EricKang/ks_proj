local ServerRecordItem = {}

local ItemDic = import("Config.ItemDic")
local PortraitConfig = import("Config.PortraitConfig")
local StageConfig = import("Config.StageConfig")

ServerRecordItem.__index = ServerRecordItem

function ServerRecordItem:New(Transform)
    local self = {}
    setmetatable(self, ServerRecordItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject

    self:Init()

    return self
end

function ServerRecordItem:Init()
    self.msgTex = self.transform:Find("Text"):GetComponent("Text")
    self.timeTxt = self.transform:Find("TimeText"):GetComponent("Text")
    self.msgTex.text = ""
    self.timeTxt.text = ""
    self.headBlank = self.transform:Find("Head/blank"):GetComponent("Image")
    self.headIcon = self.transform:Find("Head/handicon"):GetComponent("Image")
end

function ServerRecordItem:refreshMe(_data)
    local uname = _data.uname
    local sid = _data.stageid
    local levelNum = tonumber(_data.stageid) - 20000
    local rewards = StageConfig.instance().infSerRewards[tostring(sid)]
    local rewardStr = ""
    if rewards ~= nil then
        local item = rewards[1]
        local id = item.id
        local itemJo = ItemDic.instance():getItemCfgWithId(id)
        rewardStr = itemJo.name .. " x " .. item.count
        self.msgTex.text = string.format(GetUITransTex(10882), uname, levelNum, levelNum, rewardStr)
    else
        self.msgTex.text = string.format(GetUITransTex(10896), uname, levelNum, levelNum)
    end

    --获取当前头像框
    local fhead = _data.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(fhead)
    if questJo then
        self.headBlank.sprite = DD.HeroAtlas[questJo.icon]
    end

    --获取当前头像
    local head = _data.head
    local questJo = PortraitConfig.instance():getCfgWithId(head)
    if questJo then
        self.headIcon.sprite = DD.HeroAtlas[questJo.icon]
    end

    local time = _data.createtime
    if time ~= nil then
        local timeInterval = GBIns:GetServerTime() - (time or 0)
        local rs = timestamp2Common(timeInterval)
        local str = ""
        -- if rs.year < 1 then
        --     if rs.month < 1 then
        if rs.day < 1 then
            if rs.hour < 1 then
                str = GetUITransTex(10886)
            else
                str = string.format(GetUITransTex(10885), rs.hour)
            end
        else
            if rs.day <= 30 then
                str = string.format(GetUITransTex(10883), rs.day)
            else
                str = timeStampToDay(time, "-")
            end
        end
        --     else
        --         str = rs.month .. "æœˆå‰�"
        --     end
        -- else
        --     str = rs.year.. " å¹´å‰�"
        -- end
        self.timeTxt.text = str
    end
end

return ServerRecordItem

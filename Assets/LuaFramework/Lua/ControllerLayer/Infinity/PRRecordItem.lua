local PRRecordItem = {}

local StageConfig = import("Config.StageConfig")
local ItemDic = import("Config.ItemDic")

PRRecordItem.__index = PRRecordItem

function PRRecordItem:New(Transform)
    local self = {}
    setmetatable(self, PRRecordItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject

    self:Init()

    return self
end

function PRRecordItem:Init()
    self.msgTex = self.transform:Find("Text"):GetComponent("Text")
    self.timeTxt = self.transform:Find("TimeText"):GetComponent("Text")
    self.msgTex.text = ""
    self.timeTxt.text = ""
end

function PRRecordItem:refreshMe(_data)
    local uname = GBIns.nickname
    local sid = _data.stageid
    local levelNum = tonumber(_data.stageid) - 20000
    local rewards = StageConfig.instance().infPerRewards[tostring(sid)]
    local rewardStr = ""
    if rewards ~= nil then
        local item = rewards[1]
        local id = item.id
        local itemJo = ItemDic.instance():getItemCfgWithId(id)
        rewardStr = itemJo.name .. " x " .. item.count
    end

    self.msgTex.text = string.format(GetUITransTex(10881), uname, levelNum, rewardStr)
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
        --         str = rs.month .. "月剝"
        --     end
        -- else
        --     str = rs.year.. " 年剝"
        -- end
        self.timeTxt.text = str
    end
end

return PRRecordItem

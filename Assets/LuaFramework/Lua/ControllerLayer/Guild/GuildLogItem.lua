local GuildLogItem = {}

GuildLogItem.__index = GuildLogItem

function GuildLogItem:New(transform, onClick)
    local self = {}
    setmetatable(self, GuildLogItem)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.infoTxt = self.transform:Find("t"):GetComponent("Text")
    self.timeTxt = self.transform:Find("time"):GetComponent("Text")

    return self
end

--1.加入，2.离开，3.踢出，4.升级，5 任命职务，6 修改图标，7 修改简介
function GuildLogItem:refreshMe(data)
    self.data = data

    local uiTransids = {10952, 10953, 10954, 10955, 10956, 10957, 10958}

    local logType = data.ltype

    if logType == 5 then
        local jobStr = {GetUITransTex(10939), "", "", GetUITransTex(10938), GetUITransTex(10937)}
        data.parm2 = jobStr[(tonumber(data.parm2) or 0) + 1]
    end

    self.infoTxt.text = string.format(GetUITransTex(uiTransids[logType]), data.parm1 or "", data.parm2 or "", data.parm3 or "")
    local time = data.createtime
    if time ~= nil then
        local timeInterval = GBIns:GetServerTime() - (time or 0)
        local rs = timestamp2Common(timeInterval)
        local str = ""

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
        self.timeTxt.text = str
    else
        self.timeTxt.text = ""
    end
end

return GuildLogItem

local BaseVisitLogItem = {}

BaseVisitLogItem.__index = BaseVisitLogItem

local PortraitConfig = import("Config.PortraitConfig")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")
local UnitConfig = import("Config.UnitConfig")

function BaseVisitLogItem:New(tr)
    local self = {}
    setmetatable(self, BaseVisitLogItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.msgTex = self.transform:Find("info"):GetComponent("Text")
    self.timeTxt = self.transform:Find("time"):GetComponent("Text")
    self.msgTex.text = ""
    self.timeTxt.text = ""
    self.headBlank = self.transform:Find("Head/blank"):GetComponent("Image")
    self.headIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    return self
end

function BaseVisitLogItem:refreshMe(_data)
    local uname = _data.uname
    local roomId = GBIns.base_open_visit
    local bid = math.floor(roomId / 100)

    local cfg = NewBaseBuildConfig.instance():getCfgWithId(bid)

    local time = _data.visit_time
    local str = ""
    if time ~= nil then
        local timeInterval = GBIns:GetServerTime() - (time or 0)
        local rs = timestamp2Common(timeInterval)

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
        self.timeTxt.text = str
    end

    local heroName = ""

    local unitJo = UnitConfig.instance():getHeroCfgById(_data.hid)
    if unitJo then
        heroName = unitJo.name
    end

    local nameArr = {
        t10101 = GetUITransTex(10745),
        t10401 = GetUITransTex(11180), 
        t10402 = GetUITransTex(11181),  
        t10403 = GetUITransTex(11182)
    }

    local rid = _data.room_id or "10101"
    self.msgTex.text = string.format(GetUITransTex(10734), str, uname, nameArr["t" .. rid])

    -- self.msgTex.text = GetUITransTex(10615) .. uname .. GetUITransTex(10734) .. cfg.name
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
end

return BaseVisitLogItem

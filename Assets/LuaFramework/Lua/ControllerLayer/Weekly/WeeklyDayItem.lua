local WeeklyDayItem = {}

local ItemDic = import("Config.ItemDic")

WeeklyDayItem.__index = WeeklyDayItem

function WeeklyDayItem:New(transform, day, onClick, checkState) 
    local self = {};    
    setmetatable(self, WeeklyDayItem);

    self.transform = transform
    self.gameObject = transform.gameObject
    self.day = day
    self.onClick = onClick
    self.checkState = checkState

    self.selected = transform:Find("selected").gameObject
    self.icon = transform:Find("icon"):GetComponent("Image")
    self.num = transform:Find("num"):GetComponent("Text")
    self.day1 = transform:Find("day1"):GetComponent("Text")
    self.day2 = transform:Find("day2"):GetComponent("Text")
    self.canGet = transform:Find("canget").gameObject
    self.got = transform:Find("got").gameObject
    self.lock = transform:Find("lock").gameObject

    self.day1.text = "DAY " .. day
    self.day2.text = day

    self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if self.onClick then
            self.onClick(self.day)
        end
    end)
    
    return self;
end

function WeeklyDayItem:refreshMe(reward)
    local itemJo = ItemDic.instance():getItemCfgWithId(reward.id)
    self.icon.sprite = DD.SkillAtlas[itemJo.icon]
    self.num.text = reward.count

    self:refreshState()
end

function WeeklyDayItem:refreshState()
    local serverStamp = GBIns:getServerDateStamp()
    local weekNow = tonumber(os.date("%w", serverStamp))
    if weekNow == 0 then
        weekNow = 7
    end

    self.canGet:SetActive(false)
    self.got:SetActive(false)
    self.lock:SetActive(false)

    if self.day > weekNow then
        self.lock:SetActive(true)
    else
        local state = self.checkState(nil, self.day)
        if state == 1 then
            self.canGet:SetActive(true)
        elseif state == 2 then
            self.got:SetActive(true)
        end
    end
end

function WeeklyDayItem:makeSelect(b)
    self.selected:SetActive(b)
end

return WeeklyDayItem
local BaseVisitItem = {}

BaseVisitItem.__index = BaseVisitItem
local NewBaseBuildConfig =import("Config.NewBaseBuildConfig")
function BaseVisitItem:New(tr, rid, requestEnd)
    local self = {}
    setmetatable(self, BaseVisitItem)

    self.roomId = rid
    self.transform = tr
    self.gameObject = tr.gameObject
    self.requestEnd = requestEnd

    self.bid = math.floor(self.roomId / 100)

    self.lock = tr:Find("lock").gameObject
    self.unlock = tr:Find("unlock").gameObject
    self.btnOpen = tr:Find("btnOpen").gameObject
    self.Opening = tr:Find("Opening").gameObject

    self.btnOpen:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.changeVisit))
    return self
end

function BaseVisitItem:changeVisit()
    local nowname =nil
    local lastname = nil
    local nameArr = {
        t10101 = GetUITransTex(10745),
        t10401 = GetUITransTex(11180), 
        t10402 = GetUITransTex(11181),  
        t10403 = GetUITransTex(11182)
    }
    local nowId = GBIns.base_open_visit
    local nextId = self.roomId
    nowname = nameArr["t" .. nowId]
    lastname = nameArr['t' .. nextId]

    if lastname~=nil and nowname~=nil then
        PopTalkBox:ShowContentWithIdAndItemifno(10062,nowname,lastname,function()
            GBIns:changeVisitRoom(
                self.bid,
                self.roomId,
                function()
                    self.requestEnd()
                end,
                NOP
            )
        end)
    else
        GBIns:changeVisitRoom(
            self.bid,
            self.roomId,
            function()
                self.requestEnd()
            end,
            NOP
        )
    end
    

 
end

function BaseVisitItem:refreshState()
    local building = GBIns:getBuildingByBid(self.bid)
    if building == nil then
        self.unlock:SetActive(false)
        self.lock:SetActive(true)
        self.btnOpen:SetActive(false)
        self.Opening:SetActive(false)
    else
        local room = building:getRoomByRid(self.roomId)
        if room then
            self.unlock:SetActive(true)
            self.lock:SetActive(false)
            self.btnOpen:SetActive(GBIns.base_open_visit ~= self.roomId)
            self.Opening:SetActive(GBIns.base_open_visit == self.roomId)
        else
            self.unlock:SetActive(false)
            self.lock:SetActive(true)
            self.btnOpen:SetActive(false)
            self.Opening:SetActive(false)
        end
    end
end

return BaseVisitItem

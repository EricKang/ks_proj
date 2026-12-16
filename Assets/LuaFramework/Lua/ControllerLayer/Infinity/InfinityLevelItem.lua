local InfinityLevelItem = {}

local InfinityRole = import(".InfinityRole")
local UnitConfig = import("Config.UnitConfig")
InfinityLevelItem.__index = InfinityLevelItem

function InfinityLevelItem:New(transform, onBattleClick, onCheckRecord)
    local self = {}
    setmetatable(self, InfinityLevelItem)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.onBattleClick = onBattleClick
    self.onCheckRecord = onCheckRecord

    self.floor = self.transform:Find("floor")
    self.roles = {}

    local cvs = self.transform:Find("cvs")

    self.stepTxt = cvs:Find("step/t"):GetComponent("Text")
    self.cover = cvs:Find("black").gameObject

    self.curGo = cvs:Find("currentBtn").gameObject

    self.warning = self.curGo.transform:Find("warning"):GetComponent("Image")

    self.btnRestart = cvs:Find("btnRestart").gameObject
    self.btnRestart:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onBattleClick then
                self.onBattleClick(self)
            end
        end
    )

    self.btnStart = cvs:Find("currentBtn/btnStart").gameObject
    self.startEnt = self.btnStart.transform:Find("ent"):GetComponent("Text")
    self.btnStart:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            if self.onBattleClick then
                self.onBattleClick(self)
            end
        end
    )

    cvs:Find("btnRecord"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self.onCheckRecord(self.data.id)
        end
    )
    return self
end

function InfinityLevelItem:refreshMe(data)
    self.data = data
    for k, v in pairs(self.roles) do
        destroy(v.gameObject)
    end

    table.Clear(self.roles)

    local npc = data.Npc

    for k, v in pairs(npc) do
        local hjo = UnitConfig.instance():getCfgWithId(v)
        if hjo ~= nil then
            local role = InfinityRole:New({hid = hjo.sid}, self.floor, k, #npc)
            table.insert(self.roles, role)
        else
            print("npc is null " .. v)
        end
    end

    local nowStageId = GBIns:getCurInfinityLevel() + 20000
    

    self.curGo:SetActive(false)
    self.btnRestart:SetActive(false)
    self.cover:SetActive(false)

    self.stepTxt.text = string.format(GetUITransTex(10867), data.id - 20000)

    if data.id > nowStageId then
        self.cover:SetActive(true)
    elseif data.id == nowStageId then
        self.cover:SetActive(true)
        self.curGo:SetActive(true)
        if nowStageId % 10 == 0 then
            self.warning.color = Color(1, 1, 1, 1)
            self.startEnt.text = "Danger Zone"
        else
            self.startEnt.text = "Start"
            self.warning.color = Color(1, 1, 1, 0.4)
        end
    else
        self.btnRestart:SetActive(true)
    end
end

return InfinityLevelItem

local SecretItem = {}

SecretItem.__index = SecretItem

local SimpleItem = import("..Bag.SimpleItem")
local StageDic = require "Config.StageConfig"
function SecretItem:New(go, onSubSelected, onShowInfoClick)
    local self = {}
    setmetatable(self, SecretItem)

    self.gameObject = go
    self.transform = self.gameObject.transform
    local tr = self.transform

    self.go_sub = tr:Find("sub").gameObject
    self.goLock = tr:Find("sub/lock").gameObject

    self.subs = {}

    self.Limit = tr:Find("sub/lock/time"):GetComponent("Text")
    self.Name = tr:Find("sub/name"):GetComponent("Text")
    self.goOpen = self.Name.gameObject
    self.Recomend = tr:Find("sub/recomend"):GetComponent("Text")

    self.onSubselected = onSubSelected
    self.onShowInfoClick = onShowInfoClick

    self.StageId = 0
    self.cost = tr:Find("sub/cost"):GetComponent("Text")
    self.go_select = tr:Find("sub/selected").gameObject
    self.go_select:SetActive(false)

    self.go_half = tr:Find("sub/half").gameObject
    self.go_all = tr:Find("sub/all").gameObject

    self.infoData = nil

    self.items = {}
    for i = 1, 3 do
        local _go = self.transform:Find("sub/Items/i" .. i).gameObject
        local si = SimpleItem:SetItem(_go.transform, 0, 0, 1, nil, nil)
        si.gameObject:SetActive(false)
        table.insert(self.items, si)
    end

    --详情
    local infoBtn =
        tr:Find("sub/btnInfo"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onInfoBtnClick()
        end
    )
    self.infoBtn=tr:Find("sub/btnInfo").gameObject;

    --选择
    self.btn = tr:Find("sub/bg"):GetComponent("JButton")
    self.btn:SetOnClickLuaCallback(
        function()
            self:OnSelectClick()
        end
    )   

    return self
end

function SecretItem:SetItem(stage, startTime, iData)
    self.Stage = stage
    self.infoData = iData

    local serverTime = GBIns:GetServerTime()
    if serverTime > startTime then
        self.IsOpen = true
    end

    local stageJo = StageDic.instance():getCfgWithId(stage.id)
    if self.IsOpen then
        if GBIns:isStageUnlock(stageJo.id) then
            self.Limit.text = ""
            self.goOpen:SetActive(true)
            self.goLock:SetActive(false)
            self.btn.enabled = true
        else

            local stageJo2 = StageDic.instance():getCfgWithId(stageJo.unlock)

            self.Limit.text = string.format(GetUITransTex(11068),stageJo2.name);
            self.goOpen:SetActive(false)
            self.goLock:SetActive(true)
            self.btn.enabled = false
        end
    else
        local left = startTime - serverTime
        self.Limit.text = getTimeCommonStr(left)
        self.goOpen:SetActive(false)
        self.goLock:SetActive(true)
        self.btn.enabled = false
    end
    self.infoBtn:SetActive(self.IsOpen);

    self.Name.text = stage.name
    self.StageId = stage.id
    self.StageCost = stage.cost
    -- self.cost.text = GetUITransTex(10371) .. ":" .. cost


    if stageJo then
        if stageJo.npc_lv == 255 then
            self.Recomend.text = GetUITransTex(10368) .. " LV-" ..GBIns.lv
        else
            self.Recomend.text = GetUITransTex(10368) .. " LV-" .. stageJo.npc_lv
        end
    end



    --掉落
    local drops = JS2Items(stage.win_rewards or "")

    local max = #drops
    if max > 3 then
        max = 3
    end
    local st = GBIns:getStageWithSId(self.StageId)
    for i = 1, max do
        local si = self.items[i]
        si.gameObject:SetActive(true)
        si:RefeshItem(drops[i].count, drops[i].id)
        if st and st.cond1 > 0 then
            si:SetGet(true)
        else
            si:SetGet(false)
        end
    end

    self.go_half:SetActive(false)
    self.go_all:SetActive(false)
    --开启情况
    if st then
        if st.cond2 > 0 then
            self.go_all:SetActive(true)
        elseif st.cond1 > 0 then
            self.go_half:SetActive(true)
        end
    end
end

function SecretItem:OnSelectClick()
    self:MakeSelected(true)
end

function SecretItem:MakeSelected(b)
    if b then
        self.onSubselected(self.Stage)
    end
    self.go_select:SetActive(b)
end

function SecretItem:onInfoBtnClick()
    self.onShowInfoClick(self.infoData)
end

return SecretItem

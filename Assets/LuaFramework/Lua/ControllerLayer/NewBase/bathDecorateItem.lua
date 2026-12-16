local bathDecorateItem = {}

local ItemDic = import("Config.ItemDic")

bathDecorateItem.__index = bathDecorateItem

function bathDecorateItem:New(tr, onClick)
    local self = {}
    setmetatable(self, bathDecorateItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.onClick = onClick

    self.building = GBIns:getBuildingByBid(104)

    self.inUseGo = self.transform:Find("unlock/inUse").gameObject
    self.unUseGo = self.transform:Find("unlock/unUse").gameObject

    self.nameTxt = self.transform:Find("unlock/name"):GetComponent("Text")
    self.timeTxt = self.transform:Find("unlock/time"):GetComponent("Text")
    self.outputIcon = self.transform:Find("unlock/output/icon"):GetComponent("Image")
    self.outputTxt = self.transform:Find("unlock/output/num"):GetComponent("Text")
    self.costTxt = self.transform:Find("unlock/unUse/num"):GetComponent("Text")
    self.costIcon = self.transform:Find("unlock/unUse/icon"):GetComponent("Image")

    self.outputGo = self.transform:Find("unlock/output").gameObject
    self.costGo = self.transform:Find("unlock/unUse").gameObject

    self.icon = self.transform:Find("unlock/icon"):GetComponent("Image")

    self.jbt = self.transform:GetComponent("JButton")
    self.jbt:SetOnClickLuaCallback(
        function()
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end
    )

    return self
end

function bathDecorateItem:refreshMe(cfg, rid, dtype)
    self.cfg = cfg
    self.did = cfg.id
    local room = self.building:getRoomByRid(rid)
    local useTime = 0
    for k, v in pairs(room.decorates) do
        if tonumber(v.id) == self.did then
            useTime = v.rew_time
            break
        end
    end

    self.inUseGo:SetActive(false)
    self.unUseGo:SetActive(false)
    self.jbt.enabled = false

    local img_name = self.cfg.icon
    self.icon.sprite = LG.AssetMgr.LoadAbSprite("eventbanner_"..img_name, img_name, "EventBanner")

    local roomUseDecorate = room:getUsingDecorate(cfg.type)
    if roomUseDecorate == nil then
        if cfg.is_default == 1 then
            self.inUseGo:SetActive(true)
        else
            self.unUseGo:SetActive(true)
            self.jbt.enabled = true
        end
    else
        if roomUseDecorate.id == self.did then
            self.inUseGo:SetActive(true)
        else
            self.unUseGo:SetActive(true)
            self.jbt.enabled = true
        end
    end
    
    --剩余时间
    local duration = cfg.duration or 0
    local now = GBIns:GetServerTime()
    local passTime = now - useTime
    local leftTime = duration - passTime
    if leftTime < 0 then
        leftTime = 0
    end

    self.nameTxt.text = cfg.name
    if not string.IsNullOrEmpty(cfg.output) then
        self.outputGo:SetActive(true)
        local outputItem = JSToItem(cfg.output)
        local itemCfg = ItemDic.instance():getItemCfgWithId(outputItem.id)
        self.outputIcon.sprite = DD.SkillAtlas[itemCfg.icon]
        self.outputTxt.text = outputItem.count .. "/6" .. GetUITransTex(10735)
    else
        self.outputGo:SetActive(false)
    end
    if not string.IsNullOrEmpty(cfg.cost) then
        self.costGo:SetActive(true)
        local costItem = JSToItem(cfg.cost)
        local itemCfg = ItemDic.instance():getItemCfgWithId(costItem.id)
        self.costIcon.sprite = DD.SkillAtlas[itemCfg.icon]
        self.costTxt.text = costItem.count
    else
        self.costGo:SetActive(false)
    end

    if string.IsNullOrEmpty(cfg.duration) then
        self.timeTxt.text = ""
    else
        if leftTime <= 0 then
            self.timeTxt.text = getTimeCommonStr3(cfg.duration)
        else
            local rs = timestamp2Common(leftTime)
            self.timeTxt.text = formatTime(rs.hour) .. ":" .. formatTime(rs.minute)
        end
    end
end

return bathDecorateItem

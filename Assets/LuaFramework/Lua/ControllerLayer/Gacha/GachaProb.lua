local GachaProb = {}

GachaProb.__index = GachaProb

local GachaConfig = import("Config.GachaConfig")
local GachaProbItem = import(".GachaProbItem")
local CardPoolConfig = import "Config.CardPoolConfig"

function GachaProb:New(tr)
    local self = {}
    setmetatable(self, GachaProb)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.go_select1_1 = self.transform:Find("btn1/img1").gameObject
    self.go_select1_2 = self.transform:Find("btn1/img2").gameObject

    self.go_select2_1 = self.transform:Find("btn2/img1").gameObject
    self.go_select2_2 = self.transform:Find("btn2/img2").gameObject
    self.transform:Find("btn1"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:ShowInfo(1)
        end
    )
    self.transform:Find("btn2"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:ShowInfo(2)
        end
    )

    self.go_list1 = tr:Find("List2").gameObject
    self.go_list2 = tr:Find("List").gameObject

    self.trAll = tr:Find("List/Mask/List/all/bg")
    self.heroContent = tr:Find("List/Mask/List/hero/content")
    self.dressContent = tr:Find("List/Mask/List/dress/content")
    self.fragContent = tr:Find("List/Mask/List/fragment/content")

    self.fragTitle = tr:Find("List/Mask/List/line3").gameObject
    self.fragGo =tr:Find("List/Mask/List/fragment").gameObject

    self.zigcoinTitle = tr:Find("List2/Mask/List/line5").gameObject
    self.zigcoinGo = tr:Find("List2/Mask/List/zigcoin").gameObject
    self.coinContent = tr:Find("List2/Mask/List/zigcoin/content")

    self.colTag1 = self.trAll:Find("text1")
    self.colTag2 = self.trAll:Find("text2")
    self.colTag3 = self.trAll:Find("text3")
    self.colTag4 = self.trAll:Find("text9") --碎片情报

    self.allBgImg = self.trAll:GetComponent("Image")

    self.bgSprite1 = self.allBgImg.sprite
    self.bgSprite2 = tr:Find("List/Mask/List/all/bg2"):GetComponent("Image").sprite
    tr:Find("List/Mask/List/all/bg2").gameObject:SetActive(false)

    self.probItem = self.heroContent:Find("item").gameObject
    self.coinItem = self.coinContent:Find("item").gameObject

    self.title1 = tr:Find("List/Mask/List/line/tex"):GetComponent("Text")

    self.list = tr:Find("List/Mask/List")
    self.orgPos = self.list.localPosition

    self.guaranteeTitle = tr:Find("List2/Mask/List/line4").gameObject
    self.guaranteeInfo = tr:Find("List2/Mask/List/Info").gameObject

    self.guaranteeTitle2 = tr:Find("List2/Mask/List/line6").gameObject
    self.guaranteeInfo2 = tr:Find("List2/Mask/List/Info2").gameObject

    self.heroItems = {}
    self.fragItems = {}
    self.dressItems = {}
    self.coinItems = {}

    self.gType = 0

    self:Show(false)

    return self
end

function GachaProb:ShowInfo(idx)
    if idx == 1 then
        self.go_select1_1:SetActive(true)
        self.go_select1_2:SetActive(false)
        self.go_select2_1:SetActive(false)
        self.go_select2_2:SetActive(true)
        self.go_list1:SetActive(true)
        self.go_list2:SetActive(false)
    else
        self.go_select1_1:SetActive(false)
        self.go_select1_2:SetActive(true)
        self.go_select2_1:SetActive(true)
        self.go_select2_2:SetActive(false)
        self.go_list1:SetActive(false)
        self.go_list2:SetActive(true)
    end
end

function GachaProb:Show(b)
    self.gameObject:SetActive(b)

    self:ShowInfo(1)
end

function GachaProb:showGuaranteeTip2(b)
    self.guaranteeTitle2:SetActive(b)
    self.guaranteeInfo2:SetActive(b)
end

function GachaProb:showGuaranteeTip(b)
    self.guaranteeTitle:SetActive(b)
    self.guaranteeInfo:SetActive(b)
end

function GachaProb:setLayer(gType)
    if self.gType == gType then
        self:Show(true)
        return
    end
    self.gType = gType
    self.list.localPosition = Vector3(self.orgPos.x, 250, 0)

    local cfg = GachaConfig.instance():getGachaProbByPoolId(gType)
    if cfg == nil then
        self:Show(false)
        return
    end

    local poolCfg = CardPoolConfig.instance():getCfgWithId(gType)
    self.title1.text = string.format(GetUITransTex(10632), poolCfg.name)

    local cols = {"mr", "ur", "sr", "r"}

    local Y_pos = {61, 36.2, 12.9, -11.4, -35.4, -58.2}
    local X_pos1 = {-147.6, 35.5, 215.3}
    local X_pos2 = {-161.29, -28.76, 236, 103.12}

    local probCfg = cfg.all
    local X_pos = nil
    local index1 = nil
    local rows = nil
    local colNum = 3
    if probCfg.fragTotal == 0 then
        X_pos = X_pos1
        index1 = {"rate", "hero_rate", "dress_rate"}
        rows = {"t", "h", "d"}
        self.colTag4.gameObject:SetActive(false)
        for k, col in pairs(cols) do
            self.trAll:Find(col .. "_f").gameObject:SetActive(false)
        end
        self.trAll:Find("t_f").gameObject:SetActive(false)
        self.allBgImg.sprite = self.bgSprite1

        self.fragGo:SetActive(false)
        self.fragTitle:SetActive(false)
    else
        X_pos = X_pos2
        colNum = 4
        index1 = {"rate", "hero_rate", "dress_rate", "frag_rate"}
        rows = {"t", "h", "d", "f"}
        self.colTag4.gameObject:SetActive(true)
        for k, col in pairs(cols) do
            self.trAll:Find(col .. "_f").gameObject:SetActive(true)
        end
        self.trAll:Find("t_f").gameObject:SetActive(true)
        self.allBgImg.sprite = self.bgSprite2

        self.fragGo:SetActive(true)
        self.fragTitle:SetActive(true)
    end

    for i = 1, colNum do
        local tr = self["colTag" .. i]
        tr.localPosition = Vector3(X_pos[i], Y_pos[1], 0)
    end

    for i, col in pairs(cols) do
        for j, row in pairs(rows) do
            local tr = self.trAll:Find(col .. "_" .. row)
            tr.localPosition = Vector3(X_pos[j], Y_pos[i + 1], 0)
            local label = tr:GetComponent("Text")
            if probCfg and probCfg[col] then
                label.text = string.format("%.2f", probCfg[col][index1[j]] * 100) .. "%"
            else
                label.text = string.format("%.2f", 0) .. "%"
            end
        end
    end

    local totalRates = {1, 1, 0}
    if probCfg then
        totalRates = {1, probCfg.heroTotal, probCfg.dressTotal, probCfg.fragTotal}
        for i, row in pairs(rows) do
            local tr = self.trAll:Find("t_" .. row)
            tr.localPosition = Vector3(X_pos[i], Y_pos[6], 0)
            local label = tr:GetComponent("Text")
            label.text = string.format("%.2f", totalRates[i] * 100) .. "%"
        end
    else
    end

    for k, v in pairs(self.heroItems) do
        v:Show(false)
    end

    for k, v in pairs(self.fragItems) do
        v:Show(false)
    end

    for k, v in pairs(self.dressItems) do
        v:Show(false)
    end

    for k, v in pairs(self.coinItems) do
        v:Show(false)
    end

    local count = #self.heroItems
    if count > #cfg.heroPool then
        count = #cfg.heroPool
    end
    for i = 1, count do
        self.heroItems[i]:refreshItem(cfg.heroPool[i], i % 2)
    end

    count = count + 1

    for i = count, #cfg.heroPool do
        local go = newObject(self.probItem)
        go.transform:SetParent(self.heroContent)
        go.transform.localPosition = Vector3(0, 0, 0)
        go.transform.localScale = Vector3(1, 1, 1)
        local it = GachaProbItem:New(go.transform)
        it:refreshItem(cfg.heroPool[i], i % 2)
        table.insert(self.heroItems, it)
    end

    count = #self.fragItems
    if count > #cfg.fragPool then
        count = #cfg.fragPool
    end
    for i = 1, count do
        self.fragItems[i]:refreshItem(cfg.fragPool[i], i % 2)
    end

    count = count + 1

    for i = count, #cfg.fragPool do
        local go = newObject(self.probItem)
        go.transform:SetParent(self.fragContent)
        go.transform.localPosition = Vector3(0, 0, 0)
        go.transform.localScale = Vector3(1, 1, 1)
        local it = GachaProbItem:New(go.transform)
        it:refreshItem(cfg.fragPool[i], i % 2)
        table.insert(self.fragItems, it)
    end

    count = #self.dressItems
    if count > #cfg.dressPool then
        count = #cfg.dressPool
    end
    for i = 1, count do
        self.dressItems[i]:refreshItem(cfg.dressPool[i], i % 2)
    end

    count = count + 1

    for i = count, #cfg.dressPool do
        local go = newObject(self.probItem)
        go.transform:SetParent(self.dressContent)
        go.transform.localPosition = Vector3(0, 0, 0)
        go.transform.localScale = Vector3(1, 1, 1)
        local it = GachaProbItem:New(go.transform)
        it:refreshItem(cfg.dressPool[i], i % 2)
        table.insert(self.dressItems, it)
    end

    if poolCfg.exRewards ~= nil and #poolCfg.exRewards > 0 then
        self.zigcoinGo:SetActive(true)
        self.zigcoinTitle:SetActive(true)
        count = #self.coinItems
        if count > #poolCfg.exRewards then
            count = #poolCfg.exRewards
        end
        for i = 1, count do
            self.coinItems[i]:refreshItem2(poolCfg.exRewards[i], i % 2)
        end

        count = count + 1

        for i = count, #poolCfg.exRewards do
            local go = newObject(self.coinItem)
            go.transform:SetParent(self.coinContent)
            go.transform.localPosition = Vector3(0, 0, 0)
            go.transform.localScale = Vector3(1, 1, 1)
            local it = GachaProbItem:New2(go.transform)
            it:refreshItem2(poolCfg.exRewards[i], i % 2)
            table.insert(self.coinItems, it)
        end
    else
        self.zigcoinGo:SetActive(false)
        self.zigcoinTitle:SetActive(false)
    end

    self:Show(true)
end

function GachaProb:getProbItem()
end

return GachaProb

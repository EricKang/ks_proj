local BuildingUpPanel = {}

BuildingUpPanel.__index = BuildingUpPanel

local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")
local BaseLvInfoItem = import(".BaseLvInfoItem")
local ItemDic = import("Config.ItemDic")

function BuildingUpPanel:New(tr, bid, onClose, afterLvUp)
    local self = {}
    setmetatable(self, BuildingUpPanel)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.bid = bid
    self.afterLvUp = afterLvUp
    self.onClose = onClose

    self.canUp = tr:Find("canUp").gameObject
    self.max = tr:Find("max").gameObject

    self.lvTxt = tr:Find("lv"):GetComponent("Text")
    self.infoT = tr:Find("infoT"):GetComponent("Text")

    self.item1 = BaseLvInfoItem:New(tr:Find("canUp/lvItem1"))
    self.item2 = BaseLvInfoItem:New(tr:Find("canUp/lvItem2"))
    self.itemMax = BaseLvInfoItem:New(tr:Find("max/lvItem1"))

    self.cost = self.canUp.transform:Find("cost/num"):GetComponent("Text")
    self.costIcon = self.canUp.transform:Find("cost/icon"):GetComponent("Image")

    if self.canUp.transform:Find("need") then
        self.conditionIcon = self.canUp.transform:Find("need/icon"):GetComponent("Image")
        self.conditionCount = self.canUp.transform:Find("need/num"):GetComponent("Text")
    end
    if self.transform:Find("jidi_shengji_2") then
        self.jidi_shengji_2 = self.transform:Find("jidi_shengji_2").gameObject
        self.jidi_shengji_2:SetActive(false)
    end

    self.btnLvUp = self.canUp.transform:Find("btnLvup").gameObject
    self.btnLvUpJBT = self.btnLvUp:GetComponent("JButton")
    self.btnLvUp:SetActive(false)
    self.btnLvUp:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onLvUpClick))
    self.cantLvUp = self.canUp.transform:Find("cantLvup").gameObject
    self.cantLvUp:SetActive(false)
    if self.canUp.transform:Find("btnLvup/cant") then
        self.cant = self.canUp.transform:Find("btnLvup/cant").gameObject
        self.cant:SetActive(false)
    end

    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    if isENChannel() then
        --泰文版适配
        if getCurrentLan() == "Thai" then
            self.infoT.lineSpacing = 1
            self.cost_t = self.canUp.transform:Find("cost/t")
            self.cost_t.sizeDelta = Vector2(self.cost_t.sizeDelta.x, self.cost_t.sizeDelta.y + 10)
        end
        if getCurrentLan() == "English" then

            if self.canUp.transform:Find("engt")then
                self.can_t = self.canUp.transform:Find("engt")
                self.can_t.gameObject:SetActive(false)
            end
           if self.max.transform:Find("engt") then
            self.max_t = self.max.transform:Find("engt")
            self.max_t.gameObject:SetActive(false)
           end

           if self.transform:Find("t1") then
               self.center_en = self.transform:Find("t1")
               self.center_en.gameObject:SetActive(false)
           end
           
     
         
        end
    end

    return self
end

function BuildingUpPanel:Show(b)
    self.gameObject:SetActive(b)
    if b then
        self:refreshMe()
    else
        if self.onClose ~= nil then
            self.onClose()
        end
    end
end

function BuildingUpPanel:refreshMe()
    local cfg = NewBaseBuildConfig.instance():getCfgWithId(self.bid)
    local building = GBIns:getBuildingByBid(self.bid)
    local maxLv = #cfg.BuildingFun
    self.canUp:SetActive(building.lv < maxLv)
    self.max:SetActive(building.lv >= maxLv)

    self.lvTxt.text = "Lv - " .. building.lv
    self.infoT.text = cfg.desc

    local curLv = building.lv

    self.canRequest = true

    if curLv < maxLv then
        self.btnLvUp:SetActive(true)
        self.cantLvUp:SetActive(false)
        self.item1:refreshMe(self.bid, curLv)
        self.item2:refreshMe(self.bid, curLv + 1)

        local nextLvCfg = NewBaseBuildConfig.instance():getFuncByLv(self.bid, curLv + 1)
        if self.bid == 101 then
        end

        local costStr = nextLvCfg.build_cost or "1|" .. 10000 * curLv
        if costStr then
            local costItem = JSToItem(costStr)
            local itemCfg = ItemDic.instance():getItemCfgWithId(costItem.id)
            local costCount = costItem.count

            self.costIcon.sprite = DD.SkillAtlas[itemCfg.icon]

            local ownCount = GBIns:getItemCountById(costItem.id)
            local color = "<color=#C53737>"

            if ownCount >= costCount then
                self.canRequest = true
                color = "<color=#66FF07>"
            else
                self.canRequest = false
            end

            self.cost.text = color .. ownCount .. "</color>/" .. costItem.count
        end

        if nextLvCfg.build_cost2 then
            local exp = building.exp
            local itemCfg = ItemDic.instance():getItemCfgWithId(302)
            local count = nextLvCfg.build_cost2
            self.conditionIcon.sprite = DD.SkillAtlas[itemCfg.icon]
            local color = "<color=#C53737>"
            if exp >= count then
                color = "<color=#66FF07>"
            else
                self.canRequest = false
            end
            self.conditionCount.text = color .. exp .. "</color>/" .. count
        end
        if self.cant ~= nil then
            if self.canRequest then
                self.cant:SetActive(false)
            else
                self.cant:SetActive(true)
            end
        end

        self.btnLvUpJBT.enabled = self.canRequest
    else
        self.btnLvUp:SetActive(false)
        self.cantLvUp:SetActive(true)
        self.itemMax:refreshMe(self.bid, maxLv)
    end
end

function BuildingUpPanel:onLvUpClick()
    GBIns:upgradeBuilding(
        self.bid,
        function()
            self:refreshMe()
            if self.afterLvUp ~= nil then
                self:PlayLvUp()
                self.afterLvUp()
            end
        end,
        NOP
    )
end

function BuildingUpPanel:PlayLvUp()
    if self.tw ~= nil then
        self.tw:Kill()
    end
    self.jidi_shengji_2:SetActive(true)
    self.tw =
        self.transform:DOScaleZ(1, 0):SetDelay(0.5):OnComplete(
        funcToTweenAction(
            function()
                if self.jidi_shengji_2.activeSelf then
                    self.jidi_shengji_2:SetActive(false)
                end
            end
        )
    )
end

return BuildingUpPanel

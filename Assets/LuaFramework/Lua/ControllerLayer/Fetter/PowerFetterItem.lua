local PowerFetterItem = {}

PowerFetterItem.__index = PowerFetterItem
local FetterRewardItem = import(".FetterRewardItem")
local FetterLineItem = import(".FetterLineItem")
local Relation2Config = import("Config.Relation2Config")
local ItemDic = import("Config.ItemDic")

function PowerFetterItem:New(go)
    local self = {}
    setmetatable(self, PowerFetterItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform
    self.go_out = tr:Find("out").gameObject
    self.name = tr:Find("content/name"):GetComponent("Text")
    self.name2 = tr:Find("out/name"):GetComponent("Text")
    self.go_out:SetActive(false)

    self.info = tr:Find("content/info"):GetComponent("Text")
    self.nowNum = tr:Find("content/nums/t2"):GetComponent("Text")
    self.costNum = tr:Find("content/num"):GetComponent("Text")
    self.tr_num = tr:Find("content/nums")
    self.cover = tr:Find("content/cover"):GetComponent("RectTransform")
    self.tr_num_light = tr:Find("content/cover/lightline")
    self.tr_num_root = tr:Find("content/numRoot")

    self.go_white = tr:Find("content/white").gameObject
    self.go_lock = tr:Find("content/lock").gameObject

    self.img1 = tr:Find("content/mask/hand/img"):GetComponent("Image")
    self.img2 = tr:Find("out/img"):GetComponent("Image")

    --按钮
    self.isOpen = false
    local btn_fetter =
        self.transform:Find("content"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:SwitchFetter()
        end
    )

    --道具
    self.go_rewards = tr:Find("out/List").gameObject
    self.go_rewards:SetActive(true)
    self.rewards = {}
    for i = 1, 4 do
        local it = tr:Find("out/List/Skill" .. tostring(i)).gameObject
        local fwi = FetterRewardItem:New(it, self)
        table.insert(self.rewards, fwi)
    end
    --进阶
    self.JbId = 0
    self.isEnough = false
    self.go_makeup = tr:Find("out/MakeUp").gameObject
    self.go_makeup:SetActive(false)
    self.makeup_icon = tr:Find("out/MakeUp/Item/content/img"):GetComponent("Image")
    self.makeup_name = tr:Find("out/MakeUp/Item/content/name"):GetComponent("Text")
    self.makeup_num = tr:Find("out/MakeUp/Item/content/num"):GetComponent("Text")
    local btn_makeup =
        self.transform:Find("out/MakeUp/lvUpBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:MakeUp()
        end
    )

    --line
    self.lines = {}
    for i = 1, 3 do
        local it = tr:Find("out/lines/line" .. tostring(i)).gameObject
        local li = FetterLineItem:New(it)
        table.insert(self.lines, li)
    end

    --总体数值
    self.attr1 = tr:Find("out/attrs/attr1/add"):GetComponent("Text")
    self.attr2 = tr:Find("out/attrs/attr2/add"):GetComponent("Text")
    self.attr3 = tr:Find("out/attrs/attr3/add"):GetComponent("Text")
    self.attr4 = tr:Find("out/attrs/attr4/add"):GetComponent("Text")

    return self
end

--进阶按钮
function PowerFetterItem:MakeUp()
    if self.isEnough then
        -- print("makeUp")
        GBIns:unlockShili(
            self.JbId,
            function()
                self:RefeshItem()
            end,
            function()
                
            end
        )
    else
        --不够
        print("道具不足")
    end
end

function PowerFetterItem:SwitchFetter()
    if self.go_lock.activeSelf then
        do
            return
        end
    end

    if self.isOpen then
        self.isOpen = false
    else
        self.isOpen = true
    end
    self.go_out:SetActive(self.isOpen)
end

function PowerFetterItem:RefeshItem()
    local rjo = Relation2Config.instance():getCfgById(self.JbId)

    --进度条相关
    local isHave = false
    local r = GBIns:getShiliWithId(self.JbId)
    if r ~= nil then
        isHave = true
    end

    local expNow = 0
    local minLv = 0
    local maxLv = 4
    local selectRewardId = -1
    local isMax = false
    local Max = #rjo.RelationItems

    if isHave then
        expNow = r.exp
        self.nowNum.text = tostring(r.exp)
        for i, v in ipairs(rjo.RelationItems) do
            if (v.id > r.lv and (v.UnlockItem ~= nil and #v.UnlockItem > 0)) or (i == Max and v.id >= r.lv) then
                maxLv = v.id
                minLv = maxLv - 4
                break
            end

            --[[
            if v.relation_pt == r.limit then
                maxLv = i
                minLv = maxLv - 4
            end
            ]]
        end

        local from = minLv + 1
        for i = from, maxLv do
            if rjo.RelationItems[i].relation_pt > expNow and selectRewardId == -1 then
                selectRewardId = i - minLv
            end
        end
        if selectRewardId == -1 then
            selectRewardId = 4
        end
    else
        self.nowNum.text = "0"
        selectRewardId = 1
    end

    if maxLv == Max then
        isMax = true
    end

    self.costNum.text = tostring(rjo.RelationItems[maxLv].relation_pt)

    --self.tr_num:SetParent(self.tr_num_light);
    --self.tr_num.localPosition = Vector3(0, 0, 0);
    local maxW = 645
    local minW = 45
    local expMin = 0
    if minLv > 0 then
        expMin = rjo.RelationItems[minLv].relation_pt
    end
    local expMax = rjo.RelationItems[maxLv].relation_pt
    if expNow > expMax then
        expNow = expMax
    end
    local w = 45 + (expNow - expMin) / (expMax - expMin) * (645 - 45)
    self.cover.sizeDelta = Vector2(w, 152.91)
    --self.tr_num:SetParent(self.tr_num_root);

    --line
    for i = 1, #(self.lines) do
        local ri = rjo.RelationItems[i + minLv]
        self.lines[i]:SetItem(ri.relation_pt)
        local ww = (ri.relation_pt - expMin) / (expMax - expMin) * (645 - 45)
        self.lines[i].transform.localPosition = Vector3(ww, 0, 0)
    end

    --奖励相关
    for i = 1, #(self.rewards) do
        local ri = rjo.RelationItems[i + minLv]
        self.rewards[i]:SetItem(ri, self.JbId)
    end
    --print(selectRewardId)
    self.rewards[selectRewardId]:MakeSelect(true)

    --图标
    local ic = "Camp_" .. tostring(rjo.id)
    self.img1.sprite = DD.Atlas:get_Item(ic)
    self.img2.sprite = DD.Atlas:get_Item(ic)
    self.img1:SetNativeSize()
    self.img2:SetNativeSize()

    --解锁条件
    -- if GBIns:getLv() < rjo.cond then
    if false then
        local lv = rjo.cond
        self.info.text = string.format(GetUITransTex(10551) ,tostring(lv))
        self.go_white:SetActive(true)
        self.go_lock:SetActive(true)
    else
        self.info.text = ""
        self.go_white:SetActive(false)
        self.go_lock:SetActive(false)
    end

    --进阶相关
    local canUp = true
    for i = 1, #(self.rewards) do
        local rw = self.rewards[i]
        if rw.IsGet == false then
            canUp = false
        end
    end

    if isMax then
        canUp = false
    end
    if canUp then
        self.go_rewards:SetActive(false)
        self.go_makeup:SetActive(true)
    else
        self.go_rewards:SetActive(true)
        self.go_makeup:SetActive(false)
    end
    local unlockItems = rjo.RelationItems[maxLv].UnlockItem
    if not isMax then
        local makeUpItem = unlockItems[1]
        local makeItemJo = ItemDic.instance():getItemCfgWithId(makeUpItem.ItemID)
        if DD.SkillAtlas:ContainsKey(makeItemJo.icon) then
            self.makeup_icon.sprite = DD.SkillAtlas:get_Item(makeItemJo.icon)
        end
        self.makeup_name.text = makeItemJo.name
        local haveNum = 0
        haveNum = GBIns:getItemCountById(makeUpItem.ItemID)
        local needNum = makeUpItem.Count
        if haveNum >= needNum then
            self.isEnough = true
            self.makeup_num.text = "<color=#00ff00>" .. tostring(haveNum) .. "</color>/" .. tostring(needNum)
        else
            self.isEnough = false
            self.makeup_num.text = "<color=#ff0000>" .. tostring(haveNum) .. "</color>/" .. tostring(needNum)
        end
    else

    end


    --总体数值
    local at1 = 0
    local at2 = 0
    local at3 = 0
    local at4 = 0

    if isHave then
        expNow = r.exp
        for i, v in ipairs(rjo.RelationItems) do
            if v.relation_pt <= expNow then
                at1 = at1 + v.addAttr1
                at2 = at2 + v.addAttr2
                at3 = at3 + v.addAttr3
                at4 = at4 + v.addAttr4
            end
        end
    end

    self.attr1.text = "+" .. tostring(at1)
    self.attr2.text = "+" .. tostring(at2)
    self.attr3.text = "+" .. tostring(at3)
    self.attr4.text = "+" .. tostring(at4)
end

function PowerFetterItem:SetItem(_ItemID)
    self.ItemId = _ItemID
    self.JbId = _ItemID
    local rjo = Relation2Config.instance():getCfgById(_ItemID)
    self.name.text = rjo.name
    self.name2.text = rjo.name

    return self
end

return PowerFetterItem

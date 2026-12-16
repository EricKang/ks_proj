local FetterItem = {}

FetterItem.__index = FetterItem

local RelationHeroItem = import(".RelationHeroItem")
local FetterRewardItem = import(".FetterRewardItem")
local FetterLineItem = import(".FetterLineItem")
local FetterLvupItem = import(".FetterLvupItem")
local Relation2Config = import("Config.Relation2Config")
local UnitConfig = import("Config.UnitConfig")
local SkillConfig = import("Config.SkillConfig")

function FetterItem:New(go, fc, afterLvUp)
    local self = {}
    setmetatable(self, FetterItem)

    self.gameObject = go
    self.transform = self.gameObject.transform
    self.afterLvUp = afterLvUp

    self.fetterController = fc

    self.JbId = 0

    local tr = self.transform
    self.go_out = tr:Find("out").gameObject
    self.name = tr:Find("content/name"):GetComponent("Text")
    self.go_out:SetActive(false)

    self.addexpT = tr:Find("out/addexp"):GetComponent("Text")
    self.nowNum = tr:Find("content/nums/t2"):GetComponent("Text")
    self.costNum = tr:Find("content/num"):GetComponent("Text")
    self.tr_num = tr:Find("content/nums")
    self.cover = tr:Find("content/cover"):GetComponent("RectTransform")
    self.cover2 = tr:Find("content/cover2"):GetComponent("RectTransform")
    self.tr_num_light = tr:Find("content/cover/lightline")
    self.tr_num_root = tr:Find("content/numRoot")

    self.go_rheroitem = tr:Find("content/Heros/heroItem").gameObject
    self.tr_heroRoot = tr:Find("content/Heros")
    self.go_rheroitem:SetActive(false)

    --道具
    self.rewards = {}
    local it = tr:Find("out/Skill1").gameObject
    local fwi = FetterRewardItem:New(it, self)
    table.insert(self.rewards, fwi)

    for i = 1, 4 do
        local it = tr:Find("out/List/Skill" .. tostring(i)).gameObject
        local fwi = FetterRewardItem:New(it, self)
        table.insert(self.rewards, fwi)
    end

    --按钮
    self.isOpen = false
    local btn_fetter =
        self.transform:Find("content"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:SwitchFetter()
        end
    )

    --line
    self.lines = {}
    for i = 1, 3 do
        local it = tr:Find("out/lines/line" .. tostring(i)).gameObject
        local li = FetterLineItem:New(it)
        table.insert(self.lines, li)
    end

    --升级道具
    self.lvupItems = {}
    for i = 1, 3 do
        local it = tr:Find("out/grid/LvUpItem" .. tostring(i)).gameObject
        local fli = FetterLvupItem:New(it, self)
        table.insert(self.lvupItems, fli)
    end
    self.lvupItems[1]:SetItem(101)
    self.lvupItems[2]:SetItem(102)
    self.lvupItems[3]:SetItem(103)
    self.myexp = 0
    self.maxexp = 0
    self.addexp = 0

    local btn_lvup =
        self.transform:Find("out/lvUpBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnLvUpClick()
        end
    )

    --技能
    self.skillname = tr:Find("out/Skill/name"):GetComponent("Text")
    self.skillicon = tr:Find("out/Skill/icon"):GetComponent("Image")
    self.skilldesc = tr:Find("out/Skill/t"):GetComponent("Text")
    self.skillnum = tr:Find("out/Skill/num"):GetComponent("Text")
    self.skillcost = tr:Find("out/Skill/cost/t"):GetComponent("Text")

    return self
end

function FetterItem:OnLvUpClick()
    local onfaild = function()
        self:RefeshItem();
    end

    if GBIns:getShiliWithId(self.JbId) == nil then
        print("havn't got this fetter")
        onfaild()
        return 
    end

    local pms = {}
    local canSend = false;

    if self.lvupItems[1].useNum > 0 then
        canSend = true;
        pms[tostring(101)] = {
            count = self.lvupItems[1].useNum,
            var = self.JbId 
        }
    end

    if self.lvupItems[2].useNum > 0 then
        canSend = true;
        pms[tostring(102)] = {
            count = self.lvupItems[2].useNum,
            var = self.JbId 
        }
    end

    if self.lvupItems[3].useNum > 0 then
        canSend = true;
        pms[tostring(103)] = {
            count = self.lvupItems[3].useNum,
            var = self.JbId 
        }
    end

    local onloading = function()
    end

    local onsuccess = function()
        -- self.fetterController:ShowFetter()
        self:RefeshItem();
        if self.afterLvUp then
            self.afterLvUp()
        end
    end

    
    if canSend then
        GBIns:useJibanItem(onloading, onsuccess, onfaild, pms, self.JbId);
    else
        onfaild()
    end
    -- LG.GB.UseJibanItem(
    --     self.JbId,
    --     101,
    --     self.lvupItems[1].useNum,
    --     102,
    --     self.lvupItems[2].useNum,
    --     103,
    --     self.lvupItems[3].useNum,
    --     function()
    --         self.fetterController:ShowFetter()
    --         --self:RefeshItem();
    --     end,
    --     function()
    --         print("进阶失败")
    --     end
    -- )
end

function FetterItem:SwitchFetter()
    if self.isOpen then
        self.isOpen = false
    else
        self.isOpen = true
    end
    self.go_out:SetActive(self.isOpen)
end

function FetterItem:SetItem(_ItemID)
    self.ItemId = _ItemID
    self.JbId = _ItemID

    local rjo = Relation2Config.instance():getCfgById(_ItemID)
    self.name.text = rjo.name

    --角色头像相关
    local heros = UnitConfig.instance():getHeroCfgs()
    for k, v in pairs(heros) do

        for i, _v in ipairs(v.Relations) do
            if _v == rjo.id then
                --创建新的对象
                local _go=newObject(self.go_rheroitem);
                _go:SetActive(true);
                _go.transform:SetParent(self.tr_heroRoot);
                _go.transform.localPosition = Vector3( 0, 0, 0);
                _go.transform.localScale = Vector3( 1, 1, 1);
                local tb= RelationHeroItem:New(_go);
                tb:SetHeroItem(v);
            end
        end
    end

    return self
end

function FetterItem:RefeshItem()

    local rjo = Relation2Config.instance():getCfgById(self.ItemId)

    local isHave = false
    local r = GBIns:getShiliWithId(self.ItemId)
    if r ~= nil then
        isHave = true
    end

    --进度条相关
    local selectRewardId = -1
    local expNow = 0
    if isHave then
        expNow = r.exp
        self.nowNum.text = tostring(r.exp)

        for i, v in ipairs(rjo.RelationItems) do
            if v.relation_pt > expNow and selectRewardId == -1 then
                selectRewardId = i
            end
        end
        if selectRewardId == -1 then
            selectRewardId = 5
        end
    else
        self.nowNum.text = "0"
        selectRewardId = 2
    end
    --print(selectRewardId)

    self.costNum.text = tostring(rjo.RelationItems[#rjo.RelationItems].relation_pt)

    self.tr_num:SetParent(self.tr_num_light)
    self.tr_num.localPosition = Vector3(0, 0, 0)
    local maxW = 645
    local minW = 45
    local expMax = rjo.RelationItems[#rjo.RelationItems].relation_pt
    if expNow > expMax then
        expNow = expMax
    end
    local w = 45 + expNow / expMax * (645 - 45)
    self.cover.sizeDelta = Vector2(w, 112.44)
    self.cover2.sizeDelta = Vector2(w, 112.44)
    self.tr_num:SetParent(self.tr_num_root)

    --line
    for i = 1, #(self.lines) do
        local ri = rjo.RelationItems[i+1]
        self.lines[i]:SetItem(ri.relation_pt)
        local ww = ri.relation_pt / expMax * (645 - 45)
        self.lines[i].transform.localPosition = Vector3(ww, 0, 0)
    end

    --奖励相关
    for i = 1, #(self.rewards) do
        local ri = rjo.RelationItems[i]
        self.rewards[i]:SetItem(ri, self.ItemId)
    end
    self.rewards[selectRewardId]:MakeSelect(true)

    --技能相关
    local sindex = 0
    for i, v in ipairs(rjo.RelationItems) do
        if v.relation_pt <= expNow and (v.rew_skill1 or 0) > 0 then
            sindex = i
        end
    end

    if sindex ~= 0 then
        local riNowId = rjo.RelationItems[sindex].rew_skill1 or 0
    
        local skillNow = SkillConfig.instance():getConfigWithId(riNowId)
        if skillNow then
            self.skillname.text = skillNow.name
            if DD.SkillAtlas:ContainsKey(skillNow.icon) then
                self.skillicon.sprite = DD.SkillAtlas:get_Item(skillNow.icon)
            --self.skillicon:SetNativeSize();
            end
            self.skilldesc.text = skillNow.desc
            self.skillnum.text = rjo.RelationItems[1].relation_pt
            self.skillcost.text = skillNow.cost
        end
    end

    self:refreshNum()

    self.addexpT.text = ""
    self.addexp = 0
    self.myexp = expNow
    self.maxexp = expMax
end

function FetterItem:refreshNum( )
    --升级
    self.lvupItems[1]:SetItemNum(101)
    self.lvupItems[2]:SetItemNum(102)
    self.lvupItems[3]:SetItemNum(103)
end

function FetterItem:CanDelExp()
    if self.addexp <= 0 then
        return false
    end
    return true
end
function FetterItem:CanAddExp()
    if GBIns:getShiliWithId(self.JbId) == nil then
        return false
    end

    local expnow = self.myexp + self.addexp
    if expnow >= self.maxexp then
        return false
    end
    return true
end

function FetterItem:AddExp(num)
    self.addexp = self.addexp + num
    local expnow = 0

    if self.addexp <= 0 then
        expnow = self.myexp
        self.addexp = 0
        self.addexpT.text = ""
    else
        expnow = self.myexp + self.addexp
        if expnow > self.maxexp then
            expnow = self.maxexp
        end
        self.addexpT.text = "+" .. tostring(expnow - self.myexp)
    end

    --进度条
    local maxW = 645
    local minW = 45
    local w = 45 + expnow / self.maxexp * (645 - 45)
    self.cover2.sizeDelta = Vector2(w, 112.44)
end

return FetterItem

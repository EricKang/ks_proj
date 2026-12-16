local TeamFetterListItem = {}

TeamFetterListItem.__index = TeamFetterListItem
local RelationHeroItem = import("..Fetter.RelationHeroItem")
local FetterRewardItem = import("..Fetter.FetterRewardItem")
local FetterLineItem = import("..Fetter.FetterLineItem")
local FetterLvupItem = import("..Fetter.FetterLvupItem")
local Relation2Config = import("Config.Relation2Config")
local UnitConfig = import("Config.UnitConfig")
local SkillConfig = import("Config.SkillConfig")
local ModuleSkillItem = import("ControllerLayer.FetterModule.ModuleSkillItem")
local ModuleLineItem = import("ControllerLayer.FetterModule.ModuleLineItem")
local GameConfig = import("Config.GameConfig")

function TeamFetterListItem:New(go, team)
    local self = {}
    setmetatable(self, TeamFetterListItem)

    self.team = team

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.tr_num = tr:Find("content/nums")
    self.go_select = tr:Find("content").gameObject
    self.go_select:SetActive(true)
    self.bg = tr:Find("content/coverbg"):GetComponent("Image")
    self.go_not = tr:Find("out").gameObject
    self.go_not:SetActive(false)
    self.go_lock = tr:Find("content/lock").gameObject
    self.name = tr:Find("content/name"):GetComponent("Text")
    self.white = tr:Find("content/white"):GetComponent("Image")
    self.white.gameObject:SetActive(false)

    self.herolist = {}

    if tr:Find("out/attrs") ~= nil then
        self.haveAttr = true
        self.tex_attr1 = tr:Find("out/attrs/attr1/add"):GetComponent("Text")
        self.tex_attr2 = tr:Find("out/attrs/attr2/add"):GetComponent("Text")
        self.tex_attr3 = tr:Find("out/attrs/attr3/add"):GetComponent("Text")
        self.tex_attr4 = tr:Find("out/attrs/attr4/add"):GetComponent("Text")
    end

    self.tr_num_root = self.transform:Find("content/numRoot")
    self.tr_num_light = self.transform:Find("content/cover/lightline")
    self.lightline = self.transform:Find("content/lightline")

    self.cover = self.transform:Find("content/cover"):GetComponent("RectTransform")
    self.moudleSkillIcon = self.transform:Find("out/Skill/icon"):GetComponent("Image")
    self.moudleSkillCost = self.transform:Find("out/Skill/cost/t"):GetComponent("Text")

    -- self.icon = self.transform:Find("content/img"):GetComponent("Image")
    self.nowNum = self.transform:Find("content/nums/t2"):GetComponent("Text")
    self.needNum = self.transform:Find("content/nums/t1"):GetComponent("Text")
    self.costNum = tr:Find("content/num"):GetComponent("Text")
    self.addBg = tr:Find("content/nums/bg").gameObject
    self.addNum = tr:Find("content/nums/add"):GetComponent("Text")
    self.addBg:SetActive(false)
    self.addNum.gameObject:SetActive(false)

    self.tr_heroRoot = self.transform:Find("content/Heros")
    self.go_heroItem = self.tr_heroRoot:Find("heroItem").gameObject
    self.go_heroItem:SetActive(false)


    self.moduleSkillList = {}
    for i = 1, 5 do
        local go = tr:Find("out/List/Skill" .. i)
        local tr = ModuleSkillItem:New(go.transform)
        table.insert(self.moduleSkillList, tr)
    end
    self.moduleSkillNow = ModuleSkillItem:New(tr:Find("out/Skill"))
    self.moduleSkillIcon = tr:Find("out/Skill/icon"):GetComponent("Image")
    self.moduleSkillCost = tr:Find("out/Skill/cost/t"):GetComponent("Text")

    self.moduleLineList = {}
    for i = 1, 5 do
        local go = tr:Find("out/lines/line" .. i)
        local tr = ModuleLineItem:New(go.transform)
        table.insert(self.moduleLineList, tr)
    end

    local jb = tr:Find("content"):GetComponent("JButton")
    jb:SetOnClickLuaCallback(handler(self, self.onClick))
    self.IsOpen = false

    return self
end

function TeamFetterListItem:onClick()
    if self.clickDelegate ~= nil then
        self.clickDelegate(self)
    end
end

function TeamFetterListItem:TeamSetHero(RJ, team)
    local expNow = 0
    self.team = team
    self.RJ = RJ

    local isHave = false
    local r = GBIns:getShiliWithId(RJ.id)
    if r ~= nil then
        isHave = true
    end

    if isHave then
        self.nowNum.text = r.exp
        expNow = r.exp
    else
        self.nowNum.text = "0"
    end

    local expMax = RJ.RelationItems[#RJ.RelationItems].relation_pt
    self.needNum.text = expMax
    self.costNum.text = expMax

    local maxW = 645
    local minW = 58
    if expNow > expMax then
        expNow = expMax
    end

    local w = minW + expNow / expMax * (maxW - minW)
    self.cover.sizeDelta = Vector2(w, 112.44)

    self.name.text = RJ.name

    local index = 1
    local inTeamCount = 0
    self:CloseALLhero()

    --角色头像相关
    local heros = UnitConfig.instance():getHeroCfgs()
    for k, v in pairs(heros) do
        for i, _v in ipairs(v.Relations) do
            if _v == RJ.id then
                --创建新的对象
                local tb = self:GetHeroItem(index)
                tb.gameObject:SetActive(true)
                tb:SetHeroItem(v)
                local inTeam = false
                for j = 1, 4 do
                    if tonumber(self.team[j]) == v.id then
                        inTeam = true
                        tb:MakeSelect(tb.IsOpen);
                        break
                    end
                end
                tb:setInTeam(inTeam)
                if inTeam then
                    inTeamCount = inTeamCount + 1
                end
                index = index + 1
            end
        end
    end

    self.canUse = false
    if inTeamCount == index - 1 then
        self.canUse = true
    end

    for i = index, 4 do
        local tb = self:GetHeroItem(index)
        tb.gameObject:SetActive(true)
        tb:SetNull()
        index = index + 1
    end

    self.go_lock:SetActive(false)
    self.white.gameObject:SetActive(false)
    self.bg.sprite = DD.Atlas["fetter_bg1"]
    self.name.color = Color32(0, 0, 0, 255)
    self.costNum.color = Color32(0, 0, 0, 76)

    self.unLock = true
    for i = 1, 4 do
        if self.herolist[i].white.gameObject.activeSelf then
            self.go_lock:SetActive(true)
            self.bg.sprite = DD.Atlas["fetter_bg2"]
            self.unLock = false
            self.name.color = Color32(255, 255, 255, 255)
            self.costNum.color = Color32(255, 255, 255, 255)
        end
    end

    for i = #self.herolist, 1, -1 do
        if self.herolist[i].go_select.activeSelf then
            self.herolist[i].transform:SetAsFirstSibling()
        end
    end

    local index2 = 0
    for i, v in ipairs(self.herolist) do
        if v.IsOpen then
            if v.go_select.gameObject.activeSelf then
                index2 = index2 + 1
            end
        end
    end

    if index2 < 2 then
        self.white.gameObject:SetActive(true)
        self.gameObject.transform:SetAsLastSibling()
    else
        self.gameObject.transform:SetAsFirstSibling()
    end

    self.addNum.text = "+" .. GameConfig.instance().Intimacy[index2 + 1]

    for i, v in ipairs(self.moduleSkillList) do
        v.gameObject:SetActive(false)
    end

    local index3 = 1
    for i, v in ipairs(RJ.RelationItems) do
        if v.rew_skill1 ~= nil and v.rew_skill1 > 0 then
            self.moduleSkillList[index3].gameObject:SetActive(true)
            self.moduleSkillList[index3]:MakeSelect(false)
            self.moduleSkillList[index3]:SetSkill(v.rew_skill1, v.relation_pt)
            index3 = index3 + 1
        end
    end

    local selectIndex = 0
    for i = #RJ.RelationItems, 1, -1 do
        if RJ.RelationItems[i].rew_skill1 ~= nil and  RJ.RelationItems[i].rew_skill1 > 0 then
            index3 = index3 - 1
            if expNow >= RJ.RelationItems[i].relation_pt then
                self.moduleSkillList[index3]:MakeSelect(true)
                selectIndex = i
                break
            end
        end
    end

    local skillId = RJ.RelationItems[selectIndex].rew_skill1
    local sJo = SkillConfig.instance():getConfigWithId(skillId)

    self.moudleSkillIcon.sprite = DD.SkillAtlas[sJo.icon]
    self.moudleSkillCost.text = sJo.cost
    self.moduleSkillNow:SetSkill(skillId, RJ.RelationItems[selectIndex].relation_pt)

    for i, v in ipairs(self.moduleLineList) do
        v.gameObject:SetActive(false)
    end

    self.gameObject:SetActive(true)
end

function TeamFetterListItem:OnlongPressDown_char()
    --GB.ShowModuleSkillInfo(charskillid);
end

function TeamFetterListItem:GetHeroItem(index)
    for i = index, #self.herolist do
        if not self.herolist[i].gameObject.activeSelf then
            return self.herolist[i]
        end
    end

    local go = newObject(self.go_heroItem)
    go.transform:SetParent(self.tr_heroRoot, false)
    go.transform.localPosition = Vector3(0, 0, 0)
    go.transform.localScale = Vector3(1, 1, 1)
    go:SetActive(false)
    local tb = RelationHeroItem:New(go)
    table.insert(self.herolist, tb)
    return tb
end

function TeamFetterListItem:CloseALLhero()
    for i = 1, #self.herolist do
        self.herolist[i].gameObject:SetActive(false)
    end
end

function TeamFetterListItem:makeSelect()
    if not self.IsOpen then
        self.go_not:SetActive(true)
        self.IsOpen = true
        if self.go_lock.activeSelf then
            self.white.gameObject:SetActive(false)
        end
    else
        self.go_not:SetActive(false)
        self.IsOpen = false
        if self.go_lock.activeSelf then
            self.white.gameObject:SetActive(false)
        end
    end
end

function TeamFetterListItem:Close()
    self.go_not:SetActive(false)
    self.IsOpen = false
end

return TeamFetterListItem

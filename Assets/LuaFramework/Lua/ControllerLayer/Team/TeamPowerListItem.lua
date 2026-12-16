local TeamPowerListItem = {
    IsOpen = false
}

TeamPowerListItem.__index = TeamPowerListItem
local Relation2Config = import("Config.Relation2Config")
local RelationHeroItem = import("..Fetter.RelationHeroItem")
local ModuleSkillItem = import("ControllerLayer.FetterModule.ModuleSkillItem")
local ModuleLineItem = import("ControllerLayer.FetterModule.ModuleLineItem")
local GameConfig = import("Config.GameConfig")
local UnitConfig = import("Config.UnitConfig")

function TeamPowerListItem:New(go, team)
    local self = {}
    setmetatable(self, TeamPowerListItem)

    self.team = team

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.tr_num = tr:Find("content/nums")
    self.bg = tr:Find("content/coverbg"):GetComponent("Image")
    self.name = tr:Find("content/name"):GetComponent("Text")
    self.go_select = tr:Find("content").gameObject
    self.go_select:SetActive(true)
    self.white = tr:Find("content/white").gameObject:GetComponent("Image")
    self.go_lock = tr:Find("content/lock").gameObject
    self.go_not = tr:Find("out").gameObject
    self.go_not:SetActive(false)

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

    self.nowNum = tr:Find("content/nums/t2"):GetComponent("Text")
    self.needNum = tr:Find("content/nums/t1"):GetComponent("Text")
    self.costNum = tr:Find("content/num"):GetComponent("Text")
    self.addNum = tr:Find("content/nums/add"):GetComponent("Text")
    self.cover = tr:Find("content/cover"):GetComponent("RectTransform")
    
    self.lightline = tr:Find("content/lightline")
    self.par = tr:Find("content/info"):GetComponent("Text")

    

    self.icon = tr:Find("content/mask/hand/img"):GetComponent("Image")
    self.icon2 = tr:Find("out/img"):GetComponent("Image")

    self.go_List = tr:Find("content/Heros").gameObject
    self.tr_heroRoot = tr:Find("content/Heros")
    self.go_heroItem = self.tr_heroRoot:Find("heroItem").gameObject
    self.go_heroItem:SetActive(false)

    self.moduleSkillList = {}
    for i = 1, 5 do
        local go = tr:Find("out/List/Skill" .. i)
        local tr = ModuleSkillItem:New(go.transform)
        table.insert(self.moduleSkillList, tr)
    end

    self.moduleLineList = {}
    for i = 1, 5 do
        local go = tr:Find("out/lines/line" .. i)
        local tr = ModuleLineItem:New(go.transform)
        table.insert(self.moduleLineList, tr)
    end

    

    local btn = tr:Find("content"):GetComponent("JButton")
    btn:SetOnClickLuaCallback(handler(self, self.onClick))

    return self
end

function TeamPowerListItem:onClick()
    if self.clickDelegate ~= nil then
        self.clickDelegate(self)
    end
end

function TeamPowerListItem:makeSelect()
    if not self.IsOpen then
        self.icon.gameObject:SetActive(false)
        self.go_not:SetActive(true)
        self.IsOpen = true
        if self.go_lock.activeSelf then
            self.white.gameObject:SetActive(false)
        end
        self.tr_heroRoot.localPosition = Vector3(-433.4, -183.8, 0)
        -- self.tr_heroRoot:GetComponent("HorizontalLayoutGroup").spacing = 60
    else
        self.icon.gameObject:SetActive(true)
        self.go_not:SetActive(false)
        self.IsOpen = false
        if self.go_lock.activeSelf then
            self.white.gameObject:SetActive(false)
        end
        self.tr_heroRoot.localPosition = Vector3(-139.2, -51.2, 0)
        -- self.tr_heroRoot:GetComponent("HorizontalLayoutGroup").spacing = 40
    end
end

function TeamPowerListItem:TeamSetPower(RJ, team)
    if self.info ~= nil then
        self.info.text = RJ.desc
    end

    self.team = team

    self.name.text = RJ.name

    local expMax = RJ.RelationItems[4].relation_pt
    local expNow = 0

    local isHave = false
    local r = GBIns:getShiliWithId(RJ.id)
    if r ~= nil then
        isHave = true
    end

    if isHave then
        local rjo = Relation2Config.instance():getCfgById(RJ.id)
        for i, v in ipairs(rjo.RelationItems) do
            if (v.id > r.lv and v.UnlockItem ~= nil and #v.UnlockItem > 0) or (i == #rjo.RelationItems and v.id >= r.lv) then
                expMax = v.relation_pt
                break
            end
        end
        self.nowNum.text = "" .. r.exp
        expNow = r.exp
        -- expMax = r.limit
    else
        self.nowNum.text = "0"
    end
    self.needNum.text = "" .. expMax
    self.costNum.text = expMax

    self.tr_num:SetParent(self.tr_num_light)
    self.tr_num.transform.localPosition = Vector3.zero

    local maxW = 645
    local minW = 58
    if expNow > expMax then
        expNow = expMax
    end
    local w = minW + expNow / expMax * (maxW - minW)
    self.cover.sizeDelta = Vector2(w, 152.91)
    self.tr_num:SetParent(self.tr_num_root)

    local index = 0
    self:CloseALLhero()

    local heros = UnitConfig.instance():getHeroCfgs()
    for k, v in pairs(heros) do
        if v.influence_id == RJ.id then
            --创建新的对象
            for i = 1, 4 do
                if tonumber(self.team[i]) == v.id then
                    local tb = self:GetHeroItem(index + 1)
                    tb.gameObject:SetActive(true)
                    tb:SetHeroItem(v)
                    tb:MakeSelect(true)
                    index = index + 1
                    break
                end
            end
        end
    end

    if index == 0 then
        self.addNum.text = "+0"
    else
        self.addNum.text = "+" .. GameConfig.instance().Supports[index]
    end

    if GBIns:getLv() < RJ.cond then
        local lv = RJ.cond
        self.par.text = string.format(GetUITransTex(10551) ,tostring(lv))
        self.go_lock:SetActive(true)
        self.par.gameObject:SetActive(true)
        self.white.gameObject:SetActive(false)
        self.bg.sprite = DD.Atlas["fetter_bg4"]
        self.addNum.text = "+0"
        self.name.color = Color32(255, 255, 255, 76)
    else
        self.par.text = ""
        self.par.gameObject:SetActive(false)

        self.go_lock:SetActive(false)
        self.white.gameObject:SetActive(false)
        self.bg.sprite = DD.Atlas["fetter_bg3"]
        self.name.color = Color32(255, 255, 255, 76)
        -- self.name.color = Color32(0, 0, 0, 76)
    end

    for i, v in ipairs(self.moduleSkillList) do
        v.gameObject:SetActive(false)
    end

    for i, v in ipairs(self.moduleLineList) do
        v.gameObject:SetActive(false)
    end

    if self.haveAttr then
        local attr1 = 0
        local attr2 = 0
        local attr3 = 0
        local attr4 = 0
        if r then
            local exp = r.exp
            for i, v in ipairs(RJ.RelationItems) do
                if v.relation_pt <= exp then
                    attr1 = attr1 + v.addAttr1
                    attr2 = attr2 + v.addAttr2
                    attr3 = attr3 + v.addAttr3
                    attr4 = attr4 + v.addAttr4
                end
            end
        end
    
        self.tex_attr1.text = "+" .. attr1
        self.tex_attr2.text = "+" .. attr2
        self.tex_attr3.text = "+" .. attr3
        self.tex_attr4.text = "+" .. attr4
    end

end

function TeamPowerListItem:CloseALLhero()
    for i = 1, #self.herolist do
        self.herolist[i].gameObject:SetActive(false)
    end
end

function TeamPowerListItem:GetHeroItem(index)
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

function TeamPowerListItem:SetIcon(s)
    self.icon.sprite = DD.Atlas[s]
    self.icon:SetNativeSize()
    self.icon2.sprite = DD.Atlas[s]
    self.icon2:SetNativeSize()
end

function TeamPowerListItem:Close( )
    self.go_not:SetActive(false)
    self.IsOpen = false
    self.icon.gameObject:SetActive(true)
    self.tr_heroRoot.localPosition = Vector3(-139.2, -51.2, 0);
    -- tr_heroRoot:GetComponent("HorizontalLayoutGroup").spacing = 48;
end

return TeamPowerListItem

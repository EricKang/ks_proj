local CharFetterListItem = {}

CharFetterListItem.__index = CharFetterListItem
local RelationHeroItem = import("..Fetter.RelationHeroItem")
local FetterRewardItem = import("..Fetter.FetterRewardItem")
local FetterLineItem = import("..Fetter.FetterLineItem")
local FetterLvupItem = import("..Fetter.FetterLvupItem")
local Relation2Config = import("Config.Relation2Config")
local UnitConfig = import("Config.UnitConfig")
local SkillConfig = import("Config.SkillConfig")

function CharFetterListItem:New(go)
    local self = {}
    setmetatable(self, CharFetterListItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.name = tr:Find("content/name"):GetComponent("Text")

    self.cover = self.transform:Find("content/cover"):GetComponent("RectTransform")
    self.moudleSkillIcon = self.transform:Find("content/Skill/icon"):GetComponent("Image")
    self.moudleSkillCost = self.transform:Find("content/Skill/cost/t"):GetComponent("Text")

    --self.icon = self.transform:Find("content/img"):GetComponent("Image")
    self.nowNum = self.transform:Find("content/nums/t2"):GetComponent("Text")
    self.needNum = self.transform:Find("content/nums/t1"):GetComponent("Text")

    self.nowNum.gameObject:SetActive(false)
    self.needNum.gameObject:SetActive(false)

    self.tr_heroRoot = self.transform:Find("content/Heros")
    self.go_heroItem = self.tr_heroRoot:Find("heroItem").gameObject
    self.go_heroItem:SetActive(false)
    --self.bg = tr:Find("content/coverbg"):GetComponent("Image")
    self.herolist = {}
    self.go_lock = tr:Find("content/lock").gameObject
    self.open_bg = tr:Find("content/coverbg").gameObject
    self.null_bg = tr:Find("content/coverbg1").gameObject
    self.open_arrow = tr:Find("content/arrow1").gameObject
    self.null_arrow = tr:Find("content/arrow2").gameObject

    local jb = tr:Find("content"):GetComponent("JButton")
    jb:SetOnClickLuaCallback(handler(self, self.onClick))
    self.IsOpen = false

    return self
end

function CharFetterListItem:onClick()
    if self.clickDelegate ~= nil then
        self.clickDelegate(self)
    end
end

function CharFetterListItem:SetCharHero(RJ)
    self.open_bg:SetActive(false)
    self.null_bg:SetActive(false)
    self.open_arrow:SetActive(false)
    self.null_arrow:SetActive(false)
    local expNow = 0

    local isHave = false
    local r = GBIns:getShiliWithId(RJ.id)
    if r ~= nil then
        isHave = true
    end

    -- if isHave then

    --     self.nowNum.text =  r.exp;
    --     expNow = r.exp;

    -- else

    --     self.nowNum.text = "0";
    -- end
    -- self.needNum.text =  "/"..RJ.RelationItems[#RJ.RelationItems].relation_pt;

    -- local maxW = 483;
    -- local minW = 18;
    -- local expMax =  RJ.RelationItems[#RJ.RelationItems].relation_pt;
    -- if expNow > expMax then
    --     expNow = expMax;
    -- end

    -- local w = minW + expNow / expMax * (maxW - minW);
    -- self.cover.sizeDelta =  Vector2(w, 87.6);

    self.name.text = RJ.name

    local index = 1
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
                --tb.MakeSelect(tb.IsOpen);
                index = index + 1
            end
        end
    end

    for i = index, 4 do
        local tb = self:GetHeroItem(index)
        tb.gameObject:SetActive(true)
        tb:SetNull()
        index = index + 1
    end

    self.go_lock:SetActive(false)
    --self.bg.sprite = DD.Atlas["fetter_bg1"]
    self.open_bg:SetActive(true)
    self.open_arrow:SetActive(true)
    self.IsOpen = true
    --self.name.color = Color(0, 0, 0, 1)

    for i = 1, 4 do
        if self.herolist[i].white.gameObject.activeSelf then
            self.go_lock:SetActive(true)
            self.null_bg:SetActive(true)
            self.null_arrow:SetActive(true)
            self.open_bg:SetActive(false)
            self.open_arrow:SetActive(false)
            --self.bg.sprite = DD.Atlas["fetter_bg2"]
            self.IsOpen = false
            self.name.color = Color(1, 1, 1, 1)
        end
    end

    self.gameObject:SetActive(true)

    -- local selectIndex = 0;
    -- for i = 0, #RJ.RelationItems-1 do
    --     local ii=#RJ.RelationItems-i;
    --     if expNow >= RJ.RelationItems[ii].relation_pt and RJ.RelationItems[ii].rew_skill1~=nil then
    --         selectIndex = ii;
    --         break;
    --     end
    -- end

    -- if selectIndex ~= 0 then
    --     self.charskillid=RJ.RelationItems[selectIndex].rew_skill1;
    --     local sJo = SkillConfig.instance():getConfigWithId(self.charskillid)
    --     self.moudleSkillIcon.sprite = DD.SkillAtlas[sJo.icon];
    --     self.moudleSkillCost.text = sJo.cost;
    -- end

    --var jb = transform.Find("content/Skill").GetComponent<JButton>();
    --jb.OnLongPressDown = OnlongPressDown_char;
end

function CharFetterListItem:OnlongPressDown_char()
    --GB.ShowModuleSkillInfo(charskillid);
end

function CharFetterListItem:SetIcon(s)
    --self.icon.sprite = DD.HeroAtlas[s]
end

function CharFetterListItem:GetHeroItem(index)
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

function CharFetterListItem:CloseALLhero()
    for i = 1, #self.herolist do
        self.herolist[i].gameObject:SetActive(false)
    end
end

function CharFetterListItem:makeSelect()
    if not self.IsOpen then
        self.go_not:SetActive(true)
        self.IsOpen = true
        if self.go_lock.activeSelf then
            self.go_white:SetActive(false)
        end
    else
        self.go_not:SetActive(false)
        self.IsOpen = false
        if self.go_lock.activeSelf then
            self.go_white:SetActive(false)
        end
    end
end

return CharFetterListItem

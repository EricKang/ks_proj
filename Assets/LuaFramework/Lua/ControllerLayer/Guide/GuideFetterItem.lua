local GuideFetterItem = {}

GuideFetterItem.__index = GuideFetterItem

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"

local UnitConfig = import("Config.UnitConfig")

local RelationHeroItem = import(".RelationHeroItem")
local ItemDic = import("Config.ItemDic")

function GuideFetterItem:Init()
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end
    self.bg = self.transform:Find("content/coverbg"):GetComponent("Image")

    self.info = self.transform:Find("out/t"):GetComponent("Text")

    self.tr_heroRoot = self.transform:Find("content/Heros")
    self.go_heroItem = self.tr_heroRoot:Find("heroItem").gameObject
    self.go_heroItem:SetActive(false)

    self.tr_num = self.transform:Find("content/nums")

    self.name = self.transform:Find("content/name"):GetComponent("Text")

    self.go_select = self.transform:Find("content").gameObject

    self.go_not = self.transform:Find("out").gameObject
    self.tr_not = self.transform:Find("out")
    self.go_not:SetActive(false)

    self.lockimg = self.transform:Find("content/lock").gameObject
    self.lockimg:SetActive(false)
    self.white = self.transform:Find("content/white"):GetComponent("Image")
    self.white.gameObject:SetActive(false)
    self.light = self.transform:Find("content/lightline").gameObject

    self.ShowBtn = self.transform:Find("content"):GetComponent("JButton")
    self.ShowBtn:SetOnClickLuaCallback(
        function(_jb)
            self:OnFetterItemClick()
        end
    )
    --泰文适配
    if isENChannel() then
        if getCurrentLan() == "Thai" then
            if self.tr_not:Find("canPick")~=nil then
                self.rect_canPick_t = self.tr_not:Find("canPick/getBtn/canget/t"):GetComponent("RectTransform")
                self.rect_canPick_t.sizeDelta = Vector2(self.rect_canPick_t.sizeDelta.x, 36)
                self.rect_cantPick_t = self.tr_not:Find("canPick/getBtn/cantget/t"):GetComponent("RectTransform")
                self.rect_cantPick_t.sizeDelta = Vector2(self.rect_cantPick_t.sizeDelta.x, 36)
                self.rect_num = self.tr_not:Find("canPick/t2"):GetComponent("RectTransform")
                self.rect_num.sizeDelta = Vector2(67.81, 30)
            end
        end
    end

    --self.go_null = self.tr_not:Find("null").gameObject
    if self.tr_not:Find("canPick") ~= nil then
        self.reward_name = self.tr_not:Find("canPick/t1"):GetComponent("Text")
        self.reward_num = self.tr_not:Find("canPick/t2"):GetComponent("Text")
        self.item_icon = self.tr_not:Find("canPick/bg/icon"):GetComponent("Image")
        self.go_can = self.tr_not:Find("canPick").gameObject
        self.canPick_redPoint = self.transform:Find("content/redpoint").gameObject
        self.go_canPick = self.tr_not:Find("canPick/getBtn/canget").gameObject
        self.canPick = self.tr_not:Find("canPick/getBtn/canget"):GetComponent("JButton")
        self.canPick:SetOnClickLuaCallback(
            function()
                self:OnCanPickClick()
            end
        )

        self.go_cantPick = self.tr_not:Find("canPick/getBtn/cantget").gameObject
    end

    self.herolist = {}

    self.IsInit = true
end

function GuideFetterItem:SetItem(_go, _RJO, onClick, SetList)
    local self = {}
    setmetatable(self, GuideFetterItem)
    self.transform = _go.transform
    self.gameObject = _go
    self.onClick = onClick
    self.OnLongPress = onClick
    self.RJO = _RJO
    self.SetList = SetList

    self:Init()

    self.IsOpen = false

    self.info.text = self.RJO.desc
    self.name.text = self.RJO.name
    local unlock_rew = JSToItem(self.RJO.unlock_rew)
    local item = ItemDic.instance():getItemCfgWithId(unlock_rew.id)
    if self.reward_num ~= nil then
        self.reward_num.text = "X" .. unlock_rew.count
        self.reward_name.text = item.name
        self.item_icon.sprite = DD.SkillAtlas[item.icon]
    end
    local index = 1
    self:CloseALLhero()

    local heros = UnitConfig.instance():getHeroCfgs()
    for k, v in pairs(heros) do
        for k2, v2 in pairs(v.Relations) do
            if v2 == self.RJO.id then
                --创建新的对象
                local go = self:GetHeroItem(index)
                local ri = RelationHeroItem:New(go)
                ri:SetHeroItem(v)
                self.herolist[index] = ri
                index = index + 1
            end
        end
    end

    for i, v in ipairs(self.herolist) do
        if v.go_content.gameObject.activeSelf then
            v.transform:SetAsFirstSibling()
        end
    end

    self.name.color = Color(0, 0, 0)
    self.lockimg:SetActive(false)
    self.white.gameObject:SetActive(false)
    self.bg.sprite = DD.Atlas["fetter_bg1"]
    for i, v in ipairs(self.herolist) do
        if v.white.activeSelf then
            v.transform:SetAsLastSibling()
            self.lockimg:SetActive(true)
            self.white.gameObject:SetActive(true)
            self.name.color = Color(1, 1, 1)
            self.bg.sprite = DD.Atlas["fetter_bg2"]
        end
    end

    for i, v in ipairs(self.herolist) do
        if v.white.activeSelf then
            v.transform:SetAsLastSibling()
        end
    end

    self.gameObject:SetActive(true)
    self:RefreshReward()
    return self
end

function GuideFetterItem:CloseALLhero()
    for i, v in ipairs(self.herolist) do
        v.gameObject:SetActive(false)
    end
end

function GuideFetterItem:GetHeroItem(index)
    for i = 1, #self.herolist do
        if not self.herolist[i].gameObject.activeSelf then
            self.herolist[i].gameObject:SetActive(true)
            return self.herolist[i].gameObject
        end
    end

    local go = GameObject.Instantiate(self.go_heroItem)
    go.transform:SetParent(self.tr_heroRoot, false)
    go:SetActive(true)
    table.insert(self.herolist, go)

    return go
end

function GuideFetterItem:OnFetterItemClick()
    self.onClick(self)
end

function GuideFetterItem:Makeselect()
    if not self.IsOpen then
        self.IsOpen = true
        self.go_not:SetActive(true)
        if self.lockimg.gameObject.activeSelf then
            self.white.gameObject:SetActive(false)
            --self.go_null:SetActive(true)
            if self.go_can ~= nil then
                self.go_can:SetActive(false)
            end
        else
            --self.go_null:SetActive(false)
            if self.go_can ~= nil then
                self.go_can:SetActive(true)
            end
        end
    else
        self.IsOpen = false
        self.go_not:SetActive(false)
        if self.lockimg.gameObject.activeSelf then
            self.white.gameObject:SetActive(true)
        end
    end
end

function GuideFetterItem:RefreshReward()
    if GBIns:CheckShiliReward(self.RJO.id) then
        if self.canPick_redPoint ~= nil then
            self.canPick_redPoint:SetActive(true)
            self.go_canPick:SetActive(true)
            self.go_cantPick:SetActive(false)
        end
    else
        if self.canPick_redPoint ~= nil then
            self.canPick_redPoint:SetActive(false)
            self.go_canPick:SetActive(false)
            self.go_cantPick:SetActive(true)
        end
    end
end

function GuideFetterItem:OnCanPickClick()
    GBIns:getShiliUnlockReward(
        self.RJO.id,
        function(obj)
            PopRewardBox:ShowPopItems(
                obj,
                function()
                end
            )
            self:RefreshReward()
            self:SetList()
        end,
        NOP
    )
end

return GuideFetterItem

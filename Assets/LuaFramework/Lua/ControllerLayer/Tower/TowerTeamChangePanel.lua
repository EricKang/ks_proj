local AsyncUI = require("Utils.AsyncUI")
local TowerTeamChangePanel = {
    TeamNum = 8
}

local TowerTeamHeroItem = import(".TowerTeamHeroItem")
local TowerTeamCardItem = import(".TowerTeamCardItem")
local ChangeDressControllerLayer = import("ControllerLayer.ChangeDressControllerLayer")
local UIDropDown2 = import("ControllerLayer/TwoStageBox/SortScreen/UIDropDown2")
local ModuleSkill = import("ControllerLayer.Team.ModuleSkill")
local ResearchControllerLayer = import("ControllerLayer.NewBase.ResearchControllerLayer")

TowerTeamChangePanel.__index = TowerTeamChangePanel

function TowerTeamChangePanel:New(tr, towerController)
    local self = {}
    setmetatable(self, TowerTeamChangePanel)

    self.transform = tr
    self.gameObject = tr.gameObject
    self.towerController = towerController

    self.BtnBack = tr:Find("title/backBtn"):GetComponent("JButton")
    self.BtnBack:SetOnClickLuaCallback(handler(self, self.onBackClick))

    self.tr_selectHeroRoot = tr:Find("Teams/Viewport/Content")
    self.go_selectHeroItem = self.tr_selectHeroRoot:Find("EventTeamHeroItem").gameObject
    self.go_selectHeroItem:SetActive(false)

    --等级， 星级， 稀有度， （职业）, 属性
    local heroSelects = {GetUITransTex(10047), GetUITransTex(10051), GetUITransTex(10413), GetUITransTex(10412), GetUITransTex(11332)}
    self.heroDrop = UIDropDown2:New2(tr:Find("HeroDropDown"), heroSelects, handler(self, self.sortHero))

    --[[
    --等级， 星级， 稀有度
    local dressSelects = {GetUITransTex(10047), GetUITransTex(10051), GetUITransTex(10413)}
    self.dressDrop = UIDropDown2:New2(tr:Find("DressDropDown"), dressSelects, handler(self, self.sortDress))
    self.dressDrop:onItemClick2(1)
    ]]
    self.selectHeroItems = {}

    self.cards = {}
    for i = 0, 3 do
        local t = tr:Find("MyTeam/EventTeamCardItem" .. i)
        local tb = TowerTeamCardItem:New(t, i, handler(self, self.OnCardClick), handler(self, self.ClickDressBtn))
        table.insert(self.cards, tb)
    end

    self.btn_confirm = tr:Find("SaveBtn"):GetComponent("JButton")
    self.btn_confirm:SetOnClickLuaCallback(handler(self, self.OnSaveClick))

    self.skillEmptyGo = self.transform:Find("empty").gameObject
    self.skillItems = {}
    for i = 1, 6 do
        local skillItem = ModuleSkill:New(self.transform:Find("Module/ModuleSkillItem" .. i), NOP)
        table.insert(self.skillItems, skillItem)
    end

    self.transform:Find("editSkillBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onResearchClick))

    return self
end

function TowerTeamChangePanel:onResearchClick()
    return AsyncUI.run(function()
    if not GBIns:doesBuildingUnlock(108) then
        PopBox:ShowPopID(20237)
        return
    end


    local layer =
        AsyncUI.new(ResearchControllerLayer, getRootPos(), function()
            self.gameObject:SetActive(true)
            self:refreshTeamSkill()
        end, function()
            self.towerController:onBackHomeClick()
        end, {10})
    self.gameObject:SetActive(false)
    layer:Show(true, 10)

    end)
end

function TowerTeamChangePanel:refreshTeamSkill()
    local teamSkill = GBIns:getTeamSkill(10) or {}
    if #teamSkill == 0 then
        self.skillEmptyGo:SetActive(true)
        for k, v in pairs(self.skillItems) do
            v.gameObject:SetActive(false)
        end
    else
        self.skillEmptyGo:SetActive(false)
        for k, v in pairs(self.skillItems) do
            v.gameObject:SetActive(false)
        end

        for i = 1, #teamSkill do
            self.skillItems[i].gameObject:SetActive(true)
            self.skillItems[i]:setSkill(teamSkill[i])
        end
    end
end

function TowerTeamChangePanel:GetHeroItem()
    for i = 1, #self.selectHeroItems do
        if not self.selectHeroItems[i].gameObject.activeSelf then
            self.selectHeroItems[i].gameObject:SetActive(true)
            return self.selectHeroItems[i]
        end
    end

    local go = newObject(self.go_selectHeroItem)
    go.transform:SetParent(self.tr_selectHeroRoot, false)
    go:SetActive(true)
    local tb = TowerTeamHeroItem:New(go.transform, handler(self, self.ClickHero))
    table.insert(self.selectHeroItems, tb)

    return tb
end

function TowerTeamChangePanel:Show(b)
    self.gameObject:SetActive(b)
    if b then
        for i = 1, #self.selectHeroItems do
            self.selectHeroItems[i].gameObject:SetActive(false)
        end

        self:ShowTeam()
        self:refreshTeamSkill()
    -- ChangeDressController.Instance.DeleteDressItem();
    -- //ChangeDressController.Instance.CloseCoroutine();
    -- ChangeDressController.Instance.ClearAllDress();
    -- ChangeDressController.Instance.RefeshAllDress();
    end
end

function TowerTeamChangePanel:OnCardClick(tb)
    if tb.HInfo then
        for i = 1, #self.selectHeroItems do
            if self.selectHeroItems[i].HInfo ~= nil and self.selectHeroItems[i].HInfo.hid == tb.HInfo.hid then
                self.selectHeroItems[i]:MakeSelected(false)
                tb:HideCard()
                return
            end
        end
    end
end

function TowerTeamChangePanel:ClickHero(_thi)
    if _thi.HInfo ~= nil then
        if _thi.Hp_Per <= 0 then
            PopBox:ShowPopID(20045)
            return
        end

        local hero = _thi.HInfo
        for i, v in ipairs(self.cards) do
            --remove from team
            if v.HInfo ~= nil and hero.hid == v.HInfo.hid then
                _thi:MakeSelected(false)
                v:HideCard()
                return
            end
        end

        local isShangzhen = false
        --find same name role
        for k, v in ipairs(self.cards) do
            if v.HInfo ~= nil and v.HInfo.hid == hero.hid then
                PopBox:ShowPopID(20046)
                return
            end
        end

        for k, v in ipairs(self.cards) do
            if v.HInfo == nil then
                isShangzhen = true
                _thi:MakeSelected(true)
                v:ShowCard(hero)
                v:SetHp(_thi.Hp_Per)
                v:SetUp(_thi.Up_Per)
                break
            end
        end

        if not isShangzhen then
            PopBox:ShowPopID(20047)
        end
    end
end

function TowerTeamChangePanel:ClickDressBtn(tci)
    return AsyncUI.run(function()
    self.SelectCard = tci

    self.transform.parent.position=Vector3(10000,0,0);
    AsyncUI.new(ChangeDressControllerLayer, getRootPos(), self.SelectCard.HInfo, function(  )
            self.transform.parent.position=Vector3(0,0,0);
            self:RefeshCardTeam();
        end, function()
            self.towerController:onBackHomeClick()
        end, 10)

    end)
end

function TowerTeamChangePanel:RefeshCardTeam()
    for i, v in ipairs(self.cards) do
        if v.HInfo ~= nil then
            v:ShowCard(v.HInfo)
        end
    end
end

function TowerTeamChangePanel:OnSaveClick()
    local team = GBIns:getTowerTeam()
    local needSave = false

    local myTeam = {}
    local sum = 0
    for i = 1, 4 do
        local hid = -1
        if self.cards[i].HInfo ~= nil then
            hid = self.cards[i].HInfo.hid
        end
        table.insert(myTeam, hid)

        if hid ~= team[i] then
            needSave = true
        end

        sum = sum + hid
    end

    if sum <= 0 then
        PopBox:ShowPopID(20020)
    end

    local onsuccess = function()
        if needSave then
            self.towerController.EDPanel:RefeshBattleTeam()
        end
        self:Show(false)
    end

    local onfaild = function(msg)
        -- PopBox:ShowPopTex(msg)
    end

    if needSave then
        GBIns:saveTeam(10, json.encode(myTeam), onsuccess, onfaild)
    else
        onsuccess()
    end
end

function TowerTeamChangePanel:onBackClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self:OnSaveClick()
end

function TowerTeamChangePanel:ShowTeam()
    for i, v in ipairs(self.cards) do
        v:HideCard()
    end

    local team = GBIns:getTowerTeam()
    for i = 1, 4 do
        if team[i] ~= -1 and team[i] ~= 0 and team[i] ~= nil then
            self.cards[i]:ShowCard(GBIns:getHeroWithHeroId(team[i]))
        end
    end

    for k, v in ipairs(GBIns.heros) do
        local hero = v

        local shi = self:GetHeroItem()
        shi:Refesh(hero)
        for i, card in ipairs(self.cards) do
            if card.HInfo ~= nil and card.HInfo.hid == hero.hid then
                if (hero.towerHP or 0) > 0 then
                    shi:MakeSelected(true)
                    card:SetHp(hero.towerHP / 10000)
                    card:SetUp(hero.towerUP / 10000)
                else
                    card:HideCard()
                end
            end
        end
        shi:SetHp(hero.towerHP / 10000)
        shi:SetUp(hero.towerUP / 10000)
    end

    self.heroDrop:onItemClick2(1)
end

function TowerTeamChangePanel:inTeam(id)
    for i = 1, 4 do
        if self.cards[i].HInfo ~= nil and self.cards[i].HInfo.hid ~= id then
            return true
        end
    end
    return false
end

function TowerTeamChangePanel:sortHero()
    local by = self.heroDrop.IndexNow or 1

    local srcList = self.selectHeroItems

    local sortType = {"lv", "star2", "Rarity", "Job", "Element"}

    local sortFunc = function(a, b)
        local inTeamA = 0
        if self:inTeam(a.HInfo.hid) ~= nil then
            inTeamA = 1
        end
        local inTeamB = 0
        if self:inTeam(b.HInfo.hid) ~= nil then
            inTeamB = 1
        end
        if inTeamA == inTeamB then
            if a.HInfo["" .. sortType[by]] == b.HInfo["" .. sortType[by]] then
                return a.HInfo.CName < b.HInfo.CName
            end
            return a.HInfo["" .. sortType[by]] > b.HInfo["" .. sortType[by]]
        else
            return inTeamA > inTeamB
        end
    end

    table.sort(srcList, sortFunc)

    for i = 1, #self.selectHeroItems do
        self.selectHeroItems[i].transform:SetAsLastSibling()
    end
end

function TowerTeamChangePanel:sortDress()
    local by = self.dressDrop.IndexNow or 1

    local srcList = self.showList

    local sortType = {"lv", "star", "Rarity"}

    local sortFunc = function(a, b)
        local inTeamA = 0
        if self:inTeam(a.id, 2) ~= nil then
            inTeamA = 1
        end
        local inTeamB = 0
        if self:inTeam(b.id, 2) ~= nil then
            inTeamB = 1
        end
        if inTeamA == inTeamB then
            if a["" .. sortType[by]] == b["" .. sortType[by]] then
                return a.CName < b.CName
            end
            return a["" .. sortType[by]] > b["" .. sortType[by]]
        else
            return inTeamA > inTeamB
        end
    end

    table.sort(srcList, sortFunc)
end

return TowerTeamChangePanel

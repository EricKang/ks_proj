local AsyncUI = require("Utils.AsyncUI")
local PuppetReadyPage = {}

PuppetReadyPage.__index = PuppetReadyPage

local PuppetVSInfo = import(".PuppetVSInfo")
local HeroAndDressItem = import(".HeroAndDressItem")
local UIDropDown2 = import("ControllerLayer/TwoStageBox/SortScreen/UIDropDown2")
local UnitConfig = import("Config.UnitConfig")
local DressConfig = import("Config.DressConfig")
local BattleData = import("Scenes.BattleScene.BattleData")
local ResearchControllerLayer = import("ControllerLayer.NewBase.ResearchControllerLayer")
local GameConfig = require "Config.GameConfig"
local TeamAIManual = import("ControllerLayer.Team.TeamAIManual")

function PuppetReadyPage:New(transform, onAllEnd)
    local self = {}
    setmetatable(self, PuppetReadyPage)

    self.transform = transform
    self.gameObject = transform.gameObject

    self.onAllEnd = onAllEnd

    self.content = self.transform:Find("content")

    self.btn = self.content:Find("startBtn"):GetComponent("JButton")
    self.btn:SetOnClickLuaCallback(
        function(_jb)
            self:OnStartClick()
        end
    )

    self.selectPos = nil

    self.team = CloneTable(GBIns:GetTeam(7) or {})

    self.infoL =
        PuppetVSInfo:New(
        self.content:Find("Linfo"),
        handler(self, self.onTeamHeroClick),
        handler(self, self.onTeamDressClick),
        handler(self, self.onHeroPick),
        handler(self, self.onHeroDrag),
        handler(self, self.onHeroPut),
        handler(self, self.onDressPick),
        handler(self, self.onDressDrag),
        handler(self, self.onDressPut)
    )
    self.infoR = PuppetVSInfo:New(self.content:Find("Rinfo"))

    self.sc = self.content:Find("scroll"):GetComponent("SuperScrollViewController")
    local itemGo = self.content:Find("item").gameObject
    itemGo:SetActive(false)
    self.scrollItems = {}
    self.showList = {}
    self.sc:NewScroll(itemGo, 0, handler(self, self.onRefreshScrollItem))

    --等级， 星级， 稀有度， （职业）, 属性
    local heroSelects = {GetUITransTex(10047), GetUITransTex(10051), GetUITransTex(10413), GetUITransTex(10412), GetUITransTex(11332)}
    self.heroDrop = UIDropDown2:New2(self.content:Find("HeroDropDown"), heroSelects, handler(self, self.sortHero))
    self.heroDrop:onItemClick2(1)
    --等级， 星级， 稀有度
    local dressSelects = {GetUITransTex(10047), GetUITransTex(10051), GetUITransTex(10413)}
    self.dressDrop = UIDropDown2:New2(self.content:Find("DressDropDown"), dressSelects, handler(self, self.sortDress))
    self.dressDrop:onItemClick2(1)

    self.content:Find("editSkillBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onEditSkillClick))
    self.content:Find("editSkillBtn").gameObject:SetActive(true)

    self.aiManualBtn = self.content:Find("aiManualBtn").gameObject
    self.aiManualBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onAIManualClick))

    self.aiManualBtn:SetActive(inWhiteList())
    return self
end

function PuppetReadyPage:onAIManualClick( )
    self:saveTeam(function()
        GBIns:getTeamAI(7, AsyncUI.action(function(data)

            AsyncUI.new(TeamAIManual, getRootPos(), function()
                self.gameObject:SetActive(true)
            end, handler(self, self.onBackHomeBtnClick), 7, data)
    self.gameObject:SetActive(false)
        end, true, false), NOP)
    end)
end

function PuppetReadyPage:checkEmpty()
    for k, v in pairs(self.infoL.teams) do
        if v.info == nil then
            self:onTeamHeroClick(v)
            break
        end
    end
end

function PuppetReadyPage:onEditSkillClick()
    return AsyncUI.run(function()
    if not GBIns:doesBuildingUnlock(108) then
        PopBox:ShowPopID(20237)
        return
    end
    -- self:saveTeam(
    -- function()

    local layer =
        AsyncUI.new(ResearchControllerLayer, getRootPos(), function()
            self.gameObject:SetActive(true)
        end, self.onAllEnd, {7})
    self.gameObject:SetActive(false)
    layer:Show(true, 7)
    -- end
    -- )

    end)
end

function PuppetReadyPage:initTeamSkill(onInitEnd)
    local GameConfig = GameConfig.instance()
    local SkillList = GameConfig.CommonCards

    GBIns:saveCommonSkill(7, SkillList, onInitEnd, NOP)
end

function PuppetReadyPage:SetActive(b)
    self.gameObject:SetActive(b)
    if b then
        self:checkEmpty()
        self:showHeroList()
    end
end

function PuppetReadyPage:OnStartClick()
    self:saveTeam(handler(self, self.startFight))
end

function PuppetReadyPage:startFight()
    local asyn_pms = {}

    asyn_pms.target = self.Item.id
    asyn_pms.hand = 0
    GBIns:startBattle(
        7,
        4,
        function(data)
            -- body
            BattleSceneFrom = "pvecontroller" .. "|" .. 4
            BattleData.pms = data
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function()
            -- body
        end,
        asyn_pms
    )
end

function PuppetReadyPage:onRefreshScrollItem(tr, index)
    local ID = index + 1
    local pp = nil
    for k, v in pairs(self.scrollItems) do
        if v.transform == tr then
            pp = v
            break
        end
    end
    if pp == nil then
        pp = HeroAndDressItem:New(tr, handler(self, self.onHeroAndDressItemClick))
        table.insert(self.scrollItems, pp)
    end

    local data = self.showList[ID]
    local id = data.hid
    local _type = 1
    if data.hid == nil then
        id = data.id
        _type = 2
    end
    pp:refreshMe(data, self:inTeam(id, _type))
end

function PuppetReadyPage:onHeroAndDressItemClick(data)
    self:changeTeam(data)
    if data.hid ~= nil then
        self:checkEmpty()
    end
end

function PuppetReadyPage:changeTeam(data)
    if self.selectPos ~= nil then
        local idx = self.selectPos.idx
        if data.remove ~= nil then
            local hid = self.team[idx]
            local hero = GBIns:getHeroWithHeroId(hid)
            if hero then
                hero:updateDress(nil, 7)
            end
            if data.remove == 1 then
                self.team[idx] = -1
                self.selectPos:SetNull()
                self.selectPos:makeSelect(1)
                self:showHeroList()
            else
                self.selectPos:SetDress()
                self.selectPos:makeSelect(2)
                self:showDressList()
            end
        else
            if data.hid ~= nil then
                local hid = data.hid
                local hero1 = GBIns:getHeroWithHeroId(hid)
                local oldIdx = self:inTeam(hid, 1)
                local dressAtCur = nil
                local hid2 = self.team[idx]
                local hero2 = GBIns:getHeroWithHeroId(hid2)
                if hero2 then
                    dressAtCur = hero2.did7
                    hero2:updateDress(hero1.did7, 7)
                end

                if oldIdx then
                    self.team[oldIdx] = hid2
                    local data = self:getMemberData(hid2)
                    self.infoL.teams[oldIdx]:SetHero(data)
                end

                hero1:updateDress(dressAtCur, 7)

                self.team[idx] = hid
                self.selectPos:SetHero(self:getMemberData(hid))
                self.selectPos:makeSelect(1)
                self:showHeroList()
            elseif data.id ~= nil then
                local dress2 = data.id
                local oldIdx = self:inTeam(dress2, 2)
                local heroA = GBIns:getHeroWithHeroId(self.team[idx])
                local dress1 = nil
                if heroA then
                    dress1 = heroA.did7
                    heroA:updateDress(dress2, 7)
                end

                local heroB = nil
                if oldIdx then
                    local hid = self.team[oldIdx]
                    heroB = GBIns:getHeroWithHeroId(hid)
                    if heroB then
                        heroB:updateDress(dress1, 7)
                    end
                    self.infoL.teams[oldIdx]:SetDress(self:getDressData(dress1))
                end

                self.infoL.teams[idx]:SetDress(self:getDressData(dress2))
                self.selectPos:makeSelect(2)
                self:showDressList()
            end
        end
    end
end

--[[
    type == 1  hero hid
    type == 2  dress id
]]
function PuppetReadyPage:inTeam(id, _type)
    for k, v in pairs(self.team) do
        if _type == 1 then
            if v == id then
                return k
            end
        else
            local hero = GBIns:getHeroWithHeroId(v)
            if hero and hero.did7 == id then
                return k
            end
        end
    end
    return nil
end

function PuppetReadyPage:onTeamHeroClick(pp)
    print("on Hero click")
    if not self.inHeroDrag then
        self:showHeroList()
        self:setSelectPos(pp, 1)
        if pp.info ~= nil then
            self:changeTeam({remove = 1})
        end
    end
end

function PuppetReadyPage:onTeamDressClick(pp)
    if not self.inDressDrag then
        self:showDressList()
        self:setSelectPos(pp, 2)
        if pp.dressId ~= nil then
            self:changeTeam({remove = 2})
        end
    end
end

function PuppetReadyPage:setSelectPos(pp, type)
    if self.selectPos ~= nil then
        self.selectPos:makeSelect(nil)
    end

    self.selectPos = pp
    if pp then
        self.selectPos:makeSelect(type)
    end
end

function PuppetReadyPage:showHeroList()
    self.heroDrop.gameObject:SetActive(true)
    self.dressDrop.gameObject:SetActive(false)

    self.showList = CloneTable(GBIns:getHeroList())
    self:sortHero()
end

function PuppetReadyPage:showDressList()
    self.heroDrop.gameObject:SetActive(false)
    self.dressDrop.gameObject:SetActive(true)

    local list = GBIns:getDressList()
    self.showList = {}
    for k, v in pairs(list) do
        local dressJo = DressConfig.instance():getDressById(v.did)
        if dressJo.p1_type ~= 2 then
            table.insert(self.showList, v)
        end
    end
    self:sortDress()
end

function PuppetReadyPage:sortHero()
    local by = self.heroDrop.IndexNow or 1

    local srcList = self.showList

    local sortType = {"lv", "star2", "Rarity", "Job", "Element"}

    local sortFunc = function(a, b)
        local inTeamA = 0
        if self:inTeam(a.hid, 1) ~= nil then
            inTeamA = 1
        end
        local inTeamB = 0
        if self:inTeam(b.hid, 1) ~= nil then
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
    self.sc:ContinueScroll(#self.showList)
end

function PuppetReadyPage:sortDress()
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
    self.sc:ContinueScroll(#self.showList)
end

function PuppetReadyPage:refreshMe(enemy)
    self.Item = enemy
    local enemyTeam = enemy.team or {}
    local enemyRank = enemy.rank
    local team = CloneTable(GBIns:GetTeam(7) or {})
    self.team = team

    self.orgTeamData = {}

    for k, v in pairs(team) do
        local data = self:getMemberData(v)
        table.insert(self.orgTeamData, data or {})
    end
    self.infoR:refreshMe(enemyTeam, enemyRank)
    self.infoL:refreshMe(self.orgTeamData, nil)

    self:showHeroList()
end

function PuppetReadyPage:getMemberData(hid)
    local data = nil
    local hero = GBIns:getHeroWithHeroId(hid)
    if hero then
        local dress = GBIns:getDressById(hero.did7) or {}
        data = {
            sid = hero.hid,
            lv = hero.lv,
            star = hero.star2,
            skin = hero.skin,
            dressId = hero.did7,
            dress = dress.did,
            dlv = dress.lv,
            dstar = dress.star
        }
    end

    return data
end

function PuppetReadyPage:getDressData(id)
    local dress = GBIns:getDressById(id)
    local data = nil
    if dress then
        data = {
            dressId = id,
            dress = dress.did,
            dstar = dress.star,
            dlv = dress.lv
        }
    end
    return data
end

function PuppetReadyPage:saveTeam(onend)
    local TeamJS = {}
    local needSaveTeam = false

    if not GBIns:isTeamNotEmpty(self.team) then
        PopBox:ShowPopID(20020)
        return
    end

    local GBTeam = GBIns:GetTeam(7)
    local nowTeam = {}
    local myTeam = self.team
    for k, v in pairs(myTeam) do
        local data = self:getMemberData(v) or {}
        table.insert(nowTeam, data)
    end

    for j = 1, 4 do
        if self.orgTeamData[j].sid ~= nowTeam[j].sid or self.orgTeamData[j].dressId ~= nowTeam[j].dressId then
            needSaveTeam = true
            break
        end
    end

    local count = 0
    for i = 1, 4 do
        local sid = nowTeam[i].sid
        for k, v in pairs(self.orgTeamData) do
            if v.sid == sid then
                count = count + 1
                break
            end
        end
    end

    local isSwitch = count == 4

    local onsuccess = function()
        if onend then
            onend()
        end
    end

    if needSaveTeam then
        local data = {}
        for k, v in pairs(myTeam) do
            local hero = GBIns:getHeroWithHeroId(v)
            local temp = nil
            if hero then
                temp = {
                    hid = v,
                    ud_id = hero.did7 or 0
                }
            else
                temp = {
                    hid = -1,
                    ud_id = 0
                }
            end
            table.insert(data, temp)
        end
        --没有人也可以退出
        -- local afterInitSkill = function()
        GBIns:saveTeamAndEquipment(7, data, onsuccess, NOP)
        -- end

        -- if isSwitch then
        --     self:initTeamSkill(afterInitSkill)
        -- else
        --     afterInitSkill()
        -- end
    else
        onsuccess()
    end
end

function PuppetReadyPage:onHeroPick(pp)
    if pp.hid then
        self.inHeroDrag = true
        pp.heroNode:GetComponent("Canvas").sortingOrder = 10
    end
end

function PuppetReadyPage:onHeroDrag(pp)
    if pp.hid then
        local mousePos = UnityEngine.Input.mousePosition
        local wPos = getUICamera():GetComponent("Camera"):ScreenToWorldPoint(mousePos)
        pp.heroNode.transform.position = Vector3(wPos.x, wPos.y, 0)
    end
end

function PuppetReadyPage:onHeroPut(pp)
    print("on Hero put")

    pp.heroNode.transform.localPosition = Vector3(56, 35, 0)
     --pp.orgHeroPos
    pp.heroNode:GetComponent("Canvas").sortingOrder = 1
    if pp.hid then
        local mousePos = UnityEngine.Input.mousePosition
        local isIn = false
        for k, v in pairs(self.infoL.teams) do
            if UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(v.transform, Vector2(mousePos.x, mousePos.y), getUICamera():GetComponent("Camera")) then
                isIn = true
                -- self.selectPos = v
                self:setSelectPos(v, 1)
                self:changeTeam({hid = pp.hid})
                -- self:setSelectPos(nil)
                break
            end
        end
    end

    coroutine.start(
        function()
            if not AsyncUI.step(1) then return end
            self.inHeroDrag = false
        end,
        self.transform
    )
end

function PuppetReadyPage:onDressPick(pp)
    if pp.dressId then
        self.inDressDrag = true
        pp.dressNode:GetComponent("Canvas").sortingOrder = 10
    end
end

function PuppetReadyPage:onDressDrag(pp)
    if pp.dressId then
        local mousePos = UnityEngine.Input.mousePosition
        local wPos = getUICamera():GetComponent("Camera"):ScreenToWorldPoint(mousePos)
        pp.dressNode.transform.position = Vector3(wPos.x, wPos.y, 0)
    end
end

function PuppetReadyPage:onDressPut(pp)
    pp.dressNode.transform.localPosition = Vector3(-0.8, 0, 0)
     --pp.orgDressPos
    pp.dressNode:GetComponent("Canvas").sortingOrder = 1
    if pp.dressId then
        local mousePos = UnityEngine.Input.mousePosition
        local isIn = false
        for k, v in pairs(self.infoL.teams) do
            if UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(v.transform, Vector2(mousePos.x, mousePos.y), getUICamera():GetComponent("Camera")) then
                isIn = true
                if v.hid ~= nil then
                    -- self.selectPos = v
                    self:setSelectPos(v, 2)
                    self:changeTeam({id = pp.dressId})
                -- self:setSelectPos(nil)
                end
                break
            end
        end
    end

    coroutine.start(
        function()
            if not AsyncUI.step(1) then return end
            self.inDressDrag = false
        end,
        self.transform
    )
end

function PuppetReadyPage:onLeave(func)
    self:setSelectPos(nil)
    if GBIns:isTeamNotEmpty(self.team) then
        PopTalkBox:ShowContentWc(
            "10069",
            function()
                self:saveTeam(func)
            end,
            func
        )
    else
        func()
    end
end

return PuppetReadyPage

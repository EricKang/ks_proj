local AsyncUI = require("Utils.AsyncUI")
local DiaryControllerLayer = {}

DiaryControllerLayer.__index = DiaryControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local ChapterConfig = import("Config.ChapterConfig")
local UnitConfig = import("Config.UnitConfig")
local ManualConfig = import("Config.ManualConfig")
local StoryConfig = import("Config.StoryConfig")
local StageConfig = import("Config.StageConfig")
local ActiveConfig = import("Config.ActiveConfig")
local SubStageConfig = import("Config.SubStageConfig")

local StoryControllerLayer = require "ControllerLayer.StoryControllerLayer"
local StoryListItem = import(".StoryListItem")
local GuideChapterItem = import("ControllerLayer.NewBase.GuideChapterItem")
local GuideHeroItem = import(".GuideHeroItem")
local DairyChapterTag = import(".DairyChapterTag")
local subStoryData = import("Config.data.SubStory")
local ClueItem = import("ControllerLayer.NewBase.ClueItem")

--index: 1-主线 2-好感度 3-支线 4-线索 5-活动
function DiaryControllerLayer:New(parent, onFinish, onAllFinish, index, onloadcomplete)
    local self = {}
    setmetatable(self, DiaryControllerLayer)
    self.parent = parent
    self.onFinish = onFinish
    self.onAllFinish = onAllFinish
    self.index = index
    self._uiClass = DiaryControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.NewBase.DiaryControllerLayer", AsyncUI.pack(parent, onFinish, onAllFinish, index), onloadcomplete)
end

function DiaryControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Guide/DiaryController"
    }, oncomplete)
end

function DiaryControllerLayer:afterpreload(parent, onFinish, onAllFinish, index)



    self.onFinish = onFinish
    self.onAllFinish = onAllFinish

    LuaResManager:loadRes(
        "Guide",
        "DiaryController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end, true, false)
    )

    local titleTr = self.transform:Find("title")
    titleTr:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBackClick))
    titleTr:Find("backHome"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onHomeBackClick))
    --章节选择
    self.storyPage = self.transform:Find("storyPage").gameObject
    local storyPageTr = self.storyPage.transform
    self.chapterScroll = storyPageTr:Find("Scroll"):GetComponent("SuperScrollViewController")
    local chapterItem = storyPageTr:Find("chapterItem").gameObject
    chapterItem:SetActive(false)
    self.chapterScroll:NewScroll(
        chapterItem,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:onRefreshChapter(Tr_item, _ItemId + 1)
        end, true, false)
    )
    --好感度选择
    self.favorPage = self.transform:Find("favorPage").gameObject
    local favorPageTr = self.favorPage.transform
    self.favorScroll = favorPageTr:Find("Scroll"):GetComponent("SuperScrollViewController")
    local favorItem = favorPageTr:Find("item").gameObject
    favorItem:SetActive(false)
    self.favorScroll:NewScroll(
        favorItem,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:onRefreshHero(Tr_item, _ItemId + 1)
        end, true, false)
    )
    --剧情选择界面
    self.listPage = self.transform:Find("listPage").gameObject
    local listPageTr = self.listPage.transform
    self.listScroll = listPageTr:Find("Scroll"):GetComponent("SuperScrollViewController")
    local listItem = listPageTr:Find("item").gameObject
    listItem:SetActive(false)
    self.listScroll:NewScroll(
        listItem,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:onRefreshStoryItem(Tr_item, _ItemId + 1)
        end, true, false)
    )

    self.chapterTags = {}
    self.tagScroll = listPageTr:Find("tagScroll").gameObject
    self.tagRoot = listPageTr:Find("tagScroll/Mask/chapterTags")
    self.tagItem = listPageTr:Find("tagScroll/Mask/chapterTags/item")
    self.tagItem.gameObject:SetActive(false)
    local tag = DairyChapterTag:New(self.tagItem, handler(self, self.openListPage))
    table.insert(self.chapterTags, tag)
    self:initChapterTags()
    --线索界面
    self.cluePage = self.transform:Find("cluePage").gameObject
    self.clueScroll = self.cluePage.transform:Find("Scroll"):GetComponent("SuperScrollViewController")
    local clueItem = self.cluePage.transform:Find("noteItem").gameObject
    clueItem:SetActive(false)
    self.clueScroll:NewScroll(
        clueItem,
        0,
        AsyncUI.action(function(tr, itemId)
            self:onRefreshClueItem(tr, itemId + 1)
        end, true, false)
    )
    self.clueInfo = self.cluePage.transform:Find("Info/tScroll/Viewport/Content/t"):GetComponent("Text")
    self.clueTitle = self.cluePage.transform:Find("Info/title"):GetComponent("Text")
    self.clueInfo.text = ""
    self.clueTitle.text = ""

    self.clueInfoScroll = self.cluePage.transform:Find("Info/tScroll"):GetComponent("ScrollRect")
    self.clueInfoScroll.verticalNormalizedPosition = 1
    -- self.turnPage = self.cluePage.transform:Find("Info/turnPage").gameObject
    -- self.turnPage.transform:Find("btnleft"):GetComponent("JButton"):SetOnClickLuaCallback(
    --     function()
    --         self:changeCluePage(-1)
    --     end
    -- )
    -- self.turnPage.transform:Find("btnright"):GetComponent("JButton"):SetOnClickLuaCallback(
    --     function()
    --         self:changeCluePage(1)
    --     end
    -- )
    -- self.cluePageNum = self.turnPage.transform:Find("pageNum"):GetComponent("Text")
    -- self.turnPage:SetActive(false)

    self.chapterList = {}
    self.chapterItems = {}

    self.heroList = {}
    self.heroScreen = 0 -- 势力选择
    self.heroItems = {}

    --剧情列表
    self.storyList = {}
    self.storyListItems = {}

    --线索列表
    self.clueItems = {}
    self.clueList = {}
    self.unlockClueIndexes = {}
    self.nowClueIndex = 0

    self:Show(true)
    self.initIndex = index
    if index == 1 or index == 3 or index == 5 then
        self.storyPage:SetActive(true)
        self.listPage:SetActive(false)
        self.favorPage:SetActive(false)
        self.cluePage:SetActive(false)

        self:refreshChapterScroll()
    elseif index == 2 then
        self.storyPage:SetActive(false)
        self.listPage:SetActive(false)
        self.favorPage:SetActive(true)
        self.cluePage:SetActive(false)

        self:refreshHeroScroll()
    elseif index == 4 then
        self.storyPage:SetActive(false)
        self.listPage:SetActive(false)
        self.favorPage:SetActive(false)
        self.cluePage:SetActive(true)

        self:refreshClueScroll()
    end

    return self

end

function DiaryControllerLayer:Show(b)
    self.gameObject:SetActive(b)
    if b then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function DiaryControllerLayer:refreshChapterScroll()
    self:getchapterList()
    self.chapterScroll:ContinueScroll(#self.chapterList)
end

-- 主线/支线剧情   5:活动剧情
function DiaryControllerLayer:getchapterList()
    table.Clear(self.chapterList)

    local Chapts = ChapterConfig.instance().cfgs
    if self.initIndex == 1 or self.initIndex == 3 then
        for k, v in pairs(Chapts) do
            if v.id > 0 and v.id < 100 then
                table.insert(self.chapterList, v)
            end
        end
    elseif self.initIndex == 5 then
        for k, v in pairs(Chapts) do
            if v.type == 8 then
                table.insert(self.chapterList, v)
            end
        end
    end

    table.sort(
        self.chapterList,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )
end

function DiaryControllerLayer:initChapterTags()
    local Chapts = ChapterConfig.instance().cfgs
    local cfgs = {}
    for k, v in pairs(Chapts) do
        if v.id > 0 and v.id < 100 then
            table.insert(cfgs, v)
        end
    end

    table.sort(
        cfgs,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )

    for i = 1, #cfgs - 1 do
        local go = newObject(self.tagItem.gameObject)
        go.transform:SetParent(self.tagRoot)
        go.transform.localScale = Vector3(1, 1, 1)
        local tag = DairyChapterTag:New(go.transform, handler(self, self.openListPage))
        table.insert(self.chapterTags, tag)
    end

    for k, v in pairs(self.chapterTags) do
        v.gameObject:SetActive(true)
        v:refreshMe(cfgs[k])
    end
end

function DiaryControllerLayer:onRefreshChapter(tr, index)
    for k, v in pairs(self.chapterItems) do
        if v.transform == tr then
            v:refreshMe(self.chapterList[index])
            return
        end
    end

    local pp = GuideChapterItem:New(tr, handler(self, self.openListPage))
    pp:refreshMe(self.chapterList[index])
    table.insert(self.storyListItems, pp)
end

--好感度剧情
function DiaryControllerLayer:refreshHeroScroll()
    self:getHeroList()
    self.favorScroll:ContinueScroll(#self.heroList)
end

function DiaryControllerLayer:getHeroList()
    table.Clear(self.heroList)
    local ManualList = ManualConfig.instance():getHeroList()
    for k, v in pairs(ManualList) do
        if self.heroScreen == 0 then
            table.insert(self.heroList, v)
        else
            local ucfg = UnitConfig.instance():getHeroCfgById(v.id)
            if ucfg.influence_id == self.heroScreen then
                table.insert(self.heroList, v)
            end
        end
    end

    table.sort(
        self.heroList,
        AsyncUI.action(function(a, b)
            local valA = self:getFavorHeroVal(a)
            local valB = self:getFavorHeroVal(b)
            return valA > valB
        end, true, false)
    )
end

function DiaryControllerLayer:getFavorHeroVal(hero)
    local val = 0
    local hid = hero.sid
    if GBIns:getHeroWithHeroId(hid) then
        local num1 = hid % 100
        local baseNum = 7000 + num1 * 10
        for i = 1, 4 do
            if not GBIns:IsStageDone(baseNum + i) then
                val = val + 1
            else
                break
            end
        end
    else
        val = -1
    end

    return val
end

function DiaryControllerLayer:onRefreshHero(tr, index)
    for k, v in pairs(self.heroItems) do
        if v.transform == tr then
            v:refreshMe(self.heroList[index])
            return
        end
    end

    local pp = GuideHeroItem:New(tr, handler(self, self.openListPage))
    pp:refreshMe(self.heroList[index])
    table.insert(self.heroItems, pp)
end

function DiaryControllerLayer:openListPage(cid)
    self.listPageOpen = true

    for k, v in pairs(self.chapterTags) do
        v:makeSelect(cid == v.chapterId)
    end

    if self.initIndex == 2 or self.initIndex == 5 then
        self.tagScroll:SetActive(false)
    elseif self.initIndex == 1 or self.initIndex == 3 then
        self.tagScroll:SetActive(true)
    end

    self.storyPage:SetActive(false)
    self.listPage:SetActive(true)
    self.favorPage:SetActive(false)

    self:getStoryListByChapterId(cid)
    self.listScroll:ContinueScroll(#self.storyList)
end

--剧情list  storyType 1:主线 2:好感度  3:支线  5:活动
function DiaryControllerLayer:getStoryListByChapterId(cid)
    table.Clear(self.storyList)
    local inquiryForwordList = {419, 706}
    if self.initIndex == 1 or self.initIndex == 2 or self.initIndex == 5 then
        local chapterCfg = ChapterConfig.instance():getCfgWithId(cid)
        -- 章节配置为调查任务类，且序章剧情已经读过了
        if chapterCfg.type == 8 and UnityEngine.PlayerPrefs.GetInt("Investigation" .. inquiryForwordList[cid % 10] .. (GBIns.id or 0)) == 1 then
            -- 手动配置的item
            table.insert(self.storyList, {storyType = self.initIndex, manualCfg = {storyId = inquiryForwordList[cid % 10], name = GetUITransTex(11225), isManual = true}})
        end

        local stageIds = chapterCfg.StageIds
        for k, v in pairs(stageIds) do
            if not GBIns:IsStageDone(v) then
                local sJo = StageConfig.instance():getCfgWithId(v)
                local t_info = "pve_begin_" .. sJo.id
                local t_info2 = "pve_after_" .. sJo.id

                local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
                local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)
                if story1 or story2 then
                    table.insert(self.storyList, {storyType = self.initIndex, stageId = v})
                end
            end
        end
        if chapterCfg.type == 8 and UnityEngine.PlayerPrefs.GetInt("Investigation" .. INVSTORYID .. (GBIns.id or 0)) == 1 then
            if self.storyList[2] ~= nil then
                self.storyList[1].manualCfg.nextStage = self.storyList[2].stageId
            end
        end
    elseif self.initIndex == 3 then
        --支线
        local subStoryList = SubStageConfig.instance():getListByChapter(cid)
        for k, v in pairs(subStoryList) do
            local stageId = v.stage_id
            if not GBIns:IsStageDone(stageId) then
                local st = GBIns:getStageWithSId(stageId)
                local unlockList = st.Sub_story or {}
                for _, subId in pairs(unlockList) do
                    if tonumber(subId) == v.id then
                        table.insert(self.storyList, {storyType = 3, cfg = v})
                        break
                    end
                end
            end
        end
    end
end

function DiaryControllerLayer:onRefreshStoryItem(tr, index)
    for k, v in pairs(self.storyListItems) do
        if v.transform == tr then
            v:refreshMe(index, self.storyList[index])
            return
        end
    end

    local pp = StoryListItem:New(tr, handler(self, self.playStory))
    pp:refreshMe(index, self.storyList[index])
    table.insert(self.storyListItems, pp)
end

--线索
function DiaryControllerLayer:refreshClueScroll()
    self:getClueList()
    self.clueScroll:ContinueScroll(#self.clueList)
end

function DiaryControllerLayer:getClueList()
    table.Clear(self.clueList)
    table.Clear(self.unlockClueIndexes)
    self.clueList = subStoryData
    for k, v in pairs(subStoryData) do
        if GBIns:isSubStoryReaded(v.id) then
            table.insert(self.unlockClueIndexes, k)
        end
    end
end

function DiaryControllerLayer:onRefreshClueItem(tr, index)
    for k, v in pairs(self.clueItems) do
        if v.transform == tr then
            v:refreshMe(self.clueList[index], index)
            v:makeSelect(index == self.nowClueIndex)
            return
        end
    end

    local pp = ClueItem:New(tr, handler(self, self.onClueItemClick))
    pp:refreshMe(self.clueList[index], index)
    pp:makeSelect(index == self.nowClueIndex)
    table.insert(self.clueItems, pp)
end

function DiaryControllerLayer:onClueItemClick(item)
    self:setNowClueIndex(item.index)
    self:changeClueInfo(self.clueList[self.nowClueIndex])

    -- self.turnPage:SetActive(true)
end

function DiaryControllerLayer:setNowClueIndex(index)
    self.nowClueIndex = index
    for k, v in pairs(self.clueItems) do
        v:makeSelect(v.index == self.nowClueIndex)
    end
end

function DiaryControllerLayer:changeCluePage(num)
    local nowIndex = table.indexOf(self.unlockClueIndexes, self.nowClueIndex)
    if nowIndex then
        local nextIndex = nowIndex + num
        if nextIndex < 1 then
            nextIndex = #self.unlockClueIndexes
        elseif nextIndex > #self.unlockClueIndexes then
            nextIndex = 1
        end

        self:setNowClueIndex(nextIndex)
        self:changeClueInfo(self.clueList[self.nowClueIndex])
    end
end

function DiaryControllerLayer:changeClueInfo(cfg)
    self.clueTitle.text = cfg.plus_title or ""
    self.clueInfo.text = cfg.plus_story or ""

    self.clueInfo.gameObject:SetActive(false)

    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.step(1) then return end
            self.clueInfo.gameObject:SetActive(true)
            self.clueInfoScroll.verticalNormalizedPosition = 1
        end, true, false)
    )

    -- self.cluePageNum.text = self.nowClueIndex .. "/" .. #self.clueList
end

--播放剧情  initIndex为3时，传入的是支线任务的配置, choiceType: 0 支线  1：战斗前  2：战斗后
function DiaryControllerLayer:playStory(data, choiceType)
    return AsyncUI.run(function()
    local storyid = 0
    local nextStage = 0

    local story1 = nil
    local story2 = nil
    local isManual = false
    if type(data) == "table" and data.isManual then
        storyid = data.storyId
        nextStage = data.nextStage
        isManual = true
    elseif self.initIndex == 1 or self.initIndex == 2 or self.initIndex == 5 then
        self.NowStage = data
        nextStage = data

        local t_info = "pve_begin_" .. data
        local t_info2 = "pve_after_" .. data

        story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
        story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)

        if choiceType == 1 then
            if story1 then
                storyid = story1.id
            end
        elseif choiceType == 2 then
            if story2 then
                storyid = story2.id
            end
        end
    elseif self.initIndex == 3 then
        self.NowStage = data.stage_id
        storyid = data.story_id
    end

    if storyid ~= 0 then

        local storyConroller =
            AsyncUI.new(StoryControllerLayer, getRootPos(), AsyncUI.action(function()
            end, true, false), AsyncUI.action(function()
            end, true, false))
    self.gameObject:SetActive(false)
        storyConroller:playStoryByChoice(
            tonumber(storyid),
            AsyncUI.action(function(afterChoice)
                local nextStype = -1
                local nextStageId = 0
                local noNextFunc = AsyncUI.action(function()
                    afterChoice()
                    self.gameObject:SetActive(true)
                end, true, false)
                if isManual then --手动配置特判（手动配置： 调查任务序章）
                    local stageId = nextStage
                    if nextStage then
                        PopTalkBox:ShowContentWc(
                            "10068",
                            AsyncUI.action(function()
                                afterChoice()
                                self:playStory(stageId, 1)
                            end, true, false),
                            noNextFunc
                        )
                    else
                        noNextFunc()
                    end
                    return
                elseif choiceType == 1 then
                    if story2 then
                        nextStype = 2
                        nextStageId = nextStage
                        PopTalkBox:ShowContentWc(
                            "10068",
                            AsyncUI.action(function()
                                afterChoice()
                                self:playStory(nextStageId, nextStype)
                            end, true, false),
                            noNextFunc
                        )
                        return
                    else
                        nextStageId = self:getNextStageId(nextStage)
                    end
                elseif choiceType == 0 then -- 支线任务特判
                    local nextSubId = data.id + 1
                    local nextCfg = SubStageConfig.instance():getCfgWithId(nextSubId)
                    local canGoNext = false
                    if nextCfg and not GBIns:IsStageDone(nextCfg.stage_id) then
                        local st = GBIns:getStageWithSId(nextCfg.stage_id)
                        local unlockList = st.Sub_story or {}
                        for _, subId in pairs(unlockList) do
                            if tonumber(subId) == nextCfg.id then
                                canGoNext = true
                                break
                            end
                        end
                    end

                    if canGoNext then
                        PopTalkBox:ShowContentWc(
                            "10068",
                            AsyncUI.action(function()
                                afterChoice()
                                self:playStory(nextCfg, 0)
                            end, true, false),
                            noNextFunc
                        )
                    else
                        noNextFunc()
                    end

                    return
                elseif choiceType == 2 then
                    nextStageId = self:getNextStageId(nextStage)
                end

                if nextStageId ~= nil then
                    local rs = nil

                    rs = self:getNextStoryId(nextStageId)
                    if rs ~= nil then
                        if not GBIns:IsStageDone(rs.stageId) then
                            PopTalkBox:ShowContentWc(
                                "10068",
                                AsyncUI.action(function()
                                    afterChoice()
                                    self:playStory(rs.stageId, rs.sType)
                                end, true, false),
                                noNextFunc
                            )
                        else
                            noNextFunc()
                        end
                    else
                        noNextFunc()
                    end
                else
                    noNextFunc()
                end
            end, true, false)
        )
    else
        self.gameObject:SetActive(true)
    end

    end)
end

--返回storyId, stype(0-支线， 1-战斗前， 2-战斗后， 关卡id)
function DiaryControllerLayer:getNextStoryId(sid)
    if self.initIndex == 1 or self.initIndex == 2 or self.initIndex == 5 then
        local sType = -1
        local stageId = 0
        local storyId = 0

        local t_info = "pve_begin_" .. sid
        local t_info2 = "pve_after_" .. sid

        local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
        local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)

        if story1 then
            sType = 1
            storyId = story1.id
            stageId = sid
        elseif story2 then
            sType = 2
            stageId = sid
            storyId = story2.id
        else
            local nextStage = self:getNextStageId(sid)
            if nextStage then
                return self:getNextStoryId(nextStage)
            else
                return nil
            end
        end

        return {
            sType = sType,
            stageId = stageId,
            storyId = storyId
        }
    elseif self.initIndex == 3 then
        return nil
    end
end

function DiaryControllerLayer:getNextStageId(stageId)
    local nowStageId = stageId
    local nowStageJo = StageConfig.instance():getCfgWithId(nowStageId)
    local nowChapter = nowStageJo.chapter
    local nowType = nowStageJo.stype
    local unlockDic = StageConfig.instance():getUnlockIds(nowStageId)
    local nextStageId = nil
    if nowType ~= 1 and nowType ~= 8 and nowType ~= 9 then
        return nil
    end
    if unlockDic ~= nil then
        for k, v in pairs(unlockDic) do
            local cfg = StageConfig.instance():getCfgWithId(v)
            if cfg and cfg.stype == nowType then
                if cfg.stype == 1 then
                    if (cfg.chapter or 0) % 100 > MAXCHAPTER then
                        return nil
                    end
                elseif cfg.stype == 8 then
                    local huodong = ActiveConfig.investigate
                    if huodong == nil then
                        return nil
                    end
                    local normalStages = huodong.normalStage
                    local now = GBIns:GetServerTime()
                    for _, chapter in ipairs(normalStages) do
                        local stages = chapter.zone_stages
                        local zoneStart = chapter.start_time
                        if now > zoneStart then
                            for _, stage in pairs(stages) do
                                if tonumber(v) == tonumber(stage.id) then
                                    return v
                                end
                            end
                        end
                    end
                    local secretStages = huodong.secretStage
                    for _, chapter in ipairs(secretStages) do
                        local zoneStart = chapter.start_time
                        if now > zoneStart then
                            local stage = chapter.zone_stages[1]
                            if stage ~= nil and tonumber(stage.id) == tonumber(v) then
                                return v
                            end
                        end
                    end
                    return nil
                end
                return v
            end
        end
    end
    return nil
end

function DiaryControllerLayer:onBackClick()
    if self.listPageOpen then
        self.listPageOpen = false
        self.listPage:SetActive(false)
        if self.initIndex == 2 then
            self.favorPage:SetActive(true)
        else
            self.storyPage:SetActive(true)
        end
    else
        self:Show(false)
        destroy(self.gameObject)
        self.onFinish()
    end
end

function DiaryControllerLayer:onHomeBackClick()
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllFinish()
end


AsyncUI.install(DiaryControllerLayer, "ControllerLayer.NewBase.DiaryControllerLayer", 5, true)
return DiaryControllerLayer

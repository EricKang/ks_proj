local PveChaptItem = {}

PveChaptItem.__index = PveChaptItem

local User = require "Entity.User"

local StageDic = require "Config.StageConfig"
local ChapterDic = require "Config.ChapterConfig"
local ActiveConfig = import("Config.ActiveConfig")
function PveChaptItem:Init()
    self.tex_id = self.transform:Find("Clear/id"):GetComponent("Text")
    self.tex_title = self.transform:Find("Clear/title"):GetComponent("Text")

    self.tex_id2 = self.transform:Find("New/id"):GetComponent("Text")
    self.tex_title2 = self.transform:Find("New/title"):GetComponent("Text")

    self.go_null = self.transform:Find("Null").gameObject
    self.go_clear = self.transform:Find("Clear").gameObject
    self.go_new = self.transform:Find("New").gameObject

    self.img_per = self.transform:Find("New/process"):GetComponent("Image")
    self.tex_per = self.transform:Find("New/per"):GetComponent("Text")

    self.newesStage = self.transform:Find("New/Stage").gameObject
    self.tex_newesStageIndex = self.transform:Find("New/Stage/id"):GetComponent("Text")
    self.tex_newesStageName = self.transform:Find("New/Stage/title"):GetComponent("Text")
    self.tex_newesStageInfo = self.transform:Find("New/Stage/info"):GetComponent("Text")

    self.SmallStage = self.transform:Find("New/Stage")
    self.SmallStage:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnSmallStageClick()
        end
    )

    self.img1 = self.transform:Find("Clear/img"):GetComponent("Image")
    self.img2 = self.transform:Find("New/img"):GetComponent("Image")

    self.go_clear:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnChaptClick()
        end
    )
    self.go_new:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnChaptClick()
        end
    )
    self.go_null:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnChaptClick()
        end
    )

    if self.gameObject:GetComponent(typeof(LuaFramework.LuaDelegateBehavior)) == nil then
        self.ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        self.ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
    end

    -- self.progressGo = self.transform:Find("progress").gameObject

    self.normalBar1 = self.transform:Find("New/progress/normal/barBg/bar"):GetComponent("Image")
    self.hardBar1 = self.transform:Find("New/progress/hard/barBg/bar"):GetComponent("Image")
    self.normalBarNum1 = self.transform:Find("New/progress/normal/num"):GetComponent("Text")
    self.hardBarNum1 = self.transform:Find("New/progress/hard/num"):GetComponent("Text")

    self.normalBar2 = self.transform:Find("Clear/progress/normal/barBg/bar"):GetComponent("Image")
    self.hardBar2 = self.transform:Find("Clear/progress/hard/barBg/bar"):GetComponent("Image")
    self.normalBarNum2 = self.transform:Find("Clear/progress/normal/num"):GetComponent("Text")
    self.hardBarNum2 = self.transform:Find("Clear/progress/hard/num"):GetComponent("Text")

    self.inActiveGo = self.transform:Find("New/inActive").gameObject
    self.inActiveGo2 = self.transform:Find("Clear/inActive").gameObject

    self.unlockParticle = self.transform:Find("UI_jiesuo").gameObject

    self.redPoint = self.transform:Find("TutoTalkHand").gameObject
    self.clear_redPoint = self.transform:Find("Clear/redpoint").gameObject
    self.new_redPoint = self.transform:Find("New/redpoint").gameObject
    self.clear_redPoint:SetActive(false)
    self.new_redPoint:SetActive(false)
    -- self.unlockParticle:SetActive(false)

    self.StageDic = StageDic.instance()
    self.ChapterDic = ChapterDic.instance()
end

--章节
function PveChaptItem:SetItem(Transform, _ChapterJO, onClick, onSmallClick)
    local self = {}
    setmetatable(self, PveChaptItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick
    self.onSmallClick = onSmallClick
    -- chaptId = cID;
    self.ChapterJO = _ChapterJO
    self:Init()
    self:refreshMe(_ChapterJO)

    return self
end

function PveChaptItem:refreshMe(_ChapterJO)
    self.ChapterId = _ChapterJO.id
    -- if self.ChapterId == 0 then
    --     return
    -- end
    if self.ChapterId==0 then
        self.clear_redPoint:SetActive(false)
        self.new_redPoint:SetActive(false)
    end
    self.inActiveGo:SetActive(false)
    self.inActiveGo2:SetActive(false)
    if ActiveConfig:isPveEventOpen(ChaptToStageMap["c" .. _ChapterJO.type]) or ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.EXTRADROP, _ChapterJO.StageIds, true) then
        self.inActiveGo:SetActive(true)
        self.inActiveGo2:SetActive(true)
    end

    local ids = "chapt" .. self.ChapterId
    self.img1.sprite = DD.Atlas[ids]
    self.img2.sprite = DD.Atlas[ids]

    if _ChapterJO.type == 1 then
        if _ChapterJO.id == 0 then
            self.Type = 1
            self.setper = 100
        else
            local stageIds = self.ChapterDic:getCfgWithId(self.ChapterId).StageIds

            if GBIns:isStageUnlock(stageIds[1]) then
                if GBIns:IsStageDone(stageIds[#stageIds]) then
                    self.newsStageId = 0

                    local openCount = 0

                    for i, v in ipairs(stageIds) do
                        local sJO = self.StageDic:getCfgWithId(v)
                        local locked = false

                        if not GBIns:isStageUnlock(sJO.unlock) then
                            locked = true
                        end

                        if not GBIns:IsStageDone(v) then
                            openCount = openCount + 1
                        end
                    end

                    self.newsStageId = stageIds[openCount + 1]

                    local per = openCount * 100 / #stageIds

                    local stageJo = self.StageDic:getCfgWithId(self.newsStageId)
                    if stageJo.stype ~= 1 then
                        self.Type = 1
                    else
                        self.Type = 2
                    end

                    self.setper = per
                else
                    self.Type = 1
                    self.setper = 0
                end
            else
                self.Type = 0
                self.setper = 0
            end
        end
    end

    self.setper0 = 0

    self.tex_id.text = _ChapterJO.desc
    self.tex_id2.text = _ChapterJO.desc
    self.tex_title.text = _ChapterJO.name
    self.tex_title2.text = _ChapterJO.name

    self.go_null:SetActive(false)
    self.go_clear:SetActive(false)
    self.go_new:SetActive(false)
    self.redPoint:SetActive(false)
    self.unlockParticle:SetActive(false)
    if self.Type == 0 then --未开启
        self.go_null:SetActive(true)
    elseif self.Type == 1 then --已完成
        self.go_clear:SetActive(true)
        self:IsHaveReward()
    elseif self.Type == 2 then --已解锁但是没有打通
        self.go_new:SetActive(true)
        self.newesStage:SetActive(true)
        self:IsHaveReward()
        if GBIns:isShowingPveRedPoint() then
            self.redPoint:SetActive(true)
        end

        local stageJo = self.StageDic:getCfgWithId(self.newsStageId)

        self.tex_newesStageIndex.text = stageJo.title
        self.tex_newesStageName.text = stageJo.name

        local desc = stageJo.desc
        if #desc > 21 then
            desc = string.sub(desc, 1, 21) .. "..."
        end
        self.tex_newesStageInfo.text = desc

        -- [[
        local arr = string.split(BattleSceneFrom, "|")
        if #arr >= 2 and arr[1] == "pvecontroller" then
            local stgid = tonumber(arr[2])
            if stgid == 0 then
                stgid = 1
            end
            local stage = tonumber(stgid)
            local sjo = self.StageDic:getCfgWithId(stage)
            local chapterid = 0
            if sjo.chapter ~= nil then
                chapterid = sjo.chapter
            end
            if stage < 5000 and sjo.stype == 1 and chapterid ~= self.ChapterId then
                local chapterJo = self.ChapterDic:getCfgWithId(chapterid)
                if chapterJo then
                    if tonumber(stage) == chapterJo.StageIds[#chapterJo.StageIds] then
                        local st = GBIns:getStageWithSId(stage)
                        if st and st.played == 1 then
                            self.go_new:SetActive(false);
                            self.go_null:SetActive(true)
                            local tw =
                            self.transform:DOScaleZ(1, 0):SetDelay(3):OnComplete(
                                funcToTweenAction(
                                        function()
                                            self.go_new:SetActive(true);
                                            self.go_null:SetActive(false)
                                            self.unlockParticle:SetActive(true)
                                        end
                                )
                            )
                        end
                    end
                end
            end
        end
    -- ]]
    end

    if self.ChapterId == 0 then
        for i = 1, 2 do
            self["normalBarNum" .. i].text = ""
            self["normalBar" .. i].fillAmount = 1
        end

        for i = 1, 2 do
            self["hardBarNum" .. i].text = ""
            self["hardBar" .. i].fillAmount = 0
        end
    else
        if self.Type == 1 or self.Type == 2 then
            -- self.progressGo:SetActive(true)
            if _ChapterJO.type == 1 then
                local normalStar, normalTotal = self:getChapterStarCount(self.ChapterId)
    
                for i = 1, 2 do
                    self["normalBarNum" .. i].text = normalStar .. "/" .. normalTotal
                    self["normalBar" .. i].fillAmount = normalStar / normalTotal
                end
    
                local hardStar, hardTotal = self:getChapterStarCount(self.ChapterId + 200)
    
                for i = 1, 2 do
                    self["hardBarNum" .. i].text = hardStar .. "/" .. hardTotal
                    self["hardBar" .. i].fillAmount = hardStar / hardTotal
                end
            end
        end
    end

    -- self.progressGo:SetActive(false)
end

function PveChaptItem:getChapterStarCount(chapterId)
    local cfg = self.ChapterDic:getCfgWithId(chapterId)
    if cfg ~= nil then
        local stageIds = cfg.StageIds
        local starCount = 0
        for k, v in pairs(stageIds) do
            local st = GBIns:getStageWithSId(v)
            if st ~= nil then
                if st.cond1 > 0 then
                    starCount = starCount + 1
                    if st.cond2 > 0 then
                        starCount = starCount + 1
                    end
                end
            end
        end
        return starCount, #stageIds * 2
    else
        return 0, 0
    end
end

function PveChaptItem:OnSmallStageClick()
    self.onSmallClick(self)
end

function PveChaptItem:OnChaptClick()
    if self.go_null.activeSelf then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20018)
        end
        return
    end
    self.onClick(self)
end

function PveChaptItem:onUpdate(_go)
    -- if self.setper0 <= self.setper then
    --     self.img_per.fillAmount = self.setper0 / 100.0
    --     self.tex_per.text = self.setper0 .. "%"
    --     self.setper0 = self.setper0 + 2
    -- end
end

function PveChaptItem:IsHaveReward()
local Star,TotalStar = self:getChapterStarCount(self.ChapterId)
local HardStar,TotalHardStar = self:getChapterStarCount(self.ChapterId+200)
    if not self.go_null.activeSelf and self.ChapterId>0  then
        
        local normalReward = ActiveConfig.checkIsHaveChaptRewardRedPoint(self.ChapterId,Star)
        local hardReward =  ActiveConfig.checkIsHaveHardChaptRewardRedPoint(self.ChapterId+200,HardStar)
        if not normalReward and not hardReward then
            self.clear_redPoint:SetActive(false)
            self.new_redPoint:SetActive(false)
        else
            self.clear_redPoint:SetActive(true)
            self.new_redPoint:SetActive(true)
        end
        
    end
end




  

return PveChaptItem

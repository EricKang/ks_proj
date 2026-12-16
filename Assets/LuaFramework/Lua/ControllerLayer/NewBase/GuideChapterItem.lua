local GuideChapterItem = {}

GuideChapterItem.__index = GuideChapterItem

local ChapterConfig = import("Config.ChapterConfig")
local StageConfig = import("Config.StageConfig")
local StoryConfig = import("Config.StoryConfig")

function GuideChapterItem:New(tr, onClick)
    local self = {}
    setmetatable(self, GuideChapterItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.clearGo = tr:Find("Clear").gameObject
    self.newGo = tr:Find("New").gameObject
    self.nullGo = tr:Find("Null").gameObject

    self.img1 = self.transform:Find("Clear/img"):GetComponent("Image")
    self.img2 = self.transform:Find("New/img"):GetComponent("Image")

    self.tex_id = self.transform:Find("Clear/id"):GetComponent("Text")
    self.tex_title = self.transform:Find("Clear/title"):GetComponent("Text")

    self.tex_id2 = self.transform:Find("New/id"):GetComponent("Text")
    self.tex_title2 = self.transform:Find("New/title"):GetComponent("Text")

    self.img_per = self.transform:Find("New/process"):GetComponent("Image")
    self.tex_per = self.transform:Find("New/per"):GetComponent("Text")

    self.clearGo:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onClick(self.chapterId)
        end
    )
    self.newGo:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onClick(self.chapterId)
        end
    )
    self.nullGo:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            PopBox:ShowPopID(20018)
        end
    )

    return self
end

function GuideChapterItem:refreshMe(_ChapterJO)
    self.chapterId = _ChapterJO.id

    local ids = "chapt" .. self.chapterId
    self.img1.sprite = DD.Atlas[ids]
    self.img2.sprite = DD.Atlas[ids]

    if _ChapterJO.type == 1 or _ChapterJO.type == 8 then
        if _ChapterJO.id == 0 then
            self.Type = 1
            self.setper = 100
        else
            local stageIds = ChapterConfig.instance():getCfgWithId(self.chapterId).StageIds
            local storyStages = {}
            for k, v in pairs(stageIds) do
                if not GBIns:IsStageDone(v) then
                    local sJo = StageConfig.instance():getCfgWithId(v)
                    local t_info = "pve_begin_" .. sJo.id
                    local t_info2 = "pve_after_" .. sJo.id

                    local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
                    local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)
                    if story1 or story2 then
                        table.insert(storyStages, v)
                    end
                end
            end

            if not GBIns:IsStageDone(storyStages[1]) then
                if GBIns:IsStageDone(storyStages[#storyStages]) then
                    self.newsStageId = 0

                    local openCount = 0

                    for i, v in pairs(storyStages) do
                        local sJO = StageConfig.instance():getCfgWithId(v)

                        if not GBIns:IsStageDone(v) then
                            openCount = openCount + 1
                        end
                    end

                    local newsStageId = storyStages[openCount + 1]

                    local per = openCount / #storyStages
                    self.img_per.fillAmount = per
                    self.tex_per.text = math.floor(per * 100) .. "%"

                    local stageJo = StageConfig.instance():getCfgWithId(newsStageId)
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

    self.nullGo:SetActive(false)
    self.clearGo:SetActive(false)
    self.newGo:SetActive(false)
    if self.Type == 0 then --未开启
        self.nullGo:SetActive(true)
    elseif self.Type == 1 then --已完成
        self.clearGo:SetActive(true)
    elseif self.Type == 2 then --已解锁但是没有打通
        self.newGo:SetActive(true)
    end
end

return GuideChapterItem

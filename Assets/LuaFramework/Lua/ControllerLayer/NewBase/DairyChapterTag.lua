local DairyChapterTag = {}

DairyChapterTag.__index = DairyChapterTag

local ChapterConfig = import("Config.ChapterConfig")
local StageConfig = import("Config.StageConfig")
local StoryConfig = import("Config.StoryConfig")

function DairyChapterTag:New(tr, onClick)
    local self = {}
    setmetatable(self, DairyChapterTag)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.select = self.transform:Find("select").gameObject
    self.unselect = self.transform:Find("unselect").gameObject

    self.img1 = self.unselect.transform:Find("img"):GetComponent("Image")
    self.img2 = self.select.transform:Find("img"):GetComponent("Image")

    self.t1 = self.unselect.transform:Find("t"):GetComponent("Text")
    self.t2 = self.select.transform:Find("t"):GetComponent("Text")

    self.btn = self.transform:GetComponent("JButton")
    self.btn:SetOnClickLuaCallback(
        function()
            onClick(self.chapterId)
        end
    )
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.rect_unselect_t = self.unselect.transform:Find("t"):GetComponent("RectTransform")
            self.rect_select_t = self.select.transform:Find("t"):GetComponent("RectTransform")
            self.rect_unselect_t.sizeDelta = Vector2(89,70)
            self.rect_select_t.sizeDelta = Vector2(89,70)
            self.tr_unselect_t = self.unselect.transform:Find("t")
            self.tr_select_t = self.select.transform:Find("t")
            self.tr_unselect_t.transform.localEulerAngles = Vector3(0,0,-90,0)
            self.tr_select_t.transform.localEulerAngles = Vector3(0,0,-90,0)
        end
    end
    return self
end

function DairyChapterTag:refreshMe(_ChapterJO)
    self.chapterId = _ChapterJO.id

    local ids = "chapt" .. self.chapterId

    self.t1.text = string.format(GetUITransTex(10509), self.chapterId)
    self.t2.text = string.format(GetUITransTex(10509), self.chapterId)

    local state = 0 --0: 未解锁  1：已完成  2：解锁但未完成
    if _ChapterJO.type == 1 then
        if _ChapterJO.id == 0 then
            state = 1
        else
            local stageIds = ChapterConfig.instance():getCfgWithId(self.chapterId).StageIds
            local storyStages = {}
            for k, v in pairs(stageIds) do
                local sJo = StageConfig.instance():getCfgWithId(v)
                local t_info = "pve_begin_" .. sJo.id
                local t_info2 = "pve_after_" .. sJo.id

                local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
                local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)
                if story1 or story2 then
                    table.insert(storyStages, v)
                end
            end

            if not GBIns:IsStageDone(storyStages[1]) then
                if GBIns:IsStageDone(storyStages[#storyStages]) then
                    state = 2
                else
                    state = 1
                end
            else
                state = 0
            end
        end
    end

    local img_name = "cicon" .. self.chapterId
    if state == 0 then
        self.btn.enabled = false
        img_name = img_name .. "_1"
    else
        self.btn.enabled = true
    end
    loadSprite(self.img1, "eventbanner_" .. img_name, img_name, "EventBanner", function(image, sprite)

        self.img1.gameObject:SetActive(true)
        self.img2.gameObject:SetActive(true)
    end, function(image, message)

        self.img1.gameObject:SetActive(false)
        self.img2.gameObject:SetActive(false)
    end)
    loadSprite(self.img2, "eventbanner_" .. img_name, img_name, "EventBanner", function(image, sprite)

        self.img1.gameObject:SetActive(true)
        self.img2.gameObject:SetActive(true)
    end, function(image, message)

        self.img1.gameObject:SetActive(false)
        self.img2.gameObject:SetActive(false)
    end)
end

function DairyChapterTag:makeSelect(b)
    self.select:SetActive(b)
    self.unselect:SetActive(not b)
end

return DairyChapterTag

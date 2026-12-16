local StoryListItem = {}

StoryListItem.__index = StoryListItem

local StageConfig = import("Config.StageConfig")
local StoryConfig = import("Config.StoryConfig")

function StoryListItem:New(tr, onPlayClick)
    local self = {}
    setmetatable(self, StoryListItem)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.indexTxt = self.transform:Find("index"):GetComponent("Text")
    self.nameTxt = self.transform:Find("name"):GetComponent("Text")
    self.infoTxt = self.transform:Find("info"):GetComponent("Text")

    self.btnPrePlay = self.transform:Find("btnPre").gameObject
    self.btnPreDisable = self.transform:Find("btnPreDisable").gameObject
    self.btnAfterPlay = self.transform:Find("btnAfter").gameObject
    self.btnAfterDisable = self.transform:Find("btnAfterDisable").gameObject
    self.btnPlay = self.transform:Find("btnPlay").gameObject

    self.btnPrePlay:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onPlayClick(self.stageId, 1, self.storyType)
        end
    )

    self.btnAfterPlay:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onPlayClick(self.stageId, 2, self.storyType)
        end
    )

    --播放支线剧情
    self.btnPlay:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            onPlayClick(self.cfg, 0, self.storyType)
        end
    )
    return self
end
--storyType 1:主线 2:好感度  3:支线  5:活动
function StoryListItem:refreshMe(index, data)
    self.indexTxt.text = index
    self.storyType = data.storyType

    self.btnPrePlay:SetActive(false)
    self.btnPreDisable:SetActive(false)
    self.btnAfterPlay:SetActive(false)
    self.btnAfterDisable:SetActive(false)
    self.btnPlay:SetActive(false)

    if self.storyType == 1 or self.storyType == 2 or self.storyType == 5 then
        if data.manualCfg == nil then
            self:refreshNormalStageItem(data)
        else
            self:refreshSpecialStageItem(data)
        end
    elseif self.storyType == 3 then
        self:refreshSubStageItem(data)
    end
end

function StoryListItem:refreshSubStageItem(data)
    self.cfg = data.cfg
    self.infoTxt.text = self.cfg.desc
    self.nameTxt.text = self.cfg.name

    self.btnPlay:SetActive(true)
end

function StoryListItem:refreshSpecialStageItem(data)
    self.cfg = data.manualCfg
    self.cfg.isManual = true 
    self.infoTxt.text = self.cfg.desc
    self.nameTxt.text = self.cfg.name

    self.btnPlay:SetActive(true)
end

function StoryListItem:refreshNormalStageItem(data)
    self.stageId = data.stageId
    if self.storyType == 1 then
        self.indexTxt.text = FloorNum(self.stageId/100) .. " - " .. self.stageId % 100
    end
    local sJo = StageConfig.instance():getCfgWithId(self.stageId)

    local t_info = "pve_begin_" .. sJo.id
    local t_info2 = "pve_after_" .. sJo.id

    local story1 = StoryConfig.instance():getCfgWithTrigger(t_info)
    local story2 = StoryConfig.instance():getCfgWithTrigger(t_info2)

    self.btnPrePlay:SetActive(story1 ~= nil)
    self.btnPreDisable:SetActive(story1 == nil)
    self.btnAfterPlay:SetActive(story2 ~= nil)
    self.btnAfterDisable:SetActive(story2 == nil)

    self.infoTxt.text = sJo.desc
    self.nameTxt.text = sJo.name
end

return StoryListItem

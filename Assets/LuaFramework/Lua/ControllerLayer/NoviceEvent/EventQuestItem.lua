local EventQuestItem = {}

EventQuestItem.__index = EventQuestItem

local User = require "Entity.User"

local ItemDic = require "Config.ItemDic"
local StageDic = require "Config.StageConfig"
local ChapterDic = require "Config.ChapterConfig"
local QuestJoDic = require "Config.QuestConfig"
local ActiveConfig = import("Config.ActiveConfig")
local SimpleItem = import("..Bag.SimpleItem")

--初始化任务
function EventQuestItem:InitQuest()
    self.slider = self.transform:Find("content/cover"):GetComponent("Image")
    self.anim = self.gameObject:GetComponent("Animator")

    self.title = self.transform:Find("content/title"):GetComponent("Text")
    self.info = self.transform:Find("content/info"):GetComponent("Text")
    self.per = self.transform:Find("content/per"):GetComponent("Text")

    self.btn_get = self.transform:Find("content/getBtn")
    self.btn_get:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnGetClick()
        end
    )

    self.content = self.transform:Find("content")

    self.go_notGet = self.transform:Find("content/notGet").gameObject
    self.tex_notGet = self.transform:Find("content/notGet/notGet"):GetComponent("Text")

    self.go_get = self.transform:Find("content/get").gameObject

    self.btn_go = self.transform:Find("content/goBtn")
    self.btn_go:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnGoClick(self)
        end
    )

    self.items = {}
    for i = 1, 2 do
        table.insert(self.items, self.transform:Find("content/item" .. i))
    end

    self.IsGet = false

    self.StageDic = StageDic.instance()
    self.ChapterDic = ChapterDic.instance()
    self.QuestJoDic = QuestJoDic.instance()
end

--设置任务
function EventQuestItem:SetItem_Quest(Transform, _Quest, onJumpClick, onClick)
    local self = {}
    setmetatable(self, EventQuestItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick
    self.onJumpClick = onJumpClick

    self:InitQuest()

    self.Quest = _Quest

    local questCfgs = ActiveConfig:getXinbingQuestCfg()
     --活动任务配置
    self.QJO = questCfgs[_Quest.qid]
    if self.QJO == nil then
        local questCfgs = ActiveConfig:getXinbingQuestCfg(102)
         --活动任务配置
        self.QJO = questCfgs[_Quest.qid]
    end
    self.QuestID = _Quest.qid

    self.setper = 0

    for i, v in ipairs(self.items) do
        v.gameObject:SetActive(false)
    end

    --奖励暂时未实装
    if self.QJO.Rewards ~= nil then
        for i, v in ipairs(self.QJO.Rewards) do
            self.items[i].gameObject:SetActive(true)
            SimpleItem:SetItem(self.items[i], v.count, v.id, 1)
        end
    end

    self.title.text = self.QJO.name
    self.info.text = self.QJO.qdesc

    v = self.QJO.goal_val

    if v == 0 then
        v = 1
    end

    local process = self.Quest.num

    self.go_get:SetActive(false)
    self.go_notGet:SetActive(false)
    self.btn_get.gameObject:SetActive(false)
    self.btn_go.gameObject:SetActive(false)

    --已经领取
    if self.Quest.state == 2 then
        self.go_get:SetActive(true)
        self.IsGet = true
        process = v
    else
        if self.Quest.num >= v then --达成
            --未领取
            if self.Quest.state == 1 then
                self.btn_get.gameObject:SetActive(true)
                self.IsGet = false
            end
        else --未达成
            --跳转暂时未实装
            local SkipInfo = nil
            if self.QJO.skip_to ~= "" then
                SkipInfo = {}
                if string.find(self.QJO.skip_to, "|") == nil then
                    table.insert(SkipInfo, tonumber(self.QJO.skip_to))
                else
                    local src_arr = string.split(self.QJO.skip_to, "|")
                    for k2, v2 in pairs(src_arr) do
                        table.insert(SkipInfo, tonumber(v2))
                    end
                end
            end
            self.QJO.SkipTo = SkipInfo
            if SkipInfo ~= nil then
                if SkipInfo[1] == -1 then
                    self.go_notGet:SetActive(true)
                else
                    self.btn_go.gameObject:SetActive(true)
                    --检查跳转开启状态
                    self:CheckCanNotJump(SkipInfo)
                end
            else
                self.go_notGet:SetActive(true)
            end
            self.Canget = false
            self.IsGet = false
        end
    end
    local perf = process / v

    self.sliderfillAmount = perf
    self.slider.fillAmount = perf

    self.per.text = process .. "/" .. v

    return self
end

--点击领取
function EventQuestItem:OnGetClick()
    --self.anim:SetInteger("state",1);
    self.onClick(self)
end

--点击跳转
function EventQuestItem:OnGoClick(self)
    self.onJumpClick(self)
end

function EventQuestItem:CheckCanNotJump(SkipInfo)
    self.tex_notGet:GetComponent("Text").text = GetUITransTex(10030)
    --具体的主线关卡
    if SkipInfo[1] == 1 then
        --每日行动
        if SkipInfo[2] == 0 then
            return
        end
        local tmp = self.StageDic:getCfgWithId(SkipInfo[2])
        local stageId = SkipInfo[2] --tmp.StageIds
        local locked = false
        if not GBIns:isStageUnlock(stageId) then
            locked = true
        end
        if locked then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10031)
        end
    elseif SkipInfo[1] == 2 then
        --营救行动
        local isOpen = true

        if SkipInfo[2] == 0 then
            if SYSLOCK.dailyAct > GBIns:getLv() then
                isOpen = false
            end
        else
            if GBIns:isStageUnlock(SkipInfo[2]) then
                isOpen = false
            end

            if SYSLOCK.dailyAct > GBIns:getLv() then
                isOpen = false
            end
        end

        --未开启
        if not (isOpen) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10028)
        end
    elseif SkipInfo[1] == 3 then
        --虚拟演习
        local rescueUnlock = ActiveConfig:getTowerUnlockLevel()
        if (GBIns:getLv() < rescueUnlock) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 4 then
        --好友
        -- if (SYSLOCK.NRTA > GBIns:getLv()) then
        if not GBIns:doesPuppetOpen() then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 8 then
        -- 图鉴
        if (SYSLOCK.friend > GBIns:getLv()) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 10 then
        --主线章节选择(普通)
        if GBIns:getBuildingByBid(103)==nil then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 13 then
        --主线章节选择(困难)
        if SkipInfo[2] == 0 then
            return
        end
        local locked = false
        if not GBIns:isStageUnlock(SkipInfo[2]) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10031)
            return
        end
    elseif SkipInfo[1] == 15 then
        if SkipInfo[2] == 0 then
            return
        end
        local stageIds = self.ChapterDic:getCfgWithId(SkipInfo[2]).StageIds
        local locked = false
        if not GBIns:isStageUnlock(stageIds[15]) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10031)
            return
        end
    elseif SkipInfo[1] == 16 then
        local info2 = SkipInfo[2]
        local locked = false
        if (SYSLOCK.base > GBIns:getLv()) then
            locked = true
        else
            if info2 == 1 and   GBIns:getBuildingByBid(103)==nil  then--宿舍
                locked = true
            elseif info2 == 2 and GBIns:getBuildingByBid(104)==nil  then--浴室
                locked = true
            elseif info2 == 3 and GBIns:getBuildingByBid(106)==nil then--委托中心
                locked = true
            elseif info2 == 4 and GBIns:getBuildingByBid(102)==nil then--资料库
                locked = true
            elseif info2 == 5 and GBIns:getBuildingByBid(101)==nil then--指挥中心
                locked = true
            elseif info2 == 6 and GBIns:getBuildingByBid(107)==nil then--便利店
                locked = true
            end
        end
        if locked then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10031)
            return
        end
    elseif SkipInfo[1] == 17 then
        if SYSLOCK.fetter > GBIns:getLv() then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.tex_notGet.text = GetUITransTex(10031)
            return
        end
    end
end

return EventQuestItem

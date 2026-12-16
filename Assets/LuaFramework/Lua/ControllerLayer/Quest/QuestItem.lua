local QuestItem = {}

QuestItem.__index = QuestItem

local User = require "Entity.User"

local ItemDic = require "Config.ItemDic"
local StageDic = require "Config.StageConfig"
local ChapterDic = require "Config.ChapterConfig"
local QuestJoDic = require "Config.QuestConfig"
local ActiveConfig = import("Config.ActiveConfig")

local SimpleItem = import("..Bag.SimpleItem")

--初始化任务
function QuestItem:InitQuest()
    if self.questInited == true then
        return
    end

    self.questInited = true

    self.slider = Util.FindChild(self.transform, "cover"):GetComponent("Image")
    self.anim = self.gameObject:GetComponent("Animator")

    self.Title = Util.FindChild(self.transform, "title"):GetComponent("Text")
    self.info = Util.FindChild(self.transform, "info"):GetComponent("Text")
    self.per = Util.FindChild(self.transform, "per"):GetComponent("Text")

    self.btn_get = Util.FindChild(self.transform, "getBtn")
    self.btn_get:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnGetClick()
        end
    )
    self.btn_go = Util.FindChild(self.transform, "goBtn")
    self.btn_go:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnGoClick(self)
        end
    )

    self.content = Util.FindChild(self.transform, "content")

    self.go_notGet = Util.FindChild(self.transform, "notGet").gameObject

    self.go_get = Util.FindChild(self.transform, "get").gameObject

    self.go_icon1 = Util.FindChild(self.transform, "icon").gameObject
    self.go_icon2 = Util.FindChild(self.transform, "icon2").gameObject

    self.img_type = Util.FindChild(self.transform, "bb"):GetComponent("Image")
    self.type = Util.FindChild(self.transform, "type"):GetComponent("Text")



    self.time = Util.FindChild(self.transform, "time"):GetComponent("Text")

    local tr_index = self.transform:Find("content/index")
    if tr_index ~= nil then
        self.Index = tr_index:GetComponent("Text")
    end

    self.items = {}
    for i = 1, 2 do
        table.insert(self.items, self.transform:Find("content/item" .. i))
    end

    self.StageDic = StageDic.instance()
    self.ChapterDic = ChapterDic.instance()
    self.QuestJoDic = QuestJoDic.instance()
end

--初始化成就
function QuestItem:InitAchi()
    self.icon = Util.FindChild(self.transform, "icon"):GetComponent("Image")
    self.slider = Util.FindChild(self.transform, "cover"):GetComponent("Image")
    self.anim = self.gameObject:GetComponent("Animator")

    self.Title = Util.FindChild(self.transform, "title"):GetComponent("Text")
    self.info = Util.FindChild(self.transform, "info"):GetComponent("Text")
    self.per = Util.FindChild(self.transform, "per"):GetComponent("Text")

    self.btn_get = Util.FindChild(self.transform, "getBtn")
    self.btn_get:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnGetClick()
        end
    )
    self.btn_go = Util.FindChild(self.transform, "goBtn")
    self.btn_go:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnGoClick(self)
        end
    )

    self.content = Util.FindChild(self.transform, "content")

    self.go_notGet = Util.FindChild(self.transform, "notGet").gameObject

    self.go_get = Util.FindChild(self.transform, "get").gameObject

    self.items = {}
    for i = 1, 2 do
        table.insert(self.items, self.transform:Find("content/item" .. i))
    end

    if isENChannel() then
        if getCurrentLan() == "English" then
            if self.tr_type~=nil then
                if self.type~=nil then
                    self.type.fontSize = 19
                end
            end
        end
     end

    self.StageDic = StageDic.instance()
    self.ChapterDic = ChapterDic.instance()
    self.QuestJoDic = QuestJoDic.instance()
end

--设置任务
function QuestItem:SetItem_Quest(Transform, _Quest, onJumpClick, onClick)
    local self = {}
    setmetatable(self, QuestItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick
    self.onJumpClick = onJumpClick

    self:InitQuest()

    self:refreshMeQuest(_Quest)

    return self
end

function QuestItem:refreshMeQuest(_Quest)
    self.Quest = _Quest
    self.QJO = self.QuestJoDic:getCfgWithId(_Quest.qid)
    self.QuestID = _Quest.qid

    -- self.anim:SetInteger("state",2);

    self.setper = 0

    for i, v in ipairs(self.items) do
        v.gameObject:SetActive(false)
    end

    for i, v in ipairs(self.QJO.Rewards) do
        self.items[i].gameObject:SetActive(true)
        SimpleItem:SetItem(self.items[i], v.count, v.id, 1)
    end

    self.Title.text = self.QJO.name
    self.info.text = self.QJO.desc

    self.go_icon1:SetActive(true)
    self.go_icon2:SetActive(false)
    if self.QJO.type == 1 then
        self.type.text = GetUITransTex(10202)
        self.img_type.sprite = DD.Atlas["taskt1"]
        self.go_icon1:SetActive(false)
        self.go_icon2:SetActive(true)
    elseif self.QJO.type == 3 then
        self.type.text = GetUITransTex(10197)
        self.img_type.sprite = DD.Atlas["taskt2"]
    elseif self.QJO.type == 4 then
        self.type.text = GetUITransTex(10482)
        self.img_type.sprite = DD.Atlas["taskt2"]
    elseif self.QJO.type == 5 then
        self.type.text = GetUITransTex(10483)
        self.img_type.sprite = DD.Atlas["taskt1"]
    elseif self.QJO.type == 6 then
        self.type.text = GetUITransTex(10199)
        self.img_type.sprite = DD.Atlas["taskt1"]
        self.go_icon1:SetActive(false)
        self.go_icon2:SetActive(true)
    end

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_type = Util.FindChild(self.transform, "type")
            if self.QJO.type ==4 then
                self.tr_type.transform.localPosition = Vector3(-461,self.tr_type.transform.localPosition.y,0)
            else
                self.tr_type.transform.localPosition = Vector3(-470,self.tr_type.transform.localPosition.y,0)
            end

        end
     end

    v = self.QJO.goal_val

    if v == 0 then
        v = 1
    end

    local perf = self.Quest.num / v

    local porcess = self.Quest.num

    self.time.gameObject:SetActive(false)

    self.go_get:SetActive(false)
    self.go_notGet:SetActive(false)
    self.btn_get.gameObject:SetActive(false)
    self.btn_go.gameObject:SetActive(false)

    if self.Quest.num >= v then --达成
        if self.Quest.state == 1 then
            --未领取 
            self.btn_get.gameObject:SetActive(true)
        elseif self.Quest.state == 2 then
            --已经领取
            porcess = v
            perf = 1
            self.go_get:SetActive(true)
        end
    else --未达成
        local SkipInfo = self.QJO.SkipTo
        if SkipInfo[1] == -1 then
            self.go_notGet:SetActive(true)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10030)
        else
            self.btn_go.gameObject:SetActive(true)
            --检查跳转开启状态
            self:CheckCanNotJump(SkipInfo)
        end
    end

    self.per.text = porcess .. "/" .. v

    self.sliderfillAmount = perf
    self.slider.fillAmount = perf
end

function QuestItem:setFunc(onJumpClick, onClick)
    self.onClick = onClick
    self.onJumpClick = onJumpClick
end

--设置成就
function QuestItem:SetItem_Achi(Transform, _Quest, onJumpClick, onClick)
    local self = {}
    setmetatable(self, QuestItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick
    self.onJumpClick = onJumpClick

    self:InitAchi()
    self:refreshMeAchi(_Quest)

    return self
end

function QuestItem:refreshMeAchi(_Quest)
    self.Quest = _Quest
    self.QJO = self.QuestJoDic:getCfgWithId(_Quest.qid)
    self.QuestID = _Quest.qid

    self.setper = 0

    for i, v in ipairs(self.items) do
        v.gameObject:SetActive(false)
    end

    for i, v in ipairs(self.QJO.Rewards) do
        self.items[i].gameObject:SetActive(true)
        SimpleItem:SetItem(self.items[i], v.count, v.id, 1)
    end

    self.Title.text = self.QJO.name
    self.info.text = self.QJO.desc

    v = self.QJO.goal_val

    if v == 0 then
        v = 1
    end

    local process = self.Quest.num

    local perf = process / v

    self.go_get:SetActive(false)
    self.go_notGet:SetActive(false)
    self.btn_get.gameObject:SetActive(false)
    self.btn_go.gameObject:SetActive(false)

    if self.Quest.num >= v then --达成
        --未领取
        if self.Quest.state == 1 then
            --已经领取
            self.btn_get.gameObject:SetActive(true)
        elseif self.Quest.state == 2 then
            process = v
            perf = 1
            self.go_get:SetActive(true)
        end
    else --未达成
        local SkipInfo = self.QJO.SkipTo
        if SkipInfo[1] == -1 then
            self.go_notGet:SetActive(true)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10030)
        else
            self.btn_go.gameObject:SetActive(true)
            --检查跳转开启状态
            self:CheckCanNotJump(SkipInfo)
        end
    end

    self.per.text = process .. "/" .. v
    self.sliderfillAmount = perf
    self.slider.fillAmount = perf
end

--
function QuestItem:SetIndex(idx)
    if idx < 10 then
        self.Index.text = "0" .. idx
    else
        self.Index.text = idx
    end
end

--点击领取
function QuestItem:OnGetClick()
    self.onClick(self)
end

function QuestItem:SetAnim(nextFun)
    nextFun()
    do
        return
    end
    --[[


    if self.tw ~= nil then
        self.tw:Kill()
    end
    self.anim:SetInteger("state", 1)
    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            function()
                --self.anim.enabled = true
            end)
    ):Play()
    
    self.tw = self.transform:DOScaleZ(0, 0):SetDelay(1.3):OnComplete(
        funcToTweenAction(
            function()
                nextFun()
                self.transform:DOScaleZ(0, 0):SetDelay(0.6):OnComplete(
                    funcToTweenAction(
                        function()
                            if self.gameObject.activeSelf then
                                self.anim:SetInteger("state", 2)
                                self.anim.enabled = false
                                self.anim:Update(0)
                                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                    funcToTweenAction(
                                        function()
                                            self.anim.enabled = true
                                        end
                                    )
                                ):Play() 
                            end
                        end
                    )
                );
            end
        )
    );
     ]]
end

function QuestItem:doEnterAnim()
    self.anim:SetInteger("state", 3)
    -- self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            function()
                -- self.anim.enabled = true
            end
        )
    ):Play()
    self.transform:DOScaleZ(0, 0):SetDelay(1.3):OnComplete(
        funcToTweenAction(
            function()
                nextFun()
                self.transform:DOScaleZ(0, 0):SetDelay(0.6):OnComplete(
                    funcToTweenAction(
                        function()
                            self.anim:SetInteger("state", 2)
                            self.anim.enabled = false
                            self.anim:Update(0)
                            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                funcToTweenAction(
                                    function()
                                        self.anim.enabled = true
                                    end
                                )
                            ):Play()
                        end
                    )
                )
            end
        )
    )
end

--点击跳转
function QuestItem:OnGoClick(self)
    self.onJumpClick(self)
end

function QuestItem:CheckCanNotJump(SkipInfo)
    self.go_notGet:GetComponent("Text").text = GetUITransTex(10030)
    local ItemGet = import("ControllerLayer/TwoStageBox/ItemGet/ItemGet")
    local canJump = ItemGet.checkCanJump({source_type = SkipInfo[1], source_par = SkipInfo[2]})
    if not canJump then
        self.go_notGet:SetActive(true)
        self.btn_go.gameObject:SetActive(false)
        self.go_notGet:GetComponent("Text").text = GetUITransTex(10031)
    end

    do
        return
    end

    if SkipInfo[1] == 1 then
        --具体的主线关卡

        if SkipInfo[2] == 0 then
            return
        end
        local tmp = self.StageDic:getCfgWithId(SkipInfo[2])
        local stageId = SkipInfo[2] --tmp.StageIds
        local locked = false
        if not GBIns:isStageUnlock(stageId) then
            locked = true
        end

        local isOpen = true
        --每日任务关卡
        if SkipInfo[2] < 100 then
            if SYSLOCK.dailyAct > GBIns:getLv() then
                isOpen = false
            else
                local stageCfg = StageDic.instance():getCfgWithId(SkipInfo[2])
                if stageCfg then
                    local chapterJo = ChapterDic.instance:getCfgWithId(stageCfg.chapter)
                    if chapterJo then
                        local serverStamp = GBIns:getServerDateStamp()
                        local weekNow = tonumber(os.date("%w", serverStamp))

                        local stages = chapterJo.StageIds
                        if table.indexOf(stages, SkipInfo[2]) then
                            if #chapterJo.OpenDays > 0 then
                                if table.indexOf(chapterJo.OpenDays, weekNow) == nil then
                                    isOpen = false
                                end
                            end
                        end
                    end
                end
            end
        end

        if locked then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10031)
        end
    elseif SkipInfo[1] == 2 then
        --每日行动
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

            local chapterJo = ChapterDic.instance():getCfgWithId(SkipInfo[2])
            local isOpen = false
            if chapterJo then
                local weekNow = tonumber(os.date("%w", serverStamp))
                if table.indexOf(chapterJo.OpenDays, weekNow) ~= nil then
                    isOpen = true
                end
            end
        end
        --未开启
        if not (isOpen) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10028)
        end
    elseif SkipInfo[1] == 3 then
        --营救行动
        local rescueUnlock = ActiveConfig:getTowerUnlockLevel()
        if (GBIns:getLv() < rescueUnlock) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 4 then
        --虚拟演习
        -- if (SYSLOCK.NRTA > GBIns:getLv()) then
        if not GBIns:doesPuppetOpen() then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 8 then
        --好友
        if (SYSLOCK.friend > GBIns:getLv()) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 10 then
        --图鉴
        if GBIns:getBuildingByBid(103)==nil then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10028)
            return
        end
    elseif SkipInfo[1] == 13 then
        --主线章节选择(普通)
        if SkipInfo[2] == 0 then
            return
        end
        local locked = false
        if not GBIns:isStageUnlock(SkipInfo[2]) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10031)
            return
        end
    elseif SkipInfo[1] == 15 then
        --主线章节选择(困难)
        if SkipInfo[2] == 0 then
            return
        end
        local stageIds = self.ChapterDic:getCfgWithId(SkipInfo[2]).StageIds
        local locked = false
        if not GBIns:isStageUnlock(stageIds[15]) then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10031)
            return
        end
    elseif SkipInfo[1] == 16 then
        local info2 = SkipInfo[2]
        local locked = false
        if (SYSLOCK.base > GBIns:getLv()) then
            locked = true
        else
            if info2 == 1 and  GBIns:getBuildingByBid(103)==nil  then--宿舍
                locked = true
            elseif info2 == 2  and GBIns:getBuildingByBid(104)==nil  then--浴室
                locked = true
            elseif info2 == 3  and GBIns:getBuildingByBid(106)==nil then--委托中心
                locked = true
            elseif info2 == 4  and GBIns:getBuildingByBid(102)==nil then--资料库
                locked = true
            elseif info2 == 5  and GBIns:getBuildingByBid(101)==nil then--指挥中心
                locked = true
            elseif info2 == 6  and GBIns:getBuildingByBid(107)==nil then--便利店
                locked = true
            end
        end
        if locked then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10031)
            return
        end
    elseif SkipInfo[1] == 17 then
        if SYSLOCK.fetter > GBIns:getLv() then
            self.go_notGet:SetActive(true)
            self.btn_go.gameObject:SetActive(false)
            self.go_notGet:GetComponent("Text").text = GetUITransTex(10031)
            return
        end
    end
end

function QuestItem:onDestroy()
    if self.tw ~= nil then
        self.tw:Kill()
        self.tw = nil
    end
end

return QuestItem

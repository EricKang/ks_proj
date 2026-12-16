local BattleEmoj = {}

BattleEmoj.__index = BattleEmoj
local EventDispatcher = require("Common.EventDispatcher")
local EmojItem = import(".EmojItem")
local PortraitConfig = import "Config.PortraitConfig"

function BattleEmoj:New(transform, onSendEmoj, battleScene)
    local self = {}
    setmetatable(self, BattleEmoj)

    self.transform = transform
    self.gameObject = transform.gameObject
    self.bs = battleScene

    self.emojItems = {}
    for i = 1, 6 do
        local tr = transform:Find("EmojSelected/grid/emoj" .. i)
        table.insert(self.emojItems, EmojItem:New(tr, handler(self, self.sendEmoj)))
    end

    self.btnEmoj = transform:Find("EmojBtn"):GetComponent("JButton")
    self.btnEmoj:SetOnClickLuaCallback(
        function()
            self:OnBtnEmojClick()
        end
    )

    self.go_leftEmoj = transform:Find("LEmoj").gameObject
    self.img_leftEmoj = transform:Find("LEmoj/img"):GetComponent("Image")
    self.LEmojAlpha = transform:Find("LEmoj"):GetComponent("CanvasGroup")
    self.go_leftEmoj:SetActive(false)

    self.go_rightEmoj = transform:Find("REmoj").gameObject
    self.img_rightEmoj = transform:Find("REmoj/img"):GetComponent("Image")
    self.REmojAlpha = transform:Find("REmoj"):GetComponent("CanvasGroup")
    self.go_rightEmoj:SetActive(false)

    self.go_emoj = transform:Find("EmojSelected").gameObject
    self.go_emoj:SetActive(false)

    self.myHeadIcon = transform:Find("EmojBtn/Head/handicon"):GetComponent("Image")
    self.myHeadFrame = transform:Find("EmojBtn/Head/blank"):GetComponent("Image")

    self.enemyHeadIcon = transform:Find("enemyHead/Head/handicon"):GetComponent("Image")
    self.enemyHeadFrame = transform:Find("enemyHead/Head/blank"):GetComponent("Image")

    self.btnEmojClose = transform:Find("EmojSelected/cover"):GetComponent("JButton")
    self.btnEmojClose:SetOnClickLuaCallback(
        function()
            self:OnCloseEmojClick()
        end
    )

    local leftBtn = transform:Find("EmojSelected/left"):GetComponent("JButton")
    leftBtn:SetOnClickLuaCallback(
        function()
            self:changePage(-1)
        end
    )
    local rightBtn = transform:Find("EmojSelected/right"):GetComponent("JButton")
    rightBtn:SetOnClickLuaCallback(
        function()
            self:changePage(1)
        end
    )

    self.gameObject:SetActive(true)

    local ld = self.transform:GetComponent("LuaDelegateBehavior")
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self.listeners = {}
    table.insert(self.listeners, EventDispatcher.instance():addEvent("OnReceivePvpEmoj", handler(self, self.OnReceivePvpEmoj)))

    self:init()

    self.onSendEmoj = onSendEmoj

    self.gameObject:SetActive(false)

    return self
end

function BattleEmoj:destruct()
    table.clearDic(self.emojItems)
    self.bs = nil
    self.onSendEmoj = nil
end

function BattleEmoj:init()
    self.page = 0
    self:refreshEmojs()
    self:setEmojAlpha()
end

function BattleEmoj:changePage(num)
    self.page = self.page + num
    if self.page < 0 then
        self.page = 3
    end

    if self.page > 3 then
        self.page = self.page % 4
    end

    self:refreshEmojs()
end

function BattleEmoj:refreshEmojs()
    for i = 1, 6 do
        self.emojItems[i]:refreshMe(self.page * 6 + i)
    end
end

function BattleEmoj:sendEmoj(ei)
    local data = {}
    data.playerid = GBIns.id
    data.emojid = ei.idx

    --给对手发一份
    self.onSendEmoj(data)

    --本地发一份
    EventDispatcher.instance():dispatchEvent("OnReceivePvpEmoj", {pms = data})

    --关闭
    self:OnCloseEmojClick()
end

function BattleEmoj:OnReceivePvpEmoj(msg)
    local pms = msg.pms
    local isleft = (pms.playerid == GBIns.id)
    local emojid = pms.emojid
    if isleft then
        self.go_leftEmoj:SetActive(true)
        if self.tw_left ~= nil then
            self.tw_left:Kill()
        end
        self.tw_left =
            self.transform:DOScaleZ(1, 0):SetDelay(2):OnComplete(
            funcToTweenAction(
                function()
                    self.go_leftEmoj:SetActive(false)
                end
            )
        )
        self.img_leftEmoj.sprite = DD.SkillAtlas:get_Item("pvpEmoj" .. emojid)
    else
        self.go_rightEmoj:SetActive(true)
        if self.tw_right ~= nil then
            self.tw_right:Kill()
        end
        self.tw_right =
            self.transform:DOScaleZ(1, 0):SetDelay(2):OnComplete(
            funcToTweenAction(
                function()
                    self.go_rightEmoj:SetActive(false)
                end
            )
        )
        self.img_rightEmoj.sprite = DD.SkillAtlas:get_Item("pvpEmoj" .. emojid)
    end
end

function BattleEmoj:OnBtnEmojClick()
    self.go_emoj.gameObject:SetActive(true)
end

function BattleEmoj:OnCloseEmojClick()
    self.go_emoj.gameObject:SetActive(false)
end

function BattleEmoj:Show(b)
    self.gameObject:SetActive(b)

    if b then
        self:initHead()
    end
end

function BattleEmoj:setEmojAlpha()
    local alpha = UnityEngine.PlayerPrefs.GetInt("PVP_EMOJI_ALPHA",100) 
    local val = alpha/100
    self.LEmojAlpha.alpha = val
    self.REmojAlpha.alpha = val
end

function BattleEmoj:initHead()
    --获取当前头像框
    local myFHead = GBIns.fhead
    if myFHead == nil then
        myFHead = 22001
    end
    local questJo1 = PortraitConfig.instance():getCfgWithId(myFHead)
    if questJo1 then
        self.myHeadFrame.sprite = DD.HeroAtlas[questJo1.icon]
        self.myHeadFrame:SetNativeSize()
    end
    --获取当前头像
    local myHead = GBIns.head
    if myHead == nil then
        myHead = 10001
    end
    local questJo2 = PortraitConfig.instance():getCfgWithId(myHead)
    if questJo2 then
        self.myHeadIcon.sprite = DD.HeroAtlas[questJo2.icon]
    end

    local enemyFhead = (self.bs.ImP1 and {self.bs.battleLogic.p2_fhead} or {self.bs.battleLogic.p1_fhead})[1]
    if enemyFhead == nil then
        enemyFhead = 22001
    end
    local questJo3 = PortraitConfig.instance():getCfgWithId(enemyFhead)
    if questJo3 then
        self.enemyHeadFrame.sprite = DD.HeroAtlas[questJo3.icon]
        self.enemyHeadFrame:SetNativeSize()
    end

    local enemyHead = (self.bs.ImP1 and {self.bs.battleLogic.p2_head} or {self.bs.battleLogic.p1_head})[1]
    if enemyHead == nil then
        enemyHead = 10003
    end
    local questJo4 = PortraitConfig.instance():getCfgWithId(enemyHead)
    if questJo4 then
        self.enemyHeadIcon.sprite = DD.HeroAtlas[questJo4.icon]
    end
end

function BattleEmoj:onDestroy()
    for k, v in pairs(self.listeners) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end

return BattleEmoj

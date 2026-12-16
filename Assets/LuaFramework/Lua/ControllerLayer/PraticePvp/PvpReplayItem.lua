local PvpReplayItem = {}

PvpReplayItem.__index = PvpReplayItem

local PortraitConfig = require "Config.PortraitConfig"
local ItemDic = require "Config.ItemDic"

function PvpReplayItem:New(Transform, item)
    local self = {}
    setmetatable(self, PvpReplayItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject

    self.Item = item

    self.btn = self.transform:Find("ReplayBtn"):GetComponent("JButton")
    self.btn:SetOnClickLuaCallback(
        function(_jb)
            if self.replayFunc then
                self.replayFunc(self.Item)
            end
        end
    )

    self.btn1 = self.transform:Find("BattleBtn"):GetComponent("JButton")
    self.btn1:SetOnClickLuaCallback(
        function(_jb)
            if self.revengeFunc then
                self.revengeFunc(self.Item)
            end
        end
    )

    self.Result = self.transform:Find("Result"):GetComponent("Text")
    self.head = self.transform:Find("Head"):GetComponent("Image")
    self.addpoint = self.transform:Find("AddPoint"):GetComponent("Text")

    self.addiconNum = self.transform:Find("AddIconNum"):GetComponent("Text")
    self.addicon = self.transform:Find("AddIcon"):GetComponent("Image")

    self.name = self.transform:Find("Name"):GetComponent("Text")
    self.lv = self.transform:Find("Lv/lv"):GetComponent("Text")

    self.go_win = self.transform:Find("b2").gameObject
    self.go_fuchou = self.transform:Find("fuchou").gameObject

    self.HandblankIcon = self.transform:Find("Head/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Head/handicon"):GetComponent("Image")

    self:SetItem(item)

    return self
end

function PvpReplayItem:SetItem(item)
    local isWiner = false
    local isP1 = false
    local myId = GBIns.id

    --获取当前头像框
    self.HandBlankID = item.fhead
    if self.HandBlankID == nil then
        self.HandBlankID = 22001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    self.HandID = item.head
    if self.HandID == nil then
        self.HandID = 10001
    end
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    if GBIns.id == item.p1_id then
        isP1 = true
    end

    self.go_win:SetActive(false)
    self.go_fuchou:SetActive(false)

    self.btn1.gameObject:SetActive(false)
    if GBIns.id == item.winner then
        isWiner = true
        self.go_win:SetActive(true)
        if isP1 then
            self.Result.text = "-  " .. GetUITransTex(10581) .. "  -"

            self.name.text = item.p2_name
            self.lv.text = item.p2_lv
        else
            self.Result.text = "-  " .. GetUITransTex(10582) .. "  -"

            self.name.text = item.p1_name
            self.lv.text = item.p1_lv
        end

        self.addiconNum.text = "+" .. item.brand
        self.addpoint.text = "+" .. item.win_score
    else
        if isP1 then
            self.Result.text = "-  " .. GetUITransTex(10583) .. "  -"

            self.name.text = item.p2_name
            self.lv.text = item.p2_lv
        else
            self.Result.text = "-  " .. GetUITransTex(10584) .. "  -"

            self.name.text = item.p1_name
            self.lv.text = item.p1_lv

            
        end

        self.addpoint.text = item.lose_score
        self.addiconNum.text = "+" .. 0
        --0。可以复仇 1.已经复仇 3.被复仇
        if item.rev == 0 then
            self.btn1.gameObject:SetActive(true)
        end
    end

    
    if item.rev == 3 then
        self.go_fuchou:SetActive(true)
    end

    local itjo = ItemDic.instance():getItemCfgWithId(211)
    self.addicon.sprite = DD.SkillAtlas[itjo.icon]
end

return PvpReplayItem

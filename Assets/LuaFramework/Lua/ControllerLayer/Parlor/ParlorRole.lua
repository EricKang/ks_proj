local ParlorRole = {}

ParlorRole.__index = ParlorRole

local LuaResManager = require("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")
local GameConfig = require "Config.data.GameConfig"
local ItemDic = import("Config.ItemDic")

function ParlorRole:New(data, parentTransform, emoj, getitem, ownItem, uiCam, bgCam)
    local self = {}
    setmetatable(self, ParlorRole)

    local hid = data.hid
    if data.skin and data.skin > 0 then
        hid = data.hid .. "_" .. data.skin
    end

    LuaResManager:loadHeroRoomRes(
        hid,
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            self.parentTransform = parentTransform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3(0, -1.78, 0)
            _go.transform.localScale = Vector3(0.8, 0.8, 1)

            local x = math.random(-80, 80) / 10
            local y = math.random(-22, -11.2) / 10
            _go.transform.localPosition = Vector3(x, y, y * 0.001)

            local spine_go = Util.FindChild(_go.transform, "Spine")
            self.spin_anim = spine_go:GetComponent("SkeletonAnimation")
            self.spine_go = spine_go

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end
    )

    --ui摄像机
    self.UICam = uiCam
    self.BGCam = bgCam
    --可以点击的道具
    local _go2 = newObject(getitem)
    _go2:SetActive(true)
    self.getItemJo = _go2
    _go2.transform:SetParent(getitem.transform.parent)
    _go2.transform.localPosition = Vector3(0, -1.78, 0)
    _go2.transform.localScale = Vector3(1, 1, 1)
    _go2:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onItemGetClick()
        end
    )
    self.getItemImg = self.getItemJo.transform:Find("eicon"):GetComponent("Image")

    --表情气泡
    local _go3 = newObject(emoj)
    _go3:SetActive(false)
    self.go_emoj = _go3
    _go3.transform:SetParent(getitem.transform.parent)
    _go3.transform.localPosition = Vector3(0, -1.78, 0)
    _go3.transform.localScale = Vector3(1, 1, 1)
    self.emoj = self.go_emoj.transform:Find("eicon"):GetComponent("Image")

    local _go4 = newObject(ownItem)
    _go4:SetActive(false)
    self.ownItemGo = _go4
    _go4.transform:SetParent(ownItem.transform.parent)
    _go4.transform.localPosition = Vector3(0, -1.78, 0)
    _go4.transform.localScale = Vector3(1, 1, 1)

    self.itemIcon = self.ownItemGo.transform:Find("img"):GetComponent("Image")
    self.itemNum = self.ownItemGo.transform:Find("add"):GetComponent("Text")

    --是否还携带道具
    -- self.isHaveItem = data.click

    self:SyncPos()

    --math.randomseed(os.time());

    self.hid = data.hid or 0
    self:SetItem()

    self.state = "idle"
    self.tw_move = nil

    self:SetDir(math.random(0, 2))
    self:readyToMove()

    return self
end

function ParlorRole:RefeshCanClick(canClick)
    self.canClick = canClick
    self.getItemJo:SetActive(self.canClick)
end

function ParlorRole:refreshCount(itemId, count, isMax)
    if itemId ~= self.itemId or self.Count ~= count then
        self.itemId = itemId
        self.Count = count
        if count == nil or count <= 0 then
            self.ownItemGo:SetActive(false)
        else
            self.ownItemGo:SetActive(true)
            local itemCfg = ItemDic.instance():getItemCfgWithId(itemId)
            self.itemIcon.sprite = DD.SkillAtlas[itemCfg.icon]
            self.itemNum.text = count
            if isMax then
                self.itemNum.text = "MAX"
            end
        end
    end
end

function ParlorRole:SetUserId(userId, canClick, onFinishClick)
    self.UserId = userId

    self.onFinishClick = onFinishClick

    --好友的房间
    if GBIns.id ~= userId then
        --我方的房间
        self.IsMe = false
        self:RefeshCanClick(canClick)

        --达到上限后就不显示了
        local visitNum = 10
        if GBIns.base_visit_num >= visitNum then
            self.getItemJo:SetActive(false)
        end
    else
        self.canClick = false
        self.IsMe = true
        self.getItemJo:SetActive(false)
    end
end

function ParlorRole:SetItem()
    local hjo = UnitConfig.instance():getCfgWithId(self.hid)

    --金币1，训练营2，基因3，礼物4
    local action_type = hjo.action_type
    local icon = ""
    --[[if action_type==1 then
        icon="jinbi"
    elseif action_type==2 then
        icon="jingyanbao1"
    elseif action_type==3 then
        icon="gongganjiejing1"
    elseif action_type==4 then
        icon="gift4136"
    end
    --]]
    -- if action_type == 1 then
    --     icon = "jinbi"
    -- elseif action_type == 2 then
    --     icon = "jingyanyaoshui1"
    -- elseif action_type == 3 then
    --     icon = "jiaonang00"
    -- elseif action_type == 4 then
    --     icon = "jiyisuipian"
    -- end
    local itemCfg = ItemDic.instance():getItemCfgWithId(302)

    self.getItemImg.sprite = DD.SkillAtlas:get_Item(itemCfg.icon)
end

function ParlorRole:onItemGetClick()
    --超过最大点击次数
    -- if GBIns.click_time >= GameConfig.click_hero_rew then
    --     do
    --         return
    --     end
    -- end

    if not self.IsMe then
        if self.canClick then
            GBIns:getFriendClickReward(
                self.hid,
                10101,
                self.UserId,
                function()
                    --这个好友不能再点击了
                    self.onFinishClick()
                end,
                function()
                end
            )
        else
            PopBox:ShowPopID(20213)
        end
    else
        if self.onRoleClick ~= nil then
            self.onRoleClick()
        end
    end
end

function ParlorRole:pay()
end

function ParlorRole:SyncPos()
    local pos = self.transform.position + Vector3(0, 1.5, 0)
    local pos1 = self.BGCam:WorldToScreenPoint(pos)
    local pos2 = self.UICam:ScreenToWorldPoint(pos1)
    pos2.z = 0.5
    self.getItemJo.transform.position = pos2
    self.go_emoj.transform.position = pos2
    self.ownItemGo.transform.position = pos2
end

function ParlorRole:moveToPos(topos, onend)
    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.hid)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd / 100
    end

    self:SetDir(topos.x > self.transform.localPosition.x)

    self.spin_anim.state:SetAnimation(0, "walk", true)
    self.gameObject.transform:DOKill()
    self.tw_move =
        self.gameObject.transform:DOLocalMove(Vector3(topos.x, topos.y, topos.y * 0.001), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self, self.SyncPos)):OnComplete(
        funcToTweenAction(
            function()
                self:backToIdle()
                if onend ~= nil then
                    onend()
                end
                --SeManager.Instance:StopLoopSe("run");
            end
        )
    )
end

function ParlorRole:SetDir(dir)
    if dir == 1 or dir == true then
        self.spine_go.transform.localEulerAngles = Vector3(0, 0, 0)
    else
        self.spine_go.transform.localEulerAngles = Vector3(0, 180, 0)
    end
end

function ParlorRole:readyToMove()
    local waitTime = math.random(50, 130) / 10
    local x = math.random(-80, 80) / 10
    local y = math.random(-22, -11.2) / 10
    local topos = Vector3(x, y, 1)
    --logError(waitTime);

    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end
    self.coroutine =
        coroutine.start(
        function()
            -- body
            coroutine.wait(waitTime)
            self:moveToPos(topos, nil)
        end
    )
end

function ParlorRole:backToIdle()
    self.spin_anim.state:SetAnimation(0, "idle", true)
    self:readyToMove()
end

function ParlorRole:OnClick()
    if self.canClick then
        self:onItemGetClick()
    end

    if self.tw_move ~= nil then
        self.tw_move:Kill()
        self.tw_move = nil
    end

    local click_anim = "click"

    local te = self.spin_anim.state:SetAnimation(0, click_anim, false)

    LuaResManager:PlayVoice(self.hid .. "_yes")

    te:ClearComplete()

    te.Complete =
        te.Complete +
        Util.ToSpineEntryDelegate(
            function(_te)
                -- body
                self:backToIdle()
                te:ClearComplete()
            end
        )

    if not self.go_emoj.activeSelf then
        self:StopAnim()
        self.go_emoj:SetActive(true)
        math.randomseed(os.time())
        local eid = math.random(8)
        self.emoj.sprite = DD.SkillAtlas:get_Item("emoji_0" .. eid)

        --一段时间后关闭
        if self.co2 ~= nil then
            coroutine.stop(self.co2)
            self.co2 = nil
        end
        self.cor2 =
            coroutine.start(
            function()
                coroutine.wait(2)
                if self.go_emoj then
                    self.go_emoj:SetActive(false)
                end
            end
        )
    end
end

function ParlorRole:StopAnim()
    if self.cor2 ~= nil then
        coroutine.stop(self.cor2)
        self.co2 = nil
    end
end

function ParlorRole:onUpdate()
end

function ParlorRole:onDestroy()
    destroy(self.getItemJo)
    destroy(self.go_emoj)
    destroy(self.ownItemGo)

    self:StopAnim()
    if self.tw_move ~= nil then
        self.tw_move:Kill()
        self.tw_move = nil
    end
    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine = nil
    end
end

return ParlorRole

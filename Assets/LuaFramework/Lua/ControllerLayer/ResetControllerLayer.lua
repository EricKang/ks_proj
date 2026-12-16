local AsyncUI = require("Utils.AsyncUI")
local ResetControllerLayer = {}

ResetControllerLayer.__index = ResetControllerLayer

local RoleExpConfig = import("Config.RoleExpConfig")
local NewTalentConfig = import("Config.NewTalentConfig")
local ItemDic = import("Config.ItemDic")
local LuaResManager = require("Utils.LuaResManager")
local GlobalData = import("Config.data.GameConfig")
local AttrItemSimple = import(".Char.AttrItemSimple")
local UnitConfig = import("Config.UnitConfig")
local ShowRewardBox = import(".TwoStageBox.ShowRewardBox")
local EventDispatcher = import("Common.EventDispatcher")
local CurControllerLayer = import("ControllerLayer.CurControllerLayer")

function ResetControllerLayer:New(parent, onfinished, onAllfinish, hid, idx, hlist, onloadcomplete)
    local self = {}
    setmetatable(self, ResetControllerLayer)
    self.parent = parent
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.hid = hid
    self.idx = idx
    self.hlist = hlist
    self._uiClass = ResetControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.ResetControllerLayer", AsyncUI.pack(parent, onfinished, onAllfinish, hid, idx, hlist), onloadcomplete)
end

function ResetControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Char/ResetController",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function ResetControllerLayer:afterpreload(parent, onfinished, onAllfinish, hid, idx, hlist)



    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    self.idx = idx
    self.hlist = hlist

    self.FristIn = true
    self.isupdown = false
    self.movepos = 0
    self.LoopShowold = Vector3(0, 0, 0)

    self.canDrag = true
    --用于升星动画
    self.DragEnable = true

    LuaResManager:loadRes(
        "Char",
        "ResetController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)

            -- local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            -- ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    --标题栏货币
    self.Cur = CurControllerLayer:New(GameObject.Instantiate(DD.Cur),self.transform:Find("title"),
    AsyncUI.action(function ()
        self.Cur:RefeshTitle()
        self.gameObject:SetActive(true)
    end, true, false),AsyncUI.action(function ()
        self:onBackHomeBtnClick()
    end, true, false),nil,5,AsyncUI.action(function (  )
        self.gameObject:SetActive(false)
    end, true, false))

    --返回按钮
    local backBtn =
        Util.FindChild(self.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    Util.FindChild(self.transform, "freeBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:openBox(0)
        end, true, false)
    )

    Util.FindChild(self.transform, "costBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:openBox(1)
        end, true, false)
    )

    local costImg = Util.FindChild(self.transform, "costImg"):GetComponent("Image")
    local cost = Util.FindChild(self.transform, "cost"):GetComponent("Text")
    local costData = JSToItem(GlobalData.hero_reset_cost)

    local itemJo = ItemDic.instance():getItemCfgWithId(costData.id)
    costImg.sprite = DD.SkillAtlas[itemJo.icon]
    cost.text = costData.count

    local pers = string.split(GlobalData.hero_reset_return, "|")
    self.freePer = tonumber(pers[1]) / 100 or 0.6

    self.roleRoot = self.transform:Find("content/info/roleRoot")
    self.nameTxt = self.transform:Find("content/info/name"):GetComponent("Text")
    self.jobImg = self.transform:Find("content/info/jobImg"):GetComponent("Image")
    self.jobTxt = self.transform:Find("content/info/job"):GetComponent("Text")
    self.elementImg = self.transform:Find("content/info/element"):GetComponent("Image")

    self.tex_attrs = {}
    for i = 1, 5 do
        local go_attr_num = self.transform:Find("content/info/attrBg/attr" .. i).gameObject
        local attr_num = AttrItemSimple:New(go_attr_num)
        table.insert(self.tex_attrs, attr_num)
    end

    self.logoImg = self.transform:Find("logo"):GetComponent("Image")

    self:refreshMe(GBIns:getHeroWithHeroId(hid))

    self:Show(true)

    return self

end

function ResetControllerLayer:refreshMe(hero)
    self.hero = hero
    local heroJo = UnitConfig.instance():getCfgWithId(hero.hid)
    self:LoadHeroFg(heroJo.sid)

    self.nameTxt.text = heroJo.name
    self.jobTxt.text = "—— " .. heroJo.job_name
    self.jobImg.sprite = DD.Atlas["b" .. heroJo.job]
    self.elementImg.sprite = DD.SkillAtlas["attr_"..hero.Element]

    self.logoImg.sprite = DD.Atlas["Camp_" .. heroJo.influence_id]
    self.logoImg:SetNativeSize()

    self:refreshAttr()

    self:calcReMat()
end

function ResetControllerLayer:refreshAttr()
    local hero = self.hero
    local heroJo = UnitConfig.instance():getCfgWithId(hero.hid)
    self.tex_attrs[1]:SetAttr("atk", hero:CalcHeroProp("atk"), heroJo.attr)
    self.tex_attrs[2]:SetAttr("def1", hero:CalcHeroProp("def1"))
    self.tex_attrs[3]:SetAttr("def2", hero:CalcHeroProp("def2"))
    self.tex_attrs[4]:SetAttr("luk", hero:CalcHeroProp("luk"))
    self.tex_attrs[5]:SetAttr("hp", hero:CalcHeroProp("hp"))
end

function ResetControllerLayer:calcReMat()
    local hero = self.hero
    -- local hero = {hid = 10001, lv = 49, skill_level2 = 8, exp = 0}
    local totalExp = 0

    local reMat = {}

    for lv = 1, hero.lv - 1 do
        local cfg = RoleExpConfig.instance():getCfgByLv(lv)
        if cfg then
            totalExp = totalExp + cfg.exp
        end
    end

    totalExp = totalExp + hero.exp

    local ItemCfg_9 = ItemDic.instance():getItemCfgWithId(9)
    local ItemCfg_8 = ItemDic.instance():getItemCfgWithId(8)
    local ItemCfg_7 = ItemDic.instance():getItemCfgWithId(7)
    local num1 = FloorNum(totalExp / ItemCfg_9.value)
    local remainder1 = totalExp - num1 * ItemCfg_9.value
    local num2 = FloorNum(remainder1 / ItemCfg_8.value)
    local remainder2 = remainder1 - num2 * ItemCfg_8.value
    local num3 = FloorNum(remainder2 / ItemCfg_7.value)

    if num3 > 0 then
        reMat[tostring(7)] = num3
    end
    if num2 > 0 then
        reMat[tostring(8)] = num2
    end
    if num1 > 0 then
        reMat[tostring(9)] = num1
    end

    local cfg = NewTalentConfig.instance():getCfgWithId(hero.hid)
    if cfg then
        local skills = {}
        for i = 1, hero.skill_level2 do
            table.insert(skills, i)
        end

        for k, v in pairs(hero.ult_skills) do
            table.insert(skills, tonumber(v))
        end

        for k, level in pairs(skills) do
            local nti = cfg.Talent[level]
            local costItems = nti.UnlockItems
            for k, v in pairs(costItems) do
                if reMat[tostring(v.id)] == nil then
                    reMat[tostring(v.id)] = 0
                end
                reMat[tostring(v.id)] = reMat[tostring(v.id)] + v.count
            end
        end    
    end

    self.reMat = itemMap2Arr(reMat)

    table.sort(
        self.reMat,
        AsyncUI.action(function(a, b)
            return a.id < b.id
        end, true, false)
    )

    self:getFreeReMat()
    -- print_r(self.reMat)
end

function ResetControllerLayer:getFreeReMat()
    local freeReMat = {}

    local hero = self.hero
    -- local hero = {hid = 10001, lv = 49, skill_level2 = 8, exp = 0}
    local totalExp = 0

    for lv = 1, hero.lv - 1 do
        local cfg = RoleExpConfig.instance():getCfgByLv(lv)
        if cfg then
            totalExp = totalExp + cfg.exp
        end
    end

    totalExp = (totalExp + hero.exp) * self.freePer

    local ItemCfg_9 = ItemDic.instance():getItemCfgWithId(9)
    local ItemCfg_8 = ItemDic.instance():getItemCfgWithId(8)
    local ItemCfg_7 = ItemDic.instance():getItemCfgWithId(7)
    local num1 = FloorNum(totalExp / ItemCfg_9.value)
    local remainder1 = totalExp - num1 * ItemCfg_9.value
    local num2 = FloorNum(remainder1 / ItemCfg_8.value)
    local remainder2 = remainder1 - num2 * ItemCfg_8.value
    local num3 = FloorNum(remainder2 / ItemCfg_7.value)

    if num3 > 0 then
        freeReMat[tostring(7)] = num3
    end
    if num2 > 0 then
        freeReMat[tostring(8)] = num2
    end
    if num1 > 0 then
        freeReMat[tostring(9)] = num1
    end

    freeReMat = itemMap2Arr(freeReMat)
    
    for k, v in pairs(self.reMat) do
        if v.id ~= 7 and v.id ~= 8 and v.id ~= 9 then
            local count = FloorNum(v.count * self.freePer)
            if count > 0 then
                table.insert(freeReMat, {id = v.id, count = count})
            end
        end
    end
    self.freeReMat = freeReMat
end

--加载spine
function ResetControllerLayer:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = self.NowFg

    --加载spine
    resMgr:LoadFgHeroSelectAysn(
        fgName,
        AsyncUI.action(function(go)
            self.Spine = go.transform
            go:SetActive(true)
            self.Spine:SetParent(self.roleRoot)
            self.Spine:SetAsFirstSibling()
            -- local Pos3 = UnitConfig.instance():getCfgWithId(self.NowFg).Pos3
            -- local addPos = Vector3(Pos3.x, Pos3.y, 0)
            self.Spine.localPosition = Vector3(0, 0, 0)
            self.Spine.localScale = Vector3(1, 1, 1) * 0.8
            local a = self.Spine:GetComponent("Image")
            self.Spine:GetComponent("Image").raycastTarget = false
        end, true, false)
    )
end

--卸载spine
function ResetControllerLayer:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine.gameObject)
    end

    self.Spine = nil
end

function ResetControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)

    if bool then
        --返回键注册
        print("add resetControllerLayer back event")
        DD:AddBackBtn(handler(self, self.onBackBtnClick))
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function ResetControllerLayer:openBox(uiType)
    return AsyncUI.run(function()
    if not CANCLICK then
        return
    end

    self.canDrag = false
    self.doCost = uiType
    if self.rewardBox == nil then
        self.rewardBox =
            AsyncUI.new(ShowRewardBox, AsyncUI.action(function()
                self:confirmReset()
            end, true, false), AsyncUI.action(function()
                self.canDrag = true
            end, true, false), (uiType == 0 and {self.freeReMat} or {self.reMat})[1], uiType)
    else
        self.rewardBox:Show(true)
        self.rewardBox:refreshMe((uiType == 0 and {self.freeReMat} or {self.reMat})[1], uiType)
    end

    end)
end

function ResetControllerLayer:confirmReset()
    GBIns:remodelingRole(
        self.hero.hid,
        self.doCost,
        AsyncUI.action(function(data)
            local rewards = data.rewards or {}
            if table.length(rewards) > 0 then
                EventDispatcher.instance():dispatchEvent("ShowRewards", data)
            else
                PopBox:ShowPopID(20225)
            end

            self.hero = GBIns:getHeroWithHeroId(self.hero.hid)
            self:refreshAttr()
            self:calcReMat()

            for k, v in pairs(self.hlist) do
                if v == self.hero.hid then
                    table.remove(self.hlist, k)
                end
            end
        end, true, false),
        NOP
    )
end

function ResetControllerLayer:onBackBtnClick()
    self:Show(false)
    self.onfinished()
    self:destroyMe()
end

function ResetControllerLayer:onBackHomeBtnClick()
    self:Show(false)
    DD:EmptyBackBtn()
    self:destroyMe()
    self.onAllfinish()
end

function ResetControllerLayer:destroyMe()
    destroy(self.gameObject)
    if self.rewardBox ~= nil then
        self.rewardBox:destroyMe()
    end
end

function ResetControllerLayer:returninit()
end

function ResetControllerLayer:CantMoveLoop()
    self.isupdown = true
end

function ResetControllerLayer:onUpdate()
    if LG.GB.LockUINum > 0 or LOCK_SCROLL_NUM > 0 then
        return
    end

    if not self.DragEnable then
        return
    end

    if not self.canDrag then
        return
    end

    if UnityEngine.Input.GetMouseButtonUp(0) then
        self.isupdown = false
        self.FristIn = false
    end

    -- if PopTalkBox.gameObject.activeSelf then
    --     self.Spine.transform.localPosition = self.LoopShowold
    --     self:returninit()
    --     self:CantMoveLoop()
    --     return
    -- end

    if self.isupdown then
        return
    end
    if self.FristIn then
        return
    end

    if self.Spine == nil then
        return
    end

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.movepos = self.LoopShowold.x - UnityEngine.Input.mousePosition.x
    end
    if UnityEngine.Input.GetMouseButton(0) then
        local p = self.Spine.localPosition
        p.x = UnityEngine.Input.mousePosition.x + self.movepos
        self.Spine.localPosition = p
        local x = self.Spine.localPosition.x - self.LoopShowold.x
        local sensitive = UnityEngine.Screen.width * 0.02
        -- print("offsetThreshold " .. sensitive .. " now x is " .. x)
        if math.abs(x) > sensitive then
            CANCLICK = false
        end
    -- self:leftmove(x)
    end
    if UnityEngine.Input.GetMouseButtonUp(0) then
        CANCLICK = true
        if Vector3.Distance(self.Spine.localPosition, self.LoopShowold) < UnityEngine.Screen.width * 0.08 then
            self.Spine.localPosition = self.LoopShowold
            self:returninit()
        elseif self.onlyone then
            -- PopBox:ShowPopID(20021)
            self.Spine.localPosition = self.LoopShowold
            self:returninit()
        elseif self.Spine.localPosition.x < self.LoopShowold.x then
            self.Spine.localPosition = self.LoopShowold
            self:toNext(1)
            self:returninit()
        elseif self.Spine.localPosition.x > self.LoopShowold.x then
            self.Spine.localPosition = self.LoopShowold
            self:toNext(-1)
            self:returninit()
        end
    end
end

function ResetControllerLayer:toNext(num)
    self.idx = self.idx + num
    if self.idx > #self.hlist then
        self.idx = 1
    elseif self.idx <= 0 then
        self.idx = #self.hlist
    end

    local hid = self.hlist[self.idx]
    if hid then
        self:refreshMe(GBIns:getHeroWithHeroId(hid))
    end
end


AsyncUI.install(ResetControllerLayer, "ControllerLayer.ResetControllerLayer", 7, true)
return ResetControllerLayer

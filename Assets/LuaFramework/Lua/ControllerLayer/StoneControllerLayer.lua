local AsyncUI = require("Utils.AsyncUI")
local StoneControllerLayer = {}

StoneControllerLayer.__index = StoneControllerLayer

local LuaResManager = require("Utils.LuaResManager")

local ParameterDic = require "Config.Parameter"
local SocketDic = require "Config.SocketConfig"
local ItemDic = require "Config.ItemDic"
local JobBaseDic = require "Config.JobBaseConfig"

local SimpleItem = import(".Bag.SimpleItem")

local StoneItem = import(".Stone.StoneItem")
local StoneGetItem = import(".Stone.StoneGetItem")
local StoneItemModule = import(".Stone.StoneItemModule")
local StoneControllerLayer_Play = import ".Stone.StoneControllerLayer_Play"

local MenuTagItem = import(".MenuTag.MenuTagItem")
local FenJieItem = import(".Upgrade.FenJieItem")
local CurControllerLayer = import(".CurControllerLayer")

local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")
local SortScreenBoxLayer = import(".TwoStageBox.SortScreenBoxLayer")

StoneControllerLayer._instance = nil
function StoneControllerLayer:New(parentTransform, onfinished, onAllfinish, afterLoad, onloadcomplete)
    local self = {}
    setmetatable(self, StoneControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.afterLoad = afterLoad
    self._uiClass = StoneControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.StoneControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, afterLoad), onloadcomplete)
end

function StoneControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Stone/StoneController",
        "UI/Stone/StoneItemBag",
        "UI/Stone/StoneItemRight"
    }, oncomplete)
end

function StoneControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, afterLoad)

    if StoneControllerLayer._instance ~= nil then
        return StoneControllerLayer._instance
    end


    self.parent = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.afterLoad = afterLoad

    -- GBIns:requireStoneData(
    --     handler(self, self.init),
    --     function()
    --         if self.onfinished ~= nil then
    --             self.onfinished()
    --         end
    --     end
    -- )
    self:init()

    return self

end

function StoneControllerLayer:init()
    return AsyncUI.run(function()
    LuaResManager:loadRes(
        "Stone",
        "StoneController",
        AsyncUI.action(function(_prefab)
            if _prefab then
                local _go = newObject(_prefab)
                self.gameObject = _go
                self.transform = _go.transform
                copyBlackBorder(self.transform);
                _go.transform:SetParent(self.parent)
                _go.transform.localPosition = Vector3.zero
                _go.transform.localScale = Vector3.one

                local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
                ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

                if self.afterLoad then
                    self.afterLoad()
                end
                StoneControllerLayer._instance = self
            end
        end, true, false)
    )

    --大Tag页面
    self.go_JobTag = Util.FindChild(self.transform, "JobTag").gameObject
    self.go_BagTag = Util.FindChild(self.transform, "BagTag").gameObject
    self.go_GameTag = Util.FindChild(self.transform, "GameTag").gameObject

    --标题栏货币
    local Items = {3601}
    self.Cur =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        self.transform:Find("title"),
        AsyncUI.action(function()
            self.Cur:RefeshTitle()
            self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false),
        Items,
        5,
        AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false)
    )

    self.RuleBtn = Util.FindChild(self.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    --Tag页
    local JobTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "JobTagBtn").gameObject)
    local BagTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "BagTagBtn").gameObject)
    local GetTag = MenuTagItem:SetItem(Util.FindChild(self.transform, "GetTagBtn").gameObject)
    JobTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    GetTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    BagTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(3)
        end, true, false)
    )
    self.MenuTags = {}
    table.insert(self.MenuTags, JobTag)
    table.insert(self.MenuTags, GetTag)
    table.insert(self.MenuTags, BagTag)

    --职业铭文Tag页
    self.JobStoneTags = {}
    self.tr_JobStoneTag = Util.FindChild(self.transform, "JobStoneTags")
    for i = 1, self.tr_JobStoneTag.childCount do
        local JobTag = MenuTagItem:SetItem(Util.FindChild(self.tr_JobStoneTag, "JobStoneTag" .. i).gameObject)
        JobTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:onJobStoneTagClick(i)
            end, true, false)
        )
        table.insert(self.JobStoneTags, JobTag)
    end

    local LeftBtn =
        Util.FindChild(self.transform, "ModuleBtn_Left"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onLeftOrRigthBtnClick(0)
        end, true, false)
    )
    local RightBtn =
        Util.FindChild(self.transform, "ModuleBtn_Right"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onLeftOrRigthBtnClick(1)
        end, true, false)
    )

    --返回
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

    --分解铭文
    self.ShowfenjieBtn = Util.FindChild(self.transform, "fenjieBtn").gameObject
    self.ShowfenjieBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFenjieCkick()
        end, true, false)
    )
    self.tex_fenjie = Util.FindChild(self.transform, "fTitle"):GetComponent("Text")
    self.go_fenjie = Util.FindChild(self.transform, "fenjie").gameObject
    self.go_fenjie:SetActive(false)
    self.go_FJitem = Util.FindChild(self.go_fenjie.transform, "FenjieItem").gameObject
    self.fenjieNum = Util.FindChild(self.go_fenjie.transform, "num"):GetComponent("Text")
    local FJallBtn = Util.FindChild(self.transform, "FJallBtn").gameObject
    FJallBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:SetAllFenjie()
        end, true, false)
    )
    local CofFenJieBtn = Util.FindChild(self.transform, "getBtn").gameObject
    CofFenJieBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:CofFenJieBtnClick()
        end, true, false)
    )

    --开始游戏
    local goGameBtn =
        Util.FindChild(self.transform, "goGameBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnGoGameBtnClick()
        end, true, false)
    )

    --铭文预制
    self.StoneItems = {}
    self.tr_StoneRoot = Util.FindChild(self.transform, "StoneItemModules")
    self.tr_StoneRoot_Bag = Util.FindChild(self.transform, "StoneListBag")
    self.tr_StoneRoot_Right = Util.FindChild(self.transform, "StoneRightList")
    LuaResManager:loadRes(
        "Stone",
        "StoneItemBag",
        AsyncUI.action(function(_prefab)
            self.Stone_Item_Bag = newObject(_prefab)
            self.Stone_Item_Bag.transform:SetParent(self.transform)
        end, true, false)
    )
    LuaResManager:loadRes(
        "Stone",
        "StoneItemRight",
        AsyncUI.action(function(_prefab)
            self.Stone_Item_Right = newObject(_prefab)
            self.Stone_Item_Right.transform:SetParent(self.transform)
        end, true, false)
    )
    self.Stone_Item_Bag.transform:SetParent(self.transform)
    self.Stone_Item_Right.transform:SetParent(self.transform)
    self.Stone_Item_Bag:SetActive(false)
    self.Stone_Item_Right:SetActive(false)

    self.SCViewStone = self.tr_StoneRoot_Bag:GetComponent("SuperScrollViewController")

    --铭文可装备模块
    self.StoneItemModules = {}

    --右侧铭文版块
    self.go_Overview = Util.FindChild(self.transform, "Overview").gameObject
    self.go_StoneInfo = Util.FindChild(self.transform, "StoneInfo").gameObject
    self.go_RightBag = Util.FindChild(self.transform, "RightBag").gameObject
    self.ChangeStoneBtn =
        Util.FindChild(self.transform, "ChangeStoneBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onChangeStoneBtnClick()
        end, true, false)
    )
    self.RemoveStoneBtn =
        Util.FindChild(self.transform, "RemoveStoneBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRemoveStoneBtnClick()
        end, true, false)
    )
    self.RightLvipBtn =
        Util.FindChild(self.go_StoneInfo.transform, "RightLvipBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnModuleStoneLvUp()
        end, true, false)
    )

    self.AllRemoveBtn =
        Util.FindChild(self.transform, "AllRemoveBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onAllRemoveStoneBtnClick()
        end, true, false)
    )

    self.Job = Util.FindChild(self.go_Overview.transform, "Job"):GetComponent("Text")
    self.JobIcon = Util.FindChild(self.go_Overview.transform, "JobIcon"):GetComponent("Image")
    self.MaxLv = Util.FindChild(self.go_Overview.transform, "MaxLv"):GetComponent("Text")
    self.NumLv = Util.FindChild(self.go_Overview.transform, "NumLv"):GetComponent("Text")

    self.outUP = Util.FindChild(self.transform, "out").gameObject
    self.outUP:SetActive(false)
    self.ChoseStoneItem = Util.FindChild(self.go_StoneInfo.transform, "ChoseStoneItem")
    self.AllAttrs = {}
    local tr_Attrs1 = Util.FindChild(self.go_Overview.transform, "Attrs")
    for i = 0, tr_Attrs1.childCount - 1 do
        table.insert(self.AllAttrs, Util.FindChild(tr_Attrs1:GetChild(i), "num"):GetComponent("Text"))
    end

    --右侧更换铭文筛选
    self.LvIndex = 1
    self.StoneLvTags = {}
    self.tr_StoneLvTag = Util.FindChild(self.transform, "StoneLvTags")
    for i = 1, self.tr_StoneLvTag.childCount do
        local JobTag = MenuTagItem:SetItem(Util.FindChild(self.tr_StoneLvTag, i).gameObject)
        JobTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:onStoneLvTagClick(i)
            end, true, false)
        )
        table.insert(self.StoneLvTags, JobTag)
    end

    --单个铭文功能拓展页
    self.ItemUpCon = Util.FindChild(self.transform, "ItemUpCon").gameObject
    self.ItemUpCon:SetActive(false)
    self.LvUpInfo = Util.FindChild(self.transform, "LvUpInfo").gameObject

    self.UpInfoItem1 = Util.FindChild(self.ItemUpCon.transform, "Item1")
    self.UpInfoItem2 = Util.FindChild(self.ItemUpCon.transform, "Item2")
    self.UpInfoNumItem = Util.FindChild(self.ItemUpCon.transform, "HaveItem")
    self.UpInfoCostItem = Util.FindChild(self.ItemUpCon.transform, "CostItem")
    self.AttrsOld = {}
    self.AttrsNew = {}
    local tr_Attrs2 = Util.FindChild(self.ItemUpCon.transform, "Attrs")
    for i = 0, tr_Attrs2.childCount - 1 do
        table.insert(self.AttrsOld, Util.FindChild(tr_Attrs2:GetChild(i), "old"):GetComponent("Text"))
        table.insert(self.AttrsNew, Util.FindChild(tr_Attrs2:GetChild(i), "new"):GetComponent("Text"))
    end

    self.cancelBtn =
        Util.FindChild(self.ItemUpCon.transform, "cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnStoneCancelBtnClick()
        end, true, false)
    )
    self.cancelBtn =
        Util.FindChild(self.ItemUpCon.transform, "white"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnStoneCancelBtnClick()
        end, true, false)
    )

    self.SmallFenjieBtn = Util.FindChild(self.ItemUpCon.transform, "SmallFenjieBtn")
    self.SmallFenjieBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSmallFenjieBtnClick()
        end, true, false)
    )
    self.SmallLockBtn = Util.FindChild(self.ItemUpCon.transform, "SmallLockBtn")
    self.SmallLockBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSmallLockBtnClick()
        end, true, false)
    )
    self.SmallLockBtn_Tex = Util.FindChild(self.SmallLockBtn.transform, "title"):GetComponent("Text")
    self.LvupBtn =
        Util.FindChild(self.ItemUpCon.transform, "LvupBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnLvupBtnClick()
        end, true, false)
    )

    self.ItemGetBtn =
        Util.FindChild(self.ItemUpCon.transform, "ItemGetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnStoneGetBtnClick()
        end, true, false)
    )

    --筛选
    self.ShowScreenBtn = Util.FindChild(self.transform, "SortBtn").gameObject
    self.ShowScreenBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowScreen()
        end, true, false)
    )
    self.ShowScreenBtn:SetActive(false)

    self:Show(true)

    return self

    end)
end

function StoneControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        -- LG.LocalInfoMgr.Info:Awake();

        self:MakeSelect(1)
    end
    if not (bool) then
    end
end

function StoneControllerLayer:ClearGC()
    self.MenuTags = {}
    self.StoneItems = {}
    self.dressItems = {}
end

--左边大Tag页切换
function StoneControllerLayer:MakeSelect(index)
    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self:RefeshTitle()

    self.go_JobTag:SetActive(false)
    self.go_BagTag:SetActive(false)
    self.go_GameTag:SetActive(false)

    self.ShowScreenBtn:SetActive(false)
    self.ShowfenjieBtn.gameObject:SetActive(false)

    if index == 1 then
        self.go_JobTag:SetActive(true)

        self:onJobStoneTagClick(1)
    elseif index == 2 then
        self.go_GameTag:SetActive(true)
    elseif index == 3 then
        self.go_BagTag:SetActive(true)
        self.ShowScreenBtn:SetActive(true)
        self.ShowfenjieBtn.gameObject:SetActive(true)

        self:RefeshStone_Bag()
        self:ResetFenjieSelect()
    end
end

--显示系统规则
function StoneControllerLayer:onRuleBtnClick()
    return AsyncUI.run(function()
    local RuleBox = AsyncUI.new(RuleBoxLayer, self.transform, 9)

    end)
end

function StoneControllerLayer:onBackBtnClick()
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self:onfinished()
end

function StoneControllerLayer:onBackHomeBtnClick()
    self:Show(false)
    self:ClearGC()
    destroy(self.gameObject)
    self.onAllfinish()
end

--开始消消乐
function StoneControllerLayer:OnGoGameBtnClick()
    return AsyncUI.run(function()
    local sl =
        AsyncUI.new(StoneControllerLayer_Play, self.transform.parent, AsyncUI.action(function()
            self.gameObject:SetActive(true)
            if self.MenuTags[3].go_select.activeSelf then
                self:ContiRefeshStone_Bag()
            end
        end, true, false), AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false), AsyncUI.action(function()
            self.gameObject:SetActive(false)
        end, true, false))
    return

    end)
end

--刷新背包铭文
function StoneControllerLayer:RefeshStone_Bag()
    self:GetStoneList(1)
    self:ScreenStone(nil)
    print("BagList Count" .. #self.ShowListStone)
    self.SCViewStone:NewScroll(
        self.Stone_Item_Bag,
        #self.ShowListStone,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshStone_Bag(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

--继续刷新背包铭文(不删除原有铭文,切Tag的时候用)
function StoneControllerLayer:ContiRefeshStone_Bag()
    self:GetStoneList(1)
    self:ScreenStone(nil)
    self.SCViewStone:ContinueScroll(#self.ShowListStone)

    if self.NowShowStone ~= nil then
        for i, v in ipairs(self.ShowListStone) do
            local stone = v.Mingwen
            if stone and stone.mid == self.NowShowStone.MingwenID then
                if stone.lv == self.NowShowStone.Lv then
                    if stone.add == self.NowShowStone.Add then
                        self.NowShowStone.Locked = stone.locked
                        self.NowShowStone.Count = stone.count
                    end
                end
            end
        end
    end
end

--刷新单个背包铭文
function StoneControllerLayer:OnRefeshStone_Bag(_transform, ID)
    local hi =
        StoneItem:SetItem(
        _transform,
        self.ShowListStone[ID].Mingwen,
        AsyncUI.action(function(_hi)
            self:OnBagStoneClick(_hi)
        end, true, false)
    )
    hi:MakeSelected(false)
    hi:AddSlotCount()

    if self.FenjieAll then
        if not (hi.go_equip.activeSelf) then
            hi:MakeSelected(true)
        end
    end

    table.insert(self.StoneItems, hi)
end

--从表里拿铭文
function StoneControllerLayer:GetStoneList(type)
    local Parameter = ParameterDic.instance()

    self.ShowListStone = {}
    self.StoneItems = {}

    self.SlotList = {}
    --装备中的铭文
    for job = 201, 206 do
        for index = 1, 13 do
            local stone = GBIns:getSlotContent(job, index)
            if stone ~= nil then
                self.SlotList[stone.mid .. "_" .. stone.lv .. "_" .. stone.add] = stone
            end
        end
    end

    --玩家已获得的铭文
    local stones = GBIns.stones
    for itemk, itemv in pairs(stones) do
        if type == 1 then
            local Cfgs = {}
            Cfgs.Mingwen = itemv

            local PJO = Parameter:getItemCfgWithId(itemv.mid)
            local PJOJ = PJO.ParameterAttr[itemv.lv]

            local CanAdd = true
            --有附加属性且数量为0的，不显示
            if itemv.add ~= 0 and itemv.count == 0 then
                if self.SlotList[itemv.mid .. "_" .. itemv.lv .. "_" .. itemv.add] == nil then
                    CanAdd = false
                end
            end

            if CanAdd then
                table.insert(self.ShowListStone, Cfgs)
            end
        else
            if itemv.count > 0 then
                table.insert(self.ShowListStone, itemv)
            end
        end
    end
end

--筛选铭文
function StoneControllerLayer:ScreenStone(index)
    local Parameter = ParameterDic.instance()
    local SocketDic = SocketDic.instance()

    local newList = {}

    if index == nil then
        -- --背包页筛选
        local ScreenTable = LG.LocalInfoMgr.Info.ScreenS
        local Sort = LG.LocalInfoMgr.Info.SortS
        local Dorp = LG.LocalInfoMgr.Info.UG_SortUD

        self.ShowListStone = SortScreenBox:screenStone(self.ShowListStone)

        self.ShowListStone = self:SortStone(self.ShowListStone, Sort, Dorp)
        local a = 1
    else
        --右侧背包筛选
        for k, v in pairs(self.ShowListStone) do
            local PJO = Parameter:getItemCfgWithId(v.mid)
            if PJO.type == self.ChoseStoneModule.ModuleType then
                table.insert(newList, v)
            end
        end

        table.sort(
            newList,
            AsyncUI.action(function(a, b)
                return a.mid < b.mid
            end, true, false)
        )

        self.ShowListStone = newList
    end
end

--排序铭文
function StoneControllerLayer:SortStone(newList, Sort1, Sort2)
    local Parameter = ParameterDic.instance()

    local tempList = newList
    if Sort1 == 1 or Sort1 == nil then
        table.sort(
            tempList,
            AsyncUI.action(function(a, b)
                local PJO = Parameter:getItemCfgWithId(a.Mingwen.mid)
                local PJO2 = Parameter:getItemCfgWithId(b.Mingwen.mid)
                if PJO.name == PJO2.name then
                    return a.Mingwen.count > b.Mingwen.count
                else
                    return PJO.name < PJO2.name
                end
            end, true, false)
        )
    elseif Sort1 == 2 then
        table.sort(
            tempList,
            AsyncUI.action(function(a, b)
                if a.Mingwen.lv == b.Mingwen.lv then
                    return a.Mingwen.count > b.Mingwen.count
                else
                    return a.Mingwen.lv < b.Mingwen.lv
                end
            end, true, false)
        )
    elseif Sort1 == 3 then
        table.sort(
            tempList,
            AsyncUI.action(function(a, b)

                local PJO = Parameter:getItemCfgWithId(a.Mingwen.mid)
                local PJO2 = Parameter:getItemCfgWithId(b.Mingwen.mid)

                if PJO.type == PJO2.type then
                    return a.Mingwen.count > b.Mingwen.count
                else
                    return PJO.type < PJO2.type
                end
            end, true, false)
        )
    elseif Sort1 == 4 then
        table.sort(
            tempList,
            AsyncUI.action(function(a, b)
                if a.Mingwen.id == b.Mingwen.id then
                    return a.Mingwen.count > b.Mingwen.count
                else
                    return a.Mingwen.id < b.Mingwen.id
                end
            end, true, false)
        )
    end

    --正倒序
    local tempList2 = tempList
    if Sort2 == 1 then
    else
        tempList2 = self:reverseTable(tempList)
    end

    local newList2 = {}
    local newList3 = {}
    for k, v in pairs(tempList2) do
        if self.SlotList[v.Mingwen.mid .. "_" .. v.Mingwen.lv .. "_" .. v.Mingwen.add] ~= nil then
            table.insert(newList2, v)
        else
            table.insert(newList3, v)
        end
    end

    local temp = {}

    for k, v in pairs(newList2) do
        table.insert(temp, v)
    end
    for k, v in pairs(newList3) do
        table.insert(temp, v)
    end

    return temp
end

function StoneControllerLayer:reverseTable(tab)
    local tmp = {}
    for i = 1, #tab do
        local key = #tab
        table.insert(tmp, table.remove(tab))
        -- tmp[i] = table.remove(tab)
    end

    return tmp
end

--点击铭文
function StoneControllerLayer:OnBagStoneClick(_si)
    if self.go_fenjie.activeSelf then
        if _si.go_select.gameObject.activeSelf then
            _si:MakeSelected(false)
            self.selectNum = self.selectNum - _si.Count
            self.FJitem:SetAddNum(-(_si.PJOJ.Resolves[2] * _si.Count))
            for i, v in ipairs(self.fenjieSelects) do
                if v == _si then
                    table.remove(self.fenjieSelects, i)
                end
            end
        else
            if _si.Locked == 1 then
                if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
                    PopBox:ShowPopID(20127)
                    --20127未解锁20128次数不够
                    return
                end
            end
            _si:MakeSelected(true)
            self.selectNum = self.selectNum + _si.Count
            self.FJitem:SetAddNum(_si.PJOJ.Resolves[2] * _si.Count)
            table.insert(self.fenjieSelects, _si)
        end

        self.fenjieNum.text = self.selectNum
    else
        self.LvUpType = 2
        if _si.NotGet.gameObject.activeSelf then
            self.LvUpType = 0
        end

        self.NowShowStone = _si
        self.ItemUpCon:SetActive(true)
        self:ShowLvUpInfo(self.NowShowStone)
    end
end

--点击铭文显示升级信息等
function StoneControllerLayer:ShowLvUpInfo(_si)
    if _si.Lv ~= 6 then
        local si1 =
            StoneGetItem:SetItem(
            self.UpInfoItem1,
            AsyncUI.action(function()
            end, true, false)
        )
        local si2 =
            StoneGetItem:SetItem(
            self.UpInfoItem2,
            AsyncUI.action(function()
            end, true, false)
        )
        si1:SetInfo(
            self.UpInfoItem1,
            _si.MingwenID,
            _si.Lv,
            _si.Add,
            _si.Locked,
            AsyncUI.action(function()
            end, true, false)
        )
        si2:SetInfo(
            self.UpInfoItem2,
            _si.MingwenID,
            _si.Lv + 1,
            _si.Add,
            _si.Locked,
            AsyncUI.action(function()
            end, true, false)
        )
        si1:SetNumAdd()
        si2:SetNumAdd()

        local bi3 =
            SimpleItem:SetItem(
            self.UpInfoCostItem,
            _si.PJOJ.Costs[2],
            _si.PJOJ.Costs[1],
            AsyncUI.action(function()
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )
        local ItemCount = 0
        ItemCount = GBIns:getItemCountById(_si.PJOJ.Costs[1])

        local bi4 =
            SimpleItem:SetItem(
            self.UpInfoNumItem,
            ItemCount,
            _si.PJOJ.Costs[1],
            AsyncUI.action(function()
            end, true, false),
            AsyncUI.action(function()
            end, true, false)
        )

        for i, v in ipairs(self.AttrsOld) do
            if _si.Attrs[i] ~= nil and _si.Attrs[i] ~= "" then
                v.text = _si.Attrs[i]
                self.AttrsNew[i].gameObject:SetActive(true)
                if i == 5 and (_si.Add == 1 or _si.Add == 2) then
                    self.AttrsNew[i].text = _si.Attrs[i] + _si.PJO.ParameterAttr[_si.Lv + 1].ex_luck
                elseif i == 6 and _si.Add == 2 then
                    self.AttrsNew[i].text = _si.Attrs[i] + _si.PJO.ParameterAttr[_si.Lv + 1].ex_luck
                else
                    self.AttrsNew[i].text = _si.PJO.ParameterAttr[_si.Lv + 1].Attrs[i]
                end
                v.transform.parent.gameObject:SetActive(true)
            else
                v.transform.parent.gameObject:SetActive(false)
            end
        end

        self.UpInfoItem1.transform.localPosition = Vector3(-318, 104, 0)
        self.LvUpInfo:SetActive(true)
    else
        local si1 =
            StoneGetItem:SetItem(
            self.UpInfoItem1,
            AsyncUI.action(function()
            end, true, false)
        )
        si1:SetInfo(
            self.UpInfoItem1,
            _si.MingwenID,
            _si.Lv,
            _si.Add,
            _si.Locked,
            AsyncUI.action(function()
            end, true, false)
        )
        si1:SetNumAdd()

        for i, v in ipairs(self.AttrsOld) do
            if _si.Attrs[i] ~= nil and _si.Attrs[i] ~= "" then
                v.text = _si.Attrs[i]
                self.AttrsNew[i].gameObject:SetActive(false)
                v.transform.parent.gameObject:SetActive(true)
            else
                v.transform.parent.gameObject:SetActive(false)
            end
        end

        self.UpInfoItem1.transform.localPosition = Vector3(-188, 104, 0)
        self.LvUpInfo:SetActive(false)
    end

    if self.LvUpType == 0 then
        self.UpInfoItem1.transform.localPosition = Vector3(-188, 104, 0)
        self.LvUpInfo:SetActive(false)
        self.SmallFenjieBtn.gameObject:SetActive(false)
        self.SmallLockBtn.gameObject:SetActive(false)

        for i, v in ipairs(self.AttrsOld) do
            if _si.Attrs[i] ~= nil and _si.Attrs[i] ~= "" then
                v.text = _si.Attrs[i]
                self.AttrsNew[i].gameObject:SetActive(false)
                v.transform.parent.gameObject:SetActive(true)
            else
                v.transform.parent.gameObject:SetActive(false)
            end
        end
    else
        self.SmallFenjieBtn.gameObject:SetActive(true)
        self.SmallLockBtn.gameObject:SetActive(true)
    end

    if _si.Locked == 0 then
        self.SmallLockBtn_Tex.text = "锁定"
    else
        self.SmallLockBtn_Tex.text = "解锁"
    end
end

function StoneControllerLayer:OnStoneCancelBtnClick()
    self.ItemUpCon:SetActive(false)
end

--点击分解铭文
function StoneControllerLayer:OnSmallFenjieBtnClick()
    if self.LvUpType == 1 then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20138)
            --铭文装备中无法分解
            return
        end
    end
    if self.NowShowStone.Count == 0 then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20138)
            --铭文装备中无法分解
            return
        end
    end
    if self.NowShowStone.Locked == 1 then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20129)
            --锁定
            return
        end
    end

    local tab = {}
    local stone = {
        id = self.NowShowStone.ID,
        count = 1
    }
    table.insert(tab, stone)

    local onsuccess = AsyncUI.action(function()
        self:ContiRefeshStone_Bag()
        self:ShowLvUpInfo(self.NowShowStone)
        local Count = GBIns:getStoneById(self.NowShowStone.ID).count
        if self.NowShowStone.Count == 0 then
            self.ItemUpCon:SetActive(false)
        end
        self:RefeshTitle()
    end, true, false)
    local onfaild = AsyncUI.action(function()
    end, true, false)

    GBIns:decomposeStone(tab, onsuccess, onfaild)
end

--点击锁铭文
function StoneControllerLayer:OnSmallLockBtnClick()
    if self.NowShowStone.Count == 0 and self.NowShowStone.SlotCount ~= 0 then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20139)
            --装备中无法解锁
            return
        end
    end
    if self.LvUpType == 1 then
        if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
            PopBox:ShowPopID(20139)
            --装备中无法解锁
            return
        end
    end

    GBIns:lockStone(
        self.NowShowStone.ID,
        AsyncUI.action(function()
            -- logError("锁定成功")
            self:ContiRefeshStone_Bag()
            self:ShowLvUpInfo(self.NowShowStone)
        end, true, false),
        AsyncUI.action(function()
            -- logError("锁定失败")
        end, true, false)
    )
end

--点击升级铭文
function StoneControllerLayer:OnLvupBtnClick()
    if self.NowShowStone.Lv < 6 then
        local pms = {
            id = self.NowShowStone.ID,
            tolv = self.NowShowStone.Lv + 1
        }

        GBIns:upgradeStone(
            pms,
            AsyncUI.action(function()
                -- logError("升级成功")
                if self.LvUpType == 2 then
                    self:ContiRefeshStone_Bag()

                    -- local ID = self.
                    local stone = GBIns:getStoneById(self.NowShowStone.ID)
                    --未装备的铭文
                    if #stone.slot == 0 then
                        self.LvUpType = 0
                    end

                    self.NowShowStone:refreshInfo(stone)

                    self:ShowLvUpInfo(self.NowShowStone)
                    self:RefeshTitle()
                else
                    self:RefeshStoneModules(self.JobIndex)
                    --刷新所有模板
                    self.ChoseStoneModule:SetInfo(self.ChoseStoneModule.ID, self.ChoseStoneModule.MingwenID, self.ChoseStoneModule.Lv, self.ChoseStoneModule.Add)
                    --刷新当前选择的
                    self.ChoseStoneModule:MakeSelected(true)
                    self:RefeshNowCheckStoneInfo()
                    self:ShowLvUpInfo(self.ChoseStoneModule)
                    self:RefeshTitle()
                end
            end, true, false),
            AsyncUI.action(function()
                logError("升级失败")
            end, true, false)
        )
    end
end

--点击获取铭文
function StoneControllerLayer:OnStoneGetBtnClick()
    ItemGetBoxD:RefeshStoneInfo(
        self.NowShowStone.MingwenID,
        self.NowShowStone.Lv,
        self.NowShowStone.Add,
        tonumber(self.NowShowStone.Count + self.NowShowStone.SlotCount),
        AsyncUI.action(function()
            self.ItemUpCon:SetActive(false)
            self:MakeSelect(2)
        end, true, false),
        AsyncUI.action(function()
            self:ContiRefeshStone_Bag()
        end, true, false),
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )
end

---------------------------------------------------------------------------右侧信息部分
---------------------------------------------------------------------------右侧信息部分
---------------------------------------------------------------------------右侧信息部分
--职业铭文模板切换
function StoneControllerLayer:onJobStoneTagClick(index)
    for k, v in pairs(self.JobStoneTags) do
        v:MakeSelected(false)
    end
    self.JobStoneTags[index]:MakeSelected(true)

    self.JobIndex = index

    self:RefeshStoneModules(self.JobIndex)
end

--职业铭文模板左右切换
function StoneControllerLayer:onLeftOrRigthBtnClick(Type)
    if Type == 0 then
        self.JobIndex = self.JobIndex - 1
        if self.JobIndex < 1 then
            self.JobIndex = #self.JobStoneTags
        end
    else
        self.JobIndex = self.JobIndex + 1
        if self.JobIndex > #self.JobStoneTags then
            self.JobIndex = 1
        end
    end
    self:onJobStoneTagClick(self.JobIndex)
end

--显示右侧铭文信息
function StoneControllerLayer:OnEquipStoneClick(_SI)
    self.go_Overview:SetActive(false)
    self.go_StoneInfo:SetActive(false)
    self.go_RightBag:SetActive(false)

    self.ChoseStoneModule = _SI

    if self.ChoseStoneModule.go_select.gameObject.activeSelf then --关闭铭文信息
        self.go_Overview:SetActive(true)
        self.ChoseStoneModule:MakeSelected(false)
        self.ChoseStoneModule = nil
        return
    end

    for k, v in pairs(self.StoneItemModules) do
        v:MakeSelected(false)
    end
    _SI:MakeSelected(true)

    if self.ChoseStoneModule.MingwenID == 0 or self.ChoseStoneModule.MingwenID == nil then
        self:onChangeStoneBtnClick()
    else --刷新当前选择铭文信息
        self.go_StoneInfo:SetActive(true)
        self:RefeshNowCheckStoneInfo()
    end
end

--点击装备中铭文升级
function StoneControllerLayer:OnModuleStoneLvUp()
    self.LvUpType = 1
    self.NowShowStone = self.ChoseStoneModule
    self.ItemUpCon:SetActive(true)
    self:ShowLvUpInfo(self.NowShowStone)
end

--刷新选择铭文信息
function StoneControllerLayer:RefeshNowCheckStoneInfo()
    self.go_Overview:SetActive(false)
    self.go_StoneInfo:SetActive(true)
    self.go_RightBag:SetActive(false)
    local si =
        StoneItem:SetItem(
        self.ChoseStoneItem,
        {
            id = self.ChoseStoneModule.ID,
            mid = self.ChoseStoneModule.MingwenID,
            lv = self.ChoseStoneModule.Lv,
            add = self.ChoseStoneModule.Add,
            locked = self.ChoseStoneModule.Locked
        },
        AsyncUI.action(function(_hi)
        end, true, false)
    )
    si:SetAttrInfo()
    if si.Lv ~= 6 then
        self.outUP:SetActive(true)
    else
        self.outUP:SetActive(false)
    end
end

--按等级筛选右侧背包铭文
function StoneControllerLayer:onStoneLvTagClick(index)
    for k, v in pairs(self.StoneLvTags) do
        v:MakeSelected(false)
    end
    self.StoneLvTags[index]:MakeSelected(true)

    self.LvIndex = index

    self:ContiRefeshStone()
end

--筛选右侧背包铭文等级
function StoneControllerLayer:SortLv(index)
    local Parameter = ParameterDic.instance()

    local newList = {}
    --右侧背包筛选
    for k, v in pairs(self.ShowListStone) do
        if v.lv == index then
            table.insert(newList, v)
        end
    end

    self.ShowListStone = newList
end

--刷新右侧背包铭文
function StoneControllerLayer:RefeshStone_Right()
    self:GetStoneList(2)
    self:ScreenStone(self.ChoseStoneModule.ModuleType)
    --算等级
    local Parameter = ParameterDic.instance()
    for k, v in pairs(self.ShowListStone) do
        local PJO = Parameter:getItemCfgWithId(v.mid)
        if PJO.type == self.ChoseStoneModule.ModuleType then
            if v.count > 0 then
                if self.LvIndex < v.lv then
                    self.LvIndex = v.lv
                end
            end
        end
    end
    self:SortLv(self.LvIndex)
    for k, v in pairs(self.StoneLvTags) do
        v:MakeSelected(false)
    end
    self.StoneLvTags[self.LvIndex]:MakeSelected(true)

    self.SCViewStoneR = self.tr_StoneRoot_Right:GetComponent("SuperScrollViewController")
    self.SCViewStoneR:NewScroll(
        self.Stone_Item_Right,
        #self.ShowListStone,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshStone_Right(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

--继续刷新右侧背包铭文
function StoneControllerLayer:ContiRefeshStone()
    self:GetStoneList(2)
    self:ScreenStone(self.ChoseStoneModule.ModuleType)
    self:SortLv(self.LvIndex)

    self.SCViewStoneR:ContinueScroll(#self.ShowListStone)
end

--刷新单个右侧背包铭文
function StoneControllerLayer:OnRefeshStone_Right(_transform, ID)
    local si =
        StoneItem:SetItem(
        _transform,
        self.ShowListStone[ID],
        AsyncUI.action(function(_si)
            self:ChangeStone(_si)
        end, true, false)
    )
    si:SetAttrInfo()
    table.insert(self.StoneItems, si)
end

--点击更换铭文按钮
function StoneControllerLayer:onChangeStoneBtnClick()
    self.LvIndex = 1
    self.go_Overview:SetActive(false)
    self.go_StoneInfo:SetActive(false)
    self.go_RightBag:SetActive(true)
    self:RefeshStone_Right()
    self.StoneLvTags[self.LvIndex]:MakeSelected(true)
end

--更换当前铭文
function StoneControllerLayer:ChangeStone(_si)
    local pms = {
        id = _si.ID,
        job = self.JobID,
        socket_id = self.ChoseStoneModule.ModuleID
    }
    local onsuccess = AsyncUI.action(function()
        self:RefeshStoneModules(self.JobIndex)
        --刷新所有模板
        self.ChoseStoneModule:SetInfo(_si.ID, _si.MingwenID, _si.Lv, _si.Add)
        --刷新当前选择的
        self.ChoseStoneModule:MakeSelected(true)
        self:RefeshNowCheckStoneInfo()
    end, true, false)
    local onfaild = AsyncUI.action(function()
    end, true, false)

    GBIns:equipStone(pms, onsuccess, onfaild)
end

--点击移除铭文按钮
function StoneControllerLayer:onRemoveStoneBtnClick()
    local onsuccess = AsyncUI.action(function()
        self:RefeshStoneModules(self.JobIndex)

        self.ChoseStoneModule:SetInfo(0, 0, 0, 0)
        self.ChoseStoneModule:MakeSelected(false)
        self.ChoseStoneModule = nil
    end, true, false)

    local onfaild = AsyncUI.action(function()
    end, true, false)

    local pms = {
        job = self.JobID,
        socket_id = self.ChoseStoneModule.ModuleID
    }

    GBIns:unequipStone(pms, onsuccess, onfaild)
end

--刷新当前职业铭文模板
function StoneControllerLayer:RefeshStoneModules(index)
    self.go_Overview:SetActive(true)
    self.go_StoneInfo:SetActive(false)
    self.go_RightBag:SetActive(false)

    local Parameter = ParameterDic.instance()
    local SocketDic = SocketDic.instance()
    local JobBaseDic = JobBaseDic.instance()

    local JobType = "class_" .. (self.JobIndex + 200)
    self.JobID = self.JobIndex + 200

    self.StoneItemModules = {}

    for i = 1, 13 do
        local id = self.JobIndex + 200 .. "_" .. i
        local stone = GBIns:getSlotContent(self.JobID, i)
        local ModuleID = self.tr_StoneRoot.childCount - i
        local si =
            StoneItemModule:SetItem(
            self.tr_StoneRoot:GetChild(ModuleID),
            SocketDic:getItemCfgWithId(i)[JobType],
            i,
            self.JobID,
            AsyncUI.action(function(_si)
                if _si.Lock.activeSelf then
                    if Util.FindChild(self.transform, "PopBox(Clone)") == nil then
                        PopBox:ShowPopID(20127)
                    --20127未解锁20128次数不够
                    end
                else
                    self:OnEquipStoneClick(_si)
                end
            end, true, false)
        )

        if i == 1 then --职业专属铭文槽
            if stone then --有装备铭文
                si:SetInfo(stone.id, stone.mid, stone.lv, stone.add)
            else --未装备铭文
                si:SetInfo(0, 0, 0, 0)
            end
        else --普通铭文槽
            local LV = SocketDic:getItemCfgWithId(i).level
            if GBIns.lv >= LV then --已解锁
                si:SetLockInfo(false, LV)

                if stone then --有装备铭文
                    si:SetInfo(stone.id, stone.mid, stone.lv, stone.add)
                else --未装备铭文
                    si:SetInfo(0, 0, 0, 0)
                end
            else --未解锁
                si:SetLockInfo(true, LV)
            end
        end

        if self.ChoseStoneModule ~= nil then
            if i == self.ChoseStoneModule.ModuleID and stone then
                self.ChoseStoneModule.Lv = stone.lv
            end
        end

        table.insert(self.StoneItemModules, si)
    end

    self.Job.text = JobBaseDic:getItemCfgWithId(self.JobID).sname
    self.JobIcon.sprite = DD.Atlas:get_Item("b" .. self.JobID)
    self.MaxLv.text = GBIns.lv

    local LvNum = 0
    for i, v in ipairs(self.StoneItemModules) do
        if v.Lv ~= nil then
            LvNum = LvNum + v.Lv
        end
    end
    self.NumLv.text = LvNum

    -- local attrs = GBIns:getStonesAttrByJob(self.JobID)

    local index = {0, 0, 0, 0, 0, 0}
    for i, v in ipairs(self.StoneItemModules) do
        for i2 = 1, 6 do
            if v.Attrs[i2] ~= nil and v.Attrs[i2] ~= "" then
                index[i2] = index[i2] + v.Attrs[i2]
            end
        end
    end

    for i = 1, 6 do
        if index[i] ~= nil and index[i] ~= "" then
            self.AllAttrs[i].text = "+" .. index[i]
        end
    end
end

--一键移除铭文按钮
function StoneControllerLayer:onAllRemoveStoneBtnClick()
    self.go_Overview:SetActive(true)
    self.go_StoneInfo:SetActive(false)
    self.go_RightBag:SetActive(false)

    local JobType = self.JobIndex + 200

    GBIns:unequipAllStone(
        JobType,
        AsyncUI.action(function()
            self:RefeshStoneModules(self.JobIndex)
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

---------------------------------------------------------------------------分解部分
---------------------------------------------------------------------------分解部分
---------------------------------------------------------------------------分解部分

--点击分解按钮
function StoneControllerLayer:OnFenjieCkick()
    self.FenjieAll = false
    if self.go_fenjie.activeSelf then
        self.go_fenjie:SetActive(false)
        self.tex_fenjie.text = "分解"
    else
        self.go_fenjie:SetActive(true)
        self.tex_fenjie.text = "取消"
    end

    self:ResetFenjieSelect()
end

--重置分解状态
function StoneControllerLayer:ResetFenjieSelect()
    self.selectNum = 0
    self.fenjieNum.text = self.selectNum

    --礼装分解
    self.FJitem = FenJieItem:SetItem(3601, self.go_FJitem)

    self.fenjieSelects = {}

    for k, v in pairs(self.StoneItems) do
        v:MakeSelected(false)
    end
end

--设置所有分解
function StoneControllerLayer:SetAllFenjie()
    self.FenjieAll = true
    self:ResetFenjieSelect()

    local Parameter = ParameterDic.instance()

    for k, v in pairs(self.StoneItems) do
        if not (v.go_equip.activeSelf) then
            if v.Locked == 0 then
                v:MakeSelected(true)
            end
        end
    end

    local stones = GBIns.stones
    for i, v in pairs(stones) do
        if v.count ~= 0 then
        end
    end

    -- for k,v in pairs(self.ShowListStone) do
    --     local PJO = Parameter:getItemCfgWithId(v.MingwenID).ParameterAttr[v.Lv]
    --     if not(v.Locked) then
    --         table.insert( self.fenjieSelects, v)
    --         self.FJitem:SetAddNum(PJO.Resolves[2])
    --         index = index + 1
    --     end
    -- end

    self.fenjieNum.text = self.selectNum
end

--确认分解
function StoneControllerLayer:CofFenJieBtnClick()
    if #self.fenjieSelects == 0 then
        return
    end
    -- local lt = {}
    local tab = {}
    for i, v in ipairs(self.fenjieSelects) do
        local stone = {}
        stone.id = v.ID
        stone.count = v.Count
        table.insert(tab, stone)
    end

    GBIns:decomposeStone(
        tab,
        AsyncUI.action(function()
            --logError("成功")
            -- self:ShowLvUpInfo(self.NowShowStone)
            self:ResetFenjieSelect()
            self:ContiRefeshStone_Bag()
        end, true, false),
        AsyncUI.action(function()
            logError("失败")
        end, true, false)
    )
end

--刷新标题栏
function StoneControllerLayer:RefeshTitle()
    self.Cur:RefeshTitle()
end

function StoneControllerLayer:ShowScreen()
    SortScreenBox:Show(
        true,
        2,
        AsyncUI.action(function()
            self:ContiRefeshStone_Bag()
        end, true, false)
    )
end

function StoneControllerLayer:onDestroy()
    StoneControllerLayer._instance = nil
end


AsyncUI.install(StoneControllerLayer, "ControllerLayer.StoneControllerLayer", 5, true)
return StoneControllerLayer

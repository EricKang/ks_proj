local AsyncUI = require("Utils.AsyncUI")
local StoneControllerLayer_Play = {}

StoneControllerLayer_Play.__index = StoneControllerLayer_Play

local LuaResManager = require("Utils.LuaResManager")

local ParameterDic = require "Config.Parameter"
local Match3Dic = require "Config.Match3Config"
local ItemDic = require "Config.ItemDic"
local GameConfig = require "Config.GameConfig"

local RuleBoxLayer = import("..TwoStageBox.RuleBoxLayer")
local NewTipsBox = import("..TwoStageBox.NewTipsBox")

local SimpleItem = import("..Bag.SimpleItem")

local MenuTagItem = import("..MenuTag.MenuTagItem")

local StoneItem = import("..Stone.StoneItem")
local StoneGetItem = import("..Stone.StoneGetItem")
local XXL = import("..Stone.XXL")
local SoundUtil = import("Utils.SoundUtil")

StoneControllerLayer_Play._instance = nil
function StoneControllerLayer_Play:New(parentTransform, onfinished, onAllfinish, afterLoad, onloadcomplete)
    local self = {}
    setmetatable(self, StoneControllerLayer_Play)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.afterLoad = afterLoad
    self._uiClass = StoneControllerLayer_Play
    return AsyncUI.begin(self, "ControllerLayer.Stone.StoneControllerLayer_Play", AsyncUI.pack(parentTransform, onfinished, onAllfinish, afterLoad), onloadcomplete)
end

function StoneControllerLayer_Play:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Stone/StoneController_Play",
        "UI/Stone/StoneItemRight"
    }, oncomplete)
end

function StoneControllerLayer_Play:afterpreload(parentTransform, onfinished, onAllfinish, afterLoad)
    if StoneControllerLayer_Play._instance ~= nil then
        return StoneControllerLayer_Play._instance
    end



    self.parent = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.afterLoad = afterLoad

    GBIns:getXXLInfo(
        handler(self, self.init),
        AsyncUI.action(function()
            if self.onfinished ~= nil then
                self.onfinished()
            end
        end, true, false)
    )

    return self

end

function StoneControllerLayer_Play:init()
    return AsyncUI.run(function()
    LuaResManager:loadRes(
        "Stone",
        "StoneController_Play",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(get3DRootPos())
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3(0.0815, 0.0815, 1)
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            StoneControllerLayer_Play._instance = self
            if self.afterLoad then
                self.afterLoad()
            end
        end, true, false)
    )

    --标题栏货币

    self.RuleBtn = Util.FindChild(self.transform, "RuleBtn"):GetComponent("LG.JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    --Tag页
    self.DaliyTags = {}
    self.tr_DailyTags = Util.FindChild(self.transform, "DailyTags")
    for i = 1, self.tr_DailyTags.childCount do
        local DailyTag = MenuTagItem:SetItem(Util.FindChild(self.tr_DailyTags, "TypeItems" .. i).gameObject)
        DailyTag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function(_di)
                self:MakeSelect(i)
            end, true, false)
        )
        DailyTag:SetStoneMenu(200 + i)
        table.insert(self.DaliyTags, DailyTag)
    end

    self.Bgs = {}
    self.tr_Bgs = Util.FindChild(self.transform, "bgs")
    for i = 0, self.tr_Bgs.childCount - 1 do
        local Bg = self.tr_Bgs:GetChild(i).gameObject
        table.insert(self.Bgs, Bg)
    end

    --铭文预览
    self.ShowJobStoneItem = Util.FindChild(self.transform, "JobStoneItem")

    self.ShowStoneList = {}
    self.tr_StoneRoot = Util.FindChild(self.transform, "ShowItmes")
    LuaResManager:loadRes(
        "Stone",
        "StoneItemRight",
        AsyncUI.action(function(_prefab)
            self.Stone_Item_Right = newObject(_prefab)
            self.Stone_Item_Right.transform:SetParent(self.transform)
        end, true, false)
    )

    --铭文获取
    self.GetStoneList = {}
    self.tr_StoneGetRoot = Util.FindChild(self.transform, "GetItmes")
    self.GetStoneBtn = Util.FindChild(self.transform, "GetStoneBtn").gameObject
    self.GetStoneBtn:SetActive(false)
    self.GetStoneBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:GetStoneBtnClick()
        end, true, false)
    )

    --增加步数
    self.StepItem = Util.FindChild(self.transform, "StepItem").gameObject
    local AddStepBtn =
        Util.FindChild(self.transform, "AddStepBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnAddStepBtnClick()
        end, true, false)
    )

    --重置游戏
    self.PlayNum = Util.FindChild(self.transform, "PlayNum"):GetComponent("Text")
    local RestartGameBtn =
        Util.FindChild(self.transform, "RestartGameBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnRestartGameBtnClick()
        end, true, false)
    )

    --步数
    self.Snum = 0
    self.StepNum = Util.FindChild(self.transform, "StepNum"):GetComponent("Text")
    self.StepNumTitle = Util.FindChild(self.transform, "StepTitle"):GetComponent("Text")
    self.StepAddNum = Util.FindChild(self.transform, "StepAddNum"):GetComponent("Text")

    --记录路径
    self.StepRoads = {}

    --游戏设置
    local GoGameBtn =
        Util.FindChild(self.transform, "GoGameBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onGameGoClick()
        end, true, false)
    )

    self.go_Game = Util.FindChild(self.transform, "GameCon").gameObject
    self.go_Game:SetActive(false)
    self.go_Chose = Util.FindChild(self.transform, "ChoseCon").gameObject
    self.go_Chose:SetActive(true)

    --音效
    self.Voice_Move = Util.FindChild(self.transform, "Voice_Move"):GetComponent("AudioSource")
    self.Voice_LvUp = Util.FindChild(self.transform, "Voice_LvUp"):GetComponent("AudioSource")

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

    --小按钮
    local backBtn2 =
        Util.FindChild(self.transform, "backBtn2"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick2()
        end, true, false)
    )
    self.ShowAddStepBtn = Util.FindChild(self.transform, "ShowAddStepBtn").gameObject
    self.ShowAddStepBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowAddStepBtnClick()
        end, true, false)
    )
    self.AutoBtn = Util.FindChild(self.transform, "AutoBtn").gameObject
    self.AutoBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onAutoBtnClick()
        end, true, false)
    )

    self.ShowAddStepImg = Util.FindChild(self.ShowAddStepBtn.transform, "showimg").gameObject
    self.AutoGameImg = Util.FindChild(self.AutoBtn.transform, "showimg").gameObject

    self.go_AddOut = Util.FindChild(self.transform, "out").gameObject
    self.go_AddOut:SetActive(false)

    self.moveTime = 0.2
    self.WaitTime = 0.21

    self.tr_Items = Util.FindChild(self.transform, "Items")
    self.cellPf = Util.FindChild(self.transform, "cell").gameObject
    self.cellPf:SetActive(false)

    self:Show(true)

    end)
end

function StoneControllerLayer_Play:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        for i, v in ipairs(self.DaliyTags) do
            if self.DaliyTags[i].IsOpen then
                self:MakeSelect(i)
                return
            end
        end
    end
    if not (bool) then
    end
end

--点击进入游戏
function StoneControllerLayer_Play:onGameGoClick()
    -- LG.GB.ChangeBGM("xxl")
    self.lastBGM = SoundUtil.instance().curMusicName
    SoundUtil.instance():playBGM("xxl")
    local Match3Dic = Match3Dic.instance()
    local GameConfig = GameConfig.instance()

    for k, v in pairs(Match3Dic.cfgs) do
        if self.NowIndex.OpenID == v.id then
            self.go_Game:SetActive(true)
            self.go_Chose:SetActive(false)

            --设置增加步数道具
            local Count = GBIns:getItemCountById(311)
            local bi3 =
                SimpleItem:SetItem(
                self.StepItem.transform,
                Count,
                311,
                AsyncUI.action(function()
                end, true, false),
                AsyncUI.action(function()
                end, true, false)
            )

            local xxl = GBIns:getXXLByXid(self.NowIndex.OpenID)
            local MingWenList = {}
            local Parameter = ParameterDic.instance()
            for i2, v2 in ipairs(v.Pars) do
                for k3, v3 in pairs(Parameter.cfgs) do
                    if v2 == v3.type then
                        table.insert(MingWenList, v3.id)
                    end
                end
            end

            self.StepRoads = {}
            -- for i, v in ipairs(self.GetStoneList) do
            --     v:SetInfo(
            --         nil,
            --         0,
            --         0,
            --         0,
            --         function()
            --         end
            --     )
            --     return
            -- end

            --清除原来的方块
            for i = 1, self.tr_Items.childCount - 1 do
                destroy(self.tr_Items:GetChild(i).gameObject)
            end

            for i, v in ipairs(self.ShowStoneList) do
                destroy(v.gameObject)
            end

            self.Snum = 0

            self.AutoGame = false
            self.XXLID = xxl.id --消消乐 自增id
            self.State = xxl.state
            self.StepAddNum.text = (v.addstep_times - xxl.addCnt) .. "/" .. v.addstep_times

            --开始游戏
            self.tcfg = {
                width = v.size,
                height = v.size,
                seed = xxl.seed,
                elements = MingWenList
            }

            self.CanMove = true

            self.weekNow = 0
            local serverStamp = GBIns:getServerDateStamp()
            self.weekNow = tonumber(os.date("%w", serverStamp))
            self.PlayNum.text = (GameConfig.M3Restarts[self.weekNow + 1] - GBIns.xxlResetCnt) .. "/" .. GameConfig.M3Restarts[self.weekNow + 1]

            self.txxl = XXL:new(self.tcfg, self.NowIndex.OpenID)
            self.txxl:start()
            self.goMap = {}
            self.goinfos = {}
            self:AfterStart()

            for k, v in pairs(self.txxl.ShowStoneList) do
                local si = self:SetShowStone(v)
                table.insert(self.ShowStoneList, si)
            end

            self:ChangeStep(v.step_init)
            if xxl.stepAdd ~= 0 then
                self:ChangeStep(xxl.stepAdd)
            end

            self.GetStoneList = {}
            for i = 1, v.gain_count do
                local si =
                    StoneGetItem:SetItem(
                    self.tr_StoneGetRoot:GetChild(i),
                    AsyncUI.action(function()
                    end, true, false)
                )
                si.gameObject:SetActive(true)
                si:SetLock(true)
                table.insert(self.GetStoneList, si)
            end

            -- coroutine.start(
            --     function()
            --         coroutine.wait(0.7)
            --     end
            -- )

            for k, v in pairs(self.goinfos) do
                local a = math.random(3, 10)
                coroutine.start(
                    AsyncUI.action(function()
                        if not AsyncUI.wait(a / 10) then return end
                        v.go:SetActive(true)
                    end, true, false), self.transform
                )
            end

            if #xxl.steps ~= 0 then
                --减步数
                self:ChangeStep(-1 * #xxl.steps)
                self:ContiPlayGame(xxl)
            end
        end
    end
end

--已有记录更新状态
function StoneControllerLayer_Play:ContiPlayGame(XXL)
    local steps = XXL.steps
    for i, infos in ipairs(steps) do
        local x1 = infos[1]
        local y1 = infos[2]
        local x2 = infos[3]
        local y2 = infos[4]

        local info = self.goMap[x1 .. "_" .. y1]
        local img = info.img
        img.raycastTarget = false
        if self.goMap[x2 .. "_" .. y2] ~= nil then
            local info2 = self.goMap[x2 .. "_" .. y2]

            local cell1 = self.txxl.grid[info.x][info.y]
            local cell2 = self.txxl.grid[info2.x][info2.y]
            --记录操作步
            local step = {info.x, info.y, info2.x, info2.y}
            table.insert(self.StepRoads, step)

            self.txxl:swap(cell1, cell2)
        else
            info.rt.anchoredPosition = info.originPos
        end
        img.raycastTarget = true
    end

    for k, v in pairs(self.goMap) do
        local cell = self.txxl.grid[v.x][v.y]
        self:syncCell(v, cell)
    end
end

--显示铭文预览
function StoneControllerLayer_Play:SetShowStone(MingWenID)
    local _go = newObject(self.Stone_Item_Right)
    local si =
        StoneItem:SetItem(
        _go.transform,
        {mid = MingWenID, lv = 1, add = 0, locked = 0},
        AsyncUI.action(function(_si)
            -- self:ChangeStone(_si);
        end, true, false)
    )
    si.transform:SetParent(self.tr_StoneRoot)
    si.transform.localPosition = Vector3.zero
    si.transform.localScale = Vector3(1, 1, 1)
    si:SetAttrInfo()
    si.Num.gameObject:SetActive(false)
    return si
end

--记录移动步数
function StoneControllerLayer_Play:SaveXXL()
    if self.State == 1 then
        return
    end
    if #self.StepRoads ~= 0 then
        local pms = {
            id = self.XXLID,
            steps = json.encode(self.StepRoads)
        }
        GBIns:processXXL(
            pms,
            AsyncUI.action(function()
                --logError("保存成功")
            end, true, false),
            AsyncUI.action(function()
                logError("保存失败")
            end, true, false)
        )
    end
end

--确认获取道具
function StoneControllerLayer_Play:GetStoneBtnClick()
    if self.State == 1 then
        PopBox:ShowPopID(20131)
        return
    end

    if self.Snum == 0 then
        local Stones = {}
        for i, v in ipairs(self.GetStoneList) do
            local stone = {}
            if v.MingwenID ~= 0 then
                stone.id = v.MingwenID
                stone.lv = v.Lv
                if v.Add > 2 then
                    v.Add = 2
                end
                stone.add_ex = v.Add
                table.insert(Stones, stone)
            end
        end

        local CanGet = false
        for k, v in pairs(self.GetStoneList) do
            if v.MingwenID ~= 0 then
                CanGet = true
            end
        end
        if CanGet then
            local pms = {
                id = self.XXLID,
                steps = json.encode(self.StepRoads),
                mw_rs = json.encode(Stones)
            }
            local onYesClick = AsyncUI.action(function()
                GBIns:processXXL(
                    pms,
                    AsyncUI.action(function()
                        self:onGameGoClick()
                        PopBox:ShowPopID(20137)
                        return
                    end, true, false),
                    AsyncUI.action(function()
                        logError("保存失败")
                    end, true, false)
                )
            end, true, false)

            if #Stones < #self.GetStoneList then
                PopTalkBox:ShowContent(10028, onYesClick)
            else
                onYesClick()
            end
        else
            PopBox:ShowPopID(20135)
            return
        end
    end
end

--自动游戏
function StoneControllerLayer_Play:onAutoBtnClick()
    if self.Snum == 0 then
        PopBox:ShowPopID(20134)
        return
    end

    if self.AutoGame then
        self.AutoGame = false
        self.AutoGameImg:SetActive(false)
        coroutine.stop(self.continue1)
        coroutine.start(AsyncUI.action(function()
            coroutine.waitWhile(AsyncUI.action(function()
                return self.coro2Complete == false
            end, true, false))

            coroutine.stop(self.continue2)
        end, true, false), self.transform)
        return
    end

    self.AutoGame = true
    self.AutoGameImg:SetActive(true)

    local List = {}
    for k, v in pairs(self.goMap) do
        table.insert(List, v)
    end
    local index = #List

    self.continue1 =
        coroutine.start(
        AsyncUI.action(function()
            local goList = {}
            for k, v in pairs(self.goMap) do
                table.insert(goList, v)
            end

            for i = 1, self.Snum do
                local cell1 = nil
                local cell2 = nil

                for j = 1, #goList - 1, 1 do
                    local g1 = goList[j]
                    local c1 = self.txxl.grid[g1.x][g1.y]
                    local ok = false

                    for i2 = 1 + 1, #goList, 1 do
                        local g2 = goList[i2]
                        local c2 = self.txxl.grid[g2.x][g2.y]

                        if self.txxl:mockSwap(c1, c2) then
                            ok = true
                            cell1 = c1
                            cell2 = c2
                            break
                        end
                    end

                    if ok then
                        break
                    end
                end

                --没有可以换的
                if cell2 == nil then
                    local info = nil
                    local info2 = nil
                    local n1 = math.random(index)
                    local n2 = math.random(index)
                    if n2 == n1 then
                        if n2 + 2 < #List then
                            n2 = n2 + 2
                        else
                            n2 = n2 - 2
                        end
                    end
                    for k, v in pairs(List) do
                        if k == n1 then
                            info = v
                        end
                        if k == n2 then
                            info2 = v
                        end
                    end

                    cell1 = self.grid[info.x][info.y]
                    cell2 = self.grid[info2.x][info2.y]
                end

                --记录操作步
                local step = {cell1.x, cell1.y, cell2.x, cell2.y}
                table.insert(self.StepRoads, step)

                local changes = self.txxl:swap(cell1, cell2)
                self:playChanges(changes)

                --减一步
                self:ChangeStep(-1)
                if not AsyncUI.wait(1.5) then return end
            end

            for k, v in pairs(self.goMap) do
                local cell = self.txxl.grid[v.x][v.y]
                self:syncCell(v, cell)
            end

            self.AutoGame = false
            self.AutoGameImg:SetActive(false)
        end, true, false), self.transform
    )
end

--显示增加步数道具
function StoneControllerLayer_Play:ShowAddStepBtnClick()
    if self.Snum == 0 then
        PopBox:ShowPopID(20134)
        return
    end

    if self.State == 1 then
        PopBox:ShowPopID(20134)
        return
    end

    local Match3Dic = Match3Dic.instance()
    local xxl = GBIns:getXXLByXid(self.NowIndex.OpenID)
    local cfg = Match3Dic:getItemCfgWithId(self.NowIndex.OpenID)
    if xxl and cfg and xxl.addCnt == cfg.addstep_times then
        PopBox:ShowPopID(20132)
        return
    end
    if self.go_AddOut.activeSelf then
        self.go_AddOut:SetActive(false)
        self.ShowAddStepImg:SetActive(false)
    else
        self.go_AddOut:SetActive(true)
        self.ShowAddStepImg:SetActive(true)
    end
end

--重置游戏
function StoneControllerLayer_Play:OnRestartGameBtnClick()
    local GameConfig = GameConfig.instance()
    if (GameConfig.M3Restarts[self.weekNow + 1] - GBIns.xxlResetCnt) > 0 then
        PopTalkBox:ShowContent(
            10029,
            AsyncUI.action(function()
                GBIns:resetXXL(
                    self.XXLID,
                    AsyncUI.action(function()
                        --logError("重置成功")
                        self:onGameGoClick()
                    end, true, false),
                    AsyncUI.action(function()
                        logError("重置失败")
                    end, true, false)
                )
            end, true, false)
        )
    else
        PopBox:ShowPopID(20140)
    end
end

--使用增加步数道具
function StoneControllerLayer_Play:OnAddStepBtnClick()
    local Match3Dic = Match3Dic.instance()
    if self.Snum == 0 then
        PopBox:ShowPopID(20133)
        return
    end

    local Count = GBIns:getItemCountById(311)

    if Count == 0 then
        PopBox:ShowPopID(20142)
        return
    end
    GBIns:useXXLItem(
        self.XXLID,
        AsyncUI.action(function()
            local ItemDic = ItemDic.instance()
            local IJO = ItemDic:getItemCfgWithId(311)
            self:ChangeStep(IJO.value)
            local Count = GBIns:getItemCountById(331)

            local bi3 =
                SimpleItem:SetItem(
                self.StepItem.transform,
                Count,
                311,
                AsyncUI.action(function()
                end, true, false),
                AsyncUI.action(function()
                end, true, false)
            )

            local cfg = Match3Dic:getItemCfgWithId(self.NowIndex.OpenID)
            local xxl = GBIns:getXXLByXid(self.NowIndex.OpenID)

            self.StepAddNum.text = (cfg.addstep_times - xxl.addCnt) .. "/" .. cfg.addstep_times

            if xxl.addCnt == cfg.addstep_times then
                self.go_AddOut:SetActive(false)
            end
        end, true, false),
        AsyncUI.action(function()
            logError("购买失败")
        end, true, false)
    )
end

--改变剩余步数
function StoneControllerLayer_Play:ChangeStep(index)
    self.Snum = self.Snum + index
    if self.Snum == 0 then
        self.StepNumTitle.text = "请选择参数获取"
        self.StepNum.gameObject:SetActive(false)
        if self.State == 1 then
            self.StepNumTitle.text = "本次重构已完成，请下次再来"
        else
            --延时1秒执行
            coroutine.start(
                AsyncUI.action(function()
                    if not AsyncUI.wait(0.5) then return end
                    AsyncUI.new(NewTipsBox, self.transform, "重构完成", AsyncUI.action(function()
                            for i, v in ipairs(self.GetStoneList) do
                                v:SetLock(false)
                            end
                            self.GetStoneBtn:SetActive(true)

                            -- for k, v in pairs(self.goMap) do
                            --     local cell = self.txxl.grid[v.x][v.y]

                            -- end
                        end, true, false))
                    return
                end, true, false), self.transform
            )
        end
    else
        self.StepNumTitle.text = "剩余操作步数："
        self.StepNum.text = self.Snum
        self.StepNum.gameObject:SetActive(true)

        for i, v in ipairs(self.goinfos) do
            v.selected.gameObject:SetActive(false)
        end
    end
end

--左边大Tag页切换
function StoneControllerLayer_Play:MakeSelect(index)
    if not (self.DaliyTags[index].IsOpen) then
        PopBox:ShowPopID(20040)
        return
    end

    for k, v in pairs(self.DaliyTags) do
        v:MakeSelected(false)
        self.Bgs[k]:SetActive(false)
    end
    self.DaliyTags[index]:MakeSelected(true)
    self.Bgs[index]:SetActive(true)

    self.NowIndex = self.DaliyTags[index]
    self:ShowJobStone()
end

--显示单个职业铭文预览
function StoneControllerLayer_Play:ShowJobStone()
    local Match3Dic = Match3Dic.instance()
    local Parameter = ParameterDic.instance()
    local MJO = Match3Dic:getItemCfgWithId(self.NowIndex.OpenID)

    local si = StoneGetItem:SetItem(self.ShowJobStoneItem, nil)

    for i2, v2 in ipairs(Match3Dic:getItemCfgWithId(self.NowIndex.OpenID).Pars) do
        if v2 > 3 then
            for k, v in pairs(Parameter.cfgs) do
                if v.type == v2 then
                    si:SetInfo(self.ShowJobStoneItem, v.id, 1, 0, 0, nil)
                end
            end
        end
    end
end

--显示系统规则
function StoneControllerLayer_Play:onRuleBtnClick()
    return AsyncUI.run(function()
    local RuleBox = AsyncUI.new(RuleBoxLayer, self.transform, 9)

    end)
end

function StoneControllerLayer_Play:onBackBtnClick2()
    -- LG.GB.ChangeBGM("main")
    SoundUtil.instance():playBGM(self.lastBGM)
    self.go_Game:SetActive(false)
    self.go_Chose:SetActive(true)
    self.AutoGameImg:SetActive(false)
    self.ShowAddStepImg:SetActive(false)

    coroutine.stop(self.continue1)
    coroutine.stop(self.continue2)
    self:SaveXXL()
end

function StoneControllerLayer_Play:onBackBtnClick()
    self.AutoGameImg:SetActive(false)
    self.ShowAddStepImg:SetActive(false)

    coroutine.stop(self.continue1)
    coroutine.stop(self.continue2)
    self:onfinished()
    destroy(self.gameObject)
end

function StoneControllerLayer_Play:onBackHomeBtnClick()
    -- LG.GB.ChangeBGM("main")
    SoundUtil.instance():playBGM(self.lastBGM)

    self.AutoGameImg:SetActive(false)
    self.ShowAddStepImg:SetActive(false)

    coroutine.stop(self.continue1)
    coroutine.stop(self.continue2)
    self.onAllfinish()
    destroy(self.gameObject)
end

--刷新标题栏
function StoneControllerLayer_Play:RefeshTitle()
    -- self.title:refreshTitle()
end

----------------------------------------------------------------------------------------------------------------------------------显示层
----------------------------------------------------------------------------------------------------------------------------------显示层
----------------------------------------------------------------------------------------------------------------------------------显示层
function StoneControllerLayer_Play:getPos(x, y)
    return Vector2(x * 62, y * 34)
end

--设置格子
function StoneControllerLayer_Play:syncCell(goInfo, cell)
    local Parameter = ParameterDic.instance()

    local PJO = Parameter:getItemCfgWithId(cell.type)
    local PJOJ = PJO.ParameterAttr[cell.lv]

    local Icon = "Smodule_"
    if PJO.type == 2 then
        Icon = Icon .. "R"
    elseif PJO.type == 1 then
        Icon = Icon .. "B"
    elseif PJO.type == 3 then
        Icon = Icon .. "Y"
    else
        Icon = Icon .. "G"
    end
    goInfo.selected.sprite = DD.Atlas:get_Item(Icon .. "_L")

    goInfo.Icon.sprite = DD.SkillAtlas:get_Item(PJOJ.icon)
    goInfo.Icon:SetNativeSize()

    if cell.lv == 2 then
        goInfo.OutLight.sprite = DD.Atlas:get_Item(Icon .. "_Out1")
        goInfo.OutLight:SetNativeSize()
        goInfo.OutLight.gameObject:SetActive(true)
    elseif cell.lv > 2 then
        goInfo.OutLight.sprite = DD.Atlas:get_Item(Icon .. "_Out2")
        goInfo.OutLight:SetNativeSize()
        goInfo.OutLight.gameObject:SetActive(true)
    else
        goInfo.OutLight.gameObject:SetActive(false)
    end

    local s = ""

    -- s = s .. "\nlv:" .. cell.lv
    if cell.add ~= 0 then
        local add = cell.add
        if add > 2 then
            add = 2
        end
        s = s .. "+" .. add
        goInfo.txt.text = s
        goInfo.txt.gameObject:SetActive(true)
    else
        goInfo.txt.gameObject:SetActive(false)
    end

    --goInfo.originPos = self:getPos(cell.x, cell.y)

    -- goInfo.rt.sizeDelta = Vector2(60 + 8 * cell.lv,60 + 8 * cell.lv)

    --self.goMap[name] = goInfo
end

function StoneControllerLayer_Play:playChanges(changes)
    self.continue2 =
        coroutine.start(
        AsyncUI.action(function()
            self.coro2Complete = false
            for _, change in ipairs(changes) do
                if #change.swap == 2 then
                    local c1 = change.swap[1]
                    local c2 = change.swap[2]

                    local name1 = c1.x .. "_" .. c1.y
                    local name2 = c2.x .. "_" .. c2.y

                    local info1 = self.goMap[name1]
                    local info2 = self.goMap[name2]

                    info2.rt:DOAnchorPos(info1.originPos, self.moveTime)
                    info1.rt:DOAnchorPos(info2.originPos, self.moveTime)

                    if not AsyncUI.wait(self.WaitTime) then return end

                    self:syncCell(info1, c2)
                    self:syncCell(info2, c1)

                    -- print("sync info1 " .. "name " ..name1 .. "  " ..c2.x .. " " .. c2.y)
                    -- print("sync info2 " .. "name " ..name2 .. "  " ..c1.x .. " " .. c1.y)
                    -- print("sync info2 " ..  c1.x .. " " .. c1.y)

                    info2.rt.anchoredPosition = info2.originPos
                    info1.rt.anchoredPosition = info1.originPos
                end

                for _, c in pairs(change.destroy) do
                    local name = c.x .. "_" .. c.y
                    -- print("destroy " .. name)
                    local info = self.goMap[name]
                    info.TX:SetActive(true)
                    -- info.go:SetActive(false)
                end
                if change.destroy ~= nil then
                    if not AsyncUI.wait(0.3) then return end
                    for _, c in pairs(change.destroy) do
                        local name = c.x .. "_" .. c.y
                        local info = self.goMap[name]
                        info.go:SetActive(false)
                        info.TX:SetActive(false)
                    end
                end

                for _, c in pairs(change.lvUp) do
                    local name = c.x .. "_" .. c.y
                    local info = self.goMap[name]

                    info.go:SetActive(true)

                    self:syncCell(info, c)

                    self.Voice_LvUp:Play()
                end

                for _, drop in ipairs(change.drop) do
                    local name1 = drop.to.x .. "_" .. drop.to.y
                    if drop.from.y <= self.txxl.height then
                    end

                    local info = self.goMap[name1]
                    info.go:SetActive(true)
                    self:syncCell(info, drop.to)
                    info.rt.anchoredPosition = self:getPos(drop.from.x, drop.from.y)
                    info.rt:DOAnchorPos(self:getPos(drop.to.x, drop.to.y), self.moveTime)

                    -- print("drop from:" .. drop.from.y .. " to:" .. drop.to.x .. "_" .. drop.to.y)
                end
                -- if change.drop ~= nil then
                --     coroutine.wait(self.WaitTime)
                -- end

                -- for k,v in pairs(self.goMap) do
                --     local cell = self.txxl.grid[v.x][v.y]
                --     self:syncCell(v, cell)
                -- end
            end
            self.coro2Complete = true
        end, true, false), self.transform
    )
end

function StoneControllerLayer_Play:dragCellStart(goInfo)
    goInfo.transform:SetAsLastSibling()
end

function StoneControllerLayer_Play:dragingCell(goInfo)
    local curScreenPoint = Vector3(UnityEngine.Input.mousePosition.x, UnityEngine.Input.mousePosition.y, self.screenPoint.z)
    local CurPosition = self.MainCamera:ScreenToWorldPoint(curScreenPoint) + self.offset
    goInfo.transform.position = CurPosition
end

function StoneControllerLayer_Play:dragCellEnd(info)
    local img = info.img
    img.raycastTarget = false
    local obj = LG.JButton.PickUIObjAt(UnityEngine.Input.mousePosition)
    if obj ~= nil and self.goMap[obj.name] ~= nil then
        --print("picked " .. obj.name)
        local info2 = self.goMap[obj.name]

        local cell1 = self.txxl.grid[info.x][info.y]
        local cell2 = self.txxl.grid[info2.x][info2.y]
        --记录操作步
        local step = {info.x, info.y, info2.x, info2.y}
        table.insert(self.StepRoads, step)

        local changes = self.txxl:swap(cell1, cell2)
        self:playChanges(changes)

        --减一步
        self:ChangeStep(-1)
    else
        info.rt.anchoredPosition = info.originPos
    end
    img.raycastTarget = true
end

function StoneControllerLayer_Play:newCellGo(cell)
    local go = GameObject.Instantiate(self.cellPf, self.cellPf.transform.parent, false)
    local rt = go:GetComponent("RectTransform")
    local txt = Util.FindChild(go.transform, "name"):GetComponent("Text")
    go:SetActive(false)
    local img = go.transform:GetComponent("Image")
    local Icon = Util.FindChild(go.transform, "icon"):GetComponent("Image")
    local selected = Util.FindChild(go.transform, "makeSelset"):GetComponent("Image")
    local OutLight = Util.FindChild(go.transform, "OutLight"):GetComponent("Image")
    -- local Alpha = go.gameObject:GetComponent("CanvasGroup")
    local TX = Util.FindChild(go.transform, "TX").gameObject
    TX:SetActive(false)

    local goInfo = {}
    local name = cell.x .. "_" .. cell.y

    goInfo.x = cell.x
    goInfo.y = cell.y
    goInfo.img = img
    goInfo.Icon = Icon
    goInfo.txt = txt
    goInfo.go = go
    goInfo.TX = TX
    goInfo.go.name = name
    goInfo.transform = go.transform
    goInfo.rt = rt
    goInfo.selected = selected
    goInfo.OutLight = OutLight
    -- goInfo.Alpha = Alpha

    local btn = go.transform:GetComponent("LG.JButton")

    goInfo.btn = btn
    table.insert(self.goinfos, goInfo)

    btn:SetOnPressDownLuaCallback(
        AsyncUI.action(function()
            if self.State == 1 then
                PopBox:ShowPopID(20134)
                return
            end

            if self.AutoGame then
                return
            end

            self.MainCamera = GameObject.Find("HomeCamera"):GetComponent("Camera")
            -- //按下鼠标时获取自身当前坐标的屏幕坐标
            self.screenPoint = self.MainCamera:WorldToScreenPoint(goInfo.transform.position)
            -- -- //按下鼠标时记录物体的世界坐标，和鼠标世界坐标的向量偏移
            self.offset = goInfo.transform.position - self.MainCamera:ScreenToWorldPoint(Vector3(UnityEngine.Input.mousePosition.x, UnityEngine.Input.mousePosition.y, self.screenPoint.z))
        end, true, false)
    )
    btn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.AutoGame then
                return
            end

            if self.State == 1 then
                PopBox:ShowPopID(20134)
                return
            end

            if self.Snum == 0 then
                for i, v in ipairs(self.GetStoneList) do
                    if goInfo == v.GoInfo then
                        -- v:SetNumAdd(-1)
                        v:SetInfo(
                            nil,
                            0,
                            0,
                            0,
                            AsyncUI.action(function()
                            end, true, false)
                        )
                        goInfo.selected.gameObject:SetActive(false)
                        return
                    end
                end

                local CanAdd = false
                for i, v in ipairs(self.GetStoneList) do
                    if v.gameObject.activeSelf then
                        if v.MingwenID == 0 then
                            CanAdd = true
                        end
                    end
                end
                if not (CanAdd) then
                    PopBox:ShowPopID(20136)
                    return
                end

                for i, v in ipairs(self.GetStoneList) do
                    if v.MingwenID == 0 and v.gameObject.activeSelf then
                        v:SetInfo(
                            goInfo,
                            cell.type,
                            cell.lv,
                            cell.add,
                            AsyncUI.action(function()
                                v:SetInfo(
                                    nil,
                                    0,
                                    0,
                                    0,
                                    AsyncUI.action(function()
                                    end, true, false)
                                )
                                goInfo.selected.gameObject:SetActive(false)
                            end, true, false)
                        )
                        goInfo.selected.gameObject:SetActive(true)
                        return
                    end
                end
            end
        end, true, false)
    )

    btn:SetOnDragingLuaCallback(
        AsyncUI.action(function()
            if self.State == 1 then
                PopBox:ShowPopID(20134)
                return
            end

            if self.AutoGame then
                return
            end

            if self.Snum <= 0 then
                return
            end

            if self.goMap[btn.name] ~= nil then
                self:dragingCell(self.goMap[btn.name])
            end
        end, true, false)
    )

    btn:SetOnDragStartLuaCallback(
        AsyncUI.action(function()
            if self.screenPoint == nil then
                self.MainCamera = GameObject.Find("HomeCamera"):GetComponent("Camera")
                -- //按下鼠标时获取自身当前坐标的屏幕坐标
                self.screenPoint = self.MainCamera:WorldToScreenPoint(goInfo.transform.position)
                -- -- //按下鼠标时记录物体的世界坐标，和鼠标世界坐标的向量偏移
                self.offset = goInfo.transform.position - self.MainCamera:ScreenToWorldPoint(Vector3(UnityEngine.Input.mousePosition.x, UnityEngine.Input.mousePosition.y, self.screenPoint.z))
            end

            if self.AutoGame then
                return
            end

            if self.Snum <= 0 then
                return
            end

            if self.goMap[btn.name] then
                self:dragCellStart(self.goMap[btn.name])
            end
        end, true, false)
    )

    btn:SetOnDragEndLuaCallback(
        AsyncUI.action(function()
            if self.AutoGame then
                return
            end

            if self.Snum <= 0 then
                return
            end

            self.CanMove = false
            if self.goMap[btn.name] ~= nil then
                self.Voice_Move:Play()
                self:dragCellEnd(self.goMap[btn.name])
            end
        end, true, false)
    )

    goInfo.originPos = self:getPos(cell.x, cell.y)
    self:syncCell(goInfo, cell)
    self.goMap[go.name] = goInfo

    rt.anchoredPosition = goInfo.originPos
end

function StoneControllerLayer_Play:AfterStart()
    for x = 1, self.txxl.width, 1 do
        if x % 2 ~= 0 then
            for y = 1, self.txxl.height * 2, 2 do
                local cell = self.txxl.grid[x][y]
                self:newCellGo(cell)
            end
        else
            for y = 2, self.txxl.height * 2 - 2, 2 do
                local cell = self.txxl.grid[x][y]
                self:newCellGo(cell)
            end
        end
    end
end

function StoneControllerLayer_Play:onDestroy()
    StoneControllerLayer_Play._instance = nil
end


AsyncUI.install(StoneControllerLayer_Play, "ControllerLayer.Stone.StoneControllerLayer_Play", 5, true)
return StoneControllerLayer_Play

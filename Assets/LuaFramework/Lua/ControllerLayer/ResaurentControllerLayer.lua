local AsyncUI = require("Utils.AsyncUI")
local ResaurentControllerLayer = {}

ResaurentControllerLayer.__index = ResaurentControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local GConfig = require("Config.data.GameConfig")
local ResaurentRole = import(".Resaurent.ResaurentRole")
local ResaurentSelectManager = import(".Resaurent.ResaurentSelectManager")
local ResaurentInBuild = import(".Resaurent.ResaurentInBuild")
local ResaurentLvUpBox = import(".Resaurent.ResaurentLvUpBox")
local BuildingUpPanel = import("ControllerLayer.NewBase.BuildingUpPanel")

local BaseBuildingDic = require "Config.BaseBuildingConfig"
local ItemDic = require "Config.ItemDic"
local GameConfig = require "Config.data.GameConfig"
local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")
local HeroManage = import("ControllerLayer.NewBase.HeroManage")

local Building = import("Entity.Building")

function ResaurentControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, ResaurentControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = ResaurentControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.ResaurentControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function ResaurentControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/ResaurentController/ResaurentControllerLayer"
    }, oncomplete)
end

function ResaurentControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)



    self.foodNum = 0
    self.oneMax = 0
    self.guoMaxNum = 0
    self.updateTick = 0

    --ParlorController
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    LuaResManager:loadRes(
        "ResaurentController",
        "ResaurentControllerLayer",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform

            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
            copyBlackBorder(self.transform)
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

            self.luadelegate = ld
        end, true, false)
    )

    self:ResetScreenCamera()
    --移动区域
    self.moving_area = Util.FindChild(self.transform, "Bg0")

    --UI摄像机
    self.UICam = self.transform:Find("UICam"):GetComponent("Camera")
    --角色摄像机
    self.BGCam = self.transform:Find("BGCam"):GetComponent("Camera")

    self.CVS = self.transform:Find("CVS")

    --表情气泡
    self.emojGo = self.transform:Find("CVS/pos/emoj").gameObject
    self.emojGo:SetActive(false)

    self.CanDrag = true

    --建筑遮罩
    -- self.inBuildMgr = ResaurentInBuild:New(self.transform:Find("CVS/InBuild").gameObject, self)
    --升级管理
    self.infoPanel =
        BuildingUpPanel:New(
        self.transform:Find("CVS/Info"),
        105,
        NOP,
        AsyncUI.action(function()
            self:RefeshResaurentInfo()
        end, true, false)
    )
    self.infoPanel.gameObject:SetActive(false)

    self.time1Go = self.transform:Find("CVS/time1").gameObject
    self.time2Go = self.transform:Find("CVS/time2").gameObject

    self.time1 = self.time1Go.transform:Find("t"):GetComponent("Text")
    self.time2 = self.time2Go.transform:Find("t"):GetComponent("Text")

    self.transform:Find("CVS/btnGetAll"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnGetFoodClick()
        end, true, false)
    )

    --管理角色
    self.Manager =
        HeroManage:New(
        self.transform:Find("CVS/manager"),
        105,
        10501,
        AsyncUI.action(function()
            EasyTouch.SetEnabled(true)
            self.CanDrag = true
        end, true, false),
        AsyncUI.action(function(data)
            self:RefeshResaurentInfo()
        end, true, false)
    )
    self.Manager.gameObject:SetActive(false)

    --建筑升级按钮
    self.lvUpBtn = self.transform:Find("CVS/btnbg/btnInfo"):GetComponent("JButton")
    self.lvUpBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            --建筑升级
            -- self:OnLvUpBuildClick()
            self.infoPanel:Show(true)
        end, true, false)
    )

    self.btnBg = self.transform:Find("CVS/btnbg").gameObject
    self.btnBg:SetActive(true)
    self.showMenuBtn = self.transform:Find("CVS/showBtn").gameObject
    self.showMenuBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.btnBg.activeSelf then
                self.btnBg:SetActive(false)
            else
                self.btnBg:SetActive(true)
            end
        end, true, false)
    )

    self.MgrBtnGo = self.transform:Find("CVS/btnbg/btnMgr").gameObject
    self.transform:Find("CVS/btnbg/btnMgr"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onHeroManagerClick))

    self.lvTxt = self.lvUpBtn.transform:Find("lv"):GetComponent("Text")
    --英文版适配
    if isENChannel() then
        self.Mgr_t = self.MgrBtnGo.transform:Find("Text")
        self.Mgr_ent = self.MgrBtnGo.transform:Find("t1")
        self.lvUpBtn_ent = self.transform:Find("CVS/btnbg/btnInfo/t1")
        if getCurrentLan() == "English" then
            self.Mgr_ent.gameObject:SetActive(false)
            self.lvUpBtn_ent.gameObject:SetActive(false)
            self.Mgr_t.transform.localPosition =Vector3(1.2,-2,0)
        end
        if getCurrentLan() == "Thai" then
            
        self.Mgr_t.transform.localPosition = Vector3(self.Mgr_t.transform.localPosition.x + 34.4,self.Mgr_t.transform.localPosition.y,self.Mgr_t.transform.localPosition.z)
        self.Mgr_ent.transform.localPosition = Vector3(self.Mgr_ent.transform.localPosition.x + 34.4,self.Mgr_ent.transform.localPosition.y,self.Mgr_ent.transform.localPosition.z)
        end

    end

    --选择角色
    -- self.selectMgr = ResaurentSelectManager:New(self.transform:Find("CVS/ResaurentSelectManager"), self)

    --锅子
    self.guos = {}
    for i = 1, 3 do
        local guo = {}
        guo.gameObject = self.transform:Find("CVS/Foods/guo" .. i).gameObject
        --guo.gameObject:SetActive(false);
        guo.go_max = guo.gameObject.transform:Find("max").gameObject
        guo.go_max:SetActive(false)
        guo.num = guo.gameObject.transform:Find("numbg/num"):GetComponent("Text")
        guo.go_have = guo.gameObject.transform:Find("have").gameObject
        guo.go_have:SetActive(false)
        guo.gameObject.transform:Find("have/icon"):GetComponent("Image").sprite = DD.SkillAtlas:get_Item("biandang")
        guo.gameObject = self.transform:Find("BG/Bg0/guo" .. i).gameObject
        guo.gameObject2 = self.transform:Find("CVS/Foods/guo" .. i).gameObject
        guo.gameObject:SetActive(false)
        guo.gameObject2:SetActive(false)
        table.insert(self.guos, guo)
    end
    self.transform:Find("CVS/Foods/GetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnGetFoodClick()
        end, true, false)
    )

    --升级板子
    self.lvUpBox =
        ResaurentLvUpBox:New(
        self.transform:Find("CVS/LvUpBox"),
        AsyncUI.action(function()
            self:MakeLvUp()
        end, true, false)
    )

    --厨师位置
    self.CookerPos = {}
    for i = 1, 4 do
        local pos_go = self.transform:Find("BG/Bg0/luzi" .. i).gameObject
        local cp = {}
        cp.gameObject = pos_go
        cp.gameObject2 = self.transform:Find("CVS/Cooks/cook" .. i).gameObject
        cp.time = self.transform:Find("CVS/Cooks/cook" .. i .. "/time"):GetComponent("Text")
        cp.slider = self.transform:Find("CVS/Cooks/cook" .. i .. "/slider/img"):GetComponent("Image")
        pos_go:SetActive(false)
        cp.gameObject2:SetActive(false)
        table.insert(self.CookerPos, cp)
    end

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    local backBtn =
        self.transform:Find("CVS/title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        self.transform:Find("CVS/title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.RuleBtn = Util.FindChild(self.gameObject.transform, "RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )
    self.RuleBtn.gameObject:SetActive(true)

    --可以放置的标识
    self.arrowBtn = {}
    for i = 1, 4 do
        local btninfo = {}
        local btn = self.transform:Find("CVS/arrow" .. i):GetComponent("JButton")
        btn:SetOnClickLuaCallback(handler(self, self.onHeroManagerClick))
        btninfo.gameObject = btn.gameObject
        btninfo.idx = i
        table.insert(self.arrowBtn, btninfo)
    end

    for i = 1, #self.arrowBtn do
        self.arrowBtn[i].gameObject:SetActive(false)
    end

    --center_node
    self.center_node = Util.FindChild(self.transform, "Bg0")
    self:SetEasyTouch()

    self.heros = {}

    self:GetResaurentInfo()

    self:Show(true)

    DD.UICam.enabled = false

    return self

end

function ResaurentControllerLayer:onHeroManagerClick()
    EasyTouch.SetEnabled(false)
    -- self.UICamBlur.enabled = true
    self.Manager:setBuildingAndRoom(105, 10501)
    self.Manager:Show(true)
    self.CanDrag = false
end

--重置摄像机
function ResaurentControllerLayer:ResetScreenCamera()
    local BGCam = self.transform:Find("BGCam"):GetComponent("Camera")
    BGCam.orthographicSize = 5

    local w = UnityEngine.Screen.width
    local h = UnityEngine.Screen.height
    local oldPer = 16.0 / 9.0
    local per = w / h
    if per < oldPer then
        --填写固定比例

        --4:3   1.3333
        local per_4_3 = 4.0 / 3.0
        --ipadPro   1.333984375
        local per_ipadPro = 2732 / 2048
        --ipadPro 11寸   1.414
        local per_ipadPro11 = 2388 / 1668
        --3:2   1.5
        local per_3_2 = 3.0 / 2.0
        --16:10  8:5   1.6
        local per_16_10 = 16.0 / 10.0
        --1360:820  136:91   1.6
        local per_1360_820 = 1360.0 / 820.0

        if per <= per_4_3 then
            BGCam.orthographicSize = 6.6
        elseif per <= per_ipadPro then
            BGCam.orthographicSize = 6.6
        elseif per <= per_ipadPro11 then
            BGCam.orthographicSize = 6.2
        elseif per <= per_3_2 then
            BGCam.orthographicSize = 5.9
        elseif per <= per_16_10 then
            BGCam.orthographicSize = 5.5
        elseif per <= per_1360_820 then
            BGCam.orthographicSize = 5.3
        end
    end
end

function ResaurentControllerLayer:MakeLvUp()
    GBIns:upgradeBuilding(
        105,
        AsyncUI.action(function()
            --扩建中
            print("扩建成功")
            self:RefeshResaurentInfo()
            -- --打开扩建中UI
            -- self.inBuildMgr:Show(true)
            -- --所有人清掉
            -- for k, v in pairs(self.heros) do
            --     self.heros[k] = nil
            --     destroy(v.gameObject)
            -- end
            -- --所有箭头去掉
            -- for i = 1, self.cookerMaxNum do
            --     self.arrowBtn[i].gameObject:SetActive(false)
            -- end
        end, true, false),
        AsyncUI.action(function()
            print("扩建失败")
        end, true, false)
    )
end

function ResaurentControllerLayer:OnLvUpBuildClick()
    self.lvUpBox:Show(true, self.resaurentInfo)
end

--角色下厨
function ResaurentControllerLayer:CookFood(idx, hid)
    if self.resaurentInfo == nil then
        return
    end

    local hidArr = {}
    for k, v in pairs(self.bathinfo.heros) do
        table.insert(hidArr, v.hid)
    end

    table.insert(hidArr, hid)
    GBIns:putHeroToBuild(
        hidArr,
        105,
        10501,
        AsyncUI.action(function()
            self:RefeshResaurentInfo()
        end, true, false),
        NOP
    )
end

--取消下厨
function ResaurentControllerLayer:CancelCookFood(idx, hid)
    local hidArr = {}
    for k, v in pairs(self.bathinfo.heros) do
        table.insert(hidArr, v.hid)
    end
    local heroId = nil
    for k, v in pairs(self.heros) do
        if v.idx == idx then
            heroId = v.hid
            break
        end
    end

    TableOneRemove(hidArr, heroId)

    if hid ~= nil then
        table.insert(hidArr, hid)
    end

    GBIns:putHeroToBuild(
        hidArr,
        105,
        10501,
        AsyncUI.action(function()
            --角色去大厅
            for k, v in pairs(self.heros) do
                if v.idx == idx then
                    self.heros[k]:ToWalk()
                end
            end

            self:RefeshResaurentInfo()
        end, true, false),
        NOP
    )
end

--刷新角色气泡坐标
function ResaurentControllerLayer:RefeshEmojPos()
    for k, v in pairs(self.heros) do
        if v ~= nil then
            v:SyncPos()
        end
    end
end

--刷新厨师和游客
function ResaurentControllerLayer:RefeshCookers(cookers)
    local hData = {}

    --上阵的角色
    if cookers ~= nil then
        for k, v in pairs(cookers) do
            hData["id_" .. v.hid] = v
        end
    end

    if table.length(hData) > 0 then
        for k, v in pairs(hData) do
            local isIn = false
            for k2, v2 in pairs(self.heros) do
                if tonumber(v2.hid) == tonumber(v.hid) then
                    isIn = true
                    --看是否是厨师
                    if v.isCooker then
                        --厨师去厨师位置
                        v2:ToCook(v.idx)
                    else
                        --不是厨师从厨师到大厅去
                        v2:ToWalk()
                    end

                    break
                end
            end
            if not isIn then
                local pr = ResaurentRole:New(v, self.moving_area, self.emojGo, self.UICam, self.BGCam)
                pr.gameObject.name = "hero_" .. v.hid
                self.heros[pr.gameObject.name] = pr
            end
        end
    else
        for k2, v2 in pairs(self.heros) do
            v2:ToWalk()
        end
    end

    --删除不在里面的角色
    for k,v in pairs(self.heros) do
        local isIn=false;
        for k2,v2 in pairs(hData) do
            if v2.hid==v.hid then
                isIn=true;
                break;
            end
        end
        if not isIn then
            self.heros[k]=nil;
            destroy(v.gameObject)
            -- self.heros[k]:ToWalk()
        end
    end
end

--领取便当
function ResaurentControllerLayer:OnGetFoodClick()
    if self.foodNum <= 0 then
        PopBox:ShowPopID(20208)
        return
    end

    GBIns:getBuildingReward(
        nil,
        105,
        10501,
        AsyncUI.action(function()
            self:RefeshResaurentInfo()
        end, true, false),
        NOP
    )

    -- GBIns:getFoodBoxRewards(
    --     self.resaurentInfo.rno,
    --     function(data)
    --         --刷新全局的厨房信息
    --         data.rno = self.resaurentInfo.rno
    --         GBIns:refeshRoomInfo(data)

    --         if data.bathinfo ~= nil then
    --             self.bathinfo = data.bathinfo
    --         end

    --         --刷新锅子状态
    --         self:RefeshResaurentInfo()
    --     end,
    --     function()
    --     end
    -- )
end

--刷新厨房信息
function ResaurentControllerLayer:RefeshResaurentInfo()
    self.resaurentInfo = GBIns:getBuildingByBid(105)
    self.bathinfo = self.resaurentInfo:getRoomByRid(10501)
    local buildCfg = NewBaseBuildConfig.instance():getCfgWithId(105)

    self.lvTxt.text = "Lv-" .. self.resaurentInfo.lv

    self.BuildingFunNow = NewBaseBuildConfig.instance():getFuncByLv(105, self.resaurentInfo.lv)
    self.cookerMaxNum = self.BuildingFunNow.heroes --最大厨师数量
    local buding_capacity = self.BuildingFunNow.buding_capacity
    local arr = string.split(buding_capacity, "|")
    self.guoMaxNum = tonumber(arr[1])

    local output_interval = self.BuildingFunNow.output_interval --每多少秒产生一个便当
    local maxFoodNum = tonumber(arr[2])
    self.maxFoodNum = maxFoodNum
    self.oneMax = tonumber(arr[2])

    --刷新厨师位置
    for i = 1, #self.CookerPos do
        self.CookerPos[i].gameObject:SetActive(false)
        self.CookerPos[i].gameObject2:SetActive(false)
    end

    for i = 1, self.cookerMaxNum do
        self.CookerPos[i].gameObject:SetActive(true)
    end

    for i = 1, self.cookerMaxNum do
        self.arrowBtn[i].gameObject:SetActive(true)
    end

    --厨师们
    local Cookers = {}
    for k, v in pairs(self.bathinfo.heros) do
        v.idx = tonumber(k)
        v.isCooker = true
        self.arrowBtn[v.idx].gameObject:SetActive(false)
        table.insert(Cookers, v)
    end

    self:RefeshCookers(Cookers)

    --一共产出了几个便当
    --刷新锅
    for i = 1, #self.guos do
        self.guos[i].gameObject:SetActive(false)
        self.guos[i].gameObject2:SetActive(false)
        self.guos[i].go_max:SetActive(false)
        self.guos[i].go_have:SetActive(false)
    end
    --刷新便当
    local nowRewCount = self.bathinfo.rew_count or 0
    self.foodNum = nowRewCount
    self:refreshBoxNum()
end

function ResaurentControllerLayer:refreshBoxNum()
    local left = self.foodNum
    for i = 1, self.guoMaxNum do
        self.guos[i].gameObject:SetActive(true)
        self.guos[i].gameObject2:SetActive(true)
        if left > 0 then
            local num = left
            if left > self.oneMax then
                num = self.oneMax
                left = left - self.oneMax
            else
                left = 0
            end
            self.guos[i].num.text = "<color=#FFFF00>" .. num .. "</color>"
        else
            self.guos[i].num.text = 0 --"<color=#FFFF00>0</color>/" .. self.oneMax
        end
    end
end
--[[ 
function ResaurentControllerLayer:CheckIsFull()
    self.foodNum = 0
    local output_interval = self.BuildingFunNow.output_interval --每多少秒产生一个便当
    local maxFoodNum = self.maxFoodNum
    for k, v in pairs(self.bathinfo) do
        local dt = 0
        --有结束时间的算结束时间
        if v["end"] ~= nil then
            dt = v["end"] - v["start"]
            if dt < 0 then
                dt = 0
            end
        else
            dt = GBIns:GetServerTime() - v["start"]
            if dt < 0 then
                dt = 0
            end
        end

        local foodNum = math.floor(dt / output_interval)

        if foodNum > maxFoodNum then
            foodNum = maxFoodNum
        end

        self.foodNum = self.foodNum + foodNum
    end

    --刷新便当
    for i = 1, self.guoMaxNum do
        local num = 0
        if maxFoodNum * i <= self.foodNum then
            self.guos[i].go_max:SetActive(true)
            num = maxFoodNum
        elseif maxFoodNum * (i - 1) < self.foodNum then
            self.guos[i].go_have:SetActive(true)
            num = self.foodNum - maxFoodNum * (i - 1)
        else
            num = 0
        end
        self.guos[i].num.text = "<color=#FFFF00>" .. num .. "</color>/" .. maxFoodNum
    end

    --全满了之后就不显示进度条
    if self.foodNum >= maxFoodNum * self.guoMaxNum then
        for i = 1, #self.CookerPos do
            if self.CookerPos[i].gameObject2.activeSelf then
                self.CookerPos[i].gameObject2:SetActive(false)
            end
        end
        return true
    end

    return false
end

--计算进度条
function ResaurentControllerLayer:CalcSlider()
    if self.BuildingFunNow == nil then
        return
    end

    if self:CheckIsFull() then
        return
    end

    self.foodNum = 0
    local output_interval = self.BuildingFunNow.output_interval --每多少秒产生一个便当
    local maxFoodNum = GConfig.foodbox_max --每个盒子的最大产量
    for k, v in pairs(self.bathinfo) do
        local idx = tonumber(k)

        local dt = 0
        --有结束时间的算结束时间
        if v["end"] ~= nil then
            dt = v["end"] - v["start"]
            if dt < 0 then
                dt = 0
            end
        else
            dt = GBIns:GetServerTime() - v["start"]
            if dt < 0 then
                dt = 0
            end
        end

        local foodNum = math.floor(dt / output_interval)
        self.foodNum = self.foodNum + foodNum

        if idx < 10 and idx > 0 and v.iscook then
            if not self.CookerPos[idx].gameObject2.activeSelf then
                self.CookerPos[idx].gameObject2:SetActive(true)
            end
            if foodNum >= maxFoodNum then
                self.CookerPos[idx].time.text = "00:00:00"
                self.CookerPos[idx].slider.fillAmount = 0
            else
                local mod = math.fmod(dt, output_interval) -- 取余数
                local tt = timestamp2Common(output_interval - mod)
                local hh = tt.hour
                local mm = tt.minute
                local ss = tt.second
                if hh < 10 then
                    hh = "0" .. hh
                end
                if mm < 10 then
                    mm = "0" .. mm
                end
                if ss < 10 then
                    ss = "0" .. ss
                end
                self.CookerPos[idx].time.text = os.date(hh .. ":" .. mm .. ":" .. ss)
                self.CookerPos[idx].slider.fillAmount = mod / output_interval
            end
        end
    end
end
]]
--刷新厨房
function ResaurentControllerLayer:GetResaurentInfo()
    GBIns:getBuildInfo(
        GBIns.id,
        105,
        AsyncUI.action(function(data)
            self.resaurentInfo = Building:New(data)

            self.bathinfo = self.resaurentInfo:getRoomByRid(10501)

            self:RefeshResaurentInfo()

            -- if not self.inBuildMgr:IsNeedBuild() then

            --厨师们
            local Cookers = {}

            for k, v in pairs(self.bathinfo.heros) do
                v.idx = tonumber(k)
                v.isCooker = true
                table.insert(Cookers, v)
                self.arrowBtn[v.idx].gameObject:SetActive(false)
            end

            --创建3个游客
            --查看自己的所有角色(除了厨师)
            local heroids = {}
            for k, hero in pairs(GBIns.heros) do
                local isIn = false
                for i = 1, #Cookers do
                    if tonumber(hero.hid) == tonumber(Cookers[i].hid) then
                        isIn = true
                        break
                    end
                end
                if not isIn then
                    table.insert(heroids, hero.hid)
                end
            end
            --打乱table
            randomTable(heroids)
            --将游客加进去
            local num = 3
            if num > #heroids then
                num = #heroids
            end
            for i = 1, num do
                local hero = {}
                local hInfo = GBIns:getHeroById(heroids[i])
                hero.time = 0
                hero.skin = hInfo.skin
                hero.hid = hInfo.hid
                hero.isCooker = false
                hero.idx = 1000

                table.insert(Cookers, hero)
            end

            self:RefeshCookers(Cookers)
            -- end
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end

--设置easytouch
function ResaurentControllerLayer:SetEasyTouch()
    EasyTouch.SetEnabled(true)

    self.easy_touchstart = Util.EasyTouchTouchStartCallback(handler(self, self.OnFingerDown))
    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart + self.easy_touchstart
end

--点击
function ResaurentControllerLayer:OnFingerDown(gesture)
    if gesture ~= nil then
        if gesture.pickedObject ~= nil then
            local go_name = gesture.pickedObject.name

            local pr = self.heros[go_name]
            if pr ~= nil then
                if pr.isCooker then
                    -- self.selectMgr:Show(true, pr.idx, true)
                    self:onHeroManagerClick()
                    pr:OnClick()
                else
                    pr:OnClick()
                end
            end
        end
    end
end

function ResaurentControllerLayer:onUpdate()
    self.updateTick = self.updateTick + 1
    if self.updateTick < 30 then
        return
    else
        self.updateTick = 0
    end
    local building = GBIns:getBuildingByBid(105)
    local room = building:getRoomByRid(10501)
    local heroNum = #room.heros
    if heroNum == 0 then
        return
    end
    local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(105, building.lv)
    local outPutItem = JSToItem(lvFuncCfg.output)
    local rewTime = room.rew_time or 0
    local capacity = self.oneMax * self.guoMaxNum

    local maxTime = rewTime + lvFuncCfg.output_interval * capacity / heroNum
    local now = GBIns:GetServerTime()
    local left1 = 0
    local left2 = maxTime - now
    self.foodNum = 0
    if left2 < 0 then
        left2 = 0
        left1 = 0
        if rewTime > 0 then
            self.foodNum = capacity
        end
    else
        local passTime = now - rewTime
        if passTime < 0 then
            passTime = 0
        end
        local rewardCounter = FloorNum(passTime / lvFuncCfg.output_interval) --奖励生产次数
        self.foodNum = rewardCounter * heroNum
        local nextTime = rewTime + lvFuncCfg.output_interval * (rewardCounter + 1)
        left1 = nextTime - now
    end
    self:refreshBoxNum()

    local rs1 = timestamp2Common(left1)
    local rs2 = timestamp2Common(left2)
    self.time1.text = formatNum(rs1.hour) .. ":" .. formatNum(rs1.minute) .. ":" .. formatNum(rs1.second)
    self.time2.text = formatNum(rs2.hour) .. ":" .. formatNum(rs2.minute) .. ":" .. formatNum(rs2.second)
    -- self:CalcSlider()
    --场景拖拽
    --[[

    if self.CanDrag then

        if UnityEngine.Input.GetMouseButtonDown(0) then
            --记录鼠标按下的位置
            self.movepos = self.center_node.localPosition*100 - UnityEngine.Input.mousePosition
        end


        --按下移动
        if UnityEngine.Input.GetMouseButton(0) then


            self:RefeshEmojPos();

            --记录鼠标按下的位置
            local p = UnityEngine.Input.mousePosition + self.movepos

            local screenwidth = UnityEngine.Screen.width
            local screenheight = UnityEngine.Screen.height

            local pct = screenwidth/screenheight
            local org_pct = pct;

            local num = 450

            local width = pct * 720;
            local tmp = (width - 1280)/2.0 * 1.38;
            num = 450 - tmp

            
            
            -- num = 450 - (UnityEngine.Screen.width - 1280)
            if p.x<-1 * num then
                p.x=-1 * num 
            end
            if p.x>num  then
                p.x=num 
            end
            self.center_node.localPosition = Vector3(p.x/100 , 0 , 0)
            
        end
    end

      ]]
end

function ResaurentControllerLayer:onDestroy()
end

function ResaurentControllerLayer:Show(bool)
    if bool then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function ResaurentControllerLayer:onBackBtnClick()
    self:Show(false)
    self:Close()
    self.onfinished()
    destroy(self.gameObject)
end
function ResaurentControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Close()
    destroy(self.gameObject)
    self.onAllfinish()
end

function ResaurentControllerLayer:Close()
    DD.UICam.enabled = true
    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart - self.easy_touchstart
end

--显示系统规则
function ResaurentControllerLayer:onRuleBtnClick()
    --[[
    local RuleBox = RuleBoxLayer:New(self.CVS, 15)
    RuleBox.gameObject.layer = 11
    ]]
    TutoInfoBox:ShowMultiTutoImg2({"kitchen1", "kitchen2", "kitchen3"}, nil)
end


AsyncUI.install(ResaurentControllerLayer, "ControllerLayer.ResaurentControllerLayer", 4, true)
return ResaurentControllerLayer

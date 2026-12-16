local AsyncUI = require("Utils.AsyncUI")
local BathroomControllerLayer = {}

BathroomControllerLayer.__index = BathroomControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local BaseBuildingDic = require "Config.BaseBuildingConfig"
local BuildItem = import(".Bathroom.BuildItem")

local BathSkinManager = import(".Bathroom.BathSkinManager")
local InBathManager = import(".Bathroom.InBathManager")

local BathGirlItem = import(".Bathroom.BathGirlItem")
local SelectBathHero = import(".Bathroom.SelectBathHero")
local ItemDic = require "Config.ItemDic"
local SoundUtil = import("Utils.SoundUtil")

function BathroomControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, BathroomControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = BathroomControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.BathroomControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function BathroomControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Bathroom/BathroomController",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function BathroomControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Bathroom",
        "BathroomController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            _go.transform:SetParent(parentTransform)
            
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
            copyBlackBorder(_go.transform);
            local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler( self, self.onDestroy))
        end, true, false)
    )

    self.lastBGM = SoundUtil.instance().curMusicName
    local ggc = import("Config/data/GameConfig")
    SoundUtil.instance():playBGM(ggc.bathroom_bgm)

    local backBtn =
        Util.FindChild(self.gameObject.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )
    local backHomeBtn =
        Util.FindChild(self.gameObject.transform, "backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    self.transform = self.gameObject.transform
    self.go_room = self.transform:Find("room").gameObject
    self.go_build = self.transform:Find("build").gameObject
    self.go_room:SetActive(false)
    self.go_build:SetActive(true)

    self.buildBg=self.transform:Find("build/bg"):GetComponent("Image")
    self.buildRoom=self.transform:Find("room/bg"):GetComponent("Image")

    --建筑
    self.tr_build = self.go_build.transform
    self.gotoBtn = self.tr_build:Find("btngoto"):GetComponent("JButton")
    self.gotoBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onGotoBtnClick()
        end, true, false)
    )
    self.builds = {}
    self.go_builditem = self.tr_build:Find("Builds/Mask/List/BuildItem").gameObject
    self.go_builditem:SetActive(false)
    self.selectedBuild = nil
    self.lvupBtn = self.tr_build:Find("btnlvup"):GetComponent("JButton")
    self.lvupBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onLvUpBtnClick()
        end, true, false)
    )
    self.lvupBtn.gameObject:SetActive(false)
    self.lvupBtnT = self.tr_build:Find("btnlvup/Text"):GetComponent("Text")
    self.buildNo = self.tr_build:Find("num"):GetComponent("Text")
    self.lvupBtnIcon = self.tr_build:Find("btnlvup/icon"):GetComponent("Image")
    self.lvupBtnNum = self.tr_build:Find("btnlvup/num"):GetComponent("Text")

    self:InitBuilding()

    --池子
    self.tr_room = self.go_room.transform
    self.exitBtn = self.tr_room:Find("exitBtn"):GetComponent("JButton")
    self.exitBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onExitBtnClick()
        end, true, false)
    )
    self.managerBtn = self.tr_room:Find("btnMgr"):GetComponent("JButton")
    self.managerBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:SetManagerBackBtn(true);
            self:onManagerBtnClick()
        end, true, false)
    )

    self.go_selectheros = self.tr_room:Find("heros").gameObject 


    --角色列表
    self.hidegirlsBtn = self.tr_room:Find("heros/cover"):GetComponent("JButton")
    self.hidegirlsBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onHideGirlClick()
        end, true, false)
    )
    self.go_selectbathhero = self.tr_room:Find("heros/List/Mask/grid/SelectBathHero").gameObject
    self.go_selectbathhero:SetActive(false)
    self.selectbathheros = {}
    self.notinpoolgirls = 0
    --水池里的角色
    self.bathgirlitems = {}
    self.selectIndex = 0
    --好感度
    self.HappyTex = self.tr_room:Find("ClickTimes/times"):GetComponent("Text")
    self.HappyNum = 0
    self.MaxHappyNum = 0
    --好感度表现池
    self.HappyPool = {}
    self.go_happy = self.tr_room:Find("AddHappy/AddPoint").gameObject
    self.go_happy:SetActive(false)
    self.tw_happy = {}

    self.ZengJia_eff= self.tr_room:Find("ZengJia_eff").gameObject;
    self.ZengJia_eff:SetActive(false)
    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform,"RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onRuleBtnClick()
    end, true, false));

    --skin
    self.BathSkinMgr=BathSkinManager:New(self.transform:Find("room/skin_manager").gameObject,self);
    --inbath
    self.InBathMgr=InBathManager:New(self.transform:Find("room/inbath_manager").gameObject,self);






    self:InitRoom()
    self:Show(true)

    return self

end



--显示系统规则
function BathroomControllerLayer:onRuleBtnClick()

    TutoInfoBox:ShowMultiTutoImg({46,47,48},nil);

end

function BathroomControllerLayer:StopHappyAnim(go)
    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(1.5):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                go:SetActive(false)
            end, true, false)
        )
    )
    table.insert(self.tw_happy, tw)
end

function BathroomControllerLayer:ShowHappyAnim(pos, point)
    for i = 1, #self.HappyPool do
        local hgo = self.HappyPool[i]
        if not hgo.activeSelf then
            hgo:SetActive(true)
            hgo.transform.position = pos
            hgo.transform:Find("root/add"):GetComponent("Text").text = "+" .. point
            self:StopHappyAnim(hgo)
            return
        end
    end

    --创建新的对象
    local _go = newObject(self.go_happy)
    _go:SetActive(true)
    _go.transform:SetParent(self.go_happy.transform.parent)
    _go.transform.position = pos
    _go.transform.localScale = Vector3(1, 1, 1)
    _go.transform:Find("root/add"):GetComponent("Text").text = "+" .. point
    self:StopHappyAnim(_go)
    table.insert(self.HappyPool, _go)
end

function BathroomControllerLayer:MakeGirlCancelBath(girl)
    PopTalkBox:ShowContent(
        10027,
        AsyncUI.action(function()
            self:cancelBathing(girl)
        end, true, false)
    )
end

function BathroomControllerLayer:cancelBathing(girl)
    GBIns:endBathing(
        self.selectedBuild.id,
        girl.Index,
        0,
        AsyncUI.action(function(obj)
            --播放好感度动画
            for i = 1, #self.bathgirlitems do
                local girl=self.bathgirlitems[i];
                if girl.Jid==obj.hid then
                    self:ShowHappyAnim(girl.transform.position,obj.favor);
                    self:RefeshRoom()
                    self:onManagerBtnClick()
                    print("快速出浴成功")

                    break;
                end
            end
        end, true, false),
        AsyncUI.action(function()
            self:RefeshRoom();
            self:onManagerBtnClick();
            print("取消洗澡失败")
        end, true, false)
    )
end

function BathroomControllerLayer:overBathing(girl)
    GBIns:endBathing(
        self.selectedBuild.id,
        girl.Index,
        girl.finishPriceNumNow,
        AsyncUI.action(function(obj)

            --播放好感度动画
            for i = 1, #self.bathgirlitems do
                local girl=self.bathgirlitems[i];
                if girl.Jid==obj.hid then

                    self:ShowHappyAnim(girl.transform.position,obj.favor);

                    self.ZengJia_eff:SetActive(false);
                    self.ZengJia_eff:SetActive(true);
                    if self.tw ~= nil then
                        self.tw:Kill()
                    end
                    self.tw = self.transform:DOScaleZ(1, 0):SetDelay(1.5):OnComplete(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                self:RefeshRoom()
                                self:onManagerBtnClick()
                                print("快速出浴成功")
                            end, true, false)
                        )
                    )

                    break;
                end
            end


        end, true, false),
        AsyncUI.action(function()
            self:RefeshRoom();
            self:onManagerBtnClick();
            print("快速出浴失败")
        end, true, false)
    )
end



function BathroomControllerLayer:MakeGirlInBath(girl)
    GBIns:heroBathing(
        girl.Jid,
        self.selectedBuild.id,
        self.selectIndex,
        AsyncUI.action(function()
            self:SetSelectherosBackBtn(false);
            self:RefeshRoom()

            self:RefeshBathTime()
            print("洗澡成功")
        end, true, false),
        AsyncUI.action(function()
            print("洗澡失败")
        end, true, false)
    )
end

--管理的返回快捷键
function BathroomControllerLayer:SetManagerBackBtn(b)
    if b then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:SetManagerBackBtn(false)
            self.InBathMgr:Show(false)
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end

--选人的返回快捷键
function BathroomControllerLayer:SetSelectherosBackBtn(b)
    if b then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:SetSelectherosBackBtn(false)
            self.go_selectheros:SetActive(false)
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--点击妹子拉出角色列表
function BathroomControllerLayer:onGirlClick(girl)
    self:SetSelectherosBackBtn(true);

    if self.notinpoolgirls<1 then
       PopBox:ShowPopID(20212)
       return      
    else
       self.go_selectheros:SetActive(true)
    end
  
    self.selectIndex = girl.Index
end
--点击妹子关闭角色列表
function BathroomControllerLayer:onHideGirlClick()
    self:SetSelectherosBackBtn(false);
    self.go_selectheros:SetActive(false)
end

--点击管理
function BathroomControllerLayer:onManagerBtnClick()
    self.go_selectheros:SetActive(false)
    self.InBathMgr:Show(true)
    self.managerBtn.gameObject:SetActive(false)
end




--扩建倒计时到了
function BathroomControllerLayer:FinishLvUp()
    local slot = {}
    local target = {}
    self:RefeshBuild()
end

--洗澡倒计时到了
function BathroomControllerLayer:FinishBath(girl)
    self:overBathing(girl)

end

--点击升级扩建
function BathroomControllerLayer:onLvUpBtnClick()
    local num = self.selectedBuild.buildPriceNum
    local name = ItemDic.instance():getItemCfgWithId(self.selectedBuild.buildPriceItem).name

    print(name)
    local num2 = 0

    local it = GBIns.items[tostring(self.selectedBuild.buildPriceItem)]
    if it ~= nil then
        num2 = it
    end
    if not GBIns:isItemEnough(self.selectedBuild.buildPriceItem, num) then
        do
            return
        end
    end

    local slot = {}
    local target = {}

    --扩建
    if self.selectedBuild.typeNow == 0 then
        local buildCond = self.selectedBuild.cfg["BuildingFun"][1].build_cond
        if buildCond ~= nil then
            local arr = string.split(buildCond, "|")
            local room = GBIns:getRoomWithBuildId(tonumber(arr[1]))
            if room and room.lv >= tonumber(arr[2]) then
                PopTalkBox:ShowContentWithIdAndItemifno4(
                    10035,
                    num,
                    name,
                    self.selectedBuild.title1.text,
                    "",
                    AsyncUI.action(function()
                        GBIns:newRoom(
                            AsyncUI.action(function()
                                self:RefeshBuild()
                                self:RefeshBuildTime()
                                self:SelectBuild(self.selectedBuild)
                                self.selectedBuild:MakeSelect(true)
                                -- print("扩建成功")
                            end, true, false),
                            AsyncUI.action(function()
                                -- print("扩建失败")
                            end, true, false)
                        )
                    end, true, false)
                )
            else
                local cfg = BaseBuildingDic.instance():getCfgWithId(arr[1])
                if cfg then
                    PopBox:ShowPopTex(string.format(GetUITransTex(10832), cfg.name, arr[2]))
                end
            end
        end
    end

    --升级
    if self.selectedBuild.typeNow == 1 then
        --池子里有人
        if self.selectedBuild.isHaveGirl then
            PopBox:ShowPopID(20141)

            do
                return
            end
        end

        PopTalkBox:ShowContentWithIdAndItemifno4(
            10036,
            num,
            name,
            self.selectedBuild.title1.text,
            "",
            AsyncUI.action(function()
                self.selectedBuild.Room:lvup(
                    AsyncUI.action(function()
                        self:RefeshBuild()
                        self:RefeshBuildTime()
                        self:SelectBuild(self.selectedBuild)
                        self.selectedBuild:MakeSelect(true)
                        print("扩建成功")
                    end, true, false),
                    AsyncUI.action(function()
                        print("扩建失败")
                    end, true, false)
                )
            end, true, false)
        )
    end
end

function  BathroomControllerLayer:ChangeBg(skin)
    local skinId=2001;
    if skin>0 then
        skinId=skin;
    end
    local img_name="bathBig"..skinId;
    loadSprite(self.buildBg, "eventbanner_"..img_name, img_name, "EventBanner")
    loadSprite(self.buildRoom, "eventbanner_"..img_name, img_name, "EventBanner")
    self.SkinNow=skinId;
end

--选择浴池
function BathroomControllerLayer:SelectBuild(bd)


    if bd.Room~= nil then
        --切换背景
        self:ChangeBg(bd.Room.skin)
    end



    self:UnSelectAllBuilds()
    self.selectedBuild = bd

    self.gotoBtn.gameObject:SetActive(false)
    if self.selectedBuild.typeNow ~= 2 then
        if self.selectedBuild.isMaxLv then
            self.lvupBtn.gameObject:SetActive(false)
        else
            self.lvupBtn.gameObject:SetActive(true) 
            if self.selectedBuild.typeNow == 0 then
                self.lvupBtnT.text = GetUITransTex(10336)
            end

            if self.selectedBuild.typeNow == 1 then
                self.lvupBtnT.text = GetUITransTex(10039)
            end

            local jo = ItemDic.instance():getItemCfgWithId(self.selectedBuild.buildPriceItem)
           
          
            local cfg = BaseBuildingDic.instance():getCfgWithId(self.selectedBuild.id-1)

           

            --local buildfun = BaseBuildingDic.instance():getCfgWithId(self.selectedBuild.buildPriceItem.BuildingFun)
            if jo then
                self.lvupBtnIcon.sprite = DD.SkillAtlas:get_Item(jo.icon)
            end
            self.lvupBtnNum.text = self.selectedBuild.buildPriceNum

            --不可以扩建
            if self.selectedBuild:CheckCanUnlock() == false then
                self.lvupBtn.gameObject:SetActive(false)
            
                local buildCond = self.selectedBuild.cfg["BuildingFun"][self.selectedBuild.id-102].build_cond
                
                    local arr = string.split(buildCond, "|")
              
                PopBox:ShowPopBathIDAddTex(20209,cfg.name,tostring(arr[2]))
            end
        end
        if self.selectedBuild.typeNow == 1 then
            self.gotoBtn.gameObject:SetActive(true)
        end
    end
end

--取消选中所有浴池
function BathroomControllerLayer:UnSelectAllBuilds()
    for i = 1, #self.builds do
        self.builds[i]:MakeSelect(false)
    end
    self.selectedBuild = nil
    self.lvupBtn.gameObject:SetActive(false)
end



--初始化澡堂
function BathroomControllerLayer:InitRoom()
    local HeroList = GBIns:getHeroList()

    --按好感度排序
    table.sort(HeroList, AsyncUI.action(function(a,b)
        return a.love_lv > b.love_lv
    end, true, false))

    --初始化选择角色
    for i = 1, #HeroList do
        local hero = HeroList[i]
        if hero.sex_int==1 then --排除男人
            
        else
            --创建新的对象
            local _go = newObject(self.go_selectbathhero)
            _go:SetActive(true)
            _go.transform:SetParent(self.go_selectbathhero.transform.parent)
            _go.transform.localPosition = Vector3(0, 0, 0)
            _go.transform.localScale = Vector3(1.47344, 1.47344, 1)
            local ibi = SelectBathHero:New(_go, self)
            ibi:SetItem(hero)
            table.insert(self.selectbathheros, ibi)
        end
    end

    --初始化
    self.InBathMgr:InitRoom();

    for i = 1, 8 do
        --创建新的对象
        local _go = self.tr_room:Find("girls/BathGirlItem" .. i).gameObject
        local bgi = BathGirlItem:New(_go, self)
        table.insert(self.bathgirlitems, bgi)
    end
end

--初始化建筑
function BathroomControllerLayer:InitBuilding()
    for i = 1, 3 do
        local v = BaseBuildingDic.instance():getCfgWithId(100 + i)
        if v.type == 1 then
            --创建新的对象
            local _go = newObject(self.go_builditem)
            _go:SetActive(true)
            _go.transform:SetParent(self.go_builditem.transform.parent)
            _go.transform.localPosition = Vector3(0, 0, 0)
            _go.transform.localScale = Vector3(1, 1, 1)
            local bd = BuildItem:New(_go, self)
            bd:SetItemNo(i)
            bd:SetItemId(v.id)
            bd:SetNull()
            table.insert(self.builds, bd)
        end
    end
end

--点击进入池子UI
function BathroomControllerLayer:onGotoBtnClick()
    
    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:onExitBtnClick()
    end, true, false));


    self.go_room:SetActive(true)
    self.go_build:SetActive(false)
    self:RefeshRoom()
end
--离开池子UI
function BathroomControllerLayer:onExitBtnClick()

    --删除一个返回键
    DD:DelOneBackBtn()

    self.go_room:SetActive(false)
    self.go_build:SetActive(true)
    self:UnSelectAllBuilds()
    self:RefeshBuild()
end

--刷新建筑
function BathroomControllerLayer:RefeshBuild()
    self.gotoBtn.gameObject:SetActive(false)

    local room_list = GBIns.room_list
    for i = 1, #room_list do
        local room = room_list[i]
        self.builds[i]:SetItem(room)
    end

    self.buildNo.text = "0" .. (#room_list) .. "/0" .. #self.builds


    --切换背景
    self:ChangeBg(room_list[1].skin)


    --刷新剩余时间
    self:RefeshBuildTime()
end

function BathroomControllerLayer:RefeshBuildTime()
    for i = 1, #self.builds do
        self.builds[i]:SetLeftTime()
    end
end

function BathroomControllerLayer:CheckIfInBath(jid)
    local room_list = GBIns.room_list
    for k, v in pairs(room_list) do
        local room = v
        for k2, v2 in pairs(room.bathinfo) do
            local jid_ = tonumber(v2.hid)
            if jid_ == jid then
                return true
            end
        end
    end

    return false
end

--刷新池子
function BathroomControllerLayer:RefeshRoom()

    self.go_selectheros:SetActive(false)
    self.InBathMgr:Show(false);
    self.managerBtn.gameObject:SetActive(true)

    local bathinfo = self.selectedBuild:GetBathinfo()

    --刷新格子
    for i = 1, #self.bathgirlitems do
        self.bathgirlitems[i].gameObject:SetActive(false)
    end

    --刷新格子上线
    for i = 1, self.selectedBuild:GetMaxBathRoomNum() do
        self.bathgirlitems[i].gameObject:SetActive(true)
        self.bathgirlitems[i]:SetItem(i, 0)
    end

    for k, v in pairs(bathinfo) do
        local bath = v
        local idx = tonumber(k)
        self.bathgirlitems[idx].gameObject:SetActive(true)
        local jid = tonumber(bath.hid)
        local ts = bath.start
        self.bathgirlitems[idx]:SetItem(idx, jid)
    end

    for i = 1, #self.bathgirlitems do
        if self.bathgirlitems[i].Jid == 0 then
            self.bathgirlitems[i]:SetArrow()
            break
        end
    end

    self.notinpoolgirls = #self.selectbathheros

    --刷新可以选择的角色
    for i = 1, #self.selectbathheros do
        self.selectbathheros[i].gameObject:SetActive(not self:CheckIfInBath(self.selectbathheros[i].Jid))
        if self:CheckIfInBath(self.selectbathheros[i].Jid)then
            self.notinpoolgirls  = self.notinpoolgirls-1
   
        end
        
    end

    --刷新
    self.InBathMgr:RefeshRoom();

    --同步服务器时间
    self:RefeshBathTime()

    --好感度次数
    self.HappyNum = GBIns.favor_click
    self.MaxHappyNum = math.floor(GBIns.lv * 0.4) + 10
    self.HappyTex.text = "<color=#F25B63>" .. self.HappyNum .. "</color>/" .. self.MaxHappyNum
end

function BathroomControllerLayer:RefeshBathTime()
    --刷新
    self.InBathMgr:RefeshBathTime();

end
function BathroomControllerLayer:StopEmojTime()
    for i = 1, #self.bathgirlitems do
        self.bathgirlitems[i]:StopAnim()
    end
end



function BathroomControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self.ZengJia_eff:SetActive(false);
        self.go_room:SetActive(false)
        self.go_build:SetActive(true)
        self:RefeshBuild()
    end
    if not (bool) then
        for i = 1, #self.tw_happy do
            self.tw_happy[i]:Kill()
        end
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onBackBtnClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function BathroomControllerLayer:onBackBtnClick()
    self:Show(false)
    self.onfinished()
    SoundUtil.instance():playBGM(self.lastBGM)
    destroy(self.gameObject)
end
function BathroomControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self.onAllfinish()
    SoundUtil.instance():playBGM(self.lastBGM)
end

function BathroomControllerLayer:onDestroy( )
    for i = 1, #self.tw_happy do
        self.tw_happy[i]:Kill()
    end
    if self.tw ~= nil then
        self.tw:Kill()
    end

end


AsyncUI.install(BathroomControllerLayer, "ControllerLayer.BathroomControllerLayer", 4, true)
return BathroomControllerLayer

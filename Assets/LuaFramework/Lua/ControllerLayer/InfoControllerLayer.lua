local AsyncUI = require("Utils.AsyncUI")
local InfoControllerLayer = {}

InfoControllerLayer.__index = InfoControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local SDKManager = require("Utils.SDKManager")
local TeamExpConfig = require "Config.TeamExpConfig"
local SystemNoteConfig = require "Config.SystemNoteConfig"
local UnitJoConfig = require "Config.UnitConfig"

local MenuTagItem = import(".MenuTag.MenuTagItem")
local EventDispatcher = require("Common.EventDispatcher")
local HandItem = import(".UserInfo.HandItem")
local BoardHeroItem = import(".UserInfo.BoardHeroItem")
local DesignListItem = import(".UserInfo.DesignListItem")
local PortraitConfig = require "Config.PortraitConfig"
local VoiceComponent = import("Common.VoiceComponent")
local JPAccountControllerLayer = import(".TwoStageBox.JPAccountControllerLayer")
local UIDorp = import(".UserInfo.UIDorp")
local ItemDic = require "Config.ItemDic"
local GameConfig = require "Config.GameConfig"
local LanSelectControllerLayer = require("ControllerLayer.LanSelectControllerLayer")

function InfoControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, InfoControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = InfoControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.InfoControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function InfoControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Info/BoardHeroItem",
        "UI/Info/DesignItem",
        "UI/Info/HandItem",
        "UI/Info/InfoController"
    }, oncomplete)
end

function InfoControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Info",
        "InfoController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end, true, false)
    )

    --Tag页
    self.MenuTags = {}
    for i = 1, 5 do
        local Tag = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform, "MenuTag_" .. i).gameObject)
        Tag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:MakeSelect(i)
            end, true, false)
        )
        table.insert(self.MenuTags, Tag)
    end
    
    --返回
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

    self.tr_Account = Util.FindChild(self.gameObject.transform, "Account")
    self.tr_Board = Util.FindChild(self.gameObject.transform, "Board")
    self.tr_Voice = Util.FindChild(self.gameObject.transform, "Voice")
    self.tr_Help = Util.FindChild(self.gameObject.transform, "Help")
    self.tr_Others = Util.FindChild(self.gameObject.transform, "Others")

    -- self.blur_bg = Util.FindChild(self.gameObject.transform, "leftBg"):GetComponent("Image")

    self.ChoseDesignBG = Util.FindChild(self.tr_Account, "designationbg").gameObject
    self.ChangeNameBG = Util.FindChild(self.tr_Account, "usernamebg").gameObject
    self.ChoseDesignBtn = Util.FindChild(self.tr_Account, "designation"):GetComponent("JButton")
    self.ChoseDesignBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnChoseDesignClick()
        end, true, false)
    )
    self.ChangeNameBtn = Util.FindChild(self.tr_Account, "username"):GetComponent("JButton")
    self.ChangeNameBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnChangeNameClick()
        end, true, false)
    )
    self.ChangiconBtn = Util.FindChild(self.tr_Account, "icon"):GetComponent("JButton")
    self.ChangiconBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnChangHandClick()
        end, true, false)
    )

    self.HandblankIcon = self.transform:Find("Account/icon/blank"):GetComponent("Image")
    self.HandIcon = self.transform:Find("Account/icon/handicon"):GetComponent("Image")
    self.btn_head = Util.FindChild(self.tr_Account, "btn_head"):GetComponent("JButton")
    self.btn_head:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnChangHandClick()
        end, true, false)
    )
    self.btn_headBlank = Util.FindChild(self.tr_Account, "btn_headBlank"):GetComponent("JButton")
    self.btn_headBlank:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnChangHandBlankClick()
        end, true, false)
    )

    self.btn_Copy = Util.FindChild(self.tr_Account, "copyBtn"):GetComponent("JButton")
    self.btn_Copy:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCopyClick()
        end, true, false)
    )

    self.tr_ChoseDesign = Util.FindChild(self.tr_Account, "ChoseDesign").gameObject
    self.tr_ChoseDesign:SetActive(false)
    self.tr_ChangeName = Util.FindChild(self.tr_Account, "ChangName").gameObject
    self.tr_ChangeName:SetActive(false)
    self.tr_Changicon = Util.FindChild(self.tr_Account, "Changicon").gameObject
    self.tr_Changicon:SetActive(false)
    self.tr_Changiconblank = Util.FindChild(self.tr_Account, "Changiconblank").gameObject
    self.tr_Changiconblank:SetActive(false)

    local table = {GetUITransTex(10111) ,GetUITransTex(10112), GetUITransTex(10113)}
    self.SortHand =
        UIDorp:New(
        self.tr_Changicon.transform:Find("UISort"),
        table,
        AsyncUI.action(function(_bi)
            self:OnSortHandClick(_bi.IndexNow)
        end, true, false)
    )

    self.SortHandBlank =
        UIDorp:New(
        self.tr_Changiconblank.transform:Find("UISort"),
        table,
        AsyncUI.action(function(_bi)
            self:OnSortHandClick(_bi.IndexNow)
        end, true, false)
    )

    self.DesignCofBtn = Util.FindChild(self.tr_ChoseDesign.transform, "confirmBtn"):GetComponent("JButton")
    self.DesignCofBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnDesignCofClick()
        end, true, false)
    )
    local designCancel = self.tr_ChoseDesign.transform:Find("bg"):GetComponent("JButton")
    if designCancel then
        designCancel:SetOnClickLuaCallback(AsyncUI.action(function()
            self.ChoseDesignBG:SetActive(true)
            self.designname.color = Color(255, 255, 255, 255)
            self.tr_ChoseDesign.gameObject:SetActive(false)
            if self.Spine ~= nil then
                self.Spine:SetActive(true)
            end

        end, true, false))
    end
    self.NameCofBtn = Util.FindChild(self.tr_ChangeName.transform, "confirmBtn"):GetComponent("JButton")
    self.NameCofBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnNameCofClick()
        end, true, false)
    )
    self.NameCancelBtn = Util.FindChild(self.tr_ChangeName.transform, "cancelBtn"):GetComponent("JButton")
    self.NameCancelBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnNameCancelClick()
        end, true, false)
    )

    local IconCofBtn = Util.FindChild(self.tr_Changicon.transform, "confirmBtn"):GetComponent("JButton")
    IconCofBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnHandCofClick()
        end, true, false)
    )

    self.IconBlankCofBtn = Util.FindChild(self.tr_Changiconblank.transform, "confirmBtn"):GetComponent("JButton")
    self.IconBlankCofBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnHandBlankCofClick()
        end, true, false)
    )

    self.BoardCofBtn = Util.FindChild(self.tr_Board, "confirmBtn"):GetComponent("JButton")
    self.BoardCofBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBoardCofClick()
        end, true, false)
    )

    self.chineseBtn = Util.FindChild(self.tr_Voice, "chineseBtn"):GetComponent("JButton")
    self.chineseBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnChineseClick()
        end, true, false)
    )
    self.japaneseBtn = Util.FindChild(self.tr_Voice, "JapaneseBtn"):GetComponent("JButton")
    self.japaneseBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnJapaneseClick()
        end, true, false)
    )

    self.tex_chinese_on = Util.FindChild(self.chineseBtn.transform, "title"):GetComponent("Text")
    self.tex_japanese_on = Util.FindChild(self.japaneseBtn.transform, "title"):GetComponent("Text")

    self.go_chinese_1 = Util.FindChild(self.chineseBtn.transform, "bg1").gameObject
    self.go_chinese_2 = Util.FindChild(self.chineseBtn.transform, "bg2").gameObject

    self.go_japanese_1 = Util.FindChild(self.japaneseBtn.transform, "bg1").gameObject
    self.go_japanese_2 = Util.FindChild(self.japaneseBtn.transform, "bg2").gameObject

    --问答反馈
    self.go_Faq = Util.FindChild(self.tr_Help, "FAQ").gameObject
    self.go_Faq:SetActive(false)
    self.go_Req = Util.FindChild(self.tr_Help, "Req").gameObject
    self.go_Req:SetActive(false)
    self.FaqBtn = Util.FindChild(self.tr_Help, "FAQbtn"):GetComponent("JButton")
    self.FaqBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnFaqBtnClick()
        end, true, false)
    )
    self.ReqBtn = Util.FindChild(self.tr_Help, "REQbtn"):GetComponent("JButton")

    self.go_ReqBtn = Util.FindChild(self.tr_Help, "REQbtn").gameObject

    self.ReqBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnReqBtnClick()
        end, true, false)
    )


    self.QQBtn = Util.FindChild(self.tr_Help, "QQBtn"):GetComponent("JButton")


    self.QQBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnQQBtnClick()
        end, true, false)
    )

    self.ReqCofBtn = Util.FindChild(self.go_Req.transform, "confirmBtn"):GetComponent("JButton")
    self.ReqCofBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnReqCofClick()
        end, true, false)
    )





    self.ques = Util.FindChild(self.go_Req.transform, "t1"):GetComponent("InputField")
    self.phonenum = Util.FindChild(self.go_Req.transform, "t2"):GetComponent("InputField")
    self.qqnum = Util.FindChild(self.go_Req.transform, "t3"):GetComponent("InputField")
    self.goReqContent = self.go_Req.transform:Find("content").gameObject
    self.goReqPhone = self.go_Req.transform:Find("phone").gameObject
    self.goReqQQ = self.go_Req.transform:Find("qq").gameObject

    self.faq_title = Util.FindChild(self.tr_Help, "info1"):GetComponent("Text")
    self.faq_content = Util.FindChild(self.tr_Help, "info2"):GetComponent("Text")

    --基础信息
    self.userid = Util.FindChild(self.tr_Account, "IDtex"):GetComponent("Text")
    self.lv = Util.FindChild(self.tr_Account, "Lv"):GetComponent("Text")
    self.exptex = Util.FindChild(self.tr_Account, "num"):GetComponent("Text")
    self.expcover = Util.FindChild(self.tr_Account, "expcoverbg"):GetComponent("Image")
    self.username = Util.FindChild(self.tr_Account, "usernametex"):GetComponent("Text")
    self.heroname = Util.FindChild(self.tr_Account, "name"):GetComponent("Text")
    self.designname = Util.FindChild(self.tr_Account, "designationt"):GetComponent("Text")

    self.namenow = Util.FindChild(self.tr_ChangeName.transform, "namenow"):GetComponent("Text")
    self.changename = Util.FindChild(self.tr_ChangeName.transform, "changename"):GetComponent("InputField")


    self.go_selectLanBtn = Util.FindChild(self.tr_Others.transform, "selectLanBtn").gameObject
    self.go_selectLanBtn:SetActive(false)
    if isENChannel() then
            --欧美适配
    
        if getCurrentLan() == "Thai" then
            self.tr_des = Util.FindChild(self.tr_Account, "designation"):GetComponent("RectTransform")
            self.rect_desname = Util.FindChild(self.tr_Account, "designationt"):GetComponent("RectTransform")
            self.rect_desname.sizeDelta = Vector2(160,40)
            self.tr_point1 = self.tr_des:Find("designationbg/point")
            self.tr_point2 = self.tr_des:Find("designationbg/point2")
            self.tr_point1.transform.localPosition = Vector3(82.5,4.8,0)
            self.tr_point2.transform.localPosition = Vector3(-98.2,4.8,0)
            self.th_change =  self.changename.transform:Find("namechange"):GetComponent("RectTransform")
            self.th_change.sizeDelta = Vector2(313.9,45)
            self.tr_des.sizeDelta = Vector2(160,40)
            
        end
        self.go_selectLanBtn:SetActive(true)
        self.selectLanBtn = Util.FindChild(self.tr_Others.transform, "selectLanBtn"):GetComponent("JButton")
        self.selectLanBtn:SetOnClickLuaCallback(
            AsyncUI.action(function ()
                self:onSelectLanBtnClick()
            end, true, false)
        )
    end
 
    self.logoutBtn = Util.FindChild(self.tr_Others.transform, "OutBtn"):GetComponent("JButton")
    self.logoutBtn:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnLogoutClick()
        end, true, false)
    )


    local trs = {}
    trs.sl_all = Util.FindChild(self.tr_Voice.transform, "Slider0"):GetComponent("Slider")
    trs.sl_bgm = Util.FindChild(self.tr_Voice.transform, "Slider1"):GetComponent("Slider")
    trs.sl_se = Util.FindChild(self.tr_Voice.transform, "Slider2"):GetComponent("Slider")
    trs.sl_cv = Util.FindChild(self.tr_Voice.transform, "Slider3"):GetComponent("Slider")

    trs.tx_all = Util.FindChild(trs.sl_all.transform, "num"):GetComponent("Text")
    trs.tx_bgm = Util.FindChild(trs.sl_bgm.transform, "num"):GetComponent("Text")
    trs.tx_se = Util.FindChild(trs.sl_se.transform, "num"):GetComponent("Text")
    trs.tx_cv = Util.FindChild(trs.sl_cv.transform, "num"):GetComponent("Text")
--  英文版适配
    if isENChannel() then
        self.sl_all_t = self.tr_Voice:Find("bg/Slider0/t")
        self.sl_all_t.transform.localPosition = Vector3(self.sl_all_t.transform.localPosition.x,self.sl_all_t.transform.localPosition.y+17.7,self.sl_all_t.transform.localPosition.z)  
    end

    self.voiceComponent = VoiceComponent:New(trs)

    self.CDK = Util.FindChild(self.tr_Others.transform, "CDK"):GetComponent("InputField")
    self.btn_CDK = Util.FindChild(self.tr_Others.transform, "SDKBtn"):GetComponent("JButton")
    self.btn_CDK:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCDKClick()
        end, true, false)
    )

    self.btn_info = Util.FindChild(self.tr_Others.transform, "GonggaoBtn"):GetComponent("JButton")
    self.btn_info:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnInfoClick()
        end, true, false)
    )

    self.btn_download = Util.FindChild(self.tr_Others.transform, "DownloadBtn"):GetComponent("JButton")
    self.btn_download:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnDownloadClick()
        end, true, false)
    )

    --韩国绑定账号
    self.btn_link = Util.FindChild(self.tr_Others.transform, "KR/LinkBtn"):GetComponent("JButton")
    self.btn_link:SetOnClickLuaCallback(
        AsyncUI.action(function()
            --GBLua:isGuest()  --判断是不是游客，  
            --SDK绑定账号弹出
            if not UnityEngine.Application.isEditor then
                --NativeCenter.Instance:BindUser() --绑定账号 
                SDKManager.instance():bindUser()
            end
        end, true, false)
    )

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))


    --登出
    self.onlogoutsuccess = EventDispatcher.instance():addEvent("OnLogoutSuccess", handler(self, self.OnLogoutSuccess))  --监听绑定成功信息
    
    self.onbindsuccess = EventDispatcher.instance():addEvent("OnBindUserSuccess", handler(self, self.OnBindUserSuccess))  --监听绑定成功信息
    --韩国推送
    self.isSelect1=UnityEngine.PlayerPrefs.GetInt("LocalNotiEnable", 0);--获取当前设置本地
    self.go_select1=self.tr_Others.transform:Find("KR/Toggle1/Background/Checkmark").gameObject;
    self.go_select1:SetActive(self.isSelect1==1);
    local btnSelect1=self.tr_Others.transform:Find("KR/Toggle1"):GetComponent("JButton");
    
    btnSelect1:SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.isSelect1==0 then
                self.isSelect1=1;
            else
                self.isSelect1=0;
                --夜间也关闭
                self.isSelect2=0;
                self.go_select2:SetActive(self.isSelect2==1);
                SDKManager:setNightLocalNotificationEnable(self.isSelect2) --设置夜间本地推送是否可用
            end
            self.go_select1:SetActive(self.isSelect1==1);
            SDKManager:setLocalNotificationEnable(self.isSelect1)  --设置本地推送是否可用 
        end, true, false)
    )
    
    local btnFrameRate = self.tr_Others.transform:Find("frameToggle"):GetComponent("JButton")
    local go_frameSelect = btnFrameRate.transform:Find("Background/Checkmark").gameObject
    local highFR = UnityEngine.PlayerPrefs.GetInt("framerate_60", 0)
    go_frameSelect:SetActive(highFR ~= 0)
    btnFrameRate:SetOnClickLuaCallback(
        AsyncUI.action(function()
            local nowHighFR = UnityEngine.PlayerPrefs.GetInt("framerate_60", 0)
            nowHighFR = (nowHighFR + 1)% 2
            UnityEngine.PlayerPrefs.SetInt("framerate_60", nowHighFR)
            go_frameSelect:SetActive(nowHighFR ~= 0)
            if nowHighFR == 0 then
                UnityEngine.Application.targetFrameRate = 30;
            else
                UnityEngine.Application.targetFrameRate = 60;
            end
        end, true, false)
    )


    --地铁模式按钮
    self.ditieBtn =self.tr_Others.transform:Find("Ditie")
    self.ditieBtn:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ( _jb )
        self:OnDitieClick()
    end, true, false));
    self.go_selectDitie=self.tr_Others.transform:Find("Ditie/Background/Checkmark").gameObject;
    self.isSelectDitie = UnityEngine.PlayerPrefs.GetInt("Ditie", 0);
    if isBiliBiliChannel() then
        self.ditieBtn.gameObject:SetActive(true);
    else
        self.ditieBtn.gameObject:SetActive(false);
        self.isSelectDitie =0;
    end
    self:CheckDitie();



    self.isSelect2=UnityEngine.PlayerPrefs.GetInt("NightLocalNotiEnable", 0);--获取当前夜间本地推送
    self.go_select2=self.tr_Others.transform:Find("KR/Toggle2/Background/Checkmark").gameObject;
    self.go_select2:SetActive(self.isSelect2==1);
    local btnSelect2=self.tr_Others.transform:Find("KR/Toggle2"):GetComponent("JButton");
    btnSelect2:SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.isSelect2==0 then
                self.isSelect2=1;
                --白天推送也打开
                self.isSelect1=1;
                self.go_select1:SetActive(self.isSelect1==1);
                SDKManager:setLocalNotificationEnable(self.isSelect1)  --设置本地推送是否可用 
            else
                self.isSelect2=0;
            end
            self.go_select2:SetActive(self.isSelect2==1);
            SDKManager:setNightLocalNotificationEnable(self.isSelect2) --设置夜间本地推送是否可用
        end, true, false)
    )



    self.HeroItems = {}
    self.tr_HeroRoot = Util.FindChild(self.transform, "HeroList")
    LuaResManager:loadRes(
        "Info",
        "BoardHeroItem",
        AsyncUI.action(function(_prefab)
            self.Hero_Item = newObject(_prefab)
        end, true, false)
    )
    self.Hero_Item.transform:SetParent(self.tr_HeroRoot.transform)
    self.Hero_Item:SetActive(false)

    self.HandItems = {}
    self.tr_HandRoot = Util.FindChild(self.transform, "HandList")
    LuaResManager:loadRes(
        "Info",
        "HandItem",
        AsyncUI.action(function(_prefab)
            self.Hand_Item = newObject(_prefab)
        end, true, false)
    )
    self.Hand_Item.transform:SetParent(self.tr_HandRoot.transform)
    self.Hand_Item:SetActive(false)

    self.HandBlankItems = {}
    self.tr_HandBlankRoot = Util.FindChild(self.transform, "HandBlankList")

    self.Hand_Item.transform:SetParent(self.tr_HandRoot.transform)
    self.Hand_Item:SetActive(false)

    self.DesignItems = {}
    self.tr_DesignRoot = Util.FindChild(self.transform, "DesignList")
    LuaResManager:loadRes(
        "Info",
        "DesignItem",
        AsyncUI.action(function(_prefab)
            self.Design_Item = newObject(_prefab)
        end, true, false)
    )
    self.Design_Item.transform:SetParent(self.tr_DesignRoot.transform)
    self.Design_Item:SetActive(false)

    --JP
    local goJp = self.tr_Others:Find("JP").gameObject
    local goKr = self.tr_Others:Find("KR").gameObject
    if isBiliBiliChannel() then
        goJp:SetActive(false)
        goKr:SetActive(true)
    else
        goJp:SetActive(true)
        goKr:SetActive(false)
        local btnJp = goJp.transform:Find("JPAccountBtn"):GetComponent("JButton")
        btnJp:SetOnClickLuaCallback(handler(self, self.onJPClick))
        self.chineseBtn.gameObject:SetActive(false)
        self.japaneseBtn.gameObject:SetActive(false)
    end

    if true then
        self.chineseBtn.gameObject:SetActive(false)
        self.japaneseBtn.gameObject:SetActive(false)
    end

    

    --ScrollView表
    self.ShowList_Hero = {}
    self.ShowList_Hand = {}
    self.ShowList_HandBlank = {}
    self.ShowList_Design = {}
    self.SCView_Hero = self.tr_HeroRoot:GetComponent("SuperScrollViewController")
    self.SCView_Hand = self.tr_HandRoot:GetComponent("SuperScrollViewController")
    self.SCView_HandBlank = self.tr_HandBlankRoot:GetComponent("SuperScrollViewController")
    self.SCView_Design = self.tr_DesignRoot:GetComponent("SuperScrollViewController")


    self.BtnInfo = self.transform:Find("title/RuleBtn")
    self.BtnInfo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnRuleClick()
        end, true, false)
    )


    self.tr_Help:Find("bot").gameObject:SetActive(not IsChinaTest);
    self.tr_Help:Find("REQbtn").gameObject:SetActive(not IsChinaTest);
    self.tr_Help:Find("QQBtn").gameObject:SetActive(not IsChinaTest);
    self.tr_Others:Find("SDKBtn").gameObject:SetActive(not IsChinaTest);
    self.tr_Others:Find("CDK").gameObject:SetActive(not IsChinaTest);
    self.tr_Others:Find("Image").gameObject:SetActive(not IsChinaTest);

    --self.tr_Others:Find("JP").gameObject:SetActive(not IsChinaTest);

    
    local platform = Util.GetRunningPlatform()
    if platform == "IOS" and IS_REVIEW == true then
    --if false then
        self.CDK.gameObject:SetActive(false)
        Util.FindChild(self.tr_Others.transform, "SDKBtn").gameObject:SetActive(false)
        self.tr_Others.transform:Find("Image").gameObject:SetActive(false)
    end


    
    if isHideQQ() then
        self.QQBtn.gameObject:SetActive(false);
        self.ReqBtn.gameObject:SetActive(false);
        self.tr_Help:Find("bot").gameObject:SetActive(false);
    end

    if isJPChannel() then
        self.tr_Help:Find("bot").gameObject:SetActive(true);
        self.tr_Help:Find("REQbtn").gameObject:SetActive(true);
        self.tr_Help:Find("QQBtn").gameObject:SetActive(true);
    end
    if isENChannel() then
        self.tr_Help:Find("bot").gameObject:SetActive(true);
    end

    --数据继承先关掉
    self.tr_Others:Find("JP").gameObject:SetActive(false);
    

    self:Show(true)

    return self

end

function InfoControllerLayer:onSelectLanBtnClick(  )
    return AsyncUI.run(function()
    AsyncUI.new(LanSelectControllerLayer, self.transform, AsyncUI.action(function ()
    end, true, false))

    end)
end

function InfoControllerLayer:CheckDitie()
    if isBiliBiliChannel() then
        self.go_selectDitie:SetActive(self.isSelectDitie==1);

        --[[
        if self.Spine~= nil then
            if self.isSelectDitie==1 then
                self.Spine.Skeleton:SetColor(Color(0,0,0,1));
            else
                self.Spine.Skeleton:SetColor(Color(1,1,1,1));
            end
        end
        ]]

    end
end

function InfoControllerLayer:OnDitieClick()
    if self.isSelectDitie==1 then
        self.isSelectDitie=0;
    else
        self.isSelectDitie=1;
    end
    UnityEngine.PlayerPrefs.SetInt("Ditie", self.isSelectDitie)
    self:CheckDitie();
end


function InfoControllerLayer:OnBindUserSuccess()
    PopBox:ShowPopTex(GetUITransTex(10774));
end

function InfoControllerLayer:OnRuleClick()

    TutoInfoBox:ShowMultiTutoImg({1,2,3,4},nil);
end


function InfoControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self:LoadSetting()
        self.voiceComponent:LoadSetting()
        self:SetBasicsInfo()
        self:RefeshBoardHero()
        self:SetLanguage()

        self:MakeSelect(1)

        self.faq_title.text = SystemNoteConfig.instance():getCfgWithId(4).interface_name
        self.faq_content.text = SystemNoteConfig.instance():getCfgWithId(4).desc
    else
        self.voiceComponent:SaveSetting()
        self:UnLoadHeroFg()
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

function InfoControllerLayer:SaveSetting()
    -- self.MenuTags = {};
    -- self.HeroItems = {};
    -- self.DesignItems = {};
end

function InfoControllerLayer:LoadSetting()
    -- self.MenuTags = {};
    -- self.HeroItems = {};
    -- self.DesignItems = {};
end

function InfoControllerLayer:SetBasicsInfo()
    -- if self.blur_bg.gameObject.activeSelf then
    --     self.blur_bg.gameObject:SetActive(false)
    -- end

    self.userid.text = GBIns.id
    self.lv.text = "LV." .. GBIns.lv
    self.heroname.text = GBIns.nickname
    self.username.text = GBIns.nickname

    if GBIns.exp == 0 or GBIns.exp == nil then
        self.expcover.fillAmount = 0
        self.exptex.text = 0 .. "/" .. TeamExpConfig.instance():getCfgWithId(GBIns.lv).exp
    else
        local expPer = GBIns.exp / TeamExpConfig.instance():getCfgWithId(GBIns.lv).exp
        self.expcover.fillAmount = expPer
        self.exptex.text = math.floor(GBIns.exp) .. "/" .. TeamExpConfig.instance():getCfgWithId(GBIns.lv).exp
    end
end

--Tag页切换
function InfoControllerLayer:MakeSelect(index)
    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end
    self.MenuTags[index]:MakeSelected(true)

    self.tr_ChangeName.gameObject:SetActive(false)
    self.tr_ChoseDesign.gameObject:SetActive(false)
    self.tr_Changicon.gameObject:SetActive(false)
    self.tr_Account.gameObject:SetActive(false)
    self.tr_Board.gameObject:SetActive(false)
    self.tr_Voice.gameObject:SetActive(false)
    self.tr_Help.gameObject:SetActive(false)
    self.tr_Others.gameObject:SetActive(false)
    self.ChangeNameBG:SetActive(true)
    self.ChoseDesignBG:SetActive(true)
    self.designname.color = Color(255, 255, 255, 255)
    self.go_Faq:SetActive(false)
    self.go_Req:SetActive(false)

    if self.Spine ~= nil then
        self.Spine:SetActive(true)
    end
    -- if self.blur_bg.gameObject.activeSelf then
    --     self.blur_bg.gameObject:SetActive(false)
    -- end

    if index == 1 then
        --战队
        self.tr_Account.gameObject:SetActive(true)
        self:RefeshHand()
        self:RefeshHandBlank()
        self:RefeshDesign()
        self:RefeshBoardHero()

        self.SortHand:SetSelf()
        self.SortHandBlank:SetSelf()
    elseif index == 2 then
        --看板
        self.tr_Board.gameObject:SetActive(true)
        self:RefeshBoardHero()
    elseif index == 3 then
        --声音
        self.tr_Voice.gameObject:SetActive(true)
    elseif index == 4 then
        --帮助
        self.tr_Help.gameObject:SetActive(true)
        if not isBiliBiliChannel() then 
            self:OnFaqBtnClick()
        end
    elseif index == 5 then
        --其他
        self.tr_Others.gameObject:SetActive(true)
    end
end

function InfoControllerLayer:onBackBtnClick()
    self.tr_Board=nil;
    self:Show(false)
    self.tr_Board=nil;
    destroy(self.gameObject)
    self:onfinished()
end

function InfoControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self.tr_Board=nil;
    self:Show(false)
    self.tr_Board=nil;
    destroy(self.gameObject)
    self:onAllfinish()
end

function InfoControllerLayer:OnLogoutClick()

    DD:HideAllPopBox();

    if isBiliBili() or isCnChannel() then
    --if isBiliBili() then
        if not UnityEngine.Application.isEditor then
            IsNeedAutoClickLogin=true;
            if isBiliBili()  then
                SDKManager.instance():Logout() --登出
            else
                EventDispatcher.instance():dispatchEvent("OnLogoutSuccess")
                if isCnChannel() then
                    coroutine.start(AsyncUI.action(function()
                        if not AsyncUI.wait(2) then return end
                        --UnityEngine.Debug.Log('WWWW');
                        --self.aiguild_cor = nil;
                        SDKManager.instance():Logout() --登出
                    end, true, false));
                    
                end
            end
            
            
        else
            EventDispatcher.instance():dispatchEvent("OnLogoutSuccess")
            self:OnLogoutSuccess();
        end
    else
        EventDispatcher.instance():dispatchEvent("OnLogoutSuccess")
        self:OnLogoutSuccess();
    end


end

--sdk登出监听
function InfoControllerLayer:OnLogoutSuccess()
    --[[
    GBIns:logout(
        function()
            SwitchToScene("LoginScene")
        end,
        function()
        end
    )
    ]]
    --EventDispatcher.instance():dispatchEvent("OnLogoutSuccess")
end


function InfoControllerLayer:AfterLogoutCallBack()
    -- if (code == Constants.ERROR_CODE_SUCCESS)
    -- 	    {
    -- 		    //登出成功
    -- 		    Show(false);
    -- 		    GB.LogError("Success Logout!");
    -- 		    GB.LockUI = false;
    -- 		    GB.GoToTitle();
    -- 			GHome.GetInstance().ShowFloatIcon(false, GHome.FloatIconPosition.LeftMiddle);
    -- 	    }
    -- 		else
    -- 	    {
    -- 		    GB.LogError("Fail Logout!");
    -- 		    GB.LockUI = false;
    -- 	    }
end

---------------------------------------------------------------------------头像部分
---------------------------------------------------------------------------头像部分
---------------------------------------------------------------------------头像部分
--点击改变头像
function InfoControllerLayer:OnChangHandClick()
    -- if not (self.blur_bg.gameObject.activeSelf) then
    --     self.blur_bg.gameObject:SetActive(true)
    -- end

    if self.Spine ~= nil then
        self.Spine:SetActive(false)
    end

    self.tr_ChangeName.gameObject:SetActive(false)
    self.tr_ChoseDesign.gameObject:SetActive(false)
    self.tr_Changicon.gameObject:SetActive(true)
    self.tr_Changiconblank.gameObject:SetActive(false)

    self.ChangeNameBG:SetActive(true)
    self.ChoseDesignBG:SetActive(true)
    self.username.fontSize = 20
    self.designname.color = Color(255, 255, 255, 255)

    -- self:RefeshHand()
end
--刷新头像
function InfoControllerLayer:RefeshHand()
    --获取当前头像
    self.HandID = GBIns.head
    self.HandNowID = self.HandID
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    if questJo then
        self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
        self.HandIcon:SetNativeSize()
    end

    self:GetHeroList()

    self.SCView_Hand:NewScroll(
        self.Hand_Item,
        #self.ShowListHand,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshHand(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

--刷新单个头像
function InfoControllerLayer:OnRefeshHand(_transform, ID)
    local hi = nil
    for k, v in pairs(self.HandItems) do
        if v.transform == _transform then
            hi = v
            v:refreshMe(self.ShowListHand[ID])
            break
        end
    end

    if hi == nil then
        hi =
            HandItem:SetItem(
            _transform,
            self.ShowListHand[ID],
            AsyncUI.action(function(_hi)
                self:OnHandItemCkick(_hi)
            end, true, false)
        )
        table.insert(self.HandItems, hi)
    end

    -- if self.HandNowID == nil then
    if hi.HandID == self.HandNowID then
        self.HandNow = hi
        hi:MakeSelect(true)
    end
    -- end
end
--从表里拿头像
function InfoControllerLayer:GetHeroList()
    self.ShowListHand = {}

    local Hands = PortraitConfig.instance().cfgs
    local SHowList = {}
    for k, v in pairs(Hands) do
        if v.type == 7 then
            table.insert(self.ShowListHand, v)
        end
    end

    table.sort(
        self.ShowListHand,
        AsyncUI.action(function(a, b)
            local havea = a.id
            local haveb = b.id

            if GBIns:getPortraitWithId(a.id) then
                havea = 100000 - havea
            end

            if GBIns:getPortraitWithId(b.id) then
                haveb = 100000 - haveb
            end

            return havea > haveb
        end, true, false)
    )
end

--点击头像
function InfoControllerLayer:OnHandItemCkick(_hi)
    --切换头像
    if self.HandNow ~= nil then
        self.HandNow:MakeSelect(false)
    end
    self.HandNow = _hi
    self.HandNowID = _hi.HandID
    self.HandNow:MakeSelect(true)
end

--确认切换头像
function InfoControllerLayer:OnHandCofClick()
    if self.Spine ~= nil then
        self.Spine:SetActive(false)
    end

    --发送切换头像
    GBIns:resetHead(
        self.HandNowID,
        AsyncUI.action(function()
            -- self.blur_bg.gameObject:SetActive(false)
            self.tr_Changicon.gameObject:SetActive(false)
            if self.Spine ~= nil then
                self.Spine:SetActive(true)
            end

            self.HandID = self.HandNowID
            local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
            self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]
            self.HandIcon:SetNativeSize()
        end, true, false),
        AsyncUI.action(function(msg)
        end, true, false)
    )
end

function InfoControllerLayer:OnSortHandClick(index)
    local List = {}
    local bool = false
    if self.tr_Changicon.activeSelf then
        self:GetHeroList()
        if index ~= 1 then
            for i, v in ipairs(self.ShowListHand) do
                local Quset = GBIns:getPortraitWithId(v.id)
                --达成
                if Quset ~= nil and index == 2 then
                    --未达成
                    table.insert(List, v)
                elseif Quset == nil and index == 3 then
                    table.insert(List, v)
                end
            end
        end
        if index ~= 3 then
            bool = #List == 0
        end
        self.ShowListHand = (bool and {self.ShowListHand} or {List})[1]
        self.SCView_Hand:ContinueScroll(#self.ShowListHand)
    else
        self:GetHandBlankList()
        if index ~= 1 then
            for i, v in ipairs(self.ShowListHandBlank) do
                local Quset = GBIns:getPortraitWithId(v.id)
                --达成
                if Quset ~= nil and index == 2 then
                    --未达成
                    table.insert(List, v)
                elseif Quset == nil and index == 3 then
                    table.insert(List, v)
                end
            end
        end
        if index ~= 3 then
            bool = #List == 0
        end
        self.ShowListHandBlank = (bool and {self.ShowListHandBlank} or {List})[1]
        self.SCView_HandBlank:ContinueScroll(#self.ShowListHandBlank)
    end
end

---------------------------------------------------------------------------头像框部分
---------------------------------------------------------------------------头像框部分
---------------------------------------------------------------------------头像框部分
--点击改变头像框
function InfoControllerLayer:OnChangHandBlankClick()
    -- if not (self.blur_bg.gameObject.activeSelf) then
    --     self.blur_bg.gameObject:SetActive(true)
    -- end

    if self.Spine ~= nil then
        self.Spine:SetActive(false)
    end

    self.tr_ChangeName.gameObject:SetActive(false)
    self.tr_ChoseDesign.gameObject:SetActive(false)
    self.tr_Changicon.gameObject:SetActive(false)
    self.tr_Changiconblank.gameObject:SetActive(true)

    self.ChangeNameBG:SetActive(true)
    self.ChoseDesignBG:SetActive(true)
    self.username.fontSize = 20
    self.designname.color = Color(255, 255, 255, 255)

    -- self:RefeshHandBlank()
end
--刷新头像框
function InfoControllerLayer:RefeshHandBlank()
    self:GetHandBlankList()

    self.SCView_HandBlank:NewScroll(
        self.Hand_Item,
        #self.ShowListHandBlank,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshHandBlank(Tr_item, _ItemId + 1)
        end, true, false)
    )

    --获取当前头像框
    self.HandBlankID = GBIns.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
end

--刷新单个头像框
function InfoControllerLayer:OnRefeshHandBlank(_transform, ID)
    local hi = nil
    for k, v in pairs(self.HandBlankItems) do
        if v.transform == _transform then
            hi = v:refreshMe(self.ShowListHandBlank[ID])
            break
        end
    end

    if hi == nil then
        hi =
            HandItem:SetItem(
            _transform,
            self.ShowListHandBlank[ID],
            AsyncUI.action(function(_hi)
                self:OnHandBlankItemCkick(_hi)
            end, true, false)
        )
        table.insert(self.HandBlankItems, hi)
    end

    if hi.HandID == self.HandBlankID then
        hi:MakeSelect(true)
    end
end

--从表里拿头像框
function InfoControllerLayer:GetHandBlankList()
    self.ShowListHandBlank = {}

    local Hands = PortraitConfig.instance().cfgs

    for k, v in pairs(Hands) do
        if v.type == 11 then
            table.insert(self.ShowListHandBlank, v)
        end
    end

    table.sort(
        self.ShowListHandBlank,
        AsyncUI.action(function(a, b)
            local havea = a.id
            local haveb = b.id

            if GBIns:getPortraitWithId(a.id) then
                havea = 100000 - havea
            end

            if GBIns:getPortraitWithId(b.id) then
                haveb = 100000 - haveb
            end

            return havea > haveb
        end, true, false)
    )
end

--点击头像框
function InfoControllerLayer:OnHandBlankItemCkick(_hi)
    --切换头像框
    if self.HandBlankNow ~= nil then
        self.HandBlankNow:MakeSelect(false)
    end
    self.HandBlankNow = _hi
    self.HandBlankNow:MakeSelect(true)
end

--确认切换头像框
function InfoControllerLayer:OnHandBlankCofClick(_hi)
    if self.Spine ~= nil then
        self.Spine:SetActive(false)
    end

    --发送切换头像框
    GBIns:resetFhead(
        self.HandBlankNow.HandID,
        AsyncUI.action(function()
            
            -- self.blur_bg.gameObject:SetActive(false)
            self.tr_Changiconblank.gameObject:SetActive(false)
            if self.Spine ~= nil then
                self.Spine:SetActive(true)
            end

            local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankNow.HandID)
            self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
            self.HandblankIcon:SetNativeSize()
        end, true, false),
        AsyncUI.action(function(msg)
        end, true, false)
    )
end

---------------------------------------------------------------------------称号部分
---------------------------------------------------------------------------称号部分
---------------------------------------------------------------------------称号部分
function InfoControllerLayer:OnChoseDesignClick()
    -- if not (self.blur_bg.gameObject.activeSelf) then
    --     self.blur_bg.gameObject:SetActive(true)
    -- end

    if self.Spine ~= nil then
        self.Spine:SetActive(false)
    end

    self.tr_ChangeName.gameObject:SetActive(false)
    self.tr_ChoseDesign.gameObject:SetActive(true)
    self.tr_Changicon.gameObject:SetActive(false)
    self.tr_Changiconblank.gameObject:SetActive(false)

    self.ChangeNameBG:SetActive(true)
    self.ChoseDesignBG:SetActive(false)
    self.username.fontSize = 20
    self.designname.color = Color(0, 0, 0, 255)

    self:RefeshDesign()
end

--刷新称号
function InfoControllerLayer:RefeshDesign()

    self.Titleid = GBIns.title
    --self.TitleNow = self.Titleid
    if self.Titleid == 0 then
        self.designname.text = GetUITransTex(10086)
    else
        local questJo = PortraitConfig.instance():getCfgWithId(self.Titleid)
        self.designname.text = questJo.name
    end

    self:GetDesignList()

    self.SCView_Design:NewScroll(
        self.Design_Item,
        #self.ShowList_Design,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshDesign(Tr_item, _ItemId + 1)
        end, true, false)
    )


end

--刷新单个称号
function InfoControllerLayer:OnRefeshDesign(_transform, ID)
    local hi = nil
    for k, v in pairs(self.DesignItems) do
        if v.transform == _transform then
            hi = v
            v:refreshMe(self.ShowList_Design[ID])
            break
        end
    end

    if hi == nil then
        hi =
            DesignListItem:SetItem(
            _transform,
            self.ShowList_Design[ID],
            AsyncUI.action(function(_hi)
                self:OnDesigClick(_hi)
            end, true, false)
        )
        table.insert(self.DesignItems, hi)
    end

    if hi.DesignID == self.Titleid then
        self.TitleNow =hi;
        hi:MakeSelect(true)
    end
end

--从表里拿称号
function InfoControllerLayer:GetDesignList()
    self.ShowList_Design = {}
    self.DesignItems = {}

    local Hands = PortraitConfig.instance().cfgs

    for k, v in pairs(Hands) do
        if v.type == 8 then
            table.insert(self.ShowList_Design, v)
        end
    end

    table.sort(
        self.ShowList_Design,
        AsyncUI.action(function(a, b)
            local Qa = GBIns:getPortraitWithId(a.id)
            local Qb = GBIns:getPortraitWithId(b.id)

            local havea = (Qa ~= nil and 10000 + a.id or a.id)
            local haveb = (Qb ~= nil and 10000 + b.id or b.id)

            return havea > haveb
        end, true, false)
    )
end

--点击称号
function InfoControllerLayer:OnDesigClick(_di)
    --切换称号
    if self.TitleNow ~= nil then
        self.TitleNow:MakeSelect(false)
    end
    self.TitleNow = _di
    self.TitleNow:MakeSelect(true)
end

--确认更换称号
function InfoControllerLayer:OnDesignCofClick()
    if self.Spine ~= nil then
        self.Spine:SetActive(false)
    end

    if self.TitleNow ~= nil then
        if self.TitleNow.DesignID == GBIns.title then
            PopBox:ShowPopServerErrorId(20040)
            return
        end
        -- 发送更换称号
        GBIns:resetTitle(
            self.TitleNow.DesignID,
            AsyncUI.action(function()
                self.tr_ChoseDesign.gameObject:SetActive(false)
                -- self.blur_bg.gameObject:SetActive(false)
                self.ChoseDesignBG:SetActive(true)
                if self.Spine ~= nil then
                    self.Spine:SetActive(true)
                end

                self.designname.color = Color(255, 255, 255, 255)
                self.designname.text = self.TitleNow.QJO.name
            end, true, false),
            AsyncUI.action(function(msg)
            end, true, false)
        )
    else
        self.tr_ChoseDesign:SetActive(false)
    end

    -- Resources.UnloadUnusedAssets();
end

---------------------------------------------------------------------------看板部分
---------------------------------------------------------------------------看板部分
---------------------------------------------------------------------------看板部分

--刷新看板
function InfoControllerLayer:RefeshBoardHero()
    --获取当前看板
    self.BoardHeroID = GBIns.panel_hero
    self:LoadHeroFg(self.BoardHeroID)

    self:GetBoardHeroList()

    self.SCView_Hero:NewScroll(
        self.Hero_Item,
        #self.ShowList_Hero,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshBoardHero(Tr_item, _ItemId + 1)
        end, true, false)
    )
end

--刷新单个看板
function InfoControllerLayer:OnRefeshBoardHero(_transform, ID)
    local hi = nil
    for k, v in pairs(self.DesignItems) do
        if v.transform == _transform then
            hi = v
            v:refreshMe(self.ShowList_Hero[ID])
            break
        end
    end

    if hi == nil then
        hi =
            BoardHeroItem:SetItem(
            _transform,
            self.ShowList_Hero[ID],
            AsyncUI.action(function(_hi)
                self:OnBoardHeroClick(_hi)
            end, true, false)
        )
        table.insert(self.DesignItems, hi)
    end

    if hi.HeroID == self.BoardHeroID then
        self.BoardNow = hi
        hi:MakeSelect(true)
    end
end

--从表里拿看板
function InfoControllerLayer:GetBoardHeroList()
    self.ShowList_Hero = {}
    self.HeroItems = {}

    local HeroDic = GBIns:getHeroList()

    for k, v in pairs(HeroDic) do
        if v.hid > 10000 and v.hid < 20000 then
            table.insert(self.ShowList_Hero, v)
        end
    end

    table.sort(
        self.ShowList_Hero,
        AsyncUI.action(function(a, b)
            local havea = a.hid
            local haveb = b.hid

            if GBIns:getHeroWithId(a.hid) then
                havea = 100000 - havea
            end

            if GBIns:getHeroWithId(b.hid) then
                haveb = 100000 - haveb
            end

            return havea < haveb
        end, true, false)
    )
end

--点击看板
function InfoControllerLayer:OnBoardHeroClick(_di)
    --切换看板
    if self.BoardNow ~= nil then
        self.BoardNow:MakeSelect(false)
    end
    self.BoardNow = _di
    self.BoardNow:MakeSelect(true)
    --切换看板娘预览图
    self:LoadHeroFg(self.BoardNow.HeroID);
end

--确认切换看板娘
function InfoControllerLayer:OnBoardCofClick()
    if self.BoardNow.HeroID == self.BoardHeroID then
        return
    end
    
    PopBox:ShowPopID(20015)
    
    --发送切换看板娘
    GBIns:resetPanelHero(
        self.BoardNow.HeroID,
        AsyncUI.action(function()
            self.BoardHeroID = self.BoardNow.HeroID
            self:LoadHeroFg(self.BoardNow.HeroID)
        end, true, false),
        AsyncUI.action(function(msg)
        end, true, false)
    )
end

--加载spine
function InfoControllerLayer:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local hero = GBIns:getHeroWithHeroId(sid)
    local fgName = self.NowFg
    if hero~=nil and hero.skin > 0 then
        fgName = fgName .. "_" .. hero.skin
    end

    --加载spine
    resMgr:LoadFgHeroSelectAysn(
        fgName,
        AsyncUI.action(function(go)
            if self.tr_Board~= nil then
                self.Spine = go
                self.Spine:SetActive(true)
                self.Spine.transform:SetParent(self.tr_Account)
                self.Spine.transform:SetAsFirstSibling()
                local addPos=Vector3(0,0,0);
                local localZ=1;

                local Pos3 = UnitJoConfig.instance():getCfgWithId(self.NowFg).Pos3
                addPos = Vector3(Pos3.x, Pos3.y, 0)
                localZ=Pos3.z

                self.Spine.transform.localPosition = Vector3(222, -314, 0) + addPos
                self.Spine.transform.localScale = Vector3(1.6, 1.6, 1) * localZ
                local a = self.Spine:GetComponent("Image")
                self.Spine:GetComponent("Image").raycastTarget = false
                --self.Spine:GetComponent("Image").material = nil
                self.Spine2 = GameObject.Instantiate(go)
                self.Spine2:SetActive(true)
                self.Spine2.transform:SetParent(self.tr_Board:Find("right"))
                self.Spine2.transform:SetSiblingIndex(1)

                local Pos3 = UnitJoConfig.instance():getCfgWithId(self.NowFg).Pos2
                addPos = Vector3(Pos3.x, Pos3.y, 0)
                localZ=Pos3.z

                self.Spine2.transform.localPosition = Vector3(-230, -140, 0) + addPos
                self.Spine2.transform.localScale = Vector3(1, 1, 1) * localZ
                self.Spine2:GetComponent("Image").raycastTarget = false
                --self.Spine2:GetComponent("Image").material = nil
            end
        end, true, false)
    )
end

--卸载spine
function InfoControllerLayer:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine.gameObject)
        destroy(self.Spine2.gameObject)
    end

    self.Spine = nil
    self.Spine2 = nil
end

--点击改变名字
function InfoControllerLayer:OnChangeNameClick()
    -- if not (self.blur_bg.gameObject.activeSelf) then
    --     self.blur_bg.gameObject:SetActive(true)
    -- end

    if self.Spine ~= nil then
        self.Spine:SetActive(false)
    end

    self.tr_ChangeName.gameObject:SetActive(true)
    self.tr_ChoseDesign.gameObject:SetActive(false)
    self.tr_Changicon.gameObject:SetActive(false)
    self.tr_Changiconblank.gameObject:SetActive(false)

    self.ChangeNameBG:SetActive(false)
    self.ChoseDesignBG:SetActive(true)
    self.username.fontSize = 28
    self.designname.color = Color(255, 255, 255, 255)

    self.changename.text = ""
end

--确认改变名字
function InfoControllerLayer:OnNameCofClick()
    local txt = self.changename.text

    if txt == nil or txt == "" then
        PopBox:ShowPopID(20014)
        return
    end

    local changeNameRequest = AsyncUI.action(function()
        --发送新昵称
        GBIns:resetNickName(
            txt,
            AsyncUI.action(function()
                self.username.text = txt
                self.heroname.text = txt
                self:AfterChangeNickName()

                self.ChangeNameBG:SetActive(true)
                self.username.fontSize = 20
            end, true, false),
            AsyncUI.action(function(msg)
            end, true, false)
        )
    end, true, false)

    local nickName_num=GBIns.nickname_num;
    if nickName_num==1 then
        --免费次数
        PopTalkBox:ShowContent(10039, changeNameRequest);
        return
    elseif nickName_num>1 then
        --付费次数
        local NicknamePrice=GameConfig.instance().NicknamePrice;
        local num_use=NicknamePrice.count;
        local tex_name= ItemDic.instance():getItemCfgWithId(NicknamePrice.id).name;
        if GBIns:isItemEnough(NicknamePrice.id, NicknamePrice.count) then
            PopTalkBox:ShowContentWithIdAndItemifno(10040, num_use, tex_name, changeNameRequest);
            return
        end
    end

    --发送新昵称
    changeNameRequest()
end

--取消改变名字
function InfoControllerLayer:OnNameCancelClick()
    self.ChangeNameBG:SetActive(true)
    self.username.fontSize = 20
    self:AfterChangeNickName()
end

function InfoControllerLayer:AfterChangeNickName()
    self.tr_ChangeName.gameObject:SetActive(false)

    if self.Spine ~= nil then
        self.Spine:SetActive(true)
    end
    -- self.blur_bg.gameObject:SetActive(false)

    -- Resources.UnloadUnusedAssets();
end

--点击复制名字
function InfoControllerLayer:OnCopyClick()
    if Util.CopyText(self.userid.text) then
        PopBox:ShowPopID(20107)
        return
    end
end

--点击切换中文语音
function InfoControllerLayer:OnChineseClick()
    LG.LocalInfoMgr.Info.VoiceLanguage = 1
    self:SetLanguage()
end
--点击切换英文语音
function InfoControllerLayer:OnJapaneseClick()
    LG.LocalInfoMgr.Info.VoiceLanguage = 2
    self:SetLanguage()
end
--切换语音
function InfoControllerLayer:SetLanguage()
    if LG.LocalInfoMgr.Info.VoiceLanguage == 1 then
        self.go_chinese_1:SetActive(true)
        self.go_chinese_2:SetActive(false)
        self.go_japanese_1:SetActive(false)
        self.go_japanese_2:SetActive(true)
        self.tex_chinese_on.text = "ON"
        self.tex_japanese_on.text = "OFF"
    elseif LG.LocalInfoMgr.Info.VoiceLanguage == 2 then
        self.go_chinese_1:SetActive(false)
        self.go_chinese_2:SetActive(true)
        self.go_japanese_1:SetActive(true)
        self.go_japanese_2:SetActive(false)
        self.tex_chinese_on.text = "OFF"
        self.tex_japanese_on.text = "ON"
    end
end

function InfoControllerLayer:OnFaqBtnClick()

    if isBiliBiliChannel() then
        --点击【客服中心】按钮，呼出客服中心页面， 页面接口由bilibili sdk提供。
        if not UnityEngine.Application.isEditor then
            SDKManager:LoadBilibiliCustomerPage();
        end
    elseif isENChannel() then
        self.go_Faq:SetActive(true)
        self.go_ReqBtn:SetActive(true)
    else
        self.go_Faq:SetActive(true)
        self.go_Req:SetActive(false)
    end


end
function InfoControllerLayer:OnReqBtnClick()

    if isBiliBiliChannel() then
        --点击【官方社区】按钮，跳转至官方社区H5 网页界面
        UnityEngine.Application.OpenURL("https://cafe.naver.com/kingsense")

    elseif isJPChannel() then
        UnityEngine.Application.OpenURL("https://borderreign.com/contact/")
        -- PopBox:ShowPopID(20070);
        -- do return end
        -- self.go_Faq:SetActive(false)
        -- self.go_Req:SetActive(true)
    elseif isENChannel() then
        SDKManager:openAIHelp()
    else
        --SDKManager.instance():joinQQGroup("1097468522")
        UnityEngine.Application.OpenURL("https://wpa1.qq.com/v0WATl7R?_type=wpa&qidian=true")
    end

end

function InfoControllerLayer:OnQQBtnClick()

    if isBiliBiliChannel() then
        --点击【官方社区】按钮，跳转至官方社区H5 网页界面
        UnityEngine.Application.OpenURL("https://cafe.naver.com/kingsense")

    elseif isJPChannel() then
        UnityEngine.Application.OpenURL("https://borderreign.com/contact/")
        -- PopBox:ShowPopID(20070);
        -- do return end
        -- self.go_Faq:SetActive(false)
        -- self.go_Req:SetActive(true)
    elseif isENChannel() then
        
    else
        --SDKManager.instance():joinQQGroup("1097468522")
        UnityEngine.Application.OpenURL("https://jq.qq.com/?_wv=1027&k=zlOxCCP2")
    end

end

--确认提交反馈
function InfoControllerLayer:OnReqCofClick()
    -- local phone = self.phonenum.text
    -- local qq = self.qqnum.text
    -- if qq ~= nil and phone ~= nil then
    --     PopBox:ShowPopID(20104)
    --     return
    -- end
    local content = self.ques.text
    if string.IsNullOrEmpty(content) then
        PopBox:ShowPopID(20106)
        return
    end

    GBIns:feedbackReq(content, AsyncUI.action(function()
        self.ques.text = ""
        -- PopBox:ShowPopTex("submit success!")
        PopBox:ShowPopID(20188)
    end, true, false), AsyncUI.action(function()
    end, true, false))
    -- GB.FeedbackReq(phone,qq, content);
end

function InfoControllerLayer:OnCDKClick()
    local cdk = string.trim(self.CDK.text)
    if cdk == "" then
        PopBox:ShowPopID(20016)
        return
    end
    GBIns:CDKeyReq(
        cdk,
        AsyncUI.action(function(_rewards)
            PopRewardBox:ShowPopItems({rewards = _rewards})
            self.CDK.text = ""
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
    -- GB.CDKeyReq(CDK.text);
end

--拉取公告前的面板
function InfoControllerLayer:OnInfoClick()
    --logError("拉取公告前的面板")

    -- GB.NoticeReq();
    -- GB.LockUI = true;
    -- GB.Es.SetActive(false);
    -- GB.RefeshUIAction = AfterPullGonggao;
end

function InfoControllerLayer:OnDownloadClick()
    PopBox:ShowPopID(20013)
    return
end

function InfoControllerLayer:onJPClick()
    return AsyncUI.run(function()
    AsyncUI.new(JPAccountControllerLayer, getRootPos(), AsyncUI.action(function()
        GBIns:logout(AsyncUI.action(function()
            SwitchToScene("LoginScene")
        end, true, false), AsyncUI.action(function()
        end, true, false))
    end, true, false))

    end)
end

function InfoControllerLayer:onDestroy( )
    
    EventDispatcher.instance():removeEvent(self.onlogoutsuccess.ename, self.onlogoutsuccess.el)
    EventDispatcher.instance():removeEvent(self.onbindsuccess.ename, self.onbindsuccess.el)
end

AsyncUI.install(InfoControllerLayer, "ControllerLayer.InfoControllerLayer", 4, true)
return InfoControllerLayer

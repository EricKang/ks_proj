local AsyncUI = require("Utils.AsyncUI")
local PVPTestScene = {}
PVPTestScene.__index = PVPTestScene
local WebSocket = require("Utils.WebSocket")
local BattleData = require "Scenes.BattleScene.BattleData"
local EventDispatcher = import("..Common.EventDispatcher")
local NetMgr = require("Utils.NetMgr")
local GameConfig = require("Common.GameConfig")
local StoryControllerLayer = import("ControllerLayer.StoryControllerLayer")
--local json = require "cjson"
local GBLua = require "Entity.GBLua"
local DontDestroy = import(".DontDestroy")
local TutoConfig = require "Config.TutoConfig"
local BattleLogic = import ".BattleScene.BattleLogic" ; --核心游戏类
local UserParlorExp = require "Entity.UserParlorExp"

local SDKManager = require("Utils.SDKManager")

local TeamLvupAnimLayer = require("ControllerLayer.TeamLvupAnimLayer")

local SoundUtil = require("Utils.SoundUtil");

function PVPTestScene:New(onloadcomplete)
    local self = {}
    setmetatable(self, PVPTestScene)

    self._uiClass = PVPTestScene
    return AsyncUI.begin(self, "Scenes.PVPTestScene", AsyncUI.pack(), onloadcomplete)
end

function PVPTestScene:preload(oncomplete)
    AsyncUI.preload(self, {
        AsyncUI.atlas("atlas"),
        AsyncUI.atlas("heroatlas"),
        AsyncUI.atlas("skillatlas"),
        "UI/Cover/blankborder",
        "UI/Cur/CurController",
        "UI/TwoStage/BulletinBox",
        "UI/TwoStage/FinishBox",
        "UI/TwoStage/FriendPvpPopBox",
        "UI/TwoStage/InfoBox",
        "UI/TwoStage/NewEnemyBox",
        "UI/TwoStage/PopBox",
        "UI/TwoStage/PopRewardBox",
        "UI/TwoStage/PopTalkBox",
        "UI/TwoStage/PvpWaitRoom",
        "UI/TwoStage/RealPvpBox",
        "UI/TwoStage/ShopBox",
        "UI/TwoStage/SkillInfo",
        "UI/TwoStage/TutoInfoBox",
        "UI/TwoStage/TutoInfoBoxNew",
        "UI/battle_info/BHInfo",
        "UI/battle_test_skill/TestSkillPrefab",
        "UI/battle_tile/TilePrefab",
        "UI/click/dianji",
        "UI/hero_buli/buli",
        "UI/hero_chonneng/chongneng",
        "UI/hero_commonrelease/tongyongshifang",
        "UI/hero_fanji/fanji",
        "UI/hero_gongji/gongji",
        "UI/hero_intoStage/IntoStageEffect",
        "UI/hero_move/jiaoxia",
        "UI/hero_scenego/Scene",
        "UI/hero_target/target",
        "UI/hero_youli/youli",
        "UI/loadingview/LoadingView",
        "UI/tuto_ai/AI_Tuto"
    }, oncomplete)
end

function PVPTestScene:afterpreload()



    self.bgmnames = {"main", "funny"}
    self.bgmIndex = 2

    AsyncUI.instance(DontDestroy, "instance", false):resetUICam()

    local canv = GameObject.Find("CVS")
    self.canv = canv

    local btn_pvp = Util.FindChild(canv.transform, "BtnPVP")
    local _jb = btn_pvp:GetComponent("JButton")
    _jb:SetOnClickLuaCallback(handler(self, self.onPVPClick))
    local ld = btn_pvp.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(AsyncUI.action(function()
        logError("lalalallalallalallalalalallala")
    end, true, false))

    local btn_rep = Util.FindChild(canv.transform, "Replay")
    local _jbrep = btn_rep:GetComponent("JButton")
    _jbrep:SetOnClickLuaCallback(handler(self, self.onReplayClick))

    local ipt = Util.FindChild(canv.transform, "InputField")
    self.iptfiled = ipt:GetComponent("InputField")

    local BtnBattle = Util.FindChild(canv.transform, "BtnBattle")
    local _jbb = BtnBattle:GetComponent("JButton")
    _jbb:SetOnClickLuaCallback(handler(self, self.onNormalBattle))

    local BtnBattleAI = Util.FindChild(canv.transform, "BtnBattleAI")
    local _jbba = BtnBattleAI:GetComponent("JButton")
    _jbba:SetOnClickLuaCallback(handler(self, self.onAIBattle))

    local ipt_cfg = Util.FindChild(canv.transform, "ipt_cfg")
    self.iptCfgFiled = ipt_cfg:GetComponent("InputField")

    ipt_cfg = Util.FindChild(canv.transform, "ipt_testType")
    self.iptTestType = ipt_cfg:GetComponent("InputField")

    local BtnKeyTest = Util.FindChild(canv.transform, "BtnKeyTest")
    local _jbBtnKeyTest = BtnKeyTest:GetComponent("JButton")
    _jbBtnKeyTest:SetOnClickLuaCallback(handler(self, self.onKeyTestClick))

    local StoryTest = Util.FindChild(canv.transform, "StoryTest")
    local _jbStoryTest = StoryTest:GetComponent("JButton")
    _jbStoryTest:SetOnClickLuaCallback(handler(self, self.onStoryTest))
    -- StoryTest.gameObject:SetActive(false)
    --BtnBattleAI
    local ipt_story = Util.FindChild(canv.transform, "ipt_story")
    self.iptStory = ipt_story:GetComponent("InputField")

    local ipt_seed = Util.FindChild(canv.transform, "seed")
    self.iptSeed = ipt_seed:GetComponent("InputField")

    self.ipt_bgmFadeTime1 = Util.FindChild(canv.transform, "ipt_fadeintime1"):GetComponent("InputField")
    self.ipt_bgmFadeTime2 = Util.FindChild(canv.transform, "ipt_fadeintime2"):GetComponent("InputField")

    Util.FindChild(canv.transform, "bgmFadeInFast"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBGMFastIn))
    Util.FindChild(canv.transform, "bgmFadeInSlow"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBGMSlowIn))
    Util.FindChild(canv.transform, "bgmFadeOutFast"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBGMFastOut))
    Util.FindChild(canv.transform, "bgmFadeOutSlow"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBGMSlowOut))



    EventDispatcher.instance():addEvent("ongetrecord", handler(self, self.onGetRecord))
    EventDispatcher.instance():addEvent("OnParlorExpChange", handler(self, self.OnParlorExpChange))


    --API Test
    local api_panel = Util.FindChild(canv.transform, "APITest")
    local Input_account = Util.FindChild(api_panel, "Input_account")
    self.account = Input_account:GetComponent("InputField");

    local btn_login = Util.FindChild(api_panel, "btn_login")
    local _jbLogin = btn_login:GetComponent("JButton")
    _jbLogin:SetOnClickLuaCallback(handler(self, self.onLoginClick))


    local Input_api = Util.FindChild(api_panel, "Input_api")
    self.Input_api = Input_api:GetComponent("InputField");


    local btn_api_test = Util.FindChild(api_panel, "btn_api_test")
    local _jbTestAPI = btn_api_test:GetComponent("JButton")
    _jbTestAPI:SetOnClickLuaCallback(handler(self, self.onAPITestClick))

    local btn_api_test2 = Util.FindChild(api_panel, "btn_api_test2")
    local _jbTestAPI2 = btn_api_test2:GetComponent("JButton")
    _jbTestAPI2:SetOnClickLuaCallback(handler(self, self.onAPITestClick2))

    

    local btn_api_battle = Util.FindChild(api_panel, "btn_api_battle")
    local _jbbtn_api_battle = btn_api_battle:GetComponent("JButton")
    _jbbtn_api_battle:SetOnClickLuaCallback(handler(self, self.onAPIBattleClick))

    local btn_api_quest = Util.FindChild(api_panel, "btn_api_quest")
    local _jbbtn_api_quest = btn_api_quest:GetComponent("JButton")
    _jbbtn_api_quest:SetOnClickLuaCallback(handler(self, self.onQuestComplete))


    local btn_api_gacha = Util.FindChild(api_panel, "btn_api_gacha")
    local _jbbtn_api_gacha = btn_api_gacha:GetComponent("JButton")
    _jbbtn_api_gacha:SetOnClickLuaCallback(handler(self, self.onGachaClick))


    local btn_api_readmail = Util.FindChild(api_panel, "btn_api_readmail")
    local _jbbtn_api_readmail = btn_api_readmail:GetComponent("JButton")
    _jbbtn_api_readmail:SetOnClickLuaCallback(handler(self, self.onReadMailClick))


    local btn_api_getmail = Util.FindChild(api_panel, "btn_api_getmail")
    local _jbbtn_api_getmail = btn_api_getmail:GetComponent("JButton")
    _jbbtn_api_getmail:SetOnClickLuaCallback(handler(self, self.onGetMailRewardClick))

    local btn_api_getallmail = Util.FindChild(api_panel, "btn_api_getallmail")
    local _jbbtn_api_getallmail = btn_api_getallmail:GetComponent("JButton")
    _jbbtn_api_getallmail:SetOnClickLuaCallback(handler(self, self.onGetAllMailClick))
    
    --btn_api_getallmail
    self.account.text = UnityEngine.PlayerPrefs.GetString("account")


	
    --ipt_record_test ipt_record_test_num
    local ipt_record_test = Util.FindChild(canv.transform, "ipt_record_test")
    self.ipt_record_test = ipt_record_test:GetComponent("InputField");

    local ipt_record_test_num = Util.FindChild(canv.transform, "ipt_record_test_num")
    self.ipt_record_test_num = ipt_record_test_num:GetComponent("InputField");
    


    local RecordTest = Util.FindChild(canv.transform, "RecordTest")
    local _jbbtn_RecordTest = RecordTest:GetComponent("JButton")
    _jbbtn_RecordTest:SetOnClickLuaCallback(handler(self, self.onRecordTestClick))

    local battleTestLayer = import("Scenes.BattleScene.test.battleTestLayer")
    self.pvpTestLayer = battleTestLayer:New(canv.transform:Find("pvpTest"))
    self.pvpTestLayer:Show(false)

    canv.transform:Find("puppetTestBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function()
        self.pvpTestLayer:Show(true)
    end, true, false))
	
    --[[local cfg = TutoConfig.instance():getCfgWithId(18)
    tl:ShowMovie(cfg,function ( )
        print("ShowMovie end");
    end);]]

    --MakeHandEvent
    --tl.tuto_mgr:ShowHands('-290|44|-12|34',100);
    --tl.tuto_mgr:ShowTalkBox('依依:每个角色每回合只能<color=#daff00ff>攻击一次</color>',93,-56);
    --tl.tuto_mgr:ShowMask(0.711,0.192,0.194,0.167)
    return self

end

function PVPTestScene:testFunc()
    
end

function PVPTestScene:VerifyBattle( opstr, _data )

    local deepcopy = AsyncUI.action(function(object)
        local lookup_table = {}
        local function _copy(object)
            if type(object) ~= "table" then
                return object
            elseif lookup_table[object] then
                return lookup_table[object]
            end
            local new_table = {}
            lookup_table[object] = new_table
            for index, value in pairs(object) do
                new_table[_copy(index)] = _copy(value)
            end
            return setmetatable(new_table, getmetatable(object))
        end
    
        return _copy(object)
    end, true, false)
    
    local data = deepcopy(_data);

    
    data.isP1 = true
    local _battleLogic = BattleLogic:New(data);
    --_battleLogic.isP1 = true;
    _battleLogic.debugServerStepDelegate = AsyncUI.action(function(info,msg)
        if msg ~= nil then
        end
        --org_print(info)
    end, true, false);

    _battleLogic:startBattle();
    local cmds = opstr --json.decode(opstr);



    while( #_battleLogic.next_delegates > 0 )
    do
        _battleLogic:runLogicStep()
    end

    for i=1,#cmds do
        local cmd = cmds[i];
        _battleLogic:executeMsg(cmd);
        while( #_battleLogic.next_delegates > 0 )
        do
            _battleLogic:runLogicStep()
        end
    end

    --local aa = _battleLogic:printState()

    --print("lua battle end:"..aa);
    --local num = _battleLogic:printDebugNum();
    --org_print("rand num:"..num);
	
	local res = _battleLogic:getBattleResult();
	--org_print(json.encode(res));
    --UnityEngine.Debug.Log("res:"..res.Winner)




    if _battleLogic:isWin() then
        return true
    else
        return false
    end
    

end





function PVPTestScene:onRecordTestClick()
    --self.ipt_record_test_num
    --self.ipt_record_test

    --print(self.ipt_record_test_num.text)
    --print(self.ipt_record_test.text)

    --self.ipt_record_test_num.text

    print=AsyncUI.action(function() end, true, false);

    NetMgr:RequestAPI("BattleRecording/loadRecording",{
        inc_id = tonumber(self.ipt_record_test.text)
    },AsyncUI.action(function(resp)
        

    --开个携程
    coroutine.start(
        AsyncUI.action(function()
            self:SumBattle(resp);
        end, true, false)
    )



        
    end, true, false),AsyncUI.action(function ()
        
    end, true, false));


end


function PVPTestScene:SumBattle(resp)
    


    --print("data_txt:"..resp.DataAsText);
    local data_txt = Util.Decompress(resp.Data);
    --UnityEngine.Debug.Log("data_txt:"..data_txt)
    --print("data_txt:"..data_txt)
    local data = json.decode(data_txt)

    local battleInfo = data
    
    local pms = battleInfo.obj.data
    local cmds = battleInfo.obj.cmds

    local seed= pms.seed;

    local test_num=tonumber(self.ipt_record_test_num.text)
    local winNum=0;
    math.randomseed(os.time())
    for i=1,test_num do

        pms.seed = seed + i+math.floor( math.random(1 ,200)) ;
        pms.isMyTeamAI = true;

        local isWin =self:VerifyBattle( cmds, pms );
        if isWin then
            winNum=winNum+1;
            log("第" .. i.."次结果为胜利,Seed为:"..pms.seed);
        else
            log("第" .. i.."次结果为失败,Seed为:"..pms.seed);
        end
        if not AsyncUI.wait(0.01) then return end
    end

    --打印胜率
    local win_per=winNum/test_num;
    logError("胜利次数:"..winNum.. "失败次数:"..(test_num-winNum).." 胜率:"..(win_per*100).."%");

end



function PVPTestScene:onGetAllMailClick()
    -- body
    GBLua.Instance():getAllMailRewards(AsyncUI.action(function ()
        print 'get all success'
    end, true, false),AsyncUI.action(function ()
        print 'get all faild'
    end, true, false))
end

function PVPTestScene:onGetMailRewardClick()
    
    GBLua.Instance():getMailRewards( self.Input_api.text , AsyncUI.action(function ()
        print('on read mail success');
    end, true, false),AsyncUI.action(function (msg)
        print('on read mail faild');
    end, true, false))
end



function PVPTestScene:onReadMailClick()
    
    GBLua.Instance():readMail( self.Input_api.text , AsyncUI.action(function ()
        print('on read mail success');
    end, true, false),AsyncUI.action(function (msg)
        print('on read mail faild');
    end, true, false))
end


function PVPTestScene:onGachaClick()
    print('onGachaClick');
    
    print("onQuestComplete");

    GBLua.Instance():gacha( {type=10 ,pool = 2} , AsyncUI.action(function ()
        
    end, true, false),AsyncUI.action(function (msg)

    end, true, false))
end

function PVPTestScene:onQuestComplete(  )
    
    print("onQuestComplete");

    GBLua.Instance():completeQuest(self.Input_api.text , AsyncUI.action(function ()
        
    end, true, false),AsyncUI.action(function (msg)

    end, true, false))
end

function PVPTestScene:onAPIBattleClick( )
    -- body
    GBLua.Instance():startBattle(1 , self.Input_api.text , AsyncUI.action(function (data)
        -- body
        BattleData.pms=data;

        


        SwitchToScene("BattleScene");--跳转到战斗场景
    end, true, false) , AsyncUI.action(function ()
        -- body
        
    end, true, false))

end

function PVPTestScene:onAPITestClick()
    
    BattleData.pms = { 
        show_chapter = 1,--第几场演出
        my_team_pms = {

        },
        enemy_team_pms = {


            {x = 1, y = 1, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 1, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 2, y = 0, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 2, y = 1, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 2, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 2, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 3, y = 1, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 3, y = 2, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 3, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30023, attack_range = 1},
            {x = 4, y = 1, hp = 800, skills = {}, passive = {}, attr = 1, avatarid = 30023, attack_range = 1},
            {x = 4, y = 4, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 5, y = 0, hp = 400, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 5, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 6, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30025, attack_range = 1},
            {x = 8, y = 1 , hp = 800, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1},
            {x = 8, y = 3, skills = {}, passive = {}, attr = 1, avatarid = 30018, attack_range = 1}


        }
    
    }
    SwitchToScene("BattleScene") --跳转到战斗场景
end

function PVPTestScene:onAPITestClick2( )
    --[[
    GBLua.Instance():startBattle(1 , tonumber(10) , function (data)
        -- body
        BattleData.pms = data
        BattleData.pms.isTuto = true;--教程关卡
        BattleData.pms.tuto_stage = 3;
        SwitchToScene("BattleScene") 
    end,function (msg) 
        --self:runStartBattle(cfg);
    end)
    ]]

    --[[BattleData.pms = {}
    BattleData.pms.tuto_chapter_stage = 1;
    SwitchToScene("BattleScene") --跳转到战斗场景
    ]]
    --[[
    GBIns:getMultipleInfo(function (_data)
        

        GBIns:startBattle( GBLua.Instance().cur_team,4,function ( bdata )
            
            BattleData.pms = bdata
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,function ()
            
        end ,{ target = _data.enemys[1].id , hand = 0 }  )

    end,function ()
        
    end)]]
    --MultipleAsynpvp

    --[[
    local _battleLogic = BattleLogic:New({});
    local print_target = function()
        if _battleLogic.buff_target == nil then
            print('buff_target is nil')
        else
            print('_battleLogic.buff_target.x:'.._battleLogic.buff_target.x)
        end
    end
    ]]

--[[
    _battleLogic:initBuffTargets( {x = 1 }  )
    print_target();
    _battleLogic:initBuffTargets( {x = 2 }  )
    print_target();
    _battleLogic:initBuffTargets( nil  )
    print_target();
    _battleLogic:initBuffTargets( nil  )
    print_target();
]]

    --[[
    local items = {};
    items["4107"] = 10;
    GBLua.Instance():UseGiftItem(items , 10001 , function()


    end)]]
    --[[
    GBLua.Instance():lvupFavorSkill(10001,function ( )
        
    end,function ( )
        
    end)]]


    --[[GBLua.Instance():getRoomList(function ( )
        
    end,function ( )
        
    end);]]

    --[[GBLua.Instance():newRoom(function ( )
        
    end,function ( )
        
    end)]]
    

    --[[
    GBLua.Instance():getRoomList(function ( )
            
        
        GBLua.Instance():heroBathing(10001 , 101 ,1 ,function ( )
            
            GBLua.Instance():clickBath(101,1 ,function ( )
            
            end,function ( )
            
            end);
            
        end,function ( )
            
        end )
        


    end,function ( )
        
    end);]]



    --[[
    GBLua:startBattle(11 , 4 , function (data )
            
        BattleData.pms = data
        SwitchToScene("BattleScene") --跳转到战斗场景

    end , function ( )
            
    end , 42400193 );
    ]]

    
    --[[GBLua.Instance():getAsynPVPInfo( function ( data ) --获得自己匹配的对手信息
        
        
        local enemys = data.enemys;

        local enemy = enemys[1]
        
       
        GBLua:startBattle( GBLua.Instance().cur_team , 4 , function (data ) --开始战斗
            
            BattleData.pms = data
            SwitchToScene("BattleScene") --跳转到战斗场景
    
        end , function ( )
                
        end , { target = enemy.id , hand = 1 } );
          

        --GBLua.Instance():getAsynWinPtReward(2,function() end,function() end)

    end , function ()

    end )]]

    
    --[[GBLua.Instance():getAsyncPVPRank(1 , function()
        
    end, function()
        
    end)]]
    --[[
    GBLua.Instance():getAsyncPVPRecord(function(data)
        
        local enemy = data[1]

        GBLua:startBattle( GBLua.Instance().cur_team , 4 , function (data ) --开始战斗
            
            BattleData.pms = data
            SwitchToScene("BattleScene") --跳转到战斗场景
    
        end , function ( )
                
        end , { target = enemy.winner , hand = 1 , rev_id =  enemy.id } );

    end,function() 

    end)]]
    --[[
    GBLua.Instance():getAsyncPVPRecordDetail(3300001 , function(data) 
        BattleData.pms = data.record.battledata
        BattleData.asyn_cmds = data.record.cmds
        BattleData.recorddata = data.record
        SwitchToScene("BattleScene") --跳转到战斗场景
    end,function() 

    end)]]

    --self:testBattle();
    
    
    --SDKManager.instance():pay(2001 , "com.any.iap2" )

    --[[GBLua.Instance():getMailRewards( 103300001,function() end,function (  )
        
    end)]]
    --GBLua.Instance():getAllMailRewards(  function() end,function (  )end)


    --[[
    if true then
        return
    end]]
    org_print = print;
    print = AsyncUI.action(function ( )
        
    end, true, false)
    function VerifyBattle( opstr, data )
        -- body
        -- print(opstr)
        -- print(data)
        local _battleLogic = BattleLogic:New(data);
        --org_print('aaa');
        
        self.debug_msgs = {}

        _battleLogic.debugServerStepDelegate = AsyncUI.action(function(_dginfo,__msg)
            local _info = {}
            if __msg ~= nil then
                --self.debug_msgs = self.debug_msgs .. json.encode(__msg)
                --UnityEngine.Debug.Log(json.encode(__msg))
                _info.msg = __msg
            end

            --UnityEngine.Debug.Log(_dginfo)
            --self.debug_msgs = self.debug_msgs.._dginfo
            _info.dginfo = json.decode(_dginfo)

            table.insert( self.debug_msgs,_info )
        end, true, false);

        _battleLogic:startBattle();
        local cmds = opstr --json.decode(opstr);



        while( #_battleLogic.next_delegates > 0 )
        do
            _battleLogic:runLogicStep()
        end
        --org_print(#cmds);
        for i=1,#cmds do
            local cmd = cmds[i];
            _battleLogic:executeMsg(cmd);
            while( #_battleLogic.next_delegates > 0 )
            do
                _battleLogic:runLogicStep()
            end
        end
        Util.CreateOrOPenFileStr("G:/UnityProjects/KSv1.0.0/","DebugLogic.txt",json.encode(self.debug_msgs))
        --local aa = _battleLogic:printState()

        --print("lua battle end:"..aa);
        --local num = _battleLogic:printDebugNum();
        --org_print("rand num:"..num);
        
        local res = _battleLogic:getBattleResult();
        org_print(json.encode(res));
 
    end
    --{"my_team_pms":[{"lv":33,"hp":1772,"atk":634,"luk":199,"job":204,"def1":574,"def2":459,"name":"unit_name_10001","attr":1,"move":3,"db_id":700004,"cfg_id":10001,"skinid":0,"skills":[50001,20085,20083],"crtdmg":0,"dressid":20024,"passive":[20052,40009],"manaup":140,"tower_hp":10000,"tower_up":8857,"avatarid":10001,"attack_range":3,"x":1,"y":3},{"lv":33,"hp":1812,"atk":661,"luk":181,"job":202,"def1":623,"def2":543,"name":"unit_name_10006","attr":1,"move":2,"db_id":88700004,"cfg_id":10006,"skinid":0,"skills":[50033,20046,20044],"crtdmg":0,"dressid":20039,"passive":[20054,40001,50036],"manaup":140,"tower_hp":10000,"tower_up":7428,"avatarid":10006,"attack_range":2,"x":1,"y":2},{"lv":33,"hp":1743,"atk":754,"luk":194,"job":204,"def1":614,"def2":435,"name":"unit_name_10016","attr":1,"move":3,"db_id":1183000004,"cfg_id":10016,"skinid":0,"skills":[50099,50096,20013],"crtdmg":0,"dressid":20038,"passive":[20053,40005,50098],"manaup":180,"tower_hp":10000,"tower_up":9999,"avatarid":10016,"attack_range":3,"x":2,"y":2},{"lv":3,"hp":996,"atk":281,"luk":24,"job":206,"def1":276,"def2":244,"name":"unit_name_10004","attr":2,"move":2,"db_id":155700004,"cfg_id":10004,"skinid":0,"skills":[50022,50026,20090],"crtdmg":0,"dressid":20024,"passive":[20052,40017,50024],"manaup":140,"tower_hp":10000,"tower_up":4642,"avatarid":10004,"attack_range":3,"x":1,"y":1}],"my_common_skills":[],"NpcLv":34,"p2":1,"p1":600004,"p1_name":"月丘","map":"9","ball":null,"seed":734,"buff":["9002","9004","9002","9004","9002","9006","9001","9004","9002","9004"],"isPVP":false,"cond1":null,"first":1,"summon":null,"stageID":"9029","weather":"1001","win_cond":10001,"isEnemyAI":true,"map_max_x":8,"map_max_y":4,"tile_config":null,"lineup_allow":195,"value_factor":58,"enemy_team_pms":[{"isNPC":true,"attack_range":4,"luk":369,"passive":[],"lv":34,"avatarid":30013,"attr":1,"def1":604,"atk":716,"id":30026,"job":204,"fix_skills":[30009],"name":"ディザスタ","def2":414,"move":1,"isStand":0,"skills":[],"hp":1286,"cfg_id":30026,"x":7,"y":4},{"isNPC":true,"attack_range":3,"luk":339,"passive":[],"lv":34,"avatarid":30009,"attr":1,"def1":630,"atk":755,"id":30017,"job":204,"fix_skills":[30005],"name":"クロウ","def2":434,"move":3,"isStand":0,"skills":[],"hp":1352,"cfg_id":30017,"x":5,"y":4},{"isNPC":true,"attack_range":0,"luk":373,"passive":[31004],"lv":34,"avatarid":30015,"attr":1,"def1":611,"atk":716,"id":30024,"job":204,"fix_skills":[30011],"name":"マザー","def2":434,"move":-10,"isStand":0,"skills":[],"hp":1273,"cfg_id":30024,"x":6,"y":3},{"isNPC":true,"attack_range":0,"luk":386,"passive":[31005],"lv":34,"avatarid":30012,"attr":1,"def1":565,"atk":709,"id":30025,"job":204,"fix_skills":[30007,30008],"name":"バンカー","def2":453,"move":-10,"isStand":0,"skills":[],"hp":1286,"cfg_id":30025,"x":8,"y":2},{"isNPC":true,"attack_range":0,"luk":373,"passive":[31004],"lv":34,"avatarid":30015,"attr":1,"def1":611,"atk":716,"id":30024,"job":204,"fix_skills":[30011],"name":"マザー","def2":434,"move":-10,"isStand":0,"skills":[],"hp":1273,"cfg_id":30024,"x":6,"y":1},{"isNPC":true,"attack_range":4,"luk":369,"passive":[],"lv":34,"avatarid":30013,"attr":1,"def1":604,"atk":716,"id":30026,"job":204,"fix_skills":[30009],"name":"ディザスタ","def2":414,"move":1,"isStand":0,"skills":[],"hp":1286,"cfg_id":30026,"x":7,"y":0},{"isNPC":true,"attack_range":3,"luk":339,"passive":[],"lv":34,"avatarid":30009,"attr":1,"def1":630,"atk":755,"id":30017,"job":204,"fix_skills":[30005],"name":"クロウ","def2":434,"move":3,"isStand":0,"skills":[],"hp":1352,"cfg_id":30017,"x":5,"y":0}],"scheck":true}
    --[{"info":[{"y":3,"x":2,"id":1},{"y":1,"x":2,"id":2},{"y":2,"x":2,"id":3},{"y":2,"x":1,"id":4}],"flag":false,"cmd":"battleMsg","team":false,"bcmd":"reformation"},{"x":8,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":30},{"x":3,"team":false,"hero_id":1,"y":4,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":5,"team":false,"y":3,"cmd":"battleMsg","bcmd":"release_skill","sk_no":28},{"x":3,"team":false,"hero_id":2,"y":0,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":6,"team":false,"y":0,"cmd":"battleMsg","bcmd":"release_skill","sk_no":26},{"x":6,"team":false,"y":1,"cmd":"battleMsg","bcmd":"release_skill","sk_no":25},{"x":6,"team":false,"y":1,"cmd":"battleMsg","bcmd":"release_skill","sk_no":29},{"hero_id":2,"tgt_id":10,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":6,"team":false,"hero_id":2,"y":1,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"hero_id":2,"tgt_id":11,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":6,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":31},{"x":6,"team":false,"y":1,"cmd":"battleMsg","bcmd":"release_skill","sk_no":33},{"x":6,"hero_id":2,"y":1,"cmd":"battleMsg","team":false,"bcmd":"moveto"},{"hero_id":2,"tgt_id":11,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":7,"hero_id":2,"y":2,"cmd":"battleMsg","team":false,"bcmd":"moveto"},{"hero_id":2,"tgt_id":8,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":8,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":32},{"x":2,"team":false,"hero_id":3,"y":4,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":6,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":27},{"x":3,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":24},{"hero_id":1,"tgt_id":6,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"hero_id":3,"tgt_id":6,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"cmd":"battleMsg","team":false,"bcmd":"roundend"},{"x":2,"team":false,"hero_id":4,"y":3,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":7,"hero_id":2,"y":2,"cmd":"battleMsg","team":false,"bcmd":"moveto"},{"hero_id":2,"tgt_id":8,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":3,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":38},{"x":3,"team":false,"y":3,"cmd":"battleMsg","bcmd":"release_skill","sk_no":41},{"x":3,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":36},{"x":3,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":42},{"x":8,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":35},{"x":5,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":37},{"x":3,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":40},{"cmd":"battleMsg","team":false,"bcmd":"roundend"},{"x":8,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":44},{"x":4,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":43}]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | {"heros_info":{"p2":{},"p1":[{"sid":10001,"ut":false,"hppct":9853,"uppct":5714},{"sid":10006,"ut":false,"hppct":9437,"uppct":5357},{"sid":10016,"ut":false,"hppct":10000,"uppct":6388},{"sid":10004,"ut":false,"hppct":10000,"uppct":3571}]},"dps":[{"DmgMake":5133,"UnitID":10006},{"DmgMake":3403,"UnitID":10001},{"DmgMake":2237,"UnitID":10016},{"DmgMake":0,"UnitID":10004}],"Winner":600004,"p1_teaminfo":{"10016":[2,2],"10004":[1,2],"10006":[2,1],"10001":[2,3]},"Loser":1,"dead_heros":{"p2":[30015,30013,30015,30009,30009,30012,30013],"p1":{}},"round":5,"running_msgs":[{"info":[{"y":3,"x":2,"id":1},{"y":1,"x":2,"id":2},{"y":2,"x":2,"id":3},{"y":2,"x":1,"id":4}],"flag":false,"cmd":"battleMsg","team":false,"bcmd":"reformation"},{"x":8,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":30},{"x":3,"team":false,"hero_id":1,"y":4,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":5,"team":false,"y":3,"cmd":"battleMsg","bcmd":"release_skill","sk_no":28},{"x":3,"team":false,"hero_id":2,"y":0,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":6,"team":false,"y":0,"cmd":"battleMsg","bcmd":"release_skill","sk_no":26},{"x":6,"team":false,"y":1,"cmd":"battleMsg","bcmd":"release_skill","sk_no":25},{"x":6,"team":false,"y":1,"cmd":"battleMsg","bcmd":"release_skill","sk_no":29},{"hero_id":2,"tgt_id":10,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":6,"team":false,"hero_id":2,"y":1,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"hero_id":2,"tgt_id":11,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":6,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":31},{"x":6,"team":false,"y":1,"cmd":"battleMsg","bcmd":"release_skill","sk_no":33},{"x":6,"hero_id":2,"y":1,"cmd":"battleMsg","team":false,"bcmd":"moveto"},{"hero_id":2,"tgt_id":11,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":7,"hero_id":2,"y":2,"cmd":"battleMsg","team":false,"bcmd":"moveto"},{"hero_id":2,"tgt_id":8,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":8,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":32},{"x":2,"team":false,"hero_id":3,"y":4,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":6,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":27},{"x":3,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":24},{"hero_id":1,"tgt_id":6,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"hero_id":3,"tgt_id":6,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"cmd":"battleMsg","team":false,"bcmd":"roundend"},{"x":2,"team":false,"hero_id":4,"y":3,"noti":"noti_move_end","cmd":"battleMsg","bcmd":"moveto"},{"x":7,"hero_id":2,"y":2,"cmd":"battleMsg","team":false,"bcmd":"moveto"},{"hero_id":2,"tgt_id":8,"cmd":"battleMsg","team":false,"bcmd":"attack"},{"x":3,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":38},{"x":3,"team":false,"y":3,"cmd":"battleMsg","bcmd":"release_skill","sk_no":41},{"x":3,"team":false,"y":2,"cmd":"battleMsg","bcmd":"release_skill","sk_no":36},{"x":3,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":42},{"x":8,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":35},{"x":5,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":37},{"x":3,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":40},{"cmd":"battleMsg","team":false,"bcmd":"roundend"},{"x":8,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":44},{"x":4,"team":false,"y":4,"cmd":"battleMsg","bcmd":"release_skill","sk_no":43}],"state":"win","ver":"1.0.1171837","cond1":false}
    
    local json_str = json.decode( '[{"info":[{"y":4,"x":0,"id":1},{"y":1,"x":2,"id":2},{"y":2,"x":2,"id":3},{"y":0,"x":2,"id":4}],"flag":false,"current_round":0,"cmd":"battleMsg","team":false,"bcmd":"reformation"},{"team":false,"x":5,"current_round":1,"hero_id":4,"y":0,"cmd":"battleMsg","ai":-1,"bcmd":"moveto"},{"bcmd":"release_skill","x":8,"current_round":1,"team":false,"y":0,"cmd":"battleMsg","ai":-2,"sk_no":65},{"team":false,"x":3,"current_round":1,"hero_id":1,"y":4,"cmd":"battleMsg","ai":-3,"bcmd":"moveto"},{"bcmd":"release_skill","x":7,"current_round":1,"team":false,"y":3,"cmd":"battleMsg","ai":-4,"sk_no":63},{"bcmd":"release_skill","x":6,"current_round":1,"team":false,"y":2,"cmd":"battleMsg","ai":-5,"sk_no":66},{"team":false,"x":7,"current_round":1,"hero_id":1,"y":3,"cmd":"battleMsg","ai":-6,"bcmd":"moveto"},{"bcmd":"release_skill","x":8,"current_round":1,"team":false,"y":3,"cmd":"battleMsg","ai":-7,"sk_no":60}]');
    local battle_data = json.decode( '{"extra_cost":0,"my_team_pms":[{"lv":80,"star":1,"star2":6,"hp":5100,"atk":3425,"luk":2159,"job":203,"ele":6,"def1":2534,"def2":2626,"name":"unit_name_10054","attr":1,"move":3,"ai_order":52,"db_id":519623200204,"cfg_id":10054,"skinid":0,"skills":[50281,50285,20231],"crtdmg":0,"manaup":130,"dressid":21009,"passive":[21041,40004,20232,40004,70541,70542,50283,70543,60001,60541,60542,60543,60544,60545,43001],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10054,"exc_dressid":20090,"attack_range":1,"hval":null,"obs_hp":null,"x":0,"y":4,"leader":1},{"lv":80,"star":1,"star2":6,"hp":4271,"atk":2692,"luk":1978,"job":203,"ele":6,"def1":2200,"def2":2140,"name":"unit_name_10003","attr":1,"move":3,"ai_order":53,"db_id":517800500204,"cfg_id":10003,"skinid":1005,"skills":[50020,20088,20086],"crtdmg":0,"manaup":140,"dressid":21007,"passive":[21038,40003,20064,40003,70031,70032,70033,60001,60031,60033,60035,60034,60032,43001],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10003,"exc_dressid":20003,"attack_range":1,"hval":null,"obs_hp":null,"x":2,"y":1,"leader":0},{"lv":65,"star":1,"star2":4,"hp":2889,"atk":1623,"luk":959,"job":205,"ele":6,"def1":1187,"def2":1658,"name":"unit_name_10030","attr":2,"move":2,"ai_order":503,"db_id":520330300204,"cfg_id":10030,"skinid":0,"skills":[50180,20138,20139],"crtdmg":0,"manaup":140,"dressid":20061,"passive":[21023,20140,70301,70302,70303,43001],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10030,"exc_dressid":20053,"attack_range":3,"hval":null,"obs_hp":null,"x":2,"y":2,"leader":0},{"lv":65,"star":1,"star2":4,"hp":4283,"atk":1972,"luk":1348,"job":202,"ele":6,"def1":2226,"def2":2101,"name":"unit_name_10053","attr":1,"move":2,"ai_order":50,"db_id":519600500204,"cfg_id":10053,"skinid":0,"skills":[50276,50279,20227],"crtdmg":0,"manaup":140,"dressid":20024,"passive":[20052,40018,20228,40004,70531,70532,50278,70533,60001,60531,60533,60535,60534,60532,43001],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10053,"exc_dressid":20089,"attack_range":2,"hval":null,"obs_hp":null,"x":2,"y":0,"leader":0}],"my_common_skills":[],"customer_ai_myteam":null,"NpcLv":60,"NpcStar":1,"NpcDress":1,"NpcDressStar":1,"p2":1,"p1":57704400204,"p1_name":"銘矜","map":"12","ball":null,"seed":969,"buff":[],"isPVP":false,"cond1":10002,"first":1,"summon":null,"stageID":"54","weather":"1001","win_cond":10001,"isEnemyAI":true,"attr_rate":"0|0|0|0|0","map_max_x":9,"map_max_y":5,"is_bigmap":false,"tile_config":null,"lineup_allow":195,"miss_ref":null,"value_factor":28,"enemy_team_pms":[{"isNPC":true,"attack_range":1,"luk":1596,"passive":[],"lv":60,"avatarid":30018,"attr":1,"def1":1804,"atk":1283,"id":30055,"name":"教团卫士","isStand":0,"fix_skills":[30023],"move":1,"def2":522,"job":201,"ele":4,"skills":[],"hp":3638,"cfg_id":30055,"x":8,"y":4},{"isNPC":true,"attack_range":3,"luk":1148,"passive":[],"lv":60,"avatarid":30023,"attr":2,"def1":1044,"atk":1625,"id":30056,"name":"教团祭司","isStand":0,"fix_skills":[30024],"move":1,"def2":1596,"job":206,"ele":4,"skills":[],"hp":2415,"cfg_id":30056,"x":7,"y":3},{"isNPC":true,"attack_range":3,"luk":1834,"passive":[30034],"lv":60,"avatarid":30023,"attr":2,"def1":1610,"atk":1342,"id":30060,"name":"教团精英祭司","isStand":0,"fix_skills":[30024],"move":1,"def2":1655,"job":206,"ele":4,"skills":[],"hp":3280,"cfg_id":30060,"x":8,"y":2},{"isNPC":true,"attack_range":2,"luk":1566,"passive":[30033,30036],"lv":60,"avatarid":30018,"attr":1,"def1":1715,"atk":1566,"id":30059,"name":"教团精英卫士","isStand":0,"fix_skills":[30023],"move":1,"def2":1446,"job":202,"ele":4,"skills":[],"hp":3131,"cfg_id":30059,"x":6,"y":2},{"isNPC":true,"attack_range":3,"luk":1148,"passive":[],"lv":60,"avatarid":30023,"attr":2,"def1":1044,"atk":1625,"id":30056,"name":"教团祭司","isStand":0,"fix_skills":[30024],"move":1,"def2":1596,"job":206,"ele":4,"skills":[],"hp":2415,"cfg_id":30056,"x":7,"y":1},{"isNPC":true,"attack_range":1,"luk":1596,"passive":[],"lv":60,"avatarid":30018,"attr":1,"def1":1804,"atk":1283,"id":30055,"name":"教团卫士","isStand":0,"fix_skills":[30023],"move":1,"def2":522,"job":201,"ele":4,"skills":[],"hp":3638,"cfg_id":30055,"x":8,"y":0}],"is_boss":false,"boss_id":0,"hurt_add":0,"max_round":null,"max_cost":null,"lose_cond":20001,"pre_warning_cfg":null,"outer_npc":null,"tuto_draw":null,"mirror":null,"enemy_drawcard":null,"boss_skillid":null,"enemy_buff":null,"no_action":null,"no_ref":null,"scheck":false,"teamidx":"2","max_boss_hp":0}');

    BattleData.pms = battle_data
    BattleData.cmds = json_str

    SwitchToScene("BattleScene");--跳转到战斗场景

    --VerifyBattle(json_str,battle_data);

end

function PVPTestScene:OnParlorExpChange(data)
    
    local ep = UserParlorExp:New()
    ep:setData(data.data);

    print ('ep:getPct:' ..ep:getPct() )
end

function PVPTestScene:onLoginClick( )
    --print("onLoginClick")
    
    print("self.account.text:"..self.account.text)
    
    --[[GBLua.Instance():login( {account = self.account.text} , function ()

        UnityEngine.PlayerPrefs.SetString("account", self.account.text);
    end,function ()
        
    end)]]
    --getParlorRoomData

    GBLua.Instance():getParlorRoomData(GBLua.Instance().id,AsyncUI.action(function(data)

        
        GBLua.Instance():resetParlorHeros({10003 ,10001, 10006,10022 },AsyncUI.action(function ( )
            
            GBLua.Instance():getParlorExpItem(1,AsyncUI.action(function ()
                
            end, true, false) ,AsyncUI.action(function ()
                
            end, true, false))
            --[[
            GBLua.Instance():onParlorFriendClick(7200001 , 10001 , function ()
                
            end,function ()
                
            end)]]

        end, true, false),AsyncUI.action(function ( )
            
        end, true, false))
    end, true, false),AsyncUI.action(function ()
        
    end, true, false))
    
    --NetMgr:RequestAPI( api  , data , onsuccess , onfaild )

end

function PVPTestScene:onPVPClick()
    -- body
    -- SwitchToScene("BattleScene");--跳转到战斗场景
    NetMgr:CommonReq(
        GameConfig.OP.PvpRequest,
        {},
        AsyncUI.action(function(resp)
            local data = json.decode(resp.DataAsText)
            if data.code == "0" then
                print("match success")
            elseif data.code == "1" then
                print("Please Wait for Matching")
            end
        end, true, false),
        AsyncUI.action(function(resp)
            print("Net ERROR or Parameters ERROR")
        end, true, false)
    )
end

function PVPTestScene:onNormalBattle()
    -- snapshotLuaMemory()
    SwitchToScene("BattleScene") --跳转到战斗场景
end
function PVPTestScene:onAIBattle()
    BattleData.pms = {isEnemyAI = true}
    SwitchToScene("BattleScene") --跳转到战斗场景
end
--onAIBattle

function PVPTestScene:onGetRecord(msg)
    -- body ongetrecord
    local battleInfo = msg.rs

    BattleData.pms = battleInfo.data
    BattleData.cmds = battleInfo.cmds

    if self.iptSeed.text~="" then
        BattleData.pms.seed=tonumber(self.iptSeed.text)
        BattleData.pms.isMyTeamAI = true;
    end

    SwitchToScene("BattleScene") --跳转到战斗场景
end

function PVPTestScene:onReplayClick()
    -- body
    --local base_pms = json.decode(self.record_str)
    --base_pms.seed = self.battleLogic.base_seed;
    --local battledata = { data = base_pms , cmds = self.battleLogic.running_msgs }
    --local jsData = json.encode(battledata)

    NetMgr:RequestAPI("BattleRecording/loadRecording",{
        inc_id = tonumber(self.iptfiled.text)
    },AsyncUI.action(function(resp)
        
        --print("data_txt:"..resp.DataAsText);
        local data_txt = Util.Decompress(resp.Data);
        UnityEngine.Debug.Log("data_txt:"..data_txt)
        --print("data_txt:"..data_txt)
        local data = json.decode(data_txt)
        self:onGetRecord({rs=data.obj})
    end, true, false),AsyncUI.action(function ()
        
    end, true, false));

    --[[
    NetMgr:CommonReqApi(
        GameConfig.API.getRecordApi,
        {inc_id = tonumber(self.iptfiled.text)},
        function(resp)
            local data = json.decode(resp.DataAsText)

            self:onGetRecord({rs = data.data})
            print("resp.DataAsText:"..resp.DataAsText)
        end,
        function()
        end
    )]]
    --WebSocket.Instance():send({cmd = "getRecord", idx = tonumber(self.iptfiled.text)})
end

function PVPTestScene:onKeyTestClick()
    --http://192.168.2.249:9016
    --GameConfig.common_url = "http://192.168.2.99:22333";
    --local url = "http://192.168.2.25:6005/index/Api/getSkillDebugData"
    
    local testtype = "GameSkillDebugData"
    local stype = 1
    if "2" == string.trim(self.iptTestType.text) then
        testtype = "GameLevelDebugData"
        stype = 2
    end
    local testkey = testtype .. ":" .. self.iptCfgFiled.text
    local uid = NetMgr.id or 111
    -- NetMgr:CommonReq(
    Util.CreateHttpDelegate(
        -- GameConfig.OP.keyTest,
        GameConfig.BG_API_ADDRESS.."/getSkillDebugData",
        {key = testkey, stype = stype}, nil,
        AsyncUI.action(function(req, resp)
            if resp == nil then
            else
                print("key test data:" .. resp.DataAsText)
                local data = json.decode(resp.DataAsText)
                if tonumber( data.code ) == 0 then
                    BattleData.pms = data.data
                    SwitchToScene("BattleScene")
                else
                end
            end
        end, true, false),
        nil
    )
end

function PVPTestScene:onStoryTest()
    return AsyncUI.run(function()
    local storyid = 1
    if self.iptStory.text ~= "" then
        storyid = tonumber(self.iptStory.text)
    end
    local storyConroller = AsyncUI.new(StoryControllerLayer, self.canv.transform, AsyncUI.action(function()
            print("on story end")
        end, true, false), AsyncUI.action(function()
            print("on all story end")
        end, true, false))

    storyConroller:PlayStory(storyid, AsyncUI.action(function (  )
        print("no stroy on story end")
    end, true, false))

    end)
end



function PVPTestScene:testBattle()
    local org_print = print
    print = AsyncUI.action(function() end, true, false)
    local opstr = json.decode('[{"info":[{"y":3,"x":1,"id":1},{"y":2,"x":1,"id":2},{"y":2,"x":2,"id":3},{"y":1,"x":1,"id":4}],"flag":false,"cmd":"battleMsg","team":false,"bcmd":"reformation"},{"x":2,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-1,"sk_no":9},{"x":2,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-2,"sk_no":13},{"x":8,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-3,"sk_no":12},{"x":4,"team":false,"hero_id":1,"y":3,"cmd":"battleMsg","ai":-4,"bcmd":"moveto"},{"x":1,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-5,"sk_no":10},{"x":3,"team":false,"hero_id":2,"y":2,"cmd":"battleMsg","ai":-6,"bcmd":"moveto"},{"x":5,"team":false,"hero_id":3,"y":2,"cmd":"battleMsg","ai":-7,"bcmd":"moveto"},{"x":4,"team":false,"hero_id":4,"y":1,"cmd":"battleMsg","ai":-8,"bcmd":"moveto"},{"team":false,"cmd":"battleMsg","ai":-9,"bcmd":"roundend"},{"x":5,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-10,"sk_no":14},{"x":5,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-11,"sk_no":15},{"x":4,"team":false,"hero_id":1,"y":2,"cmd":"battleMsg","ai":-12,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":8,"cmd":"battleMsg","ai":-13,"bcmd":"attack"},{"x":8,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-14,"sk_no":16},{"team":false,"hero_id":2,"tgt_id":7,"cmd":"battleMsg","ai":-15,"bcmd":"attack"},{"x":7,"team":false,"hero_id":2,"y":3,"cmd":"battleMsg","ai":-16,"bcmd":"moveto"},{"x":5,"team":false,"hero_id":3,"y":0,"cmd":"battleMsg","ai":-17,"bcmd":"moveto"},{"x":6,"bcmd":"release_skill","team":false,"y":1,"cmd":"battleMsg","ai":-18,"sk_no":18},{"team":false,"hero_id":3,"tgt_id":8,"cmd":"battleMsg","ai":-19,"bcmd":"attack"},{"team":false,"hero_id":3,"tgt_id":10,"cmd":"battleMsg","ai":-20,"bcmd":"attack"},{"x":6,"team":false,"hero_id":3,"y":1,"cmd":"battleMsg","ai":-21,"bcmd":"moveto"},{"x":5,"team":false,"hero_id":4,"y":1,"cmd":"battleMsg","ai":-22,"bcmd":"moveto"},{"team":false,"hero_id":4,"tgt_id":5,"cmd":"battleMsg","ai":-23,"bcmd":"attack"},{"team":false,"cmd":"battleMsg","ai":-24,"bcmd":"roundend"},{"x":6,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-25,"sk_no":24},{"x":7,"bcmd":"release_skill","team":false,"y":0,"cmd":"battleMsg","ai":-26,"sk_no":20},{"x":5,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-27,"sk_no":22},{"x":4,"team":false,"hero_id":1,"y":1,"cmd":"battleMsg","ai":-28,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":5,"cmd":"battleMsg","ai":-29,"bcmd":"attack"},{"x":6,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-30,"sk_no":26},{"x":6,"team":false,"hero_id":2,"y":0,"cmd":"battleMsg","ai":-31,"bcmd":"moveto"},{"x":7,"bcmd":"release_skill","team":false,"y":0,"cmd":"battleMsg","ai":-32,"sk_no":28},{"team":false,"cmd":"battleMsg","ai":-33,"bcmd":"roundend"},{"x":6,"bcmd":"release_skill","team":false,"y":0,"cmd":"battleMsg","ai":-34,"sk_no":29},{"x":6,"bcmd":"release_skill","team":false,"y":0,"cmd":"battleMsg","ai":-35,"sk_no":30},{"x":4,"team":false,"hero_id":1,"y":4,"cmd":"battleMsg","ai":-36,"bcmd":"moveto"},{"x":8,"bcmd":"release_skill","team":false,"y":4,"cmd":"battleMsg","ai":-37,"sk_no":33},{"team":false,"hero_id":1,"tgt_id":11,"cmd":"battleMsg","ai":-38,"bcmd":"attack"},{"x":5,"team":false,"hero_id":1,"y":4,"cmd":"battleMsg","ai":-39,"bcmd":"moveto"},{"x":6,"team":false,"hero_id":2,"y":3,"cmd":"battleMsg","ai":-40,"bcmd":"moveto"},{"team":false,"hero_id":2,"tgt_id":11,"cmd":"battleMsg","ai":-41,"bcmd":"attack"},{"x":5,"team":false,"hero_id":3,"y":2,"cmd":"battleMsg","ai":-42,"bcmd":"moveto"},{"x":7,"team":false,"hero_id":4,"y":2,"cmd":"battleMsg","ai":-43,"bcmd":"moveto"},{"team":false,"hero_id":4,"tgt_id":12,"cmd":"battleMsg","ai":-44,"bcmd":"attack"},{"team":false,"cmd":"battleMsg","ai":-45,"bcmd":"roundend"},{"x":7,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-46,"sk_no":38},{"x":7,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-47,"sk_no":40},{"x":5,"bcmd":"release_skill","team":false,"y":4,"cmd":"battleMsg","ai":-48,"sk_no":37},{"x":4,"team":false,"hero_id":1,"y":3,"cmd":"battleMsg","ai":-49,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":12,"cmd":"battleMsg","ai":-50,"bcmd":"attack"},{"x":5,"team":false,"hero_id":2,"y":3,"cmd":"battleMsg","ai":-51,"bcmd":"moveto"},{"team":false,"hero_id":2,"tgt_id":12,"cmd":"battleMsg","ai":-52,"bcmd":"attack"}]');
    local data = json.decode('{"isP1":true,"p1":55800001,"my_common_skills":[10001,10003,10004,10005],"map_max_y":4,"stageID":201,"win_cond":10008,"first":1,"p2":1,"map_max_x":8,"summon":1060,"my_team_pms":[{"lv":8,"avatarid":10016,"y":3,"hp":257,"def2":67,"attack_range":3,"luk":42,"attr":1,"cfg_id":10016,"manaup":180,"atk":124,"job":204,"x":1,"passive":[21027,40005],"move":3,"def1":130,"tower_hp":10000,"skills":[20011,20012,20013],"db_id":373800001,"tower_up":0,"name":"unit_name_10016","dressid":20067},{"lv":7,"avatarid":10012,"y":2,"hp":310,"def2":68,"attack_range":1,"luk":40,"attr":1,"cfg_id":10012,"manaup":180,"atk":105,"job":201,"x":1,"passive":[21023,40015],"move":2,"def1":156,"tower_hp":10000,"skills":[20104,20105,20106],"db_id":373300001,"tower_up":0,"name":"unit_name_10012","dressid":20061},{"lv":7,"avatarid":10006,"y":2,"hp":257,"def2":112,"attack_range":2,"luk":36,"attr":1,"cfg_id":10006,"manaup":140,"atk":119,"job":202,"x":2,"passive":[20028,40013],"move":2,"def1":129,"tower_hp":10000,"skills":[20096,20046,20044],"db_id":373200001,"tower_up":0,"name":"unit_name_10006","dressid":20028},{"lv":7,"avatarid":10001,"y":1,"hp":264,"def2":90,"attack_range":3,"luk":39,"attr":1,"cfg_id":10001,"manaup":140,"atk":123,"job":204,"x":1,"passive":[21020,40017],"move":3,"def1":116,"tower_hp":10000,"skills":[20082,20085,20083],"db_id":373100001,"tower_up":0,"name":"unit_name_10001","dressid":20059}],"enemy_team_pms":[{"def1":94,"avatarid":30008,"y":4,"hp":193,"def2":86,"isStand":0,"attack_range":1,"luk":35,"attr":1,"cfg_id":30022,"skills":[],"fix_skills":[],"passive":[],"move":2,"x":6,"id":30022,"lv":6,"isNPC":true,"atk":92,"name":"AAAA","job":202},{"def1":84,"avatarid":30007,"y":3,"hp":180,"def2":64,"isStand":0,"attack_range":3,"luk":39,"attr":1,"cfg_id":30023,"skills":[],"fix_skills":[],"passive":[],"move":2,"x":7,"id":30023,"lv":6,"isNPC":true,"atk":101,"name":"BBBB","job":204},{"def1":84,"avatarid":30007,"y":1,"hp":180,"def2":64,"isStand":0,"attack_range":3,"luk":39,"attr":1,"cfg_id":30023,"skills":[],"fix_skills":[],"passive":[],"move":2,"x":7,"id":30023,"lv":6,"isNPC":true,"atk":101,"name":"CCCC","job":204},{"def1":94,"avatarid":30008,"y":0,"hp":193,"def2":86,"isStand":0,"attack_range":1,"luk":35,"attr":1,"cfg_id":30022,"skills":[],"fix_skills":[],"passive":[],"move":2,"x":6,"id":30022,"lv":6,"isNPC":true,"atk":92,"name":"DDDD","job":202}],"NpcLv":6,"weather":1001,"p1_name":"WTTT","seed":177,"cond1":10002,"lineup_allow":195,"value_factor":4,"buff":[],"ball":3,"isPVP":false,"isEnemyAI":true}')
    data.isP1 = true
    local _battleLogic = BattleLogic:New(data);
    --_battleLogic.isP1 = true;
    _battleLogic.debugServerStepDelegate = AsyncUI.action(function(info,msg)
        if msg ~= nil then
        end
        org_print(info)
    end, true, false);

    _battleLogic:startBattle();
    local cmds = opstr --json.decode(opstr);



    while( #_battleLogic.next_delegates > 0 )
    do
        _battleLogic:runLogicStep()
    end

    for i=1,#cmds do
        local cmd = cmds[i];
        _battleLogic:executeMsg(cmd);
        while( #_battleLogic.next_delegates > 0 )
        do
            _battleLogic:runLogicStep()
        end
    end

    local res = _battleLogic:getBattleResult();
    print = org_print
    UnityEngine.Debug.Log("res:"..json.encode(res ) ) 
end



function PVPTestScene:onBGMFastIn()
    local txt = self.ipt_bgmFadeTime1.text
    local time = 1.5
    if not string.IsNullOrEmpty(txt) then
        time = tonumber(txt)
    end
    self.bgmIndex = (self.bgmIndex + 1) % 2
    SoundUtil.instance():playBGM(self.bgmnames[self.bgmIndex + 1], time)
end

function PVPTestScene:onBGMSlowIn()
    local txt = self.ipt_bgmFadeTime2.text
    local time = 2.5
    if not string.IsNullOrEmpty(txt) then
        time = tonumber(txt)
    end
    self.bgmIndex = (self.bgmIndex + 1) % 2
    SoundUtil.instance():playBGM(self.bgmnames[self.bgmIndex + 1], time)
end

function PVPTestScene:onBGMFastOut()
    local txt = self.ipt_bgmFadeTime1.text
    local time = 1.5
    if not string.IsNullOrEmpty(txt) then
        time = tonumber(txt)
    end
    SoundUtil.instance():stopBGM(time)
end

function PVPTestScene:onBGMSlowOut()
    local txt = self.ipt_bgmFadeTime2.text
    local time = 2.5
    if not string.IsNullOrEmpty(txt) then
        time = tonumber(txt)
    end
    SoundUtil.instance():stopBGM(time)
end



AsyncUI.install(PVPTestScene, "Scenes.PVPTestScene", 1, true)
return PVPTestScene

local AsyncUI = require("Utils.AsyncUI")
local BattleScene = {
    atlas = nil,
    lockui = 0,
    isPVP = false,
    dragingHero = nil, --拖拽中的英雄
    dragingHeroTiles = nil, --拖拽的英雄的网格,
    pvpLeftMax = 60,
    canControlEnemy = false,
    girlDir = 0,
    isWarning = false,
    reformationEnd = false,
    aimUnits = {},
    skillWorkAero = {}, --记录可作用范围（显示中黄色的范围）
    lastSkillMouseOverTile = nil, --技能操作状态，记录之前悬浮的tile；
    isSkillAreoShow = false, --标记当前技能范围是否显示
    battleType = nil,
    skillDragFlag = true,
    opCancelShow = false,
    lastOpCancelShow = false
}

BattleScene.__index = BattleScene
local BuffConfig = import "...Config.BuffConfig"
local BattleLogic = import ".BattleScene.BattleLogic" --核心游戏类
--local AIManager = import ".BattleScene.AIManager"
local GameManager = import "..Common.GameManager"
local SDKManager = require("Utils.SDKManager")
local StoryScene = require("RetimeEngine.StoryScene")

--local json = require "cjson"
local BattleData = require "Scenes.BattleScene.BattleData"
local WeatherConfig = import "..Config.WeatherConfig"
local WebSocket = require("Utils.WebSocket")
local NetMgr = require("Utils.NetMgr")
local GameConfig = require("Common.GameConfig")
local UnitConfig = import("Config.UnitConfig")
local Ver = import ".BattleScene.Ver"
local StageCondConfig = import "..Config.StageCondConfig"
local List = import "Utils.List"
local RangeConfig = import("Config.RangeConfig")
local GuideDescConfig = import("Config.GuideDescConfig")
local TileObjConfig = import("Config.TileObjConfig")
local NpcConfig = import("Config.NpcConfig")
--显示层
local BattleHeroView = import ".BattleScene.BattleSceneView.BattleHeroView"
local SkillCardView = import ".BattleScene.BattleSceneView.SkillCardView"
local TileView = import(".BattleScene.BattleSceneView.TileView")
local BattleEmoj = import(".BattleScene.BattleSceneView.BattleEmoj")
local EventDispatcher = import("..Common.EventDispatcher")
local EdgeBorderView = import(".BattleScene.BattleSceneView.EdgeBorderView")
local PathLineView = import(".BattleScene.BattleSceneView.PathLineView")
local DamageView = import(".BattleScene.DamageView")
local UltCloseUp = import(".BattleScene.UltCloseUp")
local NewTurn = import(".BattleScene.NewTurn")
local HpItem = import(".BattleScene.HpItem")
local Indicator = import(".BattleScene.BattleSceneView.Indicator")
local BattleRand = import ".BattleScene.BattleRand"
local ObjectPool = import("..Utils.ObjectPool")
local Pool = import("..Utils.Pool")
local SkillInfo = import(".BattleScene.BattleSceneView.SkillInfo")
local BigHeadInfo = import(".BattleScene.BattleSceneView.BigHeadInfo")
local EnergyItem = import(".BattleScene.BattleSceneView.EnergyItem")
local ShowResultPve = import(".BattleScene.BattleSceneView.ShowResultPve")
local ShowResultPvp = import(".BattleScene.BattleSceneView.ShowResultPvp")
local ShowResultAsynPvp = import(".BattleScene.BattleSceneView.ShowResultAsynPvp")
local ShowResultPuppet = import(".BattleScene.BattleSceneView.ShowResultPuppet")
local BattleHeroInfo = import(".BattleScene.BattleSceneView.BattleHeroInfo")
local BattleRightType = import(".BattleScene.BattleSceneView.BattleRightType")
local BattleSetting = import(".BattleScene.BattleSceneView.BattleSetting")
local PrepareBattle = import(".BattleScene.BattleSceneView.PrepareBattle")
local Loading = import(".BattleScene.BattleSceneView.Loading")
local DragGirl = import(".BattleScene.BattleSceneView.DragGirl")
local TileTerrain = import(".BattleScene.BattleSceneView.TileTerrain")
local TileVertex = import(".BattleScene.BattleSceneView.TileVertex")
local TerrainInfoBox = import(".BattleScene.BattleSceneView.TerrainInfoBox")
local DontDestroy = import(".DontDestroy")
local RangeCalculator = import(".BattleScene.BattleSceneView.RangeCalculator")
local OperateCancel = import(".BattleScene.BattleSceneView.OperateCancel")
local StatisticRecordItem = import(".BattleScene.BattleSceneView.StatisticRecordItem")
local RepeatBattleBox = import("ControllerLayer.TwoStageBox.RepeatBattleBox")
local NewEnemyWarning = import(".BattleScene.BattleSceneView.NewEnemyWarning")
--显示层结束
local TeamLvupAnimLayer = require("ControllerLayer.TeamLvupAnimLayer")

local GBLua = require("Entity.GBLua")
local TutoConfig = require "Config.TutoConfig"
local LuaResManager = require("Utils.LuaResManager")
local StoryControllerLayer = require "ControllerLayer.StoryControllerLayer"
local StageConfig = require "Config.StageConfig"

local TutoMgr = import("ControllerLayer.TutoLayer.TutoMgr")
local AITuto = import(".BattleScene.BattleSceneView.AITuto")
local TutoLayer = import("ControllerLayer.TutoLayer")

local CommonListener = require("Common.CommonListener")
local SoundUtil = import("Utils.SoundUtil")
function BattleScene:New(onloadcomplete)
    local self = {}
    setmetatable(self, BattleScene)

    self._uiClass = BattleScene
    return AsyncUI.begin(self, "Scenes.BattleScene", AsyncUI.pack(), onloadcomplete)
end

function BattleScene:preload(oncomplete)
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
        "UI/battle_ui/Battle",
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
        "UI/tuto_ai/AI_Tuto",
        "UI/tuto_c/Tuto",
        "UI/tuto_handcamera/tuto_handcamera"
    }, oncomplete)
end

function BattleScene:afterpreload()


    LG.GB.LockUINum = 0;
    self.tuto_disabledcolision = {}
    local _uid = 1
    if GBIns ~= nil then
        _uid = GBIns.id
    end
    self.TimeScale = UnityEngine.PlayerPrefs.GetFloat("TimeScale")
    if self.TimeScale == 0 then
        self.TimeScale = 1
    end
    self.faild_retry_time = 0
    AsyncUI.instance(DontDestroy, "instance", false):resetUICam()
    --[[

    ]]
    GameManager.instance():addInstance("BattleScene", self)


    if BattleData.pms == nil then
        BattleData.pms = {}
    end


    --[[
    if BattleData.pms.tuto_chapter_stage == 1 then
        self.tuto_chapter_stage = BattleData.pms.tuto_chapter_stage
        
        BattleData.pms = json.decode('{"my_team_pms":[{"lv":1,"star":1,"star2":1,"hp":228,"atk":99,"luk":14,"job":202,"def1":119,"def2":84,"name":"unit_name_10006","attr":1,"move":2,"db_id":18000013,"cfg_id":10006,"skinid":0,"skills":[20096,20046,20044],"crtdmg":0,"dressid":20023,"passive":[],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10006,"attack_range":2,"x":2,"y":3},{"lv":1,"star":1,"star2":1,"hp":214,"atk":110,"luk":16,"job":204,"def1":101,"def2":79,"name":"unit_name_10001","attr":1,"move":3,"db_id":17800013,"cfg_id":10001,"skinid":0,"skills":[20082,20085,20083],"crtdmg":0,"dressid":20019,"passive":[20020,40005],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10001,"attack_range":3,"x":2,"y":2}],"my_common_skills":[10001,10003,10004,10005],"NpcLv":1,"p2":1,"p1":'..GBIns.id..',"p1_name":"특출의베카","map":2,"ball":null,"seed":763,"buff":[],"isPVP":false,"cond1":10002,"first":1,"summon":null,"stageID":101,"weather":1001,"win_cond":10001,"isEnemyAI":true,"attr_rate":"0|0|0|0|0","map_max_x":9,"map_max_y":5,"is_bigmap":false,"tile_config":null,"lineup_allow":195,"value_factor":null,"enemy_team_pms":[{"def1":70,"avatarid":30008,"hp":142,"def2":67,"isStand":0,"attack_range":1,"luk":14,"attr":1,"cfg_id":30015,"atk":69,"passive":[],"move":1,"lv":1,"id":30015,"fix_skills":[],"job":202,"isNPC":true,"name":"크웰러","skills":[],"x":6,"y":3},{"def1":70,"avatarid":30008,"hp":142,"def2":67,"isStand":0,"attack_range":1,"luk":14,"attr":1,"cfg_id":30015,"atk":69,"passive":[],"move":1,"lv":1,"id":30015,"fix_skills":[],"job":202,"isNPC":true,"name":"크웰러","skills":[],"x":6,"y":1}],"scheck":false,"teamidx":1,"physic":59,"physic_left":1586691720}');
        BattleData.pms.enemy_team_pms = json.decode('[{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":38,"cfg_id":30015,"x":7,"y":3},{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":38,"cfg_id":30015,"x":7,"y":1},{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":72,"cfg_id":30015,"x":6,"y":2},{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":38,"cfg_id":30015,"x":8,"y":2}]');
        
        BattleData.pms.isTuto = true;--教程关卡
        BattleData.pms.tuto_stage = 1;--移动教学 
        --BattleData.pms.skip_refor = true;
        BattleData.pms.seed = 222
    else
    ]]

    if BattleData.pms.isTuto then
        if BattleData.pms.tuto_stage == 1 then
            BattleData.pms.my_team_pms = json.decode('[{"ele":3,"lv":1,"star":1,"star2":1,"hp":228,"atk":99,"luk":14,"job":202,"def1":119,"def2":84,"name":"unit_name_10006","attr":1,"move":2,"db_id":18000013,"cfg_id":10006,"skinid":0,"skills":[20096,20046,20044],"crtdmg":0,"passive":[],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10006,"attack_range":2,"x":1,"y":3},{"lv":1,"star":1,"star2":1,"hp":155,"atk":79,"luk":16,"job":204,"ele":5,"def1":70,"def2":49,"name":"unit_name_10001","attr":1,"move":3,"ai_order":404,"db_id":10800115,"cfg_id":10001,"skinid":0,"skills":[20082,20085,20083],"crtdmg":0,"manaup":140,"dressid":null,"passive":[],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10001,"exc_dressid":null,"attack_range":3,"x":1,"y":2}]')
        elseif BattleData.pms.tuto_stage == 3 then
            BattleData.pms.my_team_pms = json.decode('[{"ele":3,"lv":1,"star":1,"star2":1,"hp":228,"atk":99,"luk":14,"job":202,"def1":119,"def2":84,"name":"unit_name_10006","attr":1,"move":2,"db_id":18000013,"cfg_id":10006,"skinid":0,"skills":[20096,20046,20044],"crtdmg":0,"passive":[],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10006,"attack_range":2,"x":2,"y":3},{"lv":1,"star":1,"star2":1,"hp":155,"atk":79,"luk":16,"job":204,"ele":5,"def1":70,"def2":49,"name":"unit_name_10001","attr":1,"move":3,"ai_order":404,"db_id":10800115,"cfg_id":10001,"skinid":0,"skills":[20082,20085,20083],"crtdmg":0,"manaup":140,"dressid":null,"passive":[],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10001,"exc_dressid":null,"attack_range":3,"x":2,"y":2}]')
        elseif BattleData.pms.tuto_stage == 4 then
            BattleData.pms.my_team_pms = json.decode('[{"ele":3,"lv":1,"star":1,"star2":1,"hp":228,"atk":99,"luk":14,"job":202,"def1":119,"def2":84,"name":"unit_name_10006","attr":1,"move":2,"db_id":18000013,"cfg_id":10006,"skinid":0,"skills":[20096,20046,20044],"crtdmg":0,"passive":[],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10006,"attack_range":2,"x":2,"y":4},{"lv":1,"star":1,"star2":1,"hp":155,"atk":79,"luk":16,"job":204,"ele":5,"def1":70,"def2":49,"name":"unit_name_10001","attr":1,"move":3,"ai_order":404,"db_id":10800115,"cfg_id":10001,"skinid":0,"skills":[20082,20085,20083],"crtdmg":0,"manaup":140,"dressid":null,"passive":[],"hurt_add":0,"tower_hp":10000,"tower_up":0,"avatarid":10001,"exc_dressid":null,"attack_range":3,"x":2,"y":2}]')
        end
    
    elseif GBIns ~= nil and GBIns:isRunningBattleTuto() then
        --[[
        BattleData.pms = json.decode('{"my_team_pms":[{"lv":1,"star":1,"star2":1,"hp":228,"atk":99,"luk":14,"job":202,"def1":119,"def2":84,"name":"unit_name_10006","attr":1,"move":2,"db_id":18000013,"cfg_id":10006,"skinid":0,"skills":[20096,20046,20044],"crtdmg":0,"dressid":20023,"passive":[20024,40007],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10006,"attack_range":2,"x":1,"y":3},{"lv":1,"star":1,"star2":1,"hp":214,"atk":110,"luk":16,"job":204,"def1":101,"def2":79,"name":"unit_name_10001","attr":1,"move":3,"db_id":17800013,"cfg_id":10001,"skinid":0,"skills":[20082,20085,20083],"crtdmg":0,"dressid":20019,"passive":[20020,40005],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10001,"attack_range":3,"x":1,"y":2}],"my_common_skills":[10001,10003,10004,10005],"NpcLv":1,"p2":1,"p1":'..GBIns.id..',"p1_name":"특출의베카","map":2,"ball":null,"seed":763,"buff":[],"isPVP":false,"cond1":10002,"first":1,"summon":null,"stageID":101,"weather":1001,"win_cond":10001,"isEnemyAI":true,"attr_rate":"0|0|0|0|0","map_max_x":9,"map_max_y":5,"is_bigmap":false,"tile_config":null,"lineup_allow":195,"value_factor":null,"enemy_team_pms":[{"def1":70,"avatarid":30008,"hp":142,"def2":67,"isStand":0,"attack_range":1,"luk":14,"attr":1,"cfg_id":30015,"atk":69,"passive":[],"move":1,"lv":1,"id":30015,"fix_skills":[],"job":202,"isNPC":true,"name":"크웰러","skills":[],"x":6,"y":3},{"def1":70,"avatarid":30008,"hp":142,"def2":67,"isStand":0,"attack_range":1,"luk":14,"attr":1,"cfg_id":30015,"atk":69,"passive":[],"move":1,"lv":1,"id":30015,"fix_skills":[],"job":202,"isNPC":true,"name":"크웰러","skills":[],"x":6,"y":1}],"scheck":false,"teamidx":1,"physic":59,"physic_left":1586691720}');
        BattleData.pms.enemy_team_pms = json.decode('[{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":38,"cfg_id":30015,"x":7,"y":3},{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":38,"cfg_id":30015,"x":7,"y":1},{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":72,"cfg_id":30015,"x":6,"y":2},{"isNPC":true,"attack_range":1,"luk":14,"passive":[],"lv":1,"avatarid":30008,"attr":1,"def1":70,"atk":69,"id":30015,"job":202,"fix_skills":[],"name":"クウェラー","def2":67,"move":1,"isStand":0,"skills":[],"hp":38,"cfg_id":30015,"x":8,"y":2}]');
        BattleData.pms.stage1forcetuto = true;
        BattleData.pms.seed = 222
        ]]

    end

    if BattleData.cmds == nil then
        BattleData.cmds = {}
    end

    if #BattleData.cmds > 0 then

        self.isRecord = true
    else
    end
    
    self.ai_noti = UnityEngine.PlayerPrefs.GetInt("AIGUIDENOTI", 1) == 1;

    self.asyn_pvp_record = BattleData.pms.asyn_pvp_record
    self.endless_trials_record = BattleData.pms.endless_trials_record
    self.real_pvp_record = BattleData.pms.real_pvp_record
    --是否播放录像
    self.playing_recording = self.asyn_pvp_record or self.endless_trials_record or self.real_pvp_record
    self.isAsynPVP=BattleData.pms.isAsynPVP
    --0 :not test 1: team test 2: char test
    self.testMode = BattleData.pms.testMode or 0
    self.recorder = {}
    
    local org_print = print
    self.org_print = print
    print = AsyncUI.action(function()
    end, true, false)

    self.oprating = {} --玩家操作，用来回放

    self.sending_msg_count = 0
    
    --[[
        true: 玩家是P2
        false: 玩家是P1
    ]]
    self.flag = BattleData.pms.flag or false
    local isP1 = not self.flag
    if self.asyn_pvp_record and GBIns.id == BattleData.pms.p2 then
        isP1 = false
    end
    self.ImP1 = isP1
    BattleData.pms.isP1 = isP1

    self.lock_ui_from = {}
    self.isPVP = BattleData.pms.isPVP or false
    self.isFirst = BattleData.pms.first

    if self.isRecord then
        
    end

    self.map = BattleData.pms.map or 0

    self.isTuto = BattleData.pms.isTuto
    self.tuto_stage = BattleData.pms.tuto_stage
    if self.isTuto then
        if self.tuto_stage == 1 then
            BattleData.pms.enemy_team_pms = {}
            BattleData.pms.enemy_cmd = {
                {bcmd = "roundend"},
                {bcmd = "roundend"}
            }
        elseif self.tuto_stage == 4 then
            BattleData.pms.enemy_team_pms = {
                {id = 30016, x = 4, y = 4, skills = {}, passive = {}, avatarid = 30007, attr = 1, hp = 112 , attack_range = 1 , ele = 4, lv = 1, isNPC = true},
                {id = 30016, x = 4, y = 3, skills = {}, passive = {}, avatarid = 30007, attr = 1, hp = 112 , attack_range = 1 , ele = 6, lv = 1, isNPC = true},
                {id = 30016, x = 4, y = 2, skills = {}, passive = {}, avatarid = 30007, attr = 1, hp = 86 , attack_range = 1 , ele = 6, lv = 1, isNPC = true},
                {id = 30016, x = 4, y = 1, skills = {}, passive = {}, avatarid = 30007, attr = 1, hp = 86 , attack_range = 1 , ele = 4, lv = 1, isNPC = true}
            }
        elseif self.tuto_stage == 3 then
            BattleData.pms.enemy_team_pms = {
                {id = 30016, x = 4, y = 3, skills = {}, passive = {}, avatarid = 30007, attr = 1, hp = 80 , attack_range = 1, lv = 1, isNPC = true},
                {id = 20001, x = 5, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1, hp = 72 , attack_range = 3, lv = 1, isNPC = true}
            }
        elseif self.tuto_stage == 2 then
            BattleData.pms.enemy_team_pms = {
                {id = 20001, x = 4, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1, hp = 72, lv = 1, isNPC = true}
            }
            BattleData.pms.enemy_cmd = {
                {bcmd = "moveto", hero_id = 2, x = 3, y = 1}
            }
        end
    elseif BattleData.pms.stage1forcetuto then
        BattleData.pms.enemy_cmd = {
            {bcmd = "add_tutoenemy"},
            {bcmd = "roundend"}
        }
    end

    

    self.battleLogic = BattleLogic:New(BattleData.pms)
    self.battleLogic.cor_transform = self.transform
    --场外npc需要定位信息
    self.battleLogic.tileManager.coverUnityPosition = handler(self,self.getUICameraPos)
    self.battleLogic.from_forcetuto = BattleData.pms.from_forcetuto --是否是强制教程
    if self.battleLogic.stageID == nil then
        self.battleLogic.stageID = 1;--教程关卡没有走服务器
    end
    self.canRepeat = true
    if self.isPVP or self.isTuto or self.isAsynPVP or self.isRecord then
        self.canRepeat = false
    else
        if GBIns then
            self.canRepeat = GBIns:canStageRepeat(self.battleLogic.stageID)
        else
            self.canRepeat = false
        end
    end

    self.isBigMap = self.battleLogic.isBigMap

    self.cnd1 = StageCondConfig.instance():getCfgWithID(self.battleLogic.win_cond or 10001)
    self.cnd2 = StageCondConfig.instance():getCfgWithID(self.battleLogic.cond or 10001)
    self.loseCond = StageCondConfig.instance():getCfgWithID(self.battleLogic.lose_cond or 20001)

    GlobalBattleType = self:getBattleType()

    if self.isRecord then
        server_print = org_print
        self.debug_msgs = ""
        self.debugvarify_msgs = {}
        self.battleLogic.debugServerStepDelegate = AsyncUI.action(function(_dginfo, __msg)
            local _info = {}
            _info.dginfo =  json.decode(_dginfo)
            _info.msg = __msg
            if __msg ~= nil then
                self.debug_msgs = self.debug_msgs .. json.encode(__msg)
                UnityEngine.Debug.Log(json.encode(__msg))
            end

            UnityEngine.Debug.Log(_dginfo)
            table.insert( self.debugvarify_msgs,  ( _info ) )
        end, true, false)
    else
        server_print = AsyncUI.action(function()
        end, true, false)
    end
    --加载英雄馆图集
    self.HeroAtlas = DD.HeroAtlas
    --[[
    LuaResManager:loadAtlas(
        "heroatlas",
        function(_prefab)
            local _go = newObject(_prefab)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            local tr = _go.transform
            for i = 1, tr.childCount do
                local tt = tr:GetChild(i - 1)
                self.HeroAtlas[tt.gameObject.name] = tt:GetComponent("Image").sprite
                --print(tt.gameObject.name);
            end
        end
    )
    ]]
    --加载英雄馆图集
    self.SkillAtlas = DD.SkillAtlas
    --[[
    LuaResManager:loadAtlas("skillatlas",
    function(_prefab)
        local _go = newObject(_prefab);
        _go.transform.localPosition = Vector3.zero;
        _go.transform.localScale = Vector3.one;
        local tr=_go.transform;
        local tr=_go.transform;
        for i=1,tr.childCount do
            local tt=tr:GetChild(i-1);
            self.SkillAtlas[tt.gameObject.name]=tt:GetComponent("Image").sprite;
        end
    end);
    ]]
    self.record_str = json.encode(BattleData.pms)
    self.camera_state = "none" --UICamera状态机
    --self.control_state = "none" --简单状态机状态 
    self.control_state = "MoveINIng" --简单状态机状态
    if self.isTuto then
        self.control_state = "tutorial_waiting"
    elseif self.playing_recording then
        self.control_state = "asyn_pvp_record" --播放录像， 不可以控制
    end

    self.frames = 0 --帧
    self.old_frame = 0 --老的帧 ， 方便AI排查是否出错
    self.jufeng_list = {}
    self.pkg = 1 --包的编号
    self.ai_msgid = 0 --AI消息标号
    self.ai_callback_cache = {}
     --AI缓存回调
    self.isAuto = false --自动战斗

    self.critiTws = {}
    --关闭摄像机
    
    self.default_uicamera = getUICamera()
    local uic = self.default_uicamera.gameObject--:SetActive(false)--:GetComponent("Camera").enabled = false
    uic.name = "BattleSceneUICamera"
    uic:GetComponent("Camera").enabled = false

    --加载战斗UI框架
    LuaResManager:loadRes(
        "battle_ui",
        "Battle",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)

            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            self.transform = _go.transform
            self.cvs_transform = self.transform:Find("CVS")

            self.uipanel = _go

            AsyncUI.instance(TutoLayer, "instance", false, self.cvs_transform);
            TutoBox:setCurrentScene("BattleScene")
            if self.isTuto then
                TutoBox:show(false)
                self.tuto_step = 0
            end
            self.test_skill_btn = self.uipanel.transform:Find("CVS/Skills/Skill")
            self.test_skill_btn = self.test_skill_btn.gameObject
            self.test_skill_btn:SetActive(false);
            self.test_go_skills = self.uipanel.transform:Find("CVS/Skills")
            self.skills_list = {}
            self.skillNoList = {}
            self.tempNewSkillCard = {}

            self.skipTutoBtn = Util.FindChild(_go.transform, "skipTuto").gameObject
            self.skipTutoBtn:GetComponent("Button").onClick:AddListener(AsyncUI.action(function()
                local func = AsyncUI.action(function()
                    if self.battleLogic.from_forcetuto then
                        TutoBox:CloseAllTuto()
                        LG.GB.LockUINum = 0;
                        EMPTYLOADING = true
                        LuaFramework.RuntimeScenes.Load("LoadingScene")
                        emptyLoadingFunc = AsyncUI.action(function()
                            if self.tuto_stage == 1 then
                                --强制教程第二关
                                GBIns:saveTuto(
                                    "stg1",
                                    AsyncUI.action(function()
                                        BattleData.pms = {}
                                        BattleData.pms.isTuto = true --教程关卡
                                        BattleData.pms.tuto_stage = 3 --移动教学
                                        BattleData.pms.from_forcetuto = true --是否是强制教程
                                        SwitchToScene("BattleScene")
                                        -- local st =
                                        --     StoryScene:New(
                                        --         getRootPos(),
                                        --     "tutorial/StageTuto/stage-1-end",
                                        --     function()
                                                
                                        --     end
                                        -- )
                                        -- st:registerFuncWithName(
                                        --     "Continue",
                                        --     function(_onend)
                                        --         BattleData.pms = {}
                                        --         BattleData.pms.isTuto = true --教程关卡
                                        --         BattleData.pms.tuto_stage = 3 --移动教学
                                        --         BattleData.pms.from_forcetuto = true --是否是强制教程
                                        --         st:EndStory()
                                        --         SwitchToScene("BattleScene")
                                        --         --_onend()
                                        --     end
                                        -- )
                                        -- st:registerFuncWithName(
                                        --     "Cancel",
                                        --     function(_onend)
                                        --         st:EndStory()
                                        --         GBIns:saveTuto(
                                        --             "stg4",
                                        --             function()
                                        --                 --保存教程状态
                                        --                 SwitchToScene("MainScene")
                                        --             end,
                                        --             function()
                                        --             end,
                                        --             true
                                        --         )
                                        --     end
                                        -- )
                                    end, true, false),
                                    AsyncUI.action(function()
                                    end, true, false),
                                    true
                                )
                            elseif self.tuto_stage == 3 then
                                GBIns:saveTuto(
                                    "stg3",
                                    AsyncUI.action(function()
                                        --保存教程状态
                        
                                        BattleData.pms = {}
                                        BattleData.pms.isTuto = true --教程关卡
                                        BattleData.pms.tuto_stage = 4 --移动教学
                                        BattleData.pms.from_forcetuto = true --是否是强制教程
                                        SwitchToScene("BattleScene")
                                        -- local st =
                                        --     StoryScene:New(
                                        --         getRootPos(),
                                        --         "tutorial/StageTuto/stage-2-end",
                                        --         function()
                                        --         end
                                        -- )
                                        -- st:registerFuncWithName(
                                        --     "Continue",
                                        --     function(_onend)
                                        --         BattleData.pms = {}
                                        --         BattleData.pms.isTuto = true --教程关卡
                                        --         BattleData.pms.tuto_stage = 4 --移动教学
                                        --         BattleData.pms.from_forcetuto = true --是否是强制教程
                                        --         st:EndStory()
                                        --         SwitchToScene("BattleScene")
                                        --     end
                                        --     )
                                        --     st:registerFuncWithName(
                                        --         "Cancel",
                                        --         function(_onend)
                                        --             st:EndStory()
                                        --             GBIns:saveTuto(
                                        --                 "stg4",
                                        --                 function()
                                        --                     --保存教程状态
                                        --                     SwitchToScene("MainScene")
                                        --                 end,
                                        --                 function()
                                        --                 end,
                                        --                 true
                                        --             )
                                        --         end
                                        --     )
                                        end, true, false),
                                        AsyncUI.action(function()
                                        end, true, false),
                                        true
                                    )
                            elseif self.tuto_stage == 4 then
                                AsyncUI.new(StoryScene, getRootPos(), "tutorial/StageTuto/stage-3-end", AsyncUI.action(function()
                                        GBIns:saveTuto(
                                            "stg4",
                                            AsyncUI.action(function()
                                                --保存教程状态
                                                SwitchToScene("MainScene")
                                            end, true, false),
                                            AsyncUI.action(function()
                                            end, true, false),
                                            true
                                        )
                                    end, true, false))
                            end
                        end, true, false)
                    end
                end, true, false)

                PopTalkBox:ShowContent(10058, func)
                -- SwitchToScene("MainScene")
            end, true, false))

            local test_btns = {}
            local btn_card = Util.FindChild(_go.transform, "btn_testskill")
            local _jbcard = btn_card:GetComponent("JButton")
            _jbcard:SetOnClickLuaCallback(handler(self, self.onDebugNewskillclick))

            local id_input = Util.FindChild(_go.transform, "input_skillid")
            id_input = id_input.gameObject

            self.id_input = id_input:GetComponent("InputField")
            table.insert(test_btns, btn_card)
            table.insert(test_btns, id_input.transform)
            --保存录像
            local btn_saverecode = Util.FindChild(_go.transform, "btn_saverecode")
            local _jbsave = btn_saverecode:GetComponent("JButton")
            _jbsave:SetOnClickLuaCallback(handler(self, self.onSaveRecordClick))

            --[[local btn_saveop = Util.FindChild(_go.transform, "btn_saveop")
            local _jbbtn_saveop = btn_saveop:GetComponent("JButton")
            _jbbtn_saveop:SetOnClickLuaCallback(handler(self, self.onSaveOPClick))]]
            table.insert(test_btns, btn_saverecode)
            local btn_nextrecord = Util.FindChild(_go.transform, "btn_nextrecord")
            local _jbnext = btn_nextrecord:GetComponent("JButton")
            _jbnext:SetOnClickLuaCallback(handler(self, self.onNextClick))
            table.insert(test_btns, btn_nextrecord)
            local btn_fillCost = Util.FindChild(_go.transform, "btn_fillCost")
            local _jbfill = btn_fillCost:GetComponent("JButton")
            _jbfill:SetOnClickLuaCallback(handler(self, self.onFillCostClick))

            table.insert(test_btns, btn_fillCost)
            --打印debug 数据 btn_debugrand

            local btn_debugrand = Util.FindChild(_go.transform, "btn_debugrand")
            local _jbdebug = btn_debugrand:GetComponent("JButton")
            _jbdebug:SetOnClickLuaCallback(handler(self, self.onDebugNumClick))

            table.insert(test_btns, btn_debugrand)
            local btn_nocrit = Util.FindChild(_go.transform, "btn_nocrit")
            local _jbnocrit = btn_nocrit:GetComponent("JButton")
            _jbnocrit:SetOnClickLuaCallback(handler(self, self.onNoCritClick))

            table.insert(test_btns, btn_nocrit)
            local btn_debuginfo = Util.FindChild(_go.transform, "btn_debuginfo")
            local _jbdebuginfo = btn_debuginfo:GetComponent("JButton")
            _jbdebuginfo:SetOnClickLuaCallback(handler(self, self.onDebugInfoClick))
            table.insert(test_btns, btn_debuginfo)
            local btn_snapshot = Util.FindChild(_go.transform, "btn_snapshot")
            local _jbsnapshot = btn_snapshot:GetComponent("JButton")
            _jbsnapshot:SetOnClickLuaCallback(handler(self, self.onSnapShotClick))
            table.insert(test_btns, btn_snapshot)

            local btn_unlimited_move = Util.FindChild(_go.transform, "btn_unlimited_move")
            local _jbum = btn_unlimited_move:GetComponent("JButton")
            _jbum:SetOnClickLuaCallback(handler(self, self.onUnlimitMoveClick))
            table.insert(test_btns, btn_unlimited_move)

            local btn_print_target = Util.FindChild(_go.transform, "btn_print_target")
            local _jbpn = btn_print_target:GetComponent("JButton")
            _jbpn:SetOnClickLuaCallback(handler(self, self.onPrintTargetClick))
            table.insert(test_btns, btn_print_target)

            for tk, tb in pairs(test_btns) do
                
                tb.gameObject:SetActive(UnityEngine.Application.isEditor)
                --tb.gameObject:SetActive(false)
            end

            self.BGCam = self.uipanel.transform:Find("BGCam"):GetComponent("Camera")
            self.PopCam = self.uipanel.transform:Find("PopCam"):GetComponent("Camera")
            self.tr_units=self.uipanel.transform:Find("Units")
            self:ResetScreenCamera();
            self.UICam = self.uipanel.transform:Find("UICam"):GetComponent("Camera")
            self.UIBlur = self.UICam.transform:GetComponent("SuperBlur")

            self.opCancel = self.cvs_transform:Find("opCancel").gameObject
            self.opCancel:SetActive(false)

            self.operateCancel = OperateCancel:New(self.cvs_transform:Find("operateCancel"), AsyncUI.action(function()
                --[[if self.control_state == "hero_confirm_control" then
                    local tile = self.tileManager:getTile(self.current_hero.x, self.current_hero.y)
                    self.current_hero.view:preMoveToTile(tile)
                end
                ]]
                self:simpleFSM({cmd = "drag_operateCancel"})
                --self:onEnterNoneState()
            end, true, false), self.UICam)
            self.operateCancel.gameObject:SetActive(false)

            self.FxRoot = self.uipanel.transform:Find("Fx")

            local deathgo = self.FxRoot:Find("siwang").gameObject
            self.deathPool = ObjectPool:New(deathgo, 44, self.FxRoot, 5)

            self.cvsGO = self.uipanel.transform:Find("CVS").gameObject
            self.popCvs = self.uipanel.transform:Find("PopCVS")

            self.go_black= self.uipanel.transform:Find("PopCVS/Black").gameObject
            self.go_black:SetActive(false);

            self.goElementIntro = self.popCvs:Find("ElementBox").gameObject
            self.goElementIntro:SetActive(false)

            local elementBtn = self.cvsGO.transform:Find("Round/btnElement")
            elementBtn:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function()
                self:blurUI(true, true)
                self.goElementIntro:SetActive(true)
            end, true, false))
            
            self.goElementIntro.transform:Find("big/white"):GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:blurUI(false, true)
                self.goElementIntro:SetActive(false);
            end, true, false))

            if self.isBigMap then
                -- self.cvsGO:GetComponent("Canvas").sortingOrder = 26
            end

            self.round_go = self.cvsGO.transform:Find("Round")

            self.round_go.gameObject:SetActive(not self.battleLogic.from_forcetuto)
            self.skipTutoBtn:SetActive(self.battleLogic.from_forcetuto)
            self.skipTutoBtn:SetActive(false)

            --天气
            self.tianqi_icon = self.cvsGO.transform:Find("Round/weathericon"):GetComponent("Image")
            self.weatherText = self.cvsGO.transform:Find("Round/weathert"):GetComponent("Text")
            if self.battleLogic.weather_cfg ~= nil then
                self.weatherText.text = self.battleLogic.weather_cfg.name
                if DD.SkillAtlas ~= nil and DD.SkillAtlas:ContainsKey(self.battleLogic.weather_cfg.icon) then
                    -- self.tianqi_icon:SetNativeSize()
                    self.tianqi_icon.sprite = DD.SkillAtlas:get_Item(self.battleLogic.weather_cfg.icon)
                end
            end
            local btn_weather = self.tianqi_icon:GetComponent("JButton")
            btn_weather:SetOnClickLuaCallback(handler(self, self.ShowTrrainInfo))
            local terrainTr = self.popCvs:Find("TerrainInfoBox")
            self.terrainInfoBox = TerrainInfoBox:New(terrainTr, self, handler(self, self.blurUI))

            self.dragGirl = DragGirl:New(self.cvsGO.transform:Find("DragGirl").gameObject)
            self.dragGirl:EndDrag()

            local ucut = self.cvsGO.transform:Find("UltCloseUp")

            self.UltCloseUp = UltCloseUp:New(ucut)

            local Damage_t = self.uipanel.transform:Find("HpCVS/Dmg")
            self.damageView = DamageView:New(Damage_t)

            self.go_baoji = self.cvsGO.transform:Find("Baoji_Ui").gameObject
            self.go_baoji:SetActive(false)

            self.tr_skillName = self.cvsGO.transform:Find("SkillFloat")
            if self.isBigMap then
                -- self.tr_skillName:GetComponent("Canvas").sortingOrder = 25
            end
            self.tex_skillName = self.cvsGO.transform:Find("SkillFloat/t"):GetComponent("Text")
            self.tr_skillName.gameObject:SetActive(false)

            local _atlas = {}

            local atas = self.cvsGO.transform:Find("Atlas")

            for i = 0, atas.childCount - 1 do
                local img = atas:GetChild(i):GetComponent("Image")
                -- print( 'Atlas - ' .. img.name .. ':' , img.sprite )
                _atlas[img.name] = img.sprite
            end

            self.Atlas = _atlas

            local loading = self.uipanel.transform:Find("LoadingCVS/Loading")
            self.loading = Loading:New(loading.gameObject)

            local new_turn = self.cvsGO.transform:Find("NewTurn")
            self.newTurn = NewTurn:New(new_turn, self)

            local hpRoot = self.cvsGO.transform:Find("HpRoot")
            self.hpRoot = hpRoot
            hpRoot.gameObject:SetActive(false)
            if self.isBigMap then
                -- self.hpRoot:GetComponent("Canvas").sortingOrder = 30
            end

            local hpPf = hpRoot:Find("pf").gameObject
            self.hpPool = ObjectPool:New(hpPf, 46, hpRoot)

            local skillInfoTr = self.uipanel.transform:Find("CVS/SkillInfo")
            local skillinfo = SkillInfo:New(self, skillInfoTr)
            self.SkillInfo = skillinfo

            local skv = SkillCardView:New(self, self.test_skill_btn, self.test_go_skills.transform, skillinfo)
            skv.go:SetActive(false)
            self.skillPool = Pool:New(skv, 20, 5)
            skv = nil

            self.t_round = self.cvsGO.transform:Find("Round/t1"):GetComponent("Text")
            self.t_roundMax = self.cvsGO.transform:Find("Round/t2"):GetComponent("Text")

            local dragLineManager = self.cvsGO.transform:Find("DragLineManager"):GetComponent("DragLineManagerUgui")
            self.DragLineManager = dragLineManager
            --  = dragLineManager;
            self.cvsGO.transform:Find("Heads").gameObject:SetActive(true)
            --我方头像
            local hl = self.cvsGO.transform:Find("Heads/LInfo").gameObject
            self.LBigHead = BigHeadInfo:New(self, hl, true)
            self.LBigHead:MakeEnter(1)
            --敌方头像
            local hr = self.cvsGO.transform:Find("Heads/RInfo").gameObject
            self.RBigHead = BigHeadInfo:New(self, hr, false)
            self.RBigHead:MakeEnter(1)

            --我方能量点
            self.Energy_L = {}
            for i = 1, 3 do
                local _go = self.cvsGO.transform:Find("LEnergy/Energys/energy" .. tostring(i - 1)).gameObject
                local el = EnergyItem:New(_go)
                _go.transform:SetAsFirstSibling()
                table.insert(self.Energy_L, el)
            end
            self.go_Energyt_L = self.cvsGO.transform:Find("LEnergy").gameObject
            self.Energyt_L = self.cvsGO.transform:Find("LEnergy/Cost/residue"):GetComponent("Text")
            self.Energyt_L_num = self.cvsGO.transform:Find("LEnergy/Cost/num"):GetComponent("Text")
            self.EnergyL = 0

            --能量恢复
            --self.lb_next_cost = self.cvsGO.transform:Find("LEnergy/Cost/lb_next_cost"):GetComponent("Text")
            --self.lb_next_cards = self.cvsGO.transform:Find("LEnergy/Cost/lb_next_cards"):GetComponent("Text")

            

            --跳过回合
            self.skipBtn = self.cvsGO.transform:Find("SkipBtn")
            local _jb = self.skipBtn:GetComponent("JButton")
            _jb:SetOnClickLuaCallback(handler(self, self.OnClickSkip))
            self.skip_anim = self.skipBtn:GetComponent("Animator")
            self.go_skip_my = {}
            for i = 1, 4 do
                local _g = self.skipBtn.transform:Find("start/s/s" .. tostring(i)).gameObject
                _g:SetActive(false)
                table.insert(self.go_skip_my, _g:GetComponent("Animator"))
            end
            self.go_all_skip_my = self.skipBtn.transform:Find("start/top").gameObject
            self.go_all_skip_my:SetActive(false)
            self.img_skipBtn = self.skipBtn:GetComponent("Image")

            self.isShowSkipBtn = true
            self.tw_skips = {}
            self.isMyRound = true
            self.anyAllyActive = false

            --结算
            local resGo = self.cvsGO.transform:Find("ResultPve").gameObject
            self.ResultPve = ShowResultPve:New(self, resGo, handler(self, self.onPveEnd),GBIns:isClean())
            --pvp结算
            local pvpGo = self.cvsGO.transform:Find("Result").gameObject
            self.ResultPvp =
                ShowResultPvp:New(
                self,
                pvpGo,
                AsyncUI.action(function()
                    -- LG.GB.Instance:ReloadMain();
                    SwitchToScene("MainScene")
                end, true, false)
            )
            --异步pvp结算
            local asnypvpGo = self.cvsGO.transform:Find("ResultAsynPvp").gameObject
            self.ResultAsnyPvp =
                ShowResultAsynPvp:New(
                self,
                asnypvpGo,
                AsyncUI.action(function()
                    -- LG.GB.Instance:ReloadMain();
                    SwitchToScene("MainScene")
                end, true, false)
            )
            --Puppet pvp 结算
            local puppetGo = self.cvsGO.transform:Find("ResultPuppet").gameObject
            self.ResultPuppet =
                ShowResultPuppet:New(
                self,
                puppetGo,
                AsyncUI.action(function()
                    -- LG.GB.Instance:ReloadMain();
                    SwitchToScene("MainScene")
                end, true, false)
            )
            

            --角色详情
            local bhgo = self.cvsGO.transform:Find("BattleHeroInfo").gameObject
            self.HInfo = BattleHeroInfo:New(self, bhgo)
            -- self.HInfo.gameObject:SetActive(true)
            self.HInfo.gameObject:SetActive(false)

            --进场
            self.prepareBattle = self.cvsGO.transform:Find("PrepareBattle").gameObject
            self.PBattle = PrepareBattle:New(self, self.prepareBattle,self.battleLogic.isBigMap)

            self.WinBar = self.cvsGO.transform:Find("WinBar").gameObject
            self.WinBar:SetActive(false)
            if isENChannel() then
                if getCurrentLan() == "English" then
                    self.WinBar_t = self.cvsGO.transform:Find("WinBar/text")
                    self.WinBar_t.transform.localPosition = Vector3(-380,96,0)

                end
            end
            --self.skipBtn:GetComponent("Animator");

            --右边的功能按钮
            self.RightBtns = {}
            self.rightBtnGo = self.cvsGO.transform:Find("rightBtns").gameObject
            
            --self.rightBtnGo:SetActive(false);
            
            --重复战斗
            self.repeatBtn = self.cvsGO.transform:Find("rightBtns/repeatBtn")
            self.repeatAnim = self.repeatBtn:GetComponent("Animator")
            self.repeatBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onRepeatClick))
            self.repeatTxt = self.repeatBtn:Find("set/tt"):GetComponent("Text")

            --时间倍率
            local bttgo = self.cvsGO.transform:Find("rightBtns/spdBtn").gameObject
            self.btnTimeScale = BattleRightType:New(bttgo)
            bttgo:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnTimeScaleClick))
            table.insert(self.RightBtns, self.btnTimeScale)
            self.timeScaleArr = {1, 1.4, 2.5}
            self.battleSpd = UnityEngine.PlayerPrefs.GetInt(self:GetBattleSpdKey(), 0)
            local curShift = self.battleSpd + 1
            self.TimeScale = self.timeScaleArr[curShift]
            self.RightBtns[1].isSet = true
            self.RightBtns[1]:changeSpd(curShift == 1, curShift)

            if UnityEngine.Application.isEditor and IS_EDITING == true and BattleData.repeatCount > 0 then
                -- if GBIns and GBIns.id == 447900004 then
                    self.TimeScale = 40
                -- end
            end
            UnityEngine.Time.timeScale = self.TimeScale
            
            --设置
            local btsgo = self.cvsGO.transform:Find("rightBtns/SettingBtn").gameObject
            self.SettingBtn = BattleRightType:New(btsgo)
            btsgo:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnClickSetting))
            table.insert(self.RightBtns, self.SettingBtn)
            --自动
            local btago = self.cvsGO.transform:Find("rightBtns/AutoActionBtn").gameObject
            self.AutoActionBtn = BattleRightType:New(btago)
            btago:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnClickAutoAct))
            table.insert(self.RightBtns, self.AutoActionBtn)
            self.AutoActionImg = btago:GetComponent("Image")
            self.AutoLockImg = self.cvsGO.transform:Find("rightBtns/AutoActionBtn/img").gameObject
            self.AutoLockImg:SetActive(false)
            --[[
            --等级不够隐藏自动战斗
			self.AutoLockImg:SetActive(GB.LvInfo.Lv < AssetMgr.GConfig.AutomaticUnlock);
			--pvp隐藏自动战斗
			if  CurBattle.BattleType == BattleType.PVP then	
				Instance.ShowAuto(false);
            end
            self.AutoActionImg.sprite = Atlas["auto1"];
            ]]
            self.RightBtns[3].isSet = true
            self.RightBtns[3]:Close()
            --危险区域

            local btwgo = self.cvsGO.transform:Find("rightBtns/waringBtn").gameObject
            self.WaringBtn = BattleRightType:New(btwgo)
            btwgo:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnClickWaringBtn))
            table.insert(self.RightBtns, self.WaringBtn)

            self.RightBtns[4].isSet = true
            self.RightBtns[4]:Close()

            --设置界面
            -- local setgo = self.cvsGO.transform:Find("Setting").gameObject
            local setgo = self.popCvs:Find("Setting").gameObject
            self.setting = BattleSetting:New(self, setgo, handler(self, self.onSurrender), handler(self, self.afterSet), handler(self, self.blurUI))

            --pvp
            self.tr_waitUI = self.cvsGO.transform:Find("PvpWait")
            self.sliderPvpWait = self.tr_waitUI:GetComponent("Slider")
            self.tr_waitUI.gameObject:SetActive(false)

            self.pvpObjs = self.cvsGO.transform:Find("PvpObjs").gameObject
            self.pvp_name1 = self.pvpObjs.transform:Find("name1"):GetComponent("Text")
            self.pvp_name2 = self.pvpObjs.transform:Find("name2"):GetComponent("Text")
            self.go_pvpTime = self.pvpObjs.transform:Find("Time").gameObject
            self.txt_pvpTime = self.go_pvpTime.transform:Find("tt"):GetComponent("Text")
            self.sdPvpTime = self.go_pvpTime.transform:GetComponent("Slider")
            -- self.sdPvpTime.maxValue = self.pvpLeftMax * 1.4 * 10

            self.pvpObjs:SetActive(false)
            self.pvpLeftTime = 0

            self.BossObjs = self.cvsGO.transform:Find("BossObjs").gameObject
            self.bossHpSlider = self.BossObjs.transform:Find("hpSlider"):GetComponent("Slider")
            self.bossHpNum = self.BossObjs.transform:Find("hpNum"):GetComponent("Text")
            self.damageWindow = self.BossObjs.transform:Find("damageWindow").gameObject
            self.toBossDamage = self.damageWindow.transform:Find("num"):GetComponent("Text")

            self.BossObjs:SetActive(false)

            --目标点
            self.winPoint = self.transform:Find("BG/tutoAim1")
            self.winPoint2 = self.transform:Find("Fx/tutoAim2")
            self.wpPos = nil
            self.wpPos2 = nil

            self.tileSelectGo = self.transform:Find("BG/TileSelect").gameObject

            local terrain = self.transform:Find("CVS/terrain").gameObject
            self.tileTerrian = TileTerrain:New(terrain)
            

            self.tileSelectGo:SetActive(false)

            if self.battleLogic.isBigMap then
                self.tileSelectGo.layer = 0;
                local trans = self.tileSelectGo:GetComponentsInChildren(typeof(UnityEngine.Transform))
                for i = 0, trans.Length - 1 do
                    trans:GetValue(i).gameObject.layer = 0;
                end
                self.tileSelectGo.transform.localScale = Vector3(self.tileSelectGo.transform.localScale.x * 1.1,self.tileSelectGo.transform.localScale.x * 1.1,self.tileSelectGo.transform.localScale.z)
            end

            self.markAtlas = {}
            local ss = self.transform:Find("BG/SkillRotateBorder")
            self.markAtlas["b0"] = ss:Find("b0"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["b1"] = ss:Find("b1"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["b21"] = ss:Find("b21"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["b22"] = ss:Find("b22"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["b3"] = ss:Find("b3"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["b4"] = ss:Find("b4"):GetComponent("SpriteRenderer").sprite

            ss = self.transform:Find("BG/Mark")
            self.TileRoot = ss
            if self.isBigMap then
                self.TileRoot.localScale = Vector3(0.56, 0.56, 1)
                self.TileRoot.gameObject.layer = 0
            end

            -- self.colorMarkPool = ObjectPool:New(ss:Find("pf").gameObject,nil, ss)
            self.markAtlas["s0"] = ss:Find("s0"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["s1"] = ss:Find("s1"):GetComponent("SpriteRenderer").sprite

            ss = self.transform:Find("BG/EdgeBorder")
            self.markAtlas["m1"] = ss:Find("m1"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["m21"] = ss:Find("m21"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["m22"] = ss:Find("m22"):GetComponent("SpriteRenderer").sprite
            self.markAtlas["m3"] = ss:Find("m3"):GetComponent("SpriteRenderer").sprite

            ss = self.transform:Find("BG/WarnningBorder")
            
            self.warnningGo = ss.gameObject
            local pf = ss:Find("pf").gameObject
            if self.isBigMap then
                self.warnningGo.layer = 0
                pf.layer = 0
                ss.localScale = Vector3(0.56, 0.56, 1)
                ss.localPosition = Vector3(0, 0, 13)
                pf.transform.localScale = Vector3(1.15, 1.15, 1)
                pf:GetComponent("SpriteRenderer").sortingOrder = 15 - self.battleLogic.GredY
            end
            self.edgeWarnningBorderPool = ObjectPool:New(pf, 100, ss)
            self.warnningGo:SetActive(true)

            ss = self.transform:Find("BG/YueshuBorder")
            local pf = ss:Find("pf").gameObject
            if self.isBigMap then
                ss.gameObject.layer = 0
                pf.layer = 0
                ss.localScale = Vector3(0.56, 0.56, 1)
                ss.localPosition = Vector3(0, 0, 13)
                pf.transform.localScale = Vector3(1.15, 1.15, 1)
                pf:GetComponent("SpriteRenderer").sortingOrder = 15 - self.battleLogic.GredY
            end
            self.edgeRestraintBorderPool = ObjectPool:New(pf, 100, ss)
            self.restraintGo = ss.gameObject
            self.restraintGo:SetActive(true)

            self.edgeBorderPool = {self.edgeWarnningBorderPool, self.edgeRestraintBorderPool}

            self.edgeWarnningVertices = {}
            self.edgeRestraintVertices = {}
            self.edgeVertices = {}
            self.edgeVertices[1] = self.edgeWarnningVertices
            self.edgeVertices[2] = self.edgeRestraintVertices
			
			
            self.statisticGo = self.cvsGO.transform:Find("statisticObj").gameObject;
            self.txtAverageDamage = self.statisticGo.transform:Find("summary/averageDamage"):GetComponent("Text")
            self.txtTotalDamage = self.statisticGo.transform:Find("summary/totalDamage"):GetComponent("Text")
            self.txtOneTrunDamage = self.statisticGo.transform:Find("summary/oneTrunDamage"):GetComponent("Text")

            self.recordList = self.statisticGo.transform:Find("recordsList"):GetComponent("SuperScrollViewController");
            self.recordContent = self.statisticGo.transform:Find("recordsList/Mask/List"):GetComponent("RectTransform")
            self.recordContentRect = self.recordContent:GetComponent("RectTransform").rect
            self.recordItem = self.statisticGo.transform:Find("recordItem").gameObject
            self.recordList:NewScroll(
                self.recordItem, 
                #self.recorder , 
                AsyncUI.action(function (Tr_item , _ItemId)
                    self:onRefreshRecord(Tr_item, _ItemId + 1)
                end, true, false));

            if self.testMode == 0 then
                self.statisticGo:SetActive(false)
            end


            --pvp表情
            self.battleEmoj=BattleEmoj:New(self.cvsGO.transform:Find("EmojObjs"),AsyncUI.action(function (pms)
                self:sendPvpMsg({
                    cmd = "OnReceivePvpEmoj",
                    pms=pms
                });
            end, true, false), self);
			

            --大地图不在视口内的角色头像
            self.headIconRoot = self.cvs_transform:Find("headIconRoot")
            self.leftHIPanel = self.headIconRoot:Find("left");
            self.rightHIPanel = self.headIconRoot:Find("right");
            self.topHIPanel = self.headIconRoot:Find("top");
            self.bottomHIPanel = self.headIconRoot:Find("bottom");
            local headIconGo = self.headIconRoot:Find("headIcon").gameObject
            self.headIconPool = ObjectPool:New(headIconGo, 4, self.headIconRoot)
			
			
        end, true, false)
    )

    self.t_roundMax.text = self.battleLogic:getMaxRound()/2

    --加载背景
    LuaResManager:loadBg(
        self.map,
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)

            self.bg_root = self.uipanel.transform:Find("BG")
            _go.transform:SetParent(self.bg_root.transform)
            _go.transform.localPosition = Vector3(0, 0.87, 3)
            if tonumber(self.map) == 18 then
                _go.transform.localPosition = Vector3(0, 1.2, 2.85)
            end
            
            _go.transform.localScale = Vector3(0.9, 0.9, 1)
            if UnityEngine.Screen.width/UnityEngine.Screen.height > MAX_RESOLUTION then
                _go.transform.localScale = Vector3(0.95, 0.9, 1)
            end
            
            _go.transform.localEulerAngles = Vector3(-20, 0, 0)

            self.bg_img=_go:GetComponent("SpriteRenderer");

            if self.battleLogic.isBigMap then --大地图背景
                _go.transform.localPosition = Vector3(3.8, 1.7,12)
                _go.transform.localScale = Vector3(0.65, 0.6, 1)
                _go.transform.localEulerAngles = Vector3(0, 0, 0)
                _go.layer = 0;
                local trans_go = _go:GetComponentsInChildren(typeof(UnityEngine.Transform))
                for i = 0, trans_go.Length - 1 do
                    trans_go:GetValue(i).gameObject.layer = 0;
                end--[[]]
            end

        end, true, false)
    )

    --加载loading
    -- LuaResManager:loadRes(
    --     "battle_loading",
    --     "Loading",
    --     function (_prefab)
    --         local _go = newObject(_prefab)

    --         self.loading = Loading:New(_go)
    --         _go.transform:SetParent(self.cvsGO.transform)
    --         -- _go.gameObject:SetActive(false)
    --     end
    -- )

    --battle_test_ui

    self.room_ready = false --玩家是否准备好了

    --消息
    self.battleMsgs = {}

    --操作
    self.isPostResult = false
    self.lockui = 0
    self.lockui_anim_card = 0 --锁定卡不放
    self.dragingHero = nil
    self.dragingHeroTiles = nil

    if UnityEngine.Application.isEditor then
        self.battleLogic.isEditor = true
        self.isEditor = false
    end
    self.battleLogic.isRecord = self.isRecord
    --debug_newskill

    if BattleData.cache_msg ~= nil then --已经执行了的步骤 用于断线重连
        
        --断线重连逻辑， 先开始游戏， 运行已经运行的脚本
        self.battleLogic:startBattle() --开始游戏

        while( #self.battleLogic.next_delegates > 0 )
        do
            self.battleLogic:runLogicStep()
        end

        for i=1,#BattleData.cache_msg do
            local cmd = BattleData.cache_msg[i];
            self.battleLogic:executeMsg(cmd);
            while( #self.battleLogic.next_delegates > 0 )
            do
                self.battleLogic:runLogicStep()
            end
        end
        -- 再初始化显示层
        self:initViewLayer()

        if self.battleLogic.state == "reformation" then
            --self:onEnterReformationDelegate
            coroutine.start(
            AsyncUI.action(function()
                -- body
                if not AsyncUI.step(1) then return end
                self:onEnterReformationDelegate();
            end, true, false), self.transform)
        end

        --把改显示的显示出来
        self.hero_root.gameObject:SetActive(true)
        self.hpRoot.gameObject:SetActive(true)
        
        self.AutoActionBtn.gameObject:SetActive(false);



        if self.flag == self.battleLogic.flag then
            EventDispatcher.instance():dispatchEvent("onNewCards", self.battleLogic.skill_cards )--发送卡的消息
        else
            
        end

        self:ShowSkipBtn( self.flag == self.battleLogic.flag )

        local last_pkg = BattleData.cache_msg[#BattleData.cache_msg];
        self.pkg = last_pkg.pkg + 1 --BattleData.cache_msg[#BattleData.cache_msg];
        --刷新包， 直接加入房间
        self:onLoginSuccess()
        for i=1,#self.battleLogic.heros do
            local bhero = self.battleLogic.heros[i];

            for bhbk,bhb in pairs(bhero.buffs) do
                EventDispatcher.instance():dispatchEvent("onNewBuffAdd", {buff = bhb})--刷新buff
            end
        end
        
        BattleData.cache_msg = nil;

    else
        --正常逻辑， 先初始化显示层，再开始游戏
        self:initViewLayer()
        self.battleLogic:startBattle() --开始游戏
    end


    if self.battleLogic.isBoss then
        self:OnRefreshBossHP();
    end

    --警告范围计算器
    self.rangeCal = RangeCalculator:New(self.tileManager)

    self:ShowSetting(false);

    if not self.isPVP then
        if not self.isAsynPVP then
            self.RightBtns[3]:MakeSelectWithPms(not GameConfig.pveAuto)
        end
    end



    -- self.battleLogic:runLogicStep()
    self.fsmcallbacks = {}
    self.fsmcallbacks["onEnterskill_control"] = handler(self, self.onEnterSkillControlState)
    self.fsmcallbacks["onLeaveskill_control"] = handler(self, self.onLeaveSkillControl)

    self.fsmcallbacks["onEnterhero_control"] = handler(self, self.onEnterHeroControl)
    self.fsmcallbacks["onLeavehero_control"] = handler(self, self.onLeaveHeroControl)

    self.fsmcallbacks["onLeavehero_drag_start"] = handler(self, self.onLeaveHeroControl)
    self.fsmcallbacks["onLeaveAuto"] = handler(self, self.onLeaveAuto)
    --onLeaveAuto
    self.fsmcallbacks["onEnterhero_confirm_control"] = handler(self, self.OnEnterPreMoveTrigger)
    self.fsmcallbacks["onLeavehero_confirm_control"] = handler(self, self.OnLeavePreMoveTrigger)

    self.fsmcallbacks["onEnterreformation"] = handler(self, self.onEnterReformation)

    self.fsmcallbacks["onEventonCardDragStart"] = handler(self, self.onEventonCardDragStart)
    self.fsmcallbacks["onEventonCardDraging"] = handler(self, self.onEventonCardDraging)
    self.fsmcallbacks["onEventonCardDragend"] = handler(self, self.onEventonCardDragend)
    self.fsmcallbacks["onEventonCardDragcancel"] = handler(self, self.onEventonCardDragend)
    --onCardDragcancel
    self.fsmcallbacks["onEventroundend"] = handler(self, self.onEventonCardDragend)

    
    self.fsmcallbacks["onEventondrag_tocancel"] = handler(self, self.onEventondrag_tocancel)

    self.root = UnityEngine.GameObject.New()

    self.dragingHero = nil
    self.mouseDragHeroOverTile = nil

    --移动后需要改变选择单位的状态
    self.changeAliyAfterMoveFMS = nil

    local ld = self.root:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    --[[self.aimanager =
        AIManager:New(
        {
            tileManager = self.tileManager,
            battleLogic = self.battleLogic,
            sendToBattle = handler(self, self.sendToBattle)
        }
    )]]
    if self.isPVP then
        --[[if WebSocket.Instance():isLogin() then

        end]]
        self.pvpObjs:SetActive(true)
        if self.ImP1 then
            self.pvp_name1.text = BattleData.pms.p1_name
            self.pvp_name2.text = BattleData.pms.p2_name
        else
            self.pvp_name1.text = BattleData.pms.p2_name
            self.pvp_name2.text = BattleData.pms.p1_name
        end

    --加入房间
    --WebSocket.Instance():send({cmd="JoinRoom" , room_id=BattleData.roomid });
    end

    --检查胜利点
    self:CheckWinPoint()

    -- snapshotLuaMemory()
    --[[
    local min = 999
    local max = 0
    local maxName = ""
    local minName = ""
    local temp = {}
    function printSortingOrder(go)    
        local renderer = nil
        if go:GetComponent("Canvas") ~= nil then
            renderer = go:GetComponent("Canvas")
        elseif go:GetComponent("SpriteRenderer") ~= nil then
            renderer = go:GetComponent("SpriteRenderer")
        elseif go:GetComponent("Renderer") then
            renderer = go:GetComponent("Renderer")
        end

        if renderer then
            local orderNum = renderer.sortingOrder
            if orderNum < min then
                min = orderNum
                minName = go.name
            end
            if orderNum > max then
                max = orderNum 
                maxName = go.name
            end
            table.insert( temp, {name = go.name, order = orderNum})
        end

        local tr = go.transform
        local childCount = go.transform.childCount
        for i = 1, childCount do
            local child = tr:GetChild(i - 1).gameObject
            printSortingOrder(child)
        end
    end
    printSortingOrder(self.transform.gameObject)
    table.sort( temp, function(a, b)
        return a.order > b.order
    end)
    for k, v in pairs(temp) do
        print("name:" .. v.name .. " sortingorder:" .. v.order)
    end
    print("max order:" .. maxName .. " " .. max)
    print("min order:" .. minName .. " " .. min)
    ]]

    --全局监听
    self.commonListener = CommonListener:New(self.transform)

    return self

end

function BattleScene:afterSet( )
    -- if self.isPVP then
        self.battleEmoj:setEmojAlpha()
    -- end
end

function BattleScene:onRepeatClick( )
    return AsyncUI.run(function()
    if BattleData.repeatCount > 0 then
        PopTalkBox:ShowContentTex("", GetUITransTex(10827), AsyncUI.action(function()
            BattleData.repeatCount = 0
            BattleData.repeatMax = 0
            self:OnClickAutoAct()
            self:refreshRepeat()
        end, true, false))
    else
        self.rebox = AsyncUI.new(RepeatBattleBox, self.battleLogic.stageID, 1, true, AsyncUI.action(function()
            if self.battleLogic.state == "reformation" then
                self.PBattle:ClickConfirm()
            end
            self:OnClickAutoAct()
            self:refreshRepeat()

            self.rebox:Show(false)
        end, true, false))
    end

    end)
end

function BattleScene:refreshRepeat()
    if BattleData.repeatCount > 0 then
        self.repeatAnim:SetInteger("state", 1)
        self.repeatTxt.text = GetUITransTex(10894)
    else
        self.repeatAnim:SetInteger("state", 0)
        self.repeatTxt.text = GetUITransTex(10893)
    end
end

function BattleScene:onEventondrag_tocancel()
    --UnityEngine.Debug.Log("onEventondrag_tocancel");
end

--重置摄像机
function BattleScene:ResetScreenCamera()



    local w = UnityEngine.Screen.width;
    local h = UnityEngine.Screen.height;
    local oldPer = 16.0 / 9.0;
    Cam3DFieldOfView = 60;
    Cam3DFieldOfView_TileScaleX=62;--编队的size
    Cam3DFieldOfView_TileScaleY=56;--编队的size
    CamHEROScale = 1
    Cam3DFieldOfView_Scale=1
    local per = w / h;
    
    local per_17_9 = 17.0 / 9.0;
    if per >= per_17_9 then
        Cam3DFieldOfView= 54;
        CamHEROScale = 1.00
    elseif per < oldPer then
    
        --填写固定比例

        --4:3   1.3333
        local per_4_3 = 4.0 / 3.0;
        --ipadPro   1.333984375
        local per_ipadPro = 2732 / 2048;
        --ipadPro 11寸   1.414
        local per_ipadPro11 = 2388/1668;
        --3:2   1.5
        local per_3_2 = 3.0 / 2.0;
        --16:10  8:5   1.6
        local per_16_10 =16.0 / 10.0;
        --1360:820  136:91   1.6
        local per_1360_820 = 1360.0 / 820.0;

        if per <= per_4_3 then
        
            self.tr_units.localScale=Vector3(0.75,0.75,1);
            --BattleController.BGCam.fieldOfView = 75;
            Cam3DFieldOfView= 75;
            Cam3DFieldOfView_Scale=0.75
            Cam3DFieldOfView_TileScaleX=80;--编队的size
            Cam3DFieldOfView_TileScaleY=73;--编队的size
        elseif per <= per_ipadPro then
            self.tr_units.localScale=Vector3(0.75,0.75,1);
            --BattleController.BGCam.fieldOfView = 75;
            Cam3DFieldOfView= 75;
            Cam3DFieldOfView_Scale=0.75
            Cam3DFieldOfView_TileScaleX=80;--编队的size
            Cam3DFieldOfView_TileScaleY=73;--编队的size
        elseif per <= per_ipadPro11 then
            self.tr_units.localScale=Vector3(0.75,0.75,1);
            --BattleController.BGCam.fieldOfView = 75;
            Cam3DFieldOfView= 71;
            Cam3DFieldOfView_Scale=0.75
            Cam3DFieldOfView_TileScaleX=80;--编队的size
            Cam3DFieldOfView_TileScaleY=73;--编队的size
        elseif per <= per_3_2 then
            self.tr_units.localScale=Vector3(0.8,0.8,1);
            --BattleController.BGCam.fieldOfView = 68;
            Cam3DFieldOfView=68;
            Cam3DFieldOfView_Scale=0.8
            Cam3DFieldOfView_TileScaleX=73;--编队的size
            Cam3DFieldOfView_TileScaleY=66;--编队的size
        elseif per <= per_16_10 then
        
            --BattleController.BGCam.fieldOfView = 66;
            Cam3DFieldOfView=66;
            Cam3DFieldOfView_Scale=1
        elseif per <= per_1360_820 then
        
            --BattleController.BGCam.fieldOfView = 63;
            Cam3DFieldOfView=63;
            Cam3DFieldOfView_Scale=1
        end

    end

    self.BGCam.fieldOfView=Cam3DFieldOfView;

    
end


function BattleScene:onLeaveHeroControl( )
    self:sendPvpMsg({
        cmd = "OnEnemyHeroClickLeave" 
    });
    
    self:ShowOperateCancel(false)
end

function BattleScene:onEnterHeroControl(msg)
    self:sendPvpMsg({
        cmd = "OnEnemyHeroClick",
        hero_id = msg.hero.hero_id
    });
    self:ShowOperateCancel(true)
end


function BattleScene:onEventonCardDragStart(msg)

    self.skill_drag_start = true;
    
    self:startSkillDrag(msg.card)
end

function BattleScene:onEventonCardDraging(msg)
    if not self.skill_drag_start then
        return
    end
    
    local skillcard = msg.card
    if self.dragPos ~= nil then
        
        if skillcard:isRockerSkill() then
            local rockerdir = self:computeVirtualRockerDir()
            if rockerdir ~= nil then
                -- print("rockerdir is " .. rockerdir)
                skillcard:setSkillAimByRocker(rockerdir)
            end
        end
        self:UpdateDragLine()
    end
end

function BattleScene:onEventonCardDragend(msg)
    if not self.skill_drag_start then
        return
    end
    self.skill_drag_start = false
    
    self.dragPos = nil
    self.startDragPos = nil
    self.DragLineManager.StaticEndDrag()

end

-- 显示右侧按钮
function BattleScene:ShowSetting(b)
    self.SettingBtn.gameObject:SetActive(b)
    self.AutoActionBtn.gameObject:SetActive(b)
    self.WaringBtn.gameObject:SetActive(b)
    self.btnTimeScale.gameObject:SetActive(b)
    local showRepeat = b and self.canRepeat
    self.repeatBtn.gameObject:SetActive(showRepeat)
    if showRepeat then
        self:refreshRepeat()
    end

    if self.isPVP or self.battleLogic.isMyTeamAI then
        self.AutoActionBtn.gameObject:SetActive(false)
    end
end

--点击自动
function BattleScene:OnClickAutoAct()
    --[[
    if (GB.LvInfo.Lv < AssetMgr.GConfig.AutomaticUnlock)
    {
        PopBox.Insatnce.ShowPop(20001, AssetMgr.GConfig.AutomaticUnlock.ToString());
        return;
    }
    ]]
    --自动战斗
    --self.isAuto = (not self.isAuto)
    if self.isRecord then
    --return;
    end
    self:simpleFSM({cmd = "auto_click"})
    --[[
    if self.isAuto and #self.battleMsgs == 0 and self.battleLogic.state == "playstate" then
        self.battleLogic:startAI( self.flag ,nil );
        --self.AutoActionImg.sprite = Atlas["auto2"];
    else
        --self.AutoActionImg.sprite = Atlas["auto1"];
    end
    ]]
end

--AI触发器
function BattleScene:aiTrigger()
    -- body
    if #self.battleMsgs == 0 and self.battleLogic.state == "playstate" and self.lockui == 0 and self.battleLogic.flag == self.flag and self.sending_msg_count == 0 then
        return false
    end
    return true
end

function BattleScene:onEnterAuto()
    --kkk
    self:switchFSMToState("Auto")
    if self.control_state == "Auto" then
        self.isAuto = true
        self.RightBtns[3]:MakeSelectWithPms(not self.isAuto)
        UnityEngine.PlayerPrefs.SetInt("BattleAuto", 1)
        if not self.isPVP and not self.isAsynPVP then
            GameConfig.pveAuto = true
        end

        self:trigeAI()
    else
    end
end

function BattleScene:trigeAI()
    if self.aiTr ~= nil then
        coroutine.stop(self.aiTr)
        self.aiTr = nil
    end

    self.aiTr =
        coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.step(1) then return end

            coroutine.waitWhile(handler(self, self.aiTrigger))
            --self.battleLogic:startAI( self.flag ,nil );

            --self:executeMsg(msg,onend)
            if self.isAuto and self.battleLogic.current_msg == nil then
                self.battleLogic:startAI(self.flag, nil)
            end
        end, true, false), self.transform
    )
end

function BattleScene:onAutoStateAutoClick()
    if BattleData.repeatCount > 0 then
        return
    end

    self.isAuto = false
    self.RightBtns[3]:MakeSelectWithPms(not self.isAuto)
    UnityEngine.PlayerPrefs.SetInt("BattleAuto", -1)
    if not self.isPVP and not self.isAsynPVP then
        GameConfig.pveAuto = false
    end
    self:onEnterNoneState()
end

function BattleScene:onLeaveAuto()
    --self.isAuto = false;
end

--点击危险区域
function BattleScene:OnClickWaringBtn()
    self.RightBtns[4]:MakeSelect()
    --if not self.isWarning then
    self.isWarning = not self.isWarning

    if self.isWarning then
        self:RefeshEnemyWarnningRange()
    else
        self:ResetAllWarnningMark()
        self:SyncTileMarks(1)
    end
end

function BattleScene:onUnitMoved(bh)
    self:RefeshEnemyWarnningRange()
    if bh:isMe() then
        self:popSkillCards()
        self:resetSkillsCache()
    end
end

function BattleScene:RefeshEnemyWarnningRange()
    if self.isWarning then
        self:MarkWarrningRng()
        self:MarkEdgeBorder(handler(self, self.CheckWarnningEdge), TileColor.TileEnemy, 1)
        self:SyncTileMarks(1)
    end
end

function BattleScene:ResetAllTempWarnningMark()
    for k, t in pairs(self.tileManager.tiles) do
        t.TempWarnningMark = TileMark.None
    end
end

function BattleScene:MarkWarrningRng()
    self:ResetAllWarnningMark()
    local moveRng = List:New("tile")
    local list = List:New("tile")
    local list2 = List:New("tile")

    for k, v in ipairs(self.battleLogic.heros) do
        if not v:isMe() and not v:isDead() then
            list:Clear()
            moveRng:Clear()
            self:ResetAllTempWarnningMark()

            local moveAbleTiles = v:getMoveAbleTiles()
            for _k, tile in pairs(moveAbleTiles) do
                tile.WarnningMark = TileMark.CanMove
                tile.TempWarnningMark = TileMark.CanMove
            end

            self:MarkWarnningPingARng(moveAbleTiles ,v) 
        end
    end
end

function BattleScene:MarkWarnningPingARng(range, unit)
    if unit == nil then
        return
    end

    if not unit:isAttackAble(self.battleLogic.flag) then
        return
    end

    local pa = nil
    local ar = nil
    for k, t in pairs(self.tileManager.tiles) do
        if t.TempWarnningMark ~= TileMark.CanMove and (t.x ~= unit.x or t.y ~= unit.y) then
        else
            pa = {
                unit = unit,
                ID = unit.attack_range,
                center = t,
                dir = 0,
                var = 0
            }
            -- RangeParam:New(unit, unit.rng, t, 0, 0)
            ar = self:GetPARange(pa)

            for i, v in ipairs(ar) do
                v.WarnningMark = TileMark.CanAtk
            end
        end
    end
end

function BattleScene:GetPARange(rp)
    local tiles = {}
    if rp.center == nil then
        return tiles
    end

    if self.rangeCal.rangeHandlers[tostring(rp.ID)] then
        return self.rangeCal.rangeHandlers[tostring(rp.ID)](rp)
    end

    return self.rangeCal:RngDefault(rp)
end

function BattleScene:MarkEdgeBorder(checkFunc, color, type)
    table.clearDic(self.edgeVertices[type])

    local tiles = List:New("tile")

    for k, t in pairs(self.tileManager.tiles) do
        if (checkFunc(t)) then
            tiles:Add(t)
        end
    end

    local sname = {"m1", "m21", "m22", "m3"}
    local vertex = nil
    local left = 0
    local right = 0
    for i = 1, tiles:Count() do
        local t = tiles[i]
        left = t.x
        right = t.x + 1
        if not self.ImP1 then
            left = t.x + 1
            right = t.x
        end
        --左下
        vertex = self:GetVertex(left, t.y, type)
        if vertex then
            self.edgeVertices[type][vertex.uid] = vertex
        end
        --右下
        vertex = self:GetVertex(right, t.y, type)
        if vertex then
            self.edgeVertices[type][vertex.uid] = vertex
        end
        --左上
        vertex = self:GetVertex(left, t.y + 1, type)
        if vertex then
            self.edgeVertices[type][vertex.uid] = vertex
        end
        --右上
        vertex = self:GetVertex(right, t.y + 1, type)
        if vertex then
            self.edgeVertices[type][vertex.uid] = vertex
        end
    end

    local t = nil
    local bd = nil
    local up1, up2, down1, down2, sum
    for k, tv in pairs(self.edgeVertices[type]) do
        up1, up2, down1, down2, sum = 0, 0, 0, 0, 0
        left = tv.x - 1
        right = tv.x
        if not self.ImP1 then
            left = tv.x
            right = tv.x - 1
        end

        t = self.tileManager:getTile(left, tv.y)
        if checkFunc(t) then
            up1 = 1
        end
        t = self.tileManager:getTile(right, tv.y)
        if checkFunc(t) then
            up2 = 1
        end
        t = self.tileManager:getTile(left, tv.y - 1)
        if checkFunc(t) then
            down1 = 1
        end
        t = self.tileManager:getTile(right, tv.y - 1)
        if checkFunc(t) then
            down2 = 1
        end

        sum = up1 + up2 + down1 + down2
        if type == 1 then
            bd = tv.warnningBorder
        elseif type == 2 then
            bd = tv.restraintBorder
        end

        bd.color = TileColor.Invisible
        -- 全空
        if sum == 0 then
            --全不空
            bd:Reset("", 0)
        elseif sum == 4 then
            bd:Reset("", 0)
        else
            bd.color = color
            --空三个 m1
            if sum == 1 and down2 == 1 then
                bd:Reset(sname[1], 0)
            elseif sum == 1 and down1 == 1 then
                bd:Reset(sname[1], 270)
            elseif sum == 1 and up1 == 1 then
                bd:Reset(sname[1], 180)
            elseif sum == 1 and up2 == 1 then
                --空2个order
                bd:Reset(sname[1], 90)
            elseif sum == 2 then
                -- 空1个
                if down1 == 1 and down2 == 1 then
                    bd:Reset(sname[2], 0)
                elseif up2 == 1 and down2 == 1 then
                    bd:Reset(sname[2], 90)
                elseif up1 == 1 and up2 == 1 then
                    bd:Reset(sname[2], 180)
                elseif up1 == 1 and down1 == 1 then
                    bd:Reset(sname[2], 270)
                elseif up1 == 1 and down2 == 1 then
                    bd:Reset(sname[3], 0)
                elseif up2 == 1 and down1 == 1 then
                    bd:Reset(sname[3], 90)
                end
            elseif sum == 3 then
                if up2 == 0 then
                    bd:Reset(sname[4], 0)
                elseif up1 == 0 then
                    bd:Reset(sname[4], 90)
                elseif down1 == 0 then
                    bd:Reset(sname[4], 180)
                elseif down2 == 0 then
                    bd:Reset(sname[4], 270)
                end
            end
        end
    end
end




--接受/拒绝 好友pvp的监听
function BattleScene:onFriendPvp(cmd)
    local data=cmd.data;
    --战斗中自动拒绝
    GBIns:setFriendPvpInvite(data.id,2,
    AsyncUI.action(function(data)
        
    end, true, false),
    AsyncUI.action(function()
        logError("拒绝pvp失败");
    end, true, false)
    )

end
--接受/拒绝 休闲pvp的监听
function BattleScene:onInvitePvp(cmd)
    local data=cmd.data;
    RealPvpBox:Show(true,2,data,nil,nil,true)


   --[[ --战斗中自动拒绝
    GBIns:setInvitePvp(data.id,2,
    function(data)
        
    end,
    function()
        logError("拒绝pvp失败");
    end
    )
    --]]

end


function BattleScene:GetVertex(x, y, type)
    if x < 0 or x >= table.length(self.rangeVertices[type]) then
        return nil
    end

    if y < 0 or y >= table.length(self.rangeVertices[type][x]) then
        return nil
    end

    return self.rangeVertices[type][x][y]
end

function BattleScene:CheckWarnningEdge(t)
    return t ~= nil and (t.WarnningMark == TileMark.CanMove or t.WarnningMark == TileMark.CanAtk)
end

function BattleScene:WarnningBorder()
end

function BattleScene:SyncTileMarks(type)
    local t = nil
    for x = 0, self.tileManager.gridx do
        for y = 0, self.tileManager.gridy do
            t = self.rangeVertices[type][x][y]
            if type == 1 then
                self:SyncBorder(t, t.warnningBorder, 1)
            elseif type == 2 then
                self:SyncBorder(t, t.restraintBorder, 2)
            end
        end
    end
end

function BattleScene:SyncBorder(tv, bd, type)
    local go = bd.go
    if not string.IsNullOrEmpty(bd.spriteName) then
        if go == nil then
            go = self.edgeBorderPool[type]:Get(tv.uid .. "#" .. bd.spriteName)
            bd.go = go
        end
        go.name = tv.uid .. "#" .. bd.spriteName
        local sr = go:GetComponent("SpriteRenderer")
        go:SetActive(true)
        sr.color = bd.color
        sr.sprite = self.markAtlas[bd.spriteName]
        go.transform:SetPositionAndRotation(tv.pos, Quaternion.Euler(0, 0, bd.rotate))
        go.transform.localPosition = Vector3(tv.pos.x, tv.pos.y, 0.5)
    else
        if go ~= nil then
            go.name = go.name .. "INPOOL"
            self.edgeBorderPool[type]:Put(go)
            bd.go = nil
        end
    end
end

function BattleScene:ResetAllWarnningMark()
    for k, t in pairs(self.tileManager.tiles) do
        t.WarnningMark = TileMark.None
        t.TempWarnningMark = TileMark.None
    end
    self:ResetWarnningVertices()
end

function BattleScene:ResetWarnningVertices()
    local t = nil
    for x = 0, self.tileManager.gridx do
        for y = 0, self.tileManager.gridy do
            t = self.WarnningVertices[x][y]
            t.warnningBorder.spriteName = ""
        end
    end
end

function BattleScene:ResetRestraintVertices()
    local t = nil
    for x = 0, self.tileManager.gridx do
        for y = 0, self.tileManager.gridy do
            t = self.restraintVertices[x][y]
            t.restraintBorder.spriteName = ""
        end
    end
end

function BattleScene:onSurrender()
    --LG.GB.CancelBattleReq();
    if self.real_pvp_record then
        self:playRealPvpRecordResult()
        return
    end

    local team = "p1"
    if self.flag then
        team = "p2"
    end
    self:sendToBattle({bcmd = "surrender", p = team})
end

--点击设置
function BattleScene:OnClickSetting()
    self.setting:Show(true)
end

function BattleScene:GetBattleSpdKey()
    local _key = "battleSpd"
    if GBIns ~= nil and GBIns.id ~= nil then
        _key = _key.."_"..GBIns.id
    end
    return _key
end

--时间倍率
function BattleScene:OnTimeScaleClick()
    self.battleSpd = (self.battleSpd + 1) % 3
    local curShift = self.battleSpd + 1
    self.TimeScale = self.timeScaleArr[curShift]
    self.RightBtns[1]:changeSpd(curShift == 1, curShift)

    --UnityEngine.PlayerPrefs.SetInt("battleSpd", self.battleSpd)
    UnityEngine.PlayerPrefs.SetInt(self:GetBattleSpdKey(), self.battleSpd)

    UnityEngine.Time.timeScale = self.TimeScale
    --SeManager.Instance.SetSkillSePitch(Time.timeScale);
end

--显示我方回合的我方剩余人口
function BattleScene:ShowNewroundHeros()
    --回合开始
    self.go_all_skip_my:SetActive(false)
    for i = 1, #self.go_skip_my do
        self.go_skip_my[i].gameObject:SetActive(true)
        self.go_skip_my[i]:SetInteger("state", 2)
    end
    local idx = 0

    for k, hv in pairs(self.battleLogic.my_team) do
        if not hv:isDead() then
            idx = idx + 1
        end
    end
    self:ShowSkipShowAnim(idx)
end

function BattleScene:ShowSkipShowAnim(num)
    for i = 1, #self.tw_skips do
        self.tw_skips[i]:Kill()
    end
    self.tw_skips = {}

    for i = 1, num do
        self:ShowSkipItemAnim(i)
    end
end

function BattleScene:ShowSkipItemAnim(i)
    if i > #self.go_skip_my then
        do
            return
        end
    end
    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(1.5 + 0.2 * (i - 1)):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.go_skip_my[i]:SetInteger("state", 1)
            end, true, false)
        )
    )
    table.insert(self.tw_skips, tw)
end

function BattleScene:HideSkipItemAnim()
    if #self.tw_skips.Count <= 0 then
        do
            return
        end
    end

    local idx = self.tw_skips.Count
    self.tw_skips[idx]:Kill()
    self.tw_skips.remove(self.tw_skips[idx])
    self.go_skip_my[idx]:SetInteger("state", 2)
end

function BattleScene:OnCheckSkip()
    self:CheckSkip()
    self:ShowSkipPs(not self.anyAllyActive)
    self:ShowSkipBtn(self.isMyRound)
end

function BattleScene:onWormholeEnable()
    local worms = self.tileManager:getWormholes()
     --虫洞
    for k, worm_tile in pairs(worms) do
        local bh = worm_tile.view.tptile

        local a = bh.transform:Find("active")
        a.gameObject:SetActive(true)
        local not_active = bh.transform:Find("not_active")
        not_active.gameObject:SetActive(false)
    end
end

function BattleScene:onWormholeDisable()
    local worms = self.tileManager:getWormholes()
     --虫洞
    for k, worm_tile in pairs(worms) do
        local bh = worm_tile.view.tptile

        local a = bh.transform:Find("active")
        a.gameObject:SetActive(false)
        local not_active = bh.transform:Find("not_active")
        not_active.gameObject:SetActive(true)
    end
end

function BattleScene:changeTpTile(tile, enable)
    if tile.view.tptile then
        local go = tile.view.tptile
        local activeGo = go.transform:Find("active").gameObject
        local notActiveGo = go.transform:Find("not_active").gameObject
        activeGo:SetActive(enable)
        notActiveGo:SetActive(not enable)
        go = nil
        activeGo = nil
        notActiveGo = nil
    end
end

function BattleScene:OnResBallChange()
    self:onResBallPreInit()
end

function BattleScene:onResBallDestroy()
    if self.res_ball_view ~= nil then
        destroy(self.res_ball_view)
        self.res_ball_view = nil
    end
end

function BattleScene:onResBallPreInit()
    self:onResBallDestroy()
    --self.res_ball = {cfg = res_cfg , count = res_cfg.count , tile = res_tile }--资源球
    local res_ball = self.battleLogic.res_ball
    if res_ball == nil then
        return
    end
    newEffect("buff", res_ball.cfg.prefab,
        AsyncUI.action(function(effectRoot)
            if effectRoot then
                local _go = effectRoot

                _go.transform:SetParent(self.FxRoot)
                _go.transform.localScale = Vector3(1, 1, 1)

                local t_transform = res_ball.tile.view.transform
                if _go.layer == 9 then
                    _go.transform.position = t_transform.position
                else
                    _go.transform.position = self.tileManager:getUnitPosWithXY(res_ball.tile.x, res_ball.tile.y)
                end

                self.res_ball_view = _go
            else
            end
        end, true, false)
    )
end

function BattleScene:onTPTileEnable(tile)
    self:changeTpTile(tile, true)
end

function BattleScene:onTPTileDisable(tile)
    self:changeTpTile(tile, false)
end

function BattleScene:OnReadyWind(msg)
    local pf = "wind_left"
    if self.battleLogic.ready_wind_dir == 1 then
        pf = "wind_right"
    end
    newEffect("buff", pf,
        AsyncUI.action(function(effectRoot)
            if effectRoot then
                local _go = effectRoot
                _go.transform:SetParent(self.FxRoot)
                _go.transform.localScale = Vector3(1, 1, 1)
                if self.battleLogic.ready_wind_dir == 1 then
                    _go.transform.localScale = Vector3(-1, 1, 1)
                end
                _go.transform.localPosition = Vector3(0, 0, 0)
                self.battle_wind = _go
            end
            --self.FxRoot
        end, true, false)
    )
end

function BattleScene:onWindRemove()
    if self.battle_wind ~= nil then
        destroy(self.battle_wind)
    end
end

function BattleScene:OnControlMoveEnd(msg)
    --self:simpleFSM({cmd="hero_moveend",hero=bh})

    local bh = self.battleLogic:getHeroWithId(msg.hero_id)

    if bh ~= nil then
        self:simpleFSM({cmd = "hero_moveend", hero = bh})
    end
end

function BattleScene:OnGetRecord(msg)
    PopBox:ShowPopTex("记录ID:" .. msg.rs)
end

--检查跳过
function BattleScene:CheckSkip()
    if self.isMyRound then
        do
            return
        end
    end

    --[[

    local p = CurBattle.MyPlayer;
    anyAllyActive = false;

    //还可以行动的角色
    int activeUnitNum = 0;
    foreach (local kv in p.Ally)
    {
        local u = kv.Value;
        if (u.Dead) continue;
        local d = u.PingAD;
        d.MarkPingARng();
        local moveOk = false;
        local atkOk = false;

        if (d.CanAtk.Count > 0)
        {
            atkOk = true;
            anyAllyActive = true;
        }

        if (tilesInMoveRng.Count > 1)
        {
            moveOk = true;
            if (u.CanPingA)
            {
                anyAllyActive = true;
            }
        }

        if (moveOk)
        {
            UnitCtrlDic[u.UID].SetHeroLight(true);
            UnitCtrlDic[u.UID].IsHeroActive = true;
            if (!UnitCtrlDic[u.UID].Unit.IsPhantom)
                activeUnitNum++;
        }
        else
        {
            if (atkOk)
            {
                UnitCtrlDic[u.UID].SetHeroLight(true);
                UnitCtrlDic[u.UID].IsHeroActive = true;

                if(!UnitCtrlDic[u.UID].Unit.IsPhantom)
                    activeUnitNum++;
            }
            else
            {
                UnitCtrlDic[u.UID].SetHeroLight(false);
                UnitCtrlDic[u.UID].IsHeroActive = false;
            }
        }

    }

    //播放隐藏动画
    for (int i = tw_skips.Count - 1; i >= activeUnitNum; i--)
    {
        HideSkipItemAnim();
    }


]]
end

--显示可以跳过回合的特效
function BattleScene:ShowSkipPs(b)
    if b then
        self.go_all_skip_my:SetActive(true)
        --self.img_skipBtn.sprite = Atlas["Skip2"];
        self.img_skipBtn:SetNativeSize()
    else
        --img_skipBtn.sprite = Atlas["Skip1"];
        self.img_skipBtn.SetNativeSize()
    end
end

--显示可以跳过回合的特效
function BattleScene:ShowSkipBtn(b)
    if self.isShowSkipBtn == b then
        do
            return
        end
    end
    self.isShowSkipBtn = b

    if b then
        --[[
            if (!CurBattle.MyPlayer.IsAuto)
            {
                CurBattle.MyPlayer.TeamStrategy = AIStrategy.None;
            }
        ]]
        --skip进场
        self.skip_anim:SetInteger("state", 1)
        self.skip_anim.enabled = false
        self.skip_anim:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.skip_anim.enabled = true
                end, true, false)
            )
        ):Play()
    else
        --skip出场
        self.skip_anim:SetInteger("state", 2)
        self.skip_anim.enabled = false
        self.skip_anim:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.skip_anim.enabled = true
                end, true, false)
            )
        ):Play()
    end
end

--显示跳过回合
function BattleScene:ShowSkip(b)
    self.skipBtn.gameObject:SetActive(b)
    if b then
        self.skip_anim:SetInteger("state", 1)
        self.skip_anim.enabled = false
        self.skip_anim:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.skip_anim.enabled = true
                end, true, false)
            )
        ):Play()
    end
end

--隐藏变红的能量点
function BattleScene:CleanAllRedEnergy()
    for i = 1, 3 do
        self.Energy_L[i]:MakeSelectPs(false)
    end
end

--显示变红的能量点
function BattleScene:ShowRedEnergy(use)
    local from = self.EnergyL - use + 1
    local to = self.EnergyL

    if from > to then
        do
            return
        end
    end

    if from < 1 then
        from = 1
    end
    if to > 3 then
        to = 3
    end

    for i = from, to do
        self.Energy_L[i]:MakeSelectPs(true)
    end
end

--显示使用的能量点
function BattleScene:ShowUseEnergy(use)
    local from = self.EnergyL - use + 1
    local to = self.EnergyL

    if from > to then
        do
            return
        end
    end

    if from < 1 then
        from = 1
    end
    if to > 3 then
        to = 3
    end

    for i = from, to do
        self.Energy_L[i]:MakeUsePs(0.08 * i)
    end
end

--刷新能量点
function BattleScene:RefeshEnergy(point)
    --能量点进场
    for i = 1, 3 do
        self.Energy_L[i]:Show(false)
    end

    if point < self.EnergyL then
        self:ShowUseEnergy(self.EnergyL - point)
    end

    self.EnergyL = point
    self.Energyt_L.text = point
    self.Energyt_L_num.text = "3"

    if point > 3 then
        point = 3
    end

    for i = 1, point do
        self.Energy_L[i]:Show(true)
    end
end

--能量点进场
function BattleScene:ShowEnergy(b)
    self.Energyt_L.gameObject:SetActive(b)
    self.go_Energyt_L.gameObject:SetActive(b)

    if b then
        --能量点进场
        for i = 1, 3 do
            self.Energy_L[i]:DarkEnter()
        end

        local maxNum = 3

        --断线线重连
        --[[
        if (CurBattle.MyPlayer.MP == 100)
        {
            maxNum = 3;
        }
        else
        {
            maxNum = CurBattle.MyPlayer.MP;
        }
        ]]
        if maxNum > 3 then
            maxNum = 3
        end
        --初始能量点
        for i = 1, maxNum do
            self.Energy_L[i]:LightEnter(0.167 + (i - 1) * 0.1)
        end
    end
end

--[[
    @desc -- 设置背景是否为黑
    time:2019-01-28 18:06:55
    @isDark:
    return 
]]
function BattleScene:SetBgDark(isDark)

    self.rightBtnGo:SetActive(not isDark)

    if isDark then
        self.bg_img.color = Color(0.5, 0.5, 0.5, 1)
    else
        self.bg_img.color = Color(1, 1, 1, 1)
    end
end

--[[
    @desc 重置战斗UI
    time:2019-01-28 18:09:44
    return 
]]
-- function BattleScene:reset()
-- 	if self.bg ~= nil then
-- 		destroy(self.bg)
-- 	end
-- 	self.bg = null;
-- end

--设置easytouch
function BattleScene:SetEasyTouch()
    EasyTouch.SetEnabled(true)

    if self.battleLogic.isBigMap then
        EasyTouch.RemoveCamera(self.BGCam)--移除背景摄像机
        --EasyTouch.RemoveCamera(self.PopCam)--移除Pop摄像机

        --self.PopCam
    end
    --[[EasyTouch.On_TouchStart = nil
    EasyTouch.On_TouchDown = nil
    EasyTouch.On_TouchUp = nil
    EasyTouch.On_DragStart = nil
    EasyTouch.On_Drag = nil
    EasyTouch.On_DragEnd = nil
    EasyTouch.On_DragEnd = nil]]

    self.easy_touchdown = Util.EasyTouchTouchDownCallback(handler(self, self.On_TouchDown))
    EasyTouch.On_TouchDown = EasyTouch.On_TouchDown + self.easy_touchdown
    self.easy_touchstart = Util.EasyTouchTouchStartCallback(handler(self, self.OnFingerDown))
    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart + self.easy_touchstart
    self.easy_fingerup = Util.EasyTouchTouchUpCallback(handler(self, self.OnFingerUp))
    EasyTouch.On_TouchUp = EasyTouch.On_TouchUp + self.easy_fingerup
    self.easy_dragstart = Util.EasyTouchDragStartCallback(handler(self, self.On_DragStart))
    EasyTouch.On_DragStart = EasyTouch.On_DragStart + self.easy_dragstart
    self.easy_drag = Util.EasyTouchDragCallback(handler(self, self.On_Drag))
    EasyTouch.On_Drag = EasyTouch.On_Drag + self.easy_drag
    self.easy_dragend = Util.EasyTouchDragEndCallback(handler(self, self.On_DragEnd))
    EasyTouch.On_DragEnd = EasyTouch.On_DragEnd + self.easy_dragend
end

--获取点击物体的类型
function BattleScene:GetEasytouchClickType(go)
    local str = go
    local list = string.split(str, ":")
    return list[1]
end
--获取点击物体的内容
function BattleScene:GetEasytouchClickContent(go)
    local str = go
    local list = string.split(str, ":")
    return list[2]
end

--按住
function BattleScene:On_TouchDown(gesture)
    -- print("On_TouchDown");
    -- if gesture ~= nil then
    --     if gesture.pickedObject ~= nil then
    --         local go_name = gesture.pickedObject.name

    --         if self.touchDownName == go_name then
    --             return
    --         end

    --         self.touchDownName = go_name

    --         local go_type = self:GetEasytouchClickType(go_name)
    --         if go_type == "tile" then
    --             local key = self:GetEasytouchClickContent(go_name)
    --             local tile = self.tileManager:getTileByKey(key)
    --             local role = tile.current
    --             if role ~= nil then
    --                 self:simpleFSM({cmd = "heroFingerDown", hero = role})
    --             end
    --         end
    --     end

    -- end
end

--点击
function BattleScene:OnFingerDown(gesture)
    --print("OnFingerDown");
    local aimTile = nil
    local role = nil
    if gesture ~= nil then
        if gesture.pickedObject ~= nil then
            local go_name = gesture.pickedObject.name

            self.fingerDownName = go_name
            if go_name == "terrain" then
                self.tileTerrian:ShowInfo(true)
            end

            --点击地板或者角色
            local go_type = self:GetEasytouchClickType(go_name)
            if go_type == "tile" then
                local key = self:GetEasytouchClickContent(go_name)
                local tile = self.tileManager:getTileByKey(key)
                role = tile.current
                if role ~= nil then
                    self:simpleFSM({cmd = "heroFingerDown", hero = role})
                end
            end
        end
    end
end

--松开
function BattleScene:OnFingerUp(gesture)
    --print("OnFingerUp");

    self.tileTerrian:ShowInfo(false)
    -- self:restoreAimUnits()

    if gesture ~= nil then
        if gesture.pickedObject ~= nil then
            local go_name = gesture.pickedObject.name
            if self.fingerDownName ~= go_name then --如果不再同一个物品上， 不算
                
            else
                local go_type = self:GetEasytouchClickType(go_name)

                --点击地板或者角色
                if go_type == "tile" then
                    
                    --98/386
                    if gesture.startPosition.y/UnityEngine.Screen.height < 80/386 then --下面是技能卡
                        return 
                    end
                    
                    local key = self:GetEasytouchClickContent(go_name)
                    local tile = self.tileManager:getTileByKey(key)

                    self.tileManager:setMouseOver(tile) --=tile;
                    --判断是否有角色
                    if tile.current ~= nil then
                        --print("click hero:"..tile.current.x..","..tile.current.y);
                        --判断点击角色
                        self:onBHClick(tile.current)
                    else
                        --print("click tile:"..tile.x..","..tile.y);
                        --判断是否角色移动

                        self:onTileClick(tile)

                    end
                else
                    self.tileManager:setMouseOver(nil)
                end
            end
        else
            self.tileManager:setMouseOver(nil)
        end
    else
        self.tileManager:setMouseOver(nil)
    end

    self:simpleFSM({cmd = "tiledragend"})
end

--开始拖拽
function BattleScene:On_DragStart(gesture)
    --print("On_DragStart");
    self.tileManager:setMouseOver(nil)
    if gesture ~= nil then
        self.startDragPos = gesture.position
        self.startDragPosUICamera = self.UICam.gameObject.transform.position
        if gesture.pickedObject ~= nil then
            local go_name = gesture.pickedObject.name
            local go_type = self:GetEasytouchClickType(go_name)

            
            if go_type == "tile" then
                
                --98/386
                if gesture.startPosition.y/UnityEngine.Screen.height < 80/386 then --下面是技能卡
                    return 
                end

                local key = self:GetEasytouchClickContent(go_name)
                local tile = self.tileManager:getTileByKey(key)
                self.tileManager.setMouseOver(tile) --=tile;
                --判断是否有角色
                if tile.current ~= nil then
                    --print("click hero:"..tile.current.x..","..tile.current.y);
                    --判断开始拖拽角色
                    if tile.current:isMoveAble() or tile.current:isAttackAble() or self.control_state == "reformation" then
                        self:onBhDrageStart(tile.current)
                    else
                        self:onTileDrageStart(tile)
                    end
                    --self:onBhDrageStart(tile.current)
                else
                    
                    --当地板被拖拽
                    self:onTileDrageStart(tile)
                    
                end
            end
        end
    end
end

--拖拽中
function BattleScene:On_Drag(gesture)
    -- print("On_Drag");
    if gesture ~= nil then
        --被拖拽的物体
        --[[if gesture.pickedObject ~= nil then
            local go_name = gesture.pickedObject.name
            local go_type = self:GetEasytouchClickType(go_name)

            --拖拽地板或者角色
            if go_type == "tile" then
                local key = self:GetEasytouchClickContent(go_name)
                local tile = self.tileManager:getTileByKey(key)
                --判断是否有角色
                if tile.current ~= nil then
                end
            end
        end]]
        self.dragPos = gesture.position
        self.girlDir = 0
        if gesture.deltaPosition.x > 0 then
            self.girlDir = 2
        elseif gesture.deltaPosition.x < 0 then
            self.girlDir = 1
        end

        --用于UI拖动
        self:simpleFSM({cmd = "SceneDraging" , position = self.dragPos})
        --UnityEngine.Debug.Log("SceneDraging Event");
        --鼠标悬停的物体
        local currentPickedObject = gesture:GetCurrentPickedObject()
        if currentPickedObject ~= nil then
            local go_name = currentPickedObject.name
            local go_type = self:GetEasytouchClickType(go_name)
            --self.org_print(go_name);
            --正在悬停的地板或者角色
            if go_type == "tile" then
                local key = self:GetEasytouchClickContent(go_name)
                local tile = self.tileManager:getTileByKey(key)
                if tile ~= self.lastMouseOverTile then
                    self.lastMouseOverTile = tile
                end
                self.tileManager:setMouseOver(tile)
                self:onBhDraging(tile)
                --self.operateCancel:SetState(false)
                
            --取消
            elseif go_name == "operateCancel" then
                --self.org_print(go_type);

                
                --[[if go_type == "opCancel" then
                    
                else
                    self.operateCancel:SetState(false)
                end]]

                --self.operateCancel:SetState(true, self.dragPos)

                self.tileManager:setMouseOver(nil)
                self.lastMouseOverTile = nil
                self:simpleFSM({cmd = "drag_tocancel"})

                --self:simpleFSM({cmd = "drag_tocancel" , dragPos = self.dragPos })
            else
                self.tileManager:setMouseOver(nil)
                self.lastMouseOverTile = nil
                self:simpleFSM({cmd = "drag_toempty"})
            end
        end
    else
        
        self.dragPos = nil
        self.tileManager:setMouseOver(nil)
    end
end

--结束拖拽
function BattleScene:On_DragEnd(gesture)
    --print("On_DragEnd");
    self.dragPos = nil
    self.lastMouseOverTile = nil
    self.lastSkillMouseOverTile = nil
    self.girlDir = 0
    self.dragGirl:EndDrag()
    if gesture ~= nil then
        if gesture.pickedObject ~= nil then
            local currentPickedObject = gesture:GetCurrentPickedObject()
            local go_name = gesture.pickedObject.name
            local go_type = self:GetEasytouchClickType(go_name)

            --拖拽到取消区域
            if currentPickedObject ~= nil and currentPickedObject.name == "operateCancel" then
                self.tileManager:setMouseOver(nil)
                self:simpleFSM({cmd = "drag_operateCancel"})
            
            --结束拖拽的地板或者角色
            elseif go_type == "tile" then
                local key = self:GetEasytouchClickContent(go_name)
                local tile = self.tileManager:getTileByKey(key)
                
                --判断是否有角色
                if tile.current ~= nil then
                    --print("click hero:"..tile.current.x..","..tile.current.y);
                    --判断拖拽结束的角色
                    self:onBhDragend()
                else
                    --self:simpleFSM({cmd = "tiledragend"})
                end
            
            else
                self.tileManager:setMouseOver(nil)
            end
        end
    else
        self.tileManager:setMouseOver(nil)
    end
end

--[[
    @desc: 返回虚拟摇杆方向
    @return: 
    0:上1：左上，2：左，3：左下，4：下 5：右下 6：右， 7：右上 
        0
      \7|1/
    -6--|--2--
      /5|3\
        4
]]
function BattleScene:computeVirtualRockerDir()
    if self.dragPos ~= nil and self.startDragPos ~= nil then
        local difX = self.dragPos.x - self.startDragPos.x
        local difY = self.dragPos.y - self.startDragPos.y
        if (difX * difX + difY * difY) < 36 then
            return nil
        end
        -- print("compute rockerdir")
        if difX == 0 then
            if difY > 0 then
                return 0
            else
                return 4
            end
        else
            local tan = difY / difX
            if tan >= -1 and tan <= 1 then
                if difX > 0 then
                    return 2
                else
                    return 6
                end
            else
                if difX > 0 then
                    if difY > 0 then
                        return 1
                    else
                        return 3
                    end
                else
                    if difY > 0 then
                        return 7
                    else
                        return 5
                    end
                end
            end
        end
    end
    return nil
end

function BattleScene:initViewLayer()
    return AsyncUI.run(function() --初始化显示层
    -- body

    local battleLogic = self.battleLogic
    
    --初始化底板逻辑
    self.tileManager = battleLogic.tileManager
    local logic_tiles = self.tileManager.tiles
    
    --加载角色
    self.hero_root = self.uipanel.transform:Find("Units")
    self.OrthogonalBGRoot = self.uipanel.transform:Find("BG/OrthogonalBG")
    self.tile_root = self.uipanel.transform:Find("BG/Mark")

    --加载地板
    for k, v in pairs(logic_tiles) do
        local tl = logic_tiles[k]
        local tile_root = self.tile_root
        if self.battleLogic.isBigMap then
            tile_root = self.OrthogonalBGRoot
        end
        local tv = TileView:New(tl, tile_root , self.battleLogic.isBigMap )
        -- if not self.tileManager:isTileIllegal(tl) then
        --     self:disableTutoCollider("tile:"..k);
        -- end
        local unitPos = self:getUnitPosWithXY(tl.x, tl.y)
        --设置角色坐标
        tl:setUnitPos(unitPos)

        tv:setObs()
        tv:updateTpTile()
        tv:updateBlockHole()
        tv:initBlockTile()
        
        tv:onNewTerrain();
        tv:onNewPrewarning()
        tv:updateYueshu()
    end
    --加载场外地板
    



    if self.isBigMap then
        --gridx , gridy
        local pos_lb = self.UICam:WorldToScreenPoint( self.tileManager:getPosWithXY(0,0) )
        local pos_rt = self.UICam:WorldToScreenPoint( self.tileManager:getPosWithXY(self.tileManager.gridx - 1, self.tileManager.gridy - 1) )
        self.MAP_POSLB = pos_lb
        self.MAP_POSRT = pos_rt
        UnityEngine.Debug.Log("pos_lb:"..pos_lb.x.."  "..pos_lb.y);
        UnityEngine.Debug.Log("pos_rt:"..pos_rt.x.."  "..pos_rt.y);
    end

    self.tileManager:hideAll()
    self:onResBallPreInit();

    --警告范围
    self.WarnningVertices = nil
    self.WarnningVertices = {}
    for x = 0, self.tileManager.gridx do
        if self.WarnningVertices[x] == nil then
            self.WarnningVertices[x] = {}
        end
        for y = 0, self.tileManager.gridy do
            self.WarnningVertices[x][y] = TileVertex:New(x, y, self.tileManager, self.isBigMap)
        end
    end

    --约束范围
    self.restraintVertices = nil
    self.restraintVertices = {}
    for x = 0, self.tileManager.gridx do
        if self.restraintVertices[x] == nil then
            self.restraintVertices[x] = {}
        end
        for y = 0, self.tileManager.gridy do
            self.restraintVertices[x][y] = TileVertex:New(x, y, self.tileManager, self.isBigMap)
        end
    end

    self.rangeVertices = {self.WarnningVertices, self.restraintVertices}

    --加载移动范围
    local go_edgeBorderView = self.uipanel.transform:Find("BG/EdgeBorder").gameObject
    if self.isBigMap then
        go_edgeBorderView.transform.localScale = Vector3(0.56, 0.56, 1)
    end
    --print(go_edgeBorderView.name)
    --[[if self.battleLogic.isBigMap then
        --go_edgeBorderView.layer = 1;
        local trans = go_edgeBorderView:GetComponentsInChildren(typeof(UnityEngine.Transform))
        for i = 0, trans.Length - 1 do
            --trans:GetValue(i).gameObject.layer = 1;
        end
    end]]
    
    self.edgeBorderView = EdgeBorderView:New(self.tileManager, go_edgeBorderView,self.battleLogic.isBigMap)
    self.edgeBorderView:ResetVertices()


    self.ai_tuto = AsyncUI.new(AITuto, self.cvs_transform);



    --self.edgeBorderView:MarkPingARng(true);

    --加载技能范围

    --easytouch相关
    self:SetEasyTouch()
    self.easyTouchGo = Util.FindChild(self.transform, "Easytouch").gameObject

    

    --加载寻路路线
    local go_pathLineView = self.uipanel.transform:Find("BG/PathLine").gameObject
    if self.isBigMap then
        go_pathLineView.transform.localScale = Vector3(0.56, 0.56, 1)
    end
    self.pathLineView = PathLineView:New(self.tileManager, go_pathLineView , self.battleLogic.isBigMap)
    self.pathLineView:RecyclePathLine()

    local my_team = battleLogic.my_team
    local enemy_team = battleLogic.enemy_team
    local block_team = battleLogic.block_team
    local heroes = {}

    for i = 1, #my_team do
        local bh = my_team[i]
        table.insert(heroes, bh)
    end
    for i = 1, #enemy_team do
        local bh = enemy_team[i]
        table.insert(heroes, bh)
    end
    for i = 1, #block_team do
        local bh = block_team[i]
        table.insert(heroes, bh)
    end

    local bhl = nil
    local bhv = nil
    local hpGo = nil
    local hpItem = nil
    for i = 1, #heroes do
        bhl = heroes[i]
        hpGo = self.hpPool:Get()
        hpItem = HpItem:New(hpGo)
        local indicator = nil
        if self.isBigMap and bhl.isEnemy == self.flag then
            indicator = Indicator:New(bhl, self.headIconPool:Get(), AsyncUI.action(function(hero)
                self:OnFocusHero({target = hero})
            end, true, false))
        end
        bhv = BattleHeroView:New(bhl, self.hero_root, hpItem, indicator)
        

        --加载大招立绘一次
        if bhl:isMe() then
            local gotemp = LG.AssetMgr.LoadSkillFgHero(bhl.cfg_id)
        end


    end
    self.hero_root.gameObject:SetActive(false)

    local weather = battleLogic.weather
    if weather ~= 1001 and weather ~= nil then
        --battleLogic.weather

        local wtcfg = WeatherConfig:getCfgWithId(weather)
        -- UnityEngine.Debug.Log("Unity weather："..weather)
        if wtcfg == nil then
            --UnityEngine.Debug.Log("Unity wtcfg is nil")
        else
            --UnityEngine.Debug.Log("Unity wtcfg is not  nil")
            if wtcfg.prefab ~= "normal" and wtcfg.prefab ~= "" then
                newEffect("weather", wtcfg.prefab,
                    AsyncUI.action(function(effectRoot)
                        if effectRoot == nil then
                            return
                        end

                        --self.transform

                        local _wgo = effectRoot

                        --self.bg_root = self.uipanel.transform:Find("BG")

                        _wgo.transform:SetParent(self.transform)
                        _wgo.transform.localPosition = Vector3(0, 0, 0)
                        _wgo.transform.localScale = Vector3(1, 1, 1)

                        self.weatherGo=_wgo;
                    end, true, false)
                )
            end
        end
    end

    local tile_lighthouse_effect = self.tileManager.tile_lighthouse_effect

    for k, v in pairs(tile_lighthouse_effect) do
        for _k, _v in pairs(v) do
            _v.tile.view:addLightHouse(_v.val)
        end
    end

    for k, v in pairs(logic_tiles) do
        local tl = logic_tiles[k]
        tl.view:initBlockTile()
    end


    battleLogic.play_common_startanim_delegate = handler(self, self.playCommonStartAnim)
     --开场动画
    battleLogic.play_skillcard_release_delegate = handler(self, self.playSkillCardReleaseAnim)
     --技能释放动画
    battleLogic.start_movein_delegate = handler(self, self.playMoveIn)
     --进场动画代理
    battleLogic.wait_pvp_delegate = handler(self, self.waitPVP) --等玩家
    battleLogic.stating_anim_delegate = handler(self, self.playStatingAnim)
     --开始游戏动画代理
    battleLogic.onNewRoundAnimDelegate = handler(self, self.onNewRoundAnimDelegate)
     --新回合开始动画代理
    battleLogic.jufeng_move_delegate = handler(self, self.onJufengMove)
     --飓风移动动画代理
    battleLogic.wait_lockui_delegate = handler(self, self.waitUIDelegate) --AI 操作避免ui 冲突
    battleLogic.reformationdelegate = handler(self, self.onEnterReformationDelegate) --编队回调
    battleLogic.onreformationend_delegate = handler(self, self.onReformationEnd)
     --编队结束动画
    battleLogic.onAIMsgDelegate = handler(self, self.onGetAIMSG)
     --AI消息
    battleLogic.onAIActionEndDelegate = handler(self, self.onAIActionEnd)
     --ai结束消息
    battleLogic.onNewTurnAIDelegate = handler(self, self.onNewTurnAICall)
     --新回合AI消息检测
    battleLogic.playDeadSkillDelegate = handler(self, self.playDeadSkillAnim)
    battleLogic.onNewHeroAnimDelegate = handler(self, self.onNewHeroAnim)
    --新角色动画代理
    battleLogic.onSurrenderDelegate = handler(self, self.onGameEnd)
    --嘲讽动画代理
    battleLogic.onRidiculeMoveDelegate = handler(self,self.onRidiculeMoveDelegate)
    --移动伤害技能代理
    battleLogic.onMovingHurtDelegate = handler(self,self.onMovingHurt)
    self.event_listners = {}


    --好友pvp邀请
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onFriendPvp", handler(self, self.onFriendPvp)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onInvitePvp", handler(self, self.onInvitePvp)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("battleMsg", handler(self, self.onGetBattleMsg)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("LockUIMsg", handler(self, self.onLockMsg)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("UnLockUIMsg", handler(self, self.onUnLockMsg)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onStartMove", handler(self, self.onStartMove)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onMoveEnd", handler(self, self.onMoveEnd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onEnterPlayState", handler(self, self.onEnterPlayState)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onClearSkillCards", handler(self, self.onClearSkillCards)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onNewCards", handler(self, self.onNewCards)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onSkillCardReleased", handler(self, self.onSkillCardReleased)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onSkillCardRemoved", handler(self, self.onSkillCardReleased)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onBuffRemove", handler(self, self.onBuffRemove)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onHeroCrit", handler(self, self.onHeroCrit)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onHeroMiss", handler(self, self.onHeroMiss)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onHeroHpReduce", handler(self, self.onHeroHpReduce)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onHeroHpAdd", handler(self, self.onHeroHpAdd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onNewBuffAdd", handler(self, self.onNewBuffAdd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onBuffOverLayAdd", handler(self, self.onBuffOverLayAdd)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onNewJufeng", handler(self, self.onNewJufeng)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onJufengMiss", handler(self, self.onJufengMiss)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onNewHero", handler(self, self.onNewHero)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("PlayDeadSummonAnim", handler(self, self.onPlayDeadSummonAnim)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnTileChange", handler(self, self.OnTileChange)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnUpdateCost", handler(self, self.OnUpdateCost)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnCheckSkip", handler(self, self.OnCheckSkip)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onRefreshLefttime", handler(self, self.onRefreshLefttime)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("FocusHero", handler(self, self.OnFocusHero)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("UnFocusHero", handler(self, self.OnUnFocusHero)))
    --FocusHero UnFocusHero
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("saverecodesuccess", handler(self, self.OnGetRecord)))
    table.insert(
        self.event_listners,
        EventDispatcher.instance():addEvent("noti_move_end", handler(self, self.OnControlMoveEnd))
     --操作移动结束
    )
    table.insert(
        self.event_listners,
        EventDispatcher.instance():addEvent("ready_wind", handler(self, self.OnReadyWind))
     --
    )
    table.insert(
        self.event_listners,
        EventDispatcher.instance():addEvent("remove_wind", handler(self, self.onWindRemove))
     --
    )
    table.insert(
        self.event_listners,
        EventDispatcher.instance():addEvent("tuto_attack_end", handler(self, self.onTutoAttackEnd))
     --
    )
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("ontutostage3step1end", handler(self, self.onStage3AttackTutoEnd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onSkillReleaseAnimEnd", handler(self, self.onSkillAnimEnd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onUnitMoved", handler(self, self.onUnitMoved)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("release_skill_faild", handler(self, self.onSkillReleaseFaild)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("show_hero_effect", handler(self, self.showHeroEffect)))
    --showHeroEffect
    --[[tuto_attack_end
    table.insert(
        self.event_listners,
        EventDispatcher.instance():addEvent("onAIActionEnd", handler(self, self.onAIActionEnd))
    )]]
    --onAIActionEnd noti_move_end

    --pvp 开始 loginsuccess
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("room_ready", handler(self, self.OnRoomReady)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("loginsuccess", handler(self, self.onLoginSuccess)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("room_faild", handler(self, self.OnGetRoomFaild)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("miss_cfg", handler(self, self.onMissCfg)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("on_tuto_guantongjianend", handler(self, self.onGuantongjianTutoEnd)))
    --table.insert(self.event_listners, EventDispatcher.instance():addEvent("on_tuto_jytj_end", handler(self, self.onTutoJytjEnd)))
    --on_tuto_jytj_end
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("on_tuto_biaojisheji_end", handler(self, self.onBiaojishejiTutoEnd)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("on_tuto_sanshejianend", handler(self, self.onSanshejianTutoEnd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("noti_tuto_moveend", handler(self, self.onTutoMoveEnd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("tuto_stage1attack_end", handler(self, self.onStage1AttackEnd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("tuto_attack_last_end", handler(self, self.onStage1AttackLastEnd)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onWormholeEnable", handler(self, self.onWormholeEnable)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onResBallPreInit", handler(self, self.onResBallPreInit)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onResBallDestroy", handler(self, self.onResBallDestroy)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnResBallChange", handler(self, self.OnResBallChange)))
    --OnResBallChange
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onWormholeDisable", handler(self, self.onWormholeDisable)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onTPTileEnable", handler(self, self.onTPTileEnable)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onTPTileDisable", handler(self, self.onTPTileDisable)))
    --onResBallPreInit
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("ver_faild", handler(self, self.onVerFaild)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onPVPWinUI", handler(self, self.onPVPWinMsg)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onPVPLoseUI", handler(self, self.onPVPLoseMsg)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onPVPDrawUI", handler(self, self.onPVPDrawMsg)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onRoundEndNoti", handler(self, self.onRoundEnd)))
    --onPVPWinMsg

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnEnemyCardClick", handler(self, self.OnEnemyCardClick)) )
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnEnemyHeroClick", handler(self, self.OnEnemyHeroClick)) )
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnEnemyHeroClickLeave", handler(self, self.OnEnemyHeroClickLeave)) )
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnEnemyLeaveSkillControl", handler(self, self.OnEnemyLeaveSkillControl)) )
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnBattleCmdEndControl)))--OnBattleCmdEnd
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onHeroDead", handler(self, self.onHeroDead)))

    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onCommonAttack", handler(self, self.onCommonAttack)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("onSkillChangeHp", handler(self, self.onSkillChangeHp)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("refreshStatistic", handler(self, self.refreshStatistic)))
    table.insert(self.event_listners, EventDispatcher.instance():addEvent("RefreshBossHP", handler(self, self.OnRefreshBossHP)))
    
    --RefreshBossHP
    if self.isPVP and self.real_pvp_record == nil and not self.isRecord then
        --pvp 检测版本号 Ver
        WebSocket.Instance():SendMsg({cmd = "check_ver", ver = Ver.version()})
    end

    end)
end

--屏幕全部黑掉
function BattleScene:BlackAllElement()
    self.go_black:SetActive(true)
end

function BattleScene:OnBattleCmdEndControl()
    self.tileManager:hideAll()
end


function BattleScene:createNewRecord(str)
    if self.testMode > 0 and  not string.IsNullOrEmpty(str) then
        table.insert(self.recorder, str)
        -- print(str)
        self.recordList:ContinueScroll(#self.recorder)
        local height = #self.recorder * (30 + 5) - 5 + 50
        local y = height - 380
        if y < 0 then
            y = 0
        end

        self.recordContent.anchoredPosition = Vector2(0, y)
    end
end

function BattleScene:onCommonAttack(msg)
    if self.testMode == 0 then
        return
    end
    local attacker = msg.attacker;
    local target = msg.target;
    local val = msg.val;
    local isAssist = msg.isAssist or false
    local isBack = msg.isBack or false
    local aName = UnitConfig.instance():getCfgWithId(attacker.id).name
    local tName = UnitConfig.instance():getCfgWithId(target.id).name
    local str = ""
    if attacker.isEnemy == false then
        if isBack then
            -- str = aName .. "counter " .. tName .. ", create damage of " .. math.abs(val)
            str = "【" .. aName .. "】" .. string.format(GetUITransTex(10752), math.abs(val))
        else
            str = "【" .. aName .. "】" .. string.format(GetUITransTex(10752), math.abs(val))
            -- str = aName .. "attack " .. tName .. ", create damage of " .. math.abs(val)
        end
        self:createNewRecord(str)
    end
end

function BattleScene:onSkillChangeHp(msg)
    if self.testMode == 0 then
        return
    end

    local val = msg.val
    if val ~= nil then
        local buff = msg.buff;
        local skill = msg.skill_card;
        local target = msg.target;
        local attacker = msg.attacker;
        local str = ""
        local targetName = ""
        if target ~= nil then
            local heroJo = UnitConfig.instance():getCfgWithId(target.id)
            if heroJo then
                targetName = heroJo.name
            end
        end
        if val > 0 then
            str = "【" .. skill.name .. "】" .. string.format(GetUITransTex(10753), math.abs(val)) .. " to " .. targetName 
        else
            str = "【" .. skill.name .. "】" .. string.format(GetUITransTex(10752), math.abs(val)) .. " to " .. targetName
        end
        self:createNewRecord(str);
    end
end


function BattleScene:OnUnFocusHero()
    self:simpleFSM({cmd = "UnFocusHero"});
end

function BattleScene:OnFocusHero(msg)
    local target = msg.target
    if target:isDead() then
        return
    end

    if target.isBlock > 0 then
        return
    end

    self.focus_target = target

    self:simpleFSM({cmd = "OnFocusHero"});
end

function BattleScene:onHeroDead(msg)
    if msg.hero.isEnemy ~= self.flag then
        if self.cnd1 and ( self.cnd1.type == 1 or self.cnd1.type == 30 ) then
            self:setCondText(self.wct1, self.cnd1)
        end

        if self.cnd2 and ( self.cnd2.type == 1 or self.cnd2.type == 30 ) then
            self:setCondText(self.wct2, self.cnd2)
        end
    end
end

function BattleScene:onRoundEnd( )
    self.SkillInfo:forceHide()
end

function BattleScene:onDestroy(_go)
    -- body
    if self.aiguild_cor then
        coroutine.stop(self.aiguild_cor)
    end
    self.aiguild_cor = nil

    -- destructObj(BattleRand.debug_nums)

    -- [[
    self.hpPool:destruct()
    self.skillPool:destruct()
    self.headIconPool:destruct()

    self.edgeBorderView:destruct()
    self.edgeBorderView = nil

    self.terrainInfoBox:destruct()
    self.terrainInfoBox = nil

    self.tileManager:destruct()
    self.tileManager = nil

    self.ResultPuppet:destruct()
    self.ResultPuppet = nil

    self.ResultAsnyPvp:destruct()
    self.ResultAsnyPvp = nil

    self.ResultPve:destruct()
    self.ResultPve = nil

    self.battleEmoj:destruct()
    self.battleEmoj = nil

    self.setting:destruct()
    self.setting = nil

    self.battleLogic:destruct()
    self.battleLogic = nil

    table.clearDic(self.fsmcallbacks)
    -- ]]
    if self.updatePvpTimeCo then
        coroutine.stop(self.updatePvpTimeCo)
    end

    if self.opCor then
        coroutine.stop(self.opCor)
    end

    if self.rbtw then
        self.rbtw:Kill()
    end

    if self.tw_pvpTime then
        self.tw_pvpTime:Kill()
    end

    if self.tw_time then
        self.tw_time:Kill()
    end

    GlobalBattleType = BattleType.NONE

    for k, v in pairs(self.event_listners) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
    
    table.clearDic(self.event_listners)

    EasyTouch.On_TouchDown = EasyTouch.On_TouchDown - self.easy_touchdown

    EasyTouch.On_TouchStart = EasyTouch.On_TouchStart - self.easy_touchstart

    EasyTouch.On_TouchUp = EasyTouch.On_TouchUp - self.easy_fingerup

    EasyTouch.On_DragStart = EasyTouch.On_DragStart - self.easy_dragstart

    EasyTouch.On_Drag = EasyTouch.On_Drag - self.easy_drag

    EasyTouch.On_DragEnd = EasyTouch.On_DragEnd - self.easy_dragend

    print = self.org_print

    self.commonListener:destroy()
    self.commonListener = nil

    GameManager.instance():removeInstance("BattleScene")

    if UnityEngine.Application.isEditor and self.debugvarify_msgs ~= nil and #self.debugvarify_msgs> 0 then
        Util.CreateOrOPenFileStr("G:/UnityProjects/KSv1.0.0/","DebugLogicScene.txt", json.encode(self.debugvarify_msgs) )
    end

    -- if inWhiteList() then
    --     DD:EmptyBackBtn()
    -- end

    InfoBox:Hide()

    -- for k, v in pairs(self) do
    --     self[k] = nil
    -- end

    destructObj(self)
end

function BattleScene:onPlayDeadSummonAnim(pms)

    local pos = pms.pos

    local newheros = pms.newheros

    for i=1,#newheros do
        local hero = newheros[i];
        hero.view.transform.position = self:getUnitPosWithXY(pos.x,pos.y)
        hero.view:tpToTarget(self.tileManager:getTile(pos.x, pos.y) , self.tileManager:getTile(hero.x, hero.y ) , true)
    end

end

function BattleScene:onNewHero(pms)
    local hero = pms.hero
    local hpGo = self.hpPool:Get()
    hpGo:SetActive(false)
    
    local hpItem = HpItem:New(hpGo)
    local bhview = BattleHeroView:New(hero, self.hero_root, hpItem) --新角色
    if hero:isDead() then
        --UnityEngine.Debug.Log("new Hero Is Dead")
        bhview:onDead()
    end
    if not hero:isMe() then
        self:RefeshEnemyWarnningRange()
    end
end

--刷新费用
function BattleScene:OnUpdateCost()
    self:RefeshEnergy(self.battleLogic.cost)
end

function BattleScene:onRefreshLefttime(data)
    if data.left ~= nil then
        self:refreshPVPLeftTime(data.left);
    end
    
end

function BattleScene:OnTileChange(pms)
    self:ResetRestraintVertices()
    self:MarkEdgeBorder(handler(self, self.checkRetraintEdge), TileColor.Yueshu, 2)
    self:SyncTileMarks(2)
    if self.testMode > 0 then
        if pms then
            self:disposeBuffMsg(pms.buff)
        end
    end
end

function BattleScene:checkRetraintEdge(t)
    return t ~= nil and t:isYueshu()
end

--获得角色的坐标
function BattleScene:getUnitPosWithXY(_x, _y)
    local pos1 = self.tileManager:getTile(_x, _y):getView():getPosition() --self.tileManager:getUnitPosWithXY( _x, _y )--self.tileManager:getPosWithXY(_x, _y)--
    --[[pos1 = Vector3(pos1.x, pos1.y - 0.3, pos1.z)
    local pos2 = nil ;
    if self.battleLogic.isBigMap then
        pos2 = self.UICam:WorldToScreenPoint(pos1)
    else
        pos2 = self.BGCam:WorldToScreenPoint(pos1)
    end
    local pos3 = self.UICam:ScreenToWorldPoint(pos2)
    local pos4 = Vector3(pos3.x, pos3.y, pos3.z)
    return pos4]]
    return self:getUICameraPos(pos1)
end

function BattleScene:getUICameraPos(pos1)
    pos1 = Vector3(pos1.x, pos1.y - 0.3, pos1.z)
    local pos2 = nil ;
    if self.battleLogic.isBigMap then
        pos2 = self.UICam:WorldToScreenPoint(pos1)
    else
        pos2 = self.BGCam:WorldToScreenPoint(pos1)
    end
    local pos3 = self.UICam:ScreenToWorldPoint(pos2)
    local pos4 = Vector3(pos3.x, pos3.y, pos3.z)
    return pos4
end

function BattleScene:onNoneHeroClick(msg)
    if self:canRunningCmd() then
        self:onEnterHeroControlState(msg)
    end
end
function BattleScene:onNoneHerodragstart(msg) 
    if self:canRunningCmd() then
        self:onEnterHeroDragStartCheck(msg)
    end
end

function BattleScene:getCameraToPos(topos)
    if topos.x < 0 then
        topos.x = 0
    end
    local max_w = (self.tileManager.gridx*(9.6/18)) + (self.tileManager.gridx/18.0)*3;
    local max_h = (self.tileManager.gridy*(4.9/10)) + (self.tileManager.gridy/10.0)*2;

    if topos.x > max_w then
        topos.x = max_w
    end

    if topos.y < 0 then
        topos.y = 0
    end
    if topos.y > max_h then
        topos.y = max_h
    end
    return topos
end

function BattleScene:resetUICameraPosition(topos)
    self.UICam.gameObject.transform.position = topos --Vector3( self.startDragPosUICamera.x - move_pos.x , self.startDragPosUICamera.y - move_pos.y ,  self.UICam.gameObject.transform.position.z)
    self.PopCam.gameObject.transform.position = topos --Vector3( self.startDragPosUICamera.x - move_pos.x , self.startDragPosUICamera.y - move_pos.y ,  self.UICam.gameObject.transform.position.z)
    self.default_uicamera.position = topos

    for k, v in pairs(self.battleLogic.my_team) do
        if not v:isDead() then
            local view = v.view
            if view then
                local dir =  self:calPosInViewPort(view.transform.position)
                self:disposeHeadIcon(v, dir)
            end
        end
    end

    --pos_lb = self.UICam:WorldToScreenPoint( self.tileManager:getPosWithXY(0,0) )
    
    --UnityEngine.Debug.Log("pos_lb1:"..pos_lb.x.."  "..pos_lb.y);
    
    EventDispatcher.instance():dispatchEvent("SyncHPPos" ) --同步显示信息
end

function BattleScene:disposeHeadIcon(hero, dir)
    if hero and hero.view and hero.view.indicator then
        local arr = {"top", "left", "bottom", "right"}
        local view = hero.view
        local indicator = view.indicator
        local parent = nil
        if dir ~= 0 then
            parent = self[arr[dir].."HIPanel"]
        end
        indicator:SetActive(dir, parent)
    end
end

-- 0: not in viewPort 1:top 2:left 3:bottom 4:right
function BattleScene:calPosInViewPort(worldPos)
    local viewPos = self.UICam:WorldToViewportPoint(worldPos)
    if viewPos.x > 0 and viewPos.x < 1 and viewPos.y > 0 and viewPos.y < 1 then
        return 0
    end

    local absX = math.abs(viewPos.x)
    local absY = math.abs(viewPos.y)
    if viewPos.x < 0 then
        if (viewPos.y > 0 and viewPos.y < 1) or absX > absY then
            return 2
        else
            if viewPos.y < 0 then
                return 3
            else
                return 1
            end
        end
    elseif viewPos.x > 1 then
        if (viewPos.y > 0 and viewPos.y < 1) or absX > absY then
            return 4
        else
            if viewPos.y < 0 then
                return 3
            else
                return 1
            end
        end
    else
        if viewPos.y < 0 then
            return 3
        else 
            return 1
        end
    end
end
--UI状态机
function BattleScene:UICameraFSM(msg)

    if not self.battleLogic.isBigMap then
        return true
    end
    local cmd = msg.cmd
    if self.camera_state == "none" then
        if cmd == "tiledragstart" then
            self.camera_state = "CameraDraging"
            return false
        elseif cmd == "OnCardTouchDown" then
            self.camera_state = "WaitCardUp"
            return true
        elseif cmd == "OnFocusHero" then
            self.camera_state = "FocusHero"
            return false
        --elseif cmd == "tiledragstart" then
            --return false
        end
    elseif self.camera_state == "WaitCardUp" then
        if cmd == "OnCardTouchUp" then
            self.camera_state = "none"
            return true
        elseif cmd == "OnFocusHero" then
            self.camera_state = "FocusHero"
            return false
        end
    elseif self.camera_state == "Waiting" then
        if cmd == "reformation_end" then
            self.camera_state = "none"
            return true
        end
    elseif self.camera_state == "FocusHero" then
        if cmd == "tiledragstart" then
            self.camera_state = "CameraDraging"
            return false
        elseif cmd == "UnFocusHero" then
            self.camera_state = "none"
            return false
        end
    elseif self.camera_state == "CameraDraging" then
        if cmd == "tiledragend" then
            self.camera_state = "none"
            return true
        elseif cmd == "onCardDragStart" then
            self.camera_state = "none"
            return true
        elseif cmd == "OnCardTouchDown" then
            self.camera_state = "WaitCardUp"
            return true
        elseif cmd == "hero_moveend" then--移动结束，放行
            return true
        elseif cmd == "OnBattleMsgExec" then--操作结束，放行
            return true
            
        elseif cmd == "OnFocusHero" then
            self.camera_state = "FocusHero"
            return false
        elseif cmd == "SceneDraging" then


            local pos = msg.position

            --UnityEngine.Debug.Log("pos:"..pos.x.." "..pos.y)

            local move_pos = {x = (pos.x - self.startDragPos.x)/50.0 , y = (pos.y - self.startDragPos.y)/50.0}
            -- UnityEngine.Debug.Log("pos:"..move_pos.x.." "..move_pos.y) SetOnTouchDownActionLuaCallback
            
            local pos_lb = self.UICam:WorldToScreenPoint( self.tileManager:getPosWithXY(0,0) )
            --local pos_rt = self.UICam:WorldToScreenPoint( self.tileManager:getPosWithXY(self.tileManager.gridx - 1, self.tileManager.gridy - 1) )
            
            
            --UnityEngine.Debug.Log("pos_lb:"..pos_lb.x.."  "..pos_lb.y);
            
            local topos = Vector3( self.startDragPosUICamera.x - move_pos.x , self.startDragPosUICamera.y - move_pos.y ,  self.UICam.gameObject.transform.position.z);
            topos = self:getCameraToPos(topos)
            --[[
            if topos.x < 0 then
                topos.x = 0
            end
            local max_w = (self.tileManager.gridx*(9.6/18)) + 3;
            local max_h = (self.tileManager.gridy*(4.9/10)) + 2;

            if topos.x > max_w then
                topos.x = max_w
            end

            if topos.y < 0 then
                topos.y = 0
            end
            if topos.y > max_h then
                topos.y = max_h
            end]]
            --[[
            self.UICam.gameObject.transform.position = topos --Vector3( self.startDragPosUICamera.x - move_pos.x , self.startDragPosUICamera.y - move_pos.y ,  self.UICam.gameObject.transform.position.z)
            self.PopCam.gameObject.transform.position = topos --Vector3( self.startDragPosUICamera.x - move_pos.x , self.startDragPosUICamera.y - move_pos.y ,  self.UICam.gameObject.transform.position.z)

            
            --pos_lb = self.UICam:WorldToScreenPoint( self.tileManager:getPosWithXY(0,0) )
            
            --UnityEngine.Debug.Log("pos_lb1:"..pos_lb.x.."  "..pos_lb.y);
            
            EventDispatcher.instance():dispatchEvent("SyncHPPos" ) --同步显示信息
            ]]
            self:resetUICameraPosition(topos);
        end
        return false
    end
    
    return true
end


--教程状态机
function BattleScene:TutoControlFSM(msg)

    --第一关， 强制教程
    if self.tuto_state == "stage1dragemzfmove" then
        if (msg.cmd == "herodragstart" or msg.cmd == "heroclick") and msg.hero.hero_id == 1 then
            self.tuto_state = "stage1dragemzfmove_herocontrol"
            return true
        end
        return false 
    elseif self.tuto_state == "stage1dragemzfmove_herocontrol" then

        if msg.cmd == "herodraging" then
            return true
        end
        if msg.cmd == "tileclick" then
            if msg.tile.x == 3 and msg.tile.y == 2 then
                if self.control_state == "hero_confirm_control" then
                    self:onTutoMzfMoveEnd();
                end
                return true
            end
        end
         
        if msg.cmd == "herodragend" then
            if  self.ready_attack_enemy == nil and self.ready_moveto ~=  nil and self.ready_moveto.x == 3 and self.ready_moveto.y == 2 then
                self:onTutoMzfMoveEnd();
            else
                self.ready_moveto = nil
                self.ready_attack_enemy = nil
                self.tuto_state = "stage1dragemzfmove"
                return true
            end
            return true
        end
        return false
    elseif self.tuto_state == "tuto_stage1dragemzfskill1" then
        if msg.cmd == "onCardDragStart" and msg.card.cfg.id == 20096 then
            self.tuto_state = "tuto_dragemzfskill1_skillcontrol"--跳到技能控制状态
            return true
        end
        return false
    elseif self.tuto_state == "tuto_dragemzfskill1_skillcontrol" then--1号技能第二步
        if msg.cmd == "onCardDraging" then
            return true
        elseif msg.cmd == "onCardDragend" then
            local mo_tile = self.tileManager:getMouseOverTile()
            if mo_tile == nil or mo_tile.x ~= 7 or mo_tile.y ~= 2 then
                self.tuto_state = "tuto_stage1dragemzfskill1" --返回教程
                --msg.cmd = "enter_none" --回到空状态
                self.tileManager:setMouseOver(nil) --把瓷砖消除
                return true--放行
            else
                --[[self.tuto_state = "wait"
                    self:onStage1SkillCard1Release()
                ]]
                --TutoBox:CloseAllTuto()
                self:onTutoJytjEnd()
                return true--放行
            end
            return false
            --if 
        end
        return false
    
    elseif self.tuto_state == "stage1dragemzfskill1" then
        if msg.cmd == "onCardDragStart" and msg.card.cfg.id == 20096 then
            self.tuto_state = "stage1dragemzfskill1_skillcontrol"--跳到技能控制状态
            return true
        end
        return false
    elseif self.tuto_state == "stage1dragemzfskill1_skillcontrol" then--1号技能第二步
        if msg.cmd == "onCardDraging" then
            return true
        elseif msg.cmd == "onCardDragend" then
            local mo_tile = self.tileManager:getMouseOverTile()
            if mo_tile == nil or mo_tile.x ~= 7 or mo_tile.y ~= 2 then
                self.tuto_state = "stage1dragemzfskill1" --返回教程
                --msg.cmd = "enter_none" --回到空状态
                self.tileManager:setMouseOver(nil) --把瓷砖消除
                return true--放行
            else
                self.tuto_state = "wait"
                self:onStage1SkillCard1Release()
                return true--放行
            end
            return false
            --if 
        end
        return false
    elseif self.tuto_state == "stage1dragemzfskill2" then--沐子菲2号技能
        if msg.cmd == "onCardDragStart" and msg.card.cfg.id == 20046 then
            self.tuto_state = "stage1dragemzfskill2_skillcontrol"--跳到技能控制状态
            return true
        end
        return false
    elseif self.tuto_state == "stage1dragemzfskill2_skillcontrol" then--1号技能第二步
        if msg.cmd == "onCardDraging" then
            return true
        elseif msg.cmd == "onCardDragend" then
            local mo_tile = self.tileManager:getMouseOverTile()
            if mo_tile ~= nil and 
              (  
                (mo_tile.x == 6 and mo_tile.y == 2)
                or
                (mo_tile.x == 6 and mo_tile.y == 1)
                or
                (mo_tile.x == 6 and mo_tile.y == 3)
                or
                (mo_tile.x == 7 and mo_tile.y == 1)
                or
                (mo_tile.x == 7 and mo_tile.y == 3)
                or
                (mo_tile.x == 8 and mo_tile.y == 1)
                or
                (mo_tile.x == 8 and mo_tile.y == 2)
                or
                (mo_tile.x == 8 and mo_tile.y == 3)
              ) then

                
                self.tuto_state = "wait"
                self:onTutoLxdjEnd()
                return true--放行


            else
                self.tuto_state = "stage1dragemzfskill2" --返回教程
                --msg.cmd = "enter_none" --回到空状态
                self.tileManager:setMouseOver(nil) --把瓷砖消除
                return true--放行
            end
            --[[
            if mo_tile == nil or mo_tile.x ~= 6 or mo_tile.y ~= 2 then
                self.tuto_state = "stage1dragemzfskill2" --返回教程
                --msg.cmd = "enter_none" --回到空状态
                self.tileManager:setMouseOver(nil) --把瓷砖消除
                return true--放行
            else
                self.tuto_state = "wait"
                self:onTutoLxdjEnd()
                return true--放行
            end]]
        end
        return false
    elseif self.tuto_state == "stage1dragemzfcommonskill" then--第一关通用技能教程
        if msg.cmd == "onCardDragStart" and msg.card.cfg.id == 10005 then
            self.tuto_state = "stage1dragemzfcommonskill_skillcontrol"--跳到技能控制状态
            return true
        end
        return false
    elseif self.tuto_state == "stage1dragemzfcommonskill_skillcontrol" then--1号技能第二步
        if msg.cmd == "onCardDraging" then
            return true
        elseif msg.cmd == "onCardDragend" then
            local mo_tile = self.tileManager:getMouseOverTile()
            if mo_tile == nil or mo_tile.x ~= 3 or mo_tile.y ~= 2 then
                self.tuto_state = "stage1dragemzfcommonskill" --返回教程
                --msg.cmd = "enter_none" --回到空状态
                self.tileManager:setMouseOver(nil) --把瓷砖消除
                return true--放行
            else
                self.tuto_state = "wait"
                self:onStage1CommonSkillRelease()
                return true--放行
            end
        end
        return false
    --标记设计
    elseif self.tuto_state == "zy_bjsj" then
        if msg.cmd == "onCardDragStart" and msg.card.cfg.id == 20083 then
            self.tuto_state = "zy_bjsj_skillcontrol"--跳到技能控制状态
            return true
        end
        return false
    elseif self.tuto_state == "zy_bjsj_skillcontrol" then
        if msg.cmd == "onCardDragStart" and msg.card.cfg.id == 20083 then
            self.tuto_state = "zy_bjsj_skillcontrol"--跳到技能控制状态
            return true
        elseif msg.cmd == "onCardDraging" then
            return true
        elseif msg.cmd == "onCardDragend" then
            local mo_tile = self.tileManager:getMouseOverTile()
            local isIllegal = false

            if mo_tile ~= nil then
                if ( mo_tile.x == 4 and mo_tile.y == 2 ) or ( mo_tile.x == 4 and mo_tile.y == 1 ) or ( mo_tile.x == 4 and mo_tile.y == 3 )  or ( mo_tile.x == 4 and mo_tile.y == 4 )then
                    isIllegal = true
                end
            end

            --if mo_tile == nil or mo_tile.x ~= 4 or mo_tile.y ~= 2 then
            if not isIllegal then
                self.tuto_state = "zy_bjsj" --返回教程
                --msg.cmd = "enter_none" --回到空状态
                self.tileManager:setMouseOver(nil) --把瓷砖消除
                return true--放行
            else
                self.tuto_state = "wait"
                --self:onStage1ULTRelease()
                self:onZyBJSJEnd()
                return true--放行
            end
        end
        return false
        
    elseif self.tuto_state == "stage1dragemzfskillult" then
        if msg.cmd == "onCardDragStart" then
            self.tuto_state = "stage1dragemzfskillult_skillcontrol"--跳到技能控制状态
            return true
        end
        return false
    elseif self.tuto_state == "stage1dragemzfskillult_skillcontrol" then--1号技能第二步
        if msg.cmd == "onCardDraging" then
            return true
        elseif msg.cmd == "onCardDragend" then
            local mo_tile = self.tileManager:getMouseOverTile()
            --if mo_tile == nil or mo_tile.x ~= 6 or mo_tile.y ~= 2 then
            if mo_tile == nil or mo_tile.x ~= 4 or mo_tile.y ~= 3 then
                self.tuto_state = "stage1dragemzfskillult" --返回教程
                --msg.cmd = "enter_none" --回到空状态
                self.tileManager:setMouseOver(nil) --把瓷砖消除
                return true--放行
            else
                self.tuto_state = "wait"
                --self:onStage1ULTRelease()
                self:onPJEnd()
                return true--放行
            end
        end
        return false
    elseif self.tuto_state == "click_roundend" then

        if msg.cmd == "roundend" then
            return true
        end

        return false
        
    elseif self.tuto_state == "wait" then
        return false
    
    elseif self.tuto_state == "no_aiguild" then
        if msg.cmd == "AIGuild" then
            return false
        end
--[[    elseif self.tuto_state == "ozf_only" then

        if ( (msg.cmd == "herodragstart" or msg.cmd == "heroclick" ) and msg.hero.hero_id == 1 ) or  msg.cmd == "herodraging" or msg.cmd == "herodragend" then
            --self.tuto_state = "stage1dragemzfmove_herocontrol"
            return true
        end

        return false
]]
    end
    return true
end

function BattleScene:enableAIAction()
    self.ai_noti = UnityEngine.PlayerPrefs.GetInt("AIGUIDENOTI", 1) == 1
    if self.ai_noti ~= true then
        return
    end
    if self.flag ~= self.battleLogic.flag then
        return
    end
    if self.aiguild_cor  == nil then

        self.battleLogic:cacheAIQueue() --缓存AI队列

        local ai_delegate = self.battleLogic.onAIMsgDelegate;--缓存AI代理

        local next_msg = nil;
        self.battleLogic.onAIMsgDelegate = AsyncUI.action(function(msg, onend, flag)

            next_msg = msg; 

            return true
        end, true, false)
        self.battleLogic:startAI(self.flag, nil)

        self.battleLogic.onAIMsgDelegate = ai_delegate;
        self.battleLogic:resumeAIQueue() --还原AI队列

        
        --local _msg = json.encode(next_msg)

        --UnityEngine.Debug.Log('AI MSG:'.._msg);

        if next_msg.bcmd == "release_skill" then
            local skill_card = self.battleLogic:getSkillCardWithNo(next_msg.sk_no)
            local start_pos = skill_card.view.transform.position
            --start_pos = self.UICam:WorldToScreenPoint(start_pos)
            local _tile = self.tileManager:getTile(next_msg.x, next_msg.y)
            local end_pos = _tile:getUnitPos() --_tile.view.gameObject.transform.position
            --end_pos = self.UICam:WorldToScreenPoint(end_pos)
            self.ai_tuto:ShowHands( (start_pos.x)..'|'..(start_pos.y)..'|'..(end_pos.x)..'|'..end_pos.y);
        --{bcmd = "moveto", hero_id = self.dragingHero.hero_id, x = self.ready_moveto.x, y = self.ready_moveto.y, noti = "noti_tuto_moveend"}
        elseif next_msg.bcmd == "moveto" then
            local hero = self.battleLogic:getHeroWithId(next_msg.hero_id)
            local hero_tile = self.tileManager:getTile(hero.x, hero.y)
            local start_pos = hero_tile:getUnitPos() 
            local end_pos = self.tileManager:getTile(next_msg.x, next_msg.y):getUnitPos()
            self.ai_tuto:ShowHands( (start_pos.x)..'|'..(start_pos.y)..'|'..(end_pos.x)..'|'..end_pos.y);
        
        elseif next_msg.bcmd == "attack" then
            local hero = self.battleLogic:getHeroWithId(next_msg.hero_id)
            local hero_tile = self.tileManager:getTile(hero.x, hero.y)
            local start_pos = hero_tile:getUnitPos() 
            local tgt = self.battleLogic:getHeroWithId(next_msg.tgt_id)
            local tgt_tile = self.tileManager:getTile(tgt.x, tgt.y)
            local end_pos = tgt_tile:getUnitPos() 
            self.ai_tuto:ShowHands( (start_pos.x)..'|'..(start_pos.y)..'|'..(end_pos.x)..'|'..end_pos.y);
        elseif next_msg.bcmd == "roundend" then
            --local hero = self.battleLogic:getHeroWithId(next_msg.hero_id)
            --local hero_tile = self.tileManager:getTile(hero.x, hero.y)

            --local start_pos = self.skipBtn.gameObject.transform.position
            --local start_pos = self.skipBtn.gameObject.transform.localPosition + Vector3(-100, -100 , 0)

            local org_pos = self.skipBtn.gameObject.transform.position
            self.skipBtn.gameObject.transform.localPosition = self.skipBtn.gameObject.transform.localPosition + Vector3(-100, 50 , 0)
            local start_pos = self.skipBtn.gameObject.transform.position

            self.skipBtn.gameObject.transform.localPosition = self.skipBtn.gameObject.transform.localPosition + Vector3(100, -80 , 0)
            local end_pos = self.skipBtn.gameObject.transform.position
            self.skipBtn.gameObject.transform.position = org_pos
            
            self.ai_tuto:ShowHands( (start_pos.x)..'|'..(start_pos.y)..'|'..(end_pos.x)..'|'..end_pos.y);
        end

        self.aiguild_cor = coroutine.start(AsyncUI.action(function()
            if not AsyncUI.step(1) then return end
            --UnityEngine.Debug.Log('WWWW');
            self.aiguild_cor = nil;
        end, true, false));
    end
end

function BattleScene:disableAIAction()
    if self.aiguild_cor ~= nil then
        coroutine.stop(self.aiguild_cor)
        self.aiguild_cor = nil;
    end
end

--[[
function BattleScene:AIFsm(msg)
    if msg.cmd == "AIGuild" and self:aiTrigger() and self.control_state ~= "reformation" then
        self:enableAIAction();
    else
        self:disableAIAction();
    end
end
]]


--简单状态机
function BattleScene:simpleFSM(msg)
    --UnityEngine.Debug.Log("onDebugInfoClick")

    -- table.insert( self.oprating,{ data=msg , time =  } )

    --self:AIFsm(msg);--ai 状态机

    --是否ui事件执行传递
    local camera_cross = self:UICameraFSM(msg)
    if not camera_cross then
        return
    end

    --是否执行教程拖过
    local tuto_cross = self:TutoControlFSM(msg)
    if not tuto_cross then
        return
    end


    local cmd = msg.cmd



    if self.fsmcallbacks['onEvent'..cmd] ~= nil then
        --onEventonCardDragStart
        local ocmd_func = self.fsmcallbacks['onEvent'..cmd];
        ocmd_func(msg);
    end


    

    --初始化状态，
    if self.control_state == "none" then
        --教程， 必须按照指定的规则
        --角色控制移动状态
        --点击角色
        if cmd == "heroclick" then
            --开始拖拽角色
            --self:onNoneHeroClick(msg);
            self:onEnterHeroControlState(msg)
        elseif cmd == "herodragstart" then
            --点击卡牌
            --self:onNoneHerodragstart(msg)
            self:onEnterHeroDragStartCheck(msg)
        elseif cmd == "onCardClick" then
            --开始拖拽卡牌
            self:checkSkillEnable(msg)
        elseif cmd == "onCardDragStart" then
            self:checkSkillEnable(msg)
        elseif cmd == "roundend" then
            self:sendNewRound()
        elseif cmd == "enter_none" then
            self:onEnterNoneState()
        elseif cmd == "auto_click" then
            self:onEnterAuto()
        elseif cmd == "hero_moveend" then
            self:onEnterHeroControlState(msg)
        elseif cmd == "tileclick" then
            self:focusOnTile(msg.tile)
        elseif cmd == "AIGuild" then
            self:enableAIAction();
        --elseif cmd == "tiledragstart" then
            --self:onEnterCameraDrag()
        elseif cmd == "OnCardTouchDown" then
            --self:onEnterWaitCardActionState() --进入等待技能卡状态
        elseif cmd == "OnFocusHero" then
        elseif cmd == "onCardDragcancel" then
        end
    elseif self.control_state == "MoveINIng" then
        if cmd == "MoveInAnimEND" then--进入结束
            
        end
    elseif self.control_state == "WaitSkillCardAction" then --等待技能卡触发

        if cmd == "OnCardTouchUp" then
            self:onEnterNoneState()
        elseif cmd == "OnBattleMsgExec" then
            self:onEnterNoneState()
        elseif cmd == "onCardClick" then
            --开始拖拽卡牌
            self:checkSkillEnable(msg)
        elseif cmd == "onCardDragStart" then
            self:checkSkillEnable(msg)
        elseif cmd == "enter_none" then
            self:onEnterNoneState()
        end
    elseif self.control_state == "tutorial" then
        --教程等待
        if cmd == "herodragstart" then
            self:onTutorialHeroDragStart(msg)
        elseif cmd == "onCardDraging" then
            self:onTutorialCardDrag(msg)
        elseif cmd == "onCardDragend" then
            --结束拖拽卡牌
            self:onTutirialCardDragEnd(msg)
        elseif cmd == "roundend" then
            self:onTutorialSkipClick()
        end
    elseif self.control_state == "tutorial_waiting" then
        if cmd == "tutorial_waiting_end" then
            self:switchFSMToState("tutorial")
        elseif cmd == "tutorial_end" then
            self:switchFSMToState("none")
        end
    elseif self.control_state == "tutorial_hero_control" then
        if cmd == "herodraging" then
            self:onEnterHeroDraging(msg)
        elseif cmd == "herodragend" then
            --self:onEnterHeroDragEnd(msg)
            self:tutorialHeroDragEnd(msg)
        end
    elseif self.control_state == "hero_control" then
        --等待二次确认状态
        if cmd == "heroclick" then
            --点击角色
            self:onHeroControlHeroClick(msg)
        elseif cmd == "heroFingerDown" then
            --手指点在目标上
            self:onHeroConfirmFingerDown(msg)
        elseif cmd == "herodragstart" then
            --开始拖拽角色
            self:onEnterHeroDragStartCheck(msg)
        elseif cmd == "tileclick" then
            self:onHeroControlTileClick(msg)
        elseif cmd == "roundend" then
            self:sendNewRound()
        elseif cmd == "enter_none" then
            self:onEnterNoneState()
        elseif cmd == "auto_click" then
            self:onEnterAuto()
        elseif cmd == "onCardClick" then
            --点击卡牌
            self:checkSkillEnable(msg)
        elseif cmd == "onCardDraging" then
            --卡牌拖拽中
            self:checkSkillEnable(msg)
        elseif cmd == "onCardDragStart" then
            --开始拖拽卡牌
            -- self:startSkillDrag(msg.card)
        elseif cmd == "onCardDragend" then
            --结束拖拽卡牌
            self:onEnterSkillDragEnd(msg)
        elseif cmd == "hero_moveend" then
            
            
        elseif cmd == "OnBattleMsgExec" then
            --当遇到操作
            self:onEnterNoneState()
        
        elseif cmd == "drag_tocancel" then
            self.operateCancel:SetState(true, self.dragPos)
        elseif cmd == "drag_operateCancel" then
            self:onEnterNoneState()
        elseif cmd == "AIGuild" then
            self:enableAIAction();
        elseif cmd == "OnCardTouchDown" then
            --self:onEnterWaitCardActionState() --进入等待技能卡状态
        --elseif cmd == "tiledragstart" then
            --self:onEnterCameraDrag()
        end
    elseif self.control_state == "hero_confirm_control" then
        if cmd == "tileclick" then
            --点击地板
            self:onHeroConfirmTileClick(msg)
        elseif cmd == "heroFingerDown" then
            --手指点在目标上
            self:onHeroConfirmFingerDown(msg)
        
        elseif cmd == "heroclick" then
            --点击角色
            self:onHeroConfirmHeroClick(msg)
        elseif cmd == "roundend" then
            self:onHeroConfirmNewround(msg)
        elseif cmd == "enter_none" then
            self:onEnterNoneState()
        elseif cmd == "auto_click" then
            self:onEnterAuto()
            
        elseif cmd == "drag_tocancel" then
            self.operateCancel:SetState(true, self.dragPos)
        elseif cmd == "OnBattleMsgExec" then
            --self:preMoveToTile(self.confirmTile);
            self.current_hero.view:preMoveToTile(self.current_hero:getMyTile() );
            self:onEnterNoneState()

        elseif cmd == "AIGuild" then
            --self:enableAIAction();
        elseif cmd == "drag_operateCancel" then
            self.current_hero.view:preMoveToTile(self.current_hero:getMyTile() );
            self:onEnterNoneState()
        --elseif cmd == "tiledragstart" then
            --self:onEnterCameraDrag()
        end
    elseif self.control_state == "hero_drag_start" then
        --开始拖拽角色
        if cmd == "herodragstart" then
            --开始拖拽角色
            self:onEnterHeroDragStartCheck(msg)
        elseif cmd == "herodraging" then
            --角色拖拽中
            self:onEnterHeroDraging(msg)
        elseif cmd == "drag_toempty" then
            self:onEnterHeroDraging(msg)
        elseif cmd == "herodragend" then
            --角色拖拽结束
            self:onEnterHeroDragEnd(msg)
        elseif cmd == "roundend" then
            self:sendNewRound()
        elseif cmd == "enter_none" then
            self:onEnterNoneState()
        elseif cmd == "auto_click" then
            self:onEnterAuto()
        elseif cmd == "OnCardTouchDown" then
            --self:onEnterWaitCardActionState() --进入等待技能卡状态
        elseif cmd == "drag_tocancel" then
            self.operateCancel:SetState(true, self.dragPos)
        elseif cmd == "OnBattleMsgExec" then
            self:onEnterNoneState()
        elseif cmd == "drag_operateCancel" then
            self:onEnterNoneState()
        elseif cmd == "onCardDragcancel" then
            self:onEnterNoneState()
        end
    elseif self.control_state == "skill_control" then
        --技能控制状态
        if cmd == "heroclick" then
            --点击角色
            self:onEnterSkillTargetCheck(msg)
        elseif cmd == "heroFingerDown" then
            --按住角色
            self:onEnterSkillFingerDownCheck(msg)
        elseif cmd == "tileclick" then
            self:onEnterSkillTileCheck(msg.tile)
        elseif cmd == "onCardClick" then
            --点击卡牌
            self:onSkillClickAg(msg)
        elseif cmd == "herodragstart" then
            --开始拖拽角色
            self:onEnterHeroDragStartCheck(msg)
        elseif cmd == "onCardDraging" then
            --卡牌拖拽中
            self:checkSkillEnable(msg)
        elseif cmd == "onCardDragStart" then
            --开始拖拽卡牌
            -- self:startSkillDrag(msg.card)
        elseif cmd == "onCardDragend" then
            --结束拖拽卡牌
            self:onEnterSkillDragEnd(msg)
        elseif cmd == "roundend" then
            self:sendNewRound()
        elseif cmd == "enter_none" then
            self:onEnterNoneState()
        elseif cmd == "auto_click" then
            self:onEnterAuto()
            
        elseif cmd == "drag_tocancel" then
            self.operateCancel:SetState(true, self.dragPos)
        elseif cmd == "drag_operateCancel" then
            self:onEnterNoneState()
        elseif cmd == "OnBattleMsgExec" then
            self:onEnterNoneState()
        elseif cmd == "onCardDragcancel" then
            self:onEnterNoneState()
        elseif cmd == "AIGuild" then
            --self:enableAIAction();
        end
    elseif self.control_state == "reformation" then --编队
        if cmd == "heroclick" then
            self:onEnterReformationConfirm(msg)
        elseif cmd == "herodragstart" then
            -- print("reformation hero dragstart")
            self:onEnterReformationConfirm(msg)
        elseif cmd == "reformation_end" then
            --self:onEnterNoneState()
            self:onReformationCmdEnd();
        elseif cmd == "auto_click" then
            if not self.isPVP and not self.isAsynPVP then
                GameConfig.pveAuto = not GameConfig.pveAuto
                self.RightBtns[3]:MakeSelectWithPms(not GameConfig.pveAuto)
            end
        elseif cmd == "ToRoformationTuto" then--去编队教程
            self:switchFSMToState("reformation_tuto")
        elseif cmd == "OnEndReformationClick" then
            self:doOnEndReformationClick()
        end
    elseif self.control_state == "ReformationTutoEndIng" then
        if cmd == "OnEndReformationClick" then
            self:doOnEndReformationClick()
        end
    elseif self.control_state == "reformation_tuto" then --编队教程状态

        if cmd == "heroclick" then
            self:onEnterReformationTutoHeroClick(msg)
        elseif cmd == "tileclick" then
            self:onEnterReformationTutoTileClick(msg)
        elseif cmd == "herodragstart" then
            
            self:onEnterReformationTutoHeroDragstart(msg)
        end
    elseif self.control_state == "reformationtuto_confirm" then

        if cmd == "herodraging" then
            self:onReformationConfirmDraging(msg)
        elseif cmd == "herodragend" then
            self:onEnterReformationTutoHeroEnd(msg)
        end
    elseif self.control_state == "reformation_confirm" then --编队
        if cmd == "heroclick" then
            self:onReformationConfirmHeroClick(msg)
        elseif cmd == "tileclick" then
            --tile
            self:onReformationConfirmTileClick(msg)
        elseif cmd == "herodragstart" then
        elseif cmd == "herodraging" then
            self:onReformationConfirmDraging(msg)
        elseif cmd == "herodragend" then
            self:onReformationDragend(msg)
        elseif cmd == "auto_click" then
            self:onEnterAuto()
            -- if not self.isPVP and not self.isAsynPVP then
            --     GameConfig.pveAuto = not GameConfig.pveAuto
            --     self.RightBtns[3]:MakeSelectWithPms(not GameConfig.pveAuto)
            -- end
        elseif cmd == "OnEndReformationClick" then
            self:doOnEndReformationClick()
            -- self:onEnterNoneState()
        end
    elseif self.control_state == "Auto" then
        if cmd == "auto_click" then
            self:onAutoStateAutoClick()
        elseif cmd == "heroclick" then
            self:onHeroClick(msg)
        elseif cmd == "tileclick" then
            self:focusOnTile(msg.tile)
        end
    elseif self.control_state == "reformationWait" then
        if cmd == "reformation_end" then
            self:onReformationCmdEnd();
        end
    elseif self.control_state == "asyn_pvp_record" then
        if cmd == "heroclick" then
            self:onHeroClick(msg)
        end
    elseif self.control_state == "MyAiState" then
        if cmd == "heroclick" then
            self:onHeroClick(msg)
        end
    elseif self.control_state == "CameraDraging" then --拖拽摄像机状态
        --[[if cmd == "tiledragend" then --地板拖拽结束
            if self.control_oldState == "hero_control" then
                self:switchFSMToState(self.control_oldState ,  self.hero_control_state_msg)
            else
                self:onEnterNoneState()
            end
            
        end]]
    end
end
--[[
function BattleScene:onEnterCameraDrag()
    --UnityEngine.Debug.Log("onEnterCameraDrag");
    if self.battleLogic.isBigMap then
        self:switchFSMToState("CameraDraging")
    end
    
end]]

function BattleScene:onEnterWaitCardActionState()
    self:switchFSMToState("WaitSkillCardAction")
end

function BattleScene:onReformationCmdEnd( )
    if self.battleLogic.isMyTeamAI then
        self:switchFSMToState("MyAiState")
    else
        if not self.isPVP then
            self:onEnterNoneState()
            if not self.isAsynPVP then
                if BattleData.repeatCount > 0 then
                    GameConfig.pveAuto = true
                end
                
                if GameConfig.pveAuto then
                    
                    self:OnClickAutoAct()
                else
                    --self:onEnterNoneState()
                end
            end
        else
            self:onEnterNoneState()
        end
    end
end

function BattleScene:onTutorialHeroDragStart(msg)
    --print("msg.id:"..msg.hero.id);
    if msg.hero.id == 10001 then
        self:switchFSMToState("tutorial_hero_control")
        self.dragingHero = msg.hero
        self:showHeroControlUI(msg)
    end
end

function BattleScene:tutorialHeroDragEnd()
    local onErr = AsyncUI.action(function()
        self:switchFSMToState("tutorial")
        self:restoreAimUnits();
        self:restoreAttackedAimUnits()
        self:setNoneState()
    end, true, false)
    if self.tuto_stage == 1 and self.battleLogic.round == 1 then
        --tutorial_waiting
        if self.ready_moveto ~= nil and not self.ready_moveto:isMoveAble() then
            onErr()
            return
        end
        if self.ready_moveto == nil or self.ready_moveto.x ~= 4 or self.ready_moveto.y ~= 2 then
            onErr()
            return
        end

        local _msg = {bcmd = "moveto", hero_id = self.dragingHero.hero_id, x = self.ready_moveto.x, y = self.ready_moveto.y, noti = "noti_tuto_moveend"}
        self:sendToBattle(_msg)

        TutoBox:CloseAllTuto()
        self:switchFSMToState("tutorial_waiting")
        return
    elseif self.tuto_stage == 1 and self.battleLogic.round == 3 then
        if self.ready_moveto == nil or self.ready_attack_enemy == nil then
            onErr()
            return
        end
        if self.ready_moveto.x ~= 6 or self.ready_moveto.y ~= 2 then
            onErr()
            return
        end
        if not self.dragingHero:isAttackAble() then
            onErr()
            return
        end
        local _msg = {bcmd = "moveto", hero_id = self.dragingHero.hero_id, x = self.ready_moveto.x, y = self.ready_moveto.y}
        self:sendToBattle(_msg)
        self:sendToBattle({bcmd = "attack", hero_id = self.dragingHero.hero_id, tgt_id = self.ready_attack_enemy.hero_id, noti = "tuto_stage1attack_end"})
        self:switchFSMToState("tutorial_waiting")
        self:restoreAimUnits();
        TutoBox:CloseAllTuto()
        return
    elseif self.tuto_stage == 1 and self.battleLogic.round == 5 then
        if #self.battleLogic.skill_cards > 0 then
            onErr()
            return
        end

        if self.ready_moveto == nil or self.ready_moveto.x ~= 6 or self.ready_moveto.y ~= 2 then
            onErr()
            return
        end
        if self.ready_attack_enemy == nil then
            onErr()
            return
        end
        self:sendToBattle({bcmd = "attack", hero_id = self.dragingHero.hero_id, tgt_id = self.ready_attack_enemy.hero_id, noti = "tuto_attack_last_end"})
        self:switchFSMToState("tutorial_waiting")
        self:restoreAimUnits();
        TutoBox:CloseAllTuto()
        return
    else
    end
    if self.ready_moveto == nil or self.ready_attack_enemy == nil then
        onErr()
        return
    end
    if self.ready_moveto.x ~= 2 or self.ready_moveto.y ~= 2 then
        onErr()
        return
    end
    if not self.dragingHero:isMoveAble() then
        return
    end
    local _msg = {bcmd = "moveto", hero_id = self.dragingHero.hero_id, x = self.ready_moveto.x, y = self.ready_moveto.y}
    self:sendToBattle(_msg)
    self:sendToBattle({bcmd = "attack", hero_id = self.dragingHero.hero_id, tgt_id = self.ready_attack_enemy.hero_id, noti = "tuto_attack_end"})
    TutoBox:show(false)
    self:switchFSMToState("tutorial_waiting")
    self:restoreAimUnits();
end

function BattleScene:focusOnTile(tile)
    self.tileSelectGo:SetActive(true)
    local tileview = tile.view
    self.tileSelectGo.transform.position = tileview.transform.position
    self.tileTerrian:ShowTile(tile)
    if tile.current ~= nil and tile.current.isBlock == 0 then
        self:SelectHeroHead(tile.current)

        --显示敌人的攻击范围
        if tile.current.isEnemy then
            self:showBattleHeroAttackTiles(tile.current);
        end

    else
        self.damageWindow:SetActive(true) 
        self.LBigHead:InScreen(false)
        self.RBigHead:InScreen(false)
        --self.WinBar:SetActive(true)
        self:setWinBar(true)

        --隐藏所有的范围
        self.tileManager:hideAll()
    end
end

function BattleScene:setWinBar(show)
    if self.isPVP then
        self.WinBar:SetActive(false)
        return
    end
    if self.battleLogic.isBoss then
        self.WinBar:SetActive(false)
        return
    end

    if self.isTuto then
        local tutoStep = self.cvsGO.transform:Find("TutoStep/grid")
        if tutoStep then
            tutoStep.gameObject:SetActive(show)
        end
        return
    end

    if not self.reformationEnd then
        return
    end
    self.WinBar:SetActive(show)
end

function BattleScene:onReformationHeroClick(msg)
    -- body hero
end

function BattleScene:ShowOperateCancel(b)
    if not self.reformationEnd then
        return
    end

    -- if self.opCancelShow == b then
    --     return
    -- end

    self.opCancelShow = b

    if self.rbtw ~= nil then
        self.rbtw:Kill()
        self.rbtw = nil
        self.doOpCancelAnim = false
        coroutine.stop(self.opCor)
        self.opCor = nil
    end

    if self.doOpCancelAnim then
        return
    end
    self.doOpCancelAnim = true
    self.opCor = coroutine.start(AsyncUI.action(function()
        if not AsyncUI.step(1) then return end
        if self.lastOpCancelShow == self.opCancelShow then
            self.doOpCancelAnim = false
            return
        end

        self.lastOpCancelShow = self.opCancelShow

        if self.operateCancel.isIn then
            SeManager.Instance:PlaySe("ui_duoxuankuang2")
        end
        self.opCancel:SetActive(self.opCancelShow)
        self.operateCancel:SetActive(self.opCancelShow)

        local rActive = not self.opCancelShow
        

        local tr = self.rightBtnGo.transform
        
        if self.rightBtnGo_posx == nil then
            --[[
            tr.gameObject:SetActive(true);
            
            tr.gameObject:SetActive(false);
            ]]
            self.rightBtnGo_posx = tr.localPosition.x
        end
        local aimPos = tr.localPosition
        if rActive then
            tr.localPosition = Vector3(165 + self.rightBtnGo_posx, aimPos.y, aimPos.z)
            aimPos.x = self.rightBtnGo_posx
        else
            tr.localPosition = Vector3(self.rightBtnGo_posx, aimPos.y, aimPos.z)
            aimPos.x = 165 + self.rightBtnGo_posx
        end
        self.rbtw = tr:DOLocalMove(aimPos, 0.3):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.rightBtnGo:SetActive(rActive)
                    self.doOpCancelAnim = false
                    self.rbtw = nil
                    self.opCor = nil
                end, true, false)
            ))
    end, true, false), self.transform)

    
end

function BattleScene:onEnterReformationTutoHeroClick(msg)
    
    if msg.hero.id == 10006 then
        self.reformation_a = msg.hero
        local tile = msg.hero:getMyTile()
        
        self:yellowReformationTile(tile.x, tile.y)
    else
        
    end
end

function BattleScene:onEnterReformationTutoHeroDragstart(msg)
    if msg.hero.id == 10006 then
        
        self.reformation_a = msg.hero
        local tile = msg.hero:getMyTile()
        self:yellowReformationTile(tile.x, tile.y)

        self:switchFSMToState("reformationtuto_confirm")
    else

    end
end

function BattleScene:onEnterReformationTutoTileClick(msg)
    if msg.tile.x == 2 and msg.tile.y == 2 and self.reformation_a ~= nil then
        self.battleLogic:changeHeroTile(self.reformation_a, msg.tile)
        self:showReformationTiles()
        self:onReformationTutoEnd()--编队教程结束
    end
end

function BattleScene:onEnterReformationTutoHeroEnd(msg)

    self.dragPos = nil
    self.PBattle:onDragEnd()
    -- self.DragLineManager.StaticEndDrag()
    self.dragGirl:EndDrag()
    self:showReformationTiles()
    local moseover_tile = self.tileManager:getMouseOverTile()
    if moseover_tile == nil or moseover_tile.x ~= 2 or moseover_tile.y ~= 2 then
        self:switchFSMToState("reformation_tuto")
    else
        self.battleLogic:changeHeroTile(self.reformation_a, moseover_tile)
        self:onReformationTutoEnd()--编队教程结束
    end
    
end




function BattleScene:yellowReformationTile(x,y)

    self.PBattle.t_down = self.PBattle:getBlankWithXY( x,  y)
    self.PBattle:yellowBlank(self.PBattle.t_down)
end

function BattleScene:onEnterReformationConfirm(msg)
    if msg.hero.isEnemy ~= self.flag or msg.hero.isNPC then
        return
    end
    self:switchFSMToState("reformation_confirm")
    self.reformation_a = msg.hero
    if msg.hero ~= nil then
        local tile = msg.hero:getMyTile()
        --[[
        self.PBattle.t_down = self.PBattle:getBlankWithXY(tile.x, tile.y)
        self.PBattle:yellowBlank(self.PBattle.t_down)
        ]]
        self:yellowReformationTile(tile.x, tile.y)
    -- local pos = tile:getUnitPos() + Vector3(0, 0.5, 0)
    -- pos.z = 0
    -- self.DragLineManager.StaticStartDrag(pos,0)
    end
end
function BattleScene:onReformationConfirmHeroClick(msg)
    --print("onReformationConfirmHeroClick( msg) onReformationConfirmHeroClick( msg)");
    if self.reformation_a == msg.hero then
    else
        
        self.battleLogic:switchHeroTile(self.reformation_a, msg.hero)
    end
    self.reformation_a = nil
    self:switchFSMToState("reformation")
end
function BattleScene:onReformationConfirmTileClick(msg)
    if not self.battleLogic:isTileInReformationList(self.flag, msg.tile) then
        self.reformation_a = nil
        self:switchFSMToState("reformation")
        return
    end
    local mtile = self.reformation_a:getMyTile()
    if msg.tile == mtile then
    else
        self.battleLogic:changeHeroTile(self.reformation_a, msg.tile)
    end

    self.reformation_a = nil
    self:switchFSMToState("reformation")
end

function BattleScene:onReformationConfirmDraging(msg)
    if self.dragPos ~= nil then
        -- self:UpdateDragLine()
        local pos = self.UICam:ScreenToWorldPoint(self.dragPos)
        pos = Vector3(pos.x, pos.y, 0) - Vector3(0, 1, 0)
        self.dragGirl:Drag(pos)
        self.dragGirl:MakeDrag(self.girlDir)
        local mou_tile = self.tileManager:getMouseOverTile()
        if mou_tile ~= nil then
            local t_up = self.PBattle:getBlankWithXY(mou_tile.x, mou_tile.y)
            self.PBattle:yellowUpBlank(t_up)
        end
    end
end

function BattleScene:onReformationDragend(msg)
    self.dragPos = nil
    self.PBattle:onDragEnd()
    -- self.DragLineManager.StaticEndDrag()
    self.dragGirl:EndDrag()

    local moseover_tile = self.tileManager:getMouseOverTile()
    if moseover_tile == nil then
        self.reformation_a = nil
        self:switchFSMToState("reformation")
    else
        if moseover_tile.current ~= nil then
            self:onReformationConfirmHeroClick({hero = moseover_tile.current})
        else
            self:onReformationConfirmTileClick({tile = moseover_tile})
        end
    end
end

--改变状态机状态
function BattleScene:switchFSMToState(_state, msg)
    -- body

    local oldState = self.control_state
    
    self.control_oldState = oldState
    self.control_oldState_msg = msg

    if self.fsmcallbacks["onLeave" .. oldState] ~= nil then
        local ol = self.fsmcallbacks["onLeave" .. oldState]
        ol(msg)
    end

    self.control_state = _state

    if self.fsmcallbacks["onEnter" .. _state] ~= nil then
        local ol = self.fsmcallbacks["onEnter" .. _state]
        ol(msg)
    end
end

--角色二次验证按在角色上
function BattleScene:onHeroConfirmFingerDown(msg)
    if msg.hero.isEnemy == self.current_hero.isEnemy then
        --自己人
    else
        local tile = msg.hero:getMyTile()
        local aimTiles = {tile}
        self:bigAimUnits(aimTiles)

        self:SelectHeroHead(msg.hero)
    end
end

--角色二次验证点击地板状态
function BattleScene:onHeroConfirmTileClick(msg)
    local canMove = self.current_hero:checkInMoveArea(msg.tile)
    --可以移动的地板
    if canMove then
        --其他地板
        if self.confirmTile == msg.tile then
            --自已的地板发送移动指令
            self:sendToBattle({bcmd = "moveto", hero_id = self.current_hero.hero_id, x = msg.tile.x, y = msg.tile.y, noti = "noti_move_end"})
            self:onEnterNoneState()
        else
            --重新预移动
            self:OnEnterPreMoveTrigger(msg)
        end
    else
        --已经预移动
        if self.confirmTile ~= nil then
            --发送移动指令
            self:sendToBattle({bcmd = "moveto", hero_id = self.current_hero.hero_id, x = self.confirmTile.x, y = self.confirmTile.y, noti = "noti_move_end"})
            self:onEnterNoneState()
        else
            --变为空状态
            --self:onEnterNoneState();
        end
    end
end

function BattleScene:onHeroConfirmNewround(msg)
    -- body
    if self.current_hero.view.now_x ~= self.current_hero.x or self.current_hero.view.now_y ~= self.current_hero.y then
        self:sendToBattle(
            {
                bcmd = "moveto",
                hero_id = self.current_hero.hero_id,
                x = self.current_hero.view.now_x,
                y = self.current_hero.view.now_y
            }
        )
    end
    self:sendNewRound()
end

--角色二次验证点击角色状态
function BattleScene:onHeroConfirmHeroClick(msg)
    --自己人
    if msg.hero.isEnemy == self.current_hero.isEnemy then
        --点了自己
        if self.current_hero == msg.hero then
            --点了友方
            --如果点了自己就走回去
            local tile = self.tileManager:getTile(self.current_hero.x, self.current_hero.y)
            self.current_hero.view:preMoveToTile(tile, nil)
            --返回空状态
            self:onEnterNoneState(msg)
        else
            --已经预移动
            if self.confirmTile ~= nil then
                --选中友方(需要在移动完后调用)
                --self:onEnterHeroControlState(msg);
                --self.changeAliyAfterMoveFMS = msg
                --发送移动指令
                self:sendToBattle(
                    {
                        bcmd = "moveto",
                        hero_id = self.current_hero.hero_id,
                        x = self.confirmTile.x,
                        y = self.confirmTile.y,
                        noti = "noti_move_end"
                    }
                )
                --self.confirmTile = nil;
                self:onEnterNoneState(msg)
            else
                --切换到新状态
                self:onEnterHeroControlState(msg)
            end
        end

        do
            return
        end
    end

    local canAttack = (self.current_hero:checkInAttackArea(msg.hero:getMyTile()) and self.current_hero:isEnemyAttackableWithoutRange(msg.hero))
    --可以攻击的角色
    if canAttack then
        if self.ready_attack_enemy == msg.hero then
            --之前的
            --发送攻击指令
            local path = self.current_hero:findAttackTilePath(self.ready_attack_enemy:getMyTile(), self.tileManager:getTile(self.current_hero.view.now_x, self.current_hero.view.now_y), nil, -100)
            --判断是否需要移动
            if path ~= nil and #path > 1 then
                --倒数第二个点是移动到的目标点，最后一点是敌人
                local movetgt = path[#path - 1]
                --发送移动指令
                self:sendToBattle({bcmd = "moveto", hero_id = self.current_hero.hero_id, x = movetgt.x, y = movetgt.y})
            else
                --[[if self.current_hero.view.now_x ~= self.current_hero.x or self.current_hero.view.now_y ~= self.current_hero.y then
                    self.current_hero.view:tpToTarget(self.tileManager:getTile(self.current_hero.view.now_x, self.current_hero.view.now_y), self.current_hero:getMyTile()  )
                end]]
            end

            --发送攻击指令
            self:sendToBattle({bcmd = "attack", hero_id = self.current_hero.hero_id, tgt_id = self.ready_attack_enemy.hero_id})
            self:onEnterNoneState()
        else
            --新的
            --重新预移动
            self:OnEnterPreMoveTrigger(msg)
        end
    else
        --不可攻击的角色
        --已经预移动
        if self.confirmTile ~= nil then
            self:sendToBattle({bcmd = "moveto", hero_id = self.current_hero.hero_id, x = self.confirmTile.x, y = self.confirmTile.y, noti = "noti_move_end"})
            self:onEnterNoneState()
        else
            --切换显示这个敌人的状态
            --切换空状态
            --self:onEnterNoneState();
        end
    end
end

--判断点击的地板
function BattleScene:onHeroControlTileClick(msg)
    --移动

    if not self:canRunningCmd() then
        return
    end

    self.ready_attack_enemy = nil
    self.confirmTile = nil

    if self.current_hero:isMoveAble() and self.current_hero:checkInMoveArea(msg.tile) then
        --elseif self.current_hero:isAttackAble() then
        self:switchFSMToState("hero_confirm_control", msg)
    else
        self:onEnterNoneState(msg)
    end

    --self:onClickMoveConfirmCheck( msg );
end

--进入控制角色后的点击状态
function BattleScene:onHeroControlHeroClick(msg)
    --点了自己
    if self.current_hero == msg.hero then
        --点了敌人
        --如果点了自己就走回去
        local tile = self.tileManager:getTile(self.current_hero.x, self.current_hero.y)
        self.current_hero.view:preMoveToTile(tile, nil)
        --返回空状态
        self:onEnterNoneState(msg)
    elseif self.current_hero.isEnemy ~= msg.hero.isEnemy then
        --点了友方
        --运行指令过程中， 不允许操作
        if not self:canRunningCmd() then
            return
        end
        
        --可以移动， 并且， 这货可以打
        if self.current_hero:isMoveAble() and self.current_hero:isEnemyAttackableWithoutRange(msg.hero) then
            local path = self.current_hero:findAttackTilePath(msg.hero:getMyTile())

            if path == nil then --这个人打不到
                self:onEnterNoneState(msg)
            else
                self.confirmTile = nil
                self:switchFSMToState("hero_confirm_control", msg)
            end
        elseif self.current_hero:isAttackAble() then --我还可以攻击
            if self.current_hero:isEnemyAttackable(msg.hero) then
                self:sendToBattle({bcmd = "attack", hero_id = self.current_hero.hero_id, tgt_id = msg.hero.hero_id})
                self:onEnterNoneState(msg)
            else
                self:onEnterNoneState(msg)
            end
        else
            self:onEnterNoneState(msg)
        end
    else
        self:onEnterHeroControlState(msg)
    end
end
function BattleScene:onNewHeroAnim(onend,heros)
    EventDispatcher.instance():dispatchEvent("LockUIMsg", "onNewHeroAnim") --锁定UI 操作

    local allys = {}

    for k,v in pairs(heros) do
        if not v.isEnemy or self.tuto_stage == 3 or self.tuto_stage == 4 then--第三关教程
            table.insert(allys , v)
        end
    end
    if #allys == 0 then

        coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(0.5) then return end
            onend()
            EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onNewHeroAnim") --解锁UI 操作
        end, true, false), self.transform)
        
    else
        
        for k,hero in pairs(allys) do
            
            hero.view:doSpineAnim("run", true)
            if hero.isEnemy == self.ImP1 then
                hero.view.gameObject.transform.position = Vector3(hero.view.gameObject.transform.position.x + 10, hero.view.gameObject.transform.position.y, hero.view.gameObject.transform.position.z)
                --hero.view:SyncHPPos()
                --hero.view.gameObject:SetActive(false)
                hero.view.runPsGo:SetActive(true)
                --EventDispatcher.instance():dispatchEvent("LockUIMsg", "onNewHeroAnimRun") --解锁UI 操作
                hero.view.gameObject.transform:DOMove(Vector3(hero.view.gameObject.transform.position.x - 10, hero.view.gameObject.transform.position.y, 0), 5):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(
                    handler(hero.view, hero.view.SyncHPPos)
                ):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            --EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onNewHeroAnimRun") --解锁UI 操作
                            hero.view:BackToIdle()
                            hero.view.runPsGo:SetActive(false)
                        end, true, false)
                    )
                )
            else
                hero.view.gameObject.transform.position = Vector3(hero.view.gameObject.transform.position.x - 5, hero.view.gameObject.transform.position.y, hero.view.gameObject.transform.position.z)
                hero.view.runPsGo:SetActive(true)
                --EventDispatcher.instance():dispatchEvent("LockUIMsg", "onNewHeroAnimRun") --解锁UI 操作
                hero.view.gameObject.transform:DOMove(Vector3(hero.view.gameObject.transform.position.x + 5, hero.view.gameObject.transform.position.y, 0), 5):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(
                    handler(hero.view, hero.view.SyncHPPos)
                ):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            --EventDispatcher.instance():dispatchEvent("LockUIMsg", "onNewHeroAnimRun") --解锁UI 操作
                            hero.view.runPsGo:SetActive(false)
                            hero.view:BackToIdle()
                        end, true, false)
                    )
                )
            end

        end
        coroutine.start(
            AsyncUI.action(function()
                -- body
                if not AsyncUI.wait(2) then return end
                onend()
                EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onNewHeroAnim") --解锁UI 操作

                
            end, true, false), self.transform
        )

        
        



    end
    --[[coroutine.start(
        function()
            -- body
            
        end, self.transform
    )]]
end



function BattleScene:onMovingHurt(actions,onend)
    EventDispatcher.instance():dispatchEvent("LockUIMsg", "onMovingHurt") --锁定UI 操作
    coroutine.start(
            AsyncUI.action(function()
                -- body
                for k,action in pairs(actions) do

                    local hero = action.hero
                    local tgt_pos = action.tgt_pos
                    
                    hero.view:tpToTarget(hero:getMyTile(), { x = tgt_pos.x , y = tgt_pos.y  } , true , nil , nil , 0.1 )
                    --{ hero = _hero, tgt_pos = end_pos , hurt_hero = _hurt_hero  }

                end
                if not AsyncUI.wait(0.1) then return end
                EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onMovingHurt") --锁定UI 操作

                onend()
    end, true, false))

end


function BattleScene:playDeadSkillAnim(cfg, onhurt, onend)
    local dhero = cfg.dhero
    if false and ( dhero.sid == 30015 or dhero.sid == 30012 ) then
        local targets = dhero:getA8Enemys()
        --没有目标需要置为null，不然会有bug
        if #targets == 0 then
            targets = nil
        end
        dhero.view:playAttackAnim(targets, onhurt, AsyncUI.action(function()
            onend();

            dhero.view:doOnDead()
        end, true, false))
    else
        EventDispatcher.instance():dispatchEvent("LockUIMsg", "playDeadSkillAnim") --锁定UI 操作
        coroutine.start(
            AsyncUI.action(function()
                -- body
                if not AsyncUI.wait(0.01) then return end

                --playBoomEffect
                --local tv = self.tileManager:getTile(dhero.x, dhero.y)
                --tv.view:playBoomEffect()

                
                newEffect("buff", "default_boom",
                    AsyncUI.action(function(effectRoot)
                        if effectRoot then
                            local _go = effectRoot;

                            _go.transform:SetParent(dhero.view.gameObject.transform)
                            _go.transform.position = dhero.view.gameObject.transform.position --:SetParent(self.transform)
                            _go.transform.localScale = Vector3(0.82,0.82,0.82)
                            _go.transform.localPosition = Vector3(0,0,0)
                            
                            --_go:SetActive(false)
                            --warning_go = _go
                            coroutine.start(
                            AsyncUI.action(function()
                                if not AsyncUI.wait(1) then return end
                                destroy(_go)
                            end, true, false), self.transform
                            )

                        else
                            
                        end
                end, true, false))
                SeManager.Instance:PlaySe("201154")


                onhurt()

                if not AsyncUI.wait(0.01) then return end

                onend()
                
                dhero.view:doOnDead()

                EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "playDeadSkillAnim") --解锁UI 操作
            end, true, false), self.transform
        )
    end
end

--进入预移动触发器
function BattleScene:OnEnterPreMoveTrigger(msg)
    self:ShowOperateCancel(true)

    if msg.tile ~= nil then
        --显示路径
        local path = self.current_hero:findTargetTilePath(msg.tile)
        if path ~= nil then
            --预移动，显示路径
            --把自己加进去
            table.insert(path, 1, {x = self.current_hero.x, y = self.current_hero.y})
            self.pathLineView:ShowPathLine(path)
            self.current_hero.view:preMoveToTile(msg.tile, nil)

            self.ready_attack_enemy = nil
            self.confirmTile = msg.tile
        end
    end

    if msg.hero ~= nil then
        --显示路径
        local path = self.current_hero:findAttackTilePath(msg.hero:getMyTile(), self.tileManager:getTile(self.current_hero.view.now_x, self.current_hero.view.now_y), nil, -100)
        if path ~= nil then
            if #path > 1 then
                --预移动，显示路径
                local movetgt = path[#path - 1]
                table.remove(path, #path)
                --把自己加进去
                table.insert(path, 1, {x = self.current_hero.x, y = self.current_hero.y})
                self.pathLineView:ShowPathLine(path)
                self.current_hero.view:preMoveToTile(movetgt, nil)
                self.confirmTile = movetgt
            else
                self.pathLineView:RecyclePathLine()
                self.confirmTile = nil
            end
            self.ready_attack_enemy = msg.hero
        end
    end
end

function BattleScene:OnLeavePreMoveTrigger( )
    self:ShowOperateCancel(false)
end

function BattleScene:SelectHeroHead(u)
    -- body
    if u:isMe() then
        self.LBigHead:ResetHead(u)
        self.LBigHead:InScreen(true)
        local index = math.random(1, 4)

        LuaResManager:PlayVoice(u.sid.."_click"..index);
        self.damageWindow:SetActive(false)
    else
        --self.WinBar:SetActive(false)
        self.RBigHead:ResetHead(u)
        self.RBigHead:InScreen(true)
        self:setWinBar(false)
    end
end

function BattleScene:setNoneState()
    self.LBigHead:InScreen(false)
    self.RBigHead:InScreen(false)

    self.damageWindow:SetActive(true)
    --self.WinBar:SetActive(true)
    if not self.isPVP then
        self:setWinBar(true)
    end

    self.tileManager:hideAll()
    self.edgeBorderView:ResetVertices()
    self.pathLineView:RecyclePathLine()
    self.dragGirl:EndDrag()
    self.tileSelectGo:SetActive(false)
    self.tileTerrian:HideTile()
    self:restoreAttackedAimUnits()

    -- self:pushAllSkill()

    self.ready_attack_enemy = nil
    self.confirmTile = nil
end
function BattleScene:onEnterNoneState(msg)
    -- body
    --self.control_state = "none";
    self:switchFSMToState("none")
    self:restoreAimUnits()
    self:restoreAttackedAimUnits()
    self:setNoneState()
end

function BattleScene:checkSkillEnable(msg)
    if msg.card:isEnable() then
        self:onEnterSkillControl(msg)
    else
        self:onEnterNoneState(msg)
    end
end

function BattleScene:UpdateDragLine()
    local pos = self.UICam:ScreenToWorldPoint(self.dragPos)
    pos = Vector3(pos.x, pos.y, pos.z)
    self.DragLineManager.StaticUpdateDrag(pos)
end

--技能控制显示方法，方便教程调用
function BattleScene:playSkillControl(msg)
    local mo_tile = self.tileManager:getMouseOverTile()

    --判断当前是否是技能控制状态中
    if self.isSkillAreoShow then
        --避免一帧多次绘制
        if mo_tile == self.lastSkillMouseOverTile then
            return
        end
        -- print('mo tile is changed');
        if not msg.card:isRockerSkill() then
            if mo_tile == nil then
                return
            else
                if not msg.card:isTargetInChooseList(mo_tile.x, mo_tile.y) then
                    return
                end
            end
        end
    end
    -- if mo_tile ~= nil then
    --     print("Mouse hang coordinate:" .. mo_tile.x .. "_".. mo_tile.y);
    -- else
    --     print("Mouse hang no tile")
    -- end


    self.current_skillcard = msg.card

    local curElement = nil
    local onlyEnemy = false
    if string.find(msg.card.cfg.tag, "Dmg") ~= nil then
        curElement = msg.card:getSkillElement()
        onlyEnemy = true
    end

    self:normalAllSkill()
    self.current_skillcard.view:selectState()

    self.isSkillAreoShow = true
    if mo_tile ~= nil then
        self.lastSkillMouseOverTile = mo_tile
    end

    -- print("draw skill control ")
    self.tileManager:hideAll()
    self.edgeBorderView:ResetVertices()

    local tiles_map = msg.card:getDisplayTiles()

    --[[
        blue: 技能选择范围 
        lightblue: 技能选择方向，不选择的方向是浅蓝色，不渲染边线 
        deepblue: 不带边框得非选中的目标
        deepbluedge: 带边框得非选中目标（独立格子）
        red:攻击目标 
        yellow: 可作用范围
    ]]
    --优先级顺序： lightblue < blue < deepbluedge < attack <= yellow
    if tiles_map.deep_blue ~= nil then
        local deep_blues = tiles_map.deep_blue
        self.tileManager:deepBlueTiles(deep_blues)
    end

    if tiles_map.light_blue ~= nil then
        local light_blues = tiles_map.light_blue
        self.tileManager:lightBlueTiles(light_blues)
    -- self.edgeBorderView:MarkEdgeBorderWithTiles(light_blues,1,TileColor.SkillRng)
    end

    if tiles_map.blue ~= nil then
        local blues = tiles_map.blue
        self.tileManager:blueTiles(blues)
        self.edgeBorderView:MarkEdgeBorderWithTiles(blues, 1, TileColor.SkillCanSelect)
    end

    if tiles_map.deepbluedge ~= nil then
        local deepbluedge = tiles_map.deepbluedge
        self.tileManager:deepBlueTiles(deepbluedge)
        self.edgeBorderView:MarkEdgeBorderWithTiles(deepbluedge, 2, TileColor.SkillCanWork3)
    end

    if tiles_map.yellow ~= nil and #tiles_map.yellow > 0 then
        local yellows = tiles_map.yellow
        self.tileManager:yellowTiles(yellows)
        self.edgeBorderView:MarkEdgeBorderWithTiles(yellows, 3, TileColor.SkillCanWork2)
        self:bigAimUnits(yellows, onlyEnemy,curElement)
        self.skillWorkAero = yellows
    end

    if tiles_map.red ~= nil and #tiles_map.red > 0 then
        local reds = tiles_map.red

        self.tileManager:darkYellowTiles(reds)
        self.edgeBorderView:MarkEdgeBorderWithTiles(reds, 3, TileColor.SkillCanWork)
        self:bigAimUnits(reds, onlyEnemy,curElement)
        self.skillWorkAero = reds
    end

    self.edgeBorderView:SyncAllBorder()

    --[[local tiles = msg.card:getEffectTiles();
	for k,tile in pairs(tiles) do
		tile.view:blueMe(); light_blue
	end
	]]
end

function BattleScene:bigAimUnits(aimTiles, onlyEnemy, element)
    -- if type(aimTiles) == "table" then
    local index = nil
    local curAims = {}
    --恢复当前放大的恢复
    self:restoreAimUnits()
    for i, v in ipairs(aimTiles) do
        if v:getCurrent() ~= nil then
            local bhLogic = v:getCurrent()
            if bhLogic:isDead() or bhLogic.isBlock > 0 then
            else
                if not onlyEnemy or bhLogic.isEnemy ~= self.flag then
                    local bhv = bhLogic.view
                    table.insert(curAims, bhv)
                    if element ~= nil then
                        bhv:CheckCanAttacked(true, element)
                    end
                    bhv:Big(true)
                end
            end
        end
    end
    
    self.aimUnits = curAims
    -- end
end

function BattleScene:restoreAimUnits()
    local bhv = nil
    for i = #self.aimUnits, 1, -1 do
        bhv = self.aimUnits[i]
        bhv:CheckCanAttacked(false)
        bhv:Big(false)
        -- table.remove(self.aimUnits)
    end
end

function BattleScene:SetAttackedAimUnits(aimTiles, attackHero)
    -- if type(aimTiles) == "table" then
    local bhv = nil
    local index = nil
    local curAims = {}
    --恢复当前放大的恢复
    self:restoreAttackedAimUnits()
    for i, v in ipairs(aimTiles) do
        if v:getCurrent() ~= nil then
            bhv = v:getCurrent().view
            table.insert(curAims, bhv)

            bhv:CheckCanAttacked(true, attackHero:getEle())
        end
    end
    
    self.aimAttackedUnits = curAims
    -- end
end

function BattleScene:restoreAttackedAimUnits()
    if self.aimAttackedUnits~= nil then
        local bhv = nil
        for i = #self.aimAttackedUnits, 1, -1 do
            bhv = self.aimAttackedUnits[i]
            bhv:CheckCanAttacked(false)
            -- table.remove(self.aimUnits)
        end
    end
end

function BattleScene:onEnterSkillControl(msg)
    --self.control_state = "skill_control";
    --if msg.card equals to current skillcard ,don't switch FSM
    if self.current_skillcard ~= msg.card then
        self:switchFSMToState("skill_control",msg)
    end
    self:playSkillControl(msg)
end

function BattleScene:onTutorialCardDrag(msg)
    self:playSkillControl(msg)
end

function BattleScene:onSkillClickAg(msg)
    -- body
    if self.current_skillcard == msg.card then
        self:onEnterNoneState()
    else
        self:checkSkillEnable(msg)
    end
end

function BattleScene:onEnterSkillControlState(msg)

    self:sendPvpMsg({
        cmd = "OnEnemyCardClick",
        cardid = msg.card.no
    });
    self:ShowOperateCancel(true)
end

function BattleScene:sendPvpMsg(msg)
    if self.isPVP then
        local toId = self.battleLogic.p2
        if self.flag then
            toId = self.battleLogic.p1
        end
        msg.noinc = 1
        WebSocket.Instance():SendMsg({
            cmd = "sendtouid",
            id = toId,
            data = msg
        })

    end
end


function BattleScene:onLeaveSkillControl(msg)
    -- body
    self:sendPvpMsg({
        cmd = "OnEnemyLeaveSkillControl"
    });
    self:normalAllSkill()
    self:restoreAimUnits()
    self.tileManager:hideAll()
    self.edgeBorderView:ResetVertices()
    table.Clear(self.skillWorkAero)
    self.lastSkillMouseOverTile = nil
    self.isSkillAreoShow = false
    if self.current_skillcard ~= nil then
        self.current_skillcard:clear()
        self.current_skillcard:resetCache()
    end
    self:ShowOperateCancel(false)
    self.current_skillcard = nil
end

function BattleScene:normalAllSkill()
    -- body
    for k, skillview in pairs(self.skills_list) do
        skillview:normalState()
    end
end

--进入检查技能目标状态
function BattleScene:onEnterSkillTargetCheck(msg)
    local isEnable = self.current_skillcard:isReleaseTargetEnable(msg.hero.x, msg.hero.y)

    if isEnable then
        self:sendToBattle({bcmd = "release_skill", x = msg.hero.x, y = msg.hero.y, sk_no = self.current_skillcard.no})

        
        self:onEnterNoneState()
    else
        self:onEnterNoneState()
    end
end

function BattleScene:onEnterSkillFingerDownCheck(msg)
    local isEnable = self.current_skillcard:isReleaseTargetEnable(msg.hero.x, msg.hero.y)

    if isEnable then

        local tile = msg.hero:getMyTile()
        local aimTiles = {tile}
        self:bigAimUnits(aimTiles)
        self:SelectHeroHead(msg.hero)
    end
end

function BattleScene:onEnterSkillTileCheck(tile)

    

    local isReleaseAbleWithXY = self.current_skillcard:isReleaseTargetEnable(tile.x, tile.y)
    if isReleaseAbleWithXY then
        local releaseTile = self.current_skillcard:getLastCanReleaseTile()
        self:sendToBattle({bcmd = "release_skill", x = tile.x, y = tile.y, sk_no = self.current_skillcard.no})
        self:onEnterNoneState()
    else
            
        local isEnable = self.current_skillcard:isTileIn(self.skillWorkAero, tile.x, tile.y)

        if isEnable then
            local releaseTile = self.current_skillcard:getLastCanReleaseTile()
            self:sendToBattle({bcmd = "release_skill", x = releaseTile.x, y = releaseTile.y, sk_no = self.current_skillcard.no})
            self:onEnterNoneState()
        else
            self:onEnterNoneState()
        end
    end
end

function BattleScene:onTutorialSkipClick()
    --roundend self:sendNewRound()
    if self.tuto_stage == 1 then
        if self.battleLogic.round == 1 then
            --self:simpleFSM({cmd = "tutorial_waiting_end"})
            self:sendNewRound()
            TutoBox:CloseAllTuto()
            self:switchFSMToState("tutorial_waiting")
        elseif self.battleLogic.round == 3 then
            local heros = self.battleLogic.heros
            --heros
            for k, hero in pairs(heros) do
                if hero.isEnemy then
                    return
                end
            end
            self:sendNewRound()
            TutoBox:CloseAllTuto()
            self:switchFSMToState("tutorial_waiting")
        end
    elseif self.tuto_stage == 2 then
        if self.battleLogic.round == 1 then
            self:sendNewRound()
            TutoBox:CloseAllTuto()
            self:switchFSMToState("tutorial_waiting")
        end
    end
end
--
function BattleScene:onTutirialCardDragEnd(msg)
    --self:onEnterSkillDragEnd(msg)

    local card = msg.card

    local mo_tile = self.tileManager:getMouseOverTile(card)

    -- 拖到地板上才释放技能
    if mo_tile ~= nil then
        if card.cfg.is_scene == 1 then --场景技能
            self:sendToBattle({bcmd = "release_skill", x = 0, y = 0, sk_no = self.current_skillcard.no}) --释放技能
            self:restoreAimUnits();
        else
            local moseover_tile = self.tileManager:getMouseOverTile(card) --释放技能
            if moseover_tile ~= nil then
                local isEnable = self.current_skillcard:isReleaseTargetEnable(moseover_tile.x, moseover_tile.y)

                if isEnable then
                    if self.tuto_stage == 1 then
                        if moseover_tile.x ~= 8 or moseover_tile.y ~= 2 then
                            self:showHeroControlUI({hero = self.battleLogic:getHeroWithId(1)})
                            self:restoreAimUnits();
                            return
                        else

                            self:sendToBattle(
                                {
                                    bcmd = "release_skill",
                                    x = moseover_tile.x,
                                    y = moseover_tile.y,
                                    sk_no = self.current_skillcard.no,
                                    noti = "on_tuto_sanshejianend"
                                }
                            )

                            self:setNoneState()
                            TutoBox:CloseAllTuto()
                            self:switchFSMToState("tutorial_waiting")
                            self:restoreAimUnits();
                            return
                        end
                    --elseif self.tuto_stage == 2 then
                    elseif self.tuto_stage == 3 then

                        if moseover_tile.y == 2 and (moseover_tile.x == 5 or moseover_tile.x == 6 or moseover_tile.x == 7 or moseover_tile.x == 8 or moseover_tile.x == 4) then
                            if self.current_skillcard.cfg.id == 20082 then
                                if self.istuto20082 ~= nil then
                                    return
                                end
                                self.istuto20082 = true
                            end

                            if self.current_skillcard.cfg.id == 20083 then
                                if self.istuto20083 ~= nil then
                                    return
                                end
                                self.istuto20083 = true
                            end

                            local _msg = {
                                bcmd = "release_skill",
                                x = moseover_tile.x,
                                y = moseover_tile.y,
                                sk_no = self.current_skillcard.no,
                                noti = "on_tuto_guantongjianend"
                            }

                            if self.current_skillcard.cfg.id == 20083 then
                                _msg.noti = "on_tuto_biaojisheji_end"
                            end
                            --[[if self.current_skillcard.cfg.id == 20096 then
                                _msg.noti = "on_tuto_jytj_end"
                            end]]
                            self:sendToBattle(_msg)
                            self:switchFSMToState("tutorial_waiting")
                            self:setNoneState()
                            TutoBox:CloseAllTuto()
                            self:restoreAimUnits();
                            return
                        else
                            self:showHeroControlUI({hero = self.battleLogic:getHeroWithId(1)})
                            self:restoreAimUnits();
                            return
                        end

                        --[[if moseover_tile.x ~= 6 or moseover_tile.y ~= 2 then
                            
                        else
                            
                        end]]
                    end
                else
                    self:showHeroControlUI({hero = self.battleLogic:getHeroWithId(1)})
                    self:restoreAimUnits();
                end
            else
                self:showHeroControlUI({hero = self.battleLogic:getHeroWithId(1)})
                self:restoreAimUnits();
            end
        end
    end

    self:switchFSMToState("tutorial")
end

--进入技能拖拽结束状态
function BattleScene:onEnterSkillDragEnd(msg)
    --body
    -- print("onEnterSkillDragEnd");

    local card = msg.card
    local releaseTile = card:getLastCanReleaseTile()

    local mo_tile = self.tileManager:getMouseOverTile(card)

    -- 拖到地板上才释放技能
    if mo_tile ~= nil then
        if card.cfg.is_scene == 1 then --场景技能
            self:sendToBattle({bcmd = "release_skill", x = 0, y = 0, sk_no = self.current_skillcard.no}) --释放技能
            --self.skillDragFlag = false
        else
            --非场景技能
            if not card:isReleaseTargetEnable(mo_tile.x, mo_tile.y) and card:isTargetInChooseList(mo_tile.x, mo_tile.y) then
                self:onSkillReleaseFaild({skillcard = card, info = GetUITransTex(10536)})
            elseif releaseTile ~= nil then
                --self.skillDragFlag = false
                self:sendToBattle(
                    {
                        bcmd = "release_skill",
                        x = releaseTile.x,
                        y = releaseTile.y,
                        sk_no = self.current_skillcard.no
                    }
                )
            end
        end
    else
        --self.skillDragFlag = true
    end
    
    self:onEnterNoneState()
end

--进入检查角色拖拽状态
function BattleScene:onEnterHeroDragStartCheck(msg)
    local hero = msg.hero
    --不是己方或者不是己方回合
    if hero.isEnemy ~= self.flag or hero.isEnemy ~= self.battleLogic.flag then
        return
    end

    if hero:isMoveAble() or hero:isAttackAble() then
        self:onEnterDragStart(msg)
    else
    end
end

--进入拖拽开始状态
function BattleScene:onEnterDragStart(msg)
    --self.control_state = "hero_drag_start";
    self:switchFSMToState("hero_drag_start")
    self:ShowOperateCancel(true)

    local hero = msg.hero
    self.dragingHero = hero

    self:SelectHeroHead(hero)
    if hero:isMoveAble() then
        --显示攻击移动范围
        self:showBattleHeroMovingTiles(hero)
        --显示移动包边
        self.edgeBorderView:MarkPingARng(true)

        --所有可以拖拽的格子
        local drag_tiles = hero:getAttackableTiles()
        self.dragingHeroTiles = drag_tiles
    else
        --显示攻击移动范围
        self:showBattleHeroAttackTiles(msg.hero)

        --所有可以拖拽的格子
        local _tiles = hero:getAttackRangeTiles()
        self.dragingHeroTiles = {moveables = {}, attack_tiles = _tiles}
    end
end
function BattleScene:isXYInList(list, x, y)
    for k, v in pairs(list) do
        if v.x == x and v.y == y then
            return true
        end
    end
    return false
end
--进入角色拖拽中状态
function BattleScene:onEnterHeroDraging(msg)
    if self.dragingHero:isMoveAble() or self.dragingHero:isAttackAble() then
        local pos = self.UICam:ScreenToWorldPoint(self.dragPos)
        pos = Vector3(pos.x, pos.y, 0) - Vector3(0, 1, 0)
        self.dragGirl:Drag(pos)
        self.dragGirl:MakeDrag(self.girlDir)
    end
    --同样的格子直接跳过
    if self.mouseDragHeroOverTile == msg.tile then
        do
            return
        end
    end

    local onDragCancel = AsyncUI.action(function()
        -- body
        self.pathLineView:RecyclePathLine()
        self.dragGirl:EndDrag()
        self.ready_attack_enemy = nil
        self.ready_moveto = nil
        self.drag_pre_tile = nil
        self.drag_pre_list = nil
    end, true, false)
    --没有拖拽到地板上
    if msg.tile == nil then
        onDragCancel()
        return
    end

    self.mouseDragHeroOverTile = msg.tile
    local moseover_tile = self.mouseDragHeroOverTile

    local aimTile = nil
    --拖到自己身上
    if moseover_tile == self.dragingHero:getMyTile() then
        onDragCancel()
    else
        --空地板上
        if moseover_tile.current == nil then
            --可以移动
            self.drag_pre_tile = moseover_tile
            if self.drag_pre_list == nil then
                self.drag_pre_list = {}
            end
            if not self:isXYInList(self.drag_pre_list, moseover_tile.x, moseover_tile.y) then
                table.insert(self.drag_pre_list, moseover_tile)
            end

            --
            if self.dragingHero:isMoveAble() and moseover_tile:isStayAble() then
                --local in_area = self.dragingHero:checkInMoveArea(moseover_tile)

                local path = self.dragingHero:findTargetTilePath(moseover_tile)
                --可以移动的区域
                if path ~= nil then
                    --table.insert( list, [pos,] value )
                    table.insert(path, 1, {x = self.dragingHero.x, y = self.dragingHero.y})
                    self.pathLineView:ShowPathLine(path)
                    self.ready_moveto = moseover_tile
                    self.ready_attack_enemy = nil
                else
                    --不能移动的区域
                    --self.pathLineView:RecyclePathLine()
                end
            else
                --self.pathLineView:RecyclePathLine()
            end
        else --上面有人
            local tgt = moseover_tile.current
            --自己人
            if tgt.isEnemy == self.dragingHero.isEnemy then
                --self.pathLineView:RecyclePathLine()
            else
                --可以打他 移动过去后可以打
                if self.dragingHero:isEnemyAttackableWithoutRange(tgt) then
                    local path = self.dragingHero:findAttackTilePath(moseover_tile, self.drag_pre_tile, self.drag_pre_list)

                    if path == nil then --打不了
                        --self.pathLineView:RecyclePathLine()
                    else --能打,且可移动，显示路径
                        if self.dragingHero:isMoveAble() then
                            table.remove(path, #path)
                            table.insert(path, 1, {x = self.dragingHero.x, y = self.dragingHero.y})
                            self.pathLineView:ShowPathLine(path)
                            local last_node = path[#path]

                            self.ready_moveto = self.tileManager:getTile(last_node.x, last_node.y)
                        end
                        self.ready_attack_enemy = tgt

                        if not self.isTuto then
                            self:SelectHeroHead(tgt)
                        end

                        aimTile = {moseover_tile}
                    end
                else
                    --移动过后也不能打
                    --self.pathLineView:RecyclePathLine()
                end
            end
        end
    end

    if aimTile then
        self:bigAimUnits(aimTile)
    else
        self:restoreAimUnits()
    end
end

--进入角色拖拽结束状态
function BattleScene:onEnterHeroDragEnd(msg)
    if self.ready_moveto ~= nil then
        local _msg = {bcmd = "moveto", hero_id = self.dragingHero.hero_id, x = self.ready_moveto.x, y = self.ready_moveto.y}
        if self.ready_attack_enemy == nil then
            _msg.noti = "noti_move_end"
        end
        self:sendToBattle(_msg)
    end
    if self.ready_attack_enemy ~= nil then
        self:sendToBattle({bcmd = "attack", hero_id = self.dragingHero.hero_id, tgt_id = self.ready_attack_enemy.hero_id})
    end
    self:restoreAimUnits()
    self.RBigHead:InScreen(false)
    --进入空状态
    self:onEnterNoneState(msg)
end

function BattleScene:onHeroClick(msg)
    -- self:SelectHeroHead(msg.hero)
    local tile = msg.hero:getMyTile()
    self:focusOnTile(tile)
    tile = nil
end

function BattleScene:DelWeather()
    if self.weatherGo~= nil then
        destroy(self.weatherGo)
    end
end

--进入角色控制状态
function BattleScene:onEnterHeroControlState(msg)
    self.hero_control_state_msg = msg
    self:onHeroClick(msg)

    if msg.hero.isEnemy ~= self.flag or msg.hero.isEnemy ~= self.battleLogic.flag or (not msg.hero:isControlAble()) then
        return
    end
    --print("kkkkkkkkkkkkkkkkkkkkkkkkk")
    self:switchFSMToState("hero_control",msg)

    self:showHeroControlUI(msg)
end

function BattleScene:showHeroControlUI(msg)
    local hero = msg.hero
    if hero.isEnemy ~= self.battleLogic.flag or hero.isEnemy ~= self.flag then
        return
    end

    self.tileManager:hideAll()
    self.edgeBorderView:ResetVertices()
    self.pathLineView:RecyclePathLine()
    self.current_hero = hero

    if hero:isMoveAble() then
        --print("ppppppppppppppppppppppppp")
        --显示移动和攻击范围
        self:showBattleHeroMovingTiles(msg.hero)
        self.edgeBorderView:MarkPingARng(true)
    elseif hero:isAttackAble() then
        --显示原地攻击范围
        self.current_hero = msg.hero
        self:showBattleHeroAttackTiles(msg.hero)
    end
end

function BattleScene:popSkillCards(bh)
    self:pushAllSkill()
    --玩家回合才会弹起
    if self.flag == self.battleLogic.flag then
        for k, v in pairs(self.skills_list) do
            local skillcard = v.skill_card
            if skillcard then
                if skillcard:isEnable() and skillcard:canReleaseNow() then
                    v:popState()
                end
            end
        end
    end
end

function BattleScene:pushAllSkill()
    for k, v in pairs(self.skills_list) do
        v:pushState()
    end
end

function BattleScene:resetSkillsCache()
    for k, v in pairs(self.skills_list) do
        v.skill_card:resetCache()
    end
end

--状态机结束

function BattleScene:onLockMsg(from)
    -- body
    self.lockui = self.lockui + 1

    if from ~= nil then
        if self.lock_ui_from[from] == nil then
            self.lock_ui_from[from] = 0
        end
        self.lock_ui_from[from] = self.lock_ui_from[from] + 1
    end
end

function BattleScene:onUnLockMsg(from)
    -- body
    self.lockui = self.lockui - 1
    if self.lock_ui_from[from] ~= nil then
        self.lock_ui_from[from] = self.lock_ui_from[from] - 1
    end
end

function BattleScene:onLoginSuccess()
    -- body
    --[[WebSocket.Instance():send({cmd = "JoinRoom", room_id = BattleData.roomid})
    WebSocket.Instance():send({cmd = "refreshpkg", pkg = self.pkg}) --刷新包
    WebSocket.Instance():send({cmd = "refresh_lefttime" }) --刷新包
    ]]
end

function BattleScene:onMissCfg(msg)
    PopTalkBox:ShowContentTex(
        "错误",
        "技能没有配置:" .. msg.id,
        AsyncUI.action(function()
        end, true, false)
    )
end

--pvp 胜利
function BattleScene:onPVPWinMsg(data)
    self.ResultPvp:Show(true, false, data)
end

--pvp 失败
function BattleScene:onPVPLoseMsg(data)
    self.ResultPvp:Show(false, false, data)
end

--pvp 平局
function BattleScene:onPVPDrawMsg(data)
    self.ResultPvp:Show(false, true, data)
end

function BattleScene:onVerFaild()
    PopTalkBox:ShowContentNoCancelTex(
        "错误",
        "版本号不一致",
        AsyncUI.action(function()
            -- LG.GB.Instance:ReloadMain();/
            SwitchToScene("MainScene")
        end, true, false)
    )
end

function BattleScene:onGetBattleMsg(msg)
    -- body
    self.sending_msg_count = self.sending_msg_count - 1
    if msg.pkg ~= nil then --服务器包
        if msg.pkg ~= self.pkg then
            WebSocket.Instance():send({cmd = "refreshpkg", pkg = self.pkg}) --刷新包
            return
        end
        self.pkg = self.pkg + 1
    end

    if msg.bcmd == "surrender" then
        local srd = msg.p
        self.battleLogic.surrender = srd
        --[[if self.onSurrenderDelegate ~= nil then
            self.onSurrenderDelegate()
        end]]
        return
    end

    table.insert(self.battleMsgs, msg)
end

function BattleScene:sendToBattle(msg)
    -- body
    --self:onGetBattleMsg(msg);
    --print("msg:"..json.encode(msg))

    --pvp 不允许随便发消息
    if (self.isPVP and self.real_pvp_record == nil ) and self.flag ~= self.battleLogic.flag and self.battleLogic.state == "playstate" and msg.bcmd ~= "BattleRs" and msg.bcmd ~= "surrender" then
        return
    end
    self.sending_msg_count = self.sending_msg_count + 1
    msg.cmd = "battleMsg"
    if not self.isRecord then
        msg.team = self.flag --阵容
    end

    
    self.last_sendmsg = msg;
    self.last_sendmsg.current_round = self.battleLogic.round;

    if self.isPVP == false or self.isRecord then --本地战斗
        --print("msg aaaaaa" )
        EventDispatcher.instance():dispatchEvent(msg.cmd, msg)
    else --发送给服务器
        --把msg 发送给服务器
        --WebSocket.Instance():send(msg)
        if self.real_pvp_record then
            EventDispatcher.instance():dispatchEvent(msg.cmd, msg)
        else
            msg.noinc = 1
            WebSocket.Instance():SendMsg(msg,true)
        end
    end

    
end

function BattleScene:updateAIGuild()
    if self.isPVP then
        return
    end
    if self.ai_wait == nil then
        self.ai_wait = 0;
        --[[
        if self.isTuto then
            self.ai_wait = 10;
        end]]
    end

    if self.lockui > 0 then
        self.ai_wait = 0;
    else
        self.ai_wait = self.ai_wait + UnityEngine.Time.deltaTime;    
    end
    
    if self.ai_wait > 5 then
        self.ai_wait = 0;
        self:simpleFSM({cmd = "AIGuild"})
    end
    

end

function BattleScene:updateFocus()
    --self.focus_target
    if self.camera_state == "FocusHero" then
        if not self.focus_target:isDead() then

            local _go = self.focus_target.view.gameObject

            local topos = _go.transform.position
            topos = self:getCameraToPos(topos)
            topos.z = self.UICam.gameObject.transform.position.z

            local dis_pos = topos - self.UICam.gameObject.transform.position;

            topos = self.UICam.gameObject.transform.position +  dis_pos/5;
            
            self:resetUICameraPosition(topos);
        end

        --self:getCameraToPos(topos)
    end
    
end

function BattleScene:onUpdate(_go)
    -- body
    --UnityEngine.Debug.Log("Num:"..LG.GB.LockUINum);
    --print("state:"..self.control_state);

    --[[for k,hero in pairs(self.battleLogic.heros) do
        local bf = hero:getBuffWithID(8341)
        if bf ~= nil then
            print("bfcount:"..bf.count);
        end
    end]]

    self:updateFocus()
    self:updateAIGuild()

    if self.isPVP and self.real_pvp_record == nil and not self.room_ready and self.swiching == nil then
        if self.room_ready_waiting == nil then
            --self.room_ready_waiting
            self.room_ready_waiting = tonumber( os.time() );
        end


        if tonumber( os.time() ) - self.room_ready_waiting >= 60 then --连接超时
            self.swiching = true
            PopBox:ShowPopID(30011) --网络连接错误
            SwitchToScene("MainScene",1)
        end
    end

    WebSocket.Instance():onUpdate()
    --print("self.battleLogic.state:"..self.battleLogic.state);
    self.frames = self.frames + 1

    if self.isPVP and not self.isRecord then
        -- if true then

        if self.pvpLeftTime > 0 then
            self.go_pvpTime:SetActive(true)
            local intPvpLeft = math.floor(self.pvpLeftTime)
            if self.oldPvpLeft ~= intPvpLeft then
                self.oldPvpLeft = intPvpLeft
                self.txt_pvpTime.text = GetUITransTex(10512) .. intPvpLeft
            end
            -- self.sdPvpTime.value = self.pvpLeftTime / self.pvpLeftMax 
        else
            self.go_pvpTime:SetActive(false)
        end
        
    end

    if self.oldLockUI ~= self.lockui then
        self.oldLockUI = self.lockui
        print("lock ui count :" .. self.lockui)
    end

    if self.lockui > 0 then
        return
    end
    if self.lockui_anim_card > 0 then --锁定抽卡动画， 防止并发
        return
    end

    if self:onGameEnd() then
        -- self.terrainInfoBox:onCloseClick()
        -- self.HInfo:OnCloseClick()
        -- self.SkillInfo:forceHide()
        -- self.setting:Show(false)
        return
    end

    if #self.battleMsgs > 0 then
        --只有这两个状态才能接受信息
        if self.battleLogic.state == "reformation" or self.battleLogic.state == "playstate" then
            local btMsg = table.remove(self.battleMsgs, 1)
            self:simpleFSM({cmd = "OnBattleMsgExec"})
            self.battleLogic:executeMsg(btMsg)
        end

        return
    elseif self.playing_recording then
        if self.battleLogic.state == "playstate" then
            self:playPVPNextCmd();
        end
    end
end

function BattleScene:canRunningCmd()
    return self.lockui <= 0 and self.battleLogic.state == "playstate"
end

function BattleScene:onGameEnd()
    if self.tuto_state ~= nil then
        return false
    end
    if self:checkWinState() then --检测是否胜利
        if self.isPostResult == false then
            self.isPostResult = true

            if self.battleLogic:isWin() then
                self:onWin()
                return true
            end
            if self.battleLogic:isLose() then
                self:onLose()
                return true
            end

            if self.battleLogic:isDrawGame() then --平局
                self:onDrawGame()
                return true
            end
        end

        return true
    end

    return false
end

function BattleScene:playRealPvpRecordResult()

    local data = BattleData.recorddata
    --胜利
    if data.winner == GBIns.id then
        self:onPVPWinMsg({newRank = { stage = 3  }})
        return
    end
    --失败
    if data.loser == GBIns.id then
        self:onPVPLoseMsg({newRank = { stage = 3  }})
        return
    end

    self:onPVPDrawMsg({newRank = { stage = 3  }})

    --平局
    --{"cmd":"onPVPLose","data":{"stage":1,"pvp":{"id":700125,"rank":4,"rstar":0,"rwin":0,"rlose":0,"heros":"[]","bscore":1400,"bcount":1,"teamidx":0,"rank_rew":"[]","update_time":0,"bef_bscore":1400}},"inc_id":9}

    return
end

function BattleScene:onWin(skipTuto)
    -- body

    if self.isTuto == true and self.tuto_stage == 1 and not skipTuto then
        self.ts:FinishStep()
        EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11081))
    end

    --[[
    if self.isTuto and self.tuto_stage == 3 and self.wait_stage3win == true then
        --self.isPostResult = false
        self.wait_stage3win = nil
        self.ts:FinishStep()
        EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11082))
        EventDispatcher.instance():dispatchEvent("ontutostage3step1end")--任务1完成
        return
    end
    ]]
    --[[
    if self.isTuto and self.tuto_stage == 4 and self.wait_stage4win == true then
        --self.isPostResult = false
        self.wait_stage4win = nil

        self.ts:FinishStep()
        EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11084))
        --EventDispatcher.instance():dispatchEvent("ontutostage3step1end")--任务1完成
        self:onTutoStage4Step1End()
        return
    end]]

    --wait_stage4win
    --录像win
    --
    if self.real_pvp_record then
        --self:onPVPWinMsg()
        --local data = BattleData.recorddata
        self:playRealPvpRecordResult()
        return
    end

    if self.asyn_pvp_record then
        local data=BattleData.recorddata;
        data.asyn_data={};
        if isCnChannel() then
            if data.winner == GBIns.id then
                self.ResultPuppet:Show(true, false, nil)
            else
                self.ResultPuppet:Show(false, false, nil)
            end
        else
            if data.winner==GBIns.id then
                data.items={};
                data.asyn_data.score=data.win_after;
                data.asyn_data.org_score=data.win_before;
                data.items["211"]=data.brand;
                self.ResultAsnyPvp:Show(true,false,data);
            else
                data.asyn_data.score=data.lose_after;
                data.asyn_data.org_score=data.lose_before;
                self.ResultAsnyPvp:Show(false,false,data);
            end
        end
        return
    end

    if self.endless_trials_record then
        self.ResultAsnyPvp:Show(true, false, nil);
        return
    end

    if self.isRecord then
        UnityEngine.Debug.Log(self.debug_msgs)
        local rs = self.battleLogic:getBattleResult();
        local jsData = json.encode(rs)

        UnityEngine.Debug.Log(jsData)

        Util.CreateOrOPenFileStr("G:/UnityProjects/KSv1.0.0/","DebugSceneScene.txt", json.encode(self.debugvarify_msgs) )
        
        SwitchToScene("PVPTestScene")
        return
    end

    if self.testMode ~= 0 then
        SwitchToScene("MainScene", 1)
        return
    end

    if BattleSceneFrom == "PUPPETTEST" then
        SwitchToScene("PVPTestScene")
        return
    end

    print("onWin")
    self:onBattleResult()
end

function BattleScene:onDrawGame()

    if self.real_pvp_record then
        --self:onPVPWinMsg()
        --local data = BattleData.recorddata
        self:playRealPvpRecordResult()
        return
    end


    --录像draw
    if self.asyn_pvp_record  then
        if isCnChannel() then
            self.ResultPuppet:Show(false, true, nil)
        else
            self.ResultAsnyPvp:Show(false,true,nil);
        end
        return
    end

    if self.testMode ~= 0 then
        SwitchToScene("MainScene", 1)
        return
    end
    
    print("平局")
    self:onBattleResult()
end

function BattleScene:onLose()
    -- body

    --录像lose

    
    if self.real_pvp_record then
        --self:onPVPWinMsg()
        self:playRealPvpRecordResult()
        --平局
        return
    end


    if self.asyn_pvp_record then
        local data=BattleData.recorddata;
        data.asyn_data={};
        if isCnChannel() then
            if data.winner == GBIns.id then
                self.ResultPuppet:Show(true, false, nil)
            else
                self.ResultPuppet:Show(false, false, nil)
            end
        else
            if data.winner==GBIns.id then
                data.items={};
                data.asyn_data.score=data.win_after;
                data.asyn_data.org_score=data.win_before;
                data.items["211"]=data.brand;
                self.ResultAsnyPvp:Show(true,false,data);
            else
                data.asyn_data.score=data.lose_after;
                data.asyn_data.org_score=data.lose_before;
                self.ResultAsnyPvp:Show(false,false,data);
            end
        end
        return
    end
    
    if self.endless_trials_record then
        self.ResultAsnyPvp:Show(true,false)
        return
    end

    print("onLose")
    if self.isRecord then
        SwitchToScene("PVPTestScene")
        return
    end

    if BattleSceneFrom == "PUPPETTEST" then
        SwitchToScene("PVPTestScene")
        
        return
    end

    if self.testMode ~= 0 then
        SwitchToScene("MainScene", 1)
        return
    end

    self:onBattleResult()
    --[[print(" 失败 ， 上传结果， 播放失败结算画面")
    --self.ResultPve:Show(false);
    
    local rs = self.battleLogic:getBattleResult();
    local jsData = json.encode(rs)
    
    LG.GB.PullBattleResultLuaReq(jsData,function()
        --print(" aaaa")
        print("上传成功");
        self.ResultPve:Show(false);
    end,function()
        print("上传失败");
    end)]]
end

function BattleScene:onPveEnd()
    -- body
    

    self.HeroAtlas = nil
    self.SkillAtlas = nil
    
    --LG.GB.Instance:ReloadMain();
    self.bg_root.gameObject:SetActive(false)
    self.hero_root.gameObject:SetActive(false)
    self.FxRoot.gameObject:SetActive(false)
    self.cvsGO:SetActive(false)
    self.hpRoot.gameObject:SetActive(false)

    
    local onLvupAnimEnd = AsyncUI.action(function()
        self.cvsGO:SetActive(false)
        SwitchToScene("MainScene")
    end, true, false)
    -- if self.battleLogic.from_forcetuto then
        -- if self.isTuto and self.tuto_stage == 1 then
        --     --[[
        --     GBLua.Instance():saveTuto(27,function()
                
        --     end)]]
        --     self:afterSaveStage1()
        -- elseif self.isTuto and self.tuto_stage == 2 then
            
        --     GBLua.Instance():saveTuto(
        --         "stage",
        --         function()
        --             -- LG.GB.Instance:ReloadMain();
        --             -- destroy(self.uipanel)
        --             --SwitchToScene("MainScene")
        --             onLvupAnimEnd()
        --         end
        --     )
        -- end
    -- else


        --[[
        if self.team_lvupdata ~= nil and self.team_lvupdata.lv > self.team_lvupdata.oldlv then --升级啦
            self.cvsGO:SetActive(true)
            TeamLvupAnimLayer:New(self.cvs_transform,self.team_lvupdata,onLvupAnimEnd);

        else
            onLvupAnimEnd()
        end
        ]]

        onLvupAnimEnd();
        -- LG.GB.Instance:ReloadMain();
        --SwitchToScene("MainScene")
    -- end
end

function BattleScene:afterSaveStage1()
    --local cfg = TutoConfig.instance():getCfgWithId(2)
    GBLua.Instance():startBattle(
        1,
        11,
        AsyncUI.action(function(data)
            -- body
            BattleData.pms = data
            BattleData.pms.isTuto = true --教程关卡
            BattleData.pms.tuto_stage = 2 --移动教学
            SwitchToScene("BattleScene")
        end, true, false),
        AsyncUI.action(function(msg)
            -- if msg ~= nil then
            --     PopBox:ShowPopTex(msg)
            -- end
            self:afterSaveStage1()
        end, true, false)
    )

end

function BattleScene:postPuppetResult()
    local rs = self.battleLogic:getBattleResult()
    rs.state = "win"
    rs.Winner = self.battleLogic.p1
    rs.Loser = self.battleLogic.p2
    rs.ver = Ver.version()
    rs.tuto = self.isTuto
    GBIns:postPVEResult(json.encode(rs), AsyncUI.action(function(data)
        self.puppetResult = data

        if inWhiteList() then
            self:onSurrender()
        end
    end, true, false), NOP, 1)
end

function BattleScene:onBattleResult()
    self.terrainInfoBox:onCloseClick()
    self.HInfo:OnCloseClick()
    self.SkillInfo:forceHide()
    self.setting:Show(false)
    EasyTouch.SetEnabled(false)
    self.easyTouchGo:SetActive(false)
    UnityEngine.Time.timeScale = 1
    if self.isAsynPVP and self.puppetResult ~= nil then
        self.ResultPuppet:Show(self.puppetResult.isWinner, false, self.puppetResult)
        return
    end


    if self.battleLogic:isWin() then
        --所有角色播放胜利动画
        self:PlayWinAnim();
    end

    --pve 才需要上传分数
    if not self.isPVP then
        
        local rs = self.battleLogic:getBattleResult()
        rs.ver = Ver.version();
        if self.isTuto then
            rs.tuto = true
        end

        GBLua.Instance():postPVEResult(
            json.encode(rs),
            AsyncUI.action(function(data)
                if not self.isPVP then

                    if  self.isAsynPVP then
                        -- if isCnChannel() then
                        self.ResultPuppet:Show(data.isWinner, false, data)
                        -- else
                        --     self.ResultAsnyPvp:Show(self.battleLogic:isWin(),false,data)
                        -- end 
                    else

                        if self.isTuto then
                            self.ResultPve:Show(data, true, rs.dps)
                        else
                            if data.lvupinfo ~= nil then
                                self.team_lvupdata = {
                                    lv = data.lv , 
                                    exp = data.exp , 
                                    oldlv = data.lvupinfo.data.orginfo.oldlv, 
                                    oldexp = data.lvupinfo.data.orginfo.oldexp,
                                    physic_old = data.org_physic,
                                    physic = data.new_physic
                                }
                                --onlvupdelegate

                                if self.team_lvupdata ~= nil and self.team_lvupdata.lv > self.team_lvupdata.oldlv then --升级啦
                                    
                                    self.ResultPve.onlvupdelegate = AsyncUI.action(function ( onestorystartfunc )
                                        
                                        self.teamLvupLayer = AsyncUI.new(TeamLvupAnimLayer, self.cvs_transform, self.team_lvupdata, AsyncUI.action(function()
                                            onestorystartfunc()
                                            self.teamLvupLayer = nil
                                        end, true, false))
                                    end, true, false)
                                else

                                end
                            end




                            --延迟两秒
                            self.transform:DOScaleZ(1, 0):SetDelay(1):OnComplete(
                                funcToTweenAction(
                                    AsyncUI.action(function()
                                        self.ResultPve:Show(data, self.battleLogic:isWin(), rs.dps)
                                    end, true, false)
                                )
                            )
                        end
                    end
                    
                end
            end, true, false),
            AsyncUI.action(function(code)

                if code ~= nil then
                    SwitchToScene("MainScene",1)
                else
                    if self.faild_retry_time >= 3 then
                        if GBIns then
                            GBIns:offline()
                        end
                        SwitchToScene("LoginScene",1)
                        return
                    end

                    local onYesClick = AsyncUI.action(function()
                        self.faild_retry_time = self.faild_retry_time + 1
                        self:onBattleResult();
                    end, true, false)

                    PopTalkBox:ShowContentWc(10043,onYesClick,
                        AsyncUI.action(function()
                            if GBIns then
                                GBIns:offline()
                            end
                            SwitchToScene("LoginScene",1)
                        end, true, false),
                        AsyncUI.action(function()
                        end, true, false)
                    )
                end

            end, true, false)
        )
    else
        --[[
        if self.battleLogic:isWin() and self.ImP1 then
            self:sendToBattle({bcmd = "BattleRs" , winner = self.battleLogic.p1 , loser = self.battleLogic.p2})
        else
            self:sendToBattle({bcmd = "BattleRs" , winner = self.battleLogic.p2, loser = self.battleLogic.p1})
        end
        ]]
        local rs = self.battleLogic:getBattleResult()
        if rs.state == "draw" then
            self:sendToBattle({bcmd = "BattleRs", winner = self.battleLogic.p1, loser = self.battleLogic.p2 , why = "draw" })--  -1表示平局
        else
            self:sendToBattle({bcmd = "BattleRs", winner = rs.Winner, loser = rs.Loser})

            --[[if self.battleLogic:isWin() and self.ImP1 then
                self:sendToBattle({bcmd = "BattleRs" , winner = self.battleLogic.p1 , loser = self.battleLogic.p2})
            else
                self:sendToBattle({bcmd = "BattleRs" , winner = self.battleLogic.p2, loser = self.battleLogic.p1})
            end]]
        end

    end

    --[[local rs = self.battleLogic:getBattleResult();
    rs.running_msgs = json.encode(rs.running_msgs);
    rs.heros_info = json.encode(rs.heros_info);
    rs.dead_heros = json.encode(rs.dead_heros);
    --print("rs.running_msgs:"..rs.running_msgs)
    local jsData = json.encode(rs)
    --print("jsData:"..jsData)

    LG.GB.PullBattleResultLuaReq(jsData,function(show)
        print("上传成功");
        
        if not self.isPVP then
            
            if self.isTuto then
                self.ResultPve:Show(show,true,rs.dps);
            else
                self.ResultPve:Show(show,self.battleLogic:isWin(),rs.dps);
            end
            
        else
            self.ResultPvp:Show(self.battleLogic:isWin());
        end

    end,function()
        print("上传失败");
    end)
    ]]
end


function BattleScene:PlayWinAnim()

    for k,v in pairs(self.battleLogic.heros) do

        if (not v.isEnemy) and (not v:isDead()) then
            v.view:doSpineAnim("victory",true);
        end
    end
end


function BattleScene:checkWinState()
    -- body

    if self.battleLogic:isWin() then
        return true
    end
    if self.battleLogic:isLose() then
        return true
    end

    if self.battleLogic:isDrawGame() then
        return true
    end
    return false
end

function BattleScene:onEnterPlayState()
    -- body
end

function BattleScene:onClearSkillCards()
    -- body
    print("清理旧卡消息")
    -- if true then
    -- if self.isEditor then
    if false then
        -- 清除新卡缓存
        self.tempNewSkillCard = {}
        self.skillPool:RecycleAll()
        self.skills_list = {}
        self.skillNoList = {}
    elseif self.battleLogic.flag == self.flag or self.isPVP then
        
        local tempList = {}
        self.skillNoList = {}
        self.tempNewSkillCard = {}
        for i, v in ipairs(self.skills_list) do
            if not v.skill_card.isUT or table.indexOf(self.battleLogic.skill_cards, v.skill_card) == nil then
                self.skillPool:Put(v)
            else
                table.insert(tempList, v)
                table.insert(self.skillNoList, v.skill_card.no)
            end
        end

        self.skills_list = tempList

        self:resortSkillCards()
        self:checkSkillCards()
    end
end

function BattleScene:onNewCards(cards)
    -- body
    print("获取新卡消息")
    if self.isPVP or (#cards > 0 and self.battleLogic.flag == self.flag) then
        EventDispatcher.instance():dispatchEvent("LockUIMsg", "onNewCards") --锁定UI 操作
        local tempList = {}
        for k, _card in pairs(cards) do
            local index = table.indexOf(self.skillNoList, _card.no)
            if index == nil then
                table.insert(self.tempNewSkillCard, _card)
                table.insert(self.skillNoList, _card.no)
            end
        end
        
        --避免同一帧收到多条新卡片消息
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.step(1) then return end
                if #self.tempNewSkillCard == 0 then
                    EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onNewCards") --锁定UI 操作
                    return
                end
                
                print("创建新卡")
                local tempList = {}
                
                for k, _card in pairs(self.tempNewSkillCard) do
                    local skv = self.skillPool:Get()
                    skv.transform.gameObject:SetActive(false)
                    skv.onclickdelegate = handler(self, self.onCardClick)
                    skv.ondragstartdelegate = handler(self, self.onCardDragStart)
                    skv.ontouchdowndelegate = handler(self,self.onCardTouchDown)--点击放下 SetOnTouchDownActionLuaCallback
                    skv.ontouchupdelegate = handler(self,self.onCardTouchUp)--点击放下 SeOnTouchUpActionLuaCallback
                    skv.ondragingdelegate = handler(self, self.onCardDraging)
                    skv.ondragenddelegate = handler(self, self.onCardDragend)
                    skv.longPressDownDelegate = handler(self, self.onSkillLongPressDown)
                    skv.longPressUpDelegate = handler(self, self.onSkillLongPressUp)
                    table.insert(self.skills_list, skv)
                    table.insert(tempList, skv)
                end

                self:resortSkillCards()

                local delay = 0.3
                SeManager.Instance:PlaySe("battle_gacha1");
                for i, v in ipairs(tempList) do
                    v:reset(
                        self.tempNewSkillCard[i],
                        delay,
                        false,
                        AsyncUI.action(function()
                            SeManager.Instance:PlaySe("battle_gacha2");
                            v:setEnable()
                            --新卡进入完毕
                            if i == #tempList then
                                self:popSkillCards()
                            end
                        end, true, false)
                    )
                    if self.isPVP and self.battleLogic.flag ~= self.flag then
                        v:setPvpDisable()
                    else
                        v:setPvpEnable()
                    end

                    if self.isRecord then
                        v:setPvpEnable()
                    end
                    

                    delay = delay + 0.067
                end

                self:checkSkillCards()

                self.tempNewSkillCard = {}

                self.uipanel.transform:DOScaleZ(1, 0):SetDelay(delay + 0.866):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onNewCards") --锁定UI 操作
                        end, true, false)
                    )
                )

                self:checkGuantongjianTuto()
            end, true, false), self.transform
        )
    end
end

function BattleScene:OnEnemyLeaveSkillControl()
    self:normalAllSkill();
end

function BattleScene:onCardTouchDown(skillCardView)
    --UnityEngine.Debug.Log("onCardTouchDown");
    local skillCard = skillCardView.skill_card
    self:simpleFSM({cmd = "OnCardTouchDown"})
    -- if not skill_card.isCom then
    --     local hero = skillCard:getOrgReleaseTarget()
    --     if hero and not hero:isDead() then
    --         self:OnFocusHero({target = hero})
    --     end
    -- end
end

function BattleScene:onCardTouchUp()
    --UnityEngine.Debug.Log("onCardTouchUp");
    self:simpleFSM({cmd = "OnCardTouchUp"})
end

function BattleScene:OnEnemyCardClick(data)
    
    self:normalAllSkill();
    
    local skill_card = self.battleLogic:getSkillCardWithNo(data.cardid)
    

    if skill_card ~= nil and skill_card.view ~= nil then
        skill_card.view:selectState();
    end

    
end


function BattleScene:OnEnemyHeroClick(msg)
    local hero_id = msg.hero_id;

    local hero = self.battleLogic:getHeroWithId(hero_id)
    if hero ~= nil then
        
        local tile = hero:getMyTile()
        local aimTiles = {tile}
        self:bigAimUnits(aimTiles) 
    end
    
end

function BattleScene:OnEnemyHeroClickLeave()
    self:restoreAimUnits()
end


function BattleScene:resortSkillCards()
    local _go = nil
    for i, skv in ipairs(self.skills_list) do
        skv:KillAllTweens()
        _go = skv.go
        _go.transform:SetSiblingIndex(i - 1)
        _go.transform.localPosition = self:getSKVPosByIndex(i)
    end
end

function BattleScene:checkSkillCards()
    for i, skv in ipairs(self.skills_list) do
        skv:setEnable()
    end
end

function BattleScene:getSKVPosByIndex(i)
    local dis = 135
    local count = #self.skills_list

    if count > 11 then
        dis = 49
    elseif count > 10 then
        dis = 54
    elseif count > 9 then
        dis = 60
    elseif count > 8 then
        dis = 66
    elseif count > 7 then
        dis = 76
    elseif count > 6 then
        dis = 90
    elseif count > 5 then
        dis = 108
    end

    return Vector3(-135 + (i - 1) * dis, -280, i * -1)
end

function BattleScene:onSkillCardReleased(pms)
    -- body
    print("移除技能")
    local no = pms.no
    for k, skv in pairs(self.skills_list) do
        if skv.skill_card.no == no then
            skv.onclickdelegate = nil
            skv.ondragstartdelegate = nil
            skv.ondragingdelegate = nil
            skv.ondragenddelegate = nil
            skv.skill_card.view = nil
            skv.longPressDownDelegate = nil
            skv.longPressUpDelegate = nil
            skv.skill_card.view = nil
            skv.skill_card = nil
            self.skillPool:Put(skv)

            table.remove(self.skills_list, k)
        end
    end

    if #self.tempNewSkillCard > 0 then
        for k, v in pairs(self.tempNewSkillCard) do
            if v.no == no then
                table.remove(self.tempNewSkillCard, k)
            end
        end
    end

    self:resortSkillCards()
end

function BattleScene:onSkillAnimEnd(pms)
    --self.skillDragFlag = true
    self:checkSkillCards()
    self:popSkillCards()
    self:resetSkillsCache()
end

function BattleScene:onBuffRemove(pms)
    -- body
    -- print("当buff 移除表现")
    --[[
    local buff = pms.buff;
    if buff and buff.cfg.is_show == 1 and buff.cfg.buff_show_type == "round" then
        local breakpoint = nil
        print("remove buff name:" .. buff.cfg.name)
        print("remove buff layer: " .. buff.overlay)
        if buff.target ~= nil then
            local heroJo = UnitConfig.instance():getCfgWithId(buff.target.id)
            if heroJo then
                print("remove buff target: " .. heroJo.name)
            end
        end
        if buff.skill_card ~= nil then
            print("remove buff skill_card: " .. buff.skill_card.name)
        end
    end
    ]]
end

function BattleScene:onHeroCrit(pms)
    -- body
    -- print("当角色打出暴击伤害的时候")
    -- pms.hero.view:KillHp()

    local prefab = pms.prefab;

    
    if prefab == "20032" then

        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.2) then return end
                self.damageView:Show(pms.hero.view, "Crit", pms.hp)
            end, true, false), self.transform
        )
        
    else
        
        self.damageView:Show(pms.hero.view, "Crit", pms.hp)
    end
    
end




function BattleScene:onHeroMiss(pms)
    -- body
    -- print("当角色打出Miss的时候")
    -- pms.hero.view:KillHp()
    self.damageView:Show(pms.hero.view, "Miss")
end

function BattleScene:onHeroHpReduce(pms)
    -- body

    print("扣血动画表现")

    local prefab = pms.prefab;

    
    if prefab == "20032" then

        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.2) then return end
                self.damageView:Show(pms.hero.view, "Hit", pms.hp, pms.attr == 1)
            end, true, false), self.transform
        )
        
    else
        
        self.damageView:Show(pms.hero.view, "Hit", pms.hp, pms.attr == 1, pms.rest_type)
    end

    -- pms.hero.view.txt_hp.text = pms.hero.hp .. ""
    -- pms.hero.view:KillHp()
    --self.txt_hp
end

function BattleScene:onHeroHpAdd(pms)
    -- body

    print("加血动画表现")

    -- pms.hero.view.txt_hp.text = pms.hero.hp .. ""
    -- pms.hero.view:KillHp()
    self.damageView:Show(pms.hero.view, "Heal", pms.hp)
end

function BattleScene:onJufengMiss(pms)
    local jufeng = pms.jf

    destroy(jufeng.view)
end

function BattleScene:onNewJufeng(pms)
    -- body
    local jufeng = pms.jf
    local releaser = pms.releaser

    local prefabId="10005/20041";
    if releaser ~= nil and releaser.skinid==1011 then
        prefabId="10005/20041_1011";
    end
    
    newEffect("skill", prefabId, AsyncUI.action(function(root)
        local tile = self.tileManager:getTile(jufeng.x, jufeng.y)
        root.transform:SetParent(self.FxRoot)
        root.transform.localScale = Vector3.one
        root.transform.position = tile:getUnitPos()
        jufeng.view = root
        table.insert(self.jufeng_list, jufeng)
    end, true, false), AsyncUI.action(function(root, effectObject)
        local node = effectObject.transform:Find("buff_jufeng")
        if node then
            keepEffectChild(root, node.gameObject)
            node.gameObject:SetActive(true)
        end
    end, true, false))
end
--飓风移动
function BattleScene:onJufengMove(onmoveend)
    local tiles = self.tileManager.tiles

    for k, tile in pairs(tiles) do
        local jufeng_list = tile.jufeng_list

        for jfk, jfv in pairs(jufeng_list) do
            --[[
            jfv.view.transform:SetParent(tile.view.gameObject.transform) --修改层级

            jfv.view.transform:DOMove(Vector3(0, 0, 0), 0.1)]]
            --jfv.view.transform:SetParent(self.FxRoot)
            --_go.transform.localScale = Vector3(1, 1, 1)
            jfv.view.transform:DOMove(tile:getUnitPos(), 0.1)
            --_go.transform.position = tile:getUnitPos()
            --_go:SetActive(true)
        end
    end

    --携程
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.2) then return end
            onmoveend()
        end, true, false), self.transform
    )
end

function BattleScene:onNewBuffAdd(pms)
    -- body
    -- print("新的buff 增加动画")
    --[[
    local buff = pms.buff
    if buff.target ~= nil and buff.target.view ~= nil then --目标不为空
        
        

        LuaResManager:loadRes(
            "battle_test_skill",
            "TestSkillPrefab",
            function(_prefab)
                local _go = newObject(_prefab)

                _go.transform:SetParent(buff.target.view.gameObject.transform)
                _go.transform.localPosition = Vector3.zero
                _go.transform.localScale = Vector3.one

                local txt = _go:GetComponent("Text")

                txt.text = "获得buff " .. buff:getName() .. " 特效 "

                coroutine.start(
                    function()
                        -- body
                        coroutine.wait(1)
                        --LuaFramework.RuntimeScenes.Load(NEXT_SCENE);

                        destroy(_go)
                    end
                )
            end
        )
    end

]]
    if self.testMode > 0 then
        local buff = pms.buff
        self:disposeBuffMsg(buff)
    end
end

function BattleScene:onBuffOverLayAdd(pms)
    -- body
    if self.testMode > 0 then
        local buff = pms.buff
        self:disposeBuffMsg(buff)
    end
end

function BattleScene:disposeBuffMsg(buff)
    if self.testMode > 0 and buff then
        local str = ""
        local skillName = ""
        local targetName = ""
        local buffName = ""
        local buffOverlay = ''
        local buffCfg = buff.cfg;
        buffName = buff.cfg.name
        buffOverlay = tostring(buff.overlay)
        if buff.target ~= nil then
            local heroJo = UnitConfig.instance():getCfgWithId(buff.target.id)
            if heroJo then
                targetName = heroJo.name
            end
        end
        if buff.skill_card ~= nil then
            skillName = "【" .. buff.skill_card.name.."】"
        end
        -- if buff.cfg.is_show == 1 and buff.cfg.buff_show_type == "round" then
        if buffCfg.log_type == 1 then
            self:createNewRecord(skillName .. string.format(GetUITransTex(10754), buffName) .. " to " .. targetName)
        elseif buffCfg.log_type == 2 then
            local tileCfg = TileObjConfig.instance():getCfgWithId(buffCfg.val)
            if tileCfg then
                self:createNewRecord(skillName .. string.format(GetUITransTex(10755), tileCfg.name))
            end
        elseif buffCfg.log_type == 3 then
            local unitCfg = UnitConfig.instance():getCfgWithId(buffCfg.val)
            if unitCfg then
                self:createNewRecord(skillName .. string.format(GetUITransTex(10756), unitCfg.name))
            end
        end
    end
end

--显示角色移动和攻击范围
function BattleScene:showBattleHeroMovingTiles(bh)
    -- body

    local attack_tiles = bh:getAttackableTiles()

    local tiles = attack_tiles.attack_tiles
    self.tileManager:hideAll()
    self.edgeBorderView:ResetVertices()

    self.tileManager:whiteTiles(attack_tiles.moveables)
    self.tileManager:redTiles(attack_tiles.attack_tiles)

    self:SetAttackedAimUnits(attack_tiles.attack_tiles, bh)
end

--显示角色原地攻击范围
function BattleScene:showBattleHeroAttackTiles(bh)
    -- body
    self.tileManager:hideAll()
    self.edgeBorderView:ResetVertices()

    local _tiles = bh:getAttackRangeTiles()
    self.tileManager:redTiles(_tiles)

    self:SetAttackedAimUnits(_tiles, bh)
end

function BattleScene:checkRoundEndEnable()
    for k, v in pairs(self.battleMsgs) do
        if v.bcmd == "roundend" then
            return false
        end
    end
    if self.last_sendmsg ~= nil and self.last_sendmsg.bcmd == "roundend" and self.last_sendmsg.team == self.flag and self.last_sendmsg.current_round == self.battleLogic.round then
        return false
    end
    return true
end

--操作相关
function BattleScene:sendNewRound()
    -- body
    if self.sending_msg_count > 0 or not self:checkRoundEndEnable() then
        return
    end
    self:sendToBattle({bcmd = "roundend"})
    --self:sendToBattle({bcmd = "roundend"})
    -- snapshotLuaMemory()
end

--操作：点击回合结束
function BattleScene:OnClickSkip()
    self.SkillInfo.gameObject:SetActive(false)
    --self:sendToBattle( {bcmd = "roundend" } );
    self:pushAllSkill()
    if self.canControlEnemy or self.flag == self.battleLogic.flag then
        self:simpleFSM({cmd = "roundend"})
    end

end

--操作：点击技能
function BattleScene:onCardClick(skillcardview)
    if skillcardview.isEnemyCard then --pvp 敌人的卡

    else
        self:simpleFSM({cmd = "onCardClick", card = skillcardview.skill_card})
        if self.isBigMap then
            local skillCard = skillcardview.skill_card
            if not skillCard.isCom then
                local hero = skillCard:getOrgReleaseTarget()
                if hero and not hero:isDead() then
                    self:OnFocusHero({target = hero})
                end
            end
        end
    end
    
end

--操作：开始拖拽技能
function BattleScene:onCardDragStart(skillcardview)
    --[[if not self.skillDragFlag then
        return
    end]]
    if skillcardview.isEnemyCard then --pvp 敌人的卡

    else

        self.skill_drag_startpos = UnityEngine.Input.mousePosition

        local skillcard = skillcardview.skill_card
        self:simpleFSM({cmd = "onCardDragStart", card = skillcard})
    end

    --self:startSkillDrag(skillcard)
end

function BattleScene:startSkillDrag(skillcard)
    
    local skillcardview = skillcard.view

    local pos = self.cvsGO.transform:TransformPoint(skillcardview.transform.position)
    local colorType = 2
    local tag = tonumber(skillcard.cfg.w_target)
    if tag == 0 or tag == 2 or tag == 5 or tag == 8 or tag == 10 then
        colorType = 1
    elseif tag == 1 or tag == 3 or tag == 4 or tag == 6 or tag == 7 or tag == 11 or tag == 12 or tag == 13 or tag == 14 then
        colorType = 2
    end

    self.DragLineManager.StaticStartDrag(skillcardview.transform.position, colorType)
end

--操作：技能拖拽中
function BattleScene:onCardDraging(skillcardview)
    --[[if not self.skillDragFlag then
        return
    end]]
    if skillcardview.isEnemyCard then --pvp 敌人的卡

    else
        local skillcard = skillcardview.skill_card
        self:simpleFSM({cmd = "onCardDraging", card = skillcardview.skill_card})
    end

    --[[
    if self.dragPos ~= nil then
        if skillcard:isRockerSkill() then
            local rockerdir = self:computeVirtualRockerDir()
            if rockerdir ~= nil then
                -- print("rockerdir is " .. rockerdir)
                skillcard:setSkillAimByRocker(rockerdir)
            end
        end
        self:UpdateDragLine()
    end
    ]]
end

--操作：结束拖拽技能
function BattleScene:onCardDragend(skillcardview)
    --[[if not self.skillDragFlag then
        return
    end]]
    
    if skillcardview.isEnemyCard then --pvp 敌人的卡z

    else

        local skillcard = skillcardview.skill_card
        -- skillcard.rockerDir = nil

        local tmp = UnityEngine.Input.mousePosition - self.skill_drag_startpos

        --UnityEngine.Debug.Log("tmp:"..tmp.x.."    "..tmp.y )

        local w = UnityEngine.Screen.width;
        local h = UnityEngine.Screen.height;
        -- 100/500  h
        -- 80/500 w

        if self.isBigMap and (tmp.x*tmp.x + tmp.y*tmp.y) < (h*0.05)*(h*0.05) + (w*0.05)*(w*0.05) then
            self:simpleFSM({cmd = "onCardDragcancel" }) --取消
        else
            self:simpleFSM({cmd = "onCardDragend", card = skillcardview.skill_card})
        end

        
    end
    
    --[[self.dragPos = nil
    self.startDragPos = nil
    self.DragLineManager.StaticEndDrag()]]
end

--操作：点击地板
function BattleScene:onTileClick(t)
    self:simpleFSM({cmd = "tileclick", tile = t}) --发送给状态机处理
end

--操作：点击角色
function BattleScene:onBHClick(bh)
    self:simpleFSM({cmd = "heroclick", hero = bh}) --发送给状态机处理
end

--操作：开始拖拽角色
function BattleScene:onBhDrageStart(bh)
    -- body
    self:simpleFSM({cmd = "herodragstart", hero = bh})
end

--操作：地板开始拖拽
function BattleScene:onTileDrageStart(tile)
    -- body
    
    self:simpleFSM({cmd = "tiledragstart", tile = tile})
end


--操作：角色拖拽中
function BattleScene:onBhDraging(t)
    self:simpleFSM({cmd = "herodraging", tile = t})
end

--操作：拖拽角色结束
function BattleScene:onBhDragend()
    self:simpleFSM({cmd = "herodragend"})
end

--操作相关结束

--开始移动
function BattleScene:onStartMove(bh)
    self.tileManager:hideAll()
    self.edgeBorderView:ResetVertices()
    self.pathLineView:RecyclePathLine()

    self:simpleFSM({cmd = "move_start"})
end

--移动结束
function BattleScene:onMoveEnd(bh)
    print("onMoveEnd")

    -- if bh then
    --     local _,inBattleSkillCount = bh:getSkillInBattle()
    --     if inBattleSkillCount > 0 then

    --     end
    -- end
    --[[
    --移动完选中友方
    if self.changeAliyAfterMoveFMS ~= nil then
        self:onEnterHeroControlState(self.changeAliyAfterMoveFMS)
        self.changeAliyAfterMoveFMS = nil
    else
        coroutine.start(function()
            coroutine.step(1)
            self:onEnterHeroControlState({hero = self.current_hero})
        end)
    end]]

    --self:simpleFSM({cmd="hero_moveend",hero=bh})
end

function BattleScene:saveRecord()
    -- body
end

function BattleScene:onSaveOPClick()
    UnityEngine.Debug.Log("onSaveOPClick")
end

function BattleScene:onSaveRecordClick()
    local base_pms = json.decode(self.record_str)
    base_pms.seed = self.battleLogic.base_seed
    local battledata = {data = base_pms, cmds = self.battleLogic.running_msgs}
    local _jsData = json.encode(battledata)

    local _id = GBIns.id

    NetMgr:RequestAPI(
        "BattleRecording/saveRecording",
        {
            jsData = _jsData,
            uid = _id,
            ver = Ver.version()
        },
        AsyncUI.action(function(resp)
            --print("data_txt:"..resp.DataAsText);
            if UnityEngine.Application.isEditor and IS_EDITING == true then
                local data_txt = Util.Decompress(resp.Data)
                UnityEngine.Debug.Log("data_txt:" .. data_txt)
                --print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:OnGetRecord({rs = data.obj})
            end
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
    --[[
    NetMgr:CommonReqApi(GameConfig.API.saveRecordApi,
        {battledata= jsData},
        function(resp)
            local data = json.decode(resp.DataAsText)
            self:OnGetRecord({rs=data.data.inc_id})
        end, 
        function()
        end
    )]]

    -- WebSocket.Instance():send({cmd="SaveRecord" , battledata= { data = base_pms , cmds = self.battleLogic.running_msgs }    });
end

function BattleScene:playPVPNextCmd()
    if BattleData.asyn_cmds ~= nil then
        if #BattleData.asyn_cmds > 0 then
            
            local msg = BattleData.asyn_cmds[1]
            self:sendToBattle(msg)
            table.remove(BattleData.asyn_cmds, 1) 
        else
            if self.real_pvp_record then

            end
        end
    end
end
--[[
function BattleScene:playRealNextCmd()
    if BattleData.real_cmds ~= nil and #BattleData.real_cmds > 0 then
        local msg = BattleData.real_cmds[1]
        self:sendToBattle(msg)
        table.remove(BattleData.real_cmds, 1)
    end
end
]]

function BattleScene:onNextClick()
    --print("BattleScene:onNextClick()");

    if BattleData.cmds ~= nil and #BattleData.cmds > 0 then
        local msg = BattleData.cmds[1]

        self:sendToBattle(msg)

        table.remove(BattleData.cmds, 1)
    end
end

function BattleScene:onDebugNewskillclick()
    -- body
    -- print("onDebugNewskillclick" .. self.id_input.text)

    --self.battleLogic:debugNewcard(tonumber(self.id_input.text))
    self:sendToBattle({bcmd = "debug_newskill", id = tonumber(self.id_input.text)})
end

function BattleScene:onNoCritClick()
    self:sendToBattle({bcmd = "nocrit"})
end

function BattleScene:onDebugInfoClick()
    UnityEngine.Debug.Log("onDebugInfoClick")
    for k, v in pairs(self.lock_ui_from) do
        UnityEngine.Debug.Log("" .. k .. ":" .. v)
    end
    UnityEngine.Debug.Log("LogicState:" .. self.battleLogic.state)
    UnityEngine.Debug.Log("lockui:" .. self.lockui)
    UnityEngine.Debug.Log("control_state:" .. self.control_state)
    UnityEngine.Debug.Log("round:" .. self.battleLogic.round)

    UnityEngine.Debug.Log("Msgs:" .. json.encode(self.battleLogic.running_msgs))

    local aa = self.battleLogic:printState()
    UnityEngine.Debug.Log("aa:" .. aa)
end

function BattleScene:onSnapShotClick()
    snapshotLuaMemory()
end

function BattleScene:onDebugNumClick()
    --[[for k,dnum in pairs(BattleRand.debug_nums) do
        UnityEngine.Debug.Log("dnum:"..dnum);
    end]]
    local nums = self.battleLogic:printDebugNum()
    UnityEngine.Debug.Log(nums)
end

function BattleScene:onPrintTargetClick()
    self.battleLogic.print_targets = AsyncUI.action(function(str)
        UnityEngine.Debug.Log(str)
    end, true, false)
end

function BattleScene:onUnlimitMoveClick()
    self:sendToBattle({bcmd = "um_move"})
end

function BattleScene:onEndReformationClick()

    self:simpleFSM({cmd = "OnEndReformationClick"})

end

function BattleScene:doOnEndReformationClick()
    if inWhiteList() then
        UnityEngine.Time.timeScale = 80
    end
    
    self.PBattle:disbleBtnConfirm()
    local _info = self.battleLogic:getReformationInfo(self.flag)
    self:sendToBattle({bcmd = "reformation", info = _info, flag = self.flag})
    self:switchFSMToState("reformationWait")

    if self.PBattle.tw_time ~= nil then
        self.PBattle.tw_time:Kill()
        self.PBattle.tw_time = nil
    end
    -- self:onEnterNoneState()
end

function BattleScene:OnRoomReady()
    -- body

    self.room_ready = true --玩家准备好了
    self.tr_waitUI.gameObject:SetActive(false)
    if self.tw_time ~= nil then
        self.tw_time:Kill()
    end

    self.PBattle:disableSaveTeam()

    if self.waitpvp_delegate ~= nil then
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.1) then return end
                

                self.waitpvp_delegate() --开始游戏
            end, true, false), self.transform
        )
    end
end

function BattleScene:showReformationTiles()
    local tiles = self.tileManager:getReformationTilesWithFlag(self.flag)

    self.PBattle:Show(true)
    if self.battleLogic.lineUpAllow ~= 195 then
        self.PBattle:disableSaveTeam()
    end
    self.PBattle:SetFormation(tiles)
end

function BattleScene:onEnterReformation()
    --self.flag

    
    self:showReformationTiles()

    if BattleData.repeatCount > 0 or inWhiteList() then
        self.PBattle:ClickConfirm()
    end
    --self.tileManager:redTiles(tiles)

    --switchHeroTile

    if self.isNotFirstReformation == nil then--第一次执行
        self.isNotFirstReformation = true;
        if self.isPVP or self.isAsynPVP then

            self.PBattle.sd_time.gameObject:SetActive(true)
            self.PBattle.sd_time.value = 1
            if self.PBattle.tw_time ~= nil then
                self.PBattle.tw_time:Kill()
            end

            self.PBattle.tw_time = self.PBattle.sd_time:DOValue(0, 20 * self.TimeScale):OnComplete(
                funcToTweenAction(
                    --不需要客户端执行
                    --handler(self, self.ClickConfirm)

                    --callback()
                    handler(self, self.onEndReformationClick)
                    --self:onEndReformationClick()
                )
            )

        end
    end


end

function BattleScene:onLeaveReformation()
    self.tileManager:hideAll()
end

function BattleScene:playWinCond(onend)
    if self.isPVP or self.battleLogic.isBoss or self.isTuto then
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.01) then return end
                onend()
            end, true, false), self.transform
        )
        return
    end
    local cnd1 = StageCondConfig.instance():getCfgWithID(self.battleLogic.win_cond or 10001)
    local cnd2 = StageCondConfig.instance():getCfgWithID(self.battleLogic.cond or 10001)

    if cnd1 ~= nil and cnd2 ~= nil then
        self.WinBar:SetActive(true)

        local wct2 = self.WinBar.transform:Find("wct2").gameObject
        local wct1 = self.WinBar.transform:Find("wct1").gameObject
        wct1 = wct1:GetComponent("Text")
        wct2 = wct2:GetComponent("Text")
        self.wct1 = wct1;
        self.wct2 = wct2;

        self.loseTxt = self.WinBar.transform:Find("loseTxt"):GetComponent("Text")
        local animator = self.WinBar:GetComponent("Animator")
        animator:SetInteger("state", 1)
        Util.FixAnimationFrame(animator)
        local t1 = self.WinBar.transform:Find("t1").gameObject
        t1 = t1:GetComponent("Text")
        --StageCondConfig
        t1.text = cnd1.desc

        local t2 = self.WinBar.transform:Find("t2").gameObject
        t2 = t2:GetComponent("Text")
        t2.text = cnd2.desc
        
        self:refreshWinCond()

        LG.GB.LockUINum = LG.GB.LockUINum + 1
        --print("LG.GB.LockUINum:"..LG.GB.LockUINum)
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(2.6) then return end
                LG.GB.LockUINum = LG.GB.LockUINum - 1
                onend()
            end, true, false), self.transform
        ) --锁定UI1秒钟
    end


    local isshow=(self.battleLogic.cond~= nil);
    self.WinBar.transform:Find("b2").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("t2").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("l2").gameObject:SetActive(isshow);

    self.WinBar.transform:Find("c2_1").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("c2_2").gameObject:SetActive(isshow);

    self.WinBar.transform:Find("tt2").gameObject:SetActive(isshow);

    self.WinBar.transform:Find("wc2").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("wc2_2").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("wct2").gameObject:SetActive(isshow);

    self.WinBar.transform:Find("lien4").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("lien5").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("lien6").gameObject:SetActive(isshow);

    self.WinBar.transform:Find("s2").gameObject:SetActive(isshow);

    self.WinBar.transform:Find("a2").gameObject:SetActive(isshow);

    self.WinBar.transform:Find("point").gameObject:SetActive(isshow);
    self.WinBar.transform:Find("line").gameObject:SetActive(isshow);
end

function BattleScene:setCondText(tr, cnd)
    local desc = cnd.desc;
    if cnd.type == 1 or cnd.type == 30 then
        local cneed = cnd.cneed
        local arr = nil
        if cneed ~= nil then
            arr = string.split( cneed , '|' )
        end
        if arr ~= nil then
            local num = #self.battleLogic.dead_heros.t2
            if cnd.type == 30 then
                num = #self.battleLogic.dead_heros_all.t2
            end
            desc = desc .. " <color=#FF3939>"..num.."/"..arr[2].."</color>"
        end
    end

    tr.text = desc
end

function BattleScene:refreshWinCond( )
    self:setCondText(self.wct1, self.cnd1)
    self:setCondText(self.wct2, self.cnd2)
    self:setCondText(self.loseTxt, self.loseCond)
end

function BattleScene:onEnterReformationDelegate()
    --[[
    if self.isPVP then

    else
        
    end

    if not self.isTuto then
        
    else
        
    end
]]
    --异步pvp 录像
    if self.playing_recording then
        
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.05) then return end
                self:playPVPNextCmd();
                if self.real_pvp_record then
                    self:playPVPNextCmd();
                end
            end, true, false), self.transform
        )
    else

        self:switchFSMToState("reformation")
        local stageID = self.battleLogic.stageID
        if stageID ~= nil then
            local st = GBIns:getStageWithSId(tonumber(stageID))
            if st == nil or st.played == 0 then
                self:ShowNewTrrainInfo()
            end
        end   
        self:ShowSetting(true)
        self.SettingBtn.gameObject:SetActive(false)
        -- self.repeatBtn.gameObject:SetActive(false)

        self:checkAllStageTuto()

    end
end


function BattleScene:onRidiculeMoveDelegate(hero_a , hero_b , a2b , onend )
    --嘲讽移动代理


    local tile_a = hero_a:getMyTile();
    local tile_b = hero_b:getMyTile();
    if a2b then
        if not  hero_a:isDead() then
            hero_a.view:preMoveToTile(tile_b,AsyncUI.action(function ( )

            end, true, false))
        end

        if not  hero_b:isDead() then
            hero_b.view:preMoveToTile(tile_a,AsyncUI.action(function ( )

            end, true, false))
        end
    else
        if not  hero_b:isDead() then
            hero_b.view:preMoveToTile(tile_b,AsyncUI.action(function ( )

            end, true, false))
        end
        if not  hero_a:isDead() then
            hero_a.view:preMoveToTile(tile_a,AsyncUI.action(function ( )

            end, true, false))
        end
    end
    EventDispatcher.instance():dispatchEvent("LockUIMsg", "onRidiculeMoveDelegate") --锁定UI 操作
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.3) then return end
            onend();
            EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onRidiculeMoveDelegate") --解锁UI 操作
        end, true, false), self.transform
    )
end

function BattleScene:onNewTurnAICall() --当是自己回合的时候
    -- body
    if self.flag ~= self.battleLogic.flag then --不是自己
        return
    end

    if self.isAuto == false then --不自动
        return
    end

    self:trigeAI()
    --self.battleLogic:startAI( self.flag ,nil )
end

function BattleScene:onAIActionEnd(msg)
    --onAIActionEnd

    --print("onAIActionEnd");
    if self.flag ~= self.battleLogic.flag then --不是自己
        return
    end

    if self.isAuto == false then --不自动
        return
    end

    if msg.ai ~= nil then
        if self.ai_callback_cache["AIMSG" .. msg.ai] ~= nil then
            local func = self.ai_callback_cache["AIMSG" .. msg.ai]
            func()
            self.ai_callback_cache["AIMSG" .. msg.ai] = nil
        end
    end

    --[[
    ]]
end

function BattleScene:onGetAIMSG(msg, onend, flag)
    
    if self.flag == flag then
        --self.ai_msgid = self.ai_msgid + 1;
        if self.flag then
            self.ai_msgid = self.ai_msgid + 1 --避免客户端ai消息相同
        else
            self.ai_msgid = self.ai_msgid - 1
        end
        self.ai_callback_cache["AIMSG" .. self.ai_msgid] = onend
        msg.ai = self.ai_msgid
        self:sendToBattle(msg)
        --self.ai_callback_cache
        return true
    end

    return false
end

function BattleScene:isPlayingStage( _stage )
    return self.battleLogic.stageID == _stage
end

function BattleScene:doReformationEnd(onend)
    -- body

    --跳过回合
    self:ShowSkip(true)
    self:ShowSetting(true)
    self.SettingBtn.gameObject:SetActive(true)
    --跳过回合进场
    self.skip_anim:SetInteger("state", 3)
    self.skip_anim.enabled = false
    self.skip_anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.skip_anim.enabled = true
            end, true, false)
        )
    ):Play()
    --能量数量
    self:ShowEnergy(true)
    --设置相关按钮

    local heros = self.battleLogic.heros

    for k, hero in pairs(heros) do
        if hero.view.reform_org ~= nil then
            hero.view:moveToTile(hero.view.reform_org, hero:getMyTile())
        end
    end
    self:simpleFSM({cmd = "reformation_end"})
     --reformation_end
     if self.isAsynPVP and self.battleLogic.isMyTeamAI and not self.asyn_pvp_record and BattleSceneFrom ~= "PUPPETTEST" then
        self:postPuppetResult()
    end
    
    LG.GB.LockUINum = LG.GB.LockUINum + 1

    EventDispatcher.instance():dispatchEvent("LockUIMsg", "onReformationEnd") --锁定UI 操作
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.3) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            local onCoruEnd = AsyncUI.action(function()
                onend()
                EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "onReformationEnd") --解锁UI 操作
            end, true, false)

            if 
            
            (GBLua.Instance():isRunningBattleStage4Tuto() and self:isPlayingStage(201) )
            --or  
            --(GBLua.Instance():isRunningBattleStage3Tuto() and self:isPlayingStage(103) )

            then

                self:simpleFSM({cmd = "heroclick", hero = self.battleLogic:getHeroWithId(1)}) --发送给状态机处理
                
                EasyTouch.SetEnabled(false)
                LG.GB.LockUINum = LG.GB.LockUINum + 1
                coroutine.start(
                    AsyncUI.action(function()
                        -- body
                        if not AsyncUI.wait(1) then return end
        
                        
                        LG.GB.LockUINum = LG.GB.LockUINum - 1
                        local tmp = {63,64,65};
                        if GBLua.Instance():isRunningBattleStage4Tuto() then
                            tmp = {68,69};
                        elseif GBLua.Instance():isRunningBattleStage3Tuto() then
                            tmp = {66,67};
                        end
                        TutoInfoBox:ShowMultiTutoImg(tmp,AsyncUI.action(function()
                            EasyTouch.SetEnabled(true)
                            
                            if GBLua.Instance():isRunningBattleStage4Tuto() then
                                GBLua.Instance():saveTuto('stage201',AsyncUI.action(function ()end, true, false),AsyncUI.action(function()end, true, false),true);
                            elseif GBLua.Instance():isRunningBattleStage3Tuto() then
                                GBLua.Instance():saveTuto('stage3',AsyncUI.action(function ()end, true, false),AsyncUI.action(function()end, true, false),true);
                            else
                                
                            end
                            --GBLua.Instance():saveTuto('stage2',function ()end,function()end,true);
                            --onWincondEnd()
                            
                            onCoruEnd()
                        end, true, false));
                    end, true, false), self.transform
                )
            elseif (GBLua.Instance():isRunningBattleStage1Tuto() and self:isPlayingStage(101) ) then
                --GBLua.Instance():saveTuto('stage2',function ()end,function()end,true);
                
                self:disableAllJButton()
                LG.GB.LockUINum = LG.GB.LockUINum + 1
                coroutine.start(
                    AsyncUI.action(function()
                        -- body
                        if not AsyncUI.wait(0.5) then return end
                        self.tuto_state = "wait"
                        

                        
                        LG.GB.LockUINum = LG.GB.LockUINum - 1
                        local cfg = TutoConfig.instance():getCfgWithId(6312)
                        
                        
                        local obj_name = "Battle(Clone)/CVS/Round"
                        local mask_obj = GameObject.Find(obj_name).gameObject
                        TutoBox:ShowCfg(cfg,mask_obj);
                        
                        --TutoBox:ShowCfg(cfg);

                        --local _fgo = mask_obj
                        --self:playTutoFocusAnim(mask_obj,function()

                            TutoBox:setBlankEvent(AsyncUI.action(function()
                                
                                local cfg = TutoConfig.instance():getCfgWithId(6313)
                                obj_name = "Battle(Clone)/CVS/WinBar"
                                mask_obj = GameObject.Find(obj_name).gameObject
                                TutoBox:ShowCfg(cfg,mask_obj);
                                TutoBox:setBlankEvent(AsyncUI.action(function()

                                    local cfg = TutoConfig.instance():getCfgWithId(6315)
                                    obj_name = "Battle(Clone)/CVS/rightBtns/SettingBtn"
                                    mask_obj = GameObject.Find(obj_name).gameObject
                                    TutoBox:ShowCfg(cfg,mask_obj);

                                    
                                    TutoBox:setBlankEvent(AsyncUI.action(function()

                                        local cfg = TutoConfig.instance():getCfgWithId(6316)
                                        obj_name = "Battle(Clone)/CVS/rightBtns/AutoActionBtn"
                                        mask_obj = GameObject.Find(obj_name).gameObject
                                        --spdBtn
                                        TutoBox:ShowCfg(cfg,mask_obj);

                                        TutoBox:setBlankEvent(AsyncUI.action(function()
                                            TutoBox:CloseAllTuto()

                                            
                                            local cfg = TutoConfig.instance():getCfgWithId(6317)
                                            obj_name = "Battle(Clone)/CVS/rightBtns/spdBtn"
                                            mask_obj = GameObject.Find(obj_name).gameObject
                                            TutoBox:ShowCfg(cfg,mask_obj);
                                            
                                            TutoBox:setBlankEvent(AsyncUI.action(function()
                                                TutoBox:CloseAllTuto()
                                                local cfg = TutoConfig.instance():getCfgWithId(6318)
                                                obj_name = "Battle(Clone)/CVS/rightBtns/waringBtn"
                                                mask_obj = GameObject.Find(obj_name).gameObject
                                                TutoBox:ShowCfg(cfg,mask_obj);

                                                TutoBox:setBlankEvent(AsyncUI.action(function()
                                                    TutoBox:CloseAllTuto()

                                                    self.tuto_state = nil
                                                    self:enableAllJButton()
                                                    GBLua.Instance():saveTuto('stage1',AsyncUI.action(function ()end, true, false),AsyncUI.action(function()end, true, false),true);
                                                    onCoruEnd()
                                                end, true, false));

                                            end, true, false))
                                            --[[
                                            ]]
                                        end, true, false))
                                    end, true, false))
                                end, true, false))
                            end, true, false))

                        --end)
                        
                        --
                        --LG.GB.LockUINum = LG.GB.LockUINum - 1
                        --[[TutoBox:setBlankEvent(function()
                            TutoBox:CloseAllTuto()
                            self.tuto_state = nil
                            self:enableAllJButton()
                        end)]]
                        
                    end, true, false),
                self.transform) 
                 

            else
                onCoruEnd()
            end


            
        end, true, false), self.transform
    )
end

function BattleScene:onReformationEnd(onend)
    self.PBattle:Hide()

    local onWincondEnd = AsyncUI.action(function()
        self.reformationEnd = true

        
        if self.battleLogic.isBoss then
            self.BossObjs:SetActive(true)
        else
            self.BossObjs:SetActive(false)
        end

        self:doReformationEnd(onend)

    end, true, false)
    
    coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.wait(0.01) then return end
            onWincondEnd()
        end, true, false), self.transform
    )
    
    --显示在别处
    --self:playWinCond(onWincondEnd)
    

    --显示Pvp表情
    if self.isPVP and self.real_pvp_record == nil then
        self.battleEmoj:Show(true);
    end
end

function BattleScene:waitUIDelegate()
    -- body
    return self.lockui ~= 0
end

function BattleScene:waitPVP(onend)
    -- body
    if not self.isPVP then --非PVP 不需要
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.1) then return end
                onend()
            end, true, false), self.transform
        )
        return
    else
        --同步pvp录像
        if self.real_pvp_record then
            coroutine.start(
                AsyncUI.action(function()
                    if not AsyncUI.wait(0.1) then return end
                    onend()
                end, true, false), self.transform
            )
            return
        end
    end

    self.waitpvp_delegate = onend
    --WebSocket.Instance():send({cmd = "JoinRoom", room_id = BattleData.roomid})
    WebSocket.Instance():SendMsg({cmd = "JoinRoom", room_id = BattleData.roomid},true)
    if self.room_ready == true or #BattleData.cmds ~= 0 then
        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.1) then return end
                self.waitpvp_delegate() --开始游戏
            end, true, false), self.transform
        )
    end
end

function BattleScene:getBattleType()
    if self.battleType ~= nil then
        return self.battleType
    end

    if self.isPVP then
        self.battleType = BattleType.PVP
        return BattleType.PVP
    end

    local stageID = self.battleLogic.stageID
    if stageID ~= nil then
        local stage = StageConfig.instance():getCfgWithId(stageID)
        if stage then
            self.battleType = stage.stype
            return stage.stype
        end
    end

    self.battleType = BattleType.NONE
    return BattleType.NONE
end

--开场动画
function BattleScene:playCommonStartAnim(onend)
    return AsyncUI.run(function()
    if self.battleLogic.show_chapter ~= 0 then
            
        self:playChapterShowHeros()

        AsyncUI.new(StoryScene, self.cvs_transform, "tutorial/begin", AsyncUI.action(function (  )
            self:escapeShowHeros()
        end, true, false));


    else
        self:doPlayStory(onend)--播放剧情
    end
            

    end)
end


function BattleScene:escapeShowHeros()

    

    --尸体不消失
    local removes = {}
    for k, hero in pairs(self.battleLogic.heros) do
        hero.view.force_nomiss = true --让尸体不消失
        local indizzy = false
        for _k, pos in pairs(self.dizzy_heros) do
            if hero.x == pos.x and hero.y == pos.y then
                indizzy = true
            end
        end
        local indead = false
        for _k, pos in pairs(self.dead_heros) do
            if hero.x == pos.x and hero.y == pos.y then
                indead = true
            end
        end
        if indizzy then

        elseif indead then
            table.insert(removes,hero)
        else

            --特殊逃跑的敌人
            if  (hero.x == 5 and hero.y == 4)  or (hero.x == 6 and hero.y == 4) or
                (hero.x == 3 and hero.y == 3)  or 
                (hero.x == 5 and hero.y == 1)  or (hero.x == 6 and hero.y == 1) or
                (hero.x == 4 and hero.y == 0)  
            then
                --logError("逃跑"..hero.x..","..hero.y);
                hero.view:playEscapeShow()
                table.insert(removes,hero)
            end

        end
    end
    for k,removed in pairs(removes) do
        self.battleLogic:removeHeroInfo(removed)
    end


    for i=0,8 do
        for j=0,4 do
            local tt = self.tileManager:getTile(i,j)
            if tt.current ~= nil then
                local hero=tt.current;

                local indizzy = false
                for _k, pos in pairs(self.dizzy_heros) do
                    if tt.current.x == pos.x and tt.current.y == pos.y then
                        indizzy = true
                    end
                end

                if not indizzy then
                    if hero.y==4 then
                        --第1排敌人往左移动7
                        
                        hero:moveToTile(self.tileManager:getTile(hero.x - 7,hero.y), AsyncUI.action(function() end, true, false))
                        
                    elseif hero.y==3 then
                        --第2排敌人往左移动4
                        
                        hero:moveToTile(self.tileManager:getTile(hero.x - 4,hero.y), AsyncUI.action(function() end, true, false))
                        
                    elseif hero.y==2 then
                        --第3排敌人往左移动5
                        
                        hero:moveToTile(self.tileManager:getTile(hero.x - 5,hero.y), AsyncUI.action(function() end, true, false))
                        
                    elseif hero.y==1 then
                        --第4排敌人往左移动3
                        
                        hero:moveToTile(self.tileManager:getTile(hero.x - 3,hero.y), AsyncUI.action(function() end, true, false))
                        
                    end
                end
            end
        end
    end

    --k进场
    local hero_data = NpcConfig.instance():getHeroDataWithId( 10010 , 50 , nil , true , nil )
    hero_data.show_chapter = 1
    hero_data.isEnemy = false
    hero_data.x = 7
    hero_data.y = 1
    local khero = self.battleLogic:newHero(hero_data)

    
    khero.view.gameObject.transform.position = Vector3(khero.view.gameObject.transform.position.x + 7, khero.view.gameObject.transform.position.y, khero.view.gameObject.transform.position.z)
    khero.view:playEscapeShowKMoveIn()

    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(3.0) then return end

            AsyncUI.new(StoryScene, self.cvs_transform, "tutorial/begin2", AsyncUI.action(function (  )
                self:playKSkills(khero)
            end, true, false));


        end, true, false), self.transform
    )


end



--播放K的技能动画
function BattleScene:playKSkills(khero)
    
    local skill_card = self.battleLogic:newSkillCard( 20069 ,khero.hero_id)

    self.battleLogic:releaseSkill(skill_card, 5, 1)

    skill_card.onskillend = AsyncUI.action(function()
        local skill_card_2 = self.battleLogic:newSkillCard( 20070 ,khero.hero_id)
        self.battleLogic:releaseSkill(skill_card_2, 5, 1)
        skill_card_2.onskillend = AsyncUI.action(function()
            local tmp_enemy1 = self.tileManager:getTile(5, 1).current
            tmp_enemy1.force_stun = true --强制眩晕状态
            tmp_enemy1.view:updateState()

            local tmp_enemy = self.tileManager:getTile(2, 3).current
            tmp_enemy:moveToTile(self.tileManager:getTile(4, 2), AsyncUI.action(function()

                self.transform:DOScaleZ(1,0):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self:onKSkillEnd()
                        end, true, false)
                    )
                )
                

            end, true, false))
        end, true, false)
    end, true, false)

end

function BattleScene:onKSkillEnd()
    return AsyncUI.run(function()
    --[[local tr = self.cvs_transform
        --GameObject.Find("Main/CVS").transform;
    local storyConroller =
        StoryControllerLayer:New(
        tr,
        function()
            
        end,
        function()
            self:SetBGM()
        end
    )

    storyConroller:PlayStory(
        2,
        function()
            --self:playKSkills(khero)
            self:playShowKULTSkill()
        end
    )]]

    AsyncUI.new(StoryScene, self.cvs_transform, "tutorial/begin3", AsyncUI.action(function (  )
        self:playShowKULTSkill()
    end, true, false));

    end)
end

function BattleScene:playShowKULTSkill()


    local khero = self.tileManager:getTile(7, 1).current

    khero:moveToTile(self.tileManager:getTile(6, 1), AsyncUI.action(function()

            
        local skill_card = self.battleLogic:newSkillCard( 20032 ,khero.hero_id)

        self.battleLogic:releaseSkill(skill_card, 5, 1)

        skill_card.before_skillhurt = AsyncUI.action(function()
            coroutine.start(
                AsyncUI.action(function()
                    -- body
                    
                    --coroutine.wait(0.5)



                    if not AsyncUI.wait(2) then return end

                    --[[
                    local tr = self.cvs_transform
                        --GameObject.Find("Main/CVS").transform;
                    local storyConroller =
                        StoryControllerLayer:New(
                        tr,
                        function()
                            
                        end,
                        function()
                            self:SetBGM()
                        end
                    )

                    storyConroller:PlayStory(
                        2,
                        function()
                            SwitchToScene("MainScene");
                        end
                    )]]

                    
                    AsyncUI.new(StoryScene, self.cvs_transform, "tutorial/begin4", AsyncUI.action(function (  )
                        SwitchToScene("MainScene");
                    end, true, false))
    self.hero_root.gameObject:SetActive(false)
    self.bg_root.gameObject:SetActive(false);

                end, true, false), self.transform
            )
        end, true, false)
        --[[
        skill_card.onskillend = function()

            local tr = self.cvs_transform
                --GameObject.Find("Main/CVS").transform;
            local storyConroller =
                StoryControllerLayer:New(
                tr,
                function()
                    
                end,
                function()
                    self:SetBGM()
                end
            )

            storyConroller:PlayStory(
                2,
                function()
                    
                end
            )

        end]]

    end, true, false))
    

end

function BattleScene:playChapterShowHeros()

    self.round_go.gameObject:SetActive(false);
    self.go_Energyt_L.gameObject:SetActive(false)
    self.hero_root.gameObject:SetActive(true)
    self.dizzy_heros = { {x = 4 , y = 1}, {x = 4 , y = 4},{x = 5 , y = 0} }
    self.dead_heros = { {x = 3 , y = 1}, {x = 8 , y = 3}}

    for k, hero in pairs(self.battleLogic.heros) do
        
        local indizzy = false
        for _k, pos in pairs(self.dizzy_heros) do
            if hero.x == pos.x and hero.y == pos.y then
                indizzy = true
            end
        end
        local indead = false
        for _k, pos in pairs(self.dead_heros) do
            if hero.x == pos.x and hero.y == pos.y then
                indead = true
            end
        end
        if indizzy then
            --dizzy
            hero.force_stun = true --强制眩晕状态
            hero.view:doSpineAnim("dizzy", true)
        elseif indead then
            hero.view.spin_anim.state:SetAnimation(0, "death", false)
        else

        end
    end
end



function BattleScene:doPlayStory(onend)
    return AsyncUI.run(function()

    local stageID = self.battleLogic.stageID

    -- print(stageID)
    --非pvp
    if stageID ~= nil then
        local stage = StageConfig.instance():getCfgWithId(stageID)
        local st = GBIns:getStageWithSId(stageID)

        local ishaveStory = false
        if stage ~= nil then
            if stage.stype == 1 then
                if st == nil or tonumber(st.cond1) == 0 then
                    ishaveStory=true;
                end
            elseif stage.stype == 2 then
                --if GBIns:getTowerLevel() >= GBIns:getTowerMaxLevel() then
                    ishaveStory=true;
                --end
            elseif stage.stype == 7 then
                --好感度副本
                ishaveStory=true;
            elseif stage.stype == 8 then
                --好感度副本
                if st == nil or tonumber(st.cond1) == 0 then
                    ishaveStory=true;
                end
            end
        end
 
        if BattleData.repeatCount > 0 then
            ishaveStory = false
        end
 
        if ishaveStory then
            local tr = self.cvs_transform
             --GameObject.Find("Main/CVS").transform;
            local storyConroller =
                AsyncUI.new(StoryControllerLayer, tr, AsyncUI.action(function()

                end, true, false), AsyncUI.action(function()
                    self:SetBGM()
                end, true, false))

            storyConroller:PlayStageStory(
                "pve_begin",
                stageID,
                AsyncUI.action(function()
                    self:showLoading(onend)
                end, true, false)
            )
        else
            self:showLoading(onend)
        end
    else
        self:showLoading(onend)
    end

    end)
end


function BattleScene:showLoading(onend)
    local stageID = self.battleLogic.stageID
    --非pvp
    if stageID ~= nil then
        --UnityEngine.Debug.Log("stageIDstageIDstageIDstageIDstageIDstageIDstageIDstageIDstageIDstageID:"..stageID);

        local stage = StageConfig.instance():getCfgWithId(stageID)
        if stage ~= nil then
            
            print("stage.bgm:  " .. stage.bgm)
            self.BGM = stage.bgm
            self:SetBGM() 
        end
    end

    --self.TimeScale=1;
    --UnityEngine.Time.timeScale=1;
    EasyTouch.SetEnabled(false)
    self.loading.onAfterPlayDelegate = AsyncUI.action(function()
        self.bg_root:DOLocalMove(Vector3(0, 0, -13), 1.2):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    if onend ~= nil then
                        EasyTouch.SetEnabled(true)
                        onend()
                        local ba = UnityEngine.PlayerPrefs.GetInt("BattleAuto")
                        if ba == 1 and self.isAuto ~= true then
                        --self:OnClickAutoAct();
                        end
                    end
                end, true, false)
            )
        )

        if self.isPVP and self.real_pvp_record == nil and not self.room_ready then
            self.tr_waitUI.gameObject:SetActive(true)
            self.sliderPvpWait.value = 1
            if self.tw_time ~= nil then
                self.tw_time:Kill()
            end
            self.tw_time = self.sliderPvpWait:DOValue(0, 65)
        end
    end, true, false)

    self.bg_root.localPosition = Vector3(0, -2, -13)
    self.loading:ShowLoading()
end


function BattleScene:playSkillCardReleaseAnim(skill_card, onReleaseAnimEnd)
    -- body
    self.lockui_anim_card = self.lockui_anim_card + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body
            coroutine.waitWhile(handler(self, self.waitUIDelegate))
            self.lockui_anim_card = self.lockui_anim_card - 1
            if skill_card.view ~= nil then
                skill_card.view:playReleaseAnim(onReleaseAnimEnd)
            else
                EventDispatcher.instance():dispatchEvent("LockUIMsg", "playSkillCardReleaseAnim") --锁定UI 操作
                if not AsyncUI.wait(0.1) then return end
                onReleaseAnimEnd()
                EventDispatcher.instance():dispatchEvent("UnLockUIMsg", "playSkillCardReleaseAnim") --解锁UI 操作
            end
        end, true, false), self.transform
    )

end

function BattleScene:onSkillReleaseFaild(msg)
    local skillcard = msg.skillcard
    local heroid = skillcard.hero_id
    local hero = self.battleLogic:getHeroWithId(heroid)
    --self.skillDragFlag = true

    if hero ~= nil and not hero:isDead() then
        local hv = hero.view
        self:showSkillName(hv.transform.position, msg.info)
    end
end

function BattleScene:showHeroEffect(msg)
    local hero_id = msg.hero_id
    local hero = self.battleLogic:getHeroWithId(hero_id)

    if hero ~= nil and not hero:isDead() and msg.info ~= "" and msg.info ~= nil then
        local hv = hero.view
        self:showSkillName(hv.transform.position, msg.info)
    end
end

function BattleScene:showSkillName(heroPos, sn)
    if sn ~= nil then
        self.tr_skillName.gameObject:SetActive(true)
        local pos = self.UICam:WorldToScreenPoint(heroPos)
        local pos2 = self.UICam:ScreenToWorldPoint(pos)
        pos2.z = 0.5
        self.tr_skillName.position = pos2
        self.tex_skillName.text = sn

        if self.tw_skillName ~= nil then
            self.tw_skillName:Kill()
        end

        self.tw_skillName =
            self.tr_skillName:DOMoveY(pos2.y + 0.5, 1):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.tr_skillName.gameObject:SetActive(false)
                end, true, false)
            )
        )
    end
end

--进场动画
function BattleScene:playMoveIn(onend)
    --跳过回合
    self:ShowSkip(false)
    --隐藏能量数量
    self:ShowEnergy(false)

    --进场语音
    local voice = {}
    local my_team = self.battleLogic.my_team
    for i = 1, #my_team do
        local teamH = my_team[i]
        if teamH.isStand ~= 1 then
            table.insert(voice, teamH.cfg_id)
        end
    end
    math.randomseed(os.time())
    if #voice>0 then
        local index = math.random(#voice)
        LuaResManager:PlayVoice(voice[index] .. "_enter")
    end
    --self.tr_units
    self.hero_root.gameObject:SetActive(true)
    local co =
        coroutine.start(
        AsyncUI.action(function()
            if not AsyncUI.step(1) then return end
            self.hpRoot.gameObject:SetActive(true)
        end, true, false), self.transform
    )

    local show_movein = true
    local stageID = self.battleLogic.stageID
    if stageID ~= nil then
        local stage = StageConfig.instance():getCfgWithId(stageID)
        if stage ~= nil and stage.dntmoin == 1 then
            show_movein = false
        end
    end
    if show_movein then

        -- body
        for k, hero in pairs(self.battleLogic.heros) do
            hero.view:doSpineAnim("run", true)
            if hero.isEnemy == self.ImP1 then
                if hero.isObstacle ~= true then

                    hero.view.gameObject.transform.position = Vector3(hero.view.gameObject.transform.position.x + 5, hero.view.gameObject.transform.position.y, hero.view.gameObject.transform.position.z)
                    hero.view.runPsGo:SetActive(true)
                    hero.view.gameObject.transform:DOMove(Vector3(hero.view.gameObject.transform.position.x - 5, hero.view.gameObject.transform.position.y, 0), 5):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(
                        handler(hero.view, hero.view.SyncHPPos)
                    ):OnComplete(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                hero.view:BackToIdle()
                                hero.view.runPsGo:SetActive(false)
                            end, true, false)
                        )
                    )
                else
                    --障碍物隐藏
                    hero.view.gameObject:SetActive(false)
                end
            else
                
                if hero.isObstacle ~= true then
                    hero.view.gameObject.transform.position = Vector3(hero.view.gameObject.transform.position.x - 5, hero.view.gameObject.transform.position.y, hero.view.gameObject.transform.position.z)
                    hero.view.runPsGo:SetActive(true)
                    hero.view.gameObject.transform:DOMove(Vector3(hero.view.gameObject.transform.position.x + 5, hero.view.gameObject.transform.position.y, 0), 5):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(
                        handler(hero.view, hero.view.SyncHPPos)
                    ):OnComplete(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                hero.view.runPsGo:SetActive(false)
                                hero.view:BackToIdle()
                            end, true, false)
                        )
                    )
                else
                    --障碍物隐藏
                    hero.view.gameObject:SetActive(false)
                end
            end
        end
    end


    for k, hero in pairs(self.battleLogic.block_team) do 
        --显示障碍物
        hero.view.gameObject:SetActive(false)
    end
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(1) then return end
            --结束移动
            for k, hero in pairs(self.battleLogic.block_team) do 
                    --显示障碍物
                    hero.view.gameObject:SetActive(true)  
            end

            

            self:playWinCond(AsyncUI.action(function()
                onend()
            end, true, false))

        end, true, false), self.transform
    )


    
    
        
end



function BattleScene:checkAllStageTuto()
    --[[if self.tuto_chapter_stage == 1 then
        self.PBattle:disableSaveTeam();
        self:doOnEndReformationClick()--编队结束
        
    else]]
    --[[if GBLua.Instance():isRunningBattleTuto() then

        --disableSaveTeam
        self.PBattle:disableSaveTeam();
        self:simpleFSM({cmd = "ToRoformationTuto"})

        local cfg = TutoConfig.instance():getCfgWithId(6201)
        TutoBox:ShowCfg(cfg)


        
        
    end]]
end

--编队教程结束
function BattleScene:onReformationTutoEnd()
    
    self:switchFSMToState("ReformationTutoEndIng")
    local cfg = TutoConfig.instance():getCfgWithId(63)
        
    TutoBox:ShowCfg(cfg)
    self.PBattle.BtnConfirm:SetTutoCallback(handler(self, self.checkStage1TutoConfirmClick))

    --isTuto

end

function BattleScene:disableAllJButton()
    local jbs = self.transform.gameObject:GetComponentsInChildren(typeof(LG.JButton))
    for i = 0, jbs.Length - 1 do
        local jb = jbs:GetValue(i)
        jb:TutoDisable()
    end
end

function BattleScene:enableAllJButton()
    local jbs = self.transform.gameObject:GetComponentsInChildren(typeof(LG.JButton))
    for i = 0, jbs.Length - 1 do
        local jb = jbs:GetValue(i)
        jb:TutoEnable()
    end
end

function BattleScene:enableJButton(_name, _func, _repfunc)
    -- body ToGacha

    local tg_btn = GameObject.Find(_name)
    local _jb = tg_btn.gameObject:GetComponent(typeof(LG.JButton))
    _jb:TutoEnable()
    if _func ~= nil then
        _jb:SetTutoCallback(_func)
    end
    if _repfunc ~= nil then
        --_repfunc
        _jb:ReplaceActionWithLuaFunc(_repfunc, false)
    end
end

function BattleScene:playTutoFocusAnim(_go,onend)

    local sq_focus =  DG.Tweening.DOTween.Sequence();
    local tw_hand = _go.transform:DOScale(Vector3(1.1,1.1,1), 0.3);
    sq_focus:Append(tw_hand);
    tw_hand = _go.transform:DOScale(Vector3(1.0,1.0,1), 0.3);
    sq_focus:Append(tw_hand);
    sq_focus:AppendCallback(funcToTweenAction(AsyncUI.action(function()
        onend()
    end, true, false)));
    --[[
    _go.transform:DOScale(Vector3(1.1,1.1,1), 0.3):OnComplete(
        funcToTweenAction(
            function()
                onend()
            end
        ))
        ]]
--[[
    coroutine.start(function()
        coroutine.wait(0.3)
        onend()
    end,self.transform)
    ]]

end

function BattleScene:checkStage1TutoConfirmClick()
    --print("checkStage1TutoConfirmClick")


    TutoBox:CloseAllTuto()

    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(5) then return end

            
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            --[[
            TutoInfoBox:ShowMultiTutoImg({60,61,62 },function() 
                EasyTouch.SetEnabled(true)
            end);
            ]]
            
            self:disableAllJButton();

            EasyTouch.SetEnabled(true)



            --先移动
            self.tuto_state = "stage1dragemzfmove" 
            local cfg = TutoConfig.instance():getCfgWithId(630101)
            TutoBox:ShowCfg(cfg);




        end, true, false), self.transform
    )
end



function BattleScene:onTutoSkillIntroEnd()
    --[[self.tuto_state = "stage1dragemzfmove" 
    local cfg = TutoConfig.instance():getCfgWithId(630101)
    TutoBox:ShowCfg(cfg);
    ]]
end


function BattleScene:onTutoMzfMoveEnd()

    TutoBox:CloseAllTuto()

    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1

    self.tuto_state = "wait" --跳到沐子菲教程
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(1) then return end

            
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            

            self.battleLogic:addTutoCards()
            if not AsyncUI.wait(2) then return end

            self.tuto_state = "wait" 
            
            

            local skills_obj = GameObject.Find("Battle(Clone)/CVS/Skills")
            local skillobj = skills_obj.transform:GetChild(1):GetChild(0);

            local cfg = TutoConfig.instance():getCfgWithId(63010103)
            TutoBox:ShowCfg(cfg); 
            
            self:playTutoFocusAnim(skillobj.gameObject,AsyncUI.action(function()

                --[[
                TutoBox:setBlankEvent(function()


                    
                    local cfg = TutoConfig.instance():getCfgWithId(63010103)
                    TutoBox:ShowCfg(cfg);
                    skillobj = skills_obj.transform:GetChild(1):GetChild(0);
                    self:playTutoFocusAnim(skillobj.gameObject,function()
                    end)
                    
                end)
                ]]

                local _jb = skillobj.gameObject:GetComponent(typeof(LG.JButton))
                _jb:TutoEnable()
                self.tuto_longpress_jb = _jb
                _jb:SetOnLongPressDownLuaCallback(AsyncUI.action(function ( )
                    self:onTutoLongPressSkillcard()
                end, true, false));
                --[[
                _jb:SetOnLongPressUpLuaCallback(function ( )
                    UnityEngine.Debug.Log("SetOnLongPressUpLuaCallback"); 
                end);
                ]]
                
                _jb:ReplaceActionWithLuaFunc(AsyncUI.action(function()

                    self:onTutoLongPressSkillcard()

                end, true, false), false)
                
            end, true, false))
                


 
        end, true, false), self.transform
    )


end

function BattleScene:onTutoLongPressSkillcard()
    TutoBox:CloseAllTuto()
    self.skills_list[2]:onLongPressDown()
    local org_longPressUpDelegate = self.skills_list[2].longPressUpDelegate
    self.skills_list[2].longPressUpDelegate = nil

    self.tuto_longpress_jb:SetOnLongPressDownLuaCallback(AsyncUI.action(function ( )
        
    end, true, false));
    LG.GB.LockUINum = LG.GB.LockUINum + 1

    --self.tuto_state = "wait" --跳到沐子菲教程
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(1) then return end

            
            LG.GB.LockUINum = LG.GB.LockUINum - 1


            local cfg = TutoConfig.instance():getCfgWithId(630102)
            TutoBox:ShowCfg(cfg)

            TutoBox:setBlankEvent(AsyncUI.action(function()
                cfg = TutoConfig.instance():getCfgWithId(630103)
                TutoBox:ShowCfg(cfg)
                
                TutoBox:setBlankEvent(AsyncUI.action(function()
                    self:OnLongPressEnd()
                end, true, false))
            end, true, false))
            

        end, true, false),self.transform);

end

function BattleScene:OnLongPressEnd()
    LG.GB.LockUINum = LG.GB.LockUINum + 1

    TutoBox:CloseAllTuto()
    --self.tuto_state = "wait" --跳到沐子菲教程
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(2) then return end
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            self.SkillInfo:hideSelf()
            self.tuto_state = nil
            self:simpleFSM({cmd = "onCardClick", card = self.skills_list[2].skill_card})
            self.tuto_state = "wait"

            if not AsyncUI.wait(1) then return end

            
            local cfg = TutoConfig.instance():getCfgWithId(630104)
            TutoBox:ShowCfg(cfg)
            
            TutoBox:setBlankEvent(AsyncUI.action(function()
                --self:OnLongPressEnd()
                
                local cfg = TutoConfig.instance():getCfgWithId(630105)
                TutoBox:ShowCfg(cfg)

                
                TutoBox:setBlankEvent(AsyncUI.action(function()
                    
                    local cfg = TutoConfig.instance():getCfgWithId(63010102)
                    TutoBox:ShowCfg(cfg)

                    TutoBox:setBlankEvent(AsyncUI.action(function()
                        self:onLongPressEndNext()
                    end, true, false))
                    
                end, true, false))
            end, true, false))

        end, true, false),
    self.transform)
end

function BattleScene:onLongPressEndNext()
    TutoBox:CloseAllTuto()

    self.tuto_state = "stage1dragemzfcommonskill" --通用技能教程
    self:onStage1CommonSkillClick()
    EasyTouch.SetEnabled(true)
     
end


function BattleScene:onStage1SkillCardClick()
    TutoBox:CloseAllTuto()

    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(1) then return end

            
            EasyTouch.SetEnabled(true)
            
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            self.tuto_state = "stage1dragemzfskill1" --跳到沐子菲教程
            

            local cfg = TutoConfig.instance():getCfgWithId(6302)
            TutoBox:ShowCfg(cfg);



        end, true, false)
    ,self.transform)

end

--沐子菲技能1释放完成
function BattleScene:onStage1SkillCard1Release( )

    
    TutoBox:CloseAllTuto()
    self.tuto_state = "wait"
    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(3) then return end

            
            local skills_obj = GameObject.Find("Battle(Clone)/CVS/Skills")
            local skillobj = skills_obj.transform:GetChild(0):GetChild(0);

            self:playTutoFocusAnim(skillobj.gameObject,AsyncUI.action(function()
                
                EasyTouch.SetEnabled(true)

                

                self.tuto_state = "stage1dragemzfskill2" --跳到沐子菲2号教程

                local cfg = TutoConfig.instance():getCfgWithId(6203)
                TutoBox:ShowCfg(cfg);

                
                LG.GB.LockUINum = LG.GB.LockUINum - 1
                --UnityEngine.Debug.Log("skillobj name:"..skillobj.name);
                local _jb = skillobj.gameObject:GetComponent(typeof(LG.JButton))
                _jb:TutoEnable()
    
                _jb:SetOnLongPressDownLuaCallback(AsyncUI.action(function ( )
                
                end, true, false));
            end, true, false))


            --TutoBox:ShowCfg(cfg); self.tuto_state == "stage1dragemzfskill1_skillcontrol"



        end, true, false)
    ,self.transform)
    --[[]]

    --self:onStage1SkillCard2Release()
end

function BattleScene:onStage1SkillCard1ReleaseEnd()
    TutoBox:CloseAllTuto()
    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(3) then return end
            --self.tuto_state = "stage1dragemzfskillult"
            EasyTouch.SetEnabled(true)
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            
            
            --[[local cfg = TutoConfig.instance():getCfgWithId(6308)
            TutoBox:ShowCfg(cfg);
            self.tuto_state = "stage1dragattack" --普攻
             ]]
            --教程结束
            --[[
            local cfg = TutoConfig.instance():getCfgWithId(6308)
            TutoBox:ShowCfg(cfg);
            self.tuto_state = "wait"
            ]]

            if not AsyncUI.wait(1) then return end

            --self.battleLogic:addTutoHeros()
            
            self.tuto_state = "click_roundend" --结束回合

            
            local cfg = TutoConfig.instance():getCfgWithId(6310)
            TutoBox:ShowCfg(cfg);

            
            --self.skipBtn = self.cvsGO.transform:Find("SkipBtn")
            local _jb = self.skipBtn:GetComponent("JButton")
            _jb:TutoEnable() 
            
            _jb:SetTutoCallback(AsyncUI.action(function()
                self:clickNextroundTuto()
            end, true, false))
            


            --[[
                TutoBox:setBlankEvent(function()

                    self.battleLogic:addTutoHeros()

                    self.tuto_state = nil
                    self:enableAllJButton()
                    TutoBox:CloseAllTuto()
                end)
            ]]


        end, true, false)
    ,self.transform)
end

function BattleScene:onStage1CommonSkillClick()
    
    local cfg = TutoConfig.instance():getCfgWithId(6305)
    TutoBox:ShowCfg(cfg);
end

function BattleScene:onStage1CommonSkillRelease()
    --[[self.tuto_state = nil --教程结束
    TutoBox:CloseAllTuto()
    self:enableAllJButton();]]
    --addTutoMana
    TutoBox:CloseAllTuto()
    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(1.5) then return end
            --self.battleLogic:addTutoMana()
             

            LG.GB.LockUINum = LG.GB.LockUINum - 1
            
            local skills_obj = GameObject.Find("Battle(Clone)/CVS/Skills")
            local skillobj = skills_obj.transform:GetChild(1):GetChild(0);

            self:playTutoFocusAnim(skillobj,AsyncUI.action(function()
                local cfg = TutoConfig.instance():getCfgWithId(6306)
                TutoBox:ShowCfg(cfg);

                local _jb = skillobj.gameObject:GetComponent(typeof(LG.JButton))
                _jb:TutoEnable()
    
                _jb:SetOnLongPressDownLuaCallback(AsyncUI.action(function ( )
                
                end, true, false));
                --[[
                _jb:ReplaceActionWithLuaFunc(function()
                    self:playTutoSkill2() --放大招
                end, false)
                ]]
                TutoBox:setBlankEvent(AsyncUI.action(function()
                    self:playTutoSkill1() --放第一个技能
                end, true, false))

            end, true, false))
            
            --[[

            ]]

        end, true, false)
    ,self.transform)
end

function BattleScene:playTutoSkill1()
    
    TutoBox:CloseAllTuto()
    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(1.5) then return end
            self.tuto_state = "stage1dragemzfskill1"
            EasyTouch.SetEnabled(true)
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            
            
            
            local cfg = TutoConfig.instance():getCfgWithId(6307)
            TutoBox:ShowCfg(cfg);
             
        end, true, false)
    ,self.transform)

end

function BattleScene:onStage1ULTRelease()
    
end

--[[
function BattleScene:onTutoMzfAttackEnd()
    
    TutoBox:CloseAllTuto()
    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        function()
            -- body
            coroutine.wait(3)
            --self.tuto_state = "stage1dragemzfskillult"
            EasyTouch.SetEnabled(true)
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            
            
            --coroutine.wait(3)
            local cfg = TutoConfig.instance():getCfgWithId(6309)
            TutoBox:ShowCfg(cfg);
             
            self.tuto_state = "stage1dragattackzy" --赵玥普攻


        end
    ,self.transform)

end

function BattleScene:onTutZYAttackEnd()
    TutoBox:CloseAllTuto()
    EasyTouch.SetEnabled(false)
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        function()
            -- body
            coroutine.wait(3)
            --self.tuto_state = "stage1dragemzfskillult"
            EasyTouch.SetEnabled(true)
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            
            
            --coroutine.wait(3)
            --local cfg = TutoConfig.instance():getCfgWithId(6309)
            --TutoBox:ShowCfg(cfg);
             
            self.tuto_state = "click_roundend" --结束回合

            
            local cfg = TutoConfig.instance():getCfgWithId(6310)
            TutoBox:ShowCfg(cfg);

            
            --self.skipBtn = self.cvsGO.transform:Find("SkipBtn")
            local _jb = self.skipBtn:GetComponent("JButton")
            _jb:TutoEnable() 

            _jb:SetTutoCallback(function()
                self:clickNextroundTuto()
            end)
            

        end
    ,self.transform)
end

]]


function BattleScene:clickNextroundTuto()
    TutoBox:CloseAllTuto() 
    
    --self.tuto_state = "wait"
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(
        AsyncUI.action(function()
            -- body 
            if not AsyncUI.wait(0.5) then return end
            self.tuto_state = "wait"
            if not AsyncUI.wait(5) then return end
            
            EasyTouch.SetEnabled(true)
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            
            local cfg = TutoConfig.instance():getCfgWithId(6311)
            TutoBox:ShowCfg(cfg);
            TutoBox:setBlankEvent(AsyncUI.action(function()
                local cfg = TutoConfig.instance():getCfgWithId(6308)
                TutoBox:ShowCfg(cfg);
                    
                TutoBox:setBlankEvent(AsyncUI.action(function()
                    TutoBox:CloseAllTuto()
                    self.tuto_state = nil
                    self.battleLogic.stage1forcetuto = nil--关闭教程
                    self:enableAllJButton()
                end, true, false))
            end, true, false))
            --self:enableAllJButton()
        end, true, false),
    self.transform) 
end


function BattleScene:checkStage1TutoConfirmHeadClick()
    EasyTouch.SetEnabled(true)
    self:enableAllJButton()
    self.tuto_hero_headhandler = EventDispatcher.instance():addEvent("onBattleHeroBeforeHide", handler(self, self.onTutoHeadHide))
    --onBattleHeroHide
    local cfg = TutoConfig.instance():getCfgWithId(65)

    TutoBox:ShowCfg(cfg)
end

function BattleScene:onTutoHeadHide()
    EventDispatcher.instance():removeEvent("onBattleHeroBeforeHide", self.tuto_hero_headhandler)

    TutoBox:CloseAllTuto()

    local cfg = TutoConfig.instance():getCfgWithId(66)
    TutoBox:ShowCfg(cfg)
    self.tuto2 = EventDispatcher.instance():addEvent("onBattleHeroHide", handler(self, self.onTutoHeroAfterHide))
    --onBattleHeroHide
end

function BattleScene:onTutoHeroAfterHide()
    EventDispatcher.instance():removeEvent("onBattleHeroHide", self.tuto2)

    TutoBox:CloseAllTuto()

    --[[
    GBLua.Instance():saveTuto(67,function()
        --LG.GB.Instance:ReloadMain();
        
    end)]]
end

--动画相关
function BattleScene:playStatingAnim(onend) --开场动画结束回调
    -- body

    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(1) then return end
            --LuaFramework.RuntimeScenes.Load(NEXT_SCENE);

            --print("playStatingAnim coroutine.wait(1) end")

            onend()
        end, true, false), self.transform
    )
    --[[]]
end

--第几回合动画
function BattleScene:onNewRoundAnimDelegate(_onanimend, ismyround)
    if self.flag == ismyround then
        self.isMyRound = true
    else
        self.isMyRound = false
    end


    self:onEventonCardDragend();--结束代理


    self:RefeshEnemyWarnningRange()
    --pvp 剩余时间处理
    --[[]]
    if self.isPVP and self.real_pvp_record == nil then
        self:refreshPVPLeftTime(self.pvpLeftMax);
    end

    local isTuto1round3 = self.isTuto and self.tuto_stage == 1 and self.battleLogic.round == 3

    -- 显示回合动画
    if not isTuto1round3 then
        self.newTurn:Show(nil, (self.isMyRound))
    end

    

    self:onLockMsg() --消息锁定
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    EasyTouch.SetEnabled(false)
    coroutine.start(
        AsyncUI.action(function()
            -- body

            if isTuto1round3 then
                if not AsyncUI.wait(0.1) then return end
            else
                if not AsyncUI.wait(1.5) then return end
            end
            --LuaFramework.RuntimeScenes.Load(NEXT_SCENE);

            local round = self.battleLogic.round

            self.t_round.text = math.ceil(round / 2)
            self.t_roundMax.text = self.battleLogic:getMaxRound()/2

            print("第" .. tostring(round) .. "回合动画 结束")

            if self.isMyRound then
                self:ShowNewroundHeros()
                if self.cnd1 and self.cnd1.type == 2 then
                    EventDispatcher.instance():dispatchEvent("showTarget")
                end
            end
            self:ShowSkipBtn(self.isMyRound)

            self.newTurn:Hide();

            --_onanimend()

            --self:onEnterNoneState()

            self:simpleFSM({cmd = "enter_none"})

            self:onUnLockMsg() --解除消息锁定

            EasyTouch.SetEnabled(true)
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            _onanimend()
            --教程
            if self.isTuto then
                self:playTutoStory()
            end
        end, true, false), self.transform
    )
end

function BattleScene:refreshPVPLeftTime(_lefttime)
    self.pvpLeftTime = _lefttime
    self.lastResetTime = os.time()
    self.sliderVal = _lefttime
    self.sdPvpTime.value = 1
    -- self.sdPvpTime.value = self.pvpLeftMax * 1.4 * 10
    -- if self.tw_pvpTime ~= nil then
    --     self.tw_pvpTime:Kill()
    -- end
    -- self.tw_pvpTime = self.sdPvpTime:DOValue(0, self.pvpLeftMax * 1.4, true)
    if self.updatePvpTimeCo == nil then
        self.updatePvpTimeCo =
            coroutine.start(
            AsyncUI.action(function()
                while true do
                    if not AsyncUI.wait(0.1) then return end
                    if self.pvpLeftTime > 0 then
                        local pvpLeftTime = self.pvpLeftMax - (os.time() - self.lastResetTime)
                        if self.pvpLeftTime ~= pvpLeftTime then
                            self.pvpLeftTime = pvpLeftTime
                            self.sliderVal  = pvpLeftTime
                        end
                    end
                    
                    self.sliderVal = self.sliderVal  - 0.1
                    self.sdPvpTime.value = self.sliderVal  / self.pvpLeftMax
                end
            end, true, false), self.transform
        ) 
    end
end

function BattleScene:playTutoStory()
    return AsyncUI.run(function()
    if self.tuto_stage == 1 then
        if self.battleLogic.round == 1 then
            --self.tuto_step = self.tuto_step + 1;
            --CHECK POINT 75
            SDKManager.instance():TrackEvent({event = "gameevent_75"})
            --[[
            local cfg = TutoConfig.instance():getCfgWithId(6312)
            TutoBox:ShowCfg(cfg);
            
            ]]

            
            self:playTutoMove()
            
            
            --[[
            local storyConroller =
                StoryControllerLayer:New(
                self.cvs_transform,
                function()
                    --print("on story end")
                end,
                function()
                    --print("on all story end")
                    self:SetBGM()
                end
            )
            local cfg = TutoConfig.instance():getCfgWithId(3)

            EasyTouch.SetEnabled(false)

            storyConroller:PlayStory(
                tonumber(cfg.var),
                function()
                    EasyTouch.SetEnabled(true)
                    self:playTutoMove()
                end
            )
            ]]

        elseif self.battleLogic.round == 3 then
            self:playTutoAfterMoveTarget()
        elseif self.battleLogic.round == 5 then

            
            EasyTouch.SetEnabled(false)
            LG.GB.LockUINum = LG.GB.LockUINum + 1
            self.ts:AddStepLua(
                GetUITransTex(11081),
                AsyncUI.action(function()

                    
                    --local cfg = TutoConfig.instance():getCfgWithId(18)
                    
                    
                    --消灭敌人
                    --StoryScene:New(self.cvs_transform,"tutorial/begin2",function (  )
                        
                    --end);
                    
                    local cfg_auto = TutoConfig.instance():getCfgWithId(602)
                    TutoBox:ShowCfg(cfg_auto);
                    LG.GB.LockUINum = LG.GB.LockUINum - 1
                    
                    TutoBox:setBlankEvent(AsyncUI.action(function()
                    
                        TutoBox:CloseAllTuto()
                          
                        EasyTouch.SetEnabled(true)
                        --设置我方队员无敌
                        
                        for k, v in pairs(self.battleLogic.my_team) do
                            v.InvincibleTuto = true
                        end--[[]]
                        --InvincibleTuto

                        
                        self:simpleFSM({cmd = "tutorial_end"})
                    
                        self:startStage1AutoAttackGuild()
                        

                        
                        
                    end, true, false))

                    --[[self:delayRunNextTuto( 5 , function()
                    end)]]
                    --local cfg_move = TutoConfig.instance():getCfgWithId(19)
                    --TutoBox:ShowBox(cfg_move)

                    

                end, true, false)
            )
            
            local grid = self.ts.gameObject.transform:Find("grid")
            local childCount = grid.childCount
            local grid_step = grid:GetChild(childCount - 1)
            Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))

            --继续散射箭代码
            --[[
            EasyTouch.SetEnabled(false)
            LG.GB.LockUINum = LG.GB.LockUINum + 1
            self.ts:AddStepLua(
                GetUITransTex(10537),
                function()
                    local cfg = TutoConfig.instance():getCfgWithId(18)
                    LG.GB.LockUINum = LG.GB.LockUINum - 1
                    TutoBox:ShowMovie(
                        cfg,
                        function()
                            EasyTouch.SetEnabled(true)

                            local cfg_move = TutoConfig.instance():getCfgWithId(19)
                            TutoBox:ShowBox(cfg_move)

                            self:simpleFSM({cmd = "tutorial_waiting_end"})
                        end
                    )
                end
            )
            ]]
        end
    elseif self.tuto_stage == 2 then
        if self.battleLogic.round == 1 then
            local storyConroller =
                AsyncUI.new(StoryControllerLayer, self.cvs_transform, AsyncUI.action(function()
                    --print("on story end")
                end, true, false), AsyncUI.action(function()
                    --print("on all story end")
                    self:SetBGM()
                end, true, false))
            local cfg = TutoConfig.instance():getCfgWithId(31)

            EasyTouch.SetEnabled(false)

            storyConroller:PlayStory(
                tonumber(cfg.var),
                AsyncUI.action(function()
                    EasyTouch.SetEnabled(true)
                    --self:playTutoMove()
                    self:playTutoStage2Attack()
                end, true, false)
            )
        elseif self.battleLogic.round == 3 then
            local cfg = TutoConfig.instance():getCfgWithId(37)

            TutoBox:ShowCfg(cfg)
            self:simpleFSM({cmd = "tutorial_waiting_end"})
        end

    elseif self.tuto_stage == 3 then
        

        if self.battleLogic.round == 1 then


            local tuto_step = self.cvsGO.transform:Find("TutoStep").gameObject
            local ts = tuto_step:GetComponent("TutoStep")
            ts:Init()
            tuto_step:SetActive(true)
            self.ts = ts
            
            

            AsyncUI.new(StoryScene, self.cvs_transform, "tutorial/StageTuto/stage-2", AsyncUI.action(function ()
                self.hpRoot.gameObject:SetActive(true)
                ts:AddStepLua(
                    GetUITransTex(11082),
                    AsyncUI.action(function()
                        
                        TutoInfoBoxNew:showByCfgArr({4,5},AsyncUI.action(function() --#3
                            
                            self:ShowSkip(true)
                            self:simpleFSM({cmd = "tutorial_end"})

                            --设置我方队员无敌
                            for k, v in pairs(self.battleLogic.my_team) do
                                --v.InvincibleTuto = true
                            end
                            
                            self.wait_stage3win = true --等到胜利

                            self:startStage3AttackTuto();
                        end, true, false))
                    end, true, false)
                )
                local grid = self.ts.gameObject.transform:Find("grid")
                local childCount = grid.childCount
                local grid_step = grid:GetChild(childCount - 1)
                Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))
                --print('local childCount = self.ts.gameObject.transform.childCount:'..childCount);
            end, true, false))
    self.hpRoot.gameObject:SetActive(false)

            


        end
    
    elseif self.tuto_stage == 4 then

        if self.battleLogic.round == 1 then

            local tuto_step = self.cvsGO.transform:Find("TutoStep").gameObject
            local ts = tuto_step:GetComponent("TutoStep")
            ts:Init()
            tuto_step:SetActive(true)
            self.ts = ts
            
            ts:AddStepLua(
                GetUITransTex(11084),
                AsyncUI.action(function()
                    
                    TutoInfoBoxNew:showByCfgId(10,AsyncUI.action(function()
                        

                        local cfg = TutoConfig.instance():getCfgWithId(3706)
                        TutoBox:ShowCfg(cfg)

                        TutoBox:setBlankEvent(AsyncUI.action(function()
                            TutoBox:CloseAllTuto()
                            self:ShowSkip(true)
                            self:simpleFSM({cmd = "tutorial_end"})

                            --设置我方队员无敌
                            for k, v in pairs(self.battleLogic.my_team) do
                                --v.InvincibleTuto = true
                                --v.un_attackable = true
                            end
                            --self.battleLogic.um_move = true
                            
                            self.wait_stage4win = true --等到胜利


                            self.tuto_state = "no_aiguild"
                            
                            cfg = TutoConfig.instance():getCfgWithId(3707)
                            TutoBox:ShowCfg(cfg)
                            
                            self:disableTutoCollider("tile:4_3")
                            self:disableTutoCollider("tile:4_2")
                            --self:disableTutoCollider("tile:2_2")
                            --self:disableTutoCollider("tile:2_2")

                            for i = 0, 8 do
                                for j = 0, 3 do
                                    self:disableTutoCollider("tile:"..i.."_"..j)
                                end

                            end

                            LG.GB.LockUINum = LG.GB.LockUINum + 1
                            
                            local mzf = self.battleLogic:getHeroWithId(1);
                            self.on_stage4_mzfattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart",  AsyncUI.action(function()
                                TutoBox:CloseAllTuto()
                            end, true, false) )
                            self.on_stage4_mzfattackend_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd",  AsyncUI.action(function()
                                --TutoBox:CloseAllTuto()
                                if #self.battleMsgs == 0 then
                                    if mzf.x ~= 3 or mzf.y ~= 4 then
                                        cfg = TutoConfig.instance():getCfgWithId(3708)
                                        TutoBox:ShowCfg(cfg)
                                        self:switchFSMToState("tutorial")
                                        self:delayRunNextTuto(1.8,AsyncUI.action(function()

                                            

                                            local _tile = self.tileManager:getTile(2,4)
                                            mzf:moveToTile(_tile ,AsyncUI.action(function()
                                                EasyTouch.SetEnabled(true)
                                                mzf:setMove(true);
                                                self:switchFSMToState("none")
                                                
                                                local cfg = TutoConfig.instance():getCfgWithId(3707)
                                                TutoBox:ShowCfg(cfg);
                                            end, true, false))
                                            
                                            
                                        end, true, false))

                                    elseif mzf.x == 3 and mzf.y == 4 then

                                        local enemy_tile = self.tileManager:getTile(4,4)
                                        local enemy = enemy_tile.current

                                        if enemy == nil then

                                            
                                            EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage4_mzfattack_handler.el)
                                            EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage4_mzfattackend_handler.el)
                                            self.on_stage4_mzfattack2_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart",  AsyncUI.action(function()
                                                --TutoBox:CloseAllTuto()
                                            end, true, false) )
                                            self.on_stage4_mzfattackend2_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd",  AsyncUI.action(function()
                                                if #self.battleMsgs == 0 then
                                                    local enemy_tile43 = self.tileManager:getTile(4,3)
                                                    if enemy_tile43.current:getHPPercent() ~= 100 then

                                                        --3712
                                                        cfg = TutoConfig.instance():getCfgWithId(3712)
                                                        TutoBox:ShowCfg(cfg)
                                                        self:disableAllTiles()
                                                        local zy = self.battleLogic:getHeroWithId(2);
                                                        LG.GB.LockUINum = LG.GB.LockUINum - 1
                                                        TutoBox:setBlankEvent(AsyncUI.action(function()
                                                            LG.GB.LockUINum = LG.GB.LockUINum + 1
                                                            TutoBox:CloseAllTuto()
                                                            

                                                            self:enableTutoCollider("tile:2_2")
                                                            self:enableTutoCollider("tile:4_2")
                                                            --self:enableTutoCollider("tile:3_2")
                                                            zy:setMove(false)
                                                            EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage4_mzfattack2_handler.el)
                                                            EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage4_mzfattackend2_handler.el)

                                                            self.on_stage4_mzfattack3_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart",  AsyncUI.action(function()
                                                                TutoBox:CloseAllTuto()
                                                            end, true, false) )
                                                            self.on_stage4_mzfattackend3_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd",  AsyncUI.action(function()
                                                                
                                                                if #self.battleMsgs == 0 then

                                                                    EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage4_mzfattack3_handler.el)
                                                                    EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage4_mzfattackend3_handler.el)
                                                                    self:disableAllTiles()

                                                                    self.on_stage4_mzfattack4_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart",  AsyncUI.action(function()
                                                                        TutoBox:CloseAllTuto()
                                                                    end, true, false) )
                                                                    self.on_stage4_mzfattackend4_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd",  AsyncUI.action(function()
                                                                        
                                                                        local enemy_tile41 = self.tileManager:getTile(4,1)
                                                                        if #self.battleMsgs == 0 and enemy_tile41.current:getHPPercent() < 100 then
                                                                            
                                                                            
                                                                            EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage4_mzfattack4_handler.el)
                                                                            EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage4_mzfattackend4_handler.el)


                                                                            cfg = TutoConfig.instance():getCfgWithId(3715)
                                                                            TutoBox:ShowCfg(cfg)
                                                                            LG.GB.LockUINum = LG.GB.LockUINum - 1
                                                                            TutoBox:setBlankEvent(AsyncUI.action(function()
                                                                                LG.GB.LockUINum = LG.GB.LockUINum + 1
                                                                                
                                                                                TutoBox:CloseAllTuto()
                                                                                mzf:attackTarget(enemy_tile43.current,AsyncUI.action(function()
                                                                                    self:OnBattleCmdEndControl()
                                                                                    zy:attackTarget(enemy_tile41.current,AsyncUI.action(function()
                                                                                        self:OnBattleCmdEndControl()
                                                                                        self.ts:FinishStep()
                                                                                        EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11084))
                                                                                        self:delayRunNextTuto(1,AsyncUI.action(function()
                                                                                            
                                                                                            
                                                                                            self:onTutoStage4Step1End()
                                                                                            LG.GB.LockUINum = LG.GB.LockUINum - 1
                                                                                            self:resetTutoCollider()
                                                                                        end, true, false))
                                                                                        
                                                                                    end, true, false))
                                                                                end, true, false))

                                                                            end, true, false))


                                                                        end
                                                                        --[[]]

                                                                    end, true, false))
                                                                    self:enableTutoCollider("tile:2_2")
                                                                    self:enableTutoCollider("tile:4_1")
                                                                    table.insert(self.event_listners,self.on_stage4_mzfattack4_handler)
                                                                    table.insert(self.event_listners,self.on_stage4_mzfattackend4_handler)

                                                                    
                                                                    zy._isAttackTime = 1
                                                                    zy:setMove(true)
                                                                    
                                                                    cfg = TutoConfig.instance():getCfgWithId(3714)
                                                                    TutoBox:ShowCfg(cfg)
                                                                end

                                                            end, true, false) )

                                                            table.insert(self.event_listners,self.on_stage4_mzfattack3_handler)
                                                            table.insert(self.event_listners,self.on_stage4_mzfattackend3_handler)


                                                            cfg = TutoConfig.instance():getCfgWithId(3713)
                                                            TutoBox:ShowCfg(cfg)
                                                            
                                                        end, true, false))

                                                    end

                                                else
                                                    --[[
                                                    cfg = TutoConfig.instance():getCfgWithId(3711)
                                                    TutoBox:ShowCfg(cfg)
                                                    ]]
                                                    TutoBox:CloseAllTuto()
                                                end
                                                
                                            end, true, false))

                                            
                                            table.insert(self.event_listners,self.on_stage4_mzfattack2_handler)
                                            table.insert(self.event_listners,self.on_stage4_mzfattackend2_handler)

                                            self:resetTutoCollider()
                                            
                                            self:disableTutoCollider("tile:2_2") --赵玥不能解封

                                            --3710
                                            cfg = TutoConfig.instance():getCfgWithId(3710)
                                            TutoBox:ShowCfg(cfg)
                                            LG.GB.LockUINum = LG.GB.LockUINum - 1
                                            TutoBox:setBlankEvent(AsyncUI.action(function()
                                                LG.GB.LockUINum = LG.GB.LockUINum + 1
                                                mzf._isAttackTime = 1
                                                cfg = TutoConfig.instance():getCfgWithId(3711)
                                                TutoBox:ShowCfg(cfg)
                                            end, true, false))
                                        else
                                            --3709
                                            local cfg = TutoConfig.instance():getCfgWithId(3709)
                                            TutoBox:ShowCfg(cfg);
                                        end

                                    end
                                end
                            end, true, false) )

                            table.insert(self.event_listners,self.on_stage4_mzfattack_handler)
                            table.insert(self.event_listners,self.on_stage4_mzfattackend_handler)

                        end, true, false))
                        

                        
                    end, true, false))
                end, true, false)
            )
            local grid = self.ts.gameObject.transform:Find("grid")
            local childCount = grid.childCount
            local grid_step = grid:GetChild(childCount - 1)
            Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))
        end

    end

    end)
end

function BattleScene:startStage3AttackTuto()

    self.tuto_state = "no_aiguild";
    
    self:switchFSMToState("tutorial")

    
    local enemy_tile = self.tileManager:getTile(4,3)
    self:onHeroClick({hero = enemy_tile.current})

    local cfg = TutoConfig.instance():getCfgWithId(60701)
    TutoBox:ShowCfg(cfg);

    --60701
    TutoBox:setBlankEvent(AsyncUI.action(function()
        self:startStage3AttackTuto2()
    end, true, false))

end

function BattleScene:startStage3AttackTuto2( )
    
    self:switchFSMToState("none")
    local cfg = TutoConfig.instance():getCfgWithId(608)
    TutoBox:ShowCfg(cfg);

    self:disableAllTiles()
    self:enableTutoCollider("tile:2_3")
    self:enableTutoCollider("tile:3_3")
    self:enableTutoCollider("tile:4_3")
    --[[self:disableTutoCollider("tile:2_2")
    self:disableTutoCollider("tile:2_2")]]
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    
    self.on_stage3_mzfattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart", handler(self, self.OnStage3AutoAttackGuildCmdStart))
    self.on_stage3_mzfattackend_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnStage3AutoAttackGuildCmdEnd))    

    table.insert(self.event_listners,self.on_stage3_mzfattack_handler)
    table.insert(self.event_listners,self.on_stage3_mzfattackend_handler)
end

function BattleScene:OnStage3AutoAttackGuildCmdStart()
    TutoBox:CloseAllTuto()
end

function BattleScene:OnStage3AutoAttackGuildCmdEnd()
    if #self.battleMsgs == 0 then
        local mzf = self.battleLogic:getHeroWithId(1);
        if mzf.x ~= 3 or mzf.y ~= 3 then
            
            local cfg = TutoConfig.instance():getCfgWithId(609)
            TutoBox:ShowCfg(cfg);
            --LG.GB.LockUINum = LG.GB.LockUINum - 1
            EasyTouch.SetEnabled(false)
            --TutoBox:setBlankEvent(function()
            self:delayRunNextTuto(1.8,AsyncUI.action(function()
                --LG.GB.LockUINum = LG.GB.LockUINum + 1
                local _tile = self.tileManager:getTile(2,3)
                mzf:moveToTile(_tile ,AsyncUI.action(function()
                    EasyTouch.SetEnabled(true)
                    mzf:setMove(true);
                    self:switchFSMToState("none")
                    
                    local cfg = TutoConfig.instance():getCfgWithId(608)
                    TutoBox:ShowCfg(cfg);
                end, true, false))
            end, true, false))
        elseif mzf.x == 3 and mzf.y == 3 then
            
            local enemy_tile = self.tileManager:getTile(4,3)
            local enemy_pct = enemy_tile.current:getHPPercent()
            if enemy_pct == 100 then
                
                local cfg = TutoConfig.instance():getCfgWithId(610)
                TutoBox:ShowCfg(cfg);
            else

                self:startStage3AttackTuto3()
                
            end


        end
    end
end

function BattleScene:startStage3AttackTuto3()

    self:switchFSMToState("tutorial_waiting")

    
    EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage3_mzfattack_handler.el)
    EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage3_mzfattackend_handler.el)

    --self:resetTutoCollider()
    


    local cfg = TutoConfig.instance():getCfgWithId(611)
    TutoBox:ShowCfg(cfg);

    --self:delayRunNextTuto(1.8,function()
    LG.GB.LockUINum = LG.GB.LockUINum - 1
    TutoBox:setBlankEvent(AsyncUI.action(function()
        
        local enemy_tile = self.tileManager:getTile(5,2)
        self:onHeroClick({hero = enemy_tile.current})
        local cfg = TutoConfig.instance():getCfgWithId(612)
        TutoBox:ShowCfg(cfg);
        

        TutoBox:setBlankEvent(AsyncUI.action(function()
            LG.GB.LockUINum = LG.GB.LockUINum + 1
            self:startStage3AttackTuto4()
        end, true, false))
    end, true, false))

    --self:disableTutoCollider("tile:2_2")
    --LG.GB.LockUINum = LG.GB.LockUINum + 1
    
    --[[
    self.on_stage3_mzfattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart", handler(self, self.OnStage3AutoAttackGuildCmdStart))
    self.on_stage3_mzfattackend_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnStage3AutoAttackGuildCmdEnd))
    ]]

end

function BattleScene:startStage3AttackTuto4()
    --TutoBox:CloseAllTuto()
    self:switchFSMToState("none")
    local cfg = TutoConfig.instance():getCfgWithId(613)
    TutoBox:ShowCfg(cfg);

    
    self:disableAllTiles()
    self:enableTutoCollider("tile:0_2")
    self:enableTutoCollider("tile:1_2")
    self:enableTutoCollider("tile:2_2")
    self:enableTutoCollider("tile:3_2")
    self:enableTutoCollider("tile:4_2")
    self:enableTutoCollider("tile:5_2")
    --self:disableTutoCollider("tile:4_3")
    --self:disableTutoCollider("tile:4_1")
    self.on_stage3_zyattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart", handler(self, self.OnStage3ZYAutoAttackGuildCmdStart))
    self.on_stage3_zyattackend_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnStage3ZYAutoAttackGuildCmdEnd))
    
    table.insert(self.event_listners,self.on_stage3_zyattack_handler)
    table.insert(self.event_listners,self.on_stage3_zyattackend_handler)

end

function BattleScene:OnStage3ZYAutoAttackGuildCmdStart()
    TutoBox:CloseAllTuto()
end

function BattleScene:OnStage3ZYAutoAttackGuildCmdEnd()
    if #self.battleMsgs == 0 then
        local zy = self.battleLogic:getHeroWithId(2);
        if zy.x ~= 3 or zy.y ~= 2 then
            local cfg = TutoConfig.instance():getCfgWithId(614)
            TutoBox:ShowCfg(cfg);
            
            EasyTouch.SetEnabled(false)
            --TutoBox:setBlankEvent(function()
            self:delayRunNextTuto(1.8,AsyncUI.action(function()
                --LG.GB.LockUINum = LG.GB.LockUINum + 1
                local _tile = self.tileManager:getTile(2,2)
                zy:moveToTile(_tile ,AsyncUI.action(function()
                    EasyTouch.SetEnabled(true)
                    zy:setMove(true);
                    self:switchFSMToState("none")
                    local cfg = TutoConfig.instance():getCfgWithId(613)
                    TutoBox:ShowCfg(cfg);
                end, true, false))
            end, true, false))

        elseif zy.x == 3 and zy.y == 2 then

            local enemy_tile = self.tileManager:getTile(5,2)
            local enemy_pct = enemy_tile.current:getHPPercent()
            if enemy_pct == 100 then

                local cfg = TutoConfig.instance():getCfgWithId(615)
                TutoBox:ShowCfg(cfg);

            else
                
                --616

                local cfg = TutoConfig.instance():getCfgWithId(616)
                TutoBox:ShowCfg(cfg);
                --
                LG.GB.LockUINum = LG.GB.LockUINum - 1
                TutoBox:setBlankEvent(AsyncUI.action(function()
                    LG.GB.LockUINum = LG.GB.LockUINum + 1
                    TutoBox:CloseAllTuto()
                    self:sendNewRound()
                    --self.wait_stage3win = true
                    
                    --self.tuto_state = nil;
                    
                    EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage3_zyattack_handler.el)
                    EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage3_zyattackend_handler.el)

                    self.on_stage3_counterend_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnStage3CounterTutoEnd))
                    --[[

                    self.ts:FinishStep()
                    EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11082))
                    ]]

                end, true, false))

            end

        end

    end
end

function BattleScene:OnStage3CounterTutoEnd(msg)

    
    --EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage3_counterend_handler.el)

    --UnityEngine.Debug.Log(msg.bcmd)
    if msg.hero_id == 4 and msg.bcmd == "attack" then
        EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage3_counterend_handler.el)
        self:delayRunNextTuto(2.5 ,AsyncUI.action(function()
            
            LG.GB.LockUINum = LG.GB.LockUINum - 1

            self:onStage3AttackTutoEnd();

        end, true, false))
    end

end


function BattleScene:startStage1AutoAttackGuild()

    self.tuto_state = "no_aiguild";
    local cfg = TutoConfig.instance():getCfgWithId(603)
    TutoBox:ShowCfg(cfg);

    --tile:6_2
    --tile:8_2

    --local tile6_2 = GameObject.Find("tile:6_2").gameObject
    self:disableAllTiles()
    self:enableTutoCollider("tile:0_3")
    self:enableTutoCollider("tile:1_3")
    self:enableTutoCollider("tile:2_3")
    self:enableTutoCollider("tile:3_3")
    --self:disableTutoCollider("tile:6_2")
    LG.GB.LockUINum = LG.GB.LockUINum + 1

    self.on_stage1_mzfattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart", handler(self, self.OnStage1AutoAttackGuildCmdStart))
    self.on_stage1_mzfattackend_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnStage1AutoAttackGuildCmdEnd))
    
    table.insert(self.event_listners,self.on_stage1_mzfattack_handler)
    table.insert(self.event_listners,self.on_stage1_mzfattackend_handler)
    
    --self.tuto_disabledcolision

end

function BattleScene:OnStage1AutoAttackGuildCmdStart()

    TutoBox:CloseAllTuto()

end

function BattleScene:OnStage1AutoAttackGuildCmdEnd(msg)
    if #self.battleMsgs == 0 then
        local mzf = self.battleLogic:getHeroWithId(1);
        if mzf.x ~= 2 or mzf.y ~= 3 then
            
            local cfg = TutoConfig.instance():getCfgWithId(605)
            TutoBox:ShowCfg(cfg);
            --LG.GB.LockUINum = LG.GB.LockUINum - 1
            EasyTouch.SetEnabled(false)
            --TutoBox:setBlankEvent(function()
            self:delayRunNextTuto(1.8,AsyncUI.action(function()
                --LG.GB.LockUINum = LG.GB.LockUINum + 1
                local _tile = self.tileManager:getTile(1,3)
                mzf:moveToTile(_tile ,AsyncUI.action(function()
                    EasyTouch.SetEnabled(true)
                    mzf:setMove(true);
                    self:switchFSMToState("none")
                    local cfg = TutoConfig.instance():getCfgWithId(603)
                    TutoBox:ShowCfg(cfg);
                end, true, false))
            end, true, false))
        elseif mzf.x ==  1 and mzf.y == 3 then

        elseif mzf.x == 2 and mzf.y == 3 then

            
            local tile_enemy = self.tileManager:getTile(3,3)
            if tile_enemy.current == nil then

                self:OnStage1AutoAttackMzfEnd()

            else
                
                local cfg = TutoConfig.instance():getCfgWithId(604)
                TutoBox:ShowCfg(cfg);
            end

        else

            --[[local tile_enemy = self.tileManager:getTile(3,3)
            if tile_enemy.current ~= nil then
            end]]
        end
    else

    end

end

function BattleScene:OnStage1AutoAttackMzfEnd()

    local cfg = TutoConfig.instance():getCfgWithId(606)
    TutoBox:ShowCfg(cfg);

    self:resetTutoCollider();

    --[[self.on_stage1_mzfattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart", handler(self, self.OnStage1AutoAttackGuildCmdStart))
    self.on_stage1_mzfattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnStage1AutoAttackGuildCmdEnd))
    ]]
    EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage1_mzfattack_handler.el)
    EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage1_mzfattackend_handler.el)

    self.on_stage1_zyattack_handler = EventDispatcher.instance():addEvent("OnBattleCmdStart", handler(self, self.OnStage1AutoAttackGuildZYCmdStart))
    self.on_stage1_zyattackend_handler = EventDispatcher.instance():addEvent("OnBattleCmdEnd", handler(self, self.OnStage1AutoAttackGuildZYCmdEnd))


    table.insert(self.event_listners,self.on_stage1_zyattack_handler)
    table.insert(self.event_listners,self.on_stage1_zyattackend_handler)
end

function BattleScene:OnStage1AutoAttackGuildZYCmdStart()
    TutoBox:CloseAllTuto()
end

function BattleScene:OnStage1AutoAttackGuildZYCmdEnd()
    --607    

    if #self.battleMsgs == 0 then

        local _tile = self.tileManager:getTile(8,2)
        local zy = self.battleLogic:getHeroWithId(2);
        if _tile.current ~= nil and ( zy.x ~= 6 or zy.y ~= 2 )then
                    
            local cfg = TutoConfig.instance():getCfgWithId(607)
            TutoBox:ShowCfg(cfg);

            self:delayRunNextTuto(1.8,AsyncUI.action(function()

                zy:moveToTile( self.tileManager:getTile(6,2) , AsyncUI.action(function()
                    zy:setMove(true)
                    local cfg = TutoConfig.instance():getCfgWithId(606)
                    TutoBox:ShowCfg(cfg);

                end, true, false))

            end, true, false))
        else
            
            EventDispatcher.instance():removeEvent("OnBattleCmdStart", self.on_stage1_zyattack_handler.el)
            EventDispatcher.instance():removeEvent("OnBattleCmdEnd", self.on_stage1_zyattackend_handler.el)


            self.ts:FinishStep()
            EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11081))
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            self:onWin();
        end

    end
    
    --[[
    local zy = self.battleLogic:getHeroWithId(1);
    if mzf.x ~= 2 or mzf.y ~= 3 then
            
            local cfg = TutoConfig.instance():getCfgWithId(605)
            TutoBox:ShowCfg(cfg);
            --LG.GB.LockUINum = LG.GB.LockUINum - 1
            EasyTouch.SetEnabled(false)
            --TutoBox:setBlankEvent(function()
            self:delayRunNextTuto(1.8,function()
                --LG.GB.LockUINum = LG.GB.LockUINum + 1
                local _tile = self.tileManager:getTile(1,3)
                mzf:moveToTile(_tile ,function()
                    EasyTouch.SetEnabled(true)
                    mzf:setMove(true);
                    self:switchFSMToState("none")
                    local cfg = TutoConfig.instance():getCfgWithId(603)
                    TutoBox:ShowCfg(cfg);
                end)
            end)

    end
    ]]
end



function BattleScene:disableTutoCollider(_cname)
    --BoxCollider2D
    local collider_go = GameObject.Find(_cname).gameObject
    
    local cmpt = collider_go:GetComponent("BoxCollider2D")

    if cmpt ~= nil then
        Util.SetMonoState(cmpt,false)
        table.insert(self.tuto_disabledcolision,cmpt)
    end
end

function BattleScene:disableAllTiles()
    for i = 0, 8 do
        for j = 0, 4 do
            self:disableTutoCollider("tile:"..i.."_"..j)
        end

    end
end


function BattleScene:enableTutoCollider(_cname)

    local collider_go = GameObject.Find(_cname).gameObject
    
    local cmpt = collider_go:GetComponent("BoxCollider2D")

    if cmpt ~= nil then
        Util.SetMonoState(cmpt,true)
        --table.insert(self.tuto_disabledcolision,cmpt)
    end
end

function BattleScene:resetTutoCollider()
    for k, cmpt in pairs(self.tuto_disabledcolision) do
        Util.SetMonoState(cmpt,true)
    end
    self.tuto_disabledcolision = {}
end



function BattleScene:onTutoStage4Step1End()
    return AsyncUI.run(function()
    
    self:switchFSMToState("tutorial_waiting")


    AsyncUI.new(StoryScene, self.cvs_transform, "tutorial/StageTuto/stage-3", AsyncUI.action(function ()
        self.hpRoot.gameObject:SetActive(true)

            
        
        local hero_a = self.battleLogic.my_team[1] --木子菲
        local hero_b = self.battleLogic.my_team[2] --赵玥
        
        local current_a = hero_a:getMyTile()
        current_a:setCurrent(nil)

        local current_b = hero_b:getMyTile()
        current_b:setCurrent(nil)

        local tile_mzf = self.tileManager:getTile(3, 3)
        local tile_zy = self.tileManager:getTile(2, 2)

        tile_mzf.current = hero_a
        tile_zy.current = hero_b

        hero_b:resetXY(tile_zy.x,tile_zy.y,true);
        hero_a:resetXY(tile_mzf.x,tile_mzf.y,true);

        hero_a.view:preMoveToTile(hero_a:getMyTile() );
        hero_b.view:preMoveToTile(hero_b:getMyTile() );

        hero_a:setMove(true)
        hero_b:setMove(true)
        hero_a._isAttackTime = 1
        hero_b._isAttackTime = 1

        self.battleLogic.um_move = nil
        hero_a.un_attackable = nil
        hero_b.un_attackable = nil
        
        --k进场
        local new_heros = {}
        local new_hero_xy = {
            {x = 6,y=2, hp = 90 ,cfgid = 30001 },
            {x = 5,y=1, hp = 94,cfgid = 30001},
            {x = 4,y=3, hp = 170,cfgid = 30002},
            {x = 2,y=4, hp = 90,cfgid = 30001}}
        for k, xvv in pairs(new_hero_xy) do
            
            local hero_data = NpcConfig.instance():getHeroDataWithId( xvv.cfgid , 1 , nil , nil , nil )
            hero_data.isEnemy = true
            hero_data.hp = xvv.hp
            hero_data.x = xvv.x
            hero_data.y = xvv.y
            local khero = self.battleLogic:newHero(hero_data)
            table.insert(new_heros,khero)

            local _buff_cfg = BuffConfig.instance():getCfgWithId(5030)
            khero:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
        end
        
        

        self:onNewHeroAnim(AsyncUI.action(function()
        
            
            coroutine.start(
                AsyncUI.action(function()
                    -- body
                    coroutine.waitWhile(handler(self, self.waitUIDelegate))
                    self.ts:AddStepLua(
                        GetUITransTex(11085),
                        AsyncUI.action(function()
                            --self:playTutoStage1NextTargetDialog()
                            
                            self.battleLogic:newSkillCards(1, 20083)
                            self.battleLogic:newSkillCards(1, 20044)

                            self:delayRunNextTuto(1,AsyncUI.action(function()
                                
                                TutoInfoBoxNew:showByCfgArr({11,12},AsyncUI.action(function() --#6


                                    local cfg = TutoConfig.instance():getCfgWithId(3703)

                                    TutoBox:ShowCfg(cfg)
                                    
                                    self:simpleFSM({cmd = "tutorial_end"})
                                    self.tuto_state = "zy_bjsj"
                                    

                                    --[[]]
                                end, true, false))
                            end, true, false))
                        end, true, false)
                    )
                    
                    local grid = self.ts.gameObject.transform:Find("grid")
                    local childCount = grid.childCount
                    local grid_step = grid:GetChild(childCount - 1)
                    Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))
                end, true, false)
            )
        end, true, false),new_heros)

    end, true, false))
    self.hpRoot.gameObject:SetActive(false)


    end)
end

function BattleScene:onZyBJSJEnd()
    TutoBox:CloseAllTuto()
    self:delayRunNextTuto( 8 , AsyncUI.action(function()
        local cfg = TutoConfig.instance():getCfgWithId(3704)
        TutoBox:ShowCfg(cfg)
        self:switchFSMToState("none")
        self.tuto_state = "stage1dragemzfskillult"
        --self:onPJEnd()
    end, true, false))
    
end


function BattleScene:onPJEnd()
    TutoBox:CloseAllTuto()
    self.ts:FinishStep()
    EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11086))
    self:delayRunNextTuto( 9.5 , AsyncUI.action(function()
        self:onWin();
        --3705
        --[[
        local new_heros = {}
        local new_hero_xy = {
            {x = 4,y=2, hp = 40,cfgid = 30001},
            {x = 4,y=1, hp = 45,cfgid = 30001},
            {x = 4,y=3, hp = 70,cfgid = 30001},
            {x = 4,y=4, hp = 40,cfgid = 30001}}
        for k, xvv in pairs(new_hero_xy) do
            
            local hero_data = NpcConfig.instance():getHeroDataWithId( xvv.cfgid , 1 , nil , nil , nil )
            hero_data.isEnemy = true
            hero_data.hp = xvv.hp
            hero_data.x = xvv.x
            hero_data.y = xvv.y
            local khero = self.battleLogic:newHero(hero_data)
            table.insert(new_heros,khero)

            local _buff_cfg = BuffConfig.instance():getCfgWithId(5030)
            khero:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
        end
        
        self:onNewHeroAnim(function()

            coroutine.start(
                function()
                    -- body
                    coroutine.waitWhile(handler(self, self.waitUIDelegate))
                    self.battleLogic:newSkillCards(1, 20083)
                    self.battleLogic:newSkillCards(1, 20044)

                    local cfg = TutoConfig.instance():getCfgWithId(3705)
                    TutoBox:ShowCfg(cfg)
                    
                    self.tuto_state = nil
                    self:switchFSMToState("tutorial")
                    TutoBox:setBlankEvent(function()
                        TutoBox:CloseAllTuto()
                        self.isPostResult = false --onwin 回调
                        self:switchFSMToState("none")
                    end)
                    --self:switchFSMToState("none")
                    --self.tuto_state = nil
                end)
        end,new_heros)
            
        ]]
    end, true, false))
end

function BattleScene:onStage3AttackTutoEnd()
    --ontutostage3step1end
    --table.insert(self.event_listners, EventDispatcher.instance():addEvent("ontutostage3step1end", handler(self, self.onStage3AttackTutoEnd)))
    --等候教程
    
    self.ts:FinishStep()

    self:switchFSMToState("tutorial_waiting")
    
    --switchHeroTile( hero_a , hero_b )

    local hero_a = self.battleLogic.my_team[1] --木子菲
    local hero_b = self.battleLogic.my_team[2] --赵玥
    
    local current_a = hero_a:getMyTile()
    current_a:setCurrent(nil)

    local current_b = hero_b:getMyTile()
    current_b:setCurrent(nil)

    local tile_mzf = self.tileManager:getTile(3, 2)
    local tile_zy = self.tileManager:getTile(2, 2)

    tile_mzf.current = hero_a
    tile_zy.current = hero_b

    hero_b:resetXY(tile_zy.x,tile_zy.y,true);
    hero_a:resetXY(tile_mzf.x,tile_mzf.y,true);

    hero_a.view:preMoveToTile(hero_a:getMyTile() );
    hero_b.view:preMoveToTile(hero_b:getMyTile() );

    hero_a:setMove(true)
    hero_b:setMove(true)
    hero_a._isAttackTime = 1
    hero_b._isAttackTime = 1

    --k进场
    local new_heros = {}
    local new_hero_xy = {
        --{x = 4,y=2 , hp = 115},
        {x = 5,y=2, hp = 115},
        {x = 6,y=2, hp = 205},
        {x = 6,y=3, hp = 30},
        {x = 7,y=3, hp = 30},
        {x = 8,y=3, hp = 30},
        {x = 8,y=2, hp = 95},
        {x = 8,y=1, hp = 30},
        {x = 7,y=1, hp = 30},
        {x = 6,y=1, hp = 30}}
    for k, xvv in pairs(new_hero_xy) do
        
        local hero_data = NpcConfig.instance():getHeroDataWithId( 30001 , 1 , nil , nil , nil )
        hero_data.isEnemy = true
        hero_data.hp = xvv.hp
        hero_data.x = xvv.x
        hero_data.y = xvv.y
        local khero = self.battleLogic:newHero(hero_data)
        table.insert(new_heros,khero)
    end
    
    

    self:onNewHeroAnim(AsyncUI.action(function()
    
        
        coroutine.start(
            AsyncUI.action(function()
                -- body
                coroutine.waitWhile(handler(self, self.waitUIDelegate))
                self.ts:AddStepLua(
                    GetUITransTex(11083),
                    AsyncUI.action(function()
                        --self:playTutoStage1NextTargetDialog()

                        local childCount = self.ts.gameObject.transform.childCount


                        
                        self.battleLogic:newSkillCards(1, 20082)
                        self.battleLogic:newSkillCards(1, 20096)
                        self.battleLogic:newSkillCards(1, 20046)
                        
                        self:delayRunNextTuto( 1.5 , AsyncUI.action(function()
                            TutoInfoBoxNew:showByCfgArr({6,7},AsyncUI.action(function()  --#4
                                
                                local cfg = TutoConfig.instance():getCfgWithId(37)
                                TutoBox:ShowCfg(cfg)
                                self:resetTutoCollider()
                                self:simpleFSM({cmd = "tutorial_waiting_end"})

                                local skills_go = GameObject.Find("Battle(Clone)/CVS/Skills")

                                local skill1 = skills_go.transform:GetChild(1)
                                local skill2 = skills_go.transform:GetChild(2)

                                self.disable_skills = {skill1,skill2}

                                self.disable_skills_jbtns = {}
                                for dk, dv in pairs(self.disable_skills) do
                                    local jb = dv:GetChild(0).gameObject:GetComponent("JButton")
                                    jb:TutoDisable()
                                    
                                    table.insert(self.disable_skills_jbtns,jb)
                                end




                                UnityEngine.Debug.Log(skills_go.gameObject.name)

                            end, true, false))
                        end, true, false))
                        
                        
                        
                    end, true, false)
                )
                local grid = self.ts.gameObject.transform:Find("grid")
                local childCount = grid.childCount
                local grid_step = grid:GetChild(childCount - 1)
                Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))
            end, true, false)
        )
    end, true, false),new_heros)


end


function BattleScene:onGuantongjianTutoEnd()
    if self.battleLogic.is20093End then
        return
    end
    
    --TutoInfoBoxNew:showByCfgId(1,function() --#1
    self:delayRunNextTuto( 0.5 , AsyncUI.action(function()
        --TutoInfoBoxNew:showByCfgArr({8,9},function ()
        --TutoInfoBoxNew:showByCfgId(1,function() --#1

            
    
            local cfg = TutoConfig.instance():getCfgWithId(3701)
            TutoBox:ShowCfg(cfg)

            --stage1dragemzfskill2

            self.disable_skills_jbtns[1]:TutoEnable()
            --self.battleLogic:newSkillCards(1, 20096)
            self.battleLogic:resetCost()
            self:simpleFSM({cmd = "tutorial_end"})
            self.tuto_state = "tuto_stage1dragemzfskill1" --放木子菲技能
        --end)
    end, true, false))
    
    
    
    --[[
    EasyTouch.SetEnabled(false)
    TutoBox:ShowMovie( 
        cfg,
        function()
            EasyTouch.SetEnabled(true)
            local cfg1 = TutoConfig.instance():getCfgWithId(39)
            TutoBox:ShowCfg(cfg1)
            self:simpleFSM({cmd = "tutorial_waiting_end"})
        end
    )]]
    
end

function BattleScene:onTutoJytjEnd()
    --on_tuto_jytj_end

    --self:simpleFSM({cmd = "tutorial_end"})

    TutoBox:CloseAllTuto()

    self:delayRunNextTuto( 3 , AsyncUI.action(function()
        
        --self.ts:FinishStep()
        --EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(11083))

        self.disable_skills_jbtns[2]:TutoEnable()
        self:switchFSMToState("none")

        self.tuto_state = "stage1dragemzfskill2"


        
        local cfg = TutoConfig.instance():getCfgWithId(6203)
        TutoBox:ShowCfg(cfg);
        
        --[[
        TutoBox:setBlankEvent(function()
            self.tuto_state = nil
            self:simpleFSM({cmd = "tutorial_end"})
            self.battleLogic:newSkillCards(1, 20082)
            self.battleLogic:newSkillCards(1, 20096)
            self.battleLogic:addCost(3)
            self.isPostResult = false
            TutoBox:CloseAllTuto()

        end)
        ]]

    end, true, false))
end

function BattleScene:onTutoLxdjEnd()
    --onStage1SkillCard1ReleaseEnd
    TutoBox:CloseAllTuto()

    --onWin()

    self:delayRunNextTuto( 3.5 , AsyncUI.action(function()
        self:onWin()
    end, true, false))
end

function BattleScene:playTutoStage2Attack()
    local cfg = TutoConfig.instance():getCfgWithId(32)
    TutoBox:ShowCfg(cfg)
    self:simpleFSM({cmd = "tutorial_waiting_end"})
end

function BattleScene:playTutoMove()
    return AsyncUI.run(function()
    -- body
    EasyTouch.SetEnabled(false)
    local tuto_step = self.cvsGO.transform:Find("TutoStep").gameObject
    local ts = tuto_step:GetComponent("TutoStep")
    ts:Init()
    tuto_step:SetActive(true)
    self.ts = ts

    --[[

    ]]
    

    local org_point = self.winPoint2.position
    self.winPoint2.position = Vector3(10000, 0, 0)
    AsyncUI.new(StoryScene, self.cvs_transform, "tutorial/StageTuto/stage-1", AsyncUI.action(function ()
        self.hpRoot.gameObject:SetActive(true)
        self.winPoint2.position = org_point

        
        ts:AddStepLua(
            GetUITransTex(10538),
            AsyncUI.action(function()
                TutoInfoBoxNew:showByCfgId(1,AsyncUI.action(function() --#1
                -- TutoInfoBoxNew:showByCfgArr({1,2},function()
                    local childCount = self.ts.gameObject.transform.childCount

                    local cfg = TutoConfig.instance():getCfgWithId(601)
                    TutoBox:ShowCfg(cfg);

                    TutoBox:setBlankEvent(AsyncUI.action(function()
                        EasyTouch.SetEnabled(true)
                        local cfg_move = TutoConfig.instance():getCfgWithId(6)
                        TutoBox:ShowBox(cfg_move)
                        self:simpleFSM({cmd = "tutorial_waiting_end"})
                    end, true, false))
                end, true, false))
            end, true, false)
        )
        local grid = self.ts.gameObject.transform:Find("grid")
        local childCount = grid.childCount
        local grid_step = grid:GetChild(childCount - 1)
        Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))
        --[[
        TutoBox:setBlankEvent(function()
            TutoInfoBoxNew:showByCfgId(1,function() --#1
                EasyTouch.SetEnabled(true)
                local cfg_move = TutoConfig.instance():getCfgWithId(6)
                TutoBox:ShowBox(cfg_move)
                self:simpleFSM({cmd = "tutorial_waiting_end"})
            end)
        end)
        ]]
    end, true, false))
    self.hpRoot.gameObject:SetActive(false)
    --[[
    local cfg_auto = TutoConfig.instance():getCfgWithId(602)
    TutoBox:ShowCfg(cfg_auto);
    self:delayRunNextTuto( 1.5 , function()
        TutoBox:CloseAllTuto()
        
    end)
    ]]

    end)
end

function BattleScene:playTutoAfterMoveTarget()

    self.ts:AddStepLua(
        GetUITransTex(10539),
        AsyncUI.action(function()
            self:playTutoStage1NextTargetDialog()
        end, true, false)
    )
    
    local grid = self.ts.gameObject.transform:Find("grid")
    local childCount = grid.childCount
    local grid_step = grid:GetChild(childCount - 1)
    Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))
end
function BattleScene:playTutoStage1NextTargetDialog()
    --[[
    local storyConroller =
        StoryControllerLayer:New(
        self.cvs_transform,
        function()
            --print("on story end")
        end,
        function()
            --print("on all story end")
            self:SetBGM()
        end
    )
    local cfg = TutoConfig.instance():getCfgWithId(11)
    storyConroller:PlayStory(
        tonumber(cfg.var),
        function()
            self:playTutoStage1AttackGIF()
        end
    )]]
    self:playTutoStage1AttackGIF()
end

function BattleScene:playTutoStage1AttackGIF()
    
    -- TutoInfoBoxNew:showByCfgId(3,function()  --#2
    TutoInfoBoxNew:showByCfgId(2,AsyncUI.action(function()
        self:playTutoStage1AttackCFG()
    end, true, false))
    --[[
    local cfg = TutoConfig.instance():getCfgWithId(12)
    TutoBox:ShowMovie(
        cfg,
        function()
            self:playTutoStage1AttackCFG()
        end
    )]]
end

function BattleScene:playTutoStage1AttackCFG()
    local cfg = TutoConfig.instance():getCfgWithId(13)
    TutoBox:ShowCfg(cfg)
    self:simpleFSM({cmd = "tutorial_waiting_end"})
end

function BattleScene:playTutoAttack()
    local cfg = TutoConfig.instance():getCfgWithId(4)
    TutoBox:show(true)
    TutoBox:showFinger(cfg)
end

function BattleScene:onStage1AttackEnd()
    --
    self.ts:FinishStep()

    EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(10540))

    --[[local zy = self.battleLogic:getHeroWithId(2)

    local zytile = self.tileManager:getTile(5,2)

    zy:moveToTile(zytile ,function()
        zy:setMove(true)

        ]]
        local cfg = TutoConfig.instance():getCfgWithId(15)
        TutoBox:ShowCfg(cfg)
    
        self:simpleFSM({cmd = "tutorial_waiting_end"})
    --end)
end

function BattleScene:onStage1AttackLastEnd()
    -- body
    self.ts:FinishStep()

    EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(10541))

    self:simpleFSM({cmd = "tutorial_waiting_end"})
    self:onWin()
end

function BattleScene:onTutoMoveEnd()
    --移除移动目标
    self.winPoint.position = Vector3(10000, 0, 0)
    self.winPoint2.position = Vector3(10000, 0, 0)
    self.ts:FinishStep()
    EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(10542))
    self:ShowSkip(true)


    --local cfg = TutoConfig.instance():getCfgWithId(9)
    --TutoBox:ShowCfg(cfg,self.skipBtn.gameObject)
    
    self:simpleFSM({cmd = "tutorial_waiting_end"})
    --onTutorialSkipClick
    self:delayRunNextTuto( 0.5 , AsyncUI.action(function()
        self:onTutorialSkipClick()
    end, true, false))
end

function BattleScene:onTutoAttackEnd()
    local cfg = TutoConfig.instance():getCfgWithId(33)

    EasyTouch.SetEnabled(false)
    TutoBox:ShowMovie(
        cfg,
        AsyncUI.action(function()
            self:ShowSkip(true)
            EasyTouch.SetEnabled(true)
            local cfg_end = TutoConfig.instance():getCfgWithId(35)
            TutoBox:ShowCfg(cfg_end)

            self:simpleFSM({cmd = "tutorial_waiting_end"})
        end, true, false)
    )


end

function BattleScene:checkGuantongjianTuto()
    if not self.isTuto then
        return
    end

    local skv = nil
    for k, v in pairs(self.skills_list) do
        if v.skill_card.cfg.id == 20082 then --贯通箭
            skv = v
            break
        end
    end
    
end

function BattleScene:onSanshejianTutoEnd()
    --22
    self.ts:FinishStep()
    EventDispatcher.instance():dispatchEvent("show_finish", GetUITransTex(10543))
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    self.ts:AddStepLua(
        GetUITransTex(10544),
        AsyncUI.action(function()
            local cfg = TutoConfig.instance():getCfgWithId(22)
            TutoBox:ShowCfg(cfg)
            LG.GB.LockUINum = LG.GB.LockUINum - 1
            self:simpleFSM({cmd = "tutorial_waiting_end"})
        end, true, false)
    )
    
    local grid = self.ts.gameObject.transform:Find("grid")
    local childCount = grid.childCount
    local grid_step = grid:GetChild(childCount - 1)
    Util.FixAnimationFrame(grid_step.gameObject:GetComponent("Animator"))
end

function BattleScene:onBiaojishejiTutoEnd()
    return AsyncUI.run(function()
    --onBiaojishejiTutoEnd

    local storyConroller =
        AsyncUI.new(StoryControllerLayer, self.cvs_transform, AsyncUI.action(function()
            --print("on story end")
        end, true, false), AsyncUI.action(function()
            --print("on all story end")
            self:SetBGM()
        end, true, false))

    local cfg = TutoConfig.instance():getCfgWithId(40)

    EasyTouch.SetEnabled(false)

    storyConroller:PlayStory(
        tonumber(cfg.var),
        AsyncUI.action(function()
            EasyTouch.SetEnabled(true)
            --self:playTutoMove()
            self:onTutoStage2End()
        end, true, false)
    )

    end)
end

function BattleScene:SetBGM()
    if self.BGM ~= nil then
        -- LG.GB.ChangeBGM(self.BGM)
        SoundUtil.instance():playBGM(self.BGM)
    end
end

function BattleScene:onTutoStage2End()
    local bh = self.battleLogic:getHeroWithId(1)

    local bhv = bh.view
    bhv.spin_anim.state:SetAnimation(0, "victory", true)

    coroutine.start(
        AsyncUI.action(function()
            -- body
            if not AsyncUI.wait(0.5) then return end
            self:simpleFSM({cmd = "tutorial_waiting_end"})
            self:onWin()
        end, true, false), self.transform
    )
end
--[[
function BattleScene:onGuantongjianTutoEnd()
    if self.battleLogic.is20093End then
        return
    end

    local cfg = TutoConfig.instance():getCfgWithId(38)

    EasyTouch.SetEnabled(false)
    TutoBox:ShowMovie(
        cfg,
        function()
            EasyTouch.SetEnabled(true)
            local cfg1 = TutoConfig.instance():getCfgWithId(39)
            TutoBox:ShowCfg(cfg1)
            self:simpleFSM({cmd = "tutorial_waiting_end"})
        end
    )
end
]]
function BattleScene:tutoNextRound()
    self:ShowSkip(true)

    local cfg = TutoConfig.instance():getCfgWithId(9)

    TutoBox:show(true)
    TutoBox:showFinger(cfg)
    TutoBox:showButton(false)
end

function BattleScene:CritCamera()
    -- if LG.GB.Instance.LockShakeAndFps then
    --     return
    -- end

    self:CritiCamera(0.1, 0.9)
    self.go_baoji:SetActive(false)
    self.go_baoji:SetActive(true)
end

-- 聚焦摄像头
function BattleScene:CritiCamera(time, per)
    if per == nil then
        per = 0.9
    end

    self:ClearCritiCamera()

    local tw = nil

    local csize = self.BGCam.fieldOfView
    local size = csize
    tw =
        self.BGCam:DOFieldOfView(size * per, time / 4.0 * 1.0):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                local tw2 = self.BGCam:DOFieldOfView(Cam3DFieldOfView, time / 4.0 * 3.0)
                table.insert(self.critiTws, tw2)
            end, true, false)
        )
    )
    table.insert(self.critiTws, tw)

    local csize2 = self.UICam.orthographicSize
    local size2 = csize2
    tw =
        self.UICam:DOOrthoSize(size2 * per, time / 4.0 * 1.0):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                local tw2 = self.UICam:DOOrthoSize(5, time / 4.0 * 3.0) 
                table.insert(self.critiTws, tw2)
            end, true, false)
        )
    )
    table.insert(self.critiTws, tw)
end

function BattleScene:ClearCritiCamera()
    for i, v in ipairs(self.critiTws) do
        v:Kill()
    end

    table.Clear(self.critiTws)
end

function BattleScene:onFillCostClick()
    --self.battleLogic:resetCost()
    self:sendToBattle({bcmd = "debug_resetcost"})
end

function BattleScene:onSkillLongPressDown(heroid, sid, isFinal, isCom, skillid, skinid , skillcardview)

    if skillcardview ~= nil and skillcardview.isEnemyCard then
        return
    end
    local pms = {
        heroName = UnitConfig.instance():getUnitNameWithId(heroid),
        isFinal = isFinal,
        isCom = isCom,
        skillid = skillid,
        sid = sid,
        skinid = skinid,
        heroid = heroid
    }

    self.SkillInfo:Show(Vector3(-69, 19, 0), pms)

end

function BattleScene:onSkillLongPressUp()
    self.SkillInfo:hideSelf()
end

function BattleScene:OnGetRoomFaild()
    -- print("on room faild!!!!!!!!!!!!!!!!!")
    -- LG.GB.Instance:ReloadMain();
    SwitchToScene("MainScene")
end

function BattleScene:CheckWinPoint()
    self.winPoint.position = Vector3(10000, 0, 0)
    self.winPoint2.position = Vector3(10000, 0, 0)

    local cneed = nil
    --教学第一关
    if self.tuto_stage == 1 then
        cneed = "V2EQ|4|2"
    else
        local cnd1 = StageCondConfig.instance():getCfgWithID(self.battleLogic.win_cond)
        if cnd1 == nil then
            return
        end

        cneed = cnd1.cneed
    end
    local arr = string.split(cneed, "|")
    if arr[1] == "V2EQ" then
        local _x = tonumber(arr[2])
        local _y = tonumber(arr[3])

        self.winPoint.position = self.tileManager:getTile(_x, _y):getView():getPosition()
        self.winPoint2.position = self.tileManager:getUnitPosWithXY(_x, _y) + Vector3(0, 0.7, 0)
    end
end

function BattleScene:ShowTrrainInfo()
    if self.battleLogic.weather_cfg ~= nil then
        self.terrainInfoBox:ShowContent(self.battleLogic.weather_cfg)
    end
end

function BattleScene:ShowNewTrrainInfo()
    -- local terrains = nil
    -- if LG.LocalInfoMgr.Info.Guidedesces ~= nil then
    --     terrains = LG.LocalInfoMgr.Info.Guidedesces
    -- end

    local stageID = self.battleLogic.stageID
    local stage = StageConfig.instance():getCfgWithId(stageID)
    if stage ~= nil and stage.guidedesc_id ~= nil then
        local gjo = GuideDescConfig.instance():getCfgWithId(stage.guidedesc_id)
        self.terrainInfoBox:ShowContent(gjo, handler(self, self.ShowNewEnemy))
    else
        self:ShowNewEnemy()
    end

    -- LG.LocalInfoMgr.Info.Guidedesces = terrains
    -- LG.LocalInfoMgr.Save()
end

function BattleScene:blurUI(b, oneFrame)
    if oneFrame == nil then
        oneFrame = false
    end
    self.UIBlur.enabled = b
    EasyTouch.SetEnabled(not b)
    self.UIBlur.captureOneFrame = oneFrame
end

function BattleScene:ShowNewEnemy()
    return AsyncUI.run(function()
    local stageID = self.battleLogic.stageID
    local stage = StageConfig.instance():getCfgWithId(stageID)
    if stage ~= nil and stage.new_npc_warning ~= nil then
        AsyncUI.new(NewEnemyWarning, self.popCvs, stage.new_npc_warning, NOP, handler(self, self.blurUI))
    end

    end)
end

function BattleScene:OnRefreshBossHP()
    --[[
    self.bossHpSlider = self.BossObjs.transform:Find("hpSlider"):GetComponent("Slider")
    self.bossHpNum = self.BossObjs.transform:Find("hpNum"):GetComponent("Text")
    self.damageWindow = self.BossObjs.transform:Find("damageWindow").gameObject
    self.toBossDamage = self.damageWindow.transform:Find("num"):GetComponent("Text")

    
    self.isBoss = pms.is_boss or false
    self.boss_id = pms.boss_id or 0
    self.boss_reduce_hp = 0
    self.max_boss_hp = pms.max_boss_hp or 0

    ]]

    local leftHp=self.battleLogic.boss_hero.hp;
    if leftHp<0 then
        leftHp=0;
    end

    self.bossHpSlider.value = leftHp/(self.battleLogic.max_boss_hp*1.0)
    self.bossHpNum.text = math.ceil(leftHp ).."/"..self.battleLogic.max_boss_hp;
    self.toBossDamage.text = math.abs(self.battleLogic.boss_reduce_hp)..""

end

function BattleScene:delayRunNextTuto( _sec , next_func)
    -- body
    LG.GB.LockUINum = LG.GB.LockUINum + 1
    coroutine.start(AsyncUI.action(function ()
        if not AsyncUI.wait(_sec) then return end;
        LG.GB.LockUINum = LG.GB.LockUINum - 1

        next_func();
    end, true, false), self.transform);--锁定UI1秒钟

end

function BattleScene:refreshStatistic()
    local round = self.battleLogic.round
    local totalDamage = self.battleLogic.totalDamage
    local oneTurnDamage = self.battleLogic.oneTurnDamage
    local averageDamage =totalDamage / (math.ceil(round / 2))
    self.txtAverageDamage.text = GetUITransTex(10759) .. ": " .. averageDamage
    self.txtTotalDamage.text = GetUITransTex(10758) .. ": " .. totalDamage
    self.txtOneTrunDamage.text = GetUITransTex(10757) .. ": " .. oneTurnDamage
end

function BattleScene:onRefreshRecord(tr, id)
    local sri = StatisticRecordItem:New(tr, self.recorder[id])
end


AsyncUI.install(BattleScene, "Scenes.BattleScene", 1, true)
return BattleScene

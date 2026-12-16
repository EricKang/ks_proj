local GameConfig = {
    -- BG_API_ADDRESS = "http://47.245.28.252:90/index.php/Index/Api",--国外后台管理
    --BG_API_ADDRESS = "http://43.128.7.162:81/index.php/Index/Api",--网红后台管理
    --BG_API_ADDRESS = "http://43.128.7.162:8080/index.php/Index/Api",
    BG_API_ADDRESS = "http://121.199.60.158:82//index.php/Index/Api",--国内后台管理
	common_url = "http://118.25.78.137:22333",
    SOCKET_ADDRESS = "ws://localhost:1700",
    API_ADDRESS = "http://localhost:6004/index.php/Api/"
}


 --GameConfig.channel = "CnAndroidRelease" --开发渠道
--GameConfig.channel = "dev" --开发渠道
-- GameConfig.channel = "CnIOSRelease"
-- GameConfig.channel = "jp" --jp渠道
-- GameConfig.channel = "EN_IOS"
GameConfig.channel = "EN"
--GameConfig.channel = "EN_WH"

GameConfig.pveAuto = false

 


GameConfig.OP = {
	Ping = 0,
	Reg = 1,
	SMSReq = 2,
    Login = 3,
    ResDownload = 4,
	NoticeFet = 5,

	ResetName = 50,
    Tuto = 51,
    SaveTeam = 52,
    Gacha = 53,
    WannaBattle = 54,
    ProcessMail = 55,
    ProcessItem = 56,
    ProcessHero = 57,
    ProcessDress = 58,
    ProcessQuest = 59,
    PullBattleResult = 60,
    PullMails = 61,
    PullRank = 62,
    ProcessTower = 63,
    ProcessCDKey = 64,
    ProcessSetting = 65,
    ProcessActivity = 66,
    ProcessFriend = 67,
    ProcessShop = 68,
    ProcessQuestionnaire = 69,
    ProcessFeedback = 70,
    ProcessServer = 71,

    PvpRequest = 111    ,

	BattleStart = 100,
    BattleReady = 101,
    BattleContinue = 102,
    BattleReq = 103,
    BattleResp = 104,
    CancelMatch = 105,
    ReBattle = 106,
    Surrender = 107,
    FinishTutoBattle = 108,
    PveBattleStart = 109,

    Cheat =  200,
    ReloadConf =  201,
    GenMailTemplate =  202,

    keyTest = 210,
    save_record = 78,

    PVPCancelMatch = 113,
    PVPFriendMatch = 114,
    PVPFriendMatchCancel = 115,
    PVPFriendMatchAccept = 116
}

GameConfig.API = {
    saveRecordApi = "saveBattleRecord",
    getRecordApi = "getBattleRecord"
}

-- Local Docker development; packaged clients retain their channel configuration.
if UnityEngine.Application.isEditor then
    GameConfig.BG_API_ADDRESS = "http://127.0.0.1:18082/index.php/Index/Api"
    GameConfig.API_ADDRESS = "http://127.0.0.1:18081/index.php/Api/"
    GameConfig.SOCKET_ADDRESS = "127.0.0.1:18000"
end
return GameConfig;
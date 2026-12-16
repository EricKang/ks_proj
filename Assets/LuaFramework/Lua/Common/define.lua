CtrlNames = {
    Prompt = "PromptCtrl",
    Message = "MessageCtrl"
}

PanelNames = {
    "PromptPanel",
    "MessagePanel"
}

--协议类型--
ProtocalType = {
    BINARY = 0,
    PB_LUA = 1,
    PBC = 2,
    SPROTO = 3
}

QuestType = {
    None = 0,
    Main = 1,
    Achieve = 2,
    Daily = 3,
    Weekly = 4,
    Event = 5,
    Extra = 6,
    Head = 7,
    Title = 8,
    Season = 9
}

HuodongType = {
    None = 0,
    Pintu = "Pintu",
    MonthCard = "MonthCard",
    Fund = "Fund",
    FestivalBuy = "FestivalBuy",
    ActivityBuy = "ActivityBuy",
    Investigate = "Investigate"
}

ItemType = {
    ItemNone = 0,
    YXB = 1,
    Rmb = 2,
    Suipian = 3,
    Tili = 4,
    BaoXiang = 5,
    ItemHero = 6,
    ItemDress = 7,
    HeroExpShui = 8,
    Cailiao = 9,
    Towerb = 10,
    HeroHexin = 11,
    HeroQb = 12,
    TyStarHexin = 13,
    TyHeroHexin = 14,
    DressRefresh = 15,
    TeamExp = 16,
    DyHeroSuipian = 19,
    Skin = 20,
    LoveGift = 21,
    MoonCard = 22,
    Fund = 23,
    JibanExp = 24,
    ExchangeTicket = 25,
    ItemMingwen = 26,
    AddXxlstep = 27,
    -- 头像 头像框 称号
    MiscItem = 28,
    --扭蛋打折
    Dazhe = 29
}

--战斗场景需要使用
TileColor = {
    Ally = Color32(0, 122, 255, 127),
    SkillRng = Color32(0, 125, 253, 30),
    SkillCanSelect = Color32(0, 125, 253, 255),
    Yueshu = Color32(0, 221, 255, 200),
    SkillCanWork = Color32(255, 190, 0, 100),
    SkillCanWork2 = Color32(255, 190, 0, 40),
    SkillCanWork3 = Color32(0, 0, 255, 255),
    CanMove = Color32(0, 122, 255, 255),
    None = Color32(0, 0, 0, 30),
    Atk = Color32(255, 11, 0, 80),
    TileEnemy = Color.red,
    Invisible = Color(0, 0, 0, 0)
}
--地板标记
TileMark = {
    None = 0,
    --可移动到，也可攻击到
    CanMove = 1,
    --只能攻击到
    CanAtk = 2,
    --站着友军
    Ally = 3,
    --站着敌军
    Enemy = 4,
    SkillOtherDir = 5,
    SkillCurrentDir = 6,
    SkillCanSelect = 7,
    --技能可于此生效
    SkillCanWork = 8,
    --技能可于此生效 但是没有效目标
    SkillCanWork2 = 9,
    Self = 10
}

UnityEngineEnum = {
    
}

BattleType = {
    Tuto = 0,
    Main = 1,
    Tower = 2,
    Jinbi = 3,
    Jingyan = 4,
    Daoju = 5,
    Qingbao = 6,
    Haogan = 7,
    PVP = 100,
    NONE = 101
}

GoalType = {
    None = 0,
    ClearTuto = 1,
    ClearDesStage = 2,
    ClearChapter = 3,
    FullTeam = 4, --队伍满编
    TeamLv = 5,
    HeroStarUPCount = 6,
    Gacha1Count = 7,
    Gacha10Count = 8,
    EatJY = 9,
    --使用经验卡数量
    PVPCount = 10,
    PVPWinCount = 11,
    ClearDailyCount1 = 12,
    GachaRare5Count = 200,
    GachaDressCount = 201,
    CLoginDays = 202,
    HeroCount = 203,
    HeroStarCount = 204,
    HeroLvCount = 205,
    DressCount = 206,
    DressStarCount = 207,
    DressLvCount = 208,
    FullTeamHeroLv = 209,
    FullTeamHeroStar = 210,
    FullTeamDressLv = 211,
    TeamContainHeros = 212,
    DoMainQuestCount = 213,
    DoDailyQuestCount = 214,
    DoEventQuestCount = 215,
    ClearStageCount = 216,
    OnlineTime = 217,
    OneTurnUseCardCount = 218,
    OneTurnKillCount = 219,
    OneSkillDamge = 220,
    OneHeroAtk = 221,
    OneBattleCostMP = 222,
    LifeCostMP = 223,
    OneBattleKill = 224,
    LifeKill = 225,
    OneBattleEatBall = 226,
    OneBattleEatBallType = 227,
    LifeEatBall = 228,
    OnlineReward = 229,
    HeroSlvCount = 230, --解锁技能技能等级大于X的角色N个
    MaxTowerLv = 231, --爬塔层数大于等于
    HeroHechengCount = 232, --角色碎片合成角色次数
    DressLvUPCount = 233, --礼装升级次数
    TiliCost = 234, --生涯体力消耗
    ClearSpecStageType = 235, --指定类型关卡通关N
    GalleryCount = 236, --图鉴收集了N个
    GainSpecHero = 237, --获得指定角色N个
    GainSpecVarQuestReward = 238, --获取指定var的任务奖励
    MaxHeroLv = 239, --玩家拥有的最大角色等级
    MaxDressLv = 240, --玩家拥有的最大礼装等级
    ConsecutiveLoginDays = 241, --连续登陆天数
    SpecShopBuyCount = 242, --购买指定商城商品次数
    PVPLoseCount = 243,
    SpecHeroStarUP = 244,
    SpecHeroSoloSpecStage = 245,
    ClearSpecStageCond2 = 246,
    FriendCount = 247,
    SpecHeroWinCount = 248,
    SpecHeroSoloCount = 249,
    SpecJibanExp = 250,
    TotalJinbiGain = 251,
    GainSpecHeroGroup = 252,
    PintuReward = 253,
    GainSpecTagHDReward = 254,
    HeroUltLvCnt = 255,
    PVPRank = 256,
    JiJin = 257,
    --基金
    ShouChong = 258,
    --首冲
    MonthCardDaily = 259, -- 月卡每日   259
    ActivityBuy = 260, -- 君临福利   260
    FestivalBuy = 261, -- 活动购买   261
    UseSpecItem = 262, -- 使用指定道具
    DiamondFirst = 263 -- 钻石初次购买 263
}
--global variable
MaxHeroStar = 6
MaxDressStar = 6
-- RescueUnlock = 1
MaxEventHeroItemNum = 10
MaxHeroItemNum = 10
MaxDressItemNum = 100
GlobalBattleType = BattleType.NONE

RUNNING_SCENE = nil --当前的场景
SECOND_LAYER_OPEN = false

--desc:技能显示范围类型

--左右横线
skillType1 = {0}
--上下左右
skillType2 = {16, 22, 29, 34}
--全屏符合条件的目标,对自身放的技能
skillType3 = {2, 13}
--范围
skillType4 = {1, 5, 12, 17, 21, 23, 25, 26, 27, 28, 38, 39}
--单体
skillType5 = {3, 4, 7, 14, 15, 18, 19, 33}
--全屏地板或友军或
skillType6 = {20}
--左右范围单点释放
skillType7 = {}
--惧意立场、制裁武力技能
skillType8 = {30}
--范围内全部
skillType9 = {6, 8, 9, 10, 32, 37}

-------------end-----------

--空操作函数
NOP = function()
end

--

--当前使用的协议类型--
TestProtoType = ProtocalType.BINARY

Util = LuaFramework.Util
LuaTool = LuaFramework.LuaTool
AppConst = LuaFramework.AppConst
LuaHelper = LuaFramework.LuaHelper
ByteBuffer = LuaFramework.ByteBuffer
luaMgr = LuaHelper.GetLuaManager()
resMgr = LuaHelper.GetResManager()
panelMgr = LuaHelper.GetPanelManager()
soundMgr = LuaHelper.GetSoundManager()
networkMgr = LuaHelper.GetNetManager()

BgmMgr = AudioManager.Instance
SeMgr = SeManager.Instance
VoiceMgr = VoiceManager.Instance

MPackHelper = LuaFramework.MPackHelper
MPack = CS.MPack

EasyTouch = HedgehogTeam.EasyTouch.EasyTouch
Ease = DG.Tweening.Ease

WWW = UnityEngine.WWW
GameObject = UnityEngine.GameObject
SceneManager = UnityEngine.SceneManagement.SceneManager

BattleSceneFrom = nil
FavorFrom = nil
InfinityFrom = nil
UpgradeFrom = nil
DressUpFrom = nil
TeamFrom = nil
TeamSkillFrom = nil

--IS_EDITING = true --是否测试状态， 如果测试状态， 会读取prefab 否则读取 ab Editor 环境下有效
IS_EDITING = true

LOADING_NUM = 0

LOCK_SCROLL_NUM = 0

LOCK_UIBUTTON = 0

NEXT_SCENE = nil --切换的场景是什么

ENABLE_TAPDB = true --是否采用 TapDB

JP_ACCOUNTSYSTEM = "GooglePlay"

--兼容线上的包
if ENABLE_TAPDB then
    if TapDB == nil or UnityEngine.Application.isEditor then
        ENABLE_TAPDB = false
    end
end

CSGameConfig = GameConfig
CSGameConfig.LoadSetting()

if LowMemoryManager ~= nil then
    LowMemoryManager.Instance:SetLowMemoryLuaFunc(
        function()
            print("on low memory")
        end
    )
end

MAX_RESOLUTION = 1.95 --1600/720

if MainSceneResolution ~= nil then
    MainSceneResolution.SetResolutionLuaDelegate(
        function(_go, alignType, fixType, max_size)
            local screenwidth = UnityEngine.Screen.width
            local screenheight = UnityEngine.Screen.height

            local pct = screenwidth / screenheight
            local org_pct = pct
            if pct > MAX_RESOLUTION and max_size == false then
                screenwidth = screenheight * MAX_RESOLUTION
                pct = MAX_RESOLUTION
            end

            if (pct > (16.0 / 9)) then
                local width = pct * 720
                local tmp = (width - 1280) / 2.0
                if alignType == 0 then
                    _go.transform.localPosition = Vector3(_go.transform.localPosition.x - tmp, _go.transform.localPosition.y, _go.transform.localPosition.z)
                end
                if alignType == 1 then
                    _go.transform.localPosition = Vector3(_go.transform.localPosition.x + tmp, _go.transform.localPosition.y, _go.transform.localPosition.z)
                end

                if fixType == 1 then
                    local rect_t = _go:GetComponent("RectTransform")
                    rect_t.sizeDelta = Vector2(rect_t.sizeDelta.x * (pct / (16.0 / 9)), rect_t.sizeDelta.y * (pct / (16.0 / 9)))
                elseif fixType == 3 then
                    local rect_t = _go:GetComponent("RectTransform")
                    rect_t.sizeDelta = Vector2(rect_t.sizeDelta.x * (pct / (16.0 / 9)), rect_t.sizeDelta.y)
                elseif fixType == 5 then
                    local rect_t = _go:GetComponent("RectTransform")
                    rect_t.sizeDelta = Vector2(rect_t.sizeDelta.x + tmp, rect_t.sizeDelta.y)
                end
            end

            --[[

        float pct = (Screen.width * 1.0f / Screen.height);
        if (pct > (16.0 / 9)) {
            float width = pct * 720f;
            float tmp = (width - 1280f)/2.0f;
            if (alignType == AlignType.LEFT)
            {
                this.gameObject.transform.localPosition = new Vector3(this.gameObject.transform.localPosition.x - tmp, this.gameObject.transform.localPosition.y, this.gameObject.transform.localPosition.z);
            }
            if (alignType == AlignType.RIGHT)
            {
                this.gameObject.transform.localPosition = new Vector3(this.gameObject.transform.localPosition.x + tmp, this.gameObject.transform.localPosition.y, this.gameObject.transform.localPosition.z);
            }

            if (fixType == ImgFixType.WIDTH)
            {
                //UnityEngine.UI.Image img = GetComponent<UnityEngine.UI.Image>();
                Vector2 sizeDelta = gameObject.GetComponent<RectTransform>().sizeDelta;// = new Vector2(200f, 30f)
                gameObject.GetComponent<RectTransform>().sizeDelta = new Vector2(sizeDelta.x * (pct / (16.0f / 9f)), sizeDelta.y * (pct / (16.0f / 9f)));
            }
            if (fixType == ImgFixType.WIDTHONNY)
            {
                //UnityEngine.UI.Image img = GetComponent<UnityEngine.UI.Image>();
                Vector2 sizeDelta = gameObject.GetComponent<RectTransform>().sizeDelta;// = new Vector2(200f, 30f)
                gameObject.GetComponent<RectTransform>().sizeDelta = new Vector2(sizeDelta.x * (pct / (16.0f / 9f)), sizeDelta.y  );
            }

        }

        ]]
        end
    )
end

SysEnum = {
    default = 0,
    jp = 1,
    bilibili = 2,
    cn = 3,
    en = 4
}

ACCOUNT_SYS = SysEnum.jp --账号系统。 0：默认 1：日服

CFG_LAN = "cn" --默认语言

REPEATSWITCH = true

ActiveEnum = {
    YY = 101, --苏苏酱
    XDL = 102, --行动力
    FP = 103, --首充
    SC = 401, --特殊指令
    FUND = 104, --基金
    QC = 105, --启程
    JL = 106, --君临
    XB = 107, --新兵考核
    ESIGN = 108, --活动签到
    SIGN = 109, --签到
    REGSIGN = 110, --创角签到
    INV = 201, --调查
    TOWER = 202, --营救行动
    PHYDEC = 5001, --体力降低
    REWARDUP = 5002, --奖励提升
    EXTRADROP = 5003, --伴随掉落
    ALLCHARGE = 3001, --累计充值
    ALLCONSUME = 3002 --累计消费
}

ActiveDic = {
    signCfg = ActiveEnum.SIGN,
    xdl = ActiveEnum.XDL,
    yy = ActiveEnum.YY,
    xinbingCfg = ActiveEnum.XB,
    fundLvCfg = ActiveEnum.FUND,
    junlinCfg = ActiveEnum.JL,
    firstPayCfg = ActiveEnum.FP,
    evenSignCfg = ActiveEnum.ESIGN,
    dcQuestCfg = ActiveEnum.INV,
    qichengCfg = ActiveEnum.QC,
    stagePhysicDown = ActiveEnum.PHYDEC,
    stageDoubleRewUp = ActiveEnum.REWARDUP,
    createRoleCfg = ActiveEnum.REGSIGN,
    specialCommander_cfg = ActiveEnum.SC,
    --累计消耗
    --累计充值
    totalRechargeCfg = ActiveEnum.ALLCHARGE
}

EventIndexArr = {
    ActiveEnum.ESIGN,
    ActiveEnum.YY,
    ActiveEnum.XDL,
    ActiveEnum.XB,
    ActiveEnum.INV
}

local GlobalCfg = import("Config.data.GameConfig")

local dressstarStr = GlobalCfg.dress_rndattr_star
local dressStarArr = string.split(dressstarStr, "|")
DressAttrUnlock = tonumber(dressStarArr[1])
DressCZUnlock = tonumber(dressStarArr[2])

SYSLOCK = {
    none = 0,
    team3 = GlobalCfg.team3_unlock or 2, --编队3
    roleLvUp = GlobalCfg.herolvup_unlock or 3, --角色升级
    roleStarUp = GlobalCfg.herostarup_unlock or 3,
     --角色升星
    base = GlobalCfg.base_unlock or 4, --基地
    guide = 4, --资料库
    friend = GlobalCfg.friend_unlock or 4,
     --好友
    team4 = GlobalCfg.team4_unlock or 4, --编队4
    novice = GlobalCfg.newbietest_unlock or 1, --新兵考核
    lvupQuest = GlobalCfg.growquest_unlock or 6, --成长任务
    dressLvUp = GlobalCfg.dresslvup_unlock or 6, --纪年升级
    dressEnhance = GlobalCfg.dressstarup_unlock or 6, --纪年强化
    talent = GlobalCfg.skillpowup_unlock or 7,
     --天赋
    fetter = 0,
     --羁绊
    dressAtr = GlobalCfg.dressreattr_unlock or 15, --纪年属性
    dressAffix = GlobalCfg.dressreaffix_unlock or 18, --纪年词缀
    dorm = 0, --宿舍
    bath = 0, --浴室
    restaurant = 10, --餐厅
    dailyAct = GlobalCfg.every_unlock or 5, --每日行动
    entrust = 10, --委托任务
    commonboss = 10, --异质配给
    boss = GlobalCfg.superboss_unlock or 10, --boss战
    inv = 1,--调查任务
    NRTA = 0, --异步PVP
    RTA = 99, --GlobalCfg.onlinepvp_unlock, --实时pvp
    tower = GlobalCfg.rescue_unlock or 8, --爬塔
    livingroom = 8,
    goldshop = 4,
    quest = 2,
    infinity = 10, --无尽试炼
    guild = GlobalCfg.guild_unlock or 20 --公会
}
--副本类型
StageType = {
    MAIN = 1,
    TOWER = 2,
    GOLD = 3,
    EXP = 4,
    MAT = 5,
    GIFT = 6,
    STORY = 7,
    EVENT = 8,
    INFINITY = 9
}

ChaptToStageMap = {
    c1 = 1,
    c2 = 3,
    c3 = 4,
    c4 = 5,
    c5 = 1,
    c6 = 6,
    c7 = 7,
    c8 = 8
}

PRESTATE = ""
CHANNELKEY = ""
DEBUG_ID = 52400001
Cam3DFieldOfView = 60
 --3D摄像机视口大小
Cam3DFieldOfView_Scale = 1 --血条偏移
Cam3DFieldOfView_TileScaleX = 62 --编队的size
Cam3DFieldOfView_TileScaleY = 56 --编队的size

RefreshFriendCDStick = 0

MaxRefreshFriendCD = 30

CANCLICK = true

CASHTAG = "￥"

INVSTORYID = 419 --第一期
--INVSTORYID = 706 --第二期
TOWERSTORYID = 460

MAXCHAPTER = 6
debugPrint = UnityEngine.Debug.Log
GUILD_DAILY_LIMIT = 2

BattlePreLoad = {}
BattleUsed = {}

--分享URL
ShareURl = nil

IsNeedAutoClickLogin = false

STAGES = {
    7101,
    7102,
    7103,
    7104,
    7341,
    7342,
    7343,
    7344, --七
    7431,
    7432
 --, 7433, 7434
}

-- for i = 1,3 do
--     table.insert(STAGES, 24)
-- end

-- for i = 1,4 do
--     table.insert(STAGES, 29)
-- end
-- for i = 5091, 5095 do
--     table.insert(STAGES, i)
-- end
STAGEINDEX = 100

TO_MAIN_COUNT = 1
TO_BATTLE_COUNT = 1


no_breaking_space = "\\u00A0"
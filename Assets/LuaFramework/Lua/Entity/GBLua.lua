local GBLua = {
    dressDic = {}, --纪年Dictionary<id, dress>  id:纪年数据库id
    rankInfo = {},
    myTowerRank = {},
    isPlayNewStage = false
}
GBLua.__index = GBLua;
local BaseBuildingDic = require "Config.BaseBuildingConfig"
local NetMgr = require("Utils.NetMgr")
local GameConfig = require("Common.GameConfig");
local DressConfig = require("Config.DressConfig");
local SkillConfig = import("Config.SkillConfig")
local GConfig = require("Config.data.GameConfig")
local QuestJODic = require "Config.QuestConfig"
local ItemDic = require "Config.ItemDic"
local PortraitConfig = import("Config.PortraitConfig")
local ShopConfig = import("Config.ShopConfig")
local SDKManager = require("Utils.SDKManager")
--local json = require "cjson"
local BattleData = require "Scenes.BattleScene.BattleData"
local Panel = require("Config.data.Panel");
local TeamExp = require("Config.data.TeamExp");
--local json = require "cjson"
local BattleData = require "Scenes.BattleScene.BattleData"
local Hero = import ".Hero"
local Dress = import ".Dress"
local Room = import ".Room"
local Building = import(".Building")
local Stone = import(".Stone")
local XXLEntity = import(".XXLEntity")
local Rescue = import("Config.data.Rescue")
local StageConfig = require("Config.StageConfig")
local WebSocket = require("Utils.WebSocket")
local EventDispatcher = require("Common.EventDispatcher")
local LuaResManager = require("Utils.LuaResManager");
local ActiveConfig = require "Config.ActiveConfig"
local PurchaseConfig = import("Config.PurchaseConfig")
local CardPoolConfig = import("Config.CardPoolConfig")
local UdpLuaDelegate = require("Utils.UdpLuaDelegate")
local ProgressConfig = import("Config.ProgressConfig")
local StarLevelDic = import("Config.data.StarLevel")
local PuppetRewardConfig = import("Config.PuppetRewardConfig")
local SubStageConfig = import("Config.SubStageConfig")
local Relation2Config = require "Config.Relation2Config"
local CommonSkillConfig = import("Config.CommonSkillConfig")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")

GBIns = nil

function GBLua.Instance()
	
	if GBLua._instance == nil then
		GBLua._instance = GBLua:New()
        GBIns = GBLua._instance;
	end

	return GBLua._instance;

end

function GBLua:New()
    
    local self = {};
    setmetatable(self, GBLua);
    self.skip_tutorial = false;
    self.IsShopInit = false;
    --self.skip_tutorial = true;


    return self;
end

function GBLua:getCurrentSurver()
    if self.reg_days >= 1 and self.reg_days < 3  and self.lv >= 6 then
        return 1
    end
    
    if self.reg_days >= 3 and self.reg_days < 7 then
        return 2
    end

    if self.reg_days >= 7 then
        return 3
    end
    return 0
end

function GBLua:getSurverKey()
    local key = "Surver_"..self:getCurrentSurver()
    return key
end

function GBLua:onSurverFinish()
    local key = self:getSurverKey()
    self:saveTuto( key  ,  function()end, function()end,1)
    EventDispatcher.instance():dispatchEvent("OnSurverFinishLogic");
    
end


function GBLua:isSurverEnd()
    local _key = self:getSurverKey()
    for k,v in pairs(self.tutorial) do
        if v == _key then
            return true;
        end
    end

    return false
end

function GBLua:onSDKLogoutSuccess()
    self:logout(function()
        
        SDKManager.instance():onLogout()
        --UnityEngine.Debug.Log(" onSDKLogoutSuccessonSDKLogoutSuccessonSDKLogoutSuccess")
        SwitchToScene("LoginScene")
    end, function()
    
    end)
end

function GBLua:logout(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "login/logout",
        nil,
        function(resp) 
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                if data.code == 0 then
                    onsuccess()
                    self:offline()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox", data.code)
                    onfaild()
                end
            end
        end
    )
end

function GBLua:offline()
	WebSocket.Instance():forceClose()
    if self.event_handlers then
        for i, v  in pairs(self.event_handlers) do
            EventDispatcher.instance():removeEvent(v.ename, v.el)
        end
    end
    BattleData.repeatCount = 0
    BattleData.repeatMax = 0
    -- GBLua._instance = nil
    -- GBIns = nil
end

function GBLua:login( pms , onsuccess,onfaild,sdk_data)

    pms.act_ver = ActiveConfig.VER
    pms.dont_logout = 1 --网络错误不要登出
    if isJPChannel() then
        
        local _adid = com.adjust.sdk.Adjust.getAdid();
        local _idfa = com.adjust.sdk.Adjust.getIdfa();
        pms.adid = _adid
        pms.idfa = _idfa
    end

    if sdk_data ~= nil then
        pms.sdk_data = json.encode(sdk_data) --把sdk 数据上传
        self.sdk_data = sdk_data
    end

    if isENChannel() then
        local BattleVer = require("Scenes.BattleScene.Ver");
        local en_log = {
            device_model = getDeviceModel(),
            device_sys = getDeviceSystem(),
            device_ram = getDeviceMemory(),
            platform = getENPlatform(),
            mediaid = getMediaid(),
            udid = getDeviceUdid(),
            os = Util.GetRunningPlatform(),
            ver = UnityEngine.Application.version.."."..BattleVer.version()
        }

        local str_en_log = json.encode(en_log)
        pms.en_log = str_en_log
    end

    pms.platform = Util.GetRunningPlatform()

    GameConfig.pveAuto = false
    
    --
    NetMgr:RequestAPI( 
        "login",
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                if data.code == 0 then 
                    self.quests = {}

                    local user = data.obj.user;

                    NetMgr.session = data.obj.token;
                    SDK_THIRD_ID = data.obj.user.thirdId
                    self._isGuest = true;
                    if sdk_data ~= nil and sdk_data.login_type ~= 3 then
                        
                        self._isGuest = false;
                    end
                    --是否有好友请求
                    self.friend_apply = user.friend_apply
                    self.daily_fship_point= user.daily_fship_point
                    self.refund_gem = user.refund_gem or 0
                    
                    self.serverZone = 7 * 3600
                    self.timeZoneD = 0
                    self.loginTime = user.login_time
                    local now = os.time()
                    self.LoginServer_Time = now - self.loginTime

                    self.isHaveNewBossHelp=false;--自选邀请
                    self.isHaveNewBossReward=false;
                    if  user.boss_info~= nil then
                        if  (user.boss_info.rew_count or 0) > 0 then
                            self.isHaveNewBossReward=true;
                        end

                        self.isHaveNewBossHelp=user.boss_info.is_help;
                    end

                    --新版新动力
                    if user.activity.xdl_arr~= nil then
                        self.xdl_arr=json.decode(user.activity.xdl_arr) 
                    end

                    --激活状态
                    self.activation = tonumber(user.activation) or 0
                    --激活码开启状态
                    self.is_activation = tonumber(user.is_activation) or 0

                    --大厅点击次数
                    self.click_time= user.parlor.click_time

                    --pvp
                    self.pvp = user.pvp
                    self.myPvpRank=nil;
                    self.pvpRankInfoList=nil;

                    --好友pvp好友邀请状态：1.接受，2.拒绝
                    self.friend_invite=user.friend_invite

                    --签到
                    self.is_today_login = user.is_today_login

                    --远征信息
                    self.lx_quest = user.lx_quest

   
                    --纪年解锁
                    self.unlock_dress= user.unlock_dress;

                    --过期物品
                    self.expire_items=user.expire_items

                    --邮件
                    self:initMails(user.mails or {});
                   
                    --章节奖励
                    if user.battle.chapter_star_rew~= nil then
                        self.chapter_star_rew =json.decode(user.battle.chapter_star_rew)
                    end
                    --势力奖励
                    self.shili_rewards = user.shili


                    --物品
                    for k,v in pairs(user.items) do
                        self:refeshItem(k,v)
                    end

                    --成长任务进度
                    self.quest_growup=user.quest_growup
                    local gs=json.decode(user.growup_state);
                    self.growup_state=gs

                    --特殊指令，通行证
                    self.progress_rews={};
                    if user.progress_rews~=nil then
                        self.progress_rews=user.progress_rews;
                    end


                    --卡池抽卡次数
                    if user.chest and user.chest.pool_count then
                        self:refreshPoolCount(user.chest.pool_count)
                    end

                    if user.chest and user.chest.pool_floors then
                        self:refreshPoolGuarantee(user.chest.pool_floors)
                    end


                    --动态卡池
                    self.DynamicProb={}
                    if user.chest and user.chest.dynamic_prob then
                        self:refreshDynamicProb(user.chest.dynamic_prob)
                    end


                    self.condGiftFlag = {}

                    
                    --好感度已经点击的次数
                    self.favor_click=user.favor_click;
                    self.physic_resume_time = 360
                    self.id = user.id
                    self.nickname = user.nickname
                    self.nickname_num= user.nickname_num or 0
                    self.lv = user.lv
                    if self.nickname ~= nil  then
                        SDKManager.instance():onLogin(self.id,self.nickname)
                    end
                    self.sdkLvTrigger = self.lv
                    self.exp = user.exp
                    self.cur_team = user.cur_team
                    self.cur_stage = user.battle.cur_stage
                    self.daily_love = user.battle.daily_love
                    if user.battle.chapter_rew~= nil then
                        self.chapterRewards=json.decode(user.battle.chapter_rew)
                    end
                    self.head = user.head
                    self.fhead = user.fhead
                    self.panel_hero = user.panel_hero
                    self.title = user.title
                    
                    self.password = user.password
                    self.account = user.account
                    self.shop_reset = user.shop_reset


                    self.room_info={}--建筑建造信息
                    self:initRoomInfo(user.room_info);
			
                    self:initShopResetState(user.reset_state)

                    self.shop_privilege = user.shop_privilege
                    self.tutorial = json.decode(user.tutorial) or {}
                    self.pay = user.pay
                    self.server_days = user.server_days

                    self.subscribe_gift = user.subscribe_gift

                    self.login_days = user.login_days

                    self.stones = {}
                    self.stonesDic = {}
                    self.slots = {}

                    self.xxls = {}
                    self.xxlResetCnt = user.xxl_reset_num

                    self.needReconnect = false

                    UnityEngine.PlayerPrefs.SetString("UserId", self.id)

                    self.reg_days = user.reg_days;  --注册天数
                    self.reg_time = user.regtime or 0
                    

                    WebSocket.Instance():login(self.id,NetMgr.session);
                    
                    WebSocket.current_pkg = 1;--重置包
                    WebSocket.cache_pkgs = {};
                    WebSocket.noti_time = os.time();

                    
                    WebSocket.current_send_pkg = 0;
                    WebSocket.cache_send_pkgs = {}


                    --购买列表
                    self:InitBuySingle(user.pay.pay_single)

                    --任务
                    self:initQuests(user.qsts);

                    --伴随掉落商店
                    self.dropShop=user.dropshop_state;

                    --已完成任务
                    self:initFinishedQuests(user.finished_qsts);

                    if user.endless_trials then
                        local obj = user.endless_trials
                        if obj then
                            self:initInfinityInfo(obj)
                        end
                    end

                    --纪年图鉴
                    self.dressCompendium = {}
                    if user.unlock_dress then
                        self.dressCompendium = json.decode(user.unlock_dress)
                    end

                    --初始化角色
                    self:initHeros(user.heros);

                    --初始化纪年
                    self:initDress(user.dresses);

                    --初始化关卡信息
                    self:initStages(user.stages);

                    --初始化每日章节信息
                    self:initDailyChapters(user.battle.day_chaps);

                    --初始化势力
                    self:initShili(user.shili)

                    --初始化队伍
                    self:initTeams(user.teams);

                    --初始化任务配置
                    self:initActivityCfg(user.act_cfg)

                    self.isMonthSignOpen = true
                    

                    --初始化任务
                    self:initActivity(user.activity);

                    --初始化头像/头像框/称号
                    self:initHands(user.head_unlock,
                                user.fhead_unlock,
                                user.title_unlock);

                    --init Tower
                    self:initTower(user.tower);

                    --init stone
                    self:initStoneSys(user.mingwen_slot, user.mingwen)

                    --init Guild
                    if user.guild ~= nil then
                        self.guildRed = user.guild.reddot or false
                    end

                    if user.guild_info ~= nil then
                        self.myGuildInfo = user.guild_info.info
                        self.guildInfo = user.guild_info.guild
                    end

                    --月卡
                    self.monthly_card={}
                    if user.monthly_card~= nil then
                        for i=1,#user.monthly_card do
                            local cardItem=user.monthly_card[i];
                            self.monthly_card[cardItem.id]=cardItem
                        end
                    end

                    --离线任务
                    self.lxRefreshCount = user.lxq_dref_num
                    self.hires = {}

                    --基地
                    self.base_visit_num = user.base_visit_num or 0
                    self.base_bevisit_num = user.base_bevisit_num or 0
                    self.base_open_visit = tonumber(user.base_open_visit) or 0

                    if user.bases then
                        self:initBaseData(user.bases)
                    end

                    --通用技能
                    self.common_skills = user.common_skills or {}

                    self.event_handlers = {};
                    self.event_listners = {}

                    DD:InitComment();

                    table.insert( 
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onQuestChange", handler(self, self.onQuestChange))
                    )
                    table.insert( 
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onNewMail", handler(self, self.onNewMailNoti))
                    )
                    table.insert( 
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onNewJiban", handler(self, self.onNewJiban))
                    )

                    table.insert( 
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onPhysicChange", handler(self, self.onPhysicChange))
                    )
                    table.insert( 
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onPortraitChange", handler(self, self.onPortraitChange))
                    )
                    table.insert(
                        self.event_handlers,
                        EventDispatcher.instance():addEvent("onPVPWin", handler(self, self.onPVPWinMsg))
                    )
                    table.insert(
                        self.event_handlers,
                        EventDispatcher.instance():addEvent("onPVPLose", handler(self, self.onPVPLoseMsg))
                    )
                    table.insert(
                        self.event_handlers,
                        EventDispatcher.instance():addEvent("onPVPDraw", handler(self, self.onPVPDrawMsg))
                    )
                    table.insert(
                        self.event_handlers,
                        EventDispatcher.instance():addEvent("onPayServerMsg", handler(self, self.OnPayServerMsg ))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("loginsuccess", handler(self, self.onReConnect))
                    )

                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onUserLvChange", handler(self, self.onUserLvMsg))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onFriend", handler(self, self.onFriend))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("OnItemExpired", handler(self, self.OnItemExpired))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("OnBindUserSuccess", handler(self, self.OnBindUserSuccess))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("OnRefundGem", handler(self, self.OnRefundGem))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onGuildInfo", handler(self, self.onGuildChange))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("joinApplyGuild", handler(self, self.onNewGuildApply))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("inviteJoinGuild", handler(self, self.onNewInvitation))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("OnLogoutSuccess", handler(self, self.onSDKLogoutSuccess))
                    )
                    table.insert(
                        self.event_handlers, 
                        EventDispatcher.instance():addEvent("onSurverFinish", handler(self, self.onSurverFinish))
                    )
                    --showServeyUrl
                    --OnBindUserSuccess
                    --OnItemExpired
                    --onPhysicChange

                    self:resetPhysicLeftTime(user.phy.physic,user.phy.physic_time);

                    --logError('self:getPhysic():'..self:getPhysic().."  getPhysicalLeftTime:"..self:getPhysicalLeftTime());
                    ActiveConfig:initCfg(function (zone)
                        if ActiveConfig.monthSignState == 0 then
                            self.isMonthSignOpen = false
                        else
                            self.isMonthSignOpen = true
                        end

                        self:initServerZone(zone)
                        local localTimeZone = getLocalTimeZone()
                        print("LOCAL TIMEZONE: " .. localTimeZone)
                        print("SERVER TIMEZONE: " .. tostring(zone))
                        local timeZoneD = self.serverZone - localTimeZone * 3600
                        self.timeZoneD = timeZoneD
                        local serverTime = self.loginTime + timeZoneD;
                        
                        self.loginServerDateDif = now - serverTime
                        if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
                            for k, v in pairs(ActiveConfig.investigate.dress) do
                                local dress = DressConfig.instance():getDressById(v.dress_id)
                                if dress then
                                    local skillid = dress.p1
                                    local skillJo = SkillConfig.instance():getConfigWithId(skillid);
                                    if skillJo.orgDesc == nil then
                                        skillJo.orgDesc = skillJo.desc
                                    end
                                    skillJo.desc = skillJo.orgDesc .. "\n<color=#00FFFF>"..v.descr.."</color>"
                                    skillJo.descr ="<color=#00FFFF>"..v.descr.."</color>"
                                end
                            end
                        end

                        if ActiveConfig.createRoleCfg then
                            ActiveConfig.createRoleCfg.startTime = self.reg_time
                            if ActiveConfig.createRoleCfg.end_regday ~= 0 then
                                ActiveConfig.createRoleCfg.endTime = self.reg_time + ActiveConfig.createRoleCfg.end_regday * 24 *60 * 60
                            else
                                ActiveConfig.createRoleCfg.endTime = self.reg_time + 365 * 5 * 24 *60 * 60
                            end
                        end
                        self:checkSpecialQuest()

                        --商店
                        self:Initshop(user.shops);

                        SDKManager.instance():initNormalNotification()

                        
                        self:applyCommonMsg(data)

                        SDKManager.instance():initPurchaseList()

                        if isENChannel() then
                            SDKManager.instance():getProductCurrency()
                        end

                        onsuccess();
                    end);
                else
                    --发送消息错误消息
                    if data.code == 20009 then
                        UnityEngine.PlayerPrefs.SetString("account", "");
                        UnityEngine.PlayerPrefs.SetString("password", "");
                        UnityEngine.PlayerPrefs.SetString("UserId", "")
                    end

                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:initInfinityInfo(obj)
    self.infinityInfo = obj.info
    if type(obj.info.server_rews) == "string" and not string.IsNullOrEmpty(obj.info.server_rews) then
        self.infinityInfo.server_rews = json.decode(obj.info.server_rews)
    end
    if type(obj.info.stage_rews) == "string" and not string.IsNullOrEmpty(obj.info.stage_rews) then
        self.infinityInfo.stage_rews = json.decode(obj.info.stage_rews)
    end
    self.infinitySerMax = obj.server_maxsid

    if obj.stages ~= nil and type(obj.stages) == "table" then
        for k, v in pairs(obj.stages) do
            self:resetStage(v, true)
        end
    end
end

function GBLua:OnRefundGem(msg)
    self.refund_gem = tonumber(msg.data) or 0
    EventDispatcher.instance():dispatchEvent("RefreshCurrency")
end

function GBLua:isGuest()
    return self._isGuest
end

function GBLua:OnBindUserSuccess( )
    self._isGuest = false;
    print("OnBindUserSuccess OnBindUserSuccess");
end

function GBLua:canLvUpQuestBoxGet( cond )

    if cond> self.quest_growup then
        return false;
    end

    for i=1,#self.growup_state do
        if self.growup_state[i]==cond then
            return false;
        end
    end

    return true;
end


function GBLua:initShopResetState(data)
    if self.reset_state == nil then
        self.reset_state = {}
    end
    if string.IsNullOrEmpty(data) then
    else
        self.reset_state = json.decode(data)
    end
end

function GBLua:getShopResetState(id)
    if id == 1 then
        return self.shop_reset
    else
        if self.reset_state == nil then
            return 0
        end

        return tonumber(self.reset_state[""..id]) or 0
    end
end

function GBLua:getShopResetLimit(id)
    local shopItem = ShopConfig.instance():getCfgWithId(id)
    local resetLimit = 0
    if shopItem then
        --不能刷新了
        resetLimit = shopItem.reset_times
        if shopItem.reset_condtype == 1 then
            --关卡解锁
            resetLimit = 0
            for k, v in pairs(shopItem.RestCond) do
                if not GBIns:IsStageDone(v) then
                    resetLimit = resetLimit + 1
                end
            end
        end
    end
    return resetLimit
end

--道具过期了
function GBLua:OnItemExpired( data)
    local items = data.data

    for k,v in pairs(items) do
        self.items[ tostring(k) ] = v
    end
end


function GBLua:onFriend( )
    self.friend_apply=true;
end


function GBLua:onUserLvMsg(msg)
    local _data = msg.data
    self:resetLv(_data)
end


--获得物品的过期时间
function GBLua:GetItemExpireDate(itid)
    --过期物品
    if self.expire_items~= nil then
        for i=1,#self.expire_items do
            local v=self.expire_items[i];
            if v.exp_itemid== tonumber(itid)  then 
                
                local ds=self:GetServerTime();
                if ds<tonumber(v.end_time) then
                    local time=v.end_time;
                    return time;
                end
            end
        end
    end

    local itJo = ItemDic.instance():getItemCfgWithId(itid)
    --每周一清除
    if itJo then
        if itJo.type == 31 then
            local now = self:getServerDateStamp()
            local weekNow = tonumber(os.date("%w", now)) 
            if weekNow == 0 then
                weekNow = 7
            end
            local dayDif = 7 -(weekNow - 1)
            local cDateCurrectTime = os.date("*t", now)
            --本地当天0点
            local cDateTodayTime = os.time({year=cDateCurrectTime.year, month=cDateCurrectTime.month, day=cDateCurrectTime.day, hour=0,min=0,sec=0})
            --服务器0点
            local serverToday0 = cDateTodayTime - self.timeZoneD
            local nextMonday = serverToday0 + dayDif * 24 * 60 * 60;
            return nextMonday
        elseif not string.IsNullOrEmpty(itJo.expiry_date) then
            local endTime = dateToTimeStamp(itJo.expiry_date) - self.timeZoneD
    
            if GBIns:GetServerTime() < endTime then
                return endTime
            end
        end
    end


    return nil;
end

function GBLua:canWeekTaskGet()
    for i = 301, 302 do
        if self:canGetWeekTaskReward(i) then
            return true
        end
    end

    local serverStamp = self:getServerDateStamp()
    local weekNow = tonumber(os.date("%w", serverStamp))
    if weekNow == 0 then
        weekNow = 7
    end

    local cfg = ActiveConfig.expWeekQuestCfg
    if cfg ~= nil then
        for i = 1, weekNow do
            if self:checkWeekDailyRewrd(301, i) == 1 then
                return true
            end
        end
    end

    cfg = ActiveConfig.goldWeekQuestCfg
    if cfg ~= nil then
        for i = 1, weekNow do
            if self:checkWeekDailyRewrd(302, i) == 1 then
                return true
            end
        end
    end

    return false
end

function GBLua:checkWeekDailyRewrd(tag, day)
    if tag == nil or day == nil then
        return 0
    end

    local got = self:doWeekTaskDayRewardGet(tag, day)
    if got == true then
        return 2
    end

    local taskList = self:getWeekTaskList(tag, day)

    local max = #taskList
    local finished = 0
    for k, v in pairs(taskList) do
        local gbq = self:getQuestWithQid(v.cid)
        if gbq ~= nil and gbq.num >= v.goal_val then
            finished = finished + 1
        end
    end

    if finished >= max then
        return 1
    end
    return 0
end

function GBLua:getWeekTaskList(tag, day)
    local task = {}
    local cfg = nil
    if tag == 301 then
        cfg = ActiveConfig.expWeekQuestCfg
    elseif tag == 302 then
        cfg = ActiveConfig.goldWeekQuestCfg
    end
    if cfg ~= nil then
        for k, v in pairs(cfg.quests) do
            if tonumber(v.begin) == day then
                table.insert(task, v)
            end
        end
    end
    return task
end

--根据位置解锁角色
function GBLua:getMaxTeamNum( )
    if self.lv < GConfig.team3_unlock then
        return 2;
    elseif self.lv < GConfig.team4_unlock then
        return 3;
    end
    return 4;
end 


function GBLua:refreshNotification( )
    --WebSocket.current_pkg

    NetMgr:RequestAPI( 
        "Notification/getNoti",
        {inc = WebSocket.current_pkg ,  pre_succ = 1},
        function(resp)
            if resp == nil then

            else
                if resp.Data ~= nil then
                    print("data_txt:"..resp.DataAsText);
                    local data_txt = Util.Decompress(resp.Data);
                    --print("refreshNotification:"..data_txt)
                    local data = json.decode(data_txt)
                    local obj = data.obj
                    if obj ~= nil then
                        local msgs = obj.msgs
                        for i=1,#msgs do
                            WebSocket.Instance():onMessage( msgs[i])
                        end
                        
                    end
                end
            end
        end
    )
end

function GBLua:onReConnect()
    if not self.needReconnect then
        self.needReconnect = true
        return
    end

    do return end

    NetMgr:RequestAPI( 
        "User/getUserData",
        {pre_succ = 1},
        function(resp)
            if resp == nil then
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("onReConnect:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj 
                    self:initQuests(obj.qsts);
                    self.pay = obj.pay;
                    self:Initshop(obj.shops);
                    self.shop_reset = obj.shop_reset;
                    self:initShopResetState(obj.reset_state)
                    self:resetPhysicLeftTime(obj.physic,obj.physic_left)
                    -- EventDispatcher.instance():dispatchEvent("onPayRefeshUI")
                end
            end
        end
    )
end

function GBLua:resetQuest()
    NetMgr:RequestAPI( 
        "User/getUserData",
        {pre_succ = 1},
        function(resp)
            if resp == nil then
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("resetQuest:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj 
                    self:initQuests(obj.qsts);
                    EventDispatcher.instance():dispatchEvent("onSigleQuestChange")
                end
            end
        end
    )
end

function GBLua:isTutoEnd(_tuto)
    if self.skip_tutorial then
        return true;
    end
    for k,v in pairs(self.tutorial) do
        if v == _tuto then
            return true;
        end
    end
    return false;
end

--今天是否活动签到过
function GBLua:isEventSignToday()
    

    --如果活动没开放就算签到过
    if ActiveConfig:getEventSignCfg() ==nil or ActiveConfig:getEventSignCfg()=="" then
        return true;
    end
    if not ActiveConfig:isActiveOpen(ActiveEnum.ESIGN) then
        return true;
    end
    --全部签到完就算签过
    local allday=#ActiveConfig:getEventSignCfg().rewards;
    if self.activity.even_signdays >= allday then
        return true;
    end


    local now = self:getServerDateStamp()
    local nowDay = timeStampToDay(now)

    if nowDay~= tostring(self.activity.last_evensign)  then
        return false;
    end

    return true;
end

--今天是否创角签到过
function GBLua:isCreateRoleSignToday()

    --如果活动没开放就算签到过
    if ActiveConfig:getCreateRoleSignCfg() ==nil or ActiveConfig:getCreateRoleSignCfg()=="" then
        return true;
    end
    if not ActiveConfig:isActiveOpen(ActiveEnum.REGSIGN) then
        return true;
    end
    --全部签到完就算签过
    local allday=#ActiveConfig:getCreateRoleSignCfg().rewards;
    if self.activity.createrole_sign >= allday then
        return true;
    end

    local now = self:getServerDateStamp()
    local nowDay = timeStampToDay(now)

    if nowDay ~= tostring(self.activity.last_createrole)  then
        return false;
    end

    return true;
end

--------------------------------------------
----------- 好感度 FAVOR MODULE ------------
--------------------------------------------


function GBLua:UseGiftItem( _items , _hid , onsuccess , onfaild )
    NetMgr:RequestAPI( 
        "Item/UseGiftItem",
        {items = json.encode(_items) ,hid = _hid },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    --onsuccess(obj);
                    local obj = data.obj
                    local hero = self:getHeroWithHeroId(_hid)
                    hero.love_lv = tonumber(obj.love_lv) or 1;
                    hero.love_exp = tonumber(obj.love_exp) or 0;
                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end


function GBLua:lvupFavorSkill( _hid , onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Hero/lvupFavorSkill",
        {hid = _hid },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                   
                    local obj = data.obj

                    local hero = self:getHeroWithHeroId(_hid)
                    hero.love_slevel = obj.love_slevel
                    for k,v in pairs(obj.cost) do
                        self:addItem(k, v)
                    end

                    if obj.dress_data ~= nil then
                        self:onNewDress(obj.dress_data) --刷新纪年
                    end
                    
                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    --onfaild(data.code);
                end
            end
        end
    )
    
end
------------------- END --------------------

function GBLua:GetPhysicalResumeTime()
    -- body
    return GConfig.mana_gap
end

function GBLua:InitBuySingle(_List)
    self.Buysingle = {}
    for k,v in pairs(_List) do
        table.insert(self.Buysingle , tonumber(v) )
    end
end

--获得购买的次数
function GBLua:GetPayCount(type,_id)
    if type==1 then
        for k,v in pairs(self.pay.pay_daily) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    elseif type==2 then
        for k,v in pairs(self.pay.pay_week) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    elseif type==3 then
        for k,v in pairs(self.pay.pay_month) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    elseif type==4 then
        for k,v in pairs(self.pay.pay_total) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    end
    return 0;
end

-- false:买了， true：没买
function GBLua:IsFirstBuy(_id)
    for k,v in pairs(self.Buysingle) do
        if v == _id then
            return false   
        end
    end
    return true
end

function GBLua:hadBought(_id)
    for k,v in pairs(self.pay.pay_total) do
        if tonumber(k) == _id then
            return true   
        end
    end
    return false
end

--获得购买的次数
function GBLua:GetPayCount(type,_id)
    if type==1 then
        for k,v in pairs(self.pay.pay_daily) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    elseif type==2 then
        for k,v in pairs(self.pay.pay_week) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    elseif type==3 then
        for k,v in pairs(self.pay.pay_month) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    elseif type==4 then
        for k,v in pairs(self.pay.pay_total) do
            local count=v
            if  tonumber(k) ==_id then
                return count;
            end
        end
    end
    return 0;
end


function GBLua:newRoom( onsuccess, onfaild)
    
    NetMgr:RequestAPI( 
        "Room/newRoom",
        {
            type = 1--type，1.浴室，2.食堂
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    --self:initRoomList(obj.list);

                    table.insert(self.room_list , Room:New(obj.room,self) )


                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end



--食堂加速
function GBLua:speedUpResaurent(rno, onsuccess , onfaild )
    
    NetMgr:RequestAPI( 
        "Room/speedUp",
        {
            rno = rno
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess( obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end

--食堂升级
function GBLua:lvUpResaurent(rno, onsuccess , onfaild )
    
    NetMgr:RequestAPI( 
        "Room/lvupBuilding",
        {
            rno = rno
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess( obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end

--做饭
function GBLua:cookFood(rno,hid,pos, onsuccess , onfaild )
    
    NetMgr:RequestAPI( 
        "Room/cookFood",
        {
            rno = rno,
            hid = hid,
            pos = pos
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    onsuccess( obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end


--领取便当
function GBLua:getFoodBoxRewards(rno, onsuccess , onfaild )
    
    NetMgr:RequestAPI( 
        "Room/getFoodBoxRewards",
        {
            rno = rno
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    for k, v in pairs(obj.rewards) do
                        self:addItem(k, v)
                    end

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    
                    onsuccess( obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end

--取消做饭
function GBLua:cancelCookFood(rno,hid,pos, onsuccess , onfaild )
    
    NetMgr:RequestAPI( 
        "Room/cancelCookFood",
        {
            rno = rno,
            hid = hid,
            pos = pos
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    onsuccess( obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end


--获取食堂信息
function GBLua:getResaurentInfo( onsuccess , onfaild )
    
    NetMgr:RequestAPI( 
        "Room/getRoomInfo",
        {
            type = 2--type，1.浴室，2.食堂
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    onsuccess( obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end

function GBLua:getRoomList( onsuccess , onfaild )
    
    NetMgr:RequestAPI( 
        "Room/getRoomInfo",
        {
            type = 1--type，1.浴室，2.食堂
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    self:initRoomList(obj.list);

                    if obj.heros ~= nil then
                        for i, v in ipairs(obj.heros) do
                            local hero = self:getHeroWithHeroId(v.hid)
                            hero.love_lv = tonumber(obj.love_lv) or 1;
                            hero.love_exp = tonumber(obj.love_exp) or 0;
                        end
                    end
                    onsuccess( );
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )

end

function GBLua:initRoomList(list )
    self.room_list = {}
    for k,v in pairs(list) do
        table.insert(self.room_list , Room:New(v,self) )
    end
end


function GBLua:getRoomWithBuildId(_no)
    for k,room in pairs(self.room_list) do
        if room.no == _no then
            return room;
        end
    end
    return nil;
end

function GBLua:heroBathing( _hid , _rno ,_pos , onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Room/bathing",
        {
            hid = _hid,
            rno = _rno,
            pos = _pos
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local hero = self:getHeroWithHeroId(_hid);
                    hero.bathing = obj.hbathing;
                    if not self.sdkBathTrigger then
                        self.sdkBathTrigger = true
                        SDKManager.instance():onUseBath()
                    end

                    local room = self:getRoomWithBuildId(_rno);

                    room.bathinfo = obj.bathinfo;

                    --刷新浴室
                    room.rno=_rno
                    self:refeshRoomInfo(room)

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:clickBath(_rno , _pos,onsuccess, onfaild )
    NetMgr:RequestAPI( 
        "Room/clickBath",
        {
            rno = _rno,
            pos = _pos 
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.favor_click=obj.favor_click
                    local hero=self:getHeroWithHeroId(obj.hid)
                    hero.love_lv = tonumber(obj.love_lv) or 1;
                    hero.love_exp = tonumber(obj.love_exp) or 0;

                    --[[
                    加好感度的表现
                    --增加的好感度点数
                    
                    ]]
                    local favor=obj.favor;
                    onsuccess(favor);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:endBathing(_rno , _pos , _money , onsuccess, onfaild )
    if not self:isItemEnough(2, _money) then
        return
    end

    NetMgr:RequestAPI( 
        "Room/endBath",
        {
            rno = _rno,
            pos = _pos,
            money = _money
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    local room = self:getRoomWithBuildId(_rno);
                    for k,v in pairs(room.bathinfo) do
                        if tonumber(v.hid) == obj.hid then
                            room.bathinfo[k]=nil;
                        end
                    end

                    --刷新浴室
                    room.rno=_rno
                    self:refeshRoomInfo(room)

                    local hero=self:getHeroWithHeroId(obj.hid)
                    hero.love_lv = tonumber(obj.love_lv) or 1;
                    hero.love_exp = tonumber(obj.love_exp) or 0;

                    self:addItem(2, -1 * obj.money or 0)

                    --[[
                    加好感度的表现
                    --增加的好感度点数
                    local favor=obj.favor;
                    ]]


                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:getPhysic( )

    -- 判断是否已满
    if ( self.physic >= self:getMaxPhysic( ) ) then
        return self.physic;
    end
    
    local cost_time   = ( self:GetServerTime() - self.physic_time );
    local add_physic  = math.floor(  cost_time / self.physic_resume_time );
    local less_physic =  self:getMaxPhysic() - self.physic 

    local physic = 0;
    if add_physic >= less_physic then

        physic = self:getMaxPhysic()
    else

        physic = self.physic + add_physic;
    end
    if physic < 0 then
        physic = 0
    end
    return physic;



end

function GBLua:getMaxPhysicLv(lv )
    local v = TeamExp[lv]
    return v.max_ftg
    --return GConfig.mana_max
end

function GBLua:getMaxPhysic( )

    if self~= nil and self.lv~= nil then
        local v = TeamExp[self.lv]
        return v.max_ftg
        --return GConfig.mana_max
    end
end


function GBLua:getAllPhysicLeftTime()
    --getPhysicalLeftTime
    local physicNeed = self:getMaxPhysic() - self:getPhysic();
    if physicNeed < 0 then
        physicNeed = 0;
    end
    
    local lefttime = physicNeed*self.physic_resume_time;

    if lefttime <= 0 then
        return 0
    end
    

    lefttime = lefttime - (self.physic_resume_time - self:getPhysicalLeftTime() );
    return lefttime;
end

function GBLua:getAllPhysicLeftTimeStr( )
    local left = self:getAllPhysicLeftTime();
    return timestampToDateTime(left)
end


function GBLua:getPhysicalLeftTime()
    
    --判断是否已满
    if (self.physic >= self:getMaxPhysic() ) then

        return 0;
    end

    local cost_time   = ( self:GetServerTime() - self.physic_time );
    local add_physic  = math.floor(  cost_time / self.physic_resume_time );
    local less_physic =  self:getMaxPhysic() - self.physic 

    local physic = 0;
    if add_physic >= less_physic then
        return 0;
    else

        return self.physic_resume_time - (cost_time - add_physic*self.physic_resume_time);
    end
    
end

function GBLua:getPhysicalNextTime()
    local Time = self:getPhysicalLeftTime();--getNumResumeLeftTime(self:GetPhysicalResumeTime() , "physic_resume_time"  )
    return timestampToDateTime(Time)
end

function GBLua:getNumResumeLeftTime(resume_time , lastKey  )
    return resume_time - math.floor(  (os.time() - self[lastKey])%resume_time )
end

function GBLua:onPhysicChange(data)
    --self:resetPhysicLeftTime(  data.data.physic ,   data.data.physicLeft)
    --self.physic_time = data.data.physic_time;
    --self.physic = data.data.physic;
    self:resetPhysicLeftTime(data.data.physic,data.data.physic_time)
end

function GBLua:resetPhysicLeftTime(  phy ,   leftTime)
    print("phy:"..phy)
    self.physic = phy
    --self.physic_resume_time = os.time() - (self:GetPhysicalResumeTime () - leftTime)
    self.physic_time = leftTime
    SDKManager.instance():setPhysicNotification(self) --设置体力消息通知
end

function GBLua:getCurrentNum( max, resume_time , columnkey,lastKey )
    -- body
    --local max = self:getMaxPhysic()
    --local resume_time = self:GetPhysicalResumeTime()

    if self[columnkey] < max then
        --todo
        local costtime = os.time() - self[lastKey]
        local add = math.floor( costtime/resume_time )
        local less = max - self[columnkey]
        if add >=  less then
            --todo
            self[columnkey] = max
            self[lastKey] = os.time()
            if max < 0 then
                max = 0
            end
            return max
        else
            --todo
            if self[columnkey] + add < 0 then
                return 0
            end
            return self[columnkey] + add
        end
    else
        --todo
        if self[columnkey] < 0 then
            self[columnkey] = 0
        end
        return self[columnkey]
    end

end

--pvp胜利
function GBLua:onPVPWinMsg(data )
    local backRank=self.pvp;
    self.pvp=data.data.pvp;
    EventDispatcher.instance():dispatchEvent("onPVPWinUI",{backRank=backRank,newRank=data.data});
end


--pvp失败
function GBLua:onPVPLoseMsg( data)

    local backRank=self.pvp;
    self.pvp=data.data.pvp;
    EventDispatcher.instance():dispatchEvent("onPVPLoseUI",{backRank=backRank,newRank=data.data});

end


--pvp平局
function GBLua:onPVPDrawMsg( data)

    local backRank=self.pvp;
    self.pvp=data.data.pvp;
    EventDispatcher.instance():dispatchEvent("onPVPDrawUI",{backRank=backRank,newRank=data.data});

end

function GBLua:OnPayServerMsg( MsgInfo)

    
    if isBiliBili() then
        SDKManager.instance():TrackEvent({event = "af_purchase"}) --付款结束    
    end


    local data = MsgInfo.data

    
    local itemId = -1
    for k,v in pairs(data.items) do
        self:addItem(k,v)
        itemId = tonumber(k)
    end

    self:InitBuySingle(data.pay_single)
    
    for k,v in pairs(self.Shops) do
        for k2,v2 in pairs(v) do
              if v2.stock_id == data.stock_id then
                    v2.buy_cnt = v2.buy_cnt + 1
              end  
        end
    end 

    local _heros = data.heros
    if _heros~= nil then
        for k,v in ipairs(_heros) do
            self:onNewHero(v)
        end
    end
    

    --SDKManager.instance():onPay(data.stock_id)

    if data.pay_daily ~= nil then
        self.pay.pay_daily = data.pay_daily
    end
    if data.pay_week ~= nil then
        self.pay.pay_week = data.pay_week
    end
    if data.pay_month ~= nil then
        self.pay.pay_month = data.pay_month
    end
    if data.pay_total ~= nil then
        self.pay.pay_total = data.pay_total
    end
    if data.monthly ~= nil then
        self.monthly_card[data.monthly.id]=data.monthly
        --self.pay.monthly = data.monthly
    end
    if data.month_rew ~= nil then
        self.pay.month_rew = data.month_rew
    end
    if data.fundlv_rew ~= nil then
        self.pay.fundlv_rew = data.fundlv_rew
    end
    if data.fundlv_freerew ~= nil then
        self.pay.fundlv_freerew = data.fundlv_freerew
    end
    if data.pay_first ~= nil then
        self.pay.pay_first = data.pay_first
    end



    if table.length(data.items) ~= 0 and data.items ~= nil then
        --发送消息， 显示ui

        --自动打开宝箱
        local auto_open_box={};
        if data.items ~= nil then
            for k, v in pairs(data.items) do
                local itJo = ItemDic.instance():getItemCfgWithId(k)
                if itJo.auto_open ==1 then
                    auto_open_box[tostring(k)] = {
                        count = v;
                    } 
                end
            end
        end
        if table.length(auto_open_box)==1 then

            GBIns:UseTreasureItem(auto_open_box,function (  )
                
            end,function (  )
    
            end)

        else
            EventDispatcher.instance():dispatchEvent("ShowRewards",data); 
        end
    end

    EventDispatcher.instance():dispatchEvent("onPaySuccess",nil);
    EventDispatcher.instance():dispatchEvent("onPayRefeshUI",data);
end

function GBLua:GetShouChongInfo()
    return self.pay.pay_first
end

function GBLua:refeshRoomInfo(data)
    if data~=nil then
        for j=1,#self.room_info do
            if data.rno==self.room_info[j].rno then
                self.room_info[j].bathinfo=data.bathinfo;
            end
        end
    end
end

function GBLua:initRoomInfo(data)
    if data~=nil then
        for i=1,#data do
            local info=data[i];
            if info.bathinfo~= nil then
                local dt=json.decode(info.bathinfo)
                info.bathinfo=dt;
                table.insert( self.room_info,info);
            end
        end
    end
    
end

function GBLua:checkCommandRedPoint()
    if self:getLv() >= SYSLOCK["base"] then
        local center = self:getBuildingByBid(101)
        if center == nil then
            return true
        else
            local room = center:getRoomByRid(10101)
            if room then
                local rewTime = room.rew_time or 0
                if rewTime > 0 then
                    local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(101, center.lv)
                    local outPutItem = JSToItem(lvFuncCfg.output)
                    local capacity = lvFuncCfg.hero_capacity
                    local maxTime = rewTime + lvFuncCfg.output_interval * capacity / outPutItem.count
                    local now = GBIns:GetServerTime()
                    local left2 = maxTime - now
                    local heroOwnCount = 0
                    if left2 < 0 then
                        return true
                    else
                        return false
                    end
                end
            end
        end
    end

    return false
end

function GBLua:checkIsHaveBathRedPoint()
    if self:getLv() >= SYSLOCK["base"] then
        local building = self:getBuildingByBid(104)
        if building then
            for i = 10401, 10403 do
                local room = building:getRoomByRid(i)
                if room then
                    local rewTime = room.rew_time or 0
                    if rewTime > 0 then
                        local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(104, building.lv)
                        local outPuts = JS2Items(lvFuncCfg.output)
                        local index = i % 10
                        local outPutItem = outPuts[index]
                        local capacityStr = lvFuncCfg.hero_capacity
                        local arr = string.split(capacityStr, "|")
                        local capacity = tonumber(arr[index])
                        local maxTime = rewTime + lvFuncCfg.output_interval * capacity / outPutItem.count
                        local now = GBIns:GetServerTime()
                        local left2 = maxTime - now
                        local heroOwnCount = 0
                        if left2 < 0 then
                            return true
                        else
                            return false
                        end
                    end
                end
            end
        end
    end
    return false;
end

function GBLua:checkRestaruantRedPoint()
    if self:getLv() >= SYSLOCK["base"] then
        local building = GBIns:getBuildingByBid(105)
        if building then
            local room = building:getRoomByRid(10501)
            if room then
                local heroNum = #room.heros
                if heroNum > 0 then
                    local rewTime = room.rew_time or 0
                    if rewTime > 0 then
                        local lvFuncCfg = NewBaseBuildConfig.instance():getFuncByLv(105, building.lv)
                        local outPutItem = JSToItem(lvFuncCfg.output)
                        local buding_capacity =lvFuncCfg.buding_capacity
                        local arr = string.split(buding_capacity, "|")
                        local guoMaxNum = tonumber(arr[1])
                        local oneMax = tonumber(arr[2])
                        local capacity = oneMax * guoMaxNum
                        local maxTime = rewTime + lvFuncCfg.output_interval * capacity / heroNum
                        local now = self:GetServerTime()
                        local left2 = maxTime - now
                        if left2 < 0 then
                            return true
                        end
                    end
                end
            end
        end
    end

    return false
end

function GBLua:ClearBathIndex()
    self.needShowPoint ={}
    if #self.needShowPoint~=nil then
        table.Clear(self.needShowPoint)
    end
    return 0
end

function GBLua:checkIsHaveBathRedPointIndex()
    for i=1,#self.room_info do
        local rinfo=self.room_info[i];
        if rinfo.type==1 and rinfo.lv>0 then
            local lv = rinfo.lv;
            local cfg = BaseBuildingDic.instance():getCfgWithId(rinfo.rno)
            local cfg2 = cfg["BuildingFun"][lv]
            local bathtimeTime = cfg2.max_time
            local serverdt = self:GetServerTime()
            local binfo=rinfo.bathinfo;
            for k,v in pairs(binfo) do
                local b_start=v.start;
                local buildno = self.room_info[i].rno -100
                local leftbathTime = bathtimeTime - (serverdt - b_start)
                if leftbathTime<= 0 then
                    if buildno==1 or 2 or 3 then
                        table.insert(self.needShowPoint,buildno)
                    end
                    break
                end
          
            end
        end
    end

    return self.needShowPoint;
end

function GBLua:refreshDynamicProb(data)
    for i=1,#data do
        self.DynamicProb[data[i].pool_id]=data[i];
    end
end

function GBLua:checkIsHaveResaruentRedPoint()

    for i=1,#self.room_info do
        local rinfo=self.room_info[i];
        if rinfo.type==2 and rinfo.lv>0 then

            local lv = rinfo.lv;
            local cfg = BaseBuildingDic.instance():getCfgWithId(rinfo.rno)
            local cfg2 = cfg["BuildingFun"][lv]
            local bathtimeTime = cfg2.max_time

            local output_interval=cfg2.output_interval;--每多少秒产生一个便当

            local serverdt = self:GetServerTime()

            local foodNum=0;
            local binfo=rinfo.bathinfo;
            for k,v in pairs(binfo) do

                --有结束时间的算结束时间
                if v["end"]~= nil then
                    local dt=v["end"]-v["start"];

                    local fn=math.floor(dt/output_interval);
                    if fn>GConfig.foodbox_max then
                        fn=fn
                    end

                    foodNum=foodNum+fn;
                else
                    local dt=serverdt-v["start"];

                    local fn=math.floor(dt/output_interval);
                    if fn>GConfig.foodbox_max then
                        fn=fn
                    end

                    foodNum=foodNum+fn;
                end
            end

            if foodNum>=GConfig.foodbox_max then
                return true;
            end

        end
    end

    return false;
end

--获取服务器时间(秒)
function GBLua:GetServerTime()
    local severtime = os.time() - self.LoginServer_Time
    return severtime
end
--获取服务器日期时间戳(需要计算时区)  用os.date将时间戳转换成日期时需要用到
function GBLua:getServerDateStamp()
    return os.time() - self.loginServerDateDif
end

--获取最新章节
function GBLua:GetCurChapter( )
   local Chapterid =  math.floor( self.cur_stage / 100)
   return Chapterid
end

--获取角色 --
function GBLua:getHeroList()
    return self.heros
end

function GBLua:getHeroById(id)
    for i,v in ipairs(self.heros) do
        if v.hid == id then
            return v
        end
    end
end

function GBLua:initActivity(activity)
    if activity.xb ~= '' then
        activity.xb = json.decode(activity.xb)
    end

    if activity.cumulasign_rew ~= nil then
        activity.cumulasign_rew = json.decode(activity.cumulasign_rew)
    end
    
    if not string.IsNullOrEmpty(activity.xb2) then
        activity.xb2 = json.decode(activity.xb2) --新兵2
    end

    self.activity = activity;

    if not string.IsNullOrEmpty(activity.dcq_shops) then
        self.invShop = json.decode(activity.dcq_shops)
    else
        self.invShop = {}
    end

    if not string.IsNullOrEmpty(activity.xsgift_time) then
        self.activity.xsgift_time = json.decode(activity.xsgift_time)
    else
        self.activity.xsgift_time = {}
    end

    if not string.IsNullOrEmpty(activity.week_quest) then
        self.week_quest = json.decode(activity.week_quest)
    else
        self.week_quest = nil
    end
end

function GBLua:getWeekTaskProgress(id)
    if self.week_quest == nil then
        return 0
    end

    if self.week_quest[tostring(id)] then
        if self.week_quest[tostring(id)].quest_rew then
            return #self.week_quest[tostring(id)].quest_rew
        else
            return 0
        end
    else
        return 0
    end
end

function GBLua:canGetWeekTaskReward(id)
    if self.week_quest == nil or self.week_quest[tostring(id)] == nil then
        return false
    end

    if self:didWeekTaskRewardGot(id) then
        return false
    end

    local act = nil
    if id == 301 then
        act = ActiveConfig.expWeekQuestCfg
    elseif id == 302 then
        act = ActiveConfig.goldWeekQuestCfg
    end

    if act == nil then
        return false
    end

    local progress = self:getWeekTaskProgress(id)
    if progress < tonumber(act.qq_days) then
        return false
    else
        return true
    end
end

function GBLua:didWeekTaskRewardGot(id)
    if self.week_quest == nil then
        return false
    end

    if self.week_quest[tostring(id)] then
        return tonumber(self.week_quest[tostring(id)].qq_rewstate) == 1
    else
        return false
    end
end

function GBLua:doWeekTaskDayRewardGet(id, day)
    if self.week_quest == nil then
        return false
    end

    if self.week_quest[tostring(id)] then
        if self.week_quest[tostring(id)].quest_rew then
            for k, v in pairs(self.week_quest[tostring(id)].quest_rew) do
                if tonumber(v) == day then
                    return true
                end
            end
            return false
        else
            return false
        end
    else
        return false
    end
end

function GBLua:getWeekTaskDailyReward(tag, day, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Activity/getWeekQuestRewards",
        {act_id = tag, day = day},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    if obj.week_quest ~= nil then
                        self.week_quest = obj.week_quest
                    end

                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end
                    EventDispatcher.instance():dispatchEvent("ShowRewards",obj);

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:getWeekQuestReward(tag, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Activity/getWeekQuestQuanqinRewards",
        {act_id = tag},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    if obj.week_quest ~= nil then
                        self.week_quest = obj.week_quest
                    end

                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end
                    EventDispatcher.instance():dispatchEvent("ShowRewards",obj);

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:initServerZone(zone)
    if zone ~= nil then
        self.serverZone = zone * 3600
    end
    if self.serverZone == nil then
        self.serverZone = 7 * 3600
    end
end

function GBLua:getActivity()
    return self.activity;
end

function GBLua:getXb(_type)
    if _type == 102 then
        return self.activity.xb2;
    end
    return self.activity.xb;
end

function GBLua:initActivityCfg(actCfg)
    if actCfg ~= nil then
        LuaFramework.FileUtil.Instance:SaveFile(  json.encode(actCfg)  , "act.txt");
    end
end





--初始化商店
function GBLua:Initshop(shop)

    self.Shops = {};
    for i=1,30 do
        self.Shops[tostring(i)] = {} 
    end

    for k,v in pairs(shop) do
        local pjo = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if pjo and tonumber(pjo.shop_id) == tonumber(v.shop_id) then
            if self.Shops[tostring(v.shop_id)] == nil then
                self.Shops[tostring(v.shop_id)] = {}
            end
            table.insert( self.Shops[tostring(v.shop_id)], v)
        end
    end
end

function GBLua:resetShopWithId(sid, shop)
    if self.Shops[tostring(sid)] then
        table.Clear(self.Shops[tostring(sid)])
    else
        self.Shops[tostring(sid)] = {}
    end

    for k, v in pairs(shop) do
        local pjo = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if pjo and tonumber(pjo.shop_id) == tonumber(v.shop_id) then
            table.insert(self.Shops[tostring(sid)], v)
        end
    end
end

--获取商店道具列表
function GBLua:getShop(index)
    return self.Shops[tostring(index)]
end

function GBLua:initHeros(heros)
    
    self.heros = {}
    self.sdkBathTrigger = false
    for k,_hdata in pairs(heros) do
        local hero = Hero:New( _hdata ,self )
        if not self.sdkBathTrigger and hero.bathing ~= nil then
            self.sdkBathTrigger = true
        end
        table.insert(self.heros , hero) 
    end

    self.sdkHeroTrigger = math.floor(#self.heros/5)
    if self.sdkHeroTrigger > 5 then
        self.sdkHeroTrigger = 5
    end
end

function GBLua:onNewHero(_hdata)
    local hero = Hero:New( _hdata ,self )
    table.insert(self.heros , hero) 
    return hero
end

function GBLua:getHeroWithId(_id)
    for k,hero in pairs(self.heros) do
        if hero.id == _id then
            return hero;
        end
    end
    return nil;
end

function GBLua:getHeroWithHeroId(_hid)
    for k, hero in ipairs(self.heros) do
        if hero.hid == _hid then
            return hero;
        end
    end
    return nil;
end


function GBLua:isSpecialLetterEnable()
    self.letter1=self:GetSpecialMail(1);--K的信
    self.letter2=self:GetSpecialMail(2);--大头的信
    if self.letter1 == nil and self.letter2 == nil then
        return false
    else
        return true
    end
end

function GBLua:isMothSignEnable()
    --last_signday
    if self.isMonthSignOpen == false then
        return
    end

    if string.IsNullOrEmpty(self.activity.last_signday) then
        return true
    end
    local time = os.date("%Y%m%d",self:getServerDateStamp())
    return tonumber(self.activity.last_signday) < tonumber( time )
end

--月签到
function GBLua:mothSign( onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Activity/mothSign",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.items

                    for k,v in pairs(items) do
                        self:addItem(k,v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    self.activity.moth_signdays = self.activity.moth_signdays + 1
                    local time = os.date("%Y%m%d",self:getServerDateStamp())
                    self.activity.last_signday = time
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )


end

--月签到
function GBLua:getCumulativeSignReward(num, onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Activity/getCumulativeSignReward",
        {cumulative_num =num},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.rewards

                    for k,v in pairs(items) do
                        self:addItem(k,v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    self.activity.cumulasign_rew = obj.cumulasign_rew
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )


end


--领取类活动请求
function GBLua:getDailyRewards(act_k, onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Activity/dailyRewards",
        {act_key=act_k},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.items
                    self.activity[act_k] = obj.time

                    if obj.yy_receive ~= nil then
                        self.activity.yy_receive = tonumber(obj.yy_receive)
                    end

                    if obj.yy_receive_ver ~= nil then
                        self.activity.yy_receive_ver = tonumber(obj.yy_receive_ver)
                    end

                    for k,v in pairs(items) do
                        self:addItem(k,v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

--investigate shop 调查商店
function GBLua:getInvCntByIdAndLimitType(id, limitType)
    if self.invShop[""..limitType] == nil then
        return 0
    end

    if self.invShop[""..limitType][""..id] == nil then
        return 0
    end

    return self.invShop[""..limitType][""..id]
end

function GBLua:buyInvestigateItem(id, buy_count,onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Activity/buyDcQuestShop",
        {id = id,
        buy_count=buy_count},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj;
                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end
                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    --自动打开宝箱
                    local auto_open_box={};
                    if obj.rewards ~= nil then
                        for k, v in pairs(obj.rewards) do
                            local itJo = ItemDic.instance():getItemCfgWithId(k)
                            if itJo.auto_open ==1 then
                                auto_open_box[tostring(k)] = {
                                    count = v;
                                }  
                            end
                        end
                    end

                    
                    if table.length(auto_open_box)==1 then

                        GBIns:UseTreasureItem(auto_open_box,function (  )
                            
                        end,function (  )
                
                        end)

                        onsuccess()
                    else
                        

                        --发送消息， 显示ui
                        local d = {} 
                        d.rewards = obj.rewards
                        d.heros = obj.heros

                        EventDispatcher.instance():dispatchEvent("ShowRewards", d);

                    end
                    


                    self.invShop = obj.dcq_shops
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild();
                end
            end
        end
    )
end

function GBLua:getChapterReward(cid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Battle/getChapterRewards",
        {id = cid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj;
                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    self.chapterRewards = obj.chapter_rews
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild();
                end
            end
        end
    )
end

function GBLua:checkChapterReward(cid)
    if self.chapterRewards == nil then
        return false
    end

    for k, v in pairs(self.chapterRewards) do
        if tonumber(v) == tonumber(cid) then
            return true
        end
    end
    return false
end

--更改队伍名
function GBLua:saveTeamName( _nickname ,idx, onsuccess , onfaild )
    -- body
    NetMgr:RequestAPI( 
        "Team/saveTeamName",
        {name=_nickname,
        idx=idx},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..resp.DataAsText)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.teamnames[idx]=_nickname;
                    
                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

--更改昵称
function GBLua:resetNickName( _nickname , onsuccess , onfaild )
    -- body
    if _nickname == self.nickname then
        EventDispatcher.instance():dispatchEvent("ShowErrorBox", 20027);
        onfaild()
        return;
    end
    NetMgr:RequestAPI( 
        "User/resetNickName",
        {nickname=_nickname},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else

                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                
                -- local data_txt = Util.Decompress(resp.Data);
                -- print("data_txt:"..resp.DataAsText)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then 
                    local obj = data.obj
                    if string.IsNullOrEmpty(self.nickname) and (not UnityEngine.Application.isEditor) then
                        SDKManager.instance():onRegister()--完成注册
                        SDKManager.instance():CreateRole(obj.nickname,self.id)--创建角色
                        SDKManager.instance():onLogin(self.id,obj.nickname)--登录
                    end
                    self.nickname = obj.nickname
                    self.nickname_num = obj.nickname_num

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end

                
                    
                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end
--更改头像
function GBLua:resetHead( _head , onsuccess , onfaild )
    if _head == self.head then
        EventDispatcher.instance():dispatchEvent("ShowErrorBox", 20029);
        onfaild()
        return;
    end
    NetMgr:RequestAPI( 
        "User/resetHead",
        {head=_head},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.head = obj

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild();
                end
            end
        end
    )
end
--更改头像框
function GBLua:resetFhead( _fhead , onsuccess , onfaild )
    if _fhead == self.fhead then
        EventDispatcher.instance():dispatchEvent("ShowErrorBox", 20029);
        onfaild("")
        return;
    end
    NetMgr:RequestAPI( 
        "User/resetHeadFrame",
        {fhead=_fhead},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.fhead = obj

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild();
                end
            end
        end
    )
end
--更改看板
function GBLua:resetPanelHero( _panel_hero , onsuccess , onfaild )
    if _panel_hero == self.panel_hero then
        onfaild("看板未修改")
        return;
    end
    
    self.panel_hero = _panel_hero;
    onsuccess()


    NetMgr:RequestAPI( 
        "User/resetPanelHero",
        {heroid =_panel_hero, pre_succ = 1},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end
--更改称号
function GBLua:resetTitle( _title , onsuccess , onfaild )
    NetMgr:RequestAPI( 
        "User/resetTitle",
        {title=_title},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.title = obj

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:initTeams(_teams)
    -- body
    -- self.teams = _teams
    self.teams = {}
    self.team8 = _teams["team8"]

    --[[for k,v in pairs(self.team8) do
        if v==nil then
            self.teams["team8"] = {-1, -1, -1, -1}
        end
    end
    --]]
    for i=1,7 do
        if _teams["team"..i] ~= nil then
                self.teams["team"..i] = json.decode(_teams["team"..i]);        
        else
            self.teams["team"..i] = {-1, -1, -1, -1}
        end
        
        if _teams["skill"..i] ~= nil then
            self.teams["skill"..i] = json.decode(_teams["skill"..i]);
        else
            self.teams["skill" .. i] = {}
        end
    end

    self.teamnames = {}
    for i=1,5 do
        local teamName=_teams["tname"..i];
        if teamName=="" then
            teamName=GetUITransTex(10063).." 0" .. i;
        end
        table.insert( self.teamnames, teamName)
    end

    if not string.IsNullOrEmpty(_teams["team8"]) then
        self.teams["team8"] = json.decode(_teams["team8"]);
    else
        self.teams["team8"] = {-1, -1, -1, -1}
    end

    if not string.IsNullOrEmpty(_teams["skill8"])then
        self.teams["skill8"] = json.decode(_teams["skill8"]);
    else
        self.teams["skill8"] = {}
    end
    if not string.IsNullOrEmpty(_teams["edit_team5"]) then
        self.teams["team5"] = json.decode(_teams["edit_team5"]);
    else
        self.teams["team5"] = {-1, -1, -1, -1}
    end

    if not string.IsNullOrEmpty(_teams["edit_skill5"])then
        self.teams["skill5"] = json.decode(_teams["edit_skill5"]);
    else
        self.teams["skill5"] = {}
    end

    if not string.IsNullOrEmpty(_teams["edit_asyn_pos"]) then
        self.teams["pos5"] = json.decode(_teams["edit_asyn_pos"])
    else
        self.teams["pos5"] = nil
    end 
    

    if self.teams["team1"][4] ~= -1 then
        UnityEngine.PlayerPrefs.SetInt(self.id.."Team4Setted", 1)
    end
    self.teams["tower"] = json.decode(_teams["tower"]);
    self.teams["skillt"] = json.decode(_teams["skillt"]);
end

function GBLua:getTeamNameByIdx(idx) 
    if idx <= 5 then
        return self.teamnames[idx]
    end

    if idx == 7 then
        return GetUITransTex(11220)
    elseif idx == 10 then
        return GetUITransTex(11221)
    end
end

function GBLua:initHands(_head_unlock, _fhead_unlock, _title_unlock)
    self.portrait = {}
    for i,v in ipairs(_head_unlock) do
        self.portrait["portrait"..v] = v
    end
    for i,v in ipairs(_fhead_unlock) do
        self.portrait["portrait"..v] = v
    end
    for i,v in ipairs(_title_unlock) do
        self.portrait["portrait"..v] = v
    end
end

function GBLua:getPortraitWithId(_id)
    return self.portrait['portrait'.. _id];
end

function GBLua:initShili(shili_list)
    --shili
    --self.shili = shili_list;

    self.shili = {}

    for k,v in pairs(shili_list) do
        --[[self.shili[ tostring(v.shili) ] = v;
        self.shili[ tostring(v.shili) ].rewards = json.decode(self.shili[ tostring(v.shili) ].rewards);]]
        self:onNewJibanData(v);
    end

end

function GBLua:onNewJibanData( data)
    -- body
    
    self.shili[ tostring(data.shili) ] = data;
    if data.rewards ~= nil then
        self.shili[ tostring(data.shili) ].rewards = json.decode(data.rewards);
    else
        self.shili[ tostring(data.shili) ].rewards = {}
    end
    
    --onNewJiban

end
function GBLua:onNewJiban( datalist)
    -- body
    for k,v in pairs(datalist.data) do
        self:onNewJibanData(v);
    end
    --onNewJiban

end

function GBLua:onPortraitChange(datalist)
    if datalist.data.head_unlock~=nil then
        self.portrait["portrait"..datalist.data.head_unlock] = datalist.data.head_unlock
    end
    if datalist.data.fhead_unlock~=nil then
        self.portrait["portrait"..datalist.data.fhead_unlock] = datalist.data.fhead_unlock
    end
    if datalist.data.title_unlock~=nil then
        self.portrait["portrait"..datalist.data.title_unlock] = datalist.data.title_unlock
    end
end

function GBLua:getShiliWithId(_id)
    return self.shili[ tostring(_id) ]
end

function GBLua:updateShili( list )

    for k,v in pairs(list) do
        self.shili[ tostring(v.shili) ] = v;
        if v.rewards ~= nil then
            self.shili[tostring(v.shili)].rewards = json.decode(v.rewards)
        end
    end

end

function GBLua:initStages(stagelist)

    for k,v in pairs(stagelist) do
        self:resetStage(v, true);
    end
    
end

function GBLua:initDailyChapters(_chapters)
    self.dailychapters = {}

    local chapters = json.decode(_chapters)
    for k,v in pairs(chapters) do
        self.dailychapters[tonumber(k)] = v
    end  
end
function GBLua:getinitDaily(_id)
    return self.dailychapters[_id] + self:getItemCountById(2301 + _id % 10)
end

function GBLua:resetStage(_stage, isinit)
    
    if self.stagelist == nil then
        self.stagelist = {}
    end

    if _stage.sub_story~= nil then 
        _stage.Sub_story=json.decode(_stage.sub_story);
    end

    if not isinit then
        local oldStage = self.stagelist["stage_".._stage.stageid]
        local oldPlayed = 0
        if oldStage ~= nil then
            oldPlayed = oldStage.played
        end
        if oldPlayed == 0 and _stage.played == 1 then
            SDKManager.instance():onPvePass(_stage.stageid)
            self:checkCondGift(1, _stage.stageid)
        end
    end
    self.stagelist["stage_".._stage.stageid] = _stage;
end

function GBLua:getStageWithSId(_id)
    if self.stagelist == nil then
        return nil;
    end

    return self.stagelist["stage_".._id];
end

function GBLua:doesPuppetOpen( )
    -- do 
    --     return self:getLv() >= SYSLOCK["NRTA"]
    -- end
    
    return self:getLv() >= SYSLOCK.NRTA and not self:IsStageDone(215)
end

function GBLua:doesPVPOpen( )
    -- do 
    --     return self:getLv() >= SYSLOCK["NRTA"]
    -- end
    
    return self:getLv() >= SYSLOCK.RTA and not self:IsStageDone(215)
end

--没过返回true， 过了返回false
function GBLua:IsStageDone(_id)
    if _id == nil then
        return true
    end

    local stage = self:getStageWithSId(_id)
    if stage == nil then
        return true
    end
    return (tonumber(stage.cond1) < 1);
end

function GBLua:canStageRepeat(id)
    if id == nil then
        return
    end

    if inWhiteList() then
        return true
    end

    --[[
    if self:IsStageDone(110) then
        return false
    end
    ]]


    if self:IsStageDone(id) then
        return false
    end

    local stage = self:getStageWithSId(id)

    local stageCfg = StageConfig.instance():getCfgWithId(id)
    local stype = stageCfg.stype or 1
    local canArr = {1, 3, 4, 5, 6, 7, 8}
    if table.indexOf(canArr, stype) == nil then
        return false
    end

    if string.IsNullOrEmpty(stageCfg.cond1) then
        return true
    end

    return ((tonumber(stage.cond2) or 0) > 0);
end

function GBLua:isStageUnlock(_id)
    local scfg = StageConfig.instance():getCfgWithId(_id);
    
    if scfg == nil then
        return false
    end

    if scfg.chapter ~= nil and scfg.stype == 1 and scfg.chapter < 100 then
        if scfg.chapter > MAXCHAPTER then
            return false
        end
    end

    if scfg.unlock == nil or scfg.unlock == "" then
        return true;
    else
        for v in string.gmatch(scfg.unlock, "%d+") do
            local stage = self:getStageWithSId(v);
            if stage ~= nil and tonumber(stage.cond1) >= 1 then
                return true;
            end
        end
    end
    
    return false;
end

function GBLua:initFinishedQuests(_list)
    -- body
    self.finished_quest = _list;
end

function GBLua:isQuestFinished( _qstid )
    for k,v in pairs(self.finished_quest) do
        --print(k,v)
        if _qstid == v then
            return true;
        end
    end
    return false;
end

function GBLua:GetShowQuests()
    local ShowQuestDic = {}
    local QuestJODic = QuestJODic.instance()
    local Quests = QuestJODic.cfgs

    for k,v in pairs(Quests) do
        if v.cond == nil or v.cond == "" then
            local IsInDic = self:CheckQuestInDic(v.id)
            local isFinished = self:isQuestFinished(v.id)
            if v.type == 1 and v.goal == 2 and not string.IsNullOrEmpty(v.show_cond) then
                local needAdd = false
                if not IsInDic then
                    if not self:isQuestFinished(tonumber(v.show_cond)) then
                        local preQ = self:getQuestWithQid(tonumber(v.show_cond))
                        if preQ ~= nil and preQ.state > 0 then
                            needAdd = true
                        end
                    else
                        needAdd = true
                    end
                end
                if (not(isFinished) and not(IsInDic)) and needAdd then
                    local quest = {}
                    quest["id"] = v.id
                    quest["qid"] = v.id
                    quest["num"] = 0
                    quest["state"] = 0
                    table.insert( ShowQuestDic, quest )   
                end
            elseif (not(isFinished) and not(IsInDic)) then
                local quest = {}
                quest["id"] = v.id
                quest["qid"] = v.id
                quest["num"] = 0
                quest["state"] = 0
                table.insert( ShowQuestDic, quest )   
            end
        end
    end

    if self.quests ~= nil then
        for k,v in pairs(self.quests) do
            table.insert( ShowQuestDic, v )
        end    
    end
       


    return ShowQuestDic
end

function GBLua:getQuestListByType(qType)
    local QuestJODic = QuestJODic.instance()
    local list = {}
    for k, v in pairs(self.quests) do
        local qjo = QuestJODic:getCfgWithId(v.qid)
        if qjo and qjo.type == qType then
            table.insert(list, v)
        end
    end

    if qType == 16 then
        for k, v in pairs(self.finished_quest) do
            local qjo = QuestJODic:getCfgWithId(v)
            if qjo and qjo.type == qType then
                local data = {
                    id = 0,
                    qid = v,
                    num = qjo.goal_val,
                    state = 4
                }
                table.insert(list, data)
            end
        end
    end

    return list
end

--成长任务
function GBLua:GetShowLvUpQuests()
    local ShowQuestDic = {}
    local QuestJODic = QuestJODic.instance()
    local Quests = QuestJODic.cfgs

    for k,v in pairs(Quests) do
        if v.cond == nil or v.cond == "" then
            local IsInDic = self:CheckQuestInDic(v.id)
            local isFinished = self:isQuestFinished(v.id)
            if v.type == 14 and (not(isFinished) and not(IsInDic)) then
                local quest = {}
                quest["id"] = v.id
                quest["qid"] = v.id
                quest["num"] = 0
                quest["state"] = 0
                table.insert( ShowQuestDic, quest )   
            end
        end
    end

    if self.quests ~= nil then
        for k,v in pairs(self.quests) do
            table.insert( ShowQuestDic, v )
        end    
    end

    return ShowQuestDic
end

--Boss战斗任务
function GBLua:GetShowBossQuests()
    local ShowQuestDic = {}
    local QuestJODic = QuestJODic.instance()
    local Quests = QuestJODic.cfgs

    for k,v in pairs(Quests) do
        if v.cond == nil or v.cond == "" then
            local IsInDic = self:CheckQuestInDic(v.id)
            local isFinished = self:isQuestFinished(v.id)
            if v.type == 20 and (not(isFinished) and not(IsInDic)) then
                local quest = {}
                quest["id"] = v.id
                quest["qid"] = v.id
                quest["num"] = 0
                quest["state"] = 0
                table.insert( ShowQuestDic, quest )   
            end
        end
    end

    if self.quests ~= nil then
        for k,v in pairs(self.quests) do
            table.insert( ShowQuestDic, v )
        end    
    end

    return ShowQuestDic
end

function GBLua:CheckQuestInDic(id)
    for k,v in pairs(self.quests) do
        if v.qid == id then
            return true
        end
    end

    return false
end

function GBLua:initQuests(qstlist)
    -- body
    self.quests = {}
    self.allquests = {}

    for k,v in pairs(qstlist) do
        --table.insert(self.quests,v);
        self.quests['id'..v.id] = v;
    end
    for k,v in pairs(qstlist) do
        --table.insert(self.quests,v);
        table.insert(self.allquests,v)
    end



end

function GBLua:getQuestWithQid( _qid )
    -- body
    for k,v in pairs(self.quests) do
        if _qid==v.qid then
            return v;
        end
    end
end
function GBLua:getFinishedQuestWithQid( _qid )
    -- body
    for k,v in pairs(self.finished_quest) do
        if _qid==v then
            return v;
        end
    end
end

function GBLua:getQuestWithId( _id )
    -- body
    return self.quests['id'.._id];
end

function GBLua:deleteQuestWithId(_id)
    -- body
    self.quests['id'.._id] = nil
end

function GBLua:onQuestChange(data)
    local CompleteQuestList = {}--创建一个完成的任务表
    local newQuestList = {}
    local _list = data.data; 
    for k,qst in pairs(_list) do 
        local quest = {}
        quest["id"] = tonumber(qst.id);
        quest["qid"] = tonumber(qst.qid);
        quest["state"] = tonumber(qst.state) or 0;
        quest["num"] = tonumber(qst.num);
        local qType = tonumber(qst.type) or 0;
        local v = self:getQuestWithId( quest.id ) 
        if v ~= nil then 
            
            self.quests['id'..quest.id] = quest; 
            --print("onSigleQuestChange");
            EventDispatcher.instance():dispatchEvent("onSigleQuestChange",quest.id);--任务修改消息
            if quest.state == 1 or (qType == 15 and quest.state == 2) then
                --成就第一次完成消息
                local doInsert = true

                if ActiveConfig:isActiveOpen(ActiveEnum.XB) then
                    local huodong = nil
                    local questCfgs = ActiveConfig:getXinbingQuestCfg() or {}
                    local questCfgs2 = ActiveConfig:getXinbingQuestCfg(102) or {}
                    local qcfg = nil
                    for k, v in pairs(questCfgs) do
                        if k == quest.qid then
                            qcfg = v;
                            huodong = ActiveConfig:getXinbingCfg()
                            break
                        end
                    end
                    if qcfg == nil then
                        for k, v in pairs(questCfgs2) do
                            if k == quest.qid then
                                qcfg = v;
                                huodong = ActiveConfig:getXinbingCfg(102)
                                break
                            end
                        end
                    end
                    if qcfg then
                        if self:getLv() < SYSLOCK.novice then
                            doInsert = false
                        else
                            local start_time = huodong.start
                            local now_time = GBIns:GetServerTime()
                            --活动过去了多少天
                            local pass_days = getDaysBetweenDate(start_time,now_time) + 1
                            --天数解析
                            local regStr = qcfg.begin
                            local regTb = CovertStrToTable(regStr)
                            if (regTb.k == "reg" and tonumber(regTb.v) and tonumber(regTb.v) > GBIns.reg_days) or
                            (regTb.k == "days" and tonumber(regTb.v) and tonumber(regTb.v) > pass_days ) then
                                doInsert = false
                            end
                        end
                    end
                end

                if doInsert then
                    table.insert( CompleteQuestList, quest.id )
                end
            end
        else
            self.quests['id'..quest.id] = quest;
            --print("onNewQuest");
            table.insert( newQuestList, quest.id )
            
        end
    end
    if #newQuestList > 0 then
        EventDispatcher.instance():dispatchEvent("onNewQuest",newQuestList);--任务新增消息 
    end
    
    if #CompleteQuestList ~= 0 then
        EventDispatcher.instance():dispatchEvent("onQuestComplete",CompleteQuestList);
    end
end

function GBLua:completeAllQuest(_type,onsuccess,onfaild)
    NetMgr:RequestAPI( 
        "Quest/completeAll",{type = _type},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    for k,v in pairs(data.obj.finish_quest) do
                        local quest = self:getQuestWithId(v.id)
                        if v.state == 3 then
                            table.insert( self.finished_quest, quest.qid)
                            self:deleteQuestWithId(v.id) 
                        else
                            quest.state = v.state
                        end
                    end

                    local rewards = obj.rewards

                    for k,v in pairs(rewards) do
                        self:addItem(k,v)
                    end

                    if obj.quest_growup ~= nil then
                        self.quest_growup=obj.quest_growup
                    end

                    local new_quest = obj.new_quest;
                    local tmp = {};
                    tmp.data = new_quest
                    self:onQuestChange(tmp);

                    --发送消息， 显示ui
                    --EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    self:resetQuest()
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:checkSpecialQuest()
    local iconCfg = PortraitConfig.instance().specialCfgs
    local questCfg = QuestJODic.instance().specialCfgs
    local questAccomplished = {}
    for k, v in pairs(questCfg) do
        --check on get new hero
        local quest = self:getQuestWithQid(v.id)
        if quest == nil or quest.state == 0 then
            if v.goal == 252 then
                local heros = string.split(v.var, "&")
                local finished = true
                for _, hid in pairs(heros) do
                    local hero = self:getHeroWithHeroId(tonumber(hid))
                    if hero == nil then
                        finished = false
                    end
                end
                if finished then
                    table.insert(questAccomplished, v.id)
                end
            elseif v.goal == 2 then
                if not self:IsStageDone(v.var) then
                    table.insert(questAccomplished, v.id)
                end
            elseif v.goal == 246 then
                local stage = self:getStageWithSId(tonumber(v.var))
                if stage and stage.cond2 > 0 then
                    table.insert(questAccomplished, v.id)
                end
            end
        end   
    end

    for k, v in pairs(iconCfg) do
        --check on get new hero
        local qid = self:getPortraitWithId(v.id)
        if qid == nil then
            if v.goal == 252 then
                local heros = string.split(v.var, "&")
                local finished = true
                for _, hid in pairs(heros) do
                    local hero = self:getHeroWithHeroId(tonumber(hid))
                    if hero == nil then
                        finished = false
                    end
                end
                if finished then
                    table.insert(questAccomplished, v.id)
                end
            end
        end   
    end

    if #questAccomplished > 0 then
        self:finishSpecialQuest(json.encode(questAccomplished))
    end
end

function GBLua:finishSpecialQuest(questAccomplished)
    local pms = {}

    NetMgr:RequestAPI( 
        "Quest/specialQuest",
        {quest_id = questAccomplished, pre_succ = 1},
        function(resp)
            if resp == nil then
                
            else
                print("finishSpecialQuest data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("finishSpecialQuest data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then

                end
            end
        end
    )
end


function GBLua:dressFenjie(_dresses,onsuccess,onfaild)



    --print("_mid_mid_mid_mid:".._mid);  
    NetMgr:RequestAPI( 
        "Dress/dressFenjie",
        {dress=json.encode(_dresses)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    --刷新道具
                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:addItem(k,v)
                        end
                    end
                    --删除本地礼装
                    for k,v in pairs(_dresses) do
                        local useDress  = self:getDressById(v.id)
                        useDress:UpdateHeroid(nil)
                        useDress:UpdateTowerHeroid(nil)
                        self:removeDress(v.id);
                    end
                    
                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

                

            end
        end
    )
end


function GBLua:heroLvUp(_items,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);  
    NetMgr:RequestAPI( 
        "Item/UseExpItem",
        {items=json.encode(_items)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;


                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local _hero=self:getHeroWithHeroId(obj.hid)
                    if _hero ~= nil then
                        _hero.lv=obj.lv
                        _hero.exp=obj.exp
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

                

            end
        end
    )
end

function GBLua:getOptionalGift(itemId, selectArr, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Item/getOptionalGiftItem",
        {item = itemId, optional = selectArr},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end  
    
                    if obj.rewards ~= nil then
                        for k,v in pairs(obj.rewards) do
                            self:addItem(k,v)
                        end
                    end
    
                    if obj.heros ~= nil then
                        for k,v in pairs(obj.heros) do
                            self:onNewHero(v);
                        end
                    end
    
                    self:sdkCheckHero()
                    
                    if obj.dress ~= nil then
                        for k,v in pairs(obj.dress) do
                            self:onNewDress(v);
                        end
                    end
                    --发送消息， 显示ui
                    local d = {} 
                    d.rewards = obj.rewards
                    d.heros = obj.heros
                    d.dress = obj.dress
    
                    EventDispatcher.instance():dispatchEvent("ShowRewards", d);
                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else

                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:UseGeneralCoreItem(_items,onsuccess,onfaild)

    --print("_mid_mid_mid_mid:".._mid);  
    NetMgr:RequestAPI( 
        "Item/UseGeneralCoreItem",
        {items=json.encode(_items)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                

            else
                
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;


                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local _hero=self:getHeroWithHeroId(obj.hid)
                    if _hero ~= nil then
                        _hero.lv=obj.lv
                        _hero.exp=obj.exp
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

                

            end
        end
    )
end

--合成/分解角色
function GBLua:HechengHero(_items,onsuccess,onfaild)
    NetMgr:RequestAPI( 
        "Item/UsePieceItem",
        {items=json.encode(_items)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
            else
                
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;


                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:addItem(k,v)
                        end
                    end
                    
                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end
                    
                    self:sdkCheckHero()

                    if onsuccess ~= nil then
                        --发送消息， 显示ui
                        --EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

                

            end
        end
    )
end

--使用宝箱类道具
function GBLua:UseTreasureItem(_items,onsuccess,onfaild)
    NetMgr:RequestAPI( 
        "Item/UseTreasureItem",
        {items=json.encode(_items)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:addItem(k,v)
                        end
                    end

                    --可能兑换处纪年
                    if obj.dress ~= nil then
                        for k,_dress in pairs(obj.dress) do
                            self:onNewDress(_dress);
                        end
                    end

                    
                    if obj.physic and obj.physic_left then
                        self:resetPhysicLeftTime(obj.physic, obj.physic_left)
                    end

                    if onsuccess ~= nil then
                        --发送消息， 显示ui
                        EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end
            end
        end
    )
end

function GBLua:heroStarUpNew(hid, items, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Hero/starUp2",
        {hid = hid, items = items},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;


                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local _hero=self:getHeroWithHeroId(obj.hid)
                    if _hero ~= nil then
                        _hero.star2 = obj.star
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:heroStarUp(_hid,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);
    NetMgr:RequestAPI( 
        "Hero/starUp",
        {heros=_hid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;


                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local _hero=self:getHeroWithHeroId(obj.hid)
                    if _hero ~= nil then
                        _hero.star=obj.star
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end


function GBLua:heroChangeSkin(_hid,_itemId,skinId,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);

    --直接处理
    local _hero=self:getHeroById(_hid)
    if _hero ~= nil then
        _hero.skin= skinId
    end
    if onsuccess ~= nil then
        onsuccess(obj);
    end

    NetMgr:RequestAPI( 
        "Hero/changeSkin",
        {heroid=_hid,
        itemid=_itemId,
        pre_succ = 1},--不转菊花
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    
                    local _hero=self:getHeroById(obj.hid)
                    if _hero ~= nil then
                        _hero.skin=obj.skin
                    end

                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end


function GBLua:heroUnlockSkill(_hid,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);
    NetMgr:RequestAPI( 
        "Hero/skillUnlock",
        {heroid =_hid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local _hero=self:getHeroWithHeroId(obj.heroid)
                    if _hero ~= nil then
                        --技能
                        if obj.upskill== 1 then
                            _hero.skill_level=obj.afterLv
                        end
                        --大招
                        if obj.upskill== 2 then
                            _hero.ult_level=obj.afterLv
                        end
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end


function GBLua:heroChooseSkill2(_hid,_sid,_slv,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);
    NetMgr:RequestAPI( 
        "Hero/skillChoice2",
        {heroid =_hid,
        skillid=_sid,
        skill_level=_slv},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _hero=self:getHeroWithHeroId(obj.heroid)
                    if _hero ~= nil then
                        _hero.skillid1 = obj.skillid1;
                        _hero.skillid2 = obj.skillid2;
                        _hero.skillid3 = obj.skillid3;
                    end
                    


                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:unlockHeroUltSkill(hid, unlockId, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Hero/skillUltUnlock",
        {heroid = hid, unlock_id = unlockId},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local _hero=self:getHeroWithHeroId(obj.heroid)
                    if _hero ~= nil then
                        --技能
                        _hero.ult_skills = json.decode(obj.ult_skills)
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end


function GBLua:heroUnlockSkill2(_hid,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);
    NetMgr:RequestAPI( 
        "Hero/skillUnlock2",
        {heroid =_hid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local _hero=self:getHeroWithHeroId(obj.heroid)
                    if _hero ~= nil then
                        --技能
                        _hero.skill_level2=obj.afterLv
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end


function GBLua:heroChooseSkill(_hid,_cid,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);
    NetMgr:RequestAPI( 
        "Hero/skillChoice",
        {heroid =_hid,
        contentid=_cid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _hero=self:getHeroWithHeroId(obj.heroid)
                    if _hero ~= nil then
                        _hero.cskill1 = obj.cskill1;
                        _hero.cskill2 = obj.cskill2;
                        _hero.cskill3 = obj.cskill3;
                    end


                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end


function GBLua:upgradeDressLv(onloading, onsuccess, onfaild, pms)


    NetMgr:RequestAPI( 
        "Dress/dressLvUp",
        {dress_id =pms.id,
        to_level=pms.aimLv},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local dressItem = self:getDressById(pms.id);
                    dressItem.lv = obj.lv;


                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )


end

function GBLua:upgradeDressStar(onloading, onsuccess, onfaild, pms)


    NetMgr:RequestAPI( 
        "Dress/dressStarUp",
        {dress_id =pms.id,
        cost=pms.useId},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local dressItem = self:getDressById(pms.id);
                    dressItem.star = obj.star;
                    
                    local useDress  = self:getDressById(pms.useId)
                    useDress:UpdateHeroid(nil)
                    useDress:UpdateTowerHeroid(nil)
                    useDress = nil

                    self:removeDress(pms.useId);


                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )

end

function GBLua:refreshDressAttr(onloading, onsuccess, onfaild, pms)

    NetMgr:RequestAPI(
        "Dress/dressRefresh",
        {dress_id =pms.id,
        is_affix=0,
        lock=json.encode(pms.lockstate)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local dressItem = self:getDressById(pms.id);    

                    dressItem.h_rank = obj.h_rank ;
                    dressItem.a_rank =obj.a_rank;
                    dressItem.d_rank = obj.d_rank;
                    dressItem.d2_rank = obj.d2_rank;

                    

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )


end

function GBLua:refreshDressCZ(onloading, onsuccess, onfaild, pms)
    NetMgr:RequestAPI( 
        "Dress/dressRefresh",
        {dress_id =pms.id,
        is_affix=1},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    
                    local dressItem = self:getDressById(pms.id);    
                    dressItem.affix = obj.affix;
                    

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:pullPvpRank(onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Ranking/getPvpRanking",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    self:setPvpRank(obj);
                    
                    if onsuccess ~= nil then
                        onsuccess();
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:setPvpRank(obj)
    self.myPvpRank=obj.myrank;
    self.pvpRankInfoList=obj.list;
end

function GBLua:lockDress(onloading, onsuccess, onfaild, pms)

    NetMgr:RequestAPI( 
        "Dress/dressLock",
        {dress_id =pms.id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    
                    
                    local dressItem = self:getDressById(pms.id);    
                    dressItem.isLock = obj.isLock or 0;
                    

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )


end

function GBLua:getXinbingPuzzleAward(_award_idx,_act_id, onsuccess , onfaild)
    -- body
    NetMgr:RequestAPI( 
        "Activity/getXinbingPuzzleAward",
        {
            award_idx=_award_idx,act_id=_act_id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    
                    if _act_id == 102 then
                        self.activity.xb2=obj.xb;
                    else
                        self.activity.xb=obj.xb;
                    end
                    local rewards = obj.rewards

                    for k,v in pairs(rewards) do
                        self:addItem(k,v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )

end

function GBLua:completeQuest(_id , onsuccess , onfaild)
    -- body
    NetMgr:RequestAPI( 
        "Quest/completeQuest",
        {
            quest_id=_id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    local state_qst = self:getQuestWithId( _id ) 
                    state_qst.state = obj.state
                    if obj.state == 3 then
                        local state_qst = self:getQuestWithId( _id ) 
                        table.insert( self.finished_quest,state_qst.qid)
                        self:deleteQuestWithId( _id );
                    elseif obj.state == 2 then
                        local state_qst = self:getQuestWithId( _id ) 
                        state_qst.state = 2;
                    elseif obj.state == 1 then
                        local state_qst = self:getQuestWithId( _id ) 
                        state_qst.state = 2; 
                    end
                    local rewards = obj.rewards

                    for k,v in pairs(rewards) do
                        self:addItem(k,v)
                    end

                    if obj.quest_growup ~= nil then
                        self.quest_growup=obj.quest_growup
                    end


                    local new_quest = obj.new_quest;
                    local tmp = {};
                    tmp.data = new_quest
                    self:onQuestChange(tmp);

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    if obj.act_xb ~= nil then
                        --新兵考核
                        if obj.column_xb == 'xb2' then

                            self.activity.xb2 = obj.act_xb;
                        else
                            self.activity.xb = obj.act_xb;
                        end
                    end

                    if obj.achieve_progress ~= nil then
                        if self.myGuildInfo then
                            self.myGuildInfo.achieve_progress = tonumber(obj.achieve_progress) or 0
                        end
                    end

                    if obj.daily_progress ~= nil then
                        if self.myGuildInfo then
                            self.myGuildInfo.daily_progress = tonumber(obj.daily_progress) or 0
                        end
                    end

                    if obj.user_guild then
                        self.myGuildInfo = obj.user_guild
                    end

                    if obj.guild_info then
                        self.guildInfo = obj.guild_info
                    end

                    --发送消息， 显示ui
                    
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    self:resetQuest()
                    onfaild(data.code);
                end

            end
        end
    )

end

function GBLua:refreshPoolCount(data)
    if not string.IsNullOrEmpty(data) then
        self.poolCount = json.decode(data)
    end
end

function GBLua:getPoolCountById(id)
    if self.poolCount == nil then
        return 0
    end

    if self.poolCount[tostring(id)] ~= nil then
        return tonumber(self.poolCount[tostring(id)])
    else
        return 0
    end
end

function GBLua:refreshPoolGuarantee(data)
    if type(data) == "string" then
        if not string.IsNullOrEmpty(data) then
            self.poolGuarantee = json.decode(data)
        end
    elseif type(data) == "table" then
        self.poolGuarantee = data
    end
end
--是否获得保底
function GBLua:checkGuarantee(id)
    if self.poolGuarantee == nil then
        return false
    end

    local rs = table.indexOf(self.poolGuarantee, id)
    if rs ~= nil then
        return true
    else
        return false
    end
end

function GBLua:gacha(_pms , onsuccess , onfaild)
    -- do
    --     onsuccess({rewards = {10017, 8102, 8101, 8103, 10017, 10017, 10017, 8102, 8101, 8103}, dress = {}, newDress = {}, heros = {}})
    --     return
    -- end

    NetMgr:RequestAPI( 
        "Chest/Chest",
        _pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    --新手教程
                    if obj.poolid == 1 then
                        table.insert( self.tutorial,"Chest" )
                    end


                    obj.newDress={};

                    if obj.dress ~= nil then
                        for k,_dress in pairs(obj.dress) do

                            if self:isDressUnlock(k) then
                                table.insert( obj.newDress,k);
                            end


                            self:onNewDress(_dress);
                        end
                    end

                    if obj.heros ~= nil then
                        for k,_hdata in pairs(obj.heros) do
                            local hero = self:onNewHero(_hdata);
                            if obj.poolid ~= 1 then
                                self:checkCondGift(3, hero.Rarity or 0)
                            end
                        end
                    end

                    if obj.pool_count then
                        self:refreshPoolCount(obj.pool_count)
                    end

                    if obj.pool_floors then
                        self:refreshPoolGuarantee(obj.pool_floors)
                    end

                    self:sdkCheckHero()
                    local poolCfg = CardPoolConfig.instance():getCfgWithId(_pms.pool)
                    if poolCfg then
                        SDKManager.instance():onGacha(poolCfg.pool)
                    end

                    if obj.hero_items ~= nil then
                        for k,v in pairs(obj.hero_items) do
                            self:addItem(k,v)
                            local item = ItemDic.instance():getItemCfgWithId(tonumber(k))
                            local index = 1
                            local Num = v / 10
                            for i= #obj.rewards,1,-1 do
                                if index > Num then
                                    break
                                end
                                if obj.rewards[i] == item.value then
                                    obj.rewards[i] =tonumber(k)
                                    index = index + 1
                                end
                            end
                        end
                    end

                    if obj.items ~= nil then
                        for k,v in pairs(obj.items) do
                            self:addItem(k,v)
                        end
                    end

                    if obj.cost_items ~= nil then
                        for k,v in pairs(obj.cost_items) do
                            self:addItem(k,-v)
                        end
                    end

                   
                    

                    --动态卡池概率
                    if obj.dynamic_prob ~= nil then

                        if self.DynamicProb[obj.dynamic_prob.pool_id]~=nil then
                            obj.old_dynamic_num=self.DynamicProb[obj.dynamic_prob.pool_id].dynamic_num;
                        else
                            obj.old_dynamic_num=obj.dynamic_prob.dynamic_num;
                        end
                        obj.new_dynamic_num=obj.dynamic_prob.dynamic_num;

                        self.DynamicProb[obj.dynamic_prob.pool_id]=obj.dynamic_prob
                    end

                    --抽卡获得的额外道具
                    if obj.ex_rewards ~= nil then
                        for k,v in pairs(obj.ex_rewards) do
                            self:addItem(k,v)
                        end
                    end

                    -- obj.rewards = {10017, 8102, 8101, 8103, 10017, 10017, 10017, 8102, 8101, 8103}

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )

end

function GBLua:getMailWithId(id )
    if self.mails == nil then
        return nil
    end
    for k,v in pairs(self.mails) do 
        if v.id==id then 
            return v;
        end
    end

    return nil;

end


function GBLua:getBulletinInfo(_pre_state,_channel_key, onsuccess,onfaild )


    coroutine.start(
        function ()
            
            
            local wwwform = UnityEngine.WWWForm.New();
            local data = {pre_state = _pre_state,channel_key=_channel_key};
            for formk,formv in pairs(data) do
                wwwform:AddField(formk,formv)
            end
            local www = WWW(GameConfig.BG_API_ADDRESS  .."/getBulletinInfo",wwwform);
            coroutine.www(www);
            local _doresp = nil
            if www.error == nil then
                --break;
                --_doresp = {Data = www.bytes , DataAsText = www.text}

                local data = json.decode(www.text)
                if onsuccess ~= nil then
                    onsuccess(data.obj.bulletin_list);
                end

            else 
                
                --发送消息错误消息
                EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                if onfaild ~= nil then
                    
                end
            end

        end)

        --[[
    Util.CreateHttpDelegate(,,nil,function ( req,resp )
        if resp == nil or resp.StatusCode ~= 200 then
            if onfaild ~= nil then
                onfaild();
            end
        else

            local data_txt = resp.DataAsText;
            print("data_txt:"..data_txt)
            local data = json.decode(data_txt)

            if data.code == 0 then 
                local obj = data.obj

                if onsuccess ~= nil then
                    onsuccess(obj.bulletin_list);
                end
            else
                --发送消息错误消息
                EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                if onfaild ~= nil then
                    onfaild(data.code);
                end
            end
        end
    end,nil);
]]

end


function GBLua:GetSpecialMail(mtype)
    if self.mails~= nil then
        for i=1,#self.mails do
            local mail=self.mails[i];
            --未读
            if mail.mtype==mtype and mail.status==0 then
                return mail;
            end
        end
    end
end

function GBLua:loadMails( onsuccess,onfaild )
    -- body
    NetMgr:RequestAPI( 
        "Mailbox/getMailsAll",
        {pre_succ = 1 },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    self:initMails(obj);
                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )

end

function GBLua:readMail(_mid,onsuccess,onfaild)
    --print("_mid_mid_mid_mid:".._mid);
    NetMgr:RequestAPI( 
        "Mailbox/readMail",
        {mid=_mid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;
                    self:setMailRead(obj.mail_id,1);

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end--getAllMailRewards


function GBLua:getAllMailRewards( onsuccess,onfaild )
    -- body
    NetMgr:RequestAPI( 
        "Mailbox/getAllMailRewards",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)

                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj;

                    for k,v in pairs(obj.delete_mails) do
                        self:setMailRead(tonumber(v),2);
                    end
                    if obj.items ~= nil then
                        for k,v in pairs(obj.items) do
                            self:addItem(k,v)
                        end
                    end

                    if obj.heros ~= nil then
                        for k,v in pairs(obj.heros) do
                            self:onNewHero(v);
                        end
                    end

                    self:sdkCheckHero()

                    
                    if obj.dress ~= nil then
                        for k,v in pairs(obj.dress) do
                            self:onNewDress(v);
                        end
                    end

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:deleteAllMails( onsuccess,onfaild )
    -- body
    NetMgr:RequestAPI( 
        "Mailbox/deleteAll",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    for k,v in pairs(obj.list) do
                        self:removeMail(tonumber(v));
                    end

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:getMailRewards( _mid,onsuccess,onfaild )

    local mail= self:getMailWithId(_mid );
    if mail== nil then
        onfaild("");
        return;
    end

    if mail.status ==2 then
        onfaild("无可领取的附件");
        return;
    end
    if mail.rewards ==nil then
        onfaild("无可领取的附件");
        return;
    end

    NetMgr:RequestAPI( 
        "Mailbox/getMailRewards",
        {mid=_mid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
                
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;

                    self:setMailRead(tonumber(_mid),2);

                    if obj.items ~= nil then
                        for k,v in pairs(obj.items) do
                            self:addItem(k,v)
                        end
                    end
                    
                    if obj.heros ~= nil then
                        for k,v in pairs(obj.heros) do
                            self:onNewHero(v);
                        end
                    end
                    self:sdkCheckHero()

                    if obj.dress ~= nil then
                        for k,v in pairs(obj.dress) do
                            self:onNewDress(v);
                        end
                    end

                    --发送消息， 显示ui
                    --EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    if onsuccess ~= nil then
                        onsuccess(data.obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )
end

function GBLua:initMails(_list)
    --self.mails = {}
    if _list == nil then
        return
    end

    for k,mail in pairs(_list) do
        --table.insert( self.mails,mail )
        self:onNewMail(mail);
    end
    --发送消息， 显示ui
    EventDispatcher.instance():dispatchEvent("onMailsInit");
end
function GBLua:onNewMail(data)
    -- body
    if self.mails == nil then
        self.mails = {}
    end

    if isENChannel() then
        local curLan = getCurrentLan()
        if curLan == "English" then
            data.title = data.lan_entitle or data.title
            data.content = data.lan_encontent or data.content
        elseif curLan == "Chinese" then
            data.title = data.lan_cntitle or data.title
            data.content = data.lan_cncontent or data.content
        elseif curLan == "Thai" then
            data.title = data.lan_tltitle or data.title
            data.content = data.lan_tlcontent or data.content
        end
    end

    table.insert( self.mails,data )
end
function GBLua:onNewMailNoti(noti)
    -- body
    self:onNewMail(noti.data)
    --table.insert( self.mails,data )
    
end

function GBLua:remodelingRole(hid, is_cost, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Hero/resetHeroData",
        {heroid = hid, is_cost = is_cost},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    local hero = self:getHeroWithHeroId(hid)
                    hero.lv = 1
                    hero.exp = 0
                    hero.skill_level2 = 0
                    hero.ult_skills = {}
                    hero.skillid1 = 0
                    hero.skillid2 = 0
                    hero.skillid3 = 0
                    hero.cskill1 = 0
                    hero.cskill2 = 0
                    hero.cskill3 = 0

                    local rewards = obj.rewards or {};
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    local items = obj.items or {}
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess({rewards = obj.rewards})
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox", data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:saveCommonSkill( _idx , _skills ,onsuccess , onfaild )
    do return end

    -- body
    local pre_succ = function ( )
        self.teams["skill".._idx] = CloneTable(_skills)
    end
    --预处理
    pre_succ();
    onsuccess();
    
    NetMgr:RequestAPI( 
        "Team/saveCommonSkill",
        {
            idx = _idx,
            skills = json.encode(_skills)
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    
                    

                    --onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
    
end

function GBLua:removeDress(_dressId)
    if self.dress == nil then
        return;
    end

    for k,v in pairs(self.dress) do
        if v.id == _dressId then
            table.remove( self.dress,k)
        end
    end
    self.dressDic["dress_".._dressId] = nil
end


function GBLua:removeMail(_mailid)
    if self.mails == nil then
        return;
    end

    for k,mail in pairs(self.mails) do
        if mail.id == _mailid then
            table.remove( self.mails,k)
            break
        end
    end
    
end

function GBLua:setMailRead(_mailid ,state )
    if self.mails == nil then
        return;
    end

    for k,mail in pairs(self.mails) do
        if mail.id == _mailid then
            mail.status = state;--修改状态
        end
    end

end


function GBLua:refeshItem(id,count)
    -- body
    if self.items == nil then
        self.items = {}
    end
    local key = tostring(id)
    self.items[key] = tonumber(count)

    EventDispatcher.instance():dispatchEvent("RefreshCurrency")
end

function GBLua:addItem(id,count)
    -- body
    if self.items == nil then
        self.items = {}
    end
    local key = tostring(id)
    if self.items[key] == nil then
        self.items[key] = tonumber(count)
    else
        self.items[key] = self.items[key] + tonumber(count);
    end

    EventDispatcher.instance():dispatchEvent("RefreshCurrency")
end

--异步pvp
function GBLua:getAsynPVPInfo( onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Asynpvp/getAsynPVPInfo",nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.dailyPtRw = obj.daily_pt_rw;
                    self.dailyPt = obj.daily_pt
                    self.nextAsyRefreshStamp = obj.cache_time + 3600
                    self.nextPuppetRefreshStamp = obj.cache_time + 60 * 3
                    self.chanllengeCount = obj.challenge_time --剩余挑战次数
                    self.asyncBuyCount = obj.buy_time or 0 --购买次数
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--异步pvp商店
function GBLua:getAsyPvpShopInfo( onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Asynpvp/getAsyPvpShopInfo",nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.ansyPvpShop=obj;

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:getCurInfinityLevel()
    return tonumber(self.infinityInfo.level)
end

function GBLua:getInfinityTeamIndex()
    do 
        return self.cur_team 
    end
end

function GBLua:getInfinityData(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Endlesstrials/getInfo", 
        nil, 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self:initInfinityInfo(obj)
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:getInfinityLog(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Endlesstrials/getLogs", 
        nil, 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    self.infinitySerMax = obj.server_maxsid
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:getPersonalInfinityReward(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Endlesstrials/getUserStageRewards", 
        nil, 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    if obj.stage_rews ~= nil then
                        self.infinityInfo.stage_rews = json.decode(obj.stage_rews)
                    end

                    local rewards = obj.rewards
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    onsuccess()
                    EventDispatcher.instance():dispatchEvent("ShowRewards", obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:getServerInfinityReward(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Endlesstrials/getServerStageRewards", 
        nil, 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    if obj.server_rews ~= nil then
                        self.infinityInfo.server_rews = json.decode(obj.server_rews)
                    end

                    local rewards = obj.rewards
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    onsuccess()
                    EventDispatcher.instance():dispatchEvent("ShowRewards", obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:getInfinityStageRecord(sid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Endlesstrials/getRecordList", 
        {stage_id = sid}, 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:checkInfinityServerReward()
    if self.lv < SYSLOCK.infinity then
        return false
    end

    if self.infinityInfo ~= nil then
        local Rews = self.infinityInfo.server_rews
        local floors = StageConfig.instance():getServerRewardFloor(self.infinitySerMax)
        if (Rews == nil or Rews == "") and #floors > 0 then
            return true
        end
        for k, v in pairs(floors) do
            if tonumber(Rews[tostring(v)]) ~= 1 then
                return true
            end
        end

        return false
    end

    return false
end

function GBLua:checkInfinityPersonalReward()
    if self.lv < SYSLOCK.infinity then
        return false
    end

    if self.infinityInfo ~= nil then
        local Rews = self.infinityInfo.stage_rews
        local floors = StageConfig.instance():getPersonalRewardFloor(self.infinityInfo.level + 20000 - 1)
        if (Rews == nil or Rews == "") and #floors > 0 then
            return true
        end
        for k, v in pairs(floors) do
            if tonumber(Rews[tostring(v)]) ~= 1 then
                return true
            end
        end

        return false
    end

    return false
end

function GBLua:getInfinityRankList(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Ranking/getEndlessTrialsRanking", 
        nil, 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:getInfinityServerRankList(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Ranking/getEndlessTrialsAllRanking", 
        nil, 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

function GBLua:replayInfinityStage(_id, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Endlesstrials/getRecordDetail",{
            id = _id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--异步pvp商店购买
function GBLua:asyPvpShopBuy(id, onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Asynpvp/asyPvpShopBuy",{shopid=id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    if obj.buy_state~=nil then
                        self.ansyPvpShop.buy_state=obj.buy_state;
                    end
                    
                    if obj.buy_state_dis~=nil then
                        self.ansyPvpShop.buy_state_dis=obj.buy_state_dis;
                    end

                    --刷新道具
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end  

                    --获得的新道具
                    for k,v in pairs(obj.rewards) do
                        self:addItem(k,v);
                    end
                    --发送消息， 显示ui
                    local d={};
                    d.rewards=data.obj.rewards
                    EventDispatcher.instance():dispatchEvent("ShowRewards",d);


                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end




--index从0开始
function GBLua:canDailyBoxGet(index)
    if table.indexOf(self.dailyPtRw, index) == nil then
        return true
    end

    return false
end

function GBLua:getAsynWinPtReward(_idx , onsuccess , onfaild)
    NetMgr:RequestAPI( 
        "Asynpvp/getWinPtReward",{
            idx = _idx
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    --obj.rewards;
                    table.insert(self.dailyPtRw, _idx)

                    for k,v in pairs(obj.rewards) do
                        self:addItem(k,v);
                    end
                    
                    onsuccess({rewards = obj.rewards});
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


--获取pvp 排行榜
function GBLua:getAsyncPVPRank(_page , onsuccess , onfaild)

    NetMgr:RequestAPI( 
        "Asynpvp/getRank",{
            page = _page
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:getAsyncPVPRecord(onsuccess , onfaild)
    --getAsyncPVPRank
    local Ver = require("Scenes.BattleScene.Ver");
    NetMgr:RequestAPI( 
        "Asynpvp/getRecord",{
            ver = Ver.version()
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:getEnemyDataWithID(_id , onsuccess , onfaild)
    NetMgr:RequestAPI( 
        "Asynpvp/getEnemyDataWithID",{
            enemyid = _id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:getAsyncPVPRecordDetail(_id , onsuccess , onfaild)
    NetMgr:RequestAPI( 
        "Asynpvp/getRecordDetail",{
            id = _id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:isClean()
     if self.isclean == 1 then
        return true
     else
        return false
     end
end
function GBLua:getCleanRepeat()
    return self.cleanRepeat
end
function GBLua:isCleanRepeat(b)
    self.cleanRepeat = b
end
function GBLua:startBattle(_team , _stage , onsuccess , onfaild , _asyn_pms, _boss_pms, _clean)
    if inWhiteList() and STAGES then
        local stage = STAGES[STAGEINDEX]
        if stage ~= nil then
            _stage = stage
            STAGEINDEX = STAGEINDEX + 1
        end
    end
    local pms = nil
    local url = "Battle/handleWannaBattle"
    if _team > 10000 then
        url = "Battle/handleSampleBattle"
        pms = {
            stage = _stage,
            heroid = _team
        }
    else
        pms = {
            team=_team,
            stage=_stage,
            isopen_clearup_skill = _clean,
            asyn_pms = json.encode( _asyn_pms ), --异步pvp 玩家
            boss_pms = json.encode( _boss_pms )  --boss
        }
    end
    self.isclean = _clean
    
    -- body
    NetMgr:RequestAPI( 
        url,
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    -- if obj.team_skills then
                    --     for i = 1, 4 do 
                    --         self.teams["skill"..i] = obj.team_skills["skill"..i]
                    --     end
                    --     self.teams["skillt"] = obj.team_skills["skillt"]
                    -- end
                    if obj.physic and obj.physic_left then
                        self:resetPhysicLeftTime(obj.physic, obj.physic_left)
                    end
                    
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    BattleData.repeatCount = 0
                    BattleData.repeatMax = 0
                    onfaild(data.code);
                end

            end
        end
    )
end





function GBLua:postPVEResult(_data , onsuccess , onfaild, presuccess)
    NetMgr:RequestAPI( 
        "Battle/handleFinishBattle",
        {
            rs = _data,
            dont_logout = 1, --网络错误不要登出
            pre_succ = presuccess
        },
        function(resp)
            if resp == nil then
                --EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                UnityEngine.Debug.Log ("data_postPVEResult:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                UnityEngine.Debug.Log ("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local battleData = json.decode(_data)

                    if obj.shili ~= nil then
                        
                        self:updateShili( obj.shili );
                    end

                    --增加物品
                    for k,v in pairs(obj.items) do
                        self:addItem(k,v)
                    end

                    if obj.use_items ~= nil then
                        for k,v in pairs(obj.use_items) do
                            self:addItem(k,-1 * v);
                        end
                    end

                    local heros = obj.heros;

                    obj.teamDiff = {}
                    if obj.lvupinfo ~= nil then
                        local new = obj.lvupinfo.data.data
                        local old = obj.lvupinfo.data.orginfo
                        obj.teamDiff.oldExp = old.oldexp;
                        obj.teamDiff.oldLv = old.oldlv;
                        obj.teamDiff.newExp = new.exp;
                        obj.teamDiff.newLv = new.lv;
                    else
                        obj.teamDiff.oldExp = self.exp;
                        obj.teamDiff.oldLv = self.lv;
                        obj.teamDiff.newExp = self.exp;
                        obj.teamDiff.newLv = self.lv;
                    end
                    

                    
                    obj.heroDiff = {};

                    self:resetLv(obj)
                    self:sdkCheckLv()

                    for k,v in pairs(heros) do
                        local hero = self:getHeroWithId(v.id);
                        local diff = {}
                        diff.id = v.id;
                        diff.oldLv = hero.lv;
                        diff.oldExp = hero.exp;
                        diff.newLv = v.lv;
                        diff.newExp = v.exp;

                        table.insert( obj.heroDiff, diff)
                        hero:resetHeroData(v); --更新角色信息
                    end
                    --updateShili
                    if obj.tower then
                        self:initTower(obj.tower)
						
                        if obj.isWinner then
                                
                            for i,v in ipairs(obj.alive_heros) do
                                local hero = self:getHeroWithHeroId(v.sid)
                                if hero then
                                    hero.towerHP = v.hppct
                                    hero.towerUP = v.uppct
                                end
                            end
							

                            local team = self:getTowerTeam()
							
                            for i, v in pairs(obj.tower_dead) do
                                local hero = self:getHeroWithHeroId(v)
                                    if hero then
                                    hero.towerHP = 0
                                    hero.towerUP = 0
                                    local index = table.indexOf(team, v);
                                    if index ~= nil then
                                        team[index] = -1
                                    end
                                end
                            end

                            self.teams["tower"] = team
                            
                        end
                    end
                    if obj.stage ~= nil then
                        self:resetStage(obj.stage, false);
                    end
                    if obj.cur_stage ~= nil then
                        if self.cur_stage ~= obj.cur_stage then
                            self.cur_stage = obj.cur_stage
                            
                        end
                    end

                    if obj.daily_love ~= nil then
                        self.daily_love = tonumber(obj.daily_love) or 0
                    end

                    if obj.day_chaps ~= nil then
                        self:initDailyChapters(obj.day_chaps)
                    end

                    if obj.team_skills then
                        for i = 1, 4 do 
                            self.teams["skill"..i] = obj.team_skills["skill"..i]
                        end
                        self.teams["skillt"] = obj.team_skills["skillt"]
                    end

                    if obj.estrials_data ~= nil then
                        if self.infinityInfo then
                            self.infinityInfo.level = tonumber(obj.estrials_data.level)
                            self.infinitySerMax = tonumber(obj.estrials_data.server_maxsid)
                        end
                    end

                    if BattleData.repeatCount > 0 then
                        if self.repeatReward == nil then
                            self.repeatReward = {}
                        end

                        for k,v in pairs(obj.items) do
                            if self.repeatReward[k] == nil then
                                self.repeatReward[k] = v
                            else
                                self.repeatReward[k] = self.repeatReward[k] + v
                            end
                        end
                    else
                        
                    end

                    BattleData.repeatCount = BattleData.repeatCount - 1
                    if BattleData.repeatCount < 0 then
                        BattleData.repeatCount = 0
                        BattleData.repeatMax = 0
                    end

                    if obj.physic and obj.physic_left then
                        self:resetPhysicLeftTime(obj.physic, obj.physic_left)
                    end


                    if obj.update_quest ~= nil then
                        local tmp = {
                            data = obj.update_quest
                        }
                        self:onQuestChange(tmp)
                    end
                    --self:getHeroWithId();
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    BattleData.repeatCount = 0
                    BattleData.repeatMax = 0
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:useJibanItem(onloading, onsuccess, onfaild, pms, jibanId)
    NetMgr:RequestAPI(
        "Item/UseJibanItem",
        {
            items = json.encode(pms)
        }
        , 
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local jiban = self:getShiliWithId(jibanId);
                    jiban.exp = tonumber(data.obj.exp)
                    jiban.lv = tonumber(data.obj.lv)
                    for k, v in pairs(pms) do
                        self:addItem(k, -1 * v.count)
                    end

                    if obj.team_skills then
                        for i = 1, 4 do 
                            self.teams["skill"..i] = obj.team_skills["skill"..i]
                        end
                        self.teams["skillt"] = obj.team_skills["skillt"]
                    end

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--获取势力奖励
function GBLua:getShiliReward(_shiliid,_lv , onsuccess , onfaild)

    NetMgr:RequestAPI( 
        "Shili/getShiliReward",
        {
            shili=_shiliid,
            lv=_lv
            
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj

                    if obj.items ~= nil then
                        for k,v in pairs(obj.items) do
                            self:addItem(k,v);
                        end
                    end
                    
                    local shili = self:getShiliWithId(_shiliid);
                    shili.rewards = json.decode(obj.rewards);

                    onsuccess(obj.items);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )

end
--势力解锁奖励
function GBLua:getShiliUnlockReward(_shiliid,onsuccess,onfaild)
    NetMgr:RequestAPI( 
        "Shili/getShiliUnlockReward",
        {
            shili=_shiliid 
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj

                    if obj.items ~= nil then
                        for k,v in pairs(obj.items) do
                            self:addItem(k,v);
                        end
                    end
                    for k,v in pairs(self.shili_rewards)do
                        if v.shili==_shiliid then
                            v.unlock_rew = obj.unlock_rew
                        end
                        
                    end
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


function GBLua:getIsGetShiliReward(onsuccess,onfaild)
    NetMgr:RequestAPI( 
        "Shili/getShiliDatas",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)          
                if data.code == 0 then 
                    local obj = data.obj
                    self.shili_rewards = obj
                    --[[for k,v in pairs(self.shili_rewards)do
                        if v.shili==_shiliid then
                            v.unlock_rew = obj.unlock_rew
                        end
                        
                    end-]]
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


 

--[[ttype  toggle type:1.pass level value:stageid
            2.online time value:onlineTime
            3:get rare role by gacha  value:rarity
            4:player lv
]]
function GBLua:checkCondGift(ttype, value)
    local list = ActiveConfig:getCondGiftCfg()
    for k, v in pairs(list) do
        if not self:isGiftToggled(v.id) then
            for _, cond in pairs(v.toggles) do
                local toggled = false
                if cond.condType == ttype then
                    local op = cond.condOP
                    if op == "OR" then
                        for _, val in pairs(cond.condValue) do
                            if value == val or value == val then
                                toggled = true
                                break
                            end
                        end
                    elseif op == "GE" then
                        if value >= cond.condValue then
                            toggled = true
                        end
                    elseif op == "EQ" then
                        if value == cond.condValue then
                            toggled = true
                        end
                    elseif op == "GT" then
                        if value > cond.condValue then
                            toggled = true
                        end
                    elseif op == "LE" then
                        if value <= cond.condValue then
                            toggled = true
                        end
                    elseif op == "LT" then
                        if value < cond.condValue then
                            toggled = true
                        end
                    end
                end
                if toggled then
                    self:toggleCondGift(v.id)
                    break
                end
            end
        end
    end
end

function GBLua:toggleCondGift(_id)
    NetMgr:RequestAPI(
        "Activity/setXsGiftTriggerTime", 
        {act_id = _id, pre_succ = 1}, 
        function(resp)
            if resp == nil then

            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.activity.xsgift_time = obj.xsgift_time or {}
                    if self.condGiftFlag == nil then
                        self.condGiftFlag = {}
                    end
                    self.condGiftFlag[tostring(_id)] = true
                else
                end
            end
        end)
end

function GBLua:getCondGiftEndTime(_id)
    local xsgift_time = self.activity.xsgift_time or {}
    local endTime = 0
    for k, v in pairs(xsgift_time) do
        if tonumber(k) == tonumber(_id) then
            local cfg = ActiveConfig:getCondGiftCfgById(_id)
            if cfg ~= nil then
                endTime = tonumber(v) + cfg.buy_time
            end
        end
    end
    return endTime
end

function GBLua:isCondGiftExpire(_id)
    local endTime = self:getCondGiftEndTime(_id)
    local now = self:GetServerTime()
    return now > endTime
end

function GBLua:getShowCondGiftId()
    local list = ActiveConfig:getCondGiftCfg()
    for k,v in pairs(list) do
        if not self:isCondGiftExpire(v.id) and self:IsFirstBuy(v.id) then
            return v.id
        end
    end
    return nil
end

function GBLua:addOnlineTime(onRequestEnd)
    do return end



    NetMgr:RequestAPI(
        "Activity/addTotalOnlineTime",
        {pre_succ = 1},
        function(resp)
            onRequestEnd()
            if resp == nil then
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.activity.total_online = tonumber(obj.total_online)
                    self:checkCondGift(2, self.activity.total_online / 60)
                else
                end
            end
        end
    )
end

function GBLua:isGiftToggled(_id)
    local gifts = self.activity.xsgift_time or {}
    for k, v in pairs(gifts) do
        if k == tostring(_id) then
            return true
        end
    end
    return false
end

--解锁势力
function GBLua:unlockShili(_shiliid,onsuccess , onfaild)
    NetMgr:RequestAPI( 
        "Shili/unlockShili",
        {
            shili=_shiliid
            
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj

                    if obj.use_items ~= nil then
                        for k,v in pairs(obj.use_items) do
                            self:addItem(k,v);
                        end
                    end
                    
                    local shili = self:getShiliWithId(_shiliid);
                    shili.isLock = 0;--解锁
                    shili.lv = obj.lv;--等级修改

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--获取编队
--1-4 pve编队   5  异步pvp防守编队  7 异步pvp进攻编队  10 爬塔编队
function GBLua:GetTeam(index)
    if index == nil then
        return {}
    end

    if index == 10 then
        return self:getTowerTeam()
    end

    return self.teams["team" .. index]
end

function GBLua:getTeamSkill(index)
    if index == nil then
        return {}
    end

    if index == 10 then
        return self.teams["skillt"]
    end

    return self.teams["skill" .. index]
end

function GBLua:getCurTeam()
    return self:GetTeam(self.cur_team)
end

function GBLua:saveTeamAndEquipment(idx, teamData, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Team/saveTeamDress",
        {idx = idx, teams = json.encode(teamData)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild("网络错误")
                end
            else
                local data_txt = Util.Decompress(resp.Data)
                print("data_txt:" .. data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    --pre_onsucc();
                    local team = {}
                    for k, v in pairs(teamData) do
                        table.insert(team, v.hid)
                    end
                    self:changeTeam(idx, json.encode(team))
                    for i,v in pairs(teamData) do
                        local Hero = self:getHeroWithHeroId(v.hid)
                        if Hero then
                            Hero:updateDress(v.ud_id, idx)
                        end
                    end
                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code)
                    end
                end
            end
        end
    )
end

function GBLua:getTeamAI(index, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Team/getAIInfo", 
        {idx = index},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = nil
                    if data.obj ~= nil then
                        obj = json.decode(data.obj)
                    end
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:saveTeamAI(index, aiData, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Team/saveAI", 
        {idx = index, ai_data = json.encode(aiData)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

--保存编队
function GBLua:saveTeam( _teamidx ,_teamdata , onsuccess , onfaild ) 
    NetMgr:RequestAPI( 
        "Team/saveTeam",
        {
            idx=_teamidx,
            teams=_teamdata
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    --local obj = data.obj
                    -- if _teamidx == 10 then
                    --     self.teams["tower"] = json.decode(_teamdata)
                    -- else
                    self:changeTeam(_teamidx, _teamdata)
                    -- end

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:saveFormation(teamIndex, posInfo, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Team/saveDefendTeamPos",
        {
            idx= teamIndex,
            pos_info = json.encode(posInfo)
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    --local obj = data.obj
                    self.teams["pos" .. teamIndex] = posInfo

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--保存所有装备的纪年
function GBLua:saveAllequipDress( _teamdata , onsuccess , onfaild ) 
    local heros = json.encode(_teamdata)

    NetMgr:RequestAPI(
        "Hero/equipDressMulti",
        {rs = heros},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild("网络错误")
                end
            else
                local data_txt = Util.Decompress(resp.Data)
                print("data_txt:" .. data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    --pre_onsucc();
                    for i,v in ipairs(_teamdata) do
                        local Hero = self:getHeroWithId(v.hero_id)
                        Hero:updateDress(v.ud_id, v.eq_type)
                    end
                    onsuccess();
                    EventDispatcher.instance():dispatchEvent("saveAllequipDress");
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code)
                    end
                end
            end
        end
    )
end

function GBLua:changeTeam(teamIndex, teamJasonData)
    local oldTeam = self.teams["team" .. teamIndex]
    local nowTeam = nil
    if teamIndex == 10 then
        oldTeam = self.teams["tower"]
        self.teams["tower"] = json.decode(teamJasonData);
        nowTeam = self.teams["tower"]
    else
        self.teams["team"..teamIndex] = json.decode(teamJasonData);
        nowTeam = self.teams["team"..teamIndex]
    end
    

    local isSwitch = true

    local teamCount = 0
    
    for k, v in pairs(nowTeam) do
        if (tonumber(v) or 0) > 0 then
            if table.indexOf(oldTeam, v) == nil then
                isSwitch = false
                break
            end
            teamCount = teamCount + 1
        end
    end

    if isSwitch then
        local oldTeamCount = 0
        for k, v in pairs(oldTeam) do
            if (tonumber(v) or 0) > 0 then
                oldTeamCount = oldTeamCount + 1
            end
        end
        if oldTeamCount ~= teamCount then
            isSwitch = false
        end
    end
    
    if not isSwitch then
        self.teams["pos"..teamIndex] = nil
        for k, v in pairs(oldTeam) do
            if v ~= -1 and table.indexOf(nowTeam, v) == nil then
                local hero = self:getHeroWithHeroId(v) 
                hero:updateDress(nil, teamIndex)
            end
        end
    end
end

--保存所有编队
function GBLua:saveAllTeam(teamdata, onsuccess , onfaild ) 

    local pre_succ = function() 
        for i = 1, 4 do
            self:changeTeam(i, teamdata["team"..i])
        end

        if teamdata.cur_team ~= nil then
            self.cur_team = teamdata.cur_team
        end
        --EventDispatcher.instance():dispatchEvent("onSaveAllTeamEnd");
    end
    pre_succ();
    if onsuccess ~= nil then
        onsuccess();
    end
    teamdata.pre_succ = 1
    NetMgr:RequestAPI( 
        "Team/saveAllTeam",
        teamdata,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    --local obj = data.obj
                    
                    --onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end
--切换编队
function GBLua:SwitchTeam( _teamidx , onsuccess , onfaild ) 
    NetMgr:RequestAPI( 
        "User/changeTeam",
        {
            cur_team = _teamidx
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.cur_team = _teamidx
                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:isTeamNotEmpty(team)
    for i,v in ipairs(team) do
        if v ~= -1 and v ~= 0 then
            return true
        end
    end
    return false
end

function GBLua:onStartPve( stageId,onsuccess,onfaild)
    NetMgr:CommonReq(
        GameConfig.OP.PveBattleStart,
        {
            stage=stageId,
            team= LG.GB.UserBInfo.CurTeamIdx.."",
            check="none"
        },
        function(resp)
            local data_txt = resp.DataAsText;
            print("data_txt:"..data_txt);
            local data = json.decode(data_txt)
            self:applyCommonMsg(data)

            if data.code == "0" then
                
                BattleData.pms=data.data;

                onsuccess();
            else
                --发送消息错误消息
                EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                onfaild(data.code);
            end
        end,
        function(req,resp)
            onfaild()
        end
    )
end

function GBLua:PostBattleResult(stageid , onsuccess,onfaild)

    
end

function GBLua:PVPCancelFriendMatch( _match_key )
    
    NetMgr:CommonReq(
        GameConfig.OP.PVPFriendMatchCancel,{ match_key=_match_key,check="none" },
        function(resp)
            local data_txt = resp.DataAsText;
            --print("data_txt:"..data_txt);
            
        end,
        function(resp)
            print("Net ERROR or Parameters ERROR")
             
        end
    )
end

function GBLua:PVPFriendMatch(onsuccess,onfaild)
    -- body
    --PVPFriendMatch

    NetMgr:CommonReq(
        GameConfig.OP.PVPFriendMatch,{ stage=3 ,team=LG.GB.UserBInfo.CurTeamIdx.."",check="none" },
        function(resp)
            local data_txt = resp.DataAsText;
            print("data_txt:"..data_txt);
            local data = json.decode(data_txt)
            self:applyCommonMsg(data)
            if data.code == 0 then
                onsuccess(data)
            else
                onfaild(data.code)
            end
            
            
        end,
        function(resp)
            --发送消息错误消息
            EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
            --print("Net ERROR or Parameters ERROR")
            onfaild()
        end
    )
end

function GBLua:PVPFriendMatchAccept( _match_key,onsuccess,onfaild)
    -- body
    NetMgr:CommonReq(
        GameConfig.OP.PVPFriendMatchAccept,{ match_key=_match_key,team = LG.GB.UserBInfo.CurTeamIdx.."",check="none" },
        function(resp)
            local data_txt = resp.DataAsText;
            print("data_txt:"..data_txt);
            
            
        end,
        function(resp)
            --发送消息错误消息
            EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
            --print("Net ERROR or Parameters ERROR")
            onfaild()
        end
    )
end



function GBLua:PVPMatch(_team,_stage,onsuccess,onfaild)

    NetMgr:RequestAPI( 
        "Pvp/startPVP",
        {
            team = _team,
            stage = _stage
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                local data_txt = resp.DataAsText;
                print("data_txt:"..data_txt)
                data_txt = Util.Decompress(resp.Data);
                print("date_text:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    
                    if onsuccess ~= nil then
                        onsuccess()
                    end

                    --onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:PVPMatchCancel(onsuccess,onfaild)

    NetMgr:RequestAPI( 
        "Pvp/cancelPVP",nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                local data_txt = resp.DataAsText;
                print("data_txt:"..data_txt)
                data_txt = Util.Decompress(resp.Data);
                
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    
                    if onsuccess ~= nil then
                        onsuccess()
                    end

                    --onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end



--[[
function GBLua:PVPCancelMatch(onsuccess,onfaild)
    NetMgr:CommonReq(
        GameConfig.OP.PVPCancelMatch,{check="none" },
        function(resp)
            
            onsuccess();
        end,
        function(resp)
            --print("Net ERROR or Parameters ERROR")
            onfaild()
        end
    )
end
]]
function GBLua:GetFailMsg()
    return self.dataMsg
end

function GBLua:verifyActiveCode(_code, onsuccess, onfaild)
    NetMgr:RequestAPI("user/setUserActivationState", {
        code = _code
    },function(resp)
        if resp == nil then
            EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            onfaild();
        else
            local data_txt = resp.DataAsText;
            print("data_txt:"..data_txt)
            data_txt = Util.Decompress(resp.Data);
            print(data_txt)
            
            local data = json.decode(data_txt)
            self:applyCommonMsg(data)

            if data.code == 0 then 
                if onsuccess ~= nil then
                    self.activation = 1
                    onsuccess()
                end
            else
                --发送消息错误消息
                --EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                self.dataMsg = data.msg
                onfaild(data.code);
                
            end
        end
    end)
end

function GBLua:saveTuto( _tt , onsuccess , onfaild,bpre_succ)
    local ttpms = {tuto = _tt}
    if bpre_succ then
        ttpms.pre_succ = 1;
        table.insert( self.tutorial,_tt )
    end
    NetMgr:RequestAPI( 
        "User/saveTuto",ttpms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                local data_txt = resp.DataAsText;
                print("data_txt:"..data_txt)
                data_txt = Util.Decompress(resp.Data);
                
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    if not bpre_succ then
                        table.insert( self.tutorial,_tt )
                    end
                    
                    if onsuccess ~= nil then
                        onsuccess()
                    end

                    --onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
    --[[
    NetMgr:CommonReq(
        GameConfig.OP.Tuto,{check="none"  , step = tostring(_tt)},
        function(resp)
            LG.GB.TutoInfo.Tuto = tonumber(_tt )
            onsuccess();
        end,
        function(resp)
            --LG.GB.TutoInfo.Tuto
            LG.GB.TutoInfo.Tuto = tonumber(_tt )
            onsuccess();
            if onfaild ~= nil then

            end
        end
    )
    ]]
end

function GBLua:isPVPEnable()
    --[[if (GB.LvInfo.Lv < AssetMgr.GConfig.PvpUnlock)
		{
			PopBox.Insatnce.ShowPop(20071, AssetMgr.GConfig.PvpUnlock.ToString());
			return;
		}

		if (!IsPvpOpen)
		{
			PopBox.Insatnce.ShowPop(PvpOpenText);
			return;
        }
    ]]
end

function GBLua:ProcessItems(items)
    
end

function GBLua:GetMRNum()
    return self:getRarityHeroNum(6)
end

function GBLua:getRarityHeroNum(rarity)
    local num=0;
    for k, hero in ipairs(self.heros) do
        if (hero.Rarity or 0) >= rarity then
            num=num+1;
        end
    end
    return num;
end

--教程

function GBLua:isShowingPveRedPoint()
    if not self:isTutoEnd('Chest') then
        return false;
    elseif self:isRunningTeamTutorial() then
        return false;
    elseif self:isRunningBattleTuto() then
        return false;
    elseif self:isRunningQuestTuto() then --任务教程
        return false;
    elseif self:isRunningMix() then --合成依依
        return false;
    --3号位上阵
    elseif self:isRunningTeam3Edit() then
        return false;
    --第二关
    end

    if self.cur_stage <= 105 then
        return true;
    end


    return false;
end

function GBLua:isShowingTeamRedPoint()
    if self.lv == 5 then
        local team1 = self.teams['team1'];
        if team1[4] == -1 and UnityEngine.PlayerPrefs.GetInt(self.id.."Team4Setted", 0) == 0 then
            return true;
        end
    end
    return false;
end

function GBLua:isRunningShowTuto()
    
    if self.skip_tutorial then
        return false;
    end

    -- if string.IsNullOrEmpty(self:getUserName()) then
    if self:getUserName() == "" and self.lv == 1 then
        return true;
    end

    return false
end

function GBLua:isRunningStartingBattle( )
    -- body
    if self.skip_tutorial then
        return false;
    end

    --[[
    if LG.GB.LvInfo.Lv == 1 and LG.GB.TutoInfo.Tuto < 43 then
        -- and LG.GB.Str.Name == ""
        -- return true;
        return true;
    end
    ]]
    if self:isTutoEnd('stg4') then
        return false;
    end
    if self.lv ~= 1 then
        return false;
    end
    local team1 = self.teams['team1'];
    for k,v in pairs(team1) do
        if k == 2 and v == 10001 then
            return true
        end
    end

    return false;

end
--[[
function GBLua:isRunningChestBoxTutorial()
    -- body
    if self.skip_tutorial then
        return false;
    end

    if LG.GB.TutoInfo.Tuto < 47 and LG.GB.LvInfo.Lv==1  then
        return true;
    end

    return false;
end
]]

function GBLua:isRunningTeamTutorial()
    
    if self.skip_tutorial then
        return false;
    end
    if self.lv == 1  then 
        local team1 = self.teams['team1'];
        --[[for k,v in pairs(team1) do
            if v == -1 then
                return true
            end
        end]]
        if team1[1] == -1 then
            return true;
        end
    end
    return false;
end

function GBLua:isRunningSubGift()
    local subS=ActiveConfig.Cfgs.is_subscribe
    if not subS then
        return false
    end

    do 
        return false 
    end

    if self.subscribe_gift == 0 then
        return true
    end
    return false

end

--任务教程
function GBLua:isRunningQuestTuto()
    if self.skip_tutorial then
        return false;
    end


    local manqst = self:getQuestWithQid( 2401 );
    if manqst == nil then
        return false;
    end

    if manqst.state == 1 then
        return true;
    end

    return false;
end

function GBLua:isRunningMix( )

    --合成依依

    if self.skip_tutorial then
        return false;
    end
    
    do return false; end

    -- 10004 
    
    if self.lv == 2 and self:getItemCountById(3004) == 10 and self:getHeroWithHeroId(10004) == nil then
        return true;
    end
    
    return false;
end

--3号位上阵
function GBLua:isRunningTeam3Edit( )
    if self.skip_tutorial then
        return false;
    end

    if #self.heros >= 3 and self.lv == SYSLOCK.team3 then
        local team1 = self.teams['team1'];
        if team1[3] == -1  then
            if not self:isTutoEnd('team3edt') then
                return true;
            end
        end
    end

    return false;
end


--是否跳过基本教程
function GBLua:isSkipTutoBasic()
    return self:isTutoEnd('skip_basic')
end


--没打过
function GBLua:isRunningStage2( )
    if self.skip_tutorial then
        return false;
    end
    
    if self.cur_stage == 102 then
        return false;
    end

    return false;
end

--是否有触发型教程
function GBLua:isRunningAnyLvupTuto( )
    if self.skip_tutorial then
        return false;
    end
    if self:isRunningRoleLvupTuto() then
        return true;
    end
    if self:isRunningXingbingTuto() then
        return true;
    end
    if self:isRunningDressLvup() then
        return true;
    end
    if self:isRunningTalent() then
        return true;
    end
    if self:isRunningDailyAction() then
        return true;
    end
    if self:isRunningAsyncPVP() then
        return true;
    end
    if self:isRunningRealPVP() then
        return true;
    end
    if self:isRunningTalent() then
        return true;
    end
    if self:isRunningTower() then
        return true;
    end
    return false;
end

function GBLua:isRunning15Tuto()
    
    if self.skip_tutorial then
        return false;
    end

    if self.cur_stage == 115 and not self:isTutoEnd('stg15') then
        return true;
    end

    return false;
    
end

function GBLua:isRunningRoleLvupTuto()
    -- do return true end

    if self.skip_tutorial then
        return false;
    end

    if self.lv == SYSLOCK.roleLvUp and not self:isTutoEnd('rolelv') and self:getItemCountById(7) > 0 then
        for k,hero in pairs(self.heros) do
            if hero.lv >= 3 then
                return false
            end
        end
        return true;
    end

    return false;
end

--新兵考核教程
function GBLua:isRunningXingbingTuto( )
    do return false end

    if self.skip_tutorial then
        return false;
    end
    if self.lv == SYSLOCK.novice and not self:isTutoEnd('xingbing') and ActiveConfig:isActiveOpen(ActiveEnum.XB) then
        return true;
    end
    return false;
end

function GBLua:isRunningDressLvup( )
    if self.skip_tutorial then
        return false;
    end

    --必须有纪年
    if self.lv == SYSLOCK.dressLvUp and #self.dress > 0 and not self:isTutoEnd('dresslvup') then
        return true;
    end
    return false;
end

--天赋教程
function GBLua:isRunningTalent( )
    if self.skip_tutorial then
        return false;
    end
    if self.lv >= SYSLOCK.talent and not self:isTutoEnd('talent') then
        return true;
    end
    return false;
end

--基地教程
function GBLua:isRunningBase()
    if self.skip_tutorial then
        return false;
    end
    local bcount = 0
    if self.buildings ~= nil then
        for k,_ddata in pairs(self.buildings) do
            bcount = bcount + 1
        end
    end
    if self.lv >= SYSLOCK.base and bcount == 0 then
        return true;
    end

    return false
end

function GBLua:isRunningBaseCommandCenter()
    if self.skip_tutorial then
        return false;
    end
    if self.lv >= SYSLOCK.base and self.buildings["101"] ~= nil and not self:isTutoEnd('Base') then
        return true;
    end

    return false
end

--宿舍,浴室教程
function GBLua:isRunningRoom()
    do return false end
    if self.skip_tutorial then
        return false;
    end
    if self.lv >= SYSLOCK.bath and not self:isTutoEnd('room') then
        return true;
    end
    return false;
end


--会客室教程
function GBLua:isRunninParlorRoom( )
    do return false end
    if self.skip_tutorial then
        return false;
    end
    if self.lv >= SYSLOCK.livingroom and not self:isTutoEnd('parlor') then
        return true;
    end
    return false;
end

--每日活动
function GBLua:isRunningDailyAction( )
    if self.skip_tutorial then
        return false;
    end
    if self.lv >= SYSLOCK.dailyAct and not self:isTutoEnd('DailyAction') then
        return true;
    end
    return false;
end

--异步pvp
function GBLua:isRunningAsyncPVP( )
    if self.skip_tutorial then
        return false;
    end

    -- if self:doesPuppetOpen() and not self:isTutoEnd('AsynPVP') then
    --     return true
    -- end

    if self:doesPuppetOpen() and not self:isTutoEnd('AsynPVP') then
        return true;
    end
    return false;
end

--同步pvp
function GBLua:isRunningRealPVP( )
    if self.skip_tutorial then
        return false;
    end
    if true then
        return false
    end
    if self.lv >= SYSLOCK.RTA and not self:isTutoEnd('RealPVP') then
        return true;
    end
    return false;
end


--爬塔
function GBLua:isRunningTower( )
    if self.skip_tutorial then
        return false;
    end
    
    if self.lv >= SYSLOCK.tower and not self:isTutoEnd('Tower')  then
        return true;
        --return false;
    end
    return false;
end

function GBLua:isRunningGuildTuto()
    do return false end

    if self.skip_tutorial then
        return false;
    end

    
    if self:isTutoEnd('guild') then
        return false
    end

    if self.lv >= 20 then
        return true
    end
    
    return false

end


function GBLua:isRunningBattleTuto()
    
    if self.skip_tutorial then
        return false;
    end

    --[[local team0 = LG.GB.TeamDic:get_Item(0);
    if LG.GB.TutoInfo.Tuto < 67 and (team0.H0 ~= 0 and team0.H2 ~= 0 and team0.H3 ~= 0) and LG.GB.LvInfo.Lv==1 then
        return true;
    end]]
    --[[if not self:isTutoEnd('stg4') then
        return false
    end]]
    if self.cur_stage == 101 then
        return true;
    end

    return false;
end

function GBLua:isRunningBattleStage1Tuto( )
    
    if self.skip_tutorial then
        return false;
    end
    
    if self.cur_stage == 101 and not self:isTutoEnd('stage1') then
        return true;
    end
    return false
end
function GBLua:isRunningBattleStage4Tuto( )
    
    if self.skip_tutorial then
        return false;
    end
    
    if self.cur_stage == 201 and not self:isTutoEnd('stage201') then
        return true;
    end
    return false
end


function GBLua:isRunningBattleStage3Tuto( )
    
    if self.skip_tutorial then
        return false;
    end
    
    if self.cur_stage == 103 and not self:isTutoEnd('stage3') then
        return true;
    end
    return false
end

function GBLua:isRunningExplore()
    do return false end

    if self.skip_tutorial then
        return false;
    end
    
    if self.lv >= SYSLOCK.entrust and not self:isTutoEnd('Explore') then
        return true;
    end

    return false;
end

function GBLua:isRunningRestaurant()
    do return false end
    if self.skip_tutorial then
        return false;
    end

    if self.lv >= SYSLOCK.restaurant and not self:isTutoEnd('Restaurant') then
        return true;
    end
    return false

end

--无尽关卡教程
function GBLua:isRunningEndlessStage()
    if self.skip_tutorial then
        return false;
    end

    if self.lv >= SYSLOCK.infinity and not self:isTutoEnd('EndlessStage') then
        return true;
    end
    return false

end


--欧美服，问卷调查
function GBLua:isRunningSurveyTuto()
    if self.skip_tuto then
        --return false
    end
    if not isENChannel() then
        return false
    end
    --not self:isTutoEnd("TutoSurvey1") and self.reg_days <= 2
    if not self:isTutoEnd("TutoSurvey1") and self.login_days >=1 and GBIns.lv>=1  then
        return true
    end

    return false
end

--欧美服，问卷调查
function GBLua:isRunningSurveyCreate()
    if self.skip_tuto then
        --return false
    end
    if not isENChannel() then
        return false
    end
    
    if not self:isTutoEnd("TutoSurvey2") and self.login_days >=3 and GBIns.lv>=1 then
        return true
    end

    return false
end
--欧美服，问卷调查
function GBLua:isRunningSurveyCreate2()
    if self.skip_tuto then
        --return false
    end
    if not isENChannel() then
        return false
    end
    
    if not self:isTutoEnd("TutoSurvey3") and self.login_days >=1 and  GBIns.lv>=1 then
        return true
    end

    return false
end



function GBLua:setUserName(val)
    self.nickname = val
end

function GBLua:getUserName()
    return self.nickname or ""
end

function GBLua:resetLv(data)
    if data ~= nil then
        local needDispatchEvent = false
        if data.lv ~= self.lv then
            needDispatchEvent = true
        end
        self.lv = data.lv;
        self.exp = data.exp;
        if needDispatchEvent then
            EventDispatcher.instance():dispatchEvent("playerLvUp")
            self:checkCondGift(4, self.lv)
        end
    end
    self:sdkCheckLv()
end

function GBLua:getLv()
    return self.lv;
end

function GBLua:getRoleMaxLv(hid)
    -- if not isCnChannel() then
    --     return self.lv
    -- end
    local max1 = self.lv + (GConfig.herolv_exceed_teamlv or 50)
    if hid == nil then
        return max1
    end

    local hero = self:getHeroWithHeroId(hid)
    local cfg = StarLevelDic[hero.star2] or {lv = 50}
    local max2 = cfg.lv
    if max1 < max2 then
        return max1
    else
        return max2
    end
end

function GBLua:getDressMaxLv(id)
    -- if not isCnChannel() then
    --     return self.lv
    -- end

    local dress = self:getDressById(id)
    local cfg = StarLevelDic[dress.star] or {lv = 50}
    local max = cfg.lv
    return max
end

--纪年 start --
function GBLua:initDress(dress_list)
    self.dress = {}
    for k,_ddata in pairs(dress_list) do
        self:onNewDress(_ddata)
    end
end

function GBLua:onNewDress( _ddata )
    -- body
    local dss = Dress:New( _ddata )
    if self:getDressById(dss.id) ~= nil then
        self:removeDress(dss.id)
    end

    if table.indexOf(self.dressCompendium, dss.did) == nil then
        table.insert(self.dressCompendium ,dss.did)
    end
    table.insert(self.dress , dss)
    self.dressDic["dress_"..dss.id] = dss
end

function GBLua:isDressUnlock(did)


    for i=1,#self.dressCompendium do
        if tostring(did)==tostring(self.dressCompendium[i]) then
            return true
        end
    end


    return false
end

function GBLua:getDressWithHeroid( _heroid )
    --equipDress
end
-- function GBLua:getDressWithUdid(_udid )
--     -- body
--     for k,v in pairs(self.dress ) do
--         if v.id == _udid then
--             return v;
--         end
--     end
--     return nil;
-- end

function GBLua:getDressList()
    return self.dress
end

function GBLua:getDressById(id)
    if id == nil or id == 0 then
        return nil
    end
    return self.dressDic["dress_"..id];
end

function GBLua:getDressByDId(id)
    if id == nil or id == 0 then
        return nil
    end
    for k,v in pairs(self.dress) do
        if v.did == id then
            return v
        end
    end
    return nil
end

function GBLua:chooseAttr(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Dress/dressRefreshConfirm",
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                if onfaild ~= nil then
                    onfaild();
                end
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                if data.code == 0 then 
                    local obj = data.obj;
                    
                    local dressItem = self:getDressById(pms.dress_id);    

                    dressItem.affix = obj.affix or dressItem.affix
                    dressItem.h_rank = obj.h_rank ;
                    dressItem.a_rank =obj.a_rank;
                    dressItem.d_rank = obj.d_rank;
                    dressItem.d2_rank = obj.d2_rank;

                    if onsuccess ~= nil then
                        onsuccess(obj);
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    if onfaild ~= nil then
                        onfaild(data.code);
                    end
                end

            end
        end
    )


end
--纪年 end --

-- item start --
function GBLua:getGem( )
    return self:getItemCountById(2)
end

function GBLua:getGold()
    return self:getItemCountById(1)
end

function GBLua:getTili()
    -- if self.tili == nil then
    --     self.tili = 0
    -- end
    -- return self.tili

    return self:getItemCountById(4);
end

function GBLua:setTili(val)
    self.tili = val
    self.tiliTest = true
end

function GBLua:getFenchen()
    return self:getItemCountById(3);
end

function GBLua:getRescueCoin()
    return self:getItemCountById(10)
end
function GBLua:getHighRescueCoin()
    return self:getItemCountById(31)
end

function GBLua:getItemCountById(id)
    --if()
    if tonumber(id) == 4 then --体力
        return self:getPhysic();
    end

    if tonumber(id) == 2 then
        -- local payCoreCount = self.items[tostring(32)] or 0
        -- local dif = payCoreCount - self.refund_gem
        -- if dif > 0 then
        --     dif = 0
        -- end
        return (self.items[tostring(id)] or 0) - self.refund_gem
    end

    return self.items[tostring(id)] or 0
end
-- item end --


-- TOWER --
function GBLua:initTower(towerData)
    self.tower = {}
    self.tower.level = towerData.level
    self.tower.reset = towerData.reset
    self.tower.ready = towerData.ready
    self.tower.attribute = towerData.attribute
    self.tower.reset_attribute= towerData.reset_attribute
    self.tower.failNum = towerData.fail_num
    self.tower.challenges = towerData.challenges
    self.tower.maxLevel = towerData.max_level   --历史最高
    self.tower.lastLevel= towerData.old_level   --每周会清
    self.tower.buff = json.decode(towerData.buff)
    self.tower.team = json.decode(towerData.teams)
    self.tower.shopBuy = json.decode(towerData.shop_buy)
    if self.tower.maxLevel == 0 and  UnityEngine.PlayerPrefs.GetInt("yingjiuxingdong", 0) == 1 then
        UnityEngine.PlayerPrefs.SetInt("yingjiuxingdong", 0)
    end
end


function GBLua:getMaxTowerLevel( )
    return self.tower.maxLevel
end

function GBLua:getTowerLastLevel( )
    return self.tower.lastLevel
end

function GBLua:getTowerLevel( )
    return self.tower.level
end

function GBLua:getTowerSDLevel( )
    return 0
end





function GBLua:getTowerResetAttributeLeft()
    --local max_reset= string.split( Rescue.reset_rule, "|")[2];
    local max_reset=1;
    return max_reset - (self.tower.reset_attribute or 0)
end


function GBLua:getTowerResetLeft()
    --local max_reset= string.split( Rescue.reset_rule, "|")[2];
    local max_reset=1;
    return max_reset - (self.tower.reset or 0)
end

function GBLua:getTowerCanFail()
    return self.tower.failNum
end

function GBLua:getTowerMaxLevel( )
    return self.tower.maxLevel
end

function GBLua:getTowerTeam( )
    return self.teams["tower"]
end

function GBLua:getTowerHeros()
    return self.tower.team
end

function GBLua:getTowerBuff()
    return self.tower.buff or {}
end

function GBLua:isTowerReady( )
    if tonumber(self.tower.ready) == 0 then
        return false
    end

    return true
end

function GBLua:getTowerShopBuyCount(_id)
    if self.towerShop == nil or self.towerShop.buy_state == nil then
        return 0
    end

    for k,v in pairs(self.towerShop.buy_state) do
        if k==tostring(_id) then

            return v;

        end

    end
    return 0;
end

function GBLua:saveTowerHeros(onloading, onsuccess, onfaild, pms)
    local _team = pms.team
    NetMgr:RequestAPI( 
        "Tower/saveTowerTeams",
        {
            teams = json.encode(_team)
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.tower.ready = 1;
                    self.tower.team = _team;

                    for i, v in ipairs(_team) do
                        local hero = self:getHeroWithHeroId(v);
                        hero.towerHP = 10000;
                        hero.towerUP = 0;
                    end

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:chooseTowerBuff(onloading, onsuccess, onfaild, chooseIndex)
    NetMgr:RequestAPI( 
        "Tower/choseTowerBuff",
        {
            chose_buff = chooseIndex
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.tower.buff = obj.buff
                    self.tower.level = obj.level
                    self.tower.maxLevel = obj.max_level
                    -- self.tower.level = self.tower.level + 1
                    -- self.tower.maxLevel = self.tower.maxLevel + 1

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:getTowerReward(onloading, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Tower/getTowerLevelRewards",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.tower.level = obj.level
                    self.tower.maxLevel = obj.max_level

                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end                    

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:buyTowerShopItem(onsuccess, onfaild, shopid)
    NetMgr:RequestAPI( 
        "Tower/buyTowerShop",
        {
            shop_id = shopid
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end

                    if obj.rewards ~= nil then
                        for k, v in pairs(obj.rewards) do
                            self:addItem(k, v)
                        end
                    end

                    self.towerShop.buy_state = obj.buy_state

                    onsuccess({rewards = obj.rewards});
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:buyRMBItem(stockid,onfaild)
    --[[NetMgr:RequestAPI(
        "Pay/testRecharge",
        {
            uid = self.id,
            stock_id = stockid,
            move_type = "and"
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            end
        end
    )]]



    --发送消息错误消息
    --EventDispatcher.instance():dispatchEvent("ShowBuyRMBItemBox",nil);
    
    local pv = PurchaseConfig.instance():getItemCfgWithId(stockid)
    local isBreak = false;

    if pv ~= nil then
        local _platform = Util.GetRunningPlatform()
        if _platform == "Android" then
            SDKManager.instance():pay(stockid , pv.billing_and,pv)
        elseif _platform == "IOS" then
            SDKManager.instance():pay(stockid , pv.billing_ios,pv )
        else
            SDKManager.instance():pay(stockid , pv.billing_ios,pv )
        end
        isBreak = true;
    end

    
    if isBreak == false and ActiveConfig.qichengCfg ~= nil and ActiveConfig.qichengCfg.list ~= nil then
        for i=1,#ActiveConfig.qichengCfg.list do
            local pv = ActiveConfig.qichengCfg.list[i];
            --启程补给
            if pv.id == tonumber(stockid) then
                local _platform = Util.GetRunningPlatform() 
                if _platform == "Android" then
                    SDKManager.instance():pay(stockid , pv.billing_and,pv)
                elseif _platform == "IOS" then
                    SDKManager.instance():pay(stockid , pv.billing_ios,pv )
                else
                    SDKManager.instance():pay(stockid , pv.billing_ios,pv )
                end 
                isBreak = true;
                break;
            end
        end
    end
    --遍历君临
    local JunlinDic = ActiveConfig:getJunlinCfg(true)
    if JunlinDic ~= nil and isBreak == false then
        
        for k, tagData in pairs(JunlinDic) do
            --table.insert( self.ShowList_BigGift, v) 
            for _k, pv in pairs(tagData.list) do
                if pv.id == tonumber(stockid) then
                    local _platform = Util.GetRunningPlatform() 
                    if _platform == "Android" then
                        SDKManager.instance():pay(stockid , pv.billing_and,pv )
                    elseif _platform == "IOS" then
                        SDKManager.instance():pay(stockid , pv.billing_ios,pv )
                    else
                        SDKManager.instance():pay(stockid , pv.billing_ios,pv )
                    end 
                    isBreak = true;
                    break
                end
            end
            if isBreak then
                break
            end
        end
    end

    --条件礼包(含新手礼包)
    local cfg = ActiveConfig:getCondGiftCfgById(stockid)
    if cfg and isBreak == false then
        local _platform = Util.GetRunningPlatform() 
        if _platform == "Android" then
            SDKManager.instance():pay(stockid , cfg.billing_and,cfg )
        elseif _platform == "IOS" then
            SDKManager.instance():pay(stockid , cfg.billing_ios,cfg )
        else
            SDKManager.instance():pay(stockid , cfg.billing_ios,cfg )
        end 
        isBreak = true;
    end
end

function GBLua:buyShopItem(shopid, stockid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Shop/buyShop",
        {
            shop_id = shopid,
            stock_id = stockid
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local itemId=nil;
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            itemId=k;
                            self:addItem(k, v)
                        end
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end
                    
                    local Shop = self.Shops[tostring(shopid)]
                    for k,v in pairs(Shop) do
                        if v.stock_id == obj.stock_id then
                            v.buy_cnt = obj.buy_cnt 
                        end
                    end 

                    if obj.physic and obj.physic_left then
                        self:resetPhysicLeftTime(obj.physic, obj.physic_left)
                    end

                    --自动打开宝箱
                    local auto_open_box={};
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            local itJo = ItemDic.instance():getItemCfgWithId(k)
                            if itJo.auto_open ==1 then
                                auto_open_box[tostring(k)] = {
                                    count = v;
                                }  
                            end
                        end
                    end
                    if table.length(auto_open_box)==1 then

                        GBIns:UseTreasureItem(auto_open_box,function (  )
                            
                        end,function (  )
                
                        end)

                    else
                        EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj); 
                    end


                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:getFreeShopItem(stockId, onsuccess, onfaild)
    NetMgr:RequestAPI("Shop/gratisShop", {stock_id = stockId}, function(resp)
        if resp == nil then
            EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            onfaild();
        else
            print("data_txt:"..resp.DataAsText);
            local data_txt = Util.Decompress(resp.Data);
            print("data_txt:"..data_txt)
            local data = json.decode(data_txt)
            self:applyCommonMsg(data)

            if data.code == 0 then 
                local obj = data.obj
                
                if obj.items ~= nil then
                    for k, v in pairs(obj.items) do
                        self:addItem(k, v)
                    end
                end

                if obj.pay_daily ~= nil then
                    self.pay.pay_daily = obj.pay_daily
                end
                if obj.pay_week ~= nil then
                    self.pay.pay_week = obj.pay_week
                end

                if obj.pay_total ~= nil then
                    self.pay.pay_total = obj.pay_total
                end

                --发送消息， 显示ui
                EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                onsuccess();
            else
                --发送消息错误消息
                EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                onfaild(data.code);
            end
        end
    end)
end

--领取基金
function GBLua:GetFundLv(_aid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Shop/getFundLvRewards",
        {
            aid = _aid 
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:addItem(k, v)
                        end
                    end
                    
                    self.pay.fundlv_rew = data.obj.fundlv_rew
                    self.pay.fundlv_freerew = data.obj.fundlv_freerew

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end
--基金是否购买
function GBLua:IsGetFundLv(_id)
    for k,v in pairs(self.pay.fundlv_rew) do
        if tonumber(v) == tonumber(_id) then
            return true   
        end
    end
    return false
end

function GBLua:isFreeFundGot(_id)
    if type(self.pay.fundlv_freerew) == "table" then
        local JinjinInfo = ActiveConfig:getJiJinCfg()
        for _,cfg in pairs(JinjinInfo.cfgs) do
            if tonumber(cfg.id) == tonumber(_id) then
                if table.length(cfg.free_rewards) > 0 then
                    for k, v in pairs(self.pay.fundlv_freerew) do
                        if tonumber(v) == tonumber(_id) then
                            return true
                        end
                    end
                else
                    return true
                end
            end
        end
    end
    return false
end

--领取首充
function GBLua:GetFirstPay(onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Shop/getFirstPunchRewards",
        {

        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:addItem(k, v)
                        end
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end
                    
                    self.pay.pay_first = data.obj.pay_first

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--领取月卡
function GBLua:GetMoonCard(onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Shop/getMonthlyRewards",
        {

        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:addItem(k, v)
                        end
                    end

                    self.pay.month_rew = data.obj.month_rew

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--月卡是否购买
function GBLua:IsBuyMoonCard(_id)

    for k,v in pairs(self.monthly_card) do
        if tonumber(v.card_id) == tonumber(_id) then
            return true   
        end
    end
    --[[
    for k,v in pairs(self.pay.monthly) do
        if tonumber(k) == tonumber(_id) then
            return true   
        end
    end

    ]]

    return false
end

--今日是否已经领取月卡
function GBLua:IsRewMoonCard(_id)
    for k,v in pairs(self.pay.month_rew) do
        if v == _id then
            return true
        end
    end
    return false
end

--检查月卡过期时间
function GBLua:GetMoonCardTime(_id)


    for k,v in pairs(self.monthly_card) do
        if tonumber(v.card_id) == tonumber(_id) then
            local leftTime = v.expire_time - self:GetServerTime()
            local H = leftTime / 60 / 60 / 24
            return math.ceil( H )
        end
    end

    --[[
    for k,v in pairs(self.pay.monthly) do
        if _id == tonumber(k) then
            local leftTime = v - self:GetServerTime()
            local H = leftTime / 60 / 60 / 24
            return math.ceil( H )
        end 
    end
    ]]

end

--刷新神秘商店
function GBLua:ResetShop(shopid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Shop/resetShop",
        {
            shop_id = shopid,
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                
                
                if data.code == 0 then 
                    local obj = data.obj
                    
                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end
                    
                    self.shop_reset = obj.shop_reset
                    self:initShopResetState(obj.reset_state)
                    self:resetShopWithId(shopid, obj.shops)

                    onsuccess();
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


--获取商店信息
function GBLua:GetShopData(shopid,onsuccess)
    NetMgr:RequestAPI( 
        "Shop/getShopData",
        {
            shop_id=shopid
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
            else
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                                        
                    self:resetShopWithId(shopid, obj.shop_data)

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end


function GBLua:resetTower(onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Tower/resetTower",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    self.tower.reset=1;
                    --[[


                    self.teams["tower"] = {-1, -1, -1, -1}

                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end
                    ]]

                    for k,hero in pairs(self.heros) do
                        hero.towerHP=10000;
                        hero.towerUP=0;
                    end

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code)
                end
            end
        end
    )
end

function GBLua:resetTowerAttribute(onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Tower/resetTowerAttribute",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    
                    self:initTower(obj)



                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code)
                end
            end
        end
    )
end


function GBLua:pullTowerRank(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Ranking/getTowerRanking",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.rankInfo.towerRanks = obj.list
                    self.myTowerRank.score = obj.myscore
                    self.myTowerRank.rank = obj.myrank
                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code)
                end
            end
        end
    )
end
--END

-- #region日服账号系统
--[[
    @desc: 重置引继码
    time:2019-06-27 17:30:53
    --@switchCode: 引继码
	--@onsuccess:
]]
function GBLua:JPResetPassword(switchCode, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Login/resetPassword",
        {
            id = UnityEngine.PlayerPrefs.GetString("UserId"),
            oldpwd = UnityEngine.PlayerPrefs.GetString("password"),
            newpwd = switchCode
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj;
                    self.password = switchCode
                    UnityEngine.PlayerPrefs.SetString("password", switchCode);
                    UnityEngine.PlayerPrefs.SetInt("JPSwitchCodeFlag", 1)
                    if obj ~= nil and obj.account ~= nil then
                        UnityEngine.PlayerPrefs.SetString("account", obj.account);
                    end
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                end
            end
        end
    )
end

--[[
    @desc: 继承数据
    time:2019-06-27 17:27:35
    --@pms: JpId: 日服账号id， switchCode: 引继码
	--@onsuccess: 成功之后重置本地账号密码，重置本地引继码状态，返回主界面，重新登陆
]]
function GBLua:JPGetPasswordAccount(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Login/getPasswordAccount",
        {
            id = pms.JpId,
            pwd = pms.switchCode
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj;
                    UnityEngine.PlayerPrefs.SetString("account", obj.account);
                    UnityEngine.PlayerPrefs.SetString("password", obj.password);
                    UnityEngine.PlayerPrefs.SetString("UserId", pms.JpId)
                    UnityEngine.PlayerPrefs.SetInt("JPSwitchCodeFlag", 0)
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end
-- END


---------------------------------------
--------- 离线任务（基地/委托）----------
---------------------------------------
--获取委托数据  hires: 佣兵  entrustList：离线任务
function GBLua:getEntrustData(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Lxquest/getLxQuestData",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.hires = obj.hires
                    self.entrustList = obj.lxquests
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:startEntrustMission(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Lxquest/startLxQuest",
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    local mission = obj.lxquest;
                    for i, v in ipairs(self.entrustList) do
                        if v.id == mission.id then
                            self.entrustList[i] = mission
                            break;
                        end
                    end

                    for i = 1,3 do
                        local mid = pms["hero"..i]
                        if mid ~= nil and mid ~= 0 then
                            local hero = nil
                            if mid < 30000 then
                                hero = self:getHeroWithHeroId(mid)
                                hero.entrust = 1
                            else
                                hero = self:getMercenaryByMid(mid)
                                hero.canuse = hero.canuse - 1
                            end
                        end
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:finishEntrustMission(pms, onsuccess, onfaild)
    -- luaIdePrintWarn(json.encode(pms))
    NetMgr:RequestAPI(
        "Lxquest/finishLxQuest",
        {rs = json.encode(pms)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    local missions = obj.lxquests
                    for _i,mission in ipairs(missions) do
                        for i, v in ipairs(self.entrustList) do
                            if v.id == mission.id then
                                self.entrustList[i] = mission
                                break;
                            end
                        end
                    end
                    onsuccess()
                else
                    if data.code~=21548 then
                        EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    else
                        luaIdePrintWarn(json.encode(pms))
                    end
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getEntrustReward(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Lxquest/gainRewardsLxQuest",
        {rs = json.encode(pms)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local rewards = obj.rewards
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    for k, v in ipairs(pms) do
                        local mission = self:getEntrustMissionByEid(v.id)
                        for i = 1,3 do
                            local mid = mission["hero"..i]
                            if mid ~= nil and mid ~= 0 then
                                local hero = nil
                                if mid < 30000 then
                                    hero = self:getHeroWithHeroId(mid)
                                    hero.entrust = 0
                                else
                                    hero = self:getMercenaryByMid(mid)
                                    hero.canuse = hero.canuse + 1
                                end
                            end
                        end
                    end
                    

                    self.entrustList = obj.lxquests

                    onsuccess(rewards)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:lvUpMercenary(mid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Hire/hireLvUp",
        {id = mid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    local mercenary = obj.uhire
                    for i, v in ipairs(self.hires) do
                        if v.id == mercenary.id then
                            self.hires[i] = mercenary
                            break;
                        end
                    end
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:unlockMercenary(data)
    if self.hires == nil or #self.hires == 0 then
        return
    end

    for i,v in ipairs(self.hires) do
        if v.id == data.id then
            self.hires[i] = data
            break;
        end
    end
end

function GBLua:getMercenaryByMid(mid)
    for i, v in ipairs(self.hires) do
        if v.mid == mid then
            return v
        end
    end
end

function GBLua:getEntrustMissionByEid(eid)
    for i, v in ipairs(self.entrustList) do
        if v.id == eid then
            return v
        end
    end
end

function GBLua:refreshEntrustMission(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Lxquest/refreshLxQuest",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    self.entrustList = obj.lxquests

                    self.lxRefreshCount = obj.lxq_dref_num
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:recruitMercenary(id, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Hire/hireMercenary",
        {id = id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    local merData = obj.uhire
                    for i, v in ipairs(self.hires) do
                        if v.id == merData.id then
                            self.hires[i] = merData
                            break;
                        end
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end
-------------   END     ---------------


--CDK
function GBLua:CDKeyReq(cdk, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "User/getExchangeCodeRewards",
        {code = cdk,channel_key = GameConfig.channel},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local rewards = obj.rewards
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    onsuccess(rewards)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

------------- ###铭文系统### --------------
---------------  start  ------------------
function GBLua:initStoneSys(slot, stones)
    for k, v in pairs(slot) do
        self.slots[k] = json.decode(v)
    end

    for i, v in ipairs(stones) do
        self:newStone(v)
    end
end

function GBLua:requireStoneData(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Mingwen/getMingwenInfo",
        nil,
        function(resp) 
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj;
                    for k, v in pairs(obj.slot) do
                        self.slots[k] = json.decode(v)
                    end

                    for i, v in ipairs(obj.mingwen) do
                        self:newStone(v)
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getSlotInfoByJobId(jid)
    if jid == nil then
        return nil
    end

    return self.slots["class_"..jid]
end

function GBLua:getStoneById(id)
    if id == nil then
        return nil
    end

    return self.stones["stone_"..id]
end

-- mid .."_"..lv.."_"..add
function GBLua:getStoneByInfoStr(infoStr)
    return self.stonesDic[infoStr]
end

function GBLua:newStone(data)
    local stone = Stone:New(data)
    self.stones["stone_"..data.id] = stone
    self.stonesDic[stone.mid.."_"..stone.lv.."_"..stone.add] = stone
end

--获取插槽内容
--如果有，返回铭文实体， 如果没有，返回空
function GBLua:getSlotContent(jobid, slotid)
    if slotid == nil then
        jobid = math.ceil(jobid / 100)
        slotid = jobid%100
    end

    local slot = self.slots["class_"..jobid]
    if slot ~= nil then
        return self:getStoneById(slot[tonumber(slotid)])
    else
        return nil
    end 
end

function GBLua:lockStone(sid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Mingwen/lockedMingwen",
        {id = sid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local stone = self:getStoneById(sid)
                    stone.locked = obj.locked

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:upgradeStone(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Mingwen/lvupMingwen",
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local stone = self:getStoneById(pms.id)

                    self.stonesDic[stone.mid .. "_" .. stone.lv .. "_" .. stone.add] = nil
                    stone.lv = obj.lv
                    self.stonesDic[stone.mid .. "_" .. stone.lv .. "_" .. stone.add] = stone

                    local items = obj.items
                    for k, v in pairs(items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--[[{
    tab结构：[{"id":4,"count":1}]
}]]
function GBLua:decomposeStone(tab, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Mingwen/destroyMingwen",
        {rs = json.encode(tab)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    for k, v in pairs(tab) do
                        local stone = self:getStoneById(v.id)
                        stone.count = stone.count - v.count
                        if stone.count < 0 then
                            stone.count = 0
                        end
                    end
                    local rewards = obj.rewards
                    for k,v in pairs(rewards) do
                        self:addItem(k,v)
                    end

                    onsuccess(rewards)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--[[
pms{
    id:铭文id
    job:职业
    socket_id:铭文槽下标
}
]]
function GBLua:equipStone(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Mingwen/equipMingwen",
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local stone = self:getStoneById(pms.id)
                    stone.count = stone.count - 1
                    stone.slot = json.decode(obj.equip_slot)
                    local slot = self.slots["class_"..pms.job]
                    slot[pms.socket_id] = pms.id

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--[[
    pms:{
        job:
        socket_id:
    }
]]
function GBLua:unequipStone(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Mingwen/unloadMingwen",
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local slot = self.slots["class_"..pms.job]
                    local stoneId = slot[pms.socket_id]
                    local stone = self:getStoneById(stoneId)
                    stone.count = stone.count + 1
                    stone.slot = json.decode(obj.equip_slot)
                    slot[pms.socket_id] = 0
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:unequipAllStone(job, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Mingwen/unloadJobMingwen",
        {job = job},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local slot = self.slots["class_"..job]
                    for i, v in ipairs(slot) do
                        local slotid = job * 100 + i
                        if v ~= 0 then
                            local stone = self:getStoneById(v)
                            local index = table.indexOf(stone.slot, slotid)
                            if index ~= nil then
                                table.remove( stone.slot, index)
                            end
                            stone.count = stone.count + 1
                        end
                        slot[i] = 0
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--消消乐
function GBLua:getXXLInfo(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Xxl/getXXLInfo",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    for k, v in pairs(obj) do
                        self:newXXL(v)
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:newXXL(data)
    local oldxxl = self:getXXLById(data.id)
    if oldxxl ~= nil then
        oldxxl:refreshMe(data)
        return 
    end

    local xxl = XXLEntity:New(data)
    self.xxls["xxl_"..xxl.id] = xxl
end

function GBLua:getXXLById(id)
    return self.xxls["xxl_"..id]
end

function GBLua:getXXLByXid(xid)
    for k, v in pairs(self.xxls) do
        if v.xid == xid then
            return v
        end
    end
    return nil
end

function GBLua:resetXXL(id, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Xxl/resetXXL",
        {id = id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self:newXXL(obj.xxl)

                    self.xxlResetCnt = obj.xxl_reset_num
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:useXXLItem(id, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Item/useXXLItem",
        {id = id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self:newXXL(obj.xxl)
                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--处理消消乐(存步数或者结算)
--[[
{
    id：自增id
    steps:步数数组
    mw_rs:选择铭文数组
}
]]
function GBLua:processXXL(pms, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Xxl/processXXL",
        pms,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self:newXXL(obj.xxl)
                    
                    local stones = obj.mw_info
                    if stones then
                        for k, v in pairs(stones) do
                            self:newStone(v)
                        end
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--[[
    attrs:  1-hp,2-atk,3-def1,4-def2,5-luck,6-crtdmg
]]
function GBLua:getStonesAttrByJob(jobid)
    local slot = self.slots["class_"..jobid]
    local attrs = {0, 0, 0, 0, 0, 0}
    for k, v in pairs(slot) do
        if v ~= 0 then
            local stone = self:getStoneById(v)
            if stone then
                local subAttrs = stone:getAttrs()
                for i = 1, 6 do
                    attrs[i] = attrs[i] + subAttrs[i]
                end
            end
        end
    end

    return attrs
end
---------------   end   ------------------

---------------  Guild  ------------------
function GBLua:haveNewGuildInvitation() 
    if self.guildRed then
        return true
    end

    return false
end

function GBLua:haveNewGuildApplication()
    if self.guildRed then
        return true
    end

    return false
end

function GBLua:onNewGuildApply(msg)
    if self:inGuild() then
        local job = self:getMyGuildJob()
        if job >= 3 then
            self.guildRed = true
            EventDispatcher.instance():dispatchEvent("newGuildMsg")
        end
    end
end

function GBLua:onNewInvitation(msg)
    if not self:inGuild() then
        self.guildRed = true
        EventDispatcher.instance():dispatchEvent("newGuildMsg")
    end
end

function GBLua:inGuild( )
    if self.myGuildInfo ~= nil then
        if self.myGuildInfo.curr_guild ~= 0 and self.myGuildInfo.curr_guild ~= nil then
            return true
        end        
    end

    return false
end

function GBLua:getMyGuildJob()
    if self:inGuild() then
        return tonumber(self.myGuildInfo.job) or 0
    end
    
    return -1
end


function GBLua:getGuildId()
    if self:inGuild() then
        return tonumber(self.myGuildInfo.curr_guild)
    end
    return 0
end

function GBLua:getGuildLv()
    if self:inGuild() then
        --logError(self.guildInfo)
        return tonumber(self.guildInfo.lv) or 0

    end
    
    return 0
end


function GBLua:getGuildInfo(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getInfo",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    self.myGuildInfo = obj.info
                    self.guildInfo = obj.guild
                    
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:createGuild(name, desc, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/createGuild",
        {name = name, descr = desc},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    self.myGuildInfo = obj.info
                    self.guildInfo = obj.guild

                    local _items = obj.items
                    if _items~= nil then
                        for k,v in pairs(_items) do
                            self:refeshItem(k,v)
                        end
                    end
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:exitGuild(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/secedeGuild",
        {guild_id = self:getGuildId()},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    self.myGuildInfo = obj.info
                    self.guildInfo = {}
                    self.myGuildInfo.curr_guild = 0

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getGuildLog(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getGuildLog",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


function GBLua:GuildUpdateIcon(icon,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/updateIconGuild",
        {icon=icon},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.guildInfo = data.obj
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--[[
    if searchMode == 0 then
        return rankList
    else
        if keyWord == nil or "" then
            return Random 10 x NotFullGuild
        else
            return keyWord related guild
        end
    end
]]
function GBLua:getGuildList(keyWord, searchMode, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getGuildList",
        {parm = keyWord, search = searchMode},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getApplyList(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getGuildApplyList",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    local list = {}
                    for k, v in pairs(obj) do
                        -- if (tonumber(v.curr_guild) or 0) == 0 then
                            table.insert(list, v)
                        -- end
                    end
                    self.guildApplyList = list
                    self.guildRed = #list > 0
                    onsuccess(list)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getInviteUserList(keyWord, searchMode, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getInviteUserList",
        {parm = keyWord, search = searchMode},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:submitApplication(gid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/joinApplyGuild",
        {guild_id = gid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:submitAllApplication(ids, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/joinApplyGuildAll",
        {ids = json.encode(ids)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:cancelApplication(aid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/cancelJoinApplyGuild",
        {id = aid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getGuildMemberList(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getGuildUserList",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:submitGuildIntro(content, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/updateDescrGuild",
        {descr = content},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.guildInfo = obj
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:openGuildPhasedBox(bType, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getQuestProgressRews",
        {type = bType},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.myGuildInfo = obj.info

                    if obj.rewards then
                        local rewards = obj.rewards
                        for k, v in pairs(rewards) do
                            self:addItem(k, v)
                        end
                    end

                    onsuccess(obj)
                    EventDispatcher.instance():dispatchEvent("ShowRewards",obj);
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:checkInvitation(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getGuildInviteList",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    self.guildInvitationList = obj
                    self.guildRed = #obj > 0
                    
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:invitePlayerToGuild(uid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/inviteJoinGuild",
        {inv_uid = uid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--操作主体是没进公会的玩家
function GBLua:rejectAllGuildInvitation(ids, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/refusedApplyGuildAll",
        {ids = json.encode(ids), state = 1},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    self.guildInvitationList = {}
                    self.guildRed = false
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--拒绝玩家申请 ，操作主体：公会管理员
function GBLua:rejectAllApplication(ids, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/refusedApplyGuildAll",
        {ids = json.encode(ids), state = 2},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    self.guildApplyList = {}
                    self.guildRed = false
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:agreeAllApplication(ids, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/agreeApplyGuildAll",
        {ids = json.encode(ids)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.myGuildInfo = obj.info
                    self.guildInfo = obj.guild

                    self.guildApplyList = {}
                    self.guildRed = false
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:rejectGuildInvitation(id, onsuccess, onfaild)
    onsuccess()

    NetMgr:RequestAPI(
        "Guild/confurmInviteGuild",
        {id = id, state = 2, pre_succ = 1},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.myGuildInfo = obj.info
                    self.guildInfo = obj.guild

                    if self.guildInvitationList then
                        local index = nil
                        for k, v in pairs(self.guildInvitationList) do
                            if v.id == id then
                                index = k
                                break
                            end
                        end
                        if index then
                            table.remove(self.guildInvitationList, index)
                            self.guildRed = #self.guildInvitationList > 0
                        end
                    end

                    -- onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:agreeGuildInvitation(id, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/confurmInviteGuild",
        {id = id, state = 1},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.myGuildInfo = obj.info
                    self.guildInfo = obj.guild

                    self.guildInvitationList = {}
                    self.guildRed = false
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:agreePlayerApplication(id, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/confirmApplyGuild",
        {id = id, state = 1},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    -- self.myGuildInfo = obj.info
                    self.guildInfo = obj.guild

                    local index = nil
                    if self.guildApplyList then
                        for k, v in pairs(self.guildApplyList) do
                            if v.id == id then
                                index = k
                                break
                            end
                        end
                        if index ~= nil then
                            table.remove(self.guildApplyList, index)
                        end
                        self.guildRed = #self.guildApplyList > 0
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:rejectPlayerApplication(id, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/confirmApplyGuild",
        {id = id, state = 2},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then

                    if self.guildApplyList then
                        local index = nil
                        for k, v in pairs(self.guildApplyList) do
                            if v.id == id then
                                index = k
                                break
                            end
                        end
                        if index ~= nil then
                            table.remove(self.guildApplyList, index)
                        end
                        self.guildRed = #self.guildApplyList > 0
                    end
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:setMemberJob(uid, job, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/appointJobGuild",
        {appoint_uid = uid, job = job},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.guildInfo = obj.guild
                    if job == 4 then
                        self.myGuildInfo.job = 0
                    end
                    local ulist = obj.user_list
                    onsuccess(ulist)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:removeFromGuild(uid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/kickoutGuild",
        {kick_uid = uid, guild_id = self:getGuildId()},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    if obj.guild then
                        self.guildInfo = obj.guild
                    end
                    if obj.info ~= nil then
                        self.myGuildInfo = obj.info
                    end
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:guildSign(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/dailySignRewards",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.myGuildInfo = obj.info
                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end
                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getGuildQuestList(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/getGuildQuests",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:canGuildSign()
    if not self:inGuild() then
        return false
    end

    local now = self:getServerDateStamp()
    local nowDay = timeStampToDay(now)

    return nowDay ~= tostring(self.myGuildInfo.last_signdate)
end

function GBLua:canGuildDailyBoxGet( )
    if not self:inGuild() then
        return false
    end

    local got = self.myGuildInfo.daily_receive or 0
    local progress = self.myGuildInfo.daily_progress or 0
    local cfg = ProgressConfig.instance():getCfgWithId(1002)

    local curId = 0
    local gotId = 0
    for k, v in pairs(cfg.progress) do
        if progress >= v.goal_val then
            curId = k;
        else
            break
        end
    end

    for k, v in pairs(cfg.progress) do
        if got >= v.goal_val then
            gotId = k;
        else
            break
        end
    end

    return gotId < curId
end

function GBLua:canGuildPersonalBoxGet()
    if not self:inGuild() then
        return false
    end

    local got = self.myGuildInfo.achieve_receive or 0
    local progress = self.myGuildInfo.achieve_progress or 0
    local cfg = ProgressConfig.instance():getCfgWithId(1003)

    local curId = 0
    local gotId = 0
    for k, v in pairs(cfg.progress) do
        if progress >= v.goal_val then
            curId = k;
        else
            break
        end
    end

    for k, v in pairs(cfg.progress) do
        if got >= v.goal_val then
            gotId = k;
        else
            break
        end
    end

    return gotId < curId
end

function GBLua:canJoinGuild()
    if self:inGuild() then
        return false
    end

    local cd_time = self.myGuildInfo.cd_time
    local now = self:GetServerTime()
    return (now - cd_time) > 86400
end

function GBLua:onGuildChange(msg)
    local data = msg.data

    local oldGuildId = tonumber(self:getGuildId())

    if data.info then
        if tonumber(data.info.id) == tonumber(self.id) then
            self.myGuildInfo = data.info
        end
    end
    if data.guild then
        self.guildInfo = data.guild
    end

    local newGuildId = tonumber(self:getGuildId())

    EventDispatcher.instance():dispatchEvent("refreshGuildUI", {isChange = oldGuildId ~= newGuildId});
    print("new GuildId is " .. newGuildId)
    if oldGuildId ~= newGuildId and newGuildId == 0 then
        EventDispatcher.instance():dispatchEvent("popMessage", {id = 20224})
    end
end

---------------   end   ------------------

--------------- 
function GBLua:buyChallengeCount(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Asynpvp/buyChallengeCount",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    self.chanllengeCount = obj.challenge_time
                    self.asyncBuyCount = obj.buy_time
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:feedbackReq(content, onsuccess, onfaild)
    Util.CreateHttpDelegate(GameConfig.BG_API_ADDRESS  .."/addGameFeedBackInfo", 
        {
            uid = self.id,
            uname = self:getUserName(),
            content = content,
            sid = GameConfig.SID,
            ftype = 1,
            move = 111
        },
        nil,
        function(req, resp) 
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                -- local data_txt = Util.Decompress(resp.DataAsText);
                -- print("data_txt:"..data_txt)
                local data = json.decode(resp.DataAsText)

                if data.code == 0 then
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


------friend----------

--拉取好友列表/搜索好友
function GBLua:getFriendList(fid,refesh,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Friend/getFriendList",
        {parameter=fid,refresh=refesh},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--添加好友
function GBLua:applyFriend(uids,onsuccess, onfaild)
    local ids=json.encode(uids)
    NetMgr:RequestAPI(
        "Friend/applyFriend",
        {uids=ids},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--同意好友
function GBLua:setFriendApply(ids,state,onsuccess, onfaild)
    local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Friend/setFriendApply",
        {ids=ids,state=state},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--删除好友
function GBLua:deleteFriend(id,onsuccess, onfaild)

    NetMgr:RequestAPI(
        "Friend/deleteFriend",
        {id=id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    local temp={};
                    local d={};
                    d.id=obj.id;
                    table.insert( temp, d )
                    onsuccess(temp)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--赠送友情点
function GBLua:giveFriendShipPoint(ids,onsuccess, onfaild)
    local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Friend/giveFriendShipPoint",
        {ids=ids},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--领取友情点
function GBLua:gainFriendShipPoint(ids,onsuccess, onfaild)
    local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Friend/gainFriendShipPoint",
        {ids=ids},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                        self.daily_fship_point=self.daily_fship_point+v;--更新每日友情点
                    end
                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--邀请pvp
function GBLua:inviteFriendPvp(id,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Friend/inviteFriendPvp",
        {id=id,team=self.cur_team},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--接受拒绝pvp
function GBLua:setFriendPvpInvite(id,state,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Friend/setFriendPvpInvite",
        {id=id,state=state, pre_succ = 1,team=self.cur_team},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--取消pvp
function GBLua:cancelInviteFriendPvp(id,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Friend/cancelInviteFriendPvp",
        {id=id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end
--PVP·改 邀请pvp
function GBLua:invitePvp(room_id,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Pvp/invitePvp",
        {room_id =room_id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self.inviteCode = obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:setInvitePvp(id,state,onsuccess, onfaild,is_battle )
    NetMgr:RequestAPI(
        "Pvp/setInvitePvp",
        {id=id,state =state,is_battle = is_battle},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:cancelInvitePvp(id,state,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Pvp/cancelInvitePvp",
        {id=id,state = state},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end
function GBLua:getPvpRecordList(stage_id,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Pvp/getRecordList",
        {stage_id = stage_id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getPvpRecordDetail(id,onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Pvp/getRecordDetail",
        {id = id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end



function GBLua:getParlorRoomData( _id , onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Parlor/getParlorRoomData",{uid = _id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    onsuccess(obj);

                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )

end


function GBLua:getParlorVisitLog(  onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Parlor/getParlorVisitLog",nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )

end


function GBLua:resetParlorHeros(_heros , onsuccess , onfaild)

    NetMgr:RequestAPI( 
        "Parlor/resetHeros",{heros = json.encode(_heros) },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


function GBLua:getParlorExpItem(_type,onsuccess , onfaild)

    
    NetMgr:RequestAPI( 
        "Parlor/getParlorExpItem",{etype = _type },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    if obj.items ~= nil then

                        for k,v in pairs(obj.items) do
                            self:addItem(k,v)
                        end
                        
                    end

                    
                    
                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);
                    
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--好友点击
function GBLua:onParlorFriendClick(fid , _sid , onsuccess , onfaild)
    
    NetMgr:RequestAPI( 
        "Parlor/onFriendClick",{uid = fid ,  sid = _sid },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    if obj.items ~= nil then
                        
                        for k,v in pairs(obj.items) do
                            self:addItem(k,v)
                        end
                    end
                    self.click_time=obj.click_time
                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);
                    
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


--爬塔商店
function GBLua:getTowerShopInfo( onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Tower/getTowerShopInfo",nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.towerShop=obj;

                    --刷新物品
                    if obj.items~=nil and obj.items~="" then
                        for k,v in pairs(obj.items) do
                            self:refeshItem(k,v)
                        end
                    end

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


--爬塔扫荡
function GBLua:handleWannaSweep(teamid,stageid,sweepcount, onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Battle/handleWannaSweep",{
            team=teamid,
            stage=stageid,
            sweep_count=sweepcount
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                --print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    

                    local obj = data.obj

                    if obj.shili ~= nil then
                        
                        self:updateShili( obj.shili );
                    end

                    --增加物品
                    for k,v in pairs(obj.items) do
                        self:addItem(k,v)
                    end

                    --消耗物品
                    if obj.cost_items~= nil then
                        for k,v in pairs(obj.cost_items) do
                            self:refeshItem(k,v)
                        end
                    end

                    local heros = obj.heros;

                    obj.teamDiff = {}
                    obj.teamDiff.oldExp = obj.oldexp;
                    obj.teamDiff.oldLv = obj.oldlv;
                    obj.teamDiff.newExp = obj.exp;
                    obj.teamDiff.newLv = obj.lv;


                    
                    obj.heroDiff = {};

                    self:resetLv(obj)
                    self:sdkCheckLv()

                    for k,v in pairs(heros) do
                        local hero = self:getHeroWithId(v.id);
                        local diff = {}
                        diff.id = v.id;
                        diff.oldLv = hero.lv;
                        diff.oldExp = hero.exp;
                        diff.newLv = v.lv;
                        diff.newExp = v.exp;

                        table.insert( obj.heroDiff, diff)
                        hero:resetHeroData(v); --更新角色信息
                    end
                    --updateShili
                    if obj.tower then
                        self:initTower(obj.tower)
						
                        if obj.isWinner then
                                
                            for i,v in ipairs(obj.alive_heros) do
                                local hero = self:getHeroWithHeroId(v.sid)
                                if hero then
                                    hero.towerHP = v.hppct
                                    hero.towerUP = v.uppct
                                end
                            end
							

                            local team = self:getTowerTeam()
							
                            for i, v in ipairs(obj.tower_dead) do
                                local hero = self:getHeroWithHeroId(v)
                                    if hero then
                                    hero.towerHP = 0
                                    hero.towerUP = 0
                                    local index = table.indexOf(team, v);
                                    if index ~= nil then
                                        team[index] = -1
                                    end
                                end
                            end

                            self.teams["tower"] = team
                            
                        end
                    end
                    if obj.stage ~= nil then
                        self:resetStage(obj.stage, false);
                    end
                    if obj.cur_stage ~= nil then
                        if self.cur_stage ~= obj.cur_stage then
                            self.cur_stage = obj.cur_stage
                            
                        end
                    end

                    if obj.daily_love ~= nil then
                        self.daily_love = tonumber(obj.daily_love) or 0
                    end

                    if obj.day_chaps ~= nil then
                        self:initDailyChapters(obj.day_chaps)
                    end

                    if obj.team_skills then
                        for i = 1, 4 do 
                            self.teams["skill"..i] = obj.team_skills["skill"..i]
                        end
                        self.teams["skillt"] = obj.team_skills["skillt"]
                    end


                    
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

--创角签到
function GBLua:regSign( onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Activity/createRoleSign",nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.activity.createrole_sign = obj.createrole_sign;
                    local rewards = obj.items;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end
                    
                    local now = self:getServerDateStamp()
                    local nowDay = timeStampToDay(now)
                    self.activity.last_createrole = nowDay;
                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end



--活动签到
function GBLua:evenSign( onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Activity/evenSign",nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.activity.even_signdays=obj.even_signdays;
                    local rewards = obj.items;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end
                    
                    local now = self:getServerDateStamp()
                    local nowDay = timeStampToDay(now)
                    self.activity.last_evensign = nowDay;
                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


--改变好友状态
function GBLua:changeFriendInvite(invite, onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "User/changeFriendInvite",{friend_invite=invite},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.friend_invite=obj.friend_invite;

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end


--领取成长任务宝箱
function GBLua:getLvUpQuestReward(pt, onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Quest/getGrowupRewards",{goal=pt},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end
                    
                    local gs=json.decode(obj.growup_state);
                    self.growup_state=gs;

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

------friend end------

function GBLua:sdkCheckHero( )
    local heroCount = #self.heros
    local trigger = math.floor(heroCount / 5)
    if trigger > 5 then
        trigger = 5
    end
    if trigger > self.sdkHeroTrigger then
        SDKManager.instance():onGetHero(trigger)
        self.sdkHeroTrigger = trigger
    end

    -- self:checkSpecialQuest()
end

function GBLua:sdkCheckLv( )
    local trigger = self.lv --math.floor(self.lv / 10)
    --[[if trigger > 5 then
        trigger = 5
    end]]
    if trigger > self.sdkLvTrigger then
        SDKManager.instance():onLvUp(self.lv)
        self.sdkLvTrigger = trigger
    end
    --SDKManager.instance():onLvUp(self.lv)
end

--首冲奖励的红点(可以领取的时候出现)
function GBLua:redPoint_canGetShouchong( )
    local PayInfo = self:GetShouChongInfo()
    if PayInfo==1 then
        return true;
    end
    return false;
end


--月卡的红点(可以领取的时候出现)
function GBLua:redPoint_canGetYueka( )
    local ShopList = self:getShop(6)
    for k,v in pairs(ShopList) do
        local yueka=v;
        --普通月卡
        if yueka.stock_id == 6001 then
            if self:IsBuyMoonCard(yueka.stock_id) then
                local leftDays=self:GetMoonCardTime(yueka.stock_id);
                if leftDays>=1 then
                    if not self:IsRewMoonCard(yueka.stock_id) then
                        return true;
                    end
                end
            end
        --特权月卡
        else
            return false;
        end
    end
    return false;
end


--成长基金的红点(可以领取的时候出现)
function GBLua:redPoint_canGetJijin( )
    local Shop = self:getShop(7)
    if Shop then
        local stock_id = tonumber(Shop[1].stock_id)
    
        local JinjinInfo = ActiveConfig:getJiJinCfg()
        if JinjinInfo ~= nil then
            
            for k,v in pairs(JinjinInfo.cfgs) do
                local JiJin=v;
                if self.lv >= JiJin.lv then
                    if (not self:IsFirstBuy(stock_id) and not self:IsGetFundLv(JiJin.id)) or not self:isFreeFundGot(JiJin.id) then
                        return true;
                    end
                end
            end 
        end
    end


    return false;
end

--成长礼包红点
function GBLua:redPoint_haveNewCZPacket()

    local shops = self:getShop(12)
    if shops then
        for k, v in pairs(shops) do
            local pcfg = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
            if pcfg.par~= nil and pcfg.par~= "" then
                --需要解锁的
                if not GBIns:IsStageDone(pcfg.par) then
    
                    --免费的没领取的
                    if pcfg.cost_pay == 0 or pcfg.cost_pay == nil then
                        if v.buy_cnt==0 then
                            return true
                        end
                    else
                        --付费的
                        --if UnityEngine.PlayerPrefs.GetInt("LvUpPacketTag_"..v.stock_id.."_"..self.id, 0) == 0 then
                          --  return true
                        --end

                        if v.buy_cnt == 0 then
                            return false
                        end
                    end
    
                end
            else
    
                --免费的没领取的
                if pcfg.cost_pay == 0 or pcfg.cost_pay == nil then
                    if v.buy_cnt==0 then
                        return true
                    end
                else
                    --付费的
                  --  if UnityEngine.PlayerPrefs.GetInt("LvUpPacketTag_"..v.stock_id.."_"..self.id, 0) == 0 then
                      --  return true
                  --  end
                  if v.buy_cnt == 0 then
                      return false
                  end
                end
    
            end
        end
    end
    return false
end

function GBLua:setLvUpPacketTag( )
    local shops = self:getShop(12)
    for k, v in pairs(shops) do
        local pcfg = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)

        if pcfg.par~= nil and pcfg.par~= "" then
            --付费礼包
            if pcfg.cost_pay ~= 0 and pcfg.cost_pay ~= nil then
                if not GBIns:IsStageDone(pcfg.par) then
                    UnityEngine.PlayerPrefs.SetInt("LvUpPacketTag_"..v.stock_id.."_"..self.id, 1)
                end
            end
        end
    end
end

function GBLua:getStageSweep(stageId)
    local SJO = StageConfig.instance():getCfgWithId(stageId)
    if SJO and SJO.sweep~= nil  then
        return SJO.sweep;
    end
    return 0;
end

function GBLua:getStageCost(stageId)
    local cost = 0
    local SJO = StageConfig.instance():getCfgWithId(stageId)
    if SJO and SJO.stype ~= 8 then
        cost = SJO.cost
        if ActiveConfig:isPveEventOpenByAEnum(ActiveEnum.PHYDEC, SJO.stype) then
            local phyDec = ActiveConfig:getActCfgByAEnum(ActiveEnum.PHYDEC)
            cost = math.floor(cost * phyDec.usePer)
            return cost
        end
    else
        local event = ActiveConfig.investigate
        local normalStages = event.normalStage
        local secretStages = event.secretStage
        for k, v in pairs(normalStages) do
            local stages = v.zone_stages
            for _, stage in pairs(stages) do
                if tonumber(stage.id) == tonumber(stageId) then
                    return stage.cost
                end
            end
        end

        for k, stage in pairs(secretStages) do
            if tonumber(stage.id) == tonumber(stageId) then
                return stage.cost
            end
        end
    end
    return cost
end

function GBLua:getStageLeftCount(stageId)
    local SJO = StageConfig.instance():getCfgWithId(stageId)
    if SJO and SJO.stype ~= 8 then
        if SJO.clear_times ~= nil then
            local playCount = SJO.clear_times
            local st = self:getStageWithSId(stageId)
            if playCount > 0 then
                if st ~= nil then
                    local left = playCount - st.dplayed
                    if left < 0 then
                        left = 0
                    end
                    return left
                else
                    return playCount
                end
            end
        end
    end
    return nil
end

function GBLua:isItemEnough(itemid, needCount)
    local count = self:getItemCountById(itemid)
    if count >= needCount then
        return true
    else
        EventDispatcher.instance():dispatchEvent("showItemNotEnough", {itemId = itemid, needCount = needCount})
        return false
    end
end

function GBLua:exchangeCore(count, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Item/UseExchangeGem",{count = count},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    local pms = {}
                    pms.rewards = obj.rewards

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards", pms);

                    onsuccess();
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end

            end
        end
    )
end

function GBLua:checkShopRedPoint(shopid)
    local shopid = tonumber(shopid) or 0
    if shopid < 20000 then
        if shopid == 6 then
            return false;
            --return self:redPoint_canGetYueka()
        elseif shopid == 7 then
            return self:redPoint_canGetJijin()
        elseif shopid == 12 then
            return self:redPoint_haveNewCZPacket()
        end
    else
        local JLid = shopid - 20000
        local JLArr = ActiveConfig:getJunlinCfg()
        for k, v in pairs(JLArr) do
            if tonumber(v.id) == JLid then
                for _, packet in pairs(v.list) do
                    if packet.buy_type == 3 then
                        local leftTime = packet.times - GBIns:GetPayCount(packet.stock, packet.id)
                        if leftTime > 0 then
                            return true
                        else
                            return false
                        end
                    end
                end
                break
            end 
        end
    end
    
    return false
end

function GBLua:checkAllShopRedPoint()
    
    local arr = {6, 7, 12, 2}
    local checkArr = {}
    for k, v in pairs(arr) do
        local cfg = ShopConfig.instance():getCfgWithId(v)
        if cfg and cfg.show == 1 then
            if v == 2 then
                local JLArr = ActiveConfig:getJunlinCfg()
                for k, v in pairs(JLArr) do
                    table.insert(checkArr, tonumber(v.id) + 20000)
                end
            else
                table.insert(checkArr, v)
            end
        end
    end
    
    for k, v in pairs(checkArr) do
        if self:checkShopRedPoint(v) then
            return true
        end
    end
    return false
end

--领取友情点
function GBLua:getSubscribeGiftRewards(onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "User/getSubscribeGiftRewards",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end


                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    self.subscribe_gift=obj.subscribe_gift;

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end



--切换浴室皮肤
function GBLua:changeRoomSkin(rno,itemid,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Room/changeSkin",
        {
            rno=rno,
            itemid=itemid
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:changeGuildMission(qid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Guild/updateDailyQuest",
        {qid = qid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    local quest = obj.quest
                    local newData = quest[1]
                    local data = self:getQuestWithQid(qid)
                    self:deleteQuestWithId(data.id)
                    self.quests['id' .. newData.id] = newData

                    if obj.ref_dailyquest ~= nil then
                        if self.myGuildInfo ~= nil then
                            self.myGuildInfo.ref_dailyquest = tonumber(obj.ref_dailyquest)
                        end
                    end

                    onsuccess(newData)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getPuppetHourReward(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Multipleasynpvp/gainKeepRankRewards",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
 
                    for k, v in pairs(obj.rewards) do
                        self:addItem(k, v)
                    end

                    if table.length(obj.rewards) > 0 then
                        EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);
                    end

                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:resetPuppetCD(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Multipleasynpvp/resetBattleCdTime",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                
                if data.code == 0 then
                    local obj = data.obj
                    self.puppetNextChallenge = 0

                    if obj.items ~= nil then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
                
            end
        end
    )
end

function GBLua:buyPuppetChallenge(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Multipleasynpvp/buyChallengeCount",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    self.chanllengeCount = obj.challenge_time
                    self.asyncBuyCount = obj.buy_time
                    onsuccess()
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:getPuppetInfo(onsuccess,onfaild, isManual)
    NetMgr:RequestAPI(
        "MultipleAsynpvp/getAsynPVPInfo",
        {is_ref = isManual},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                
                if data.code == 0 then
                    local obj = data.obj
                    self.nextPuppetRefreshStamp = obj.cache_time + 60 * 3
                    self.chanllengeCount = obj.challenge_time --剩余挑战次数
                    self.asyncBuyCount = obj.buy_time or 0 --购买次数
                    self.puppetNextChallenge = obj.cd_time + GConfig.newPVP_cd or (5 * 60)
                    local oldMax = self.puppetRankMax
                    
                    self.puppetRankMax = obj.rank_max
                    if self.puppetRankMax == 0 then
                        self.puppetRankMax = obj.rank
                    end
                    local showNewRecord = false
                    if oldMax ~= nil and self.puppetRankMax < oldMax then
                        showNewRecord = true
                    end

                    onsuccess(obj)
                    if showNewRecord then
                        EventDispatcher.instance():dispatchEvent("ShowPuppetNewRecord", {origRank = oldMax, rank = self.puppetRankMax});
                    end
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
                
            end
        end
    )
end
function GBLua:getPuppetRank(onsuccess,onfaild)
    NetMgr:RequestAPI(
        "MultipleAsynpvp/getRankList",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
                
            end
        end
    )
end

function GBLua:getPuppetRecord(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Multipleasynpvp/getRecord",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
                
            end
        end
    )
end

function GBLua:resetPuppetChanllenge(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Multipleasynpvp/getRecord",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj
                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end
                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
                
            end
        end
    )
end

--拉取掉落商店
function GBLua:getDropShopBuyState(onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Activity/getDropShopBuyState",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end
--购买掉落商店的商品
function GBLua:buyDropShop(id,count,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Activity/buyDropShop",
        {
            id=id,
            count=count
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj


                    local rewards = obj.rewards;
                    for k, v in pairs(rewards) do
                        self:addItem(k, v)
                    end

                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end


                    --发送消息， 显示ui
                    local popItems={};
                    popItems.rewards=obj.rewards
                    EventDispatcher.instance():dispatchEvent("ShowRewards",popItems);

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end



--查看自己的boss信息
function GBLua:getInfo(onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getInfo",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--获取Boss求助列表
function GBLua:getBossHelpList(onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getBossHelpList",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--获取Boss求助列表
function GBLua:bossHelp(_type,_freeType,_boss_id,_user_ids,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/bossHelp",
        {
            type=_type,
            boss_id=_boss_id,
            user_ids=json.encode(_user_ids),
            free_type=_freeType
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--获取Boss战斗列表
function GBLua:getBossBattleList(_boss_id,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getBossBattleList",
        {
            boss_id=_boss_id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--获取用户战斗列表 参数：state 状态（0.进行中|1.死亡，2.逃跑）
function GBLua:getUserBattleList(_state,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getUserBattleList",
        {
            state=_state
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--查看自己的boss信息
function GBLua:getBossInfo(_boss_id,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getBossInfo",
        {
            boss_id=_boss_id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--查看自己的boss信息
function GBLua:getBossInfo(_boss_id,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getBossInfo",
        {
            boss_id=_boss_id
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--获取求助用户列表 参数：type 类型（1.好友，2.公会）
function GBLua:getHelpUserList(_type,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getHelpUserList",
        {
            type=_type
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--获取排行榜
function GBLua:getRanking(onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getRanking",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end



--获取Boss奖励列表
function GBLua:getBossRewsList(onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/getBossRewsList",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end


--获取Boss奖励列表
function GBLua:gainBossRewards(ids,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/gainBossRewards",
        {ids=json.encode(ids)},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj


                    for k, v in pairs(obj.rewards) do
                        self:addItem(k, v)
                    end

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

--
function GBLua:applyCommonMsg(data)
    if data.notis ~= nil then
        for k,v in pairs(data.notis) do
            EventDispatcher.instance():dispatchEvent(v.cmd , v )
        end
        data.notis = nil
        --EventDispatcher.instance():dispatchEvent(cmd , json_data )
    end
end

--购买BP点
function GBLua:buyEnergy(count,onsuccess, onfaild)
    -- local ids=json.encode(ids)
    NetMgr:RequestAPI(
        "Boss/buyEnergy",
        {count=count},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild()
            else
                print("data_txt:"..resp.DataAsText);
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)
                if data.code == 0 then
                    local obj = data.obj

                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    onsuccess(obj)
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild()
                end
            end
        end
    )
end

function GBLua:IsHaveUnGetBossQuest()

    local bossCfg= ActiveConfig.Cfgs.boss_cfg;
    if bossCfg==nil then
        return false;
    end

    local list = {}
    local questCfgs = bossCfg.quests
    for i, cfg in ipairs(questCfgs) do
        local gbQuest = GBIns:getQuestWithQid(cfg.cid)
        if gbQuest~= nil and gbQuest.state == 1 then
            return true;
        end
    end

    return false;

end

function GBLua:initBaseData(arr)
    self.buildings = {}
    for k, v in pairs(arr) do
        self:newBaseBuilding(v)
    end
end

function GBLua:newBaseBuilding(data)
    if self.buildings == nil then
        self.buildings = {}
    end

    if self.buildings[tostring(data.bid)] ~= nil then
        self.buildings[tostring(data.bid)]:refreshMe(data)
    else
        local build = Building:New(data)
        self.buildings[tostring(build.bid)] = build
    end
end

function GBLua:getBuildingByBid(bid)
    return self.buildings[tostring(bid)]
end

function GBLua:doesBuildingUnlock(bid)
    local building = self:getBuildingByBid(bid)
    return building ~= nil
end

function GBLua:getBuildInfo(uid, bid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/getBuildInfo",
        {build_id = bid, target_uid = uid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    if uid == self.id then
                        self:newBaseBuilding(obj)
                    end

                    onsuccess(obj)
                    
                    --发送教程消息
                    EventDispatcher.instance():dispatchEvent("OnParlorRoomInitedMsg",obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:getFriendClickReward(hid, bid, uid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/onFriendClickReward",
        {room_id = bid, target_uid = uid, hid = hid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt) 
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local rewards = obj.rewards
                    if rewards ~= nil and table.length(rewards) > 0 then
                        for k,v in pairs(rewards) do
                            self:addItem(k,v)
                        end
                        EventDispatcher.instance():dispatchEvent("ShowRewards",{rewards = rewards});
                    end

                    self.base_visit_num = self.base_visit_num + 1
                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:upgradeBuilding(bid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/lvupBuild",
        {build_id = bid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self:newBaseBuilding(obj.build)

                    if obj.items then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end
                    onsuccess()

                    if bid == 101 then
                        EventDispatcher.instance():dispatchEvent("centerLvUp")
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )  
end

function GBLua:unlockBuilding(bid, onsuccess, onfaild)
    if true then
        --return
    end
    NetMgr:RequestAPI( 
        "Base/unlockBuild",
        {build_id = bid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    if obj.items then
                        for k, v in pairs(obj.items) do
                            self:refeshItem(k, v)
                        end
                    end

                    self:newBaseBuilding(obj.build)

                    if obj.common_skills ~= nil then
                        self.common_skills = obj.common_skills or {}
                    end

                    EventDispatcher.instance():dispatchEvent("OnNewBuildMsg");
                    onsuccess()

                    if bid == 101 then
                        EventDispatcher.instance():dispatchEvent("centerLvUp")
                    end
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )   
end

function GBLua:putHeroToBuild(heroarr, buildId, roomId, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/placeBuildRoomHeros",
        {heros = json.encode(heroarr),room_id = roomId, build_id = buildId},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    local rewards = obj.rewards
                    if rewards ~= nil and table.length(rewards) > 0 then
                        for k,v in pairs(rewards) do
                            self:addItem(k,v)
                        end
                        EventDispatcher.instance():dispatchEvent("ShowRewards",{rewards = rewards});
                    end

                    local building = self:getBuildingByBid(buildId)
                    for k, v in pairs(obj.room_info) do
                        building:newRoom(v)
                    end

                    local hero_rewards = obj.hero_rewards
                    if hero_rewards ~= nil then
                        for k, v in pairs(hero_rewards) do
                            local hero = self:getHeroWithHeroId(v.hid)
                            hero:resetHeroData(v)
                        end
                    end

                    onsuccess()

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("OnPlaceBuildRoomHerosEnd");
                    
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )   
end

function GBLua:getBuildingReward(hid, bid, roomId, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Base/getBuildRoomRewards",
        {hid = nil, build_id = bid, room_id = roomId},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    local building = self:getBuildingByBid(bid)
                    local roomIndoData = json.decode(obj.room_info)
                    for k, v in pairs(roomIndoData) do
                        building:newRoom(v)
                    end

                    local rewards = obj.rewards
                    if rewards ~= nil and table.length(rewards) > 0 then
                        for k,v in pairs(rewards) do
                            self:addItem(k,v)
                        end
                        EventDispatcher.instance():dispatchEvent("ShowRewards",data.obj);
                    end

                    local hero_rewards = obj.hero_rewards
                    if hero_rewards ~= nil then
                        for k, v in pairs(hero_rewards) do
                            local hero = self:getHeroWithHeroId(v.hid)
                            hero:resetHeroData(v)
                        end
                    end

                    onsuccess(obj)
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:changeVisitRoom(bid, rid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/changeVisit",
        {room_id = rid, build_id = bid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    self.base_open_visit = tonumber(rid)

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:getVisitLog(bid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/getBuildVisitLog",
        {build_id = nil},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    onsuccess(obj)
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:buyRoomDecoration(bid, rid, did, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/buyBuildRoomDecorate",
        {id = did, room_id = rid, build_id = bid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    local items = obj.items
                    for k,v in pairs(items) do
                        self:refeshItem(k,v)
                    end

                    local building = self:getBuildingByBid(bid)
                    local roomIndoData = obj.room_info
                    for k, v in pairs(roomIndoData) do
                        building:newRoom(v)
                    end

                    local rewards = obj.rewards
                    if rewards ~= nil and table.length(rewards) > 0 then
                        for k,v in pairs(rewards) do
                            self:addItem(k,v)
                        end
                        EventDispatcher.instance():dispatchEvent("ShowRewards",{rewards = rewards});
                    end

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:buySpecialRoom(bid, onsuccess, onfaild)
    NetMgr:RequestAPI( 
        "Base/buySpecialRoom",
        {build_id = bid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then
                    local obj = data.obj
                    self:newBaseBuilding(obj.build)

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

--新版行动力补给
function GBLua:getXdlbjRewards(id, onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Activity/xdlbj3",
        {id=id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.items

                    self:resetPhysicLeftTime(obj.physic,obj.physic_left)
                    
                    if obj.xdl_arr ~= nil then
                        self.xdl_arr =json.decode(obj.xdl_arr) 
                    end

                    if items~=nil then
                        for k,v in pairs(items) do
                            self:addItem(k,v)
                        end
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    EventDispatcher.instance():dispatchEvent("ShowRewards",obj);

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end


--新版行动力补给
function GBLua:getChapterStarRewards(id, star,onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Battle/getChapterStarRewards",
        {id=id,star=star},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.rewards


                    for k,v in pairs(items) do
                        self:addItem(k,v)
                    end

                    local _heros = obj.heros
                    if _heros~= nil then
                        for k,v in ipairs(_heros) do
                            self:onNewHero(v)
                        end
                    end

                    EventDispatcher.instance():dispatchEvent("ShowRewards",obj);


                    --章节奖励
                    if obj.chapter_star_rews~= nil then
                        self.chapter_star_rew =obj.chapter_star_rews
                    end

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:isModuleUnlock(mid)
    for k, v in pairs(self.common_skills) do
        if tonumber(v.module_id) == tonumber(mid) then
            return true
        end
    end

    return false
end

function GBLua:getModule(mid)
    for k, v in pairs(self.common_skills) do
        if tonumber(v.module_id) == tonumber(mid) then
            return v
        end
    end

    return nil
end

function GBLua:unlockCommonSkill(onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Commonskill/unlockCommonSkill", 
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.items

                    for k,v in pairs(items) do
                        self:refeshItem(k,v)
                    end

                    table.insert(self.common_skills, obj.common_skill)

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:lvUpCommonSkill(mid, onsuccess, onfaild)
    NetMgr:RequestAPI(
        "Commonskill/lvupCommonSkill", 
        {module_id = mid},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.items

                    for k,v in pairs(items) do
                        self:refeshItem(k,v)
                    end

                    local oldSkillId = nil
                    local newSkillId = nil
                    for k, v in pairs(self.common_skills) do
                        if v.module_id == mid then
                            oldSkillId = CommonSkillConfig.instance():getSkillByLv(mid, v.lv)
                            v.lv = v.lv + 1
                            newSkillId = CommonSkillConfig.instance():getSkillByLv(mid, v.lv)
                        end
                    end

                    for i = 1, 10 do
                        local teamSkill = self:getTeamSkill(i)
                        if teamSkill and #teamSkill > 0 then
                            local index = table.indexOf(teamSkill, oldSkillId)
                            if index ~= nil then
                                teamSkill[index] = newSkillId
                            end
                        end 
                    end

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:equipCommonSkill( _idx , _skills ,onsuccess , onfaild )
    NetMgr:RequestAPI( 
        "Commonskill/equipCommonSkill",
        {
            idx = _idx,
            skills = json.encode(_skills)
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    if _idx == 10 then
                        self.teams["skillt"] = CloneTable(_skills)
                    else
                        self.teams["skill".._idx] = CloneTable(_skills)
                    end

                    onsuccess()
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
    
end

--获得支线关卡奖励
function GBLua:watchStageSubfieldStory(id, stage_id,onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Battle/watchStageSubfieldStory",
        {id=id,stage_id=stage_id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    local items = obj.rewards


                    for k,v in pairs(items) do
                        self:addItem(k,v)
                    end

                    

                    --EventDispatcher.instance():dispatchEvent("ShowRewards",obj);

                    PopRewardBox:ShowPopItems(
                        obj,
                        function()
                            local UnlockFunctionBox = import("ControllerLayer.TwoStageBox.UnlockFunctionBox")
                            UnlockFunctionBox:New(
                                getRootPos(),
                                GetUITransTex(11208),
                                function()
                                    
                                end
                            )
                        end
                    )


                    --章节奖励
                    if obj.sub_story~= nil then
                        local st = GBIns:getStageWithSId(stage_id);
                        st.Sub_story=json.decode(obj.sub_story);
                    end

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:isSubStoryReaded(subId)
    local cfg = SubStageConfig.instance():getCfgWithId(subId)
    if cfg then
        local st = self:getStageWithSId(cfg.stage_id)
        if st then
            local unlockList = st.Sub_story or {}
            for _, subId in pairs(unlockList) do
                if tonumber(subId) == subId then
                    return true
                end
            end
            return false
        else
            return false
        end
    else
        return false
    end
end

function GBLua:CheckGetReward(chaptid,star)
    if self.chapter_star_rew~= nil then
        for k,v in pairs(self.chapter_star_rew) do
            if tonumber(k) ==chaptid then   
                for i=1,#v do
                    if tonumber(v[i]) ==star then   
                        return true;
                    end
                end
            end
        end
    end
    return false;
end
--势力
function GBLua:CheckShiliReward(_shiliid)
    if self.shili_rewards ~= nil then
        for k,v in pairs(self.shili_rewards) do
            if v.shili ==_shiliid then   
                    if v.unlock_rew == 0 then   
                        return true;
                    end
            end
        end
    end
    return false;
end

function GBLua:CheckShiliRewardRedPoint()
   
        local cfg = Relation2Config.instance().cfgs
        local allshili_id ={}
        for k,v in pairs(cfg) do
            if v.id>10 then
                table.insert(allshili_id,v.id)
            end
        end
        table.sort(allshili_id,function(a,b)
            return a<b      
        end)
        for k,v in pairs(allshili_id) do
            if  self:CheckShiliReward(v)  then
                return true
            end
            
        end

    return false
    
end



--选择爬塔属性
function GBLua:choiceAttribute(attribute,onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Tower/choiceAttribute",
        {attribute=attribute},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    self.tower.attribute = obj.attribute

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

--一件分解
function GBLua:exchangeHeroPieceItem(onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Item/exchangeHeroPieceItem",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    
                    for k, v in pairs(obj.items) do
                        self:refeshItem(k, v)
                    end

                    for k, v in pairs(obj.rewards) do
                        self:addItem(k, v)
                    end

                    local pop={}
                    pop.rewards=obj.rewards;

                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",pop);


                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end


--领取通行证奖励
function GBLua:getProgressRewards(rew_id,idx,onsuccess , onfaild )

    NetMgr:RequestAPI( 
        "Activity/getProgressRewards",
        {
            rew_id=rew_id,
            idx=idx
        },
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj


                    for k, v in pairs(obj.rewards) do
                        self:addItem(k, v)
                    end

                    if obj.progress_rews ~= nil then
                        self.progress_rews=obj.progress_rews
                    end


                    --发送消息， 显示ui
                    EventDispatcher.instance():dispatchEvent("ShowRewards",obj);


                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

--特殊指令奖励红点
function GBLua:SpecialCommandRewardRedpoint()

    if ActiveConfig:isActiveOpen(ActiveEnum.SC) then
        local huodong = ActiveConfig.specialCommander
        local pay_itemid=huodong.pay_itemid;
        local itemId=huodong.currency[1];
        local num=GBIns:getItemCountById(pay_itemid);

        local rews=self.progress_rews;
        local valNow=self:getItemCountById(itemId);
        local rewardNum = 0
        if huodong.rewards ~= nil then
            rewardNum=#huodong.rewards;
        end
        for i=1,rewardNum do
            local rw=huodong.rewards[i];
            if tonumber(rw.goal_val) <=valNow then

                local rew=nil;

                for j=1,#rews do
                    if rews[j].rew_id==rw.id then
                        rew=rews[j];
                    end
                end

                if rew==nil then
                    return true;

                else
                    if (rew.rewards1==nil or rew.rewards1==0) then
                        return true;
                    end
                    if (rew.rewards2==nil or rew.rewards2==0) and num>0 then
                        return true;
                    end
                end

            end
        end

    end

    return false;
end

--特殊指令任务成就红点
function GBLua:SpecialCommandQuestRedpoint()

    if ActiveConfig:isActiveOpen(ActiveEnum.SC) then
        local questCfgs = ActiveConfig.specialCommander.quests
        for i, cfg in ipairs(questCfgs) do
            local item = {}
            local gbQuest = GBIns:getQuestWithQid(cfg.cid)
            if gbQuest ~= nil then

                if gbQuest.state==1 then
                    return true;
                end
            end
        end
    end

    return false;
end


function GBLua:createRoom(state,stage_id,onsuccess,onfaild )
    NetMgr:RequestAPI( 
        "Pvp/createRoom",
        {state = state,stage_id=stage_id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.myroomid = obj.id
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end
function GBLua:searchRoom(id,onsuccess,onfaild )
    NetMgr:RequestAPI( 
        "Pvp/getRoomList",
        {id = id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

       

                if data.code == 0 then
                  
                    local obj = data.obj.room_list
                    --local refesh = data.obj.refresh_time
                    --self.pvp_refesh_time = refesh
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

function GBLua:closeRoom(invite_id,onsuccess,onfaild )
    NetMgr:RequestAPI( 
        "Pvp/closeRoom",
        {invite_id=invite_id},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj
                    self.myroomid = nil
                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

--调查任务成就红点
function GBLua:InquiryEventQuestRedpoint()

    if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        local questCfgs = ActiveConfig.investigate.quests
        for i, cfg in ipairs(questCfgs) do
            local item = {}
            local gbQuest = GBIns:getQuestWithQid(cfg.cid)
            if gbQuest ~= nil then

                if gbQuest.state==1 then
                    return true;
                end
            end
        end
    end

    return false;
end

--新行动力补给红点
function GBLua:CheckPhysicEventRedpoint()

    local isHave=false;

    local xdl_arr=self.xdl_arr;
    if xdl_arr == nil then
        return false
    end

    local items={}

    for i=1,#xdl_arr do
        local leftTime=0;
        local finishTime=xdl_arr[i].finish_time;
        local serverTime=self:GetServerTime();
        if serverTime>=finishTime then
            leftTime=0;
        else
            leftTime=finishTime -serverTime;
            if leftTime<0 then
                leftTime=0;
            end
        end
        table.insert( items,leftTime);
    end

    local max=0;

    local cantGet=true;
    for i=1,#items do
        if items[i] >max  then
            max=items[i];
        end
    end

    if max>0 then
        isHave=false;
    else
        isHave=true;
    end

    return isHave;
end

function GBLua:getTotalCumulative( onsuccess, onfaild )
    NetMgr:RequestAPI( 
        "Activity/getCumulativeActivity",
        nil,
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
                onfaild();
            else
                print("data_txt:"..resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data);
                print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                self:applyCommonMsg(data)

                if data.code == 0 then 
                    local obj = data.obj

                    self.total_recharge = obj.total_recharge
                    self.total_consume = obj.total_consume

                    onsuccess(obj);
                else
                    --发送消息错误消息
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox",data.code);
                    onfaild(data.code);
                end
            end
        end
    )
end

return GBLua;
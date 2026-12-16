local BattleLogic = {
    tileManger = nil,
     --瓷砖管理器
    skill_cards = nil,
     --技能卡
    round = 0,
    flag = true, --谁在运行 false  是自己， true 是敌人
    heros = nil,
     --所有英雄的队列
    my_team = nil, --自己的队伍
    enemy_team = nil, --敌人队伍
    next_delegates = nil, --逻辑层专用
    --动画代理
    stating_anim_delegate = nil, --开场动画代理

    --动画代理结束
    --技能释放位置
    SkillX = nil,
    SkillY = nil,

    hero_no = 1, --单位自增id 
    oneTurnKill = 0,
    maxOTK = 0,
    oneTurnSkill = 0,
    maxOTS = 0,
    heroAttrs = {0, 0, 0, 0, 0},
    oneTurnDamage = 0,
    totalDamage = 0 
}

BattleLogic.__index = BattleLogic





local BattleHero = import ".BattleHero"
local SkillCard = import ".SkillCard"
local TileLogicManager = import ".TileLogicManager"
local EventDispatcher = import("...Common.EventDispatcher")
local BuffConfig = import "...Config.BuffConfig"
local InitPos = import "...Config.data.InitPos"
local SkillConfig = import "...Config.SkillConfig"
local StageCondConfig = import "...Config.StageCondConfig"



local BallConfig = require("Config.BallConfig")
local SummonConfig = require("Config.SummonConfig")



local NpcConfig = import "...Config.NpcConfig"
local RangeConfig = import "...Config.RangeConfig"


local WeatherConfig = import "...Config.WeatherConfig"
local TileObjConfig = import "...Config.TileObjConfig"
local GameConfig = import "...Config.data.GameConfig"
local Buff = import ".Buff"
local BattleRand = import ".BattleRand"

function BattleLogic:New(pms)
    local self = {}
    setmetatable(self, BattleLogic)

    
    if pms == nil then
        pms = {}
    end
    
    self.delay_dead_buff = { "Boom8" ,"Boom8All", "BoomLine" , "DeadSummon"  }

    BattleRand.seed = pms.seed or 222 --(os.time() % 1000)--随机种子
    self.show_chapter = pms.show_chapter or 0; --演出
    self.stage1forcetuto = pms.stage1forcetuto
    self.base_seed = BattleRand.seed --保存原始随机种子

    self.isEnemyAI = pms.isEnemyAI  or true ;--敌人是ai

    self.isMyTeamAI = pms.isMyTeamAI;

    self.hurt_add = pms.hurt_add or 0
    
    self.mirror = pms.mirror

    self.isPVP = pms.isPVP or false;


    self.isAsynPVP = pms.isAsynPVP
    self.p1 = pms.p1;--p1 玩家ID
    self.p2 = pms.p2;--p2 玩家ID
    self.p1_head = pms.p1_head
    self.p1_fhead = pms.p1_fhead
    self.p2_head = pms.p2_head
    self.p2_fhead = pms.p2_head
    self.p1_name = pms.p1_name
    self.p2_name = pms.p2_name
    self.dead_heros = {
        t1 = {},
        t2 = {}
    };
    self.dead_heros_all = {
        t1 = {},
        t2 = {}
    }
    self.missing_heros = {}
    self.stageID = pms.stageID;
    
    self.weather = pms.weather or 1001;

    self.weather = tostring(self.weather);

    self.teamIdx = pms.teamidx or 1

    if string.find(self.weather, "|") == nil then
        self.weather = tonumber(self.weather);
    else
        local arr_wt = string.split( self.weather, "|" );

        local wi = BattleRand.randInt(1,#arr_wt)

        self.weather = tonumber(arr_wt[wi]);--随机天气

    end
    self.teambuff = { everyone = {} , ele = {} , MySummon = {} }
    self.attr_rate = pms.attr_rate
    
    self.buff_targets_cache = {}
    
    self.weather_cfg = WeatherConfig:getCfgWithId(self.weather)
    self.weather_buff_cd = 0

    if pms.max_round ~= nil then
        self.max_round = pms.max_round
    end
     --注册随机种子
    -- print("BattleRand.seed :"..BattleRand.seed )
    self.skill_no = 1

    self.zhiheng_count = 0 --制衡丢弃的牌

    self.flag = true --先设置敌人开始， newround 后变成自己开始
    if pms.first == 2 then
        self.flag = false;
    end

    
    --固定技能 （PVP 技能卡）
    self.my_team_static_skill = {}
    --10006
    self.enemy_team_static_skill = {}
    
    if self.isPVP then
        --先手
        if self.flag then
            table.insert(self.enemy_team_static_skill,10006)
        else
        --后手
            table.insert(self.my_team_static_skill,10006)
        end 
    end

    
    self.isTuto = pms.isTuto;
    --self.skip_refor = pms.skip_refor;
    self.tuto_stage = pms.tuto_stage;--教学关卡

    self.tuto_aicmds = pms.enemy_cmd or {}
    self.tile_config = pms.tile_config --地形配置
    self.max_cost = 3 --费用

    --最高费用
    if pms.max_cost ~= nil then
        self.max_cost = pms.max_cost 
    end

    self.cost = self.max_cost --初始化费用

    self.tower_addcost = 0
    self.tower_draw_card = 0
    self.isBigMap = pms.is_bigmap or false --大地图
    self.GredX = 9--pms.map_max_x or 9  --18;
    self.GredY = 5--pms.map_max_y or 5 --10;

    self.lineUpAllow = pms.lineup_allow

    self.pre_warning_cfg_str = pms.pre_warning_cfg --"54|-1,-1|3|1"

    if self.pre_warning_cfg_str ~= nil then
        --self.pre_warning_cfg = {}
        local arr_prew = string.split( self.pre_warning_cfg_str, "|" )
        local pos_prew = string.split( arr_prew[2],',')
        self.pre_warning_cfg = { 
            pre_cfgid = tonumber(arr_prew[1]),
            pre_pos = { x = tonumber(pos_prew[1]) , y = tonumber(pos_prew[2]) },
            pre_cd = tonumber(arr_prew[3]),
            pre_start = tonumber(arr_prew[4])
        }
    end


    self.ball = pms.ball

    self.tower_buffs = {}
    if pms.buff ~= nil then

        for tbk,tbv in pairs(pms.buff) do
            table.insert( self.tower_buffs,tbv )
        end

    end

    self.enemy_buffs = {}
    if pms.enemy_buff ~= nil and  pms.enemy_buff ~= "" then
        local enemy_buffs = string.split(pms.enemy_buff,"|")
        
        for tbk,tbv in pairs(enemy_buffs) do
            table.insert( self.enemy_buffs, tonumber( tbv ) )
        end

    end


    self.res_ball = nil --资源球
    if self.ball ~= nil then
        self.ballCfg = BallConfig.instance():getCfgWithId( self.ball )
    end
    self.miss_ref = pms.miss_ref --nil --"2|3|2|2";
    self.isP1 = pms.isP1



    
    --场外npc
    self.outer_npc_str = pms.outer_npc--"9|2|31025|1#1|5|31025|1#-1|4|31025|-1" --pms.outer_npc
    self.outer_npc_list = {}
    self.outer_npc = {}
    if self.outer_npc_str ~= nil and self.outer_npc_str ~= "" then
        --self.outer_npc
        local arr_npcs = string.split( self.outer_npc_str  , '#' )
        for k,str_npc in pairs(arr_npcs) do
            local npc_arr = string.split(str_npc,'|')
            table.insert( self.outer_npc_list,  { x =  tonumber(npc_arr[1]) , y = tonumber(npc_arr[2]) , id = tonumber(npc_arr[3])  } )
            --[[
            local hero_data = NpcConfig.instance():getHeroDataWithId( tonumber( npc_arr[3] ) ,self.NpcLv,self.vf,nil ,self.attr_rate )
            hero_data.isEnemy = 2
            hero_data.x = tonumber(npc_arr[1]);
            hero_data.y = tonumber(npc_arr[2]);
            local bh = self:getHeroWithCfg( hero_data )
            --EventDispatcher.instance():dispatchEvent("onNewHero", {hero = bh}) 
            table.insert(self.outer_npc,bh)
            ]]
        end 
    end

    --self:initOuterHeros()

    
    --pms.ex_ter
    self.tileManager = TileLogicManager:New({gridx = self.GredX, gridy = self.GredY, tile_cfg = self.tile_config,battlelogic = self, isP1 = pms.isP1,ex_ter = pms.ex_ter})

    self.holes_cd = 0;
    self.dead_skills = {} --死亡技能
    self.skill_cards = {} --技能卡
    self.cache_skills = {}
    self.next_delegates = {} --逻辑回调初始化
    self.my_team = {} --自己的角色
    self.heros = {}
    self.buffs = {}
    self.running_msgs = {} --所有的命令集合
    self.buff_id = 1 --buff 的id流水号

    self._hero_id = 1
    self.win_cond = pms.win_cond or 10001;--胜利条件
    self.lose_cond = pms.lose_cond;
    self.cond = pms.cond1;--条件2
    --已完成技能  10003  10004   10002  20085  20082
    self.no_action = pms.no_action;

    self.next_add_list = {
        my_team = {
            cost = 0,
            card = 0,
            cost_forever = 0,
            card_forever = 0

        },
        enemy = {
            cost = 0,
            card = 0,
            cost_forever = 0,
            card_forever = 0
        }
    }

    --[[self.next_add_cost = 0; --下回合增加费用
    self.next_add_card = 0; --下回合增加卡
    ]]



    


    self.summon_list = {}

    local summon_str = pms.summon or "";
    if summon_str ~= "" then
        if string.find(summon_str, "|") == nil then

	        table.insert( self.summon_list,tonumber(summon_str) )
	    else
            local arr_sm = string.split( summon_str, "|" );
            for ak,av in pairs(arr_sm) do
                table.insert( self.summon_list,tonumber(av) )
            end
	    end
    end
    self.vf = pms.value_factor or 0;
    self.NpcLv = pms.NpcLv or 1;

    local my_team_pms = pms.my_team_pms or {
        --[[
            ]]
        {id = 10001, x = 2, y = 1,hp = 300,  skills = {20082, 20085, 20083  }, job = 204, passive = { },avatarid = 10001, cfg_id = 10001 , attr = 1 ,manaup = 200, attack_range = 3, move = 9 , atk = 150 , ele = 5 }, --技能，职业 ,被动技能
        {id = 10002, x = 2, y = 2 ,hp = 10, skills = {20033, 20035, 20006}, job = 201, passive = {20060}, attr = 2, avatarid = 10002, attack_range = 1 , cfg_id = 10002 },
        -- {id = 10003, x = 4, y = 3, skills = {20087, 20088, 20086}, job = 203, passive = {20064}, avatarid = 10003, attr = 1, attack_range = 1},
         {id = 10004, x = 3, y = 2, skills = {20091, 20092, 20090}, avatarid = 10004, passive = {20089}, job = 204, attr = 2, attack_range = 3},
        -- {id = 10005, x = 4, y = 2, skills = {50031, 50032, 20095}, job = 204, passive = {20109},avatarid = 10005, attr = 1 ,manaup = 200, attack_range = 3}, --技能，职业 ,被动技能
        {id = 10006, x = 1, y = 1, skills = {20096, 20046, 20044}, passive = {20098}, avatarid = 10006, job = 204, attr = 2,attack_range = 2, move = 9},
        {id = 10007, x = 4, y = 2, skills = {20037, 20039, 20036}, passive = {20110}, avatarid = 10007, attr = 1, attack_range = 1},
        -- {id = 10008, x = 4, y = 2, skills = {20102, 20103,20056},  passive = {20066}, job = 204, ,avatarid = 10008, attr = 1 ,manaup = 200, attack_range = 1}, --技能，职业 ,被动技能
        -- {id = 10009, x = 1, y = 4, skills = {20099, 20101, 20100}, passive = {}, avatarid = 10009, attr = 1, attack_range = 3},
        --{id = 10010, x = 3, y = 1,hp = 10, skills = {20069, 20070, 20032}, passive = {20075}, attr = 2, avatarid = 10010, attack_range = 3},
        -- {id = 10011, x = 0, y = 0, skills = {20073, 20072, 20071}, passive = {20074}, attr = 1, avatarid = 10011, attack_range = 3},
        -- {id = 10012, x = 1, y = 0, skills = {20104, 20105, 20106}, passive = {20107}, attr = 2, avatarid = 10012, attack_range = 1},
        -- {id = 10013, x = 4, y = 2, skills = {20120, 20121, 20122, 50077, 50078, 50081, 50082}, passive = {20119}, attr = 2, avatarid = 10013, attack_range = 3},
        {id = 10014, x = 1, y = 0, skills = {20015, 50085, 20017}, passive = {20018}, attr = 2, avatarid = 10014, attack_range = 2},
        -- {id = 10015, x = 4, y = 3, skills = {20002, 20003, 20004}, passive = {20005}, attr = 2, avatarid = 10015, attack_range = 3},
        -- {id = 10016, x = 0, y = 4, skills = {20011, 20012, 20013}, passive = {20014}, attr = 2, avatarid = 10016, attack_range = 3,atk = 40, hp = 9999},
        -- {id = 10017, x = 0, y = 3, skills = {20007, 20008, 20009}, passive = {20010}, attr = 2, avatarid = 10017, attack_range = 3,hp = 9999,atk = 40},
        -- {id = 10018, x = 4, y = 3, skills = {20001, 20043, 20045}, passive = {20047}, attr = 2, avatarid = 10018, attack_range = 2},
        -- {id = 10019, x = 4, y = 3, skills = {20123, 20124, 20125}, passive = {20126}, attr = 2, avatarid = 10019, attack_range = 3},
        -- {id = 10020, x = 4, y = 3, skills = {20048, 20049, 20050}, passive = {20051}, attr = 2, avatarid = 10020, attack_range = 3},
        -- {id = 10021, x = 4, y = 3, skills = {20055, 20057, 20058}, passive = {20059}, attr = 2, avatarid = 10021, attack_range = 2},
        -- {id = 10022, x = 4, y = 2, skills = {20061, 20062, 20063}, job = 204, passive = {20065},avatarid = 10022, attr = 1 ,manaup = 200, attack_range = 3}, --技能，职业 ,被动技能
        -- {id = 10023, x = 4, y = 3, skills = {20067, 20068, 20076}, job = 204, passive = {20077},avatarid = 10023, attr = 1 ,manaup = 200, attack_range = 3}, --技能，职业 ,被动技能
        -- {id = 10024, x = 4, y = 2, skills = {20078, 20079, 20080}, job = 204, passive = {20081},avatarid = 10024, attr = 1 ,manaup = 200, attack_range = 1}, --技能，职业 ,被动技能
        {id = 10025, x = 3, y = 3, skills = {20094, 20097, 20111}, passive = {20112}, attr = 1, avatarid = 10025, attack_range = 1, move = 6 , ele = 6 },
        -- {id = 10026, x = 4, y = 2, skills = {20113, 20114, 20115}, passive = {20116}, attr = 2, avatarid = 10026, attack_range = 3, move = 6},
        -- {id = 10027, x = 4, y = 2, skills = {20117, 20118, 20127}, passive = {20128}, attr = 1, avatarid = 10027, attack_range = 3,job = 204},
        -- {id = 10028, x = 2, y = 1, skills = {20129, 20130, 20131}, passive = {20132}, attr = 1, avatarid = 10028, attack_range = 1},
        -- {id = 10029, x = 3, y = 3, skills = {20133, 20134, 20135}, passive = {20136}, avatarid = 10029, attr = 1, attack_range = 2},
        -- {id = 10030, x = 3, y = 3, skills = {20137, 20138, 20139}, passive = {20140}, avatarid = 10030, attr = 1, attack_range = 3},
        -- {id = 10031, x = 3, y = 3, skills = {20141, 20142, 20143}, passive = {20144}, avatarid = 10031, attr = 1, attack_range = 3},
        -- {id = 10032, x = 4, y = 3, skills = {20145, 20146, 20147}, job = 204, passive = {20084},avatarid = 10032, attr = 1 ,manaup = 200}, --技能，职业 ,被动技能
    }
    local enemy_team_pms = pms.enemy_team_pms or {
        {id = 30027,x = 6, y = 2, skills = {30010}, passive = {20060}, attr = 1, avatarid = 30014, attack_range = 1,cfg_id = 30014,ele = 6},
        -- {id = 30027,x = 2, y = 2, skills = {30010}, passive = {31006}, attr = 1, avatarid = 30014, attack_range = 1},
        --{id = 30027,x = 4, y = 4, skills = {30010}, passive = {}, attr = 1, avatarid = 30014, attack_range = 1,cfg_id = 30014},
        --{id = 30027,x = 4, y = 0, skills = {30010}, passive = {}, attr = 1, avatarid = 30014, attack_range = 1,cfg_id = 30014 , ally = 1 , isNPC = 1},
        {id = 30027,x = 3, y = 4, skills = {30010}, passive = {}, attr = 1, avatarid = 30014, attack_range = 1,cfg_id = 30014 , isBlock = 1},
        {id = 30027,x = 5, y = 2, skills = { },fix_skills = {302009}, passive = {}, attr = 1, avatarid = 30014, attack_range = 1,cfg_id = 30014 , isBlock = 3 , hval = 2020 , obs_hp = 3 },
        {id = 30027,x = 7, y = 2, skills = {30010}, passive = {}, attr = 1, avatarid = 30014, attack_range = 1,cfg_id = 30015},
    }

    self.switchTile = pms.switch_tile;
    
    --[[self.my_common_skills = {}
    self.enemy_common_skills = {}
    ]]
    self.tuto_draw_index = 1;
    self.tuto_draw = {}
    if pms.tuto_draw ~= nil and pms.tuto_draw ~= "" then
        
        local tuto_draw_arr = string.split(pms.tuto_draw,'|')
        for k,v in pairs(tuto_draw_arr) do
            table.insert(self.tuto_draw , tonumber(v))
        end
    
    end
    --self.tuto_draw = { 20085 , 20082 , 20037 }


    --通用技能先取消
    
    self.my_common_skills = pms.my_common_skills or {} --{10003, 10004 , 10001 ,10005} --通用技能 
    --[[if #self.my_common_skills == 0 then
        self.my_common_skills = {10003, 10004 , 10001 ,10005}
    end
    ]]

    self.enemy_common_skills = pms.enemy_common_skills or {} --{10003, 10004 , 10001 ,10005} --通用技能 
    --[[if #self.enemy_common_skills == 0 then
        self.enemy_common_skills = {10003, 10004 , 10001 ,10005}
    end]]
    


    
    --Boss 相关
    self.isBoss = pms.is_boss or false
    self.boss_id = pms.boss_id or 0
    self.boss_reduce_hp = 0
    self.max_boss_hp = pms.max_boss_hp or 0
    self.boss_hero = nil

    for i = 1, #my_team_pms do
        local heroCfg = my_team_pms[i]
        local gridx = heroCfg.x
        local gridy = heroCfg.y
        local bh =
            BattleHero:New(
            {
                id = heroCfg.id or heroCfg.cfg_id,
                battleLogic = self,
                x = gridx,
                y = gridy,
                isEnemy = false,
                hero_id = self._hero_id,
                skills = heroCfg.skills,
                job = heroCfg.job,
                cfg_id = heroCfg.cfg_id,
                passive = heroCfg.passive or {},
                attr = heroCfg.attr,
                avatarid = heroCfg.avatarid,
                attack_range = heroCfg.attack_range,
                manaup = heroCfg.manaup,
                atk = heroCfg.atk,
                def1 = heroCfg.def1,
                def2 = heroCfg.def2,
                hp = heroCfg.hp,
                luk = heroCfg.luk,
                move = heroCfg.move,
                ele = heroCfg.ele,
                isNPC = heroCfg.isNPC,
                name = heroCfg.name,
                tower_hp = heroCfg.tower_hp,
                tower_up = heroCfg.tower_up,
                fix_skills = heroCfg.fix_skills,
                ai_order = heroCfg.ai_order,
                lv = heroCfg.lv,
                dressid = heroCfg.dressid,
                exc_dressid = heroCfg.exc_dressid,
                db_id = heroCfg.db_id,
                skinid = heroCfg.skinid,
                hurt_add = heroCfg.hurt_add,
                leader = heroCfg.leader,
                star = heroCfg.star,
                blockBreak = heroCfg.blockBreak,
                isBlock = heroCfg.isBlock,
                obs_hp = heroCfg.obs_hp,
                hval = heroCfg.hval
            }
        )
        table.insert(self.my_team, bh)

        table.insert(self.heros, bh)

        self.tileManager:setCurrent(gridx, gridy, bh)

        self._hero_id = self._hero_id + 1
    end

    
    self:checkAttr()
    self.enemy_team = {} -- 敌人角色
    self.block_team = {} --箱子角色
    for i = 1, #enemy_team_pms do

        local heroCfg = enemy_team_pms[i] 
        local gridx = heroCfg.x
        local gridy = heroCfg.y


        --箱子逻辑修改
        if heroCfg.isBlock ~= 1 then


            local _isEnemy = true
            if heroCfg.ally == 1 then
                _isEnemy = false
            end


            local bh =
                BattleHero:New(
                {
                    id = heroCfg.id or heroCfg.cfg_id,
                    battleLogic = self,
                    x = gridx,
                    y = gridy,
                    isEnemy = _isEnemy,
                    hero_id = self._hero_id,
                    skills = heroCfg.skills,
                    job = heroCfg.job,
                    cfg_id = heroCfg.cfg_id,
                    passive = heroCfg.passive or {},
                    attr = heroCfg.attr,
                    avatarid = heroCfg.avatarid,
                    attack_range = heroCfg.attack_range,
                    manaup = heroCfg.manaup,
                    atk = heroCfg.atk,
                    def1 = heroCfg.def1,
                    def2 = heroCfg.def2,
                    hp = heroCfg.hp,
                    luk = heroCfg.luk,
                    move = heroCfg.move,
                    ele = heroCfg.ele,
                    isNPC = heroCfg.isNPC,
                    name = heroCfg.name,
                    fix_skills = heroCfg.fix_skills,
                    ai_order = heroCfg.ai_order,
                    lv = heroCfg.lv,
                    dressid = heroCfg.dressid,
                    exc_dressid = heroCfg.exc_dressid,
                    db_id = heroCfg.db_id,
                    skinid = heroCfg.skinid,
                    hurt_add = heroCfg.hurt_add,
                    leader = heroCfg.leader,
                    star = heroCfg.star,
                    blockBreak = heroCfg.blockBreak,
                    isBlock = heroCfg.isBlock,
                    obs_hp = heroCfg.obs_hp,
                    hval = heroCfg.hval
                }
            )

            --箱子 不加入角色
            if bh.isBlock > 0 then

                table.insert(self.block_team, bh)

            else
                    
                if _isEnemy then
                    table.insert(self.enemy_team, bh)
                else    
                    table.insert(self.my_team, bh)
                end
                
                table.insert(self.heros, bh)
            end


            self.tileManager:setCurrent(gridx, gridy, bh)
            self._hero_id = self._hero_id + 1

            if bh.cfg_id == self.boss_id then
                self.boss_hero = bh
                bh.isboss=true;
            end

        else

            local tile = self.tileManager:getTile(gridx, gridy)
            tile.cfg_id = heroCfg.cfg_id
            tile.isBlockTile = true

        end
    end

    self.card_pool = { myteam_pool = {} , enemy_pool = {} }--卡池
    self.card_pool_abandon = { myteam_pool = {} , enemy_pool = {} }--弃卡池

    for hrk,hr in pairs(self.heros) do
        
        for skk,skv in pairs(hr.skills) do
            --isULSkill
            if not SkillConfig.instance():isUTSkill(skv) then
                if hr.isEnemy then
                    table.insert( self.card_pool.enemy_pool, { hero_id = hr.hero_id , skill_id = skv } )
                else
                    table.insert( self.card_pool.myteam_pool, { hero_id = hr.hero_id , skill_id = skv } )
                end
            end
        end
    end
    
    for k,skillid in pairs(self.my_common_skills) do
        --table.insert( self.card_pool.enemy_pool, { hero_id = nil , skill_id = skillid } )
        table.insert( self.card_pool.myteam_pool, { hero_id = nil , skill_id = skillid } )
    end
    
    for k,skillid in pairs(self.enemy_common_skills) do
        table.insert( self.card_pool.enemy_pool, { hero_id = nil , skill_id = skillid } )
        --table.insert( self.card_pool.myteam_pool, { hero_id = nil , skill_id = skillid } )
    end
    self.no_ref = pms.no_ref
    self.enemy_drawcard = pms.enemy_drawcard;
    if self.isPVP then
        self.enemy_drawcard = true;--敌人必须抽卡
    end
    


    self.customer_ai_myteam = pms.customer_ai_myteam  --[[{
        
        hero_10001 = {
            order = 1,
            common_skill = {
                10001,10003
            },
            
            common_release_type = 1, --释放前置
            
            skill = {
                {
                    id = 20082,
                    order = 2003,
                },
                {
                    id = 20083,
                    order = 2001,
                },
                {
                    id = -1000,
                    order = 2002,
                }
            }
        }

    } ]]

    self.customer_ai_enemy = pms.customer_ai_enemy 
    

    return self
end

function BattleLogic:destruct()
    destructObj(self)
end

function BattleLogic:getCustmerHeroCfg(cfg_id , isEnemy)
    local customer_ai = nil
    if isEnemy == false then
        customer_ai = self.customer_ai_myteam
    elseif isEnemy == true then
        customer_ai = self.customer_ai_enemy
    end
    if customer_ai == nil then
        return nil
    end
    local hero_key = "hero_"..cfg_id
    if customer_ai[hero_key] == nil then
        return nil
    end
    return customer_ai[hero_key]
end

function BattleLogic:getCustomerHeroOrder(cfg_id , isEnemy)
    
    local heroCfg = self:getCustmerHeroCfg(cfg_id , isEnemy)
    if heroCfg == nil then
        return 0
    end
    return heroCfg.order
end

function BattleLogic:getCustomerAICommonSkillOrder(cfg_id , skillid, isEnemy)
    local heroCfg = self:getCustmerHeroCfg(cfg_id , isEnemy)
    if heroCfg == nil then
        local skillcfg = SkillConfig.instance():getConfigWithId(skillid)
        return skillcfg.ai_order
    end
    local common_skill_ai = heroCfg.common_skill
    for k,v in pairs(common_skill_ai) do
        if v == skillid then
            return -1*(10 - k)*10000
        end
    end
    return 0
end

function BattleLogic:getCustomerAICommonSkill(cfg_id , isEnemy)

    local heroCfg = self:getCustmerHeroCfg(cfg_id , isEnemy)
    if heroCfg == nil then
        return {}
    end

    local tmp = {}

    local skills = heroCfg.common_skill
    if skills == nil then
        return tmp
    end
    for k,v in pairs(skills) do
        for sk, sv in pairs(self.skill_cards) do

            if v == sv.cfg.id and sv.isCom then
                table.insert(tmp,sv)
            end
        end
    end

    return tmp
end

function BattleLogic:getCustomerAIHeroSkillOrder(cfg_id,skillid,isEnemy)

    local heroCfg = self:getCustmerHeroCfg(cfg_id , isEnemy)
    if heroCfg == nil then
        return 0
    end
    --'hero_10001'
    --
    local cfg = nil
    for k,v in pairs(heroCfg.skill) do
        if v.id == skillid then
            return v.order
        end
    end
    return 0
end





--[[
function BattleLogic:function_name( )
    -- body
end
]]

function BattleLogic:getHeroWithCfg( heroCfg )
    
    --技能
    if heroCfg.skills == nil then
        heroCfg.skills = {}
    end
    --被动技能
    if heroCfg.passive == nil then
        heroCfg.passive = {}
    end

    local gridx = heroCfg.x
    local gridy = heroCfg.y
    local bh =
        BattleHero:New(
        {
            id = heroCfg.id or heroCfg.cfg_id,
            battleLogic = self,
            x = gridx,
            y = gridy,
            isEnemy = heroCfg.isEnemy,
            hero_id = self._hero_id,
            skills = heroCfg.skills,
            job = heroCfg.job,
            passive = heroCfg.passive,
            attr = heroCfg.attr,
            avatarid = heroCfg.avatarid,
            attack_range = heroCfg.attack_range,
            manaup = heroCfg.manaup,
            atk = heroCfg.atk,
            def1 = heroCfg.def1,
            def2 = heroCfg.def2,
            hp = heroCfg.hp,
            luk = heroCfg.luk,
            move = heroCfg.move,
            ele = heroCfg.ele,
            fix_skills = heroCfg.fix_skills,
            isNPC = heroCfg.isNPC,
            cfg_id = heroCfg.cfg_id,
            name = heroCfg.name,
            isMirror = heroCfg.isMirror, --镜像
            dressid = heroCfg.dressid,
            exc_dressid = heroCfg.exc_dressid,
            ai_order = heroCfg.ai_order,
            lv = heroCfg.lv,
            show_chapter = heroCfg.show_chapter,
            isStand = heroCfg.isStand,
            db_id = heroCfg.db_id,
            skinid = heroCfg.skinid,
            blockBreak = heroCfg.blockBreak,
            isBlock = heroCfg.isBlock,
            obs_hp = heroCfg.obs_hp,
            hval = heroCfg.hval
        }
    )
    
    self._hero_id = self._hero_id + 1
    if heroCfg.summonParent ~= nil then
        heroCfg.summonParent:addSummon(bh);
    end
    self.tileManager:setCurrent(bh.x, bh.y, bh)
    return bh
end

--新角色
function BattleLogic:newHero( heroCfg )
    local bh = self:getHeroWithCfg( heroCfg )
    if bh.isBlock > 0 then
        table.insert(self.block_team, bh)
    else

        if bh:isDead() then
            --print 'BH IS Dead';
            return bh;
        end
        
        if bh.isEnemy then
            table.insert(self.enemy_team, bh)
        else
            table.insert(self.my_team, bh)
        end
        
        --NpcConfig

        table.insert(self.heros, bh)
    end


    --self.tileManager:setCurrent(bh.x, bh.y, bh)

    if bh.isEnemy == self.flag then
        bh:setMove(true);
        bh._isAttackTime = 1; --新角色， 可以移动， 可以攻击
    end

    

    EventDispatcher.instance():dispatchEvent("onNewHero", {hero = bh}) 

    self:checkPassiveSkill( {bh}, nil)--被动技能

    return bh;
end

--deadSkillCheck RndA8Attack
--自动触发的
function BattleLogic:autoEffectCheck(on_autocheck_end)
    -- body
    --self.tileManager:checkAllBlackHole()

    self:autoEffectRndA8Attack(on_autocheck_end);
end

--随机8人攻击
function BattleLogic:autoEffectRndA8Attack(on_autocheck_end)
    -- body
    local isHave = false;
    for k,hero in pairs(self.heros) do
        local rndatk = hero:getBuffWithType("RndA8Attack")
        if rndatk ~= nil then
            rndatk.count = -1;
            hero:removeBuffs();

            local enemys = hero:getA8Enemys();
            if #enemys > 0 and not hero.rda8 then --有敌人
                hero.rda8 = true;
                isHave = true;
                self:doA8Attack(hero,enemys,function ()
                    self:autoEffectRndA8Attack(on_autocheck_end);
                end);
            end
            --[[]]
            
            break;
        end
    end
    if not isHave then
        self:autoEffectRndA8AttackEnd(on_autocheck_end);
    end
    
end

function BattleLogic:doA8Attack(_hero,enemys,onend)
    local _tgt = enemys[BattleRand.randInt(1,#enemys)]
    _hero:attackTarget(_tgt, function ()
        self:onCheckAssistAtkEnd(onend)
    end, nil,true);
end

function BattleLogic:autoEffectRndA8AttackEnd(on_autocheck_end)
    -- body
    for k,hero in pairs(self.heros) do
        hero.rda8 = false;
    end
    self:deadSkillCheck(on_autocheck_end)--死亡技能检测
end

function BattleLogic:onCheckAssistAtkEnd( on_cmdend )
    -- body
    self:autoEffectCheck(on_cmdend)--
    --[[
    if on_cmdend ~= nil then
        on_cmdend();
    end]]

end

--合击检测
function BattleLogic:checkAssistAtk(attacker, _tgt, on_cmdend)
	-- body
    if  _tgt:isDead() then
        --on_cmdend()
        self:onCheckAssistAtkEnd(on_cmdend)
		return;
    end
    local isHave = false;
    for k, _hero in pairs(self.heros) do
        if attacker.hero_id ~= _hero.hero_id then
            if _tgt.isEnemy ~= _hero.isEnemy and _hero:isEnemyInRange(_tgt) then
                if not _hero:isDead() and _hero:isAssistAtk()  then
                    isHave = true;
                    _hero:attackTarget(_tgt, function ()
                        self:onCheckAssistAtkEnd(on_cmdend)
                    end, true)
                end
            end
        end
    end
    if not isHave then
        --on_cmdend()
        self:onCheckAssistAtkEnd(on_cmdend)
    end
    
end


function BattleLogic:checkThors(hero,target)
    local reduce_hp = nil
    if target ~= nil then
        reduce_hp = target.thorse_hp
        target.thorse_hp = 0
    end
    if reduce_hp == nil or reduce_hp >= 0 then
        return;
    end
    
    --无视反伤
    if hero ~= nil and hero:haveBuffWithType("IgnoreThorns") then
        return;
    end
    
    for bfk, bufv in pairs(target.buffs) do
        if bufv.cfg.type == "Thorns" then--反伤
            if hero ~= nil and target:isEnemyInRange(hero) then
            --hero:addThorns())
                local thorns = math.ceil(  reduce_hp * (bufv.cfg.val*bufv.overlay / 100.0))
                hero:addHp(thorns,{})
            end
        elseif bufv.cfg.type == "Thorns2" then --反伤2
            local def = target:getDef1();
            local _hp = math.ceil( def*bufv.cfg.val*bufv.overlay/100.0);
            hero:addHp(-1*_hp,{})
        end
    end 
end

function BattleLogic:resetCost( )
    -- body
    self.cost = self.max_cost;--pvp 先手 少一费
    if self.isPVP and self.round == 1 then
        self.cost = self.cost - 1;
    end
    EventDispatcher.instance():dispatchEvent("OnUpdateCost")--刷新cost
end
function BattleLogic:addCost(num)
    self.cost = self.cost + num --skill_card:getCost();--扣费
    EventDispatcher.instance():dispatchEvent("OnUpdateCost")--刷新cost
end

--虫洞是否可以用
function BattleLogic:isWormholeEnable( )
    --self.holes_cd_max
    if self.holes_cd <= 0 then
        return true;
    end
    return false;
end

function BattleLogic:resetHolesCD()
    self.holes_cd = self.holes_cd_max;
    EventDispatcher.instance():dispatchEvent("onWormholeDisable")
end

function BattleLogic:reduceHoleCD()
    self.holes_cd = self.holes_cd - 1;
    if self:isWormholeEnable() then
        EventDispatcher.instance():dispatchEvent("onWormholeEnable")
    end
end

function BattleLogic:deadSkillCheck(oncheckend)


    --[[--local dk_cfg = {buff_cfg = buff.cfg , dhero = self , x = self.x , y = self.y   } 
        --self.battleLogic:newBoomSkill(dk_cfg)
        ]]

    --炸8格
    --[[for k,hero in pairs(self.heros) do
        local bb = hero:getBuffWithType("Boom8")
        if bb ~= nil then
            local dk_cfg = {buff_cfg = bb.cfg , dhero = hero , x = hero.x , y = hero.y }
            self:newBoomSkill(dk_cfg)
            bb.count = -1;
            hero:removeBuffs();
        end
    end]]

    if #self.dead_skills == 0 then
        oncheckend();--检测结束，回调
    else
        local dead_buff = self.dead_skills[1];
        table.remove( self.dead_skills, 1 )
        self:releaseDeadSkill(dead_buff,oncheckend)
    end
end

--[[
function BattleLogic:getA8WithXYFlagTeam(x,y,flag)
    for k,hero in pairs(self.heros) do
        if hero.x == x - 1 and
    end
end
]]
function BattleLogic:releaseDeadSkill(dead_buff,oncheckend)
    --Boom8
    local hero = dead_buff.dhero;
    local x = dead_buff.x;
    local y = dead_buff.y;
    local val = dead_buff.val;

    local buff_cfg = dead_buff.buff_cfg;

    if buff_cfg.type == "Boom8" or buff_cfg.type == "BoomLine" or buff_cfg.type == "Boom8All"  then
        -- body
        local onBomb = function()
            local enemys = {} 
            
            if buff_cfg.type == "Boom8" then--死亡炸周围8格
                enemys = hero:getA8Enemys()  
            elseif buff_cfg.type == "Boom8All" then--炸周围人
                enemys = hero:getA8All()
            elseif buff_cfg.type == "BoomLine" then--死亡炸整行整列
                enemys = hero:getBoomLineHeros()
            end

            --hero:getA8Enemys()
            
            for k,enemy in pairs(enemys) do
                local _addhp = -1 * hero:getAttackTargetHp(enemy)
                _addhp = math.ceil(   _addhp * (buff_cfg.val/100.0) );
                enemy:addHp(_addhp,{})
            end
        end

        local onBombEnd = function ()
            self:deadSkillCheck(oncheckend)
        end
        if self.playDeadSkillDelegate ~= nil then--表现层
            self.playDeadSkillDelegate(dead_buff,onBomb,onBombEnd);
        else--逻辑层
            self:addCallbackFunc(onBomb)
            self:addCallbackFunc(onBombEnd)
        end
    elseif buff_cfg.type == "DeadSummon" then
        local onBomb = function ()
                
            local dd_cfg = dead_buff
            local _newheros = {}
            for i=1,#dd_cfg.targets do
                local _tile = dd_cfg.targets[i];
                local hero_data = NpcConfig.instance():getHeroDataWithId( dd_cfg.buff_cfg.val2 ,self.NpcLv,self.vf,nil ,self.attr_rate );
                hero_data.isEnemy = hero.isEnemy
                hero_data.x = _tile.x;
                hero_data.y = _tile.y;
                table.insert( _newheros , self:newHero(hero_data) );

            end
            EventDispatcher.instance():dispatchEvent("PlayDeadSummonAnim", {pos = {x = hero.x , y = hero.y  } , newheros = _newheros  })

        end
        
        local onBombEnd = function ()
            self:deadSkillCheck(oncheckend)
        end
        
        if self.playDeadSkillDelegate ~= nil then--表现层
            self.playDeadSkillDelegate(dead_buff,onBomb,onBombEnd);
        else--逻辑层
            self:addCallbackFunc(onBomb)
            self:addCallbackFunc(onBombEnd)
        end

    else
        self:deadSkillCheck(oncheckend)
    end

end


--虫洞检测
function BattleLogic:checkWorms(onend)

    local worms = self.tileManager:getWormholes()--虫洞
    if #worms == 2 then
        if self:isWormholeEnable() then
            local t1 = worms[1];
            local t2 = worms[2];
            local ready_tp = nil;
            local ready_tgt = nil;
            if t1.current ~= nil and t2:isStayAble() then
                ready_tp = t1.current;
                ready_tgt = t2;
            elseif t2.current ~= nil and t1:isStayAble() then
                ready_tp = t2.current;
                ready_tgt = t1;
            else

            end
            if ready_tp == nil or ready_tgt == nil then
                onend();
            else
                self:resetHolesCD()--虫洞cd 重置
                ready_tp:tpToTarget(ready_tgt,function ( )
                    ready_tp:setMove(true)
                    onend();
                end,false);

            end
        else
            onend();
        end
    else
        onend();
    end
end

function BattleLogic:doAutoMoveCheck( onautocheckend , pre_state )
    -- body

    self:checkResBallEffect() --资源球
    
    self:autoMoveConveyorBelt(function ()
        self:checkWorms(onautocheckend)
    end,pre_state)
    
    
end

function BattleLogic:checkEscape(onend)

    local isEnd = true
    for k,_hero in pairs(self.heros) do
        if not _hero:isDead() and _hero:haveBuffWithType("EscapeBattle") and _hero.isEnemy == self.flag then--准备逃跑了

            self:playEscapeAnim(_hero,function ( )
                self:checkEscape(onend)
            end)
            isEnd = false
            break;
        end
    end
    if isEnd then
        onend()
    end
end


function BattleLogic:onHeroMiss(_hero)
    table.insert(self.missing_heros,_hero)
end

function BattleLogic:removeHeroInfo(_hero)
    

    _hero.state = "dead"
    local _tile = _hero:getMyTile()
    _tile:setCurrent(nil)--制空瓷砖
    self:removeHeroFromList(_hero)

end

function BattleLogic:playEscapeAnim(_hero,onend)
    local onescapeend = function()
        --友军逃跑自身加buff
        for k,ally in pairs(self.heros) do
            if ally ~= _hero and ally.isEnemy == _hero.isEnemy then
                
                local escape_addlist = ally:getBuffListWithType("AfterEscapeAddBuff")
                for k,_buff in pairs(escape_addlist) do
                    ally:addBuffWithBuff(_buff, {releaser = ally, target = ally})
                end  
            end
        end


        self:removeHeroInfo(_hero)
        

        onend()
    end
    if _hero.view == nil then
        self:addCallbackFunc(onescapeend)
    else
        _hero.view:playEscapeAnim(onescapeend)
    end

end

function BattleLogic:autoMoveCheck(onautocheckend,pre_state)
    
    self.state = "auto_move"
    if self.wait_lockui_delegate ~= nil then -- 避免AI与玩家操作并发
        coroutine.start(function ( )
            -- body
            coroutine.waitWhile(self.wait_lockui_delegate)

            self:doAutoMoveCheck(onautocheckend,pre_state);
            
        end,self.cor_transform);
    else
        self:doAutoMoveCheck(onautocheckend,pre_state)
    end
end


--传送带检测
function BattleLogic:autoMoveConveyorBelt(onautocheckend ,pre_state)
    -- body
    local tiles = self.tileManager.tiles;
    local isHave = false;
    for k,tile in pairs(tiles) do
        isHave = tile:isAnyTPExit();
        if isHave then
            isHave = true;
            tile:checkTP(function ( )
                self:autoMoveConveyorBelt(onautocheckend,pre_state)
            end);
            break;
        end
    end
    if not isHave then
        self.state = pre_state;--还原之前的状态
        onautocheckend();--结束
    end
end

function BattleLogic:executeMsg(msg,on_cmdend_org) --执行操作
    -- body
    if self:isWin() or self:isLose() or self:isDrawGame() then--胜利和失败平局都不再执行任何指令
        return;
    end

    if msg == nil then
        return
    end


    local cmd = msg.bcmd

    if cmd == nil then
        return
    end

    local onAutoMoveCheckEnd = function ( )
        --ai
        --print "on_cmdend";
        --正常逻辑
        
        if msg.noti ~= nil then
            EventDispatcher.instance():dispatchEvent(msg.noti,msg)
            --
            if msg.noti == "on_tuto_guantongjianend" and self.isTuto and self.is20093End == nil then
                --self:newUltSkill(20083,1)
                self.is20093End = true;
            end
        end

        
        local org_state = self.state;--记录原来状态

        local onNpcEnd = function ()
            -- body
            self.state = org_state;--还原状态

            self.current_msg = nil;--还原执行指令

            if on_cmdend_org ~= nil then
                on_cmdend_org();
            end

            if self.onAIActionEndDelegate ~= nil then
                self.onAIActionEndDelegate(msg)
            end
            
        end



        --if msg.from_npc == nil and self.state == "playstate" then
        if msg.from_npc == nil and self.state ~= "npc_checking" then
            self:checkNPC(onNpcEnd)
            
        else
            onNpcEnd()
        end

    end
    
    --指令开始消息
    EventDispatcher.instance():dispatchEvent("OnBattleCmdStart");
    local on_cmdend = function ()
        --指令结束消息
        EventDispatcher.instance():dispatchEvent("OnBattleCmdEnd",msg);
        self:debugServerStep(msg)
        self:autoMoveCheck(onAutoMoveCheckEnd,self.state );
    end

    --AI 不记录
    if not msg.from_ai then
        table.insert(self.running_msgs, msg) --加入命令合集， 用于服务器验证
    end

    --状态机
    --print("battle logic:"..cmd);


    
    self.current_msg = msg;

    if self.state == "reformation" then --等待编队
        if cmd == "reformation" then--编队信息
            self:onReformation(msg);
            --on_cmdend();
            self.current_msg = nil;
            return;
        end
    elseif self.state == "playstate" or self.state == "enemy_ai" or self.state == "npc_checking" then--玩家操作和ai操作走同一个函数
        
        if (msg.team ~= self.flag and not self.isRecord and not self.isEditor ) and self.state == "playstate" then --不是自己不能控制
            return
        end
        
        if cmd == "moveto" then
            local hero_id = msg.hero_id
            local x = msg.x
            local y = msg.y

            local hero = self:getHeroWithId(hero_id)

            if hero == nil then
                on_cmdend()
                return;
            end

            if hero:isMoveAble() then
                local tile = self.tileManager:getTile(x, y)
                if hero:checkInMoveArea(tile) then
                    
                    local hpath = hero:findTargetTilePath(tile)
                    hero.moving_step = #hpath;--移动距离

                    EventDispatcher.instance():dispatchEvent("FocusHero",{target = hero});
                    
                    hero:moveToTile(tile, function ( )
                        EventDispatcher.instance():dispatchEvent("UnFocusHero");
                        on_cmdend()
                    end)
                end
            else
                --print("!hero:isMoveAbl");
                on_cmdend()
            end
        elseif cmd == "attack" then --单独平A
            local hero_id = msg.hero_id
            local tgt_id = msg.tgt_id

            local hero = self:getHeroWithId(hero_id)
            
            if hero == nil then--AI报错
                on_cmdend()
                return;
            end


            if not hero:isControlAble() and self.state == "playstate" then--NPC 不能控制攻击
                on_cmdend();
                return;
            end

            local tgt = self:getHeroWithId(tgt_id)
            if tgt == nil then--AI报错
                on_cmdend()
                return;
            end
            --[[if tgt:isInvisible() then --隐身技能 ，不能直接攻击
                return;
            end]]

            --嘲讽技能
            local ridicule_tgt = self:getRidiculeWithTarget(hero,tgt);--嘲讽目标，如果没有任何有嘲讽技能，会返回原始目标

            if hero:isEnemyAttackable(tgt) then
                
                local needRidDelegate = false;

                if ridicule_tgt.hero_id ~= tgt.hero_id and self.onRidiculeMoveDelegate ~= nil  then
                    needRidDelegate = true;
                end


                local after_ridicule_anim = function ( )
                    
                    EventDispatcher.instance():dispatchEvent("FocusHero",{target = hero});--UI摄像机移动

                    if ridicule_tgt.hero_id ~= tgt.hero_id then --确定嘲讽换了目标
                        if ridicule_tgt:haveBuffWithType("BeforeTauntSelfAddBuff") then
                            --ridicule_tgt
                            local _buff = ridicule_tgt:getBuffWithType("BeforeTauntSelfAddBuff")
                            local attackpms = {releaser = ridicule_tgt, target = ridicule_tgt}
                            ridicule_tgt:addBuffWithBuff(_buff, attackpms)
                        end
                    end


                    --checkThors
                    local before_hp = ridicule_tgt.hp
                    hero:attackTarget(
                        ridicule_tgt,--攻击嘲讽目标
                        function()
                            --还手回调
                            -- body 
                            


                            local _onHeroAtkTgtEnd = function ( )
                                
                                

                                self:checkThors(hero,ridicule_tgt   )

                                --hero:checkThors()--先检查反伤 
                                
                                local cantBeCounter = hero:haveBuffWithType("CantBeCounter")--威压 不能被反手

                                if not cantBeCounter and not hero:isDead() and not tgt:isDead() and tgt:isEnemyInCounterRng(hero) and tgt:canCounterattack() then --还没死， 可以还手
                                    --

                                    local bsbuffs = tgt:getBuffListWithType("BeforeCounterSelfAddBuff")
                                    for bsbk,bsbv in pairs(bsbuffs) do
                                        local attackpms = {releaser = tgt, target = tgt}
                                        tgt:addBuffWithBuff(bsbv, attackpms)
                                    end

                                    before_hp = hero.hp

                                    tgt:attackTarget(
                                        hero,
                                        function()

 
                                            self:checkThors(tgt,hero   )

                                            
                                            if not hero:isDead() and not tgt:isDead() and tgt:getBuffWithType("AddCounter") then-- 2次还击
                                                tgt:attackTarget(
                                                    hero,
                                                    function ()
                                                        self:checkAssistAtk(hero, tgt , on_cmdend) --合击
                                                    end,
                                                    nil,
                                                    true)
                                            else
                                                local afbuffs = tgt:getBuffListWithType("AfterCounterAttackerAddBuff")
                                                for bsbk,bsbv in pairs(afbuffs) do
                                                    local attackpms = {releaser = tgt, target = tgt}
                                                    tgt:addBuffWithBuff(bsbv, attackpms)
                                                end
                                                self:checkAssistAtk(hero, tgt , on_cmdend) --合击
                                            end
                                        end,
                                        nil, --合击参数
                                        true --回手参数
                                    ) --还手打他
                                else
                                    self:checkAssistAtk(hero, tgt , on_cmdend) --合击
                                end
                            end

                            
                            if needRidDelegate  then
                                self.onRidiculeMoveDelegate(tgt,ridicule_tgt,false,_onHeroAtkTgtEnd);
                            else

                                _onHeroAtkTgtEnd();
                            end

                        end
                    )

                end




                if needRidDelegate  then
                    self.onRidiculeMoveDelegate(tgt,ridicule_tgt,true,after_ridicule_anim);
                else
                    after_ridicule_anim();--嘲讽动画之后执行
                end

            else
                on_cmdend()
            end
        elseif cmd == "release_skill" then
            local skill_no = msg.sk_no

            local skill_card = self:getSkillCardWithNo(skill_no)
            if skill_card == nil then
                on_cmdend();
                
                return;
            end

            if not skill_card:isEnable() then --如果这张卡不能用
                EventDispatcher.instance():dispatchEvent("release_skill_faild", {skillcard = skill_card, info = "无法释放"})
                on_cmdend();
                return;
            end
            if not skill_card:isReleaseTargetEnable( msg.x,msg.y ) then
                EventDispatcher.instance():dispatchEvent("release_skill_faild", {skillcard = skill_card, info = GetUITransTex(10536)})
                on_cmdend();
                return;
            end
            --skill_card:resetCD();
            skill_card.onskillend = on_cmdend;--技能回调
            local _x = msg.x
            local _y = msg.y
            --技能释放点
            self.SkillX = msg.x
            self.SkillY = msg.y

            self:releaseSkill(skill_card, _x, _y)
        elseif cmd == "roundend" then --回合结束
            self.on_roundend_cmdedn = on_cmdend
            self:newRound()--TODO
            self.current_msg = nil;--还原执行指令
            self.oneTurnKill = 0
            self.oneTurnSkill = 0
            --on_cmdend();
            return
        elseif cmd == "surrender" then

            local srd = msg.p;
            self.surrender = srd;
            if self.onSurrenderDelegate ~= nil then
                self.onSurrenderDelegate()
            end

        elseif cmd == "debug_newskill" then --调试技能 ， 编辑器环境下可用
            if self.isEditor then
                self:debugNewcard(tonumber(msg.id))
            end
        elseif cmd == "debug_resetcost" then
            if self.isEditor then--调试情况下， 可以重置
                self:resetCost()
            end
        elseif cmd == "nocrit" then
            if self.isEditor then--调试情况下， 可以重置
                self.debug_nocrit = true
            end
        elseif cmd == "um_move" then
            if self.isEditor then--调试情况下， 可以重置
                self.um_move = true
            end
        elseif cmd == "add_tutoenemy" then
            if self.stage1forcetuto then
                self:addTutoHeros();
                on_cmdend();
            end
        end
    end
end

function BattleLogic:onReformation(msg)
    local infos = msg.info
    --{id = hero.hero_id , x = hero.x , y = hero.y }
    local flag = msg.flag;
    if not flag then
        if self.p1_ready then
            return
        end
    else
        
        if self.p2_ready then
            return
        end
        
    end
    for k,info in pairs(infos) do
        local hero = self:getHeroWithId(info.id)
        if hero.isEnemy ~= flag then
            return
        end
    end

    for k,hero in pairs(self.heros) do
        if hero.isEnemy == flag then
            local htile = hero:getMyTile();
            htile.current = nil
            if hero.view ~= nil then
                hero.view.reform_org = htile;
            end
            --hero:setCurrent(nil);
        end
    end

    for k,info in pairs(infos) do
        local hero = self:getHeroWithId(info.id)
        local ttile = self.tileManager:getTile(info.x,info.y);
        hero:resetXY(ttile.x,ttile.y,true)
        ttile.current = hero;
        --[[if hero.view ~= nil then--客户端移动
            hero.view:moveToTile(hero.view.reform_org,ttile)
        end]]

    end

    if not flag then
        self.p1_ready = true;
        self.p1_teaminfo = {};
        for k,info in pairs(infos) do
            local hero = self:getHeroWithId(info.id)
            self.p1_teaminfo[tostring(hero.sid)] = { hero.x , hero.y };
        end

    else
        self.p2_ready = true;
    end

    if self.isPVP then
        if self.p1_ready and self.p2_ready then
            self:onReformationBothEnd();
        end
    else

        --镜像关卡
        if self.mirror == 1 then
            
            for k,enemy_hero in pairs(self.enemy_team) do
                local htile = enemy_hero:getMyTile();
                htile.current = nil
                if enemy_hero.view ~= nil then
                    enemy_hero.view.reform_org = htile;
                end
            end
            for k,enemy_hero in pairs(self.enemy_team) do
                local my_hero = self:getMyTeamHero(enemy_hero.cfg_id)
                if my_hero ~= nil then

                    local ttile = self.tileManager:getTile(8 - my_hero.x,4 - my_hero.y) --enemy_hero:getMyTile();
                    enemy_hero:resetXY(ttile.x,ttile.y,true)
                    ttile.current = enemy_hero;
                end
                
            end
            --[[
                

                local my_hero = self:getMyTeamHero(enemy_hero.cfg_id)
                if my_hero ~= nil then

                    local now_tile = enemy_hero:getMyTile();
                    now_tile:setCurrent(nil)

                    

                    local ttile = self.tileManager:getTile(8 - my_hero.x,4 - my_hero.y);
                    enemy_hero:resetXY(ttile.x,ttile.y,true)
                    ttile.current = enemy_hero;
                end
            ]]
        end

        self:onReformationBothEnd();
    end
    
end

function BattleLogic:getMyTeamHero(cfg_id)
    for k,hero in pairs(self.my_team) do
        if hero.cfg_id == cfg_id then
            return hero
        end
    end
    return nil;
end

function BattleLogic:onReformationBothEnd()
    -- body

    if self.onreformationend_delegate ~= nil then
        self.onreformationend_delegate(handler(self,self.reFormationEnd))
    else
        self:addCallbackFunc(handler(self, self.reFormationEnd))
    end
    
    -- reFormationEnd
end

function BattleLogic:getRidiculeWithTarget(attacker,orgtgt)
    for k, _hero in pairs(self.heros) do
        if orgtgt.isEnemy == _hero.isEnemy then
            if _hero:haveBuffWithType("Taunt") and _hero:isTargetInTauntRange(orgtgt) then--是否有嘲讽buff
                return _hero;
            else
                local guardAllly = _hero:getBuffWithType("GuardAllly")
                if guardAllly ~= nil then
                    local range_help_tiles = RangeConfig.instance():getRangeWithId(_hero.isEnemy, guardAllly.cfg.val)
                    
                    for _tlk, tl in pairs(range_help_tiles) do
                        local tx = _hero.x + tl.x
                        local ty = _hero.y + tl.y

                        if orgtgt.x == tx and orgtgt.y == ty then
                            return _hero
                        end
                    end
                end
            end
        end
    end
    return orgtgt;
end

function BattleLogic:releaseSkill(skill_card, _x, _y) --释放技能
    -- body
    local org_rls = skill_card:getOrgReleaseTarget();
    if org_rls ~= nil then
        EventDispatcher.instance():dispatchEvent("FocusHero",{target = org_rls});--UI摄像机移动
    end
    
    if org_rls ~= nil and skill_card.isFixSkill then --npc技能才有cd
        org_rls:setSkillCD(skill_card.cfg.id,skill_card.cfg.cd);
    end

    --self.cost = self.cost - skill_card:getCost();--扣费
    if not skill_card.isFixSkill  then
        self:addCost(-1*skill_card:getCost())
    end
    
    
    --[[if org_rls ~= nil then
        local modcost = org_rls:getBuffWithType("ModCost");
        if modcost ~= nil then
            modcost.count = modcost.count - 1;
            org_rls:removeBuffs();--移除buff
        end
    end]]

    if org_rls ~= nil then
        if skill_card.cfg.cost ~= nil and skill_card.cfg.cost > 0 then
                
            for __k,__hero in pairs(self.heros) do

                if __hero.isEnemy == org_rls.isEnemy then
                    local __allmodelist = __hero:getBuffListWithType("AllModCost")
                    for __allmodelist_key,__allmodelist_v in pairs(__allmodelist) do
                        __allmodelist_v.count = __allmodelist_v.count - 1
                    end
                end
                __hero:removeBuffs()
            end
        end
    end
    

    skill_card:setReleasePosition(_x, _y);--设置释放点
    --EventDispatcher.instance():dispatchEvent("OnUpdateCost")--刷新cost
    
    local onReleaseAnimEnd =
        function()
        -- body

        --print("onReleaseAnimEnd")
        --执行技能效果
        self:releaseSkillEffect(skill_card, _x, _y)

        --print("onReleaseAnimEnd 111");
        --移除技能卡
        for sk, sv in pairs(self.skill_cards) do
            if sv.no == skill_card.no then
                local skillno = sv.no
                local orgRls = sv:getOrgReleaseTarget()
                if orgRls == nil or (orgRls ~= nil and not orgRls:IsSummon() and not orgRls:isPhantom())then
                    self.oneTurnSkill = self.oneTurnSkill + 1
                    if self.oneTurnSkill > self.maxOTS then
                        self.maxOTS = self.oneTurnSkill
                    end
                end
                table.remove(self.skill_cards, sk)
                

                if self.flag == true then
                    --self.enemy_team_static_skill
                    for statick,staticv in pairs(self.enemy_team_static_skill) do
                        if skill_card.cfg.id == staticv then
                            table.remove(self.enemy_team_static_skill,statick)
                            break;
                        end

                    end
                else
                    for statick,staticv in pairs(self.my_team_static_skill) do
                        
                        if skill_card.cfg.id == staticv then
                            table.remove(self.my_team_static_skill,statick)
                            break;
                        end
                    end
                    --self.my_team_static_skill
                end


                EventDispatcher.instance():dispatchEvent("onSkillCardReleased", {no = skillno}) --技能释放消息
                break
            end
        end
        self.zhiheng_count = 0
    end

    if skill_card.logic_skill == true or skill_card.isFixSkill then --逻辑技能卡， 没有特效
        onReleaseAnimEnd()
    else
        --服务端没有表现层
        if self.play_skillcard_release_delegate == nil then
            self:addCallbackFunc(onReleaseAnimEnd)
        else--客户端有表现层
            self.play_skillcard_release_delegate(skill_card,onReleaseAnimEnd)
        end
        --[[
        if skill_card.view ~= nil then --客户端有表现层
            skill_card.view:playReleaseAnim(onReleaseAnimEnd)
        else --服务端没有表现层
            self:addCallbackFunc(onReleaseAnimEnd)
        end]]
    end
end

--[[
function BattleLogic:isSingleTileCfg( _type )
    -- body
    if _type == "MAddTileObj" then --修改地形
        return true;
    end
    return false;
end]]

function BattleLogic:isTileInList( list,x,y)
    for k,lv in pairs(list) do
        if lv.x == x and lv.y == y then
            return true
        end
    end
    return false
end


function BattleLogic:addTeamBuff(_buff)
    local TeamCond = _buff.cfg.TeamCond
    --[[if self.teambuff[TeamCond] == nil then
        self.teambuff[TeamCond] = {}
    end
    table.insert(self.teambuff[TeamCond] , _buff)
    ]]
    --全队共享
    if TeamCond == "Every" then
        table.insert(self.teambuff.everyone , _buff)
        for k,hero in pairs(self.heros) do
            if hero.isEnemy == _buff.target.isEnemy and hero ~= _buff.target then
                
                hero:addBuffToList(_buff) --Buff 共享
                if hero:isBuffTypeIsImmediately(_buff) then
                    hero:immediatelyExecute(_buff)
                end
            end
        end
    elseif TeamCond == "MySummon" then
        table.insert(self.teambuff.MySummon , _buff)
        for k,hero in pairs(self.heros) do
            if hero.isEnemy == _buff.target.isEnemy and hero == _buff.target.summonParent then
                hero:addBuffToList(_buff) --Buff 共享
                if hero:isBuffTypeIsImmediately(_buff) then
                    hero:immediatelyExecute(_buff)
                end
            end
        end

    else
        local TeamCondArr = string.split(TeamCond, "|")
        if TeamCondArr[1] == "Ele" then
            table.insert(self.teambuff.ele , _buff)
            _buff.share_ele = tonumber(TeamCondArr[2])
            for k,hero in pairs(self.heros) do
                if hero.isEnemy == _buff.target.isEnemy and hero ~= _buff.target then
                    if hero:getEle() == _buff.share_ele  then
                        hero:addBuffToList(_buff) --Buff 共享
                        
                        if hero:isBuffTypeIsImmediately(_buff) then
                            hero:immediatelyExecute(_buff)
                        end
                    end
                end
            end
            
        end
    end

end

function BattleLogic:releaseSkillEffect(skill_card, _x, _y)
    -- body

    if skill_card.cfg.is_scene == 1 then --场景技能 , 不需要释放目标
        local buffCfgs = skill_card:getBuffCfgs() --效果配置

        for _k, buffCfg in pairs(buffCfgs) do
            self:executeBuff(skill_card.cfg, buffCfg )
        end
        
        if skill_card.onskillend ~= nil then
            skill_card.onskillend()
        end
    else --英雄技能
        local releaser = skill_card:getSkillReleaseTarget()

        if releaser ~= nil then


            if releaser.isBlock == 3 then
                releaser.hit_times = 1;--重置cd时间
            end

            if not skill_card.isFixSkill and not skill_card.logic_skill then
                EventDispatcher.instance():dispatchEvent("FocusHero",{target = releaser});--UI摄像机移动
            end
            
            releaser:addReleaseSkillCount(skill_card.cfg.id) --设置技能释放次数
            releaser:removeSpecialBuff()--解除隐身
            --SpecSkillAddBuff2
            local SpecSkillAddBuff2List = releaser:getBuffListWithType("SpecSkillAddBuff2")
            self:initBuffTargets({
                mself = releaser,
                tar = releaser 
            })
            for SpecSkillAddBuff2ListK,SpecSkillAddBuff2ListV in pairs(SpecSkillAddBuff2List) do
                if SpecSkillAddBuff2ListV.cfg.val2 == skill_card.cfg.id then
                    --_pms.tgts = targets;--所有目标
                    releaser:addBuffWithBuff(SpecSkillAddBuff2ListV, {releaser = releaser , target = releaser  })
                end
            end
            self:initBuffTargets(nil)
        end
        -- getSelectedTargetWithXY
        local targets = skill_card:getSkillTargets(_x, _y)

        --α射击 目标要2 - 5 倍
        if skill_card.cfg.id == 20013 then
            local tmptgts = {}
            for k,v in pairs(targets) do
                table.insert( tmptgts,v )
            end
            targets = {}
            local num = BattleRand.randInt(2,5)
            for i=1,num do
                local _rd = BattleRand.randInt(1,#tmptgts)
                table.insert( targets,tmptgts[_rd] )
            end
            --[[
            for k,v in pairs(tmptgts) do
                table.insert( targets,v )
            end
            
            for i=1,3 do
                for k,v in pairs(tmptgts) do
                    local num = BattleRand.randInt(1,100)
                    if num > 50 then
                        table.insert( targets,v )
                    end
                end
            end]]

        end
        --20013

        if skill_card.cfg.rand_tgt ~= nil then --随机目标
            if skill_card.cfg.rand_tgt == 1 then--随机1个
                local idx = BattleRand.randInt(1, #targets)
                targets = {targets[idx]} --重置目标
            elseif skill_card.cfg.rand_tgt == 2 then--随机一行
                --local team_k = "team_k_"..
                local teams = {}
                local keys = {}
                for tkk,tkv in pairs(targets) do
                    local team_k = "team_k_"..tkv.y;
                    if teams[team_k] == nil then
                        teams[team_k] = {}
                    end
                    table.insert( teams[team_k],tkv )
                    table.insert( keys, team_k  )
                end

                local key = keys[BattleRand.randInt(1, #keys)]
                targets = teams[key]

            elseif skill_card.cfg.rand_tgt == 3 then --随机一列
                local teams = {}
                local keys = {}
                for tkk,tkv in pairs(targets) do
                    local team_k = "team_k_"..tkv.x;
                    if teams[team_k] == nil then
                        teams[team_k] = {}
                    end
                    table.insert( teams[team_k],tkv )
                    table.insert( keys, team_k  )
                end

                local key = keys[BattleRand.randInt(1, #keys)]
                targets = teams[key]
                local all_tiles = self.tileManager.tiles;
                for at_k,at_v in pairs(all_tiles) do
                    if at_v.x == targets[1].x then
                        if not self:isTileInList(targets,at_v.x,at_v.y) then
                            table.insert( targets,at_v )
                        end
                    end
                end

                table.sort( targets, function ( a,b )
                    if a.x == b.x then
                        return a.y > b.y;
                    else
                        return a.x > b.x;
                    end
                end )

            end

        end


        
        if releaser ~= nil then
            --获取目标之后
            local SpecSkillAddBuff3List = releaser:getBuffListWithType("SpecSkillAddBuff3")
            self:initBuffTargets({
                mself = releaser,
                tar = releaser,
                skiltgts =  targets
            })
            for SpecSkillAddBuff3ListK,SpecSkillAddBuff3ListV in pairs(SpecSkillAddBuff3List) do
                if SpecSkillAddBuff3ListV.cfg.val2 == skill_card.cfg.id then
                    --_pms.tgts = targets;--所有目标
                    releaser:addBuffWithBuff(SpecSkillAddBuff3ListV, {releaser = releaser , target = releaser  })
                end
            end
            self:initBuffTargets(nil)
        end

        local blackhole = nil; --黑洞技能

        local excutes = {}
        local delay_excutes = {}
        --local isSelfAdd = {}

        local cache_hp = {} --用于计算反伤
        for i=1,#targets do
            local cache_tgt = targets[i]
            if cache_tgt ~= nil and cache_tgt.current ~= nil then
                cache_hp["tgt_"..cache_tgt.current.hero_id] = cache_tgt.current.hp
            end
        end


        local isTileChange = false;
        local createTileBuff = nil
        local isHurtEnd = false;--协程操作， 避免客户端出错
        

        local onSkillHurt = function( _delayhurt , onnext_tgt, onhurtend)
            --技能前 加buff
            if isHurtEnd == true then
                return;
            end
            isHurtEnd = true;
            if skill_card.before_skillhurt ~= nil then
                skill_card.before_skillhurt()--用于演出
                return;
            end
            if releaser ~= nil then
                
                for releaserk, releaserbuff in pairs(releaser.buffs) do
                    
                    if releaserbuff.cfg.type == "BFSpecSkillAllEnemyAddBuff" then
                        self:initBuffTargets({
                            mself = self,
                            tar = self
                        })

                        for __k, _t in pairs(targets) do--先找非自己
                            local _hero = _t.current;
                            
                            if _hero ~= nil and _hero.isEnemy ~= self.isEnemy then
                                
                                self.buff_target.rlser = releaser;
                                self.buff_target.enemy = _hero;
            
                                local _pms = {}
                                _pms.releaser = releaser
                                _pms.target = _hero
                                --_pms.tgts = targets;--所有目标
                                releaser:addBuffWithBuff(releaserbuff, _pms)
                            end
                        end
                        self:initBuffTargets(nil)
                    end

                end
            end


            local buffCfgs = skill_card:getBuffCfgs() --效果配置


            for _k, buffCfg in pairs(buffCfgs) do

                if buffCfg.type == "AddTileObj" then
                    isTileChange = true;--地形变化了， 需要发送消息刷新x
                    createTileBuff = {
                        cfg = buffCfg,
                        skill_card = skill_card.cfg
                    }
                end

                if buffCfg.type == "BlackHole" then--黑洞
                    --特殊技能逻辑

                    blackhole = {tgts = targets, pos = {x = _x , y = _y}  , num = buffCfg.val }

                elseif buffCfg.type == "SwapPos" then --移形换位
                    local pos_target = self.tileManager:getTile(_x,_y);
                    self.swap_pos = { pos1 = releaser , pos2 = pos_target.current }
                    --设置位移
                else
                    --普通技能逻辑
                    local pms = {tgts = targets, skillcfg = skill_card.cfg ,release_pos = {x = _x , y = _y}, buff_cfg = buffCfg, idx = _k, rlser = releaser}

                    if buffCfg.to_target == 1 then --技能效果叠加到自己身上

                        table.insert(excutes, {t = releaser, p = pms})
                    end

                    for k, hero_tile in pairs(targets) do

                        --增加地形的地板， 只对选择位置有效
                        if (buffCfg.type == "MAddTileObj") then
                            --这是确认的空瓷砖
                            if hero_tile.x == _x and hero_tile.y == _y then
                                --可以站在这里
                                if hero_tile:isStayAble() then
                                    hero_tile:setTileInfo(buffCfg.val)
                                else
                                    --这里有人
                                    if hero_tile.current ~= nil then
                                        --敌人
                                        if hero_tile.current.isEnemy ~= skill_card.isEnemy then
                                            --MAddTile 加伤害
                                            --local _buff_cfg = BuffConfig.instance():getCfgWithId(1000)
                                            --table.insert(excutes, {t = hero_tile.current, p = { skillcfg = skill_card.cfg ,buff_cfg = _buff_cfg,   rlser = releaser}});
                                        else --自己人， 移除目标
                                            table.remove( targets,k )
                                            break;
                                        end
                                    end
                                end
                            else
                                
                            end


                        else
                            --默认所有tile 全部执行
                            if skill_card.cfg.tile_setting == nil then

                                --只针对敌人的时候不执行 或者友军的时候不执行
                                if buffCfg.to_target == 2 or buffCfg.to_target == 4 then

                                else
                                    hero_tile:execuBuff(buffCfg, {rls = releaser})
                                end
                                



                            --指定目标执行
                            elseif skill_card.cfg.tile_setting == 1 then
                                if hero_tile.x == _x and hero_tile.y == _y then
                                    hero_tile:execuBuff(buffCfg, {rls = releaser})
                                end
                            end
                            
                        end
                        
                        local hero = hero_tile.current
                        if hero == nil then

                        else
                            if buffCfg.to_target == nil or buffCfg.to_target == 2 or buffCfg.to_target == 4 then --技能释放到目标身上
                                
                                local isSucc = true 

                                if buffCfg.to_target == 2 then--只针对敌人
                                    if hero_tile.current.isEnemy == skill_card.isEnemy then
                                        isSucc = false
                                    end
                                end
                                if buffCfg.to_target == 4 then --只针对友军
                                    if hero_tile.current.isEnemy ~= skill_card.isEnemy  then
                                        isSucc = false
                                    end
                                    if hero_tile.current == releaser then
                                        isSucc = false
                                    end
                                end
                                
                                if buffCfg.to_target == 3 then --只针对地板(上面已经执行了)
                                    isSucc = false
                                end

                                if isSucc then
                                    table.insert(excutes, {t = hero, p = pms})

                                    local excu_key = "excu_key_"..k
                                    if delay_excutes[excu_key] == nil then
                                        delay_excutes[excu_key] = {}
                                    end
                                    table.insert(delay_excutes[excu_key], {t = hero, p = pms })
                                end
                            end
                        end
                    end

                end
            end

            local isAnyDead = false --有没有死人， 触发暴走

            if skill_card.cfg.cor_run == 1 then--携程操作
                --
                local count = 1
                local delay_excutes_sum = 0;
                for dek,dev in pairs(delay_excutes) do
                    delay_excutes_sum = delay_excutes_sum + 1
                end
                --for dek,dev in pairs(delay_excutes) do
                for delay_excutes_i=1,delay_excutes_sum  do
                    local dev = delay_excutes["excu_key_"..delay_excutes_i];
                    local isDead = false;
                    local next_tgt = nil
                    for excuk,excuv in pairs(dev) do
                        isDead = excuv.t:isDead();
                        next_tgt = excuv.t;
                    end
                    if _delayhurt ~= nil then --客户端专用
                        onnext_tgt(next_tgt)

                        coroutine.waitWhile(_delayhurt)

                        -- print("WAIT WHILE END ******************************* " .. dek)
                    end
                    for excuk,excuv in pairs(dev) do
                        excuv.t:executeBuff(excuv.p, 0)
                    end

                end

            else
                local mht = self.tileManager:getTile(_x,_y);
                local _bufftgt = {
                    mself = releaser,
                    mhero = mht.current,
                    skiltgts = targets
                }
                
                
                for ek, eh in pairs(excutes) do --避免相互污染 如果不这样， 有可能再瞬移的时候， 那个位置已经有人了

                    _bufftgt.tar = eh.t
                    self:initBuffTargets(_bufftgt)

                    
                    --清理一次生效buff
                    eh.t:cleanOnceBuff()

                    eh.t:executeBuff(eh.p, 0) --0 表示来自技能卡 用于区分技能释放条件
                    if eh.t:isDead() then
                        isAnyDead = true;
                    end
                    
                    --清理一次生效buff
                    eh.t:cleanOnceBuff()
                    self:initBuffTargets(nil)
                end
                
                --mhero
            end

           

            if releaser ~= nil then
                
                if isAnyDead and releaser:haveBuffWithType("Baozou") then--暴走buff
                    local bzbuff = releaser:getBuffWithType("Baozou")
                    self.baozou_hero = {buff = bzbuff , rlz =  releaser};--设置暴走角色
                end
                if skill_card.logic_skill == nil then --被动技能不触发这些
                    releaser:onNextSkill(skill_card, targets)
                    releaser:onNextAtk();
                    releaser:onAnyNextSkill();
                    

                end

            elseif skill_card.isCom then
                for k_t,v_t in pairs(targets) do
                    if v_t.current ~= nil then

                        self:beforeCommonSkill(v_t.current , skill_card );

                        v_t.current:onNextSkill(skill_card, targets)
                        
                        v_t.current:onAnyNextSkill();
                    end
                end
            end

            
            --控制动画
            if releaser ~= nil and releaser.view ~= nil then
                releaser.view:onSkillReleaseEnd()
            end
            
            if onhurtend ~= nil then 
                onhurtend()
            end
            --isHurtEnd = true;
            
        end

        --技能动画，以及释放完了 处理各种位移
        local isOnendReleased = false;
        local onSkillEnd =
            function()
            if not isHurtEnd then
                onSkillHurt();
            end

            --只允许调用一次
            if isOnendReleased then
                return;
            end


            isOnendReleased = true;


            if releaser ~= nil then
                releaser:executeMoving() --执行移动相关的操作
                
                --releaser.saved_allys = nil
                
                --反伤检测
                for i=1,#targets do
                    local thor_tgt_tile = targets[i];
                    if thor_tgt_tile ~= nil and thor_tgt_tile.current ~= nil and thor_tgt_tile.current.isEnemy ~= releaser.isEnemy then
                        local before_hp = cache_hp["tgt_"..thor_tgt_tile.current.hero_id]
                        if before_hp ~= nil then
                            local end_hp = thor_tgt_tile.current.hp
                            local reduce_hp = end_hp - before_hp;
                            self:checkThors(releaser,thor_tgt_tile.current  ) 
                        end
                    end
                end


                --技能释放后增加能量
                local release_addmana = 0;

                if skill_card.cfg.isup == 1 then
                    release_addmana = release_addmana + GameConfig.skill_up;
                end
                
                if releaser.add_singlemana ~= nil then--释放技能后 加蓝
                    release_addmana = release_addmana + releaser.add_singlemana;
                    releaser.add_singlemana = nil;
                end

                if release_addmana ~= 0 then
                    local mnaorg = skill_card:getOrgReleaseTarget()
                    if mnaorg ~= nil then
                        mnaorg:addMana(release_addmana)
                    end
                    --releaser:addMana(release_addmana)
                end
                
            end


            --黑洞技能
            if blackhole ~= nil then
                self:reposBlackHole(blackhole);
            end

            --换位置
            if self.swap_pos ~= nil then
                self:SwapPos();
            end
            
            --for ek, eh in pairs(excutes) do
                --eh.t:executeMoving() --目标执行移动相关操作
            --end
            local old_heros = {}
            
            for k, h in pairs(self.heros) do
                table.insert(old_heros , h)
            end
            for k, h in pairs(old_heros) do
                h:executeMoving() --目标执行移动相关操作
            end

            if isTileChange then
                EventDispatcher.instance():dispatchEvent("OnTileChange", {buff = createTileBuff})--地形变化
            end


            local check_skill_onend = function ( )
               
                if skill_card.onskillend ~= nil then
                    skill_card.onskillend()
                end
            end


            self:checkMovingHurtSkill( function ()
                self:checkBaozou(check_skill_onend)
            end )

            local pms = {}
            EventDispatcher.instance():dispatchEvent("onSkillReleaseAnimEnd", pms)--技能动画结束
            
            --[[if self.baozou_hero ~= nil then--暴走技能需要平A后回调
                
            --else
                --check_skill_onend();--技能全部结束了
            end]]
            
        end

        if skill_card.logic_skill == true then --逻辑技能卡， 没有特效
            onSkillHurt()
            onSkillEnd()
        else
            if releaser == nil then --没有释放着 通用技能
                onSkillHurt()
                onSkillEnd()
            else
                if releaser.view ~= nil then --释放着表现层不为空
                    releaser.view:playReleaseSkillAnim(
                        {skillcard = skill_card, targets = targets},
                        onSkillHurt,
                        onSkillEnd
                    )
                 --播放技能动画
                else --服务器逻辑
                    self:addCallbackFunc(onSkillHurt)
                    self:addCallbackFunc(onSkillEnd)
                end
            end
        end
    end
end

--移动伤害技能
function BattleLogic:checkMovingHurtSkill(onend)
    --self.charge_forward_pms
    
    
    --self:checkBaozou(check_skill_onend);--暴走

    local heros = {}

    for k,v in pairs(self.heros) do

        if v.charge_forward_pms ~= nil then
            table.insert(heros,v)
        end

    end

    if #heros == 0 then
        onend();
    else
        
        local actions = {}

        for _k,_hero in pairs(heros) do


            local charge_forward_pms = _hero.charge_forward_pms
            _hero.charge_forward_pms = nil

            local _tmp = 1

            

            --自己再左边

            if charge_forward_pms.releaser.isEnemy then
                _tmp = -1
            end

            if _hero.isEnemy ~= false then
                _tmp = _tmp * -1;
            end


            for i=1,10 do
                
                local stb = self.tileManager:isTargetTileStayable(_hero.x + _tmp*i,_hero.y)
                if not stb then

                    local end_pos = {x = _hero.x + (i - 1)*_tmp , y = _hero.y}
                    local end_tile = self.tileManager:getTile(_hero.x + i,_hero.y)
                    local _hurt_hero = nil
                    if end_tile ~= nil then
                        
                        if end_tile.current ~= nil and end_tile.current.isEnemy ~= _hero.isEnemy then
                            _hurt_hero = end_tile.current
                        end

                    end


                    table.insert(actions , { hero = _hero, tgt_pos = end_pos , hurt_hero = _hurt_hero , releaser =  charge_forward_pms.releaser, buff = charge_forward_pms.buff } )
                    break;
                end
            end
        end

        local onmoveend = function()

            for k,_action in pairs(actions) do
                local hero = _action.hero
                if _action.tgt_pos.x ~= hero.x or _action.tgt_pos.y ~= hero.y then
                    --设置位移
                    hero:setToTile(self.tileManager:getTile(_action.tgt_pos.x,_action.tgt_pos.y))

                end

                if _action.hurt_hero ~= nil and not _action.hurt_hero:isDead() then
                    local buff = _action.buff
                    local _addhp = -1 * buff.releaser:getAttackTargetHp(_action.hurt_hero)
                    _addhp = math.ceil(  buff:getVal()*_addhp );
                    _action.hurt_hero:addHp(_addhp, {attacker = buff.releaser })
                end
                
            end
            onend()
            
        end
        
        if self.onMovingHurtDelegate ~= nil then

            self.onMovingHurtDelegate(actions,onmoveend)
        else

            onmoveend()
        end
        
    end

    
    
end


function BattleLogic:beforeCommonSkill( _target , skill_card )

    for k,hero in pairs(self.heros) do

        if hero.isEnemy == _target.isEnemy then

            local _cbuff = hero:getBuffWithType("bfComTarAddbuff")

            if _cbuff ~= nil then
                
                hero:addBuffWithBuff(_cbuff,  { releaser = hero , target = _target } )
                break;
            end

        end

    end

end

function BattleLogic:getSingleManaKey( )
    if self._manakey == nil then
        self._manakey = 1;
    end
    
end

function BattleLogic:checkBaozou(onbaozouend)
    
    local baozou_hero = self.baozou_hero
    self.baozou_hero = nil;



    if baozou_hero ~= nil then
        local hero = baozou_hero.rlz;
        local buff = baozou_hero.buff;
        
        local enemy = hero:getBaozouEnemy()
        if enemy ~= nil then
            self:runBaozouStep(hero, function ( )
                self:onBaozouEnd(onbaozouend)
            end ,buff );
        else
            --onbaozouend();--暴走结束了
            self:onBaozouEnd(onbaozouend)
        end
    else
        self:onBaozouEnd(onbaozouend)
        --onbaozouend();--暴走结束了
    end

end

function BattleLogic:onBaozouEnd( onbaozouendcallback )
    --self:deadSkillCheck(onbaozouendcallback)--死亡技能检测
    self:autoEffectCheck(onbaozouendcallback)
end

function BattleLogic:runBaozouStep(hero,onbaozouend , buff)
    -- body
    local enemy = hero:getBaozouEnemy()
    --local bzbuff = hero:getBuffWithType("baozou");
    if enemy ~= nil then
        hero:attackTarget(enemy , function ( )
            if enemy:isDead() then
                self:runBaozouStep(hero,onbaozouend, buff);
            else
                onbaozouend()
            end
        end,nil , true ,  buff.cfg.val/100.0 )
    else
        onbaozouend()
    end
end

function BattleLogic:SwapPos( )
    local swap_pos = self.swap_pos;
    self.swap_pos = nil
    if swap_pos ~= nil then
        local tgt1 = swap_pos.pos1;
        local tgt2 = swap_pos.pos2;
        local tile1 = tgt1:getMyTile();
        local tile2 = tgt2:getMyTile();

        tile1:setCurrent(nil);
        tile2:setCurrent(nil);

        tgt1:resetXY(tile2.x, tile2.y)
        tgt2:resetXY(tile1.x, tile1.y)

        
        tile1:setCurrent(tgt2,true);
        tile2:setCurrent(tgt1,true);


        --[[self:resetXY(totile.x, totile.y) --重新设置自己的位置
        totile:setCurrent(self) --tile 设置成]]


        --表现层
        if tgt1.view ~= nil then
            tgt1.view:resetPosition(  )
        end
        if tgt2.view ~= nil then
            tgt2.view:resetPosition(  )
        end

    end

end
function BattleLogic:reposBlackHole( blackhole   )
    local blackhole_targets = {}
    local tgts = blackhole.tgts;
    for k,tgtv in pairs(tgts) do
        if (tgtv.x ~= blackhole.pos.x or tgtv.y ~= blackhole.pos.y) and tgtv.current ~= nil and not tgtv.current:isStable() then --黑洞所有敌人 
            table.insert( blackhole_targets, tgtv )
        end
    end
    local _x = blackhole.pos.x;
    local _y = blackhole.pos.y;

    local _num = blackhole.num
    --table.remove(self.buffs, _k)
    local _endtgts = {}
    for i=1,_num do

        if #blackhole_targets > 0 then
            local _key = BattleRand.randInt(1, #blackhole_targets);
            local _keytgt = blackhole_targets[_key];
            table.insert(_endtgts,_keytgt)
            table.remove(blackhole_targets,_key);
        end

    end
    local no_list = {}
    for tgtk,tgt in pairs(_endtgts) do
        
        local tgt_tile = self:getStayAbleTileWithXY(_x,_y,1,no_list);

        if tgt_tile ~= nil then
            table.insert(no_list,{x = tgt_tile.x , y = tgt_tile.y})
            tgt.current:blackHoleToTarget(tgt_tile);
        else
            break;
        end

    end

end

function BattleLogic:isTileInNoList(tt,no_list)
    if no_list == nil then
        return false
    end
    for k,v in pairs(no_list) do
        if v.x == tt.x and v.y == tt.y then
            return true
        end
    end
    return false
end

function BattleLogic:getStayAbleTileWithXY(_x,_y , search , no_list)
    -- body

    local tile = self.tileManager:getTile(_x,_y);
    if tile:isStayAble() then
        if not self:isTileInNoList(tile,no_list) then
            return tile; 
        end
    end
    --搜索开始位置
    if search == nil then
        search = 1;
    end

    while search < 9 do
        
        local tx = _x + search; --右边
        local ty = _y;

        local tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end

        

        tx = _x - search; --左
        ty = _y ; 
        tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end


        
        tx = _x ; --上
        ty = _y + search; 
        tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end

        
        tx = _x  ; --下
        ty = _y - search; 
        tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end


        tx = _x + search; --右上
        ty = _y + search; 
        tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end

        
        tx = _x - search; --左上
        ty = _y + search; 
        tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end

        tx = _x - search; --左下
        ty = _y - search; 
        tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end


        tx = _x  + search; --右下
        ty = _y - search; 
        tt = self.tileManager:getTile(tx,ty);
        if tt ~= nil then
            if tt:isStayAble() then
                if not self:isTileInNoList(tt,no_list) then
                    return tt;
                end
            end
        end
        search = search + 1;
    end


    return nil;
end

function BattleLogic:removeBuffs()
    -- body
    local remove_list = {}
    for k, _buff in pairs(self.buffs) do
        if _buff:getCount() <= 0 then
            table.insert(remove_list, _buff)
        end
    end

    for k, v in pairs(remove_list) do
        for _k, _buff in pairs(self.buffs) do
            if v.no == _buff.no then
                ----AfterRemoveBuffSelfAddBuff
                table.remove(self.buffs, _k)
                
                EventDispatcher.instance():dispatchEvent("onBuffRemove", {no = _buff.no, buff = _buff})
            end
        end
    end
end
function BattleLogic:initBuffTargets(_targets)

    if _targets == nil then
        if #self.buff_targets_cache == 0 then
            self.buff_target = nil
        else
            self.buff_target = self.buff_targets_cache[#self.buff_targets_cache];
            table.remove( self.buff_targets_cache , #self.buff_targets_cache )
        end
    else
        if self.buff_target ~= nil then
            table.insert(self.buff_targets_cache, self.buff_target)
        end
        self.buff_target = _targets;
    end

    
end
--传入技能配置 ， buff配置 ， buff 下标（用于额外参数）
function BattleLogic:executeBuff(skill_cfg, buff_cfg, idx)
    local currentBuff = self:findBuffWithId(buff_cfg.id)
    if currentBuff == nil then
        local next_id = self:getNextBuffId()
        local _buff = Buff:New({cfg = buff_cfg, skill = skill_cfg, buff_idx = idx, no = next_id, target_logic = self})
        table.insert(self.buffs, _buff)
        if _buff.cfg.buff_show_type == "immediately" then--AddHPMax
            self:immediatelyExecute(_buff) --立即执行
        end
    else
        currentBuff:addOverLay(1)
    end
end

function BattleLogic:immediatelyExecute(buff)
    if buff.cfg.type == "Draw" then --抽卡
        --self._isAttackTime = self._isAttackTime + 1;
        local val2 = buff.cfg.val2
        if val2 ~= nil and buff.target ~= nil then
            buff.target.DrawCount = buff.target.DrawCount + 1
            if buff.target.DrawCount > val2 then
                return
            end
        end
        self:newSkillCards(buff.cfg.val)
     --抽新卡

    elseif buff.cfg.type == "Zhiheng" then --制衡
        local tmp = {}
        for sk, sv in pairs(self.skill_cards) do
            if not sv.isUT then
                table.insert( tmp,sv.no )
            end
        end
        for k,v in pairs(tmp) do
            self:removeSkillCardWithNo(v)
        end

        --记录制衡弃牌数
        self.zhiheng_count = self.zhiheng_count + #tmp
        --新增技能点
        --self.cost = self.max_cost;
        --self:resetCost();
        self:newSkillCards();--新增卡
    end

    self:removeBuffs() --移除buff
end
function BattleLogic:getBuffCountWithID(_id)
    local count = 0;
    for k,hero in pairs(self.heros) do
        local bf = hero:getBuffWithID(_id)
        if bf ~= nil then
            count = count + 1;
        end
    end
    return count;
end
function BattleLogic:removeSkillCardWithNo( _no )
    for sk, sv in pairs(self.skill_cards) do
        if sv.no == _no then
            table.remove( self.skill_cards  ,  sk )
            break
        end
    end
    EventDispatcher.instance():dispatchEvent("onSkillCardRemoved", {no = _no}) --技能移除消息
end

function BattleLogic:findBuffWithId(id)
    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.id == id then
            return _buff
        end
    end
    return nil
end

function BattleLogic:startBattle()
    self.state = "play_common_startanim"
    if self.play_common_startanim_delegate == nil then
        self:addCallbackFunc(handler(self, self.playStartMovingIn))
    else
        self.play_common_startanim_delegate(handler(self, self.playStartMovingIn))
    end
end

function BattleLogic:playStartMovingIn( )
    -- body
    self.state = "starting_moveing"
    self.tileManager:initTilesInfo()
    
    local holes = self.tileManager:getWormholes()

    if #holes == 2 then
        self.holes_cd_max = holes[1].tpTile.tcfg.cd;
    end

    
    if self.start_movein_delegate == nil then
        self:addCallbackFunc(handler(self, self.onStartMovingEnd))
    else
        self.start_movein_delegate(handler(self, self.onStartMovingEnd)) --开始动画代理
    end
end

function BattleLogic:onStartMovingEnd()
    --等pvp人到齐
    self.state = "wait_pvp";
    if self.wait_pvp_delegate == nil then
        self:addCallbackFunc(handler(self, self.onWaitePVPEnd))
    else
        self.wait_pvp_delegate(handler(self, self.onWaitePVPEnd))
    end

end


--pvp 等待玩家结束
function BattleLogic:onWaitePVPEnd( rs )
    
    self:reFormation()
    
end

function BattleLogic:reFormation()
    
    self:initOuterHeros()--初始化场外角色

    -- body
    self.state = "reformation";--编队
    
    if self.isTuto then --教程不编队

        self:reFormationEnd()
    else
        --onReformationBothEnd


        if self.reformationdelegate ~= nil then
            self.reformationdelegate()
        end

        --
        self:checkPassiveSkill(self.heros, nil , 1)
        
        if self.no_ref == 1 then
            self:onReformationBothEnd();
        else
        end
        --[[]]

    end
    
end

--队列结束
function BattleLogic:reFormationEnd()
    -- body
    
    self.state = "starting";--开始游戏
    self:playStatingAnim()
end



function BattleLogic:onRoundEnd()
    -- body
    EventDispatcher.instance():dispatchEvent("onRoundEndNoti")
    for k, buff in pairs(self.buffs) do
        buff:onRoundEnd()
    end

    for k, _hero in pairs(self.heros) do
        for _k,_buff in pairs(_hero.buffs) do
            if _buff.cfg.type == "ModCost" or _buff.cfg.type == "AllModCost" then
                -- body
                _buff.count = -1;
            end
        end
        _hero:removeBuffs();
    end

    for k, _hero in pairs(self.heros) do
        if self.flag == _hero.isEnemy then
            _hero:onRoundEnd()
        end
    end
    
    --npc的cd
    for k, _hero in pairs(self.outer_npc) do
        --if self.flag == _hero.isEnemy then
            _hero:onRoundEnd()
        --end
    end

    --self:checkStageSummon();--检测刷怪

    self:removeBuffs()
end
--[[
function BattleLogic:onNextSkill()
	for k,buff in pairs(self.buffs) do
		buff:onNextSkill();
	end

	for k,_hero in pairs(self.heros) do


		if self.flag == _hero.isEnemy then
			_hero:onNextSkill();
		end
		
	end

	self:removeBuffs();
end
]]

function BattleLogic:reduceReBall( )
    self.res_ball.count = self.res_ball.count - 1;

    if self.res_ball.count == 0 then --资源球
        self.res_ball.cfg = TileObjConfig.instance():getCfgWithId( tonumber(  self.res_ball.cfg.val ) ) ;
        EventDispatcher.instance():dispatchEvent("OnResBallChange")--资源球变化
    end
end

function BattleLogic:checkResBallEffect()
    if self.res_ball ~= nil and self.res_ball.cfg.type == 5 then
        local hero = self.res_ball.tile.current;
        if hero ~= nil then
            local tar = self.res_ball.cfg.tar;
            local tgts = {};
            if tar == "Ally" or tar == "U1ToAlly" then
                for k,hr in pairs(self.heros) do
                    if hr.isEnemy == hero.isEnemy then
                        table.insert( tgts,hr );
                    end
                end
            elseif tar == "U2" then
                table.insert( tgts,hero );
            end
            for tk,tgt in pairs(tgts) do
                local _buff_cfg = BuffConfig.instance():getCfgWithId(self.res_ball.cfg.val)
                tgt:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
            end
            --重置移动
            if self.res_ball.cfg.reset_move == 1 then
                hero:setMove(true)
            end
            self:destroyResBall();

        end
    end
end

function BattleLogic:onRoundStart()
    -- body

    --self.res_ball = {cfg = res_cfg , count = res_cfg.count , tile = res_tile }--资源球
    if self.res_ball ~= nil and self.res_ball.cfg.count_ti == "RoundStart"  then
        self:reduceReBall();
        self:checkResBallEffect() --资源球
    end


    

    for k, buff in pairs(self.buffs) do
        buff:onRoundStart()
    end

    for k, _hero in pairs(self.heros) do
        if self.flag == _hero.isEnemy then
            _hero:onRoundStart()
        end
    end
    
    --npc的cd
    for k, _hero in pairs(self.outer_npc) do
        --if self.flag == _hero.isEnemy then
            _hero:onRoundStart()
        --end
        
        if _hero.view ~= nil then
            _hero.view:updateState()
        end

    end

    local tiles = self.tileManager.tiles;
    for tile_k, tile in pairs(tiles) do
        tile:onRoundStart()
    end

    self:removeBuffs()



    EventDispatcher.instance():dispatchEvent("OnTileChange")--地形变化


    for _k,_hero in pairs(self.heros) do

        --RoundAtAddBuff
        local bufflist = _hero:getBuffListWithType("RoundAtAddBuff")
        for ___,_buff in pairs(bufflist) do
            if _buff.cfg.val2 <= self.round then
                
                _hero:addBuffWithBuff(_buff, {releaser = _hero, target = _hero})
                _buff.count = -1 --删除buff
            end
        end
        if #bufflist > 0 then
            _hero:removeBuffs()
        end
    end

    --self:onRoundStartActions()
end



function BattleLogic:doNewRound( )
    for k,hero in pairs(self.heros) do
        if hero.isEnemy == self.flag then
            if hero:isMoveAble() then
                --NoMoveLastTurn
                hero.NoMoveLastTurn = true;
            else
                hero.NoMoveLastTurn = false;
            end
            if hero:isAttackAble() then
                hero.NoPALastTurn = true;
            else
                hero.NoPALastTurn = false;
            end
        end
        hero.moving_step = 0;
    end

    
    if self.round ~= 0 then
        self:onRoundEnd()
    end
    
    
    self.flag = (not self.flag)
    self.round = self.round + 1

    self.zhiheng_count = 0

    if self.round % 2 == 1 then
        self:clearOneTrunStatistic()
    end

    for k, _hero in pairs(self.heros) do
        if _hero.isEnemy == self.flag then
            _hero:setMove(true)
            _hero._isAttackTime = 1
        else
            _hero:setMove(false)
            _hero._isAttackTime = 0
        end
        
        _hero.reset_act_time = 0
        _hero.GenxingCount = 0
        _hero.SelfDrawHeroCardCount = 0
        _hero.DrawCount = 0
    end

    self:clearSkillCards()
     --清除技能卡

    
    --self.cost = self.max_cost;
    self:resetCost(); 
    
    if self.flag == false and self.tower_addcost > 0 then
        self:addCost(self.tower_addcost);
    end
    if self.flag == true then
        if self.next_add_list.enemy.cost ~= 0 then
            self:addCost(self.next_add_list.enemy.cost + self.next_add_list.enemy.cost_forever)
            self.next_add_list.enemy.cost = 0;
        end
    else
        if self.next_add_list.my_team.cost ~= 0 then
            self:addCost(self.next_add_list.my_team.cost + self.next_add_list.my_team.cost_forever)
            self.next_add_list.my_team.cost = 0;
        end
    end
    --[[
    if self.flag == false and self.tower_addcost > 0 then
        self:addCost(self.tower_addcost);
    end]]
    
    --下回合回费
    --[[if self.next_add_cost ~= 0 then
        
        self:addCost(self.next_add_cost)
        self.next_add_cost = 0;

    end]]

    local onNewRoundAnimEnd =
        function()
        -- body
        
        --EventDispatcher.instance():dispatchEvent( "onNewRound" , self.round );
        
        --[[
        self.ai_close_list = {};--重置队列，避免重复寻找
        self.ai_close_skill = {};--重置队列，避免重复寻找
        self.ai_common_skill = {};
        ]]
        self:resetAIQueue();
        
        
        if (  not (self.stage1forcetuto and self.round == 1 ) and not self.isTuto and ( (self.enemy_drawcard and self.flag == true) or (self.flag == false) )  ) then --敌人抽卡 非教程

            
            if self.flag == true then
                --self.enemy_team_static_skill
                for statick,staticv in pairs(self.enemy_team_static_skill) do
                    self:newSkillCards(1, staticv )
                end
            else
                for statick,staticv in pairs(self.my_team_static_skill) do
                    self:newSkillCards(1, staticv )
                end
                --self.my_team_static_skill
            end
            self:newSkillCards() --新增技能卡
        end

        
        --教程散射箭
        if self.isTuto and self.tuto_stage == 1 and self.round == 5 then
            --原有散射箭抽卡
            --self:newSkillCards(1, 20085)
        end
        --教程贯通箭
        if self.isTuto and self.tuto_stage == 2 and self.round == 3 then
            self:newSkillCards(1, 20082)
        end

        --1-1强制教程
        if self.stage1forcetuto and self.round == 1 then
            
        end
        


        self:checkResBall();

        self:onRoundStart()

        --self:checkFixSkills()


        self:checkWeather();

        self:checkTutoNewEnemys();
        
    end
    --[[
    local checkStageSummon = function ()
        self:checkStageSummon(onNewRoundAnimEnd)
    end]]
    --checkStageSummon


    self.state = "play_roundanim_state"--进入播放回合动画状态
    if self.onNewRoundAnimDelegate ~= nil then
        self.onNewRoundAnimDelegate(onNewRoundAnimEnd, self.flag)
    else
        self:addCallbackFunc(onNewRoundAnimEnd)
    end
end

--重置AI队列
function BattleLogic:resetAIQueue()
    
    self.ai_close_list = {};--重置队列，避免重复寻找
    self.ai_close_skill = {};--重置队列，避免重复寻找
    self.ai_common_skill = {};
end

--缓存AI队列
function BattleLogic:cacheAIQueue()
    if self.ai_close_list ~= nil then
        
        self.ai_close_list_cache = {}
        for k,v in pairs(self.ai_close_list) do
            table.insert(self.ai_close_list_cache , v)
        end 
    end

    self.ai_close_skill_cache = {}
    if self.ai_close_skill ~= nil then
       
        for k,v in pairs(self.ai_close_skill) do
            table.insert(self.ai_close_skill_cache , v)
        end 
    end
    if self.ai_common_skill ~= nil then
       
        self.ai_common_skill_cache = {}
        for k,v in pairs(self.ai_common_skill) do
            table.insert(self.ai_common_skill_cache , v)
        end 
    end
end

--还原AI队列
function BattleLogic:resumeAIQueue( )
    self:resetAIQueue()
    if self.ai_close_list_cache ~= nil then
        
        for k,v in pairs(self.ai_close_list_cache) do
            table.insert(self.ai_close_list,v)
        end 
    end
    if self.ai_close_skill_cache ~= nil then
       
        for k,v in pairs(self.ai_close_skill_cache) do
            table.insert(self.ai_close_skill,v)
        end 
    end
    if self.ai_common_skill_cache ~= nil then
       
        for k,v in pairs(self.ai_common_skill_cache) do
            table.insert(self.ai_common_skill,v)
        end 
    end
end



function BattleLogic:newRound() --下一回合开始
    -- body
    --self.state == "playstate"
    self:checkStageSummon(handler(self,self.afterCheckStageSummon));

end

function BattleLogic:afterCheckStageSummon()
    
    self:checkWorms(handler(self,self.doNewRound));
end

function BattleLogic:checkResBall()
    --[[if self.ballCfg == nil then
        self:doNewRound()
    else]]
        

        --local stage_num = self:getStageRound()

        if self.ballCfg ~= nil and self.round >= self.ballCfg.first_round and (self.round - self.ballCfg.first_round)%(self.ballCfg.interval*2) == 1 then --起始回合数

            local objs = {}
            if string.find(self.ballCfg.obj_id, "|") == nil then
                table.insert( objs,  tonumber(self.ballCfg.obj_id)  )
            else
                local arr = string.split(self.ballCfg.obj_id,"|")
                for ak,av in pairs(arr) do
                    table.insert( objs,tonumber(av) );
                end
            end

            local obj_id = objs[BattleRand.randInt(1, #objs)];
 
            local res_tile = nil;

            if self.round == 1 and self.tileManager:getTile(4,2).black_hole == nil then
                res_tile = self.tileManager:getTile(4,2);
            else
                res_tile = self.tileManager:getTile(BattleRand.randInt(0, 8),BattleRand.randInt(0, 4)); 

                local tile_list = {}

                for k,hero in pairs(self.heros) do
                    for __x=-1,1 do
                        for __y=-1,1 do
                            
                            if __x ~= 0 or __y ~= 0 then
                                
                                local tx = hero.x + __x;
                                local ty = hero.y + __y;

                                local tt = self.tileManager:getTile(tx,ty)
                                if tt ~= nil and tt:isStayAbleWithoutBlackhole()  then
                                    table.insert( tile_list,tt )
                                end

                            end

                        end
                    end
                end

                if #tile_list > 0 then
                    res_tile = tile_list[BattleRand.randInt(1, #tile_list)]
                end
                
            end


            if res_tile ~= nil and res_tile:isStayAble() then
                --res_tile:setTileInfo(obj_id);
                self:initResBall(res_tile , obj_id)
            end--[[]]

        end
        --self:doNewRound()
    --end
end

function BattleLogic:destroyResBall()
    -- body
    if self.res_ball ~= nil then
        --self.res_ball
        EventDispatcher.instance():dispatchEvent("onResBallDestroy")
        self.res_ball = nil;
    end
end

function BattleLogic:initResBall(res_tile , obj_id)
    self:destroyResBall();

    local res_cfg = TileObjConfig.instance():getCfgWithId( tonumber(  obj_id ) ) ;
    if res_cfg then
        self.res_ball = {cfg = res_cfg , count = res_cfg.count , tile = res_tile }--资源球
        
        EventDispatcher.instance():dispatchEvent("onResBallPreInit") 
    end
end

function BattleLogic:checkTutoNewEnemys()

    if self.isTuto then
        if self.tuto_stage == 1 and self.round == 2 then
            self:newTutoEnemy(handler(self,self.checkTutoNewEnemysEnd));
        elseif self.tuto_stage == 1 and self.round == 4 then
            self:newTutoEnemy(handler(self,self.checkTutoNewEnemysEnd));
        elseif self.tuto_stage == 2 and self.round == 3 then
            self:newTutoEnemy(handler(self,self.checkTutoNewEnemysEnd));
        else
            self:checkTutoNewEnemysEnd();
        end

    else
        self:checkTutoNewEnemysEnd();
        
    end
    
end

function BattleLogic:checkTutoNewEnemysEnd()

    
    self:autoMoveConveyorBelt(function ()
        self:reduceHoleCD() --虫洞cd
        self:checkWorms(function()

            self:checkRoundStartPrewarning(function()
                self:checkJufeng()
            end)
        end)
        --[[
        self:checkRoundStartPrewarning(function()
            self:reduceHoleCD() --虫洞cd
            self:checkWorms(handler(self,self.checkJufeng));
        end)
        ]]
    end ,self.state)
--[[
    self:checkRoundStartPrewarning(function()
        self:reduceHoleCD() --虫洞cd
        self:checkWorms(handler(self,self.checkJufeng));
    end)
]]
    
    --self:checkJufeng();
end

function BattleLogic:checkRoundStartPrewarning(onend)

    if self.pre_warning_cfg ~= nil then
        --[[
            self.pre_warning_cfg = { 
            pre_cfgid = tonumber(arr_prew[1]),
            pre_pos = { x = tonumber(pos_prew[1]) , y = tonumber(pos_prew[2]) },
            pre_cd = tonumber(arr_prew[3]),
            pre_start = tonumber(arr_prew[4])
        }
        ]]

        if self.round >= self.pre_warning_cfg.pre_start then
            local pass_round = self.round - self.pre_warning_cfg.pre_start
            local isPreOk = false
            if self.pre_warning_cfg.pre_cd == 0 then
                isPreOk = true
            else
                if pass_round%self.pre_warning_cfg.pre_cd == 0 then
                    isPreOk = true
                end
            end

            if isPreOk then
                
                --local normal_tiles = self.tileManager:getNormalTiles()

                local pre_pos = self.pre_warning_cfg.pre_pos;

                if pre_pos.x == -1 or pre_pos.y == -1 then
                    local new_tiles = {}
                    local normal_tiles = self.tileManager:getNormalTiles()
                    if pre_pos.x ~= -1 and pre_pos.y == -1 then
                        for k,v in pairs(normal_tiles) do
                            if v.x == pre_pos.x then
                                table.insert(new_tiles,v)
                            end
                        end
                        
                    end

                    if pre_pos.x == -1 and pre_pos.y ~= -1 then
                        for k,v in pairs(normal_tiles) do
                            if v.y == pre_pos.y then
                                table.insert(new_tiles,v)
                            end
                        end
                    end

                    if pre_pos.x == -1 and pre_pos.y == -1 then
                        new_tiles = normal_tiles
                    end

                    if #new_tiles > 0 then
                        local tgt_tile = new_tiles[BattleRand.randInt(1,#new_tiles)]
                        tgt_tile:setTileInfo( self.pre_warning_cfg.pre_cfgid)
                    end

                else

                    local tgt_tile = self.tileManager:getTile(pre_pos.x,pre_pos.y)
                    if tgt_tile ~= nil and tgt_tile:isNormalTile() then
                        tgt_tile:setTileInfo( self.pre_warning_cfg.pre_cfgid)
                    end

                end


                

            end
        end

    else
    end
    onend()
    
end

function BattleLogic:newTutoEnemy(onend)
    -- body
    local totu_enemys = {}
    if self.tuto_stage == 1 and self.round == 2 then
        local hero_data = {id = 20001, x = 8, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 28}
        hero_data.isEnemy = true;
        table.insert( totu_enemys,self:newHero(hero_data))
    elseif self.tuto_stage == 1 and self.round == 4  then


        local arr = {
            {id = 20001, x = 8, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 28},
            {id = 20001, x = 3, y = 3, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 28}
        }
        for k,hero_data in pairs(arr) do
            hero_data.isEnemy = true;
            
            table.insert( totu_enemys,self:newHero(hero_data))
        end

        --原散射箭教程
        --[[
        local arr = {
            {x = 8, y = 1, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 28},
            {x = 8, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 43},
            {x = 8, y = 3, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 28}
        }
        for k,hero_data in pairs(arr) do
            hero_data.isEnemy = true;
            
            table.insert( totu_enemys,self:newHero(hero_data))
        end

        ]]
    else

        local arr = {
            {id = 20001, x = 5, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 72},
            {id = 20001, x = 6, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 72},
            {id = 20001, x = 7, y = 2, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 72}
        }
        for k,hero_data in pairs(arr) do
            hero_data.isEnemy = true;
            --self:newHero(hero_data);
            table.insert( totu_enemys,self:newHero(hero_data))
        end
    end
    
    
    if self.onNewHeroAnimDelegate ~= nil then
        self.onNewHeroAnimDelegate(function()
            onend();
        end,totu_enemys)
    else
        self:addCallbackFunc(onend)
    end
    
    --[[local hero_data = NpcConfig.instance():getHeroDataWithId(p,self.NpcLv,self.vf);
    hero_data.isEnemy = self.flag
    hero_data.x = initP.x;
    hero_data.y = initP.y;
    self:newHero(hero_data);]]

end

function BattleLogic:moveHeroToDir( hero , dir)
    -- body

    local to_x = hero.x + dir;
    local to_tile = self.tileManager:getTile(to_x,hero.y);

    if to_tile ~= nil and to_tile:isStayAble() then
        hero:tpToTarget(to_tile,nil,true)
    end

end

function BattleLogic:weatherWind( dir)
    if dir == 1 then
        for i=8,0,-1 do
            for j=0,4 do
                local t = self.tileManager:getTile(i,j)
                if t.current ~= nil and not t.current:isStable() then
                    if BattleRand.randInt(0,100) <= 25 then

                        self:moveHeroToDir( t.current , dir)
                    end
                end
            end
        end
    else
        
        for i=0,8 do
            for j=0,4 do
                local t = self.tileManager:getTile(i,j)
                if t.current ~= nil and not t.current:isStable() then
                    if BattleRand.randInt(0,100) <= 25 then
                        self:moveHeroToDir( t.current , dir)
                    end
                end
            end
        end
    end
end

--天气检测
function BattleLogic:checkWeather()

    
    if self.weather_cfg ~= nil then

        local stage_num = self:getStageRound()
        if self.weather_cfg.id == 1004 then--吹风

            --if   self.round%2 == 1 then

                local wind_func = function()

                    local arr_tmp = {true , false}
                    self.wind_left = arr_tmp[BattleRand.randInt(1,2)] --not self.wind_left;

                    if self.wind_left then
                        self.ready_wind_dir = -1;
                        EventDispatcher.instance():dispatchEvent("ready_wind")
                    else

                        self.ready_wind_dir = 1;
                        EventDispatcher.instance():dispatchEvent("ready_wind")
                    end

                end

                if self.ready_wind_dir == nil then
                    
                    wind_func();
                else
                    local ready_wind_dir = self.ready_wind_dir;
                    self.ready_wind_dir = nil;
                    self:weatherWind(ready_wind_dir);
                    EventDispatcher.instance():dispatchEvent("remove_wind")


                    wind_func();
                    
                    
                end
            --end


        elseif self.weather_cfg.terrain_id ~= "" and 
            stage_num >= self.weather_cfg.start and 
            ((stage_num  - self.weather_cfg.start)%self.weather_cfg.cd == 0  ) then
            local rndx = BattleRand.randInt(0, self.GredX - 1)
            local rndy = BattleRand.randInt(0, self.GredY - 1)
            --rndx = 8
            --rndy = 0
            local _tile = self.tileManager:getTile(rndx,rndy);
            if _tile ~= nil and self.weather_cfg.size ~= nil then

                local rangeCfgs = RangeConfig.instance():getRangeWithId( true, self.weather_cfg.size )

                for _k,_cfg in pairs(rangeCfgs) do
                    local ntile = self.tileManager:getTile(_tile.x + _cfg.x , _tile.y + _cfg.y  );
                    if ntile ~= nil then
                        --table.insert( target_tiles,ntile.current )
                        --target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
                        ntile:setTileInfo(self.weather_cfg.terrain_id);
                    end
                end

                --_tile:setTileInfo(self.weather_cfg.terrain_id);
            end
        elseif self.weather_cfg.buff_id ~= nil and self.weather_cfg.buff_id ~= "" then



            if self.weather_buff_cd == 0 or self.weather_cfg.cd == nil then


                local arr_weather = {}
                if string.find(self.weather_cfg.buff_id, "|") == nil then
                    table.insert( arr_weather,  tonumber(self.weather_cfg.buff_id)  )
                else
                    local arr = string.split(self.weather_cfg.buff_id,"|")
                    for ak,av in pairs(arr) do
                        table.insert( arr_weather,tonumber(av) );
                    end
                end

                local _heros = {}

                if self.weather_cfg.targets_type == 0 then
                    for wk,wh in pairs(self.heros) do
                        table.insert( _heros,wh )
                    end
                else
                    for wk,wh in pairs(self.heros) do
                        if wh.isEnemy == self.flag then
                            table.insert( _heros,wh )
                        end
                    end
                end

                local rd_heros = {}
                if self.weather_cfg.skill_targets > #_heros then
                    -- body
                    for wk,wh in pairs(_heros) do
                        table.insert( rd_heros,wh )
                    end
                else
                    local hero_keys = {}
                    for i=1,#_heros do
                        table.insert( hero_keys,i )
                    end

                    for i=1,self.weather_cfg.skill_targets do
                        
                        local rdk = BattleRand.randInt(1, #hero_keys)
                        local rdk_v = table.remove( hero_keys,rdk )
                        table.insert( rd_heros,_heros[rdk_v] )
                    end

                end
                for rdk,rd_hero in pairs(rd_heros) do
                        
                    --local rd_hero = self.heros[BattleRand.randInt(1, #self.heros)];
                    if rd_hero ~= nil then
                        
                        for k,bf in pairs(arr_weather) do
                            local _buff_cfg = BuffConfig.instance():getCfgWithId(bf)
                            rd_hero:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg  }, 1)
                        end

                    end
                end

                self.weather_buff_cd = self.weather_buff_cd + 1;

            else
                self.weather_buff_cd = self.weather_buff_cd + 1;

                if self.weather_buff_cd >= self.weather_cfg.cd then
                    self.weather_buff_cd = 0
                end
            end

        end
    end

end

function BattleLogic:getTerrainExtraCount(_id)
    -- body
    if self.weather_cfg ~= nil then
        local terrain_rounds = self.weather_cfg.terrain_rounds;
        if terrain_rounds ~= nil and terrain_rounds ~= "" then
            local arr = string.split(terrain_rounds,"|")
            if tonumber(arr[1]) == _id then
                return tonumber((arr[2]));
            end
        end
    end
    return 0;
end

function BattleLogic:isBuffEnable(buff_id)
    -- body buff_id
    if self.weather_cfg == nil then
        return true;
    end

    if self.weather_cfg.ban_buff == tostring(buff_id) then
        return false;
    end
    return true;
end

function BattleLogic:checkJufeng( )
    self.state = "jufeng_check"

    
    --飓风逻辑
    local jufeng_list = {}
    local tiles = self.tileManager.tiles
    for tile_k, tile in pairs(tiles) do
        --tile:onRoundStart();
        local t_list = tile.jufeng_list
        for tk, tv in pairs(t_list) do
            tv.count = tv.count - 1
            if tv.count > 0 then
                table.insert(jufeng_list, tv)
            else
                EventDispatcher.instance():dispatchEvent("onJufengMiss", {jf = tv})
            end
        end
        tile.jufeng_list = {} --清空
    end

    table.sort(jufeng_list , function(juf_a , juf_b)

        if juf_a.x > juf_b.x  then
            return true
        elseif juf_a.x == juf_b.x then
            if juf_a.y > juf_b.y then
                return true
            end
        end

        return false
    end)

    for i = 1, #jufeng_list do
        local jfeng = jufeng_list[i]

        local _x = jfeng.x
        local _y = jfeng.y

        local dir_rand = BattleRand.randInt(0, 100)
        if dir_rand < 25 then
            _x = _x - 1
        elseif dir_rand >= 25 and dir_rand < 50 then
            _x = _x + 1
        elseif dir_rand >= 50 and dir_rand < 75 then
            _y = _y + 1
        else
            _y = _y - 1
        end

        if _x < 0 then
            _x = 0
        end
        if _y < 0 then
            _y = 0
        end
        if _x > self.tileManager.gridx then
            _x = self.tileManager.gridx
        end
        if _y > self.tileManager.gridy then
            _y = self.tileManager.gridy
        end

        local next_tile = self.tileManager:getTile(_x, _y)

        if next_tile == nil then
            EventDispatcher.instance():dispatchEvent("onJufengMiss", {jf = jfeng})
        else
            --[[if jfeng.x == _x and jfeng.y == _y then
            else
                
            end]]

            table.insert(next_tile.jufeng_list, jfeng)
        end
    end

    local on_move_end = function()
        for tile_k, tile in pairs(tiles) do
            local t_list = tile.jufeng_list
            for jfk, jfv in pairs(t_list) do
                jfv.x = tile.x
                jfv.y = tile.y

                if tile.current ~= nil then
                    --tile.current:addHp( -10 , { } )
                    jfv:hurtHero(tile.current)
                end
            end
        end
        
        self:checkJufengEnd();
    end

    if self.jufeng_move_delegate == nil then
        self:addCallbackFunc(on_move_end)
    else
        self.jufeng_move_delegate(on_move_end)
    end

    --[[
        
    ]]
end

function BattleLogic:checkJufengEnd( )
    -- body
    self.check_prewarning_list = {}
    self:checkPrewarning();
end

function BattleLogic:checkPrewarning( )

    local tiles = self.tileManager.tiles;
    local isHave = false;
    for k,tile in pairs(tiles) do
        
        if tile:isPreWarningReady() and self.check_prewarning_list[tile.x.."__"..tile.y] == nil then
            self.check_prewarning_list[tile.x.."__"..tile.y] = true;
            isHave = true
            tile:playPrewarningAnim( function ( )
                tile:executePreWarning()--执行操作
            end,function ()
                tile:removePrewarningIfNeed();--移除
                self:checkPrewarning()--递归查找
            end);
            break;
        end

    end
    if isHave == false then
        self:checkPrewarningEnd()
    end

end

function BattleLogic:checkPrewarningEnd( )
    self:checkEscape(function ()--逃跑

        self:checkNPC(function ( )--NPC检测
            -- body
            self:startCheckChaos() -- 检测npc
    
        end);
    end)
    
end



--[[
function BattleLogic:checkFixSkills( )
    -- local skill_card = self:newSkillCard(skill_id,hero_id)
    self.state = "fix_skill"--进入固定技能逻辑


    self:onFixSkillCheckEnd();
end

function BattleLogic:onFixSkillCheckEnd( )
    

    self:checkNPC(function ( )
        -- body
        self:startCheckChaos() --
    end);
end]]

function BattleLogic:checkNPC( on_npcend )
    self.state = "npc_checking"--进入npc自动攻击状态
    self.npc_list = {}
    for k,hero in pairs(self.heros) do
        if hero.isEnemy == self.flag and hero.isNPC then
            table.insert( self.npc_list,hero )
        end
    end

    --场外npc参与计算
    for k,v in pairs(self.outer_npc) do
        table.insert( self.npc_list,v )
    end
    

    --消除塔参与计算
    for k,v in pairs(self.block_team) do
        if v.isBlock == 3 then
            table.insert( self.npc_list,v )    
        end
        
    end

    self.npc_idx = 0;

    if #self.npc_list == 0 then
        self:checkNPCEnd(on_npcend);
    else
        self:checkNPCStep(on_npcend);
    end
end

function BattleLogic:checkNPCStep(on_npcend)
    self.npc_idx = self.npc_idx + 1;
    if self.npc_idx > #self.npc_list then
        self:checkNPCEnd(on_npcend)
    else
        --攻击
        local npc = self.npc_list[self.npc_idx];
        self:npcAction(npc,on_npcend);
    end
end

function BattleLogic:npcAction(npc,on_npcend)
    self:npcActionFixSkill(npc,on_npcend)
end


--NPC 固定技能
function BattleLogic:npcActionFixSkill(npc,on_npcend)
    -- body

    --skillcard

    local skillcard = npc:getNextFixSkillCard()

    if skillcard == nil then
        self:npcActionAttack( npc,on_npcend )
    else

        if skillcard:isEnable() then
            
            local sklaction = self:aiGetSkillBestTile(npc , skillcard )
            

            local onmovetoend = function ( )
                -- body
                table.insert(self.skill_cards, skillcard)
                self:sendToSelf(
                    {
                        bcmd = "release_skill",
                        x = sklaction.release.x,
                        y = sklaction.release.y,
                        sk_no = sklaction.release.sk_no
                    },--释放技能
                    function ()
                        --self:npcActionAttack( npc,on_npcend )
                        self:npcActionFixSkill(npc,on_npcend)
                    end,
                    skillcard.flag
                )
            end
            if sklaction.moveto == nil and sklaction.release ~= nil then
                onmovetoend();
            elseif sklaction.moveto ~= nil and sklaction.release ~= nil then
                self:sendToSelf({bcmd = "moveto", hero_id = npc.hero_id, x = sklaction.moveto.x, y = sklaction.moveto.y},onmovetoend,skillcard.flag);
            else
                self:npcActionAttack( npc,on_npcend )
            end

        else
            self:npcActionAttack( npc,on_npcend )
        end

        

    end

end

function BattleLogic:npcActionAttack( npc,on_npcend )
    
    -- body
    if npc:isAttackAble() then
        
        local attack_tiles = npc:getAttackRangeTiles();
        local isBreak = false;
        local attack_ables = {}
        for k,tile in pairs(attack_tiles) do
            if tile.current ~= nil and tile.current.isEnemy ~= npc.isEnemy then
                
                self:executeMsg( {bcmd = "attack", hero_id = npc.hero_id, tgt_id = tile.current.hero_id , from_ai = true , from_npc = true } ,function ()
                    self:npcActionMoving(npc,on_npcend)
                end)
                isBreak = true;
                break; 
            end
        end 
        if not isBreak then
            self:npcActionMoving(npc,on_npcend)
        end

    else
        self:npcActionMoving(npc,on_npcend)
    end
end

function BattleLogic:npcActionMoving( npc,on_npcend )
    if npc.isEnemy == false then --自己这边才需要检测移动， 敌人走AI
        if npc:isMoveAble() and not npc:isDead() then --可以移动
            local ttile = npc:getAIMoveTarget()
            if ttile == nil then
                self:checkNPCStep(on_npcend)--下一步    
            else
                self:executeMsg( {bcmd = "moveto", hero_id = npc.hero_id,  x = ttile.x, y = ttile.y , from_ai = true , from_npc = true } ,function ()
                    self:npcActionAttack(npc,on_npcend)--下一步 
                end)
            end
        else
            self:checkNPCStep(on_npcend)--下一步    
        end
    else
        self:checkNPCStep(on_npcend)--下一步
    end
    
end



function BattleLogic:checkNPCEnd(on_npcend )
    -- body
    on_npcend();

end

function BattleLogic:startCheckChaos( )
    -- body
    self.state = "chaos_checking"--进入混乱检测状态
    self.chaos_idx = 1;--重置混乱下标
    self:checkChaos();
end

function BattleLogic:onChaosCheckEnd()
    -- body
    
    if self.flag == true and self.isEnemyAI and self.isPVP == false then
        self.state = "enemy_ai" --进入操作状态
        self:waitStartAI(self.flag)
    elseif self.flag == false and self.isMyTeamAI and self.isPVP == false then
        self.state = "enemy_ai" --进入操作状态
        self:waitStartAI(self.flag)
    else
        self:onAICheckEnd();--ai检测结束，进入操作状态
    end
    --self:checkStageSummon();--检测刷怪
end

function BattleLogic:checkStageSummon(onend)
    --检测关卡刷怪

    if   #self.summon_list > 0 then
        self.state = "stage_summon" --招怪物状态

        local summon_heros = {}
        if self.isTuto then
            -- body if self.isTuto

            --local mround = self.round;

        else

            for k,sm in pairs(self.summon_list) do
                local smcfg = SummonConfig.instance():getCfgWithID(sm);
                if smcfg ~= nil then
                    local _sheros = self:doStageSummon(smcfg)
                    if _sheros ~= nil then
                        for k,_shero in pairs(_sheros) do
                            table.insert(summon_heros,  _shero)  
                        end
                        --table.insert(summon_heros,  _shero)    
                    end
                    
                end
            end
        end



        if self.onNewHeroAnimDelegate ~= nil then
            self.onNewHeroAnimDelegate(function()
                self:checkStageSummonEnd(onend);
            end,summon_heros)
        else
            self:addCallbackFunc(function()
                self:checkStageSummonEnd(onend);
            end)
        end
        

    else
        self:checkStageSummonEnd(onend);
    end
end

function BattleLogic:doStageSummon( smcfg )
    --local num = math.floor( (self.round - 0.5  )/2 ) - 1;
    local stage_num = self.round --self:getStageRound()

    if stage_num >= smcfg.start then --起始回合数
        if stage_num > smcfg.start and  smcfg.cd == 0 then
            return;
        end
        local tmp = 0;
        if smcfg.cd == 0 then
            
        else
            tmp = (stage_num - smcfg.start)%smcfg.cd;
        end
        

        if tmp == 0 then

            
            local pool = smcfg.pool ;
            local pools = {}
            if string.find(pool, "|") == nil then
                table.insert( pools,tonumber(pool) )
            else
                local arr_pool = string.split( pool, "|" );
                for plk,plv in pairs(arr_pool) do
                    table.insert( pools,tonumber(plv) )
                end
            end
            
            local summon_time = smcfg.count
            local summoned = {}
            for i=1,summon_time do
                local p = pools[BattleRand.randInt(1, #pools)];
                if p ~= nil then
                    local hero_data = NpcConfig.instance():getHeroDataWithId(p,self.NpcLv,self.vf,nil ,self.attr_rate );
                    
                    hero_data.isEnemy = true
                    if hero_data.ally == 1 then
                        hero_data.isEnemy = false
                    end

                    local initP = self:findNextInitPos(smcfg.pos,hero_data.isEnemy)
                    if initP ~= nil then
                        
                        hero_data.x = initP.x;
                        hero_data.y = initP.y;
                        table.insert(summoned,self:newHero(hero_data) )
                    end
                    
                end
            end
            return summoned

        end

    end
    return nil
end

function BattleLogic:findNextInitPos(cfg_id,isEnemy)
    local enable_pos = {}
    for posk,pos_cfg in pairs(InitPos) do
        if pos_cfg.id == cfg_id then
            local pos = pos_cfg.pos;
            for posk,posv in pairs(pos) do
                local p_arr = string.split(posv,'|')
                local cfgp = {}
                if isEnemy then
                    cfgp.x = self.GredX - 1 - tonumber(p_arr[1])
                else
                    cfgp.x = tonumber(p_arr[1])
                end
                cfgp.y = tonumber(p_arr[2])
                table.insert( enable_pos,cfgp )
            end
        end
    end

    for k,p in pairs(enable_pos) do
        local tile = self.tileManager:getTile(p.x,p.y);
        if tile:isStayAble() and tile.black_hole == nil then
            return p;
        end
    end
    
    
    --所有位置都不行
    for k,p in pairs(enable_pos) do
        --local tile = self.tileManager:getTile(p.x,p.y);
        --[[if tile:isStayAble() then
            return p;
        end]]
        local tgt_tile = self:getStayAbleTileWithXY(p.x,p.y);
        if tgt_tile ~= nil  and tgt_tile.black_hole == nil then
            return tgt_tile;
        end
    end
    return nil;

end


function BattleLogic:getStageRound( )
    local num = self.round --math.floor( (self.round   )/2 )  ;
    return num;
end

function BattleLogic:checkStageSummonEnd(onend)
    -- body
    onend();

    --[[
    if self.flag == true and self.isEnemyAI then
        self.state = "enemy_ai" --进入操作状态
        self:waitStartAI(self.flag)
        
    else
        self:onAICheckEnd();--ai检测结束，进入操作状态
    end
    ]]
    
end

--AI结束
function BattleLogic:onAICheckEnd()
    self.state = "playstate" --进入操作状态


    if self.onNewTurnAIDelegate ~= nil then
        self.onNewTurnAIDelegate()
    end

end

function BattleLogic:waitStartAI( flag ,rand_delegate )
    -- body
    if self.wait_lockui_delegate ~= nil then -- 避免AI与玩家操作并发
        coroutine.start(function ( )
            -- body
            coroutine.waitWhile(self.wait_lockui_delegate)
            self:startAI(flag ,rand_delegate);
            
        end,self.cor_transform);
    else
        self:startAI( flag ,rand_delegate )
    end
end

--AI是否在关闭队列
function BattleLogic:inAICloseList(_hero)
    -- body
    for k,hero in pairs(self.ai_close_list) do
        if hero.hero_id == _hero.hero_id then
            return true;
        end
    end
    return false;
end

function BattleLogic:findNextAIHero(flag)
    -- body
    local ai_hero_list = {}
    for k,hero in pairs(self.heros) do
        if flag == hero.isEnemy and not self:inAICloseList(hero) then
            table.insert(ai_hero_list , hero)
            --return hero;
        end
    end

    if #ai_hero_list > 0 then

        table.sort(ai_hero_list , function(hero_a , hero_b)
            
            local weight_a = hero_a:getAIOrder()
            local weight_b = hero_b:getAIOrder()

            if weight_b > weight_a then
                return true
            elseif weight_b == weight_a then
                return hero_b.hero_id > hero_a.hero_id
            end
            return false
        end)
        table.insert( self.ai_close_list ,  ai_hero_list[1] )
        return ai_hero_list[1]
    end
    --table.insert( self.ai_close_list ,  hero )
    return nil
end

function BattleLogic:startAI( flag ,rand_delegate )
    -- body
    
    if self.isTuto or self.stage1forcetuto then

        if #self.tuto_aicmds >= 1 then
            local aicmd = table.remove(self.tuto_aicmds, 1)
            self:sendToSelf(aicmd,
                function ()
                    self:startAI( flag ,rand_delegate )
                end,
                flag
            )
            return;
        end
        
    end

    local common_card = nil;
    local common_card_list = {}
    if #self.enemy_team > 0 then
        
        for k,skill_card in pairs(self.skill_cards) do
            if skill_card.isCom == true and not self:inAICommonCloseList(skill_card.no) and skill_card:isEnable() and skill_card:isAICheckEnable() then
                --common_card = skill_card;
                --break;
                table.insert(common_card_list,skill_card)
            end
        end
    end

    if (self.customer_ai_myteam ~= nil and self.flag == false) or (self.customer_ai_enemy and self.flag == true) then

        self:startAISkillList(flag ,rand_delegate )
    else

        if #common_card_list > 0 then

            table.sort(common_card_list , function(skill_card_a , skill_card_b)
                
                local weight_a = skill_card_a:getAIOrder()
                local weight_b = skill_card_b:getAIOrder()

                if weight_b > weight_a then
                    return true
                elseif weight_b == weight_a then
                    return skill_card_b.no > skill_card_a.no
                end
                return false
            end)

            common_card = common_card_list[1]
            
        end

        
        if common_card ~= nil then
            table.insert( self.ai_common_skill, common_card.no )
            self:releaseCommonSkill(common_card,flag ,rand_delegate);
        else
            self:startAISkillList(flag ,rand_delegate);
        end

    end

end

--[[
function BattleLogic:getAISkillCardWeight(skill_card)

end
]]


function BattleLogic:releaseCommonSkill(common_card, flag ,rand_delegate)
    --self.ai_common_skill

    local choose_tiles = common_card:getChooseTiles()
    --local isRelease = false;
    for k,tile in pairs(choose_tiles) do
        local enb = common_card:isReleaseTargetEnable(tile.x, tile.y)
        if enb then
            self:sendToSelf(
                {
                    bcmd = "release_skill",
                    x = tile.x,
                    y = tile.y,
                    sk_no = common_card.no
                },--释放技能
                function ()
                    self:startAI( flag ,rand_delegate )
                end,
                flag
            )
            return;
        end
    end

    self:startAISkillList(flag ,rand_delegate);
end

function BattleLogic:inAICommonCloseList(id)
    for k,v in pairs(self.ai_common_skill) do
        if v == id then
            return true;
        end
    end
    return false;
end

function BattleLogic:startSelectedSkills(selected_skills ,flag ,rand_delegate , onend)
    local skill_cards = self.skill_cards;
        
    local isAllEnd = false
    if #skill_cards == 0 then
        isAllEnd = true
    end
    for k,card in pairs(skill_cards) do
        local current_card = nil
        local needBreak = false;

        for tk,tv in pairs(selected_skills) do
            if card.cfg.id == tv then
                current_card = card;

                if not current_card.isCom and current_card:isEnable() then
                        
                    local card_tgt = current_card:getSkillReleaseTarget()
                    if card_tgt ~= nil then
                    
                        local sklaction = self:aiGetSkillBestTile(card_tgt , current_card )
                        local isRelease = self:execuseAIAction(sklaction,card_tgt,flag,function ()
                            --self:startAISkillList(flag ,rand_delegate )
                            self:startSelectedSkills(selected_skills ,flag ,rand_delegate , onend)
                        end)

                        if not isRelease then
                            --self:startAIHeroList(flag ,rand_delegate);
                            needBreak = false;
                        else
                            needBreak = true
                        end
                    else
                        --self:startAIHeroList(flag ,rand_delegate);
                        needBreak = false
                    end

                else
                    needBreak = false;
                end
                

                if needBreak then
                    break;
                end
            end
        end
        
        if needBreak then
            break;
        end
        if k == #skill_cards then
            isAllEnd = true
        end
    end

    if isAllEnd then
        onend()
        --self:startAIHeroList(flag ,rand_delegate);
    end

end


--先触发技能AI
function BattleLogic:startAISkillList(flag ,rand_delegate )

    --先查看教程技能
    if #self.tuto_draw > 0 and flag == false then

        --local sklaction = self:aiGetSkillBestTile(hero , next_card )

        --self.tuto_draw_index
        
        self:startSelectedSkills(self.tuto_draw  ,flag ,rand_delegate , function()
            self:startAIHeroList(flag ,rand_delegate);
        end)
        --[[
        local skill_cards = self.skill_cards;
        
        local isAllEnd = false
        if #skill_cards == 0 then
            isAllEnd = true
        end
        for k,card in pairs(skill_cards) do
            local current_card = nil
            local needBreak = false;

            for tk,tv in pairs(self.tuto_draw) do
                if card.cfg.id == tv then
                    current_card = card;

                    if current_card:isEnable() then
                            
                        local card_tgt = current_card:getSkillReleaseTarget()
                        if card_tgt ~= nil then
                        
                            local sklaction = self:aiGetSkillBestTile(card_tgt , current_card )
                            local isRelease = self:execuseAIAction(sklaction,card_tgt,flag,function ()
                                self:startAISkillList(flag ,rand_delegate )
                            end)

                            if not isRelease then
                                --self:startAIHeroList(flag ,rand_delegate);
                                needBreak = false;
                            else
                                needBreak = true
                            end
                        else
                            --self:startAIHeroList(flag ,rand_delegate);
                            needBreak = false
                        end

                    else
                        needBreak = false;
                    end
                    

                    if needBreak then
                        break;
                    end
                end
            end
            
            if needBreak then
                break;
            end
            if k == #skill_cards then
                isAllEnd = true
            end
        end

        if isAllEnd then

            self:startAIHeroList(flag ,rand_delegate);
        end
        ]]
        
    else
        self:startAIHeroList(flag ,rand_delegate);
    end
end

function BattleLogic:startAIHeroList( flag ,rand_delegate )
    -- body
    
    local hero = self:findNextAIHero(flag)
    
    if hero ~= nil then
        if #self.enemy_team == 0 then
            self:aiCheckMove(hero,flag ,rand_delegate)
        else
            self:startHeroAI(hero,flag,rand_delegate)
        end
        
    else
        --最后检测一次技能
        local tmp_cards = {}
        for k,v in pairs(self.skill_cards) do
            table.insert(tmp_cards,v.cfg.id)
        end
        self:startSelectedSkills(tmp_cards  ,flag ,rand_delegate , function()
            --self:startAIHeroList(flag ,rand_delegate);
            self:sendToSelf({bcmd = "roundend"} , nil , flag )--回合结束
        end)
        --self:onAICheckEnd();--AI结束
        
    end
end


--英雄ai
function BattleLogic:startHeroAI(hero,flag ,rand_delegate )

    
    --if hero.isEnemy then --敌人先判断往哪里跑

        local AIMoveToBuff = hero:getBuffWithType("AIMoveTo")
        
        if hero:isMoveAble() and AIMoveToBuff ~= nil then

            local to_tile = AIMoveToBuff.cfg.val_src
            local to_tile_arr = to_tile.split(to_tile,'|')
            local ttile = hero:findCloseTileWithTarget( self.tileManager:getTile(  tonumber(to_tile_arr[1]) , tonumber(to_tile_arr[2])));
            if ttile ~= nil then
                self:sendToSelf(
                {bcmd = "moveto", hero_id = hero.hero_id, x = ttile.x, y = ttile.y},--移动
                function ()
                    self:aiCheckSkill(hero,flag ,rand_delegate);
                end,flag)
            else
                self:aiCheckSkill(hero,flag ,rand_delegate);
            end
        else
            self:aiCheckSkill(hero,flag ,rand_delegate);
        end
    --else
        --self:aiCheckSkill(hero,flag ,rand_delegate);
    --end
    
end

--1.往最多含敌人的作用范围的格子放（例子：项羽插旗子，岳飞的绝云，飓风）
function BattleLogic:FindMaxWorkEnemyNum(_card,_x,_y)
    local targets=_card:getSkillTargets( _x,_y);
    local num=0;
    local _tile = nil

    --锐不可当 特判
    if _card.cfg.prefab == "20037" then
        local hero = _card:getSkillReleaseTarget()

        --50 40 30
        local min_dis = 999999
        local closed_tar = nil
        for i=1,#targets do
            --computeDistance(srcTile, desTile)
            local _tile=targets[i];
            if _tile.current ~= nil then
                local dis = self:computeDistance(hero:getMyTile(), _tile)
                if dis < min_dis then
                    min_dis = dis
                    closed_tar = _tile.current
                end
            end
        end
        --最近的目标
        if closed_tar ~= nil and closed_tar.isEnemy == hero.isEnemy then
            return 0
        end


    end
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy~=_card.isEnemy and self:isAITarObstacleEnable(_card,_tile.current) then
            num=num+1;
        end
    end
    return num;
end

--2.往最多含友方的作用范围的格子放（例子：凤临的大招）
function BattleLogic:FindMaxWorkAliyNum(_card,_x,_y)
    local targets=_card:getSkillTargets( _x,_y);
    local num=0;
    local _tile = nil
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy==_card.isEnemy then
            num=num+1;
        end
    end
    return num;
end

--ai3autoaim8.寻找最远的可释放格子
function BattleLogic:FindMaxDistanceTile(_card, _x, _y, maxdis)
    local targets=_card:getSkillTargets( _x,_y);
    local mhp = maxdis
    local difX = 0
    local difY = 0
    local dis = 0
    local _tile = nil
    for i=1,#targets do
        local _tile=targets[i];
        difX = _tile.x - _x;
        difY = _tile.y - _y;
        dis = difX * difX + difY * difY;
        if dis > mhp then
            mhp = dis
        end
    end
    return mhp
end

function BattleLogic:computeDistance(srcTile, desTile)
    local difX = desTile.x - srcTile.x;
    local difY = desTile.y - srcTile.y;
    local dis = difX * difX + difY * difY;
    return dis
end

--autoaim7.寻找最近的可释放格子
function BattleLogic:FindMinDistanceTile(_card, _x, _y, mindis)
    local targets=_card:getSkillTargets( _x,_y);
    local mhp = mindis
    local difX = 0
    local difY = 0
    local dis = 0
    local _tile = nil
    for i=1,#targets do
        local _tile=targets[i];
        difX = _tile.x - _x;
        difY = _tile.y - _y;
        dis = difX * difX + difY * difY;
        if dis < mhp then
            mhp = dis
        end
    end
    return mhp
end

--4.寻找血量最少的敌人
function BattleLogic:FindMinHpEnemy(_card,_x,_y,minHp)
    local mhp=minHp;
    local targets=_card:getSkillTargets( _x,_y);
    local _tile = nil
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy~=_card.isEnemy and _tile.current.hp<mhp and self:isAITarObstacleEnable(_card,_tile.current) then
            mhp=_tile.current.hp;
        end
    end
    return mhp;
end
--5.寻找血量最高的敌人
function BattleLogic:FindMaxHpEnemy(_card,_x,_y,maxHp)
    local mhp=maxHp;
    local targets=_card:getSkillTargets( _x,_y);
    local _tile = nil
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy~=_card.isEnemy and _tile.current.hp>mhp and self:isAITarObstacleEnable(_card,_tile.current) then
            mhp=_tile.current.hp;
        end
    end
    return mhp;
end
--6.寻找血量最少的友方
function BattleLogic:FindMinHpAliy(_card,_x,_y,minHp)
    local mhp=minHp;
    local targets=_card:getSkillTargets( _x,_y);
    local _tile = nil
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy==_card.isEnemy and _tile.current.hp<mhp then
            mhp=_tile.current.hp;
        end
    end
    return mhp;
end


--7.寻找血量最多的友方
function BattleLogic:FindMaxHpAliy(_card,_x,_y,maxhp)
    local mhp=maxhp;
    local targets=_card:getSkillTargets( _x,_y);
    local _tile = nil
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy==_card.isEnemy and _tile.current.hp>mhp then
            mhp=_tile.current.hp;
        end
    end
    return mhp;
end

--8.寻找debuff 最多的友方
function BattleLogic:FindMaxDebuffAliy(_card,_x,_y,max_debuff)
    local targets=_card:getSkillTargets( _x,_y);
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy==_card.isEnemy then
            local debuff_count = _tile.current:getDebuffCount()
            if debuff_count > 0 and debuff_count > max_debuff then
                max_debuff = debuff_count
            end
        end
    end
    return max_debuff
end

--11.寻找debuff 最多的敌人
function BattleLogic:FindMaxDebuffEnemy(_card,_x,_y,max_debuff)
    local targets=_card:getSkillTargets( _x,_y);
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy~=_card.isEnemy and self:isAITarObstacleEnable(_card,_tile.current) then
            local debuff_count = _tile.current:getDebuffCount()
            if  debuff_count > max_debuff then
                max_debuff = debuff_count
            end
        end
    end
    return max_debuff
end

--12 寻找攻击力最高的敌人
function BattleLogic:FindMaxAttackEnemy(_card,_x,_y,max_attack)
    local targets=_card:getSkillTargets( _x,_y);
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy~=_card.isEnemy and self:isAITarObstacleEnable(_card,_tile.current) then
            local attack_num = _tile.current:getAtk()
            if  attack_num > max_attack then
                max_attack = attack_num
            end
        end
    end
    return max_attack
end

--13防御最高的敌人
function BattleLogic:FindMaxDefEnemy(_card,_x,_y,max_def)
    local targets=_card:getSkillTargets( _x,_y);
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy~=_card.isEnemy and self:isAITarObstacleEnable(_card,_tile.current) then
            local def_num = _tile.current:getDef1()
            if  def_num > max_def then
                max_def = def_num
            end
        end
    end
    return max_def
end

--10.寻找buff 最多的敌人
function BattleLogic:FindMaxBuffEnemy(_card,_x,_y,max_buff)
    local targets=_card:getSkillTargets( _x,_y);
    for i=1,#targets do
        local _tile=targets[i];
        if _tile.current~=nil and _tile.current.isEnemy~=_card.isEnemy then
            local debuff_count = _tile.current:getBuffCount()
            if debuff_count > 0 and debuff_count > max_buff then
                max_buff = debuff_count
            end
        end
    end
    return max_buff
end

--autoAim10 随机选一个
function BattleLogic:FindRandomWorkTile(_card, _tiles)
    local targets=_card:getWorkTargets(_tiles)
    local length = #targets
    if length > 0 then
        local index = math.random(length)
        return targets[index]
    else
        return nil
    end
end

--autoAim3 选一个朝向敌人方向最近的格子
function BattleLogic:FindNearestTileToEnemyDir(_card, _x, _y, minDis, hero_x)
    local targets=_card:getSkillTargets( _x,_y);
    local mhp = minDis
    local difX = 0
    local difY = 0
    local dis = 0
    local _tile = nil
    local dirPara = 1
    --if not self.tileManager:ImP1() then
    if not _card.isEnemy then
        dirPara = -1
    end
    for i=1,#targets do
        _tile=targets[i];
        
        difX = _tile.x - _x;
        if difX * dirPara > 0 then
            difY = _tile.y - _y;
            dis = difX * difX + difY * difY;
            if dis < mhp then
                mhp = dis
            end
        end
    end
    return mhp
end


function BattleLogic:getAutoAimWithoutHero(card)
    local action = {}
    local choose_tiles = card:getChooseTiles()
    local autoAimType = card.autoAimType
    local isEnd = false
    if autoAimType == 9 then
        isEnd = true
    elseif autoAimType == 10 then
        local randtile = self:FindRandomWorkTile(card, choose_tiles)
        if randtile ~= nil then
            action.release = {sk_no = card.no, x = randtile.x, y = randtile.y}
            isEnd = true
        end
    end
    return action, isEnd
end

function BattleLogic:isAITarObstacleEnable(skill_card,tar)

    if skill_card.cfg.ai_block == 1 then

    else
        if tar.isObstacle and tar.blockBreak == 1 then
            --return false
        else
        end
    end

    return true
end

--[[
    @desc: ai最佳操作/技能自动瞄准
    --@hero:技能释放单位
	--@next_card:技能
    --@dontmove: 如果为nil或者false，检测自动瞄准
    @return:
]]
function BattleLogic:aiGetSkillBestTile( hero , next_card, dontmove )
    
    local action = {}
    
    
    local moveables = {};
    local org_tile = nil
    local org_tile_current = nil

    if next_card.isCom then
        table.insert(moveables,self.tileManager:getTile( 0 ,  0 ) )
    else

        
        if hero == nil then
            action =  self:getAutoAimWithoutHero(next_card)
            return action
        end
        local all_tiles = hero:getAttackableTiles();
        if hero:isMoveAble() and not dontmove then
            moveables = all_tiles.moveables;
        end
        org_tile = hero:getMyTile();
        --table.insert( moveables,org_tile )
        org_tile_current = org_tile.current
        table.insert( moveables,1 ,org_tile )
    end
    

    --AI类型
    --[[
        0.可以放就行
        1.往最多含敌人的作用范围的格子放（例子：项羽插旗子，岳飞的绝云，飓风）
        2.往最多含友方的作用范围的格子放（例子：凤临的大招）
        3.往离角色最远的方向放（例子：秦始皇大招）
        4.血最少的敌人
        5.血最多的敌人
        6.血最少的友军
    ]]

    --AutoAim类型
    --[[
        (*：逻辑在Ai类型中 ==>:使用的Ai逻辑)
        *0.能放就放 ==>0
        1.朝向敌人的方向
        *2.敌人最多的方向 ==>1
        3.最近的空格子向着敌人的方向
        *4.血最少的敌军 ==>4
        *5.包含敌人最多的区域 ==>1
        *6.血最少的友军 ==>6
        7.最近的可选目标
        *8.最远的可选目标 ==>3
        9.不需要自动瞄准
        10.范围内随机一个目标
    ]]
    local aiType=next_card.aiType;--ai类型
    local autoAimType = next_card.autoAimType
    local maxWorkEnemyNum=0;--最大的作用范围敌人数量
    local maxWorkAliyNum=0;--最大的作用范围友方数量
    local maxDistance=0;--最远的距离
    local maxHpEnemy=0;--血量最多的敌人
    local minHpEnemy=100000;--血量最少的敌人
    local minHpAliy=100000;--血量最少的友方
    
    local maxHpAliy=-100000;--血量最多的友方
    local maxBuffEnemy=0;--debuff最多的友方
    local maxBuffAlliy=0;--debuff最多的友方
    local maxDebuffAlliy=0;--debuff最多的友方
    local maxDebuffEnemy=-1;--debuff最多的敌人
    local maxAttackEnemy=-1;--攻击力最高的敌人
    local maxDefEnemy=-1;--防御力最高的敌人

    local minDistance = 100000; --最近的距离
    local tile_weight = 100000;--位置权重
    --local tile_weight_list = {};

    local ai_limit = next_card.cfg.ai_limit
    local check_times = 0;

    local sort_moveables = {}
    for _k,sort_tile in pairs(moveables) do
        table.insert(sort_moveables,sort_tile)
    end

    

    local move_pref = 0
    if hero ~= nil then
        move_pref = hero:getAIMovePref()
    end
    

    if move_pref ~= 0 then
        
        local foremostx_best = hero:getMyTeammostX()
        
        local enemy_x = hero:getEnemyMostX()
        
        --[[local tmp_move = 1
        if move_pref == 1 then
            tmp_move = 2
        else
            tmp_move = 1
        end
        ]]

        if hero.isEnemy then
            foremostx_best = foremostx_best + 1
            if foremostx_best <= enemy_x then
                foremostx_best = enemy_x + 2
            end
            enemy_x = enemy_x + 1
        else
            foremostx_best = foremostx_best - 1
            if foremostx_best >= enemy_x then
                foremostx_best = enemy_x - 2
            end
            enemy_x = enemy_x - 1
        end


        table.sort(sort_moveables,function(tile_a , tile_b)

            local tile_weight_a = tile_a.x
            local tile_weight_b = tile_b.x
            --向前冲
            if move_pref == 1 then
                return math.abs(  enemy_x - tile_weight_b ) > math.abs(  enemy_x - tile_weight_a )
            --向后退
            else
                return math.abs(  foremostx_best - tile_weight_b ) > math.abs(  foremostx_best - tile_weight_a )
            end

            --check_end_ai
        end)

    end


    local ai_tile_result = {} --测试结果,之后用于排序，选出最优解
    local isBreak = false;
    
    for _k,test_tile in pairs(sort_moveables) do
        local isTestEnable = true
        
        --黑洞不检测
        if test_tile.black_hole ~= nil then
            isTestEnable = false
        end


        if next_card.isCom ~= true then
            --自我增益的buff
            if next_card.cfg.w_target == 0 and next_card.cfg.select_rng == 0 then
                if test_tile.x ~= hero.x or test_tile.y ~= hero.y then
                    isTestEnable = false
                end
            end
        end

        if isTestEnable then
                
            if not dontmove and hero ~= nil then
                hero:testMove(test_tile.x,test_tile.y);--测试移动
            end

            if dontmove then
                local isEnd = false
                action,isEnd = self:getAutoAimWithoutHero(next_card)
                if isEnd then
                    return action
                end
            end
            local choose_tiles = next_card:getChooseTiles()


            for k,tile in pairs(choose_tiles) do
                check_times = check_times + 1;

                if ai_limit ~= nil and check_times > ai_limit then --避免ai 多次检测 优化性能
                    break;
                end
                --isReleaseTargetEnable
                local enb = next_card:isReleaseTargetEnable(tile.x, tile.y)
                if enb then

                    --1.往最多含敌人的作用范围的格子放（例子：项羽插旗子，岳飞的绝云，飓风）
                    if (aiType==1 and not dontmove) or (dontmove and (autoAimType == 5 or autoAimType == 2 or autoAimType == 1)) then
                        
                        local h=self:FindMaxWorkEnemyNum(next_card,tile.x, tile.y);
                        if h > 0 then
                            
                            local step_ai = {}
                            if org_tile ~= test_tile then
                                step_ai.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                step_ai.moveto = nil
                            end
                            step_ai.release = {sk_no = next_card.no , x = tile.x, y = tile.y } 

                            table.insert( ai_tile_result,  { 
                                rs_num = h , 
                                rs_card = next_card , 
                                rs_tile = { x = tile.x , y = tile.y } , 
                                rs_step = step_ai ,
                                rs_close_tile = sort_moveables[1]
                            })
                        end

                        --[[
                        local h=self:FindMaxWorkEnemyNum(next_card,tile.x, tile.y);
                        if  h>maxWorkEnemyNum then
                            maxWorkEnemyNum=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        
                        end
                        ]]
                    

                    --2.往最多含友方的作用范围的格子放（例子：凤临的大招）
                    elseif aiType==2 and not dontmove then
                        local h=self:FindMaxWorkAliyNum(next_card,tile.x, tile.y);
                        if  h>maxWorkAliyNum then
                            maxWorkAliyNum=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    --最远的可选目标
                    elseif (aiType == 3 and not dontmove) or (dontmove and autoAimType == 8) then
                        local d = self:computeDistance(org_tile, tile)
                        if d > maxDistance then
                            maxDistance = d
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    --4.血量最少的敌人
                    elseif (aiType==4 and not dontmove) or (dontmove and autoAimType == 4) then
                        local h=self:FindMinHpEnemy(next_card,tile.x, tile.y,minHpEnemy);
                        if  h~=minHpEnemy then
                            minHpEnemy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    
                    --5.血量最多的敌人
                    elseif aiType==5 and not dontmove then
                        local h = self:FindMaxHpEnemy(next_card,tile.x, tile.y,maxHpEnemy);
                        if  h~=maxHpEnemy then
                            maxHpEnemy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    
                    --6.血量最少的友方
                    elseif (aiType==6 and not dontmove) or (dontmove and autoAimType == 6) then
                        local h=self:FindMinHpAliy(next_card,tile.x, tile.y,minHpAliy);
                        if  h~=minHpAliy then
                            minHpAliy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                        --7.血量最多的友方
                    elseif (aiType==7 and not dontmove)then
                        local h=self:FindMaxHpAliy(next_card,tile.x, tile.y,maxHpAliy);
                        if  h~=maxHpAliy then
                            maxHpAliy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end 
                    --8.Debuff 最多的
                    elseif (aiType==8 and not dontmove)then
                        local h=self:FindMaxDebuffAliy(next_card,tile.x, tile.y,maxDebuffAlliy);
                        if  h~=maxDebuffAlliy then
                            maxDebuffAlliy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    --自身前方
                    elseif (aiType==9 and not dontmove) then
    
                        --tile_weight
                        local front = next_card:getSkillReleaseTarget()
                        local front_tile = {}
                        --
                        if front.isEnemy then
                            front_tile.x = test_tile.x - 10
                            front_tile.y = test_tile.y
                        else
                            front_tile.x = test_tile.x + 10
                            front_tile.y = test_tile.y
                        end
                        --front_tile.x = test_tile.x + 10
                        --front_tile.y = test_tile.y
                        local tw = self:computeDistance(front_tile,tile)
                        if tile_weight > tw then
                            tile_weight = tw
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    elseif (aiType==10 and not dontmove) then    
                        --FindMaxBuffEnemy
                        local h=self:FindMaxBuffEnemy(next_card,tile.x, tile.y,maxBuffEnemy);
                        if  h~=maxBuffEnemy then
                            maxBuffEnemy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    
                    elseif (aiType==11 and not dontmove) then
                        local h=self:FindMaxDebuffEnemy(next_card,tile.x, tile.y,maxDebuffEnemy);
                        if  h>maxDebuffEnemy then
                            maxDebuffEnemy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end

                        --攻击最高
                    elseif (aiType==12 and not dontmove) then
                        local h=self:FindMaxAttackEnemy(next_card,tile.x, tile.y,maxAttackEnemy);
                        if  h>maxAttackEnemy then
                            maxAttackEnemy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    --防御最高
                    elseif (aiType==13 and not dontmove) then
                        local h=self:FindMaxDefEnemy(next_card,tile.x, tile.y,maxDefEnemy);
                        if  h>maxDefEnemy then
                            maxDefEnemy=h;
                            if org_tile ~= test_tile then
                                action.moveto = {x = test_tile.x, y = test_tile.y }
                            else
                                action.moveto = nil
                            end
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end


                    --最近的朝向敌人的可选目标
                    elseif dontmove and autoAimType == 3 then
                        local iscontinue = false
                        --if self.tileManager:ImP1() then
                        if not next_card.isEnemy then

                            if tile.x > org_tile.x then
                                iscontinue = true
                            end
                        else
                            if tile.x < org_tile.x then
                                iscontinue = true
                            end
                        end

                        if iscontinue then
                            local d = self:computeDistance(org_tile, tile)
                            if d < minDistance then
                                minDistance = d
                                action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                            end
                        end
                    --最近的可选目标
                    elseif dontmove and autoAimType == 7 then
                        local d = self:computeDistance(org_tile, tile)
                        if d < minDistance then
                            minDistance = d
                            action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        end
                    --0.可以放就行
                    else
                        if org_tile ~= test_tile then
                            action.moveto = {x = test_tile.x, y = test_tile.y }
                        else
                            action.moveto = nil
                        end
                        action.release = {sk_no = next_card.no , x = tile.x, y = tile.y }
                        isBreak = true
                        --hero:resetMove(org_tile);--还原移动
                        break;
                    end

                    --hero:resetMove(org_tile);--还原移动

                end
            end
        end
        
        if isBreak then
            break;
        end
    end
    if not dontmove and hero ~= nil then
        hero:resetMove(org_tile,org_tile_current);--还原移动
    end


    
    --ai结果集不为空， 开始权重排序
    if #ai_tile_result > 0 then
        table.sort(ai_tile_result,function(rs_a,rs_b)

            local weight_a = self:getSkillResultAIWeight(rs_a,hero)
            local weight_b = self:getSkillResultAIWeight(rs_b,hero)
            if weight_a > weight_b then
                return true
            end
            return false

        end)
        --返回最优解
        return ai_tile_result[1].rs_step;
    end

    return action;

end

function BattleLogic:getSkillResultAIWeight(ai_result,hero)
    local weight = ai_result.rs_num*1000;


    --检测落点平A攻击
    if ai_result.rs_card.cfg.check_end_ai == 1 or  ai_result.rs_card.cfg.check_end_ai == 2 then
        --step_ai.release = {sk_no = next_card.no , x = tile.x, y = tile.y } 
        --rs_step
        if ai_result.rs_card.cfg.check_end_ai == 1 then
            
            local count = self:getEnemyCountWithTarTile(hero, { x = ai_result.rs_step.release.x , y = ai_result.rs_step.release.y } )
            if count > 0 then
                weight = weight + count*100
            end

        
        elseif ai_result.rs_card.cfg.check_end_ai == 2  then
            --rs_close_tile and hero:getHPPercent() > 50 and ai_result.rs_step.moveto ~= nil 
            local test_moveto = ai_result.rs_step.moveto
            if test_moveto == nil then
                test_moveto = hero:getMyTile()
            end
            local d = self:computeDistance(test_moveto ,  ai_result.rs_close_tile)
            weight = weight + 10 - d
            local count = self:getEnemyCountWithTarTile(hero, { x = test_moveto.x , y = test_moveto.y } )
            --血量较高才比较激进
            if count > 0 and hero:getHPPercent() > 50 then
                weight = weight + count*100
            end

            

        end

        --不需要走的权重
        if ai_result.rs_step.moveto == nil then
            weight = weight + 1
        end
        
        --[[if self:getEnemyCountWithTarTile(hero, { x = ai_result.rs_step.release.x , y = ai_result.rs_step.release.y } ) > 0 then
            weight = weight + 1
        end]]

    end

    return weight
end

function BattleLogic:getEnemyCountWithTarTile(hero,tar_tile)

    local tiles = {}
    local range_tiles = hero:getAttackRange()
    local count = 0
    for k,range_tile in pairs(range_tiles) do
        local tar = self.tileManager:getTile( tar_tile.x + range_tile.x , tar_tile.y + range_tile.y )
        if self.tileManager:isTileIllegal(tar) and tar.current ~= nil and tar.current.isEnemy ~= hero.isEnemy then
            count = count + 1
        end
    end
    return count
    --if not self.tileManager:isObstacleExsit(tgt_tile,_tgt) then

    --end
end


function BattleLogic:aiGetSkillBestReleaseTile(hero, next_card)
    local action = self:aiGetSkillBestTile(hero, next_card, true)
    if action.release ~= nil then
        local tile = self.tileManager:getTile(action.release.x, action.release.y)
        return tile
    end

    return nil
end

function BattleLogic:aiCheckSkill( hero,flag ,rand_delegate,noPA)
    local skill_cards = self.skill_cards;

    local next_card = nil;
    local isBreak = false;
    local order_card_list = {}
    for k,card in pairs(skill_cards) do
        local tgt = card:getOrgReleaseTarget();
        if tgt == hero then
            --next_card = card;
            --break;

            if card ~= nil and card:isEnable() and self:getCustomerAIHeroSkillOrder(hero.cfg_id, card:getAICfgID() ,hero.isEnemy) ~= -1 then

                table.insert(order_card_list , card )
        
            else
                --self:aiCheckAttack(hero,flag ,rand_delegate);
            end

        end
    end

    --local hero_commonskill = self:customer_ai

    
    

    local customerCommonSkills = self:getCustomerAICommonSkill(hero.cfg_id,hero.isEnemy)
    for cck,ccv in pairs(customerCommonSkills) do
        if ccv:isEnable() then
            table.insert(order_card_list,ccv)    
        end
        
    end
    


    local card_pa = self:getCustomerAIHeroSkillOrder(hero.cfg_id, -1000,hero.isEnemy)
    --有平A牌
    if card_pa ~= 0 and noPA == nil then
        table.insert(order_card_list,{ isPA = true , order = card_pa })    
    end

    --id -1000
    

    table.sort(order_card_list,function(skill_card_a , skill_card_b)
        
        local weight_a = 0;
        local weight_b = 0;
        --skill_card_a:getAIOrder()
        --skill_card_b:getAIOrder()


        --普通攻击卡
        if skill_card_a.isPA then
            weight_a = skill_card_a.order;
        else
            if skill_card_a.isCom then
                local customerAICfg = self:getCustmerHeroCfg(hero.cfg_id,hero.isEnemy)
    
                weight_a = self:getCustomerAICommonSkillOrder(hero.cfg_id,skill_card_a.cfg.id, hero.isEnemy)
                if customerAICfg.common_release_type == 2 then
                    weight_a = weight_a + 100000
                end
            else
                weight_a = skill_card_a:getAIOrder()
            end
        end

        if skill_card_b.isPA then
            weight_b = skill_card_b.order;
        else

            if skill_card_b.isCom then
                
                local customerAICfg = self:getCustmerHeroCfg(hero.cfg_id,hero.isEnemy)
                weight_b = self:getCustomerAICommonSkillOrder(hero.cfg_id,skill_card_b.cfg.id, hero.isEnemy)
                if customerAICfg.common_release_type == 2 then
                    weight_b =  weight_b + 100000
                end
            else
                weight_b = skill_card_b:getAIOrder()
            end
        end


        if weight_b > weight_a then
            return true
        elseif weight_b == weight_a then
            if skill_card_b.isPA == nil and skill_card_a.isPA == nil then
                return skill_card_b.no > skill_card_a.no
            end
        end
        return false
    end)


    for k,card in pairs(order_card_list) do
        next_card = card
        if next_card.isPA then
            isBreak = true
            self:aiCheckAttack( hero,flag ,rand_delegate , true) --检测平A后 回到技能
        elseif next_card.isCom then
            
            local sklaction = nil
            --这是给自己加
            if next_card.cfg.select_rng == 125 and next_card.cfg.work_rng == 153 then
                sklaction = {release = { x = hero.x , y = hero.y , sk_no = next_card.no }}
            else
                sklaction = self:aiGetSkillBestTile(nil , next_card )
                --移除moveto 指令
                sklaction.moveto = nil
            end
            
            --运行AI指令（封装）
            isBreak = self:execuseAIAction(sklaction,hero,flag,function ()
                self:aiCheckSkill( hero,flag ,rand_delegate)
            end)

        else
            local sklaction = self:aiGetSkillBestTile(hero , next_card )
            --运行AI指令（封装）
            isBreak = self:execuseAIAction(sklaction,hero,flag,function ()
                self:aiCheckSkill( hero,flag ,rand_delegate)
            end)
        end
        
        
        if isBreak then
            break;
        end
    end

    if isBreak == false then
        self:aiCheckAttack(hero,flag ,rand_delegate);
    end
    --可以释放 local targets = skill_card:isReleaseTargetEnable(tile.x, tile.y)

end

function BattleLogic:execuseAIAction(sklaction,hero,flag,onAIExecuEnd)
    local isRunning = false;
    local onmovetoend = function ( )
        -- body
        self:sendToSelf(
            {
                bcmd = "release_skill",
                x = sklaction.release.x,
                y = sklaction.release.y,
                sk_no = sklaction.release.sk_no
            },--释放技能
            function ()
                --self:aiCheckSkill( hero,flag ,rand_delegate)
                onAIExecuEnd()
            end,
            flag
        )
    end
    if sklaction.moveto == nil and sklaction.release ~= nil then
        onmovetoend();
        isRunning = true;
        --break;
    elseif sklaction.moveto ~= nil and sklaction.release ~= nil then
        self:sendToSelf({bcmd = "moveto", hero_id = hero.hero_id, x = sklaction.moveto.x, y = sklaction.moveto.y},onmovetoend,flag);
        isRunning = true;
        --break;
    else
        --self:aiCheckAttack(hero,flag ,rand_delegate);
    end
    return isRunning
end


function BattleLogic:aiCheckAttack( hero,flag ,rand_delegate , backtoskill)
    
    local enemy = hero:findAIAttackTarget();--找到可以攻击的目标
    
    if enemy == nil then
        --self:startAI( flag ,rand_delegate )
        if backtoskill then --回到检测技能
            self:aiCheckSkill( hero,flag ,rand_delegate , true) --不能移动
        else
            self:aiCheckMove(hero,flag ,rand_delegate)
        end
        
        return;
    end

    local _path = hero:findAttackTilePath(enemy:getMyTile(),nil ,nil , nil , function (aipath)
        --可以移动AI
        if hero:isMoveAble() then
            
            local end_pos = {x=hero.x,y=hero.y} --aipath[#aipath];
            if #aipath > 0 then
                end_pos = aipath[#aipath];
            end
            local end_weight = 0
            if enemy:isEnemyInRange({x=end_pos.x , y = end_pos.y}) then
                end_weight = end_weight - 100
            end
            --黑洞
            local end_pos_tile = self.tileManager:getTile(end_pos.x,end_pos.y)
            if end_pos_tile.cfg_id == 931 then
                end_weight = end_weight - 10000
            end

            --攻击移动位置权重
            local move_pref = hero:getAIMovePref()
            if hero.isEnemy == true then
                move_pref = move_pref*-1;
            end
            if move_pref ~= 0 then
                end_weight = end_weight + move_pref*end_pos.x
            end

            return -1*end_weight
        --不可以移动AI
        else
            if #aipath == 0 then
                return -1000
            else
                return 0;
            end
        end
    end)

    if _path == nil then--打不到
        self:startAI( flag ,rand_delegate )--打不到结束
    elseif #_path == 1 then --可以直接打到
        
        self:sendToSelf(
            {bcmd = "attack", hero_id = hero.hero_id, tgt_id = enemy.hero_id}, 
            function ()
                --self:startAI( flag ,rand_delegate )--打完结束
                --self:aiCheckAttack( hero,flag ,rand_delegate)--打完看能不能再打
                self:aiCheckSkill( hero,flag ,rand_delegate , true) --检测技能， 也许会有大招
        end,flag)
        
    else--移动后可以打到
        if not hero:isMoveAble() then
            self:aiCheckMove(hero,flag ,rand_delegate)
        else

            local move_tile = self.tileManager:getTile(_path[#_path - 1].x,_path[#_path - 1].y);

            if move_tile.black_hole ~= nil then
                self:aiCheckMove(hero,flag ,rand_delegate)

            else

                self:sendToSelf(
                    {bcmd = "moveto", hero_id = hero.hero_id, x = move_tile.x, y = move_tile.y},--移动
                    function ()
                        --[[]]
                        self:sendToSelf(
                            {bcmd = "attack", hero_id = hero.hero_id, tgt_id = enemy.hero_id}, --攻击
                            function ()
                                --self:startAI( flag ,rand_delegate )--打完结束
                                --self:aiCheckAttack( hero,flag ,rand_delegate)--打完看能不能再打
                                self:aiCheckSkill( hero,flag ,rand_delegate , true) --检测技能， 也许会有大招
                        end,flag)
                    end,flag
                )

            end

        end
    end
end

--AI移动
function BattleLogic:aiCheckMove(hero,flag ,rand_delegate )
    --ttile
    local ttile = hero:getAIMoveTarget()
    if ttile == nil then
        self:startAI( flag ,rand_delegate )
    else
        if hero:isMoveAble() and ttile.black_hole == nil then
            
            self:sendToSelf(
            {bcmd = "moveto", hero_id = hero.hero_id, x = ttile.x, y = ttile.y},--移动
            function ()
                self:startAI( flag ,rand_delegate )
            end,flag)
        else
            self:startAI( flag ,rand_delegate )
        end
    end
end

function BattleLogic:sendToSelf(msg,onend,flag)
    -- body

    --AI pvp 不需要控制
    if not self.isMyTeamAI then
        if self.onAIMsgDelegate ~= nil and self.onAIMsgDelegate(msg,onend,flag) then--如果是自动战斗
            return;
        end 
    end

    
    --下面是AI
    msg.from_ai = true;
    if self.wait_lockui_delegate ~= nil then -- 避免AI与玩家操作并发
        coroutine.start(function()
            -- body
            coroutine.waitWhile(self.wait_lockui_delegate)

            self:executeMsg(msg,onend)
            
        end,self.cor_transform);
    else
        self:executeMsg(msg,onend)
    end
    
end



--混乱检测
function BattleLogic:checkChaos( )
    
    local current_idx = 0;
    local next_hero = nil;
    for k, hero in pairs(self.heros) do
        if hero.isEnemy == self.flag and not hero:isDead() then
            --if hero:haveBuffWithType("Chaos") then
            if hero:isChaos() then
                current_idx = current_idx + 1;
                if current_idx >= self.chaos_idx then
                    next_hero = hero;
                    break;
                end
            end
        end
    end

    self.chaos_idx = self.chaos_idx + 1;

    if next_hero == nil then
        self:onChaosCheckEnd()
    else

        local action = BattleRand.randInt(1, 100)

        local rand_move = function ()
            local tiles = next_hero:getMoveAbleTiles()
            if #tiles == 0 then
                self:checkChaos();
            else
                --随机移动到某一个点
                next_hero:moveToTile(tiles[BattleRand.randInt(1, #tiles)], handler(self,self.checkChaos) )
            end
        end

        if action < 50  then --随机移动

            rand_move()--随机移动

        --elseif action == 2  then --打人
        else

            --next_hero:findAttackTilePath()
            local targets = {}
            for k, hero in pairs(self.heros) do
                if not hero:isDead() and hero.hero_id ~= next_hero.hero_id then
                    table.insert( targets,hero )
                end
            end

            if #targets > 0 then
                local rand_tgt = targets[BattleRand.randInt(1, #targets)];
                local _path = next_hero:findAttackTilePath(rand_tgt:getMyTile())

                if _path == nil then--打不到
                    rand_move()--随机移动
                elseif #_path == 1 then --可以直接打到
                    --print("attack team mate")
                    next_hero:attackTarget(rand_tgt, function ( )
                        -- body
                        --handler(self,self.checkChaos)
                        self:checkChaos();
                    end )
                else--移动后可以打到
                    local move_tile = self.tileManager:getTile(_path[#_path - 1].x,_path[#_path - 1].y);
                    next_hero:moveToTile(move_tile, function ( )
                        -- body
                        next_hero:attackTarget(rand_tgt, handler(self,self.checkChaos) )
                    end)
                end

            else
                rand_move()--随机移动
            end
        end

    end

end

function BattleLogic:clearSkillCards()
    -- body


    local cache_key = "my_team"

    local cache_team = (not self.flag);

    if not cache_team then
        cache_key = "enemy_team"
    end

    self.cache_skills[cache_key] = {};

    for k,skill_card in pairs(self.skill_cards) do
        if skill_card.isUT then
            table.insert( self.cache_skills[cache_key],skill_card )--把大招保存起来
        end
    end

    self.skill_cards = {}

    local old_key = "enemy_team"
    if not cache_team then
        old_key = "my_team"
    end


    EventDispatcher.instance():dispatchEvent("onClearSkillCards")

    

    if self.cache_skills[old_key] ~= nil and #self.cache_skills[old_key] ~= 0 then
        local cached = self.cache_skills[old_key]
        for k,cache in pairs(cached) do
            table.insert( self.skill_cards, cache )
        end
        self.cache_skills[old_key] = {} --清空
    end

    EventDispatcher.instance():dispatchEvent("onNewCards", self.skill_cards )


end

function BattleLogic:getNextBuffId()
    -- body
    self.buff_id = self.buff_id + 1
    return self.buff_id
end

--调试专用，调用则服务器验证失败
function BattleLogic:debugNewcard(skill_id)
    -- body

    if self.state == "playstate" then
        self:newSkillCards(1, skill_id)
    end
end

function BattleLogic:isULSkillExsitWithHero(hero_id)
    -- body
    for k,cache in pairs(self.cache_skills) do
        for _k,_sk in pairs(cache) do
            if _sk.isUT and _sk.hero_id == hero_id then
                return true;
            end
        end
    end

    for _k,_sk in pairs(self.skill_cards) do
        if _sk.isUT and _sk.hero_id == hero_id then
            return true;
        end
    end
    --self.skill_cards
    return false;
end

--君临卡
function BattleLogic:newUltSkill(skill_id,hero_id)
    if self.no_action ~= nil  then
        return
    end
    local hero = self:getHeroWithId(hero_id);
    local skill_card = self:newSkillCard(skill_id,hero_id)
    if hero == nil then
        return
    end
    if self.flag == hero.isEnemy then
        local cards = {};
        table.insert(cards, skill_card)
        table.insert(self.skill_cards, skill_card)
        EventDispatcher.instance():dispatchEvent("onNewCards", cards) 
    else
        local cache_key = "my_team"
        if not hero.isEnemy then
            cache_key = "enemy_team"
        end

        if self.cache_skills[cache_key] == nil then
            self.cache_skills[cache_key] = {};
        end
        table.insert( self.cache_skills[cache_key] , skill_card )
    end

    self:initBuffTargets({
        mself = self,
        tar = self
    })

    local GetSuperSkillAddBuffList = hero:getBuffListWithType("GetSuperSkillAddBuff")
    for k,GetSuperSkillAddBuffV in pairs(GetSuperSkillAddBuffList) do
        local bpms = {}
        bpms.releaser = self
        bpms.target = self
        hero:addBuffWithBuff(GetSuperSkillAddBuffV, bpms)
    end

    self:initBuffTargets(nil)

    --GetSuperSkillAddBuff


end


function BattleLogic:afterSummonEvent(releaser , summon)
    
    local onSummonAddBuff_buffs = releaser:getBuffListWithType("OnSummonAddBuff");--给召唤物加buff
    --
    for osbk,osbv in pairs(onSummonAddBuff_buffs) do
        
        local bpms = {}
        bpms.releaser = releaser
        bpms.target = summon
        releaser:addBuffWithBuff(osbv, bpms)
    end
    
end

function BattleLogic:getHeroCountWithFlag( )
    local num = 0 ;
    for k,v in pairs(self.heros) do
        if v.isEnemy == self.flag and not v.isNPC then
            num = num + 1
        end
    end
    return num;
end

--抽新卡
function BattleLogic:newSkillCards(card_num, skill_id , force_heroid)
    -- body

    --不抽卡
    if self.no_action ~= nil then
        return
    end
    local cards = {}

    -- SkillCard
    local count = card_num
    if card_num == nil then
        local end_num = 3;
        local hn = self:getHeroCountWithFlag();
        if hn >= 4 then
            end_num = 5
        elseif hn >= 3 then
            end_num = 4
        elseif hn >= 2 then
            end_num = 3
        elseif hn <= 1 then
            end_num = 2
        end
		
        --count = end_num --BattleRand.randInt(2, end_num)

        --[[if self.flag == false and self.tower_draw_card > 0 then
            end_num = end_num + self.tower_draw_card
        end]]
        --BonusDraw
	

        if self.flag == true then
            --if self.next_add_list.enemy.card ~= 0 then
                end_num = end_num + self.next_add_list.enemy.card + self.next_add_list.enemy.card_forever
                self.next_add_list.enemy.card = 0;
            --end
        else
            --if self.next_add_list.my_team.card ~= 0 then
                end_num = end_num + self.next_add_list.my_team.card + self.next_add_list.my_team.card_forever
                self.next_add_list.my_team.card = 0;
            --end
        end

        
        count = end_num --BattleRand.randInt(2, end_num)

    end
    

    if self.flag == false and self.tower_draw_card > 0 and card_num == nil then
        count = count + self.tower_draw_card
    end
    

    --local enableCounts = self:getEnableSkills()
    local run_times = 0
    for i = 1, count do
        
        run_times = run_times + 1;
        if run_times > 30 then
            break;
        end
        local cfg = nil;
        if skill_id == nil then

            
            --for _r=1,1 do
                cfg = self:getNextSkillCardCFG();
                --[[if not self:isCardList(cfg) then
                    
                    if cfg.hero_id ~= nil then
                        if self:getHeroWithId(cfg.hero_id) ~= nil then
                            break;
                        end
                    else
                        break;
                    end
                    --break;
                end]]
            --end
            

            
        else
            if force_heroid == nil then
                force_heroid = self:getHeroIdFromSkillID(skill_id)
            end
            cfg = {skill_id = skill_id , hero_id = force_heroid }--self:getNextSkillCardCFG();
        end
        if cfg == nil then
            break;
        end


        local skill_card = self:newSkillCard(cfg.skill_id,cfg.hero_id)
        --[[hero_id = hr.hero_id , skill_id = skv]]
        table.insert(cards, skill_card)

        table.insert(self.skill_cards, skill_card)
    end
    -- self.isUT
    EventDispatcher.instance():dispatchEvent("onNewCards", cards)
end


function BattleLogic:isCardList( cfg )
    for k,skill_card in pairs(self.skill_cards) do
        if skill_card.hero_id == cfg.hero_id and cfg.skill_id == skill_card.cfg.id then
            return true;
        end
    end
    return false;
end


function BattleLogic:getHeroIdFromSkillID( skillid )

    for k, hero in pairs(self.heros) do
        if hero.isEnemy == self.flag then
            local hero_skills = hero.skills
            for _k, _v in pairs(hero_skills) do
                --table.insert(tmp, {skillid = _v, target = hero.hero_id})
                if _v == skillid then
                    return hero.hero_id;
                end
            end
        end
    end
    return nil;
end

function BattleLogic:removeCardPool(cardpool,abandonpool)
    local needRestart = false;
    for k,v in pairs(cardpool) do
        if self:isCardList(v) or (v.hero_id ~= nil and self:getHeroWithId(v.hero_id) == nil ) then
            needRestart = true;
            table.remove(cardpool,k)
            table.insert(abandonpool,v)
            break;
        end
    end
    if needRestart then
        self:removeCardPool(cardpool,abandonpool)
    end
end

function BattleLogic:getPollList()
    --local polllist = nil;
    if self.flag then
        self:removeCardPool(self.card_pool.enemy_pool , self.card_pool_abandon.enemy_pool)
        if #self.card_pool.enemy_pool == 0 then
            for k,v in pairs(self.card_pool_abandon.enemy_pool ) do
                table.insert( self.card_pool.enemy_pool,v )
            end
            self.card_pool_abandon.enemy_pool = {};
        end
        
        self:removeCardPool(self.card_pool.enemy_pool , self.card_pool_abandon.enemy_pool)
        return self.card_pool.enemy_pool;
    else
        --self.card_pool.myteam_pool;
        self:removeCardPool(self.card_pool.myteam_pool , self.card_pool_abandon.myteam_pool)
        if #self.card_pool.myteam_pool == 0 then
            
            for k,v in pairs(self.card_pool_abandon.myteam_pool ) do
                table.insert( self.card_pool.myteam_pool,v )
            end
            self.card_pool_abandon.myteam_pool = {};
        end
        self:removeCardPool(self.card_pool.myteam_pool , self.card_pool_abandon.myteam_pool)
        return self.card_pool.myteam_pool
    end

    --self:isCardList(_cfg)
    --[[
    if #list == 0 then

        if self.flag then
            --table.insert( self.card_pool_abandon.enemy_pool,cfg )

        else
            for k,v in pairs(self.card_pool_abandon.myteam_pool ) do
                table.insert( list,v )
            end
        end
    end
    return list;]]
end

function BattleLogic:getNextSkillCardCFG()
    

    local list = self:getPollList();
    local _list = {};
    local key_map = {};
    local _iidx = 1
    for i=1,#list do
        local _cfg = list[i];
        if not self:isCardList(_cfg)  and (_cfg.hero_id == nil or self:getHeroWithId(_cfg.hero_id) ~= nil ) then
            table.insert(_list,_cfg)
            key_map["key_"..#_list] = i; 
        end
    end

    if #_list == 0 then
        return nil
    end

    
    local idx = nil --BattleRand.randInt(1,#_list);
    local cfg = nil --_list[idx];

    --self.tuto_draw
    if #self.tuto_draw > 0 then
        for ttk,_ttskillid in pairs(self.tuto_draw) do
            local need_break = false
            for _list_k,_list_v in pairs(_list) do
                if _ttskillid == _list_v.skill_id then
                    idx = _list_k
                    cfg = _list[idx]
                    need_break = true
                    break
                end 
            end
            if need_break then
                break
            end
        end    
    end


    --教程优先没有
    if idx == nil or cfg == nil then
        idx = BattleRand.randInt(1,#_list);
        cfg = _list[idx];
    end


    --_list
    table.remove( list, key_map["key_"..idx] )

    if cfg == nil then
        return nil;
    end

    if self.flag then
        table.insert( self.card_pool_abandon.enemy_pool,cfg )
    else
        table.insert( self.card_pool_abandon.myteam_pool,cfg )
    end
    return cfg;

end
--
function BattleLogic:newSkillCard(skillid,hero_id)
    -- body
    local _isEnemy = self.flag;
    local hr = self:getHeroWithId(hero_id)
    if hr ~= nil then
        _isEnemy = hr.isEnemy;
    end
    local skill_card =
            SkillCard:New(
            {
                id = skillid,
                isEnemy = _isEnemy,
                tileManager = self.tileManager,
                battleLogic = self,
                no = self.skill_no,
                hero_id = hero_id
            }
        )

    self.skill_no = self.skill_no + 1
    return skill_card;
end

function BattleLogic:getSkillCardWithNo(_no)
    -- body
    for k, scard in pairs(self.skill_cards) do
        if scard.no == _no then
            return scard
        end
    end
    return nil
end

function BattleLogic:playStatingAnim()
    -- body
    self:onStatingAnimEnd()
    --[[
    if self.stating_anim_delegate == nil then
        self:addCallbackFunc(handler(self, self.onStatingAnimEnd))
    else
        self.stating_anim_delegate(handler(self, self.onStatingAnimEnd)) --开始动画代理
    end
    ]]
end


function BattleLogic:initOuterHeros()

    --if self.outer_npc_str ~= nil and self.outer_npc_str ~= "" then
        --self.outer_npc
        --local arr_npcs = string.split( self.outer_npc_str  , '#' )
        for k,npcinfo in pairs(self.outer_npc_list) do
            --local npc_arr = string.split(str_npc,'|')

            local hero_data = NpcConfig.instance():getHeroDataWithId( npcinfo.id ,self.NpcLv,self.vf,nil ,self.attr_rate )
            hero_data.isEnemy = 2
            hero_data.x = npcinfo.x;
            hero_data.y = npcinfo.y;
            local bh = self:getHeroWithCfg( hero_data )
            --再左边的， 脸朝右
            if hero_data.x < 0 then
                bh.reverseDir = true --显示反向    
            end

            bh.isOuterNpc = true
            
            EventDispatcher.instance():dispatchEvent("onNewHero", {hero = bh}) 
            table.insert(self.outer_npc,bh)
        end 
    --end
end

function BattleLogic:onStatingAnimEnd() --开始动画播放结束
    --autoMoveCheck(onautocheckend,pre_state)


    --触发灯塔效果
    for k,hero in pairs(self.heros) do
        self.tileManager:onHeroEnterLightHouseTile(hero:getMyTile())
    end
    

    self:checkPassiveSkill(self.heros,
        function()
            -- body
            self:autoMoveCheck(function()
                self:onStartCheckPassaveEnd()
            end,self.state)
            --self:onStartCheckPassaveEnd()
        end
    )
end


function BattleLogic:onStartCheckPassaveEnd()
    for k,hero in pairs(self.heros) do
        for kb,buff in pairs(hero.buffs) do
            if buff.cfg.type == "GameStartSelfAddBuff" 
            or buff.cfg.type == "GameStartAllAllyAddBuff" 
            or buff.cfg.type == "GameStartAllEnemyAddBuff" then
                local attackpms = {releaser = hero, target = hero}
                hero:addBuffWithBuff(buff, attackpms)
            elseif buff.cfg.type == "InitUP" then
                hero:addMana(buff.cfg.val)
            end
        end
    end

    --self.tower_buffs


    if #self.tower_buffs > 0 then
        
        for tbk,tbv in pairs(self.tower_buffs) do
            local _buff_cfg = BuffConfig.instance():getCfgWithId(tonumber(tbv))
            if _buff_cfg.type == "BonusMP" then
                self.tower_addcost = self.tower_addcost + _buff_cfg.val
            elseif _buff_cfg.type == "BonusDraw" then
                self.tower_draw_card = self.tower_draw_card + _buff_cfg.val
            else
                
                for k,hero in pairs(self.heros) do

                    if not hero.isEnemy then
                        
                        hero:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = hero}, 1)

                    end

                end
            end

        end

    end

    if #self.enemy_buffs > 0 then

        for tbk,tbv in pairs(self.enemy_buffs) do
            local _buff_cfg = BuffConfig.instance():getCfgWithId(tonumber(tbv))
            for k,hero in pairs(self.heros) do

                if hero.isEnemy == true then
                    
                    hero:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = hero}, 1)

                end

            end
        end
    end

    --self.tower_addcost

    self:onEnterPlayState()
end

function BattleLogic:checkPassiveSkill( heros, onend , pre) --检查被动技能
    -- body

    for k, hero in pairs(heros) do
        local passive = hero.passive

        if passive ~= nil then
            for pk, skillid in pairs(passive) do
                if not hero:isDead() then
                    local skcfg = SkillConfig.instance():getConfigWithId(skillid)
                    local isOk = false

                    if pre == nil then
                        if skcfg.pre == nil then
                            isOk = true 
                        end
                    elseif pre == 1 then
                        if skcfg.pre == 1 then
                            isOk = true
                        end
                    end

                    if isOk then
                        local skillcard = self:newSkillCard(skillid,hero.hero_id)
                        skillcard.logic_skill = true
                        self:releaseSkill(skillcard, hero.x, hero.y) 
                    end
                end
            end
        end
    end
    if onend ~= nil then
        onend()
    end
end

function BattleLogic:onEnterPlayState() --开始玩的阶段
    
    self.state = "playstate"

    self:newRound()

    EventDispatcher.instance():dispatchEvent("onEnterPlayState", nil)
end

function BattleLogic:getHeroWithId(_hero_id)
    for k, hero in pairs(self.heros) do
        if hero.hero_id == _hero_id then
            return hero
        end
    end
    for k, hero in pairs(self.outer_npc) do
        if hero.hero_id == _hero_id then
            return hero
        end
    end
    if self.block_team ~= nil then
       
        for k, hero in pairs(self.block_team) do
            if hero.hero_id == _hero_id then
                return hero
            end
        end
    end
    --self.block_team

    return nil
end

function BattleLogic:getTerrainsWithID( _id )
    local tiles = self.tileManager.tiles
    local terrains = {}
    for k,_tile in pairs(tiles) do
        if _tile.terrain ~= nil and _tile.terrain.tcfg.id == _id then
            table.insert( terrains,_tile )
        end
    end
    return terrains;
end

function BattleLogic:removeTerrainsWithID( _id )
    -- body
    local tiles = self:getTerrainsWithID(_id)
    for k,_tile in pairs(tiles) do
        _tile:removeTerrain()
    end
end

function BattleLogic:getEnableSkills()
    -- body
    local tmp = {}
    for k, v in pairs(self.common_skills) do
        table.insert(tmp, {skillid = v, target = 0})
    end

    for k, hero in pairs(self.heros) do
        if not hero:isDead() and hero.isEnemy == self.flag then
            local hero_skills = hero.skills

            for _k, _v in pairs(hero_skills) do
                table.insert(tmp, {skillid = _v, target = hero.hero_id})
            end
        end
    end

    return tmp
end

function BattleLogic:addDeadHeros(hero)
    --[[
        self.dead_heros = {
        t1 = {},
        t2 = {}
    };
    ]]
    if hero.isEnemy == true then
        table.insert(self.dead_heros_all.t2,hero)
    else
        table.insert(self.dead_heros_all.t1,hero)
    end

    if hero.isStand == 1 or hero.isSummon or hero:isPhantom() then--幻象不记录死亡
        return;
    end

    if hero.isEnemy then
        self.oneTurnKill = self.oneTurnKill + 1
        if self.oneTurnKill > self.maxOTK then
            self.maxOTK = self.oneTurnKill
        end
        table.insert(self.dead_heros.t2,hero)
    else
        table.insert(self.dead_heros.t1,hero)
    end
end

--增加下回合费用
function BattleLogic:addNextCost(_flag,val)
    if val == nil then
        val = 1
    end
    if _flag == true then
        self.next_add_list.my_team.cost = self.next_add_list.my_team.cost + val
    else
        self.next_add_list.enemy.cost = self.next_add_list.enemy.cost + val
    end
    --self.next_add_cost = self.next_add_cost + 1
end
--增加下回合费用
function BattleLogic:addNextCostFoever(_flag,val)
    if val == nil then
        val = 1
    end
    if _flag == false then
        self.next_add_list.my_team.cost_forever = self.next_add_list.my_team.cost_forever + val
    else
        self.next_add_list.enemy.cost_forever = self.next_add_list.enemy.cost_forever + val
    end
    --self.next_add_cost = self.next_add_cost + 1
end

function BattleLogic:addNextCard(_flag,val)
    if val == nil then
        val = 1
    end
    if _flag == true then
        self.next_add_list.my_team.card = self.next_add_list.my_team.card + val
    else
        self.next_add_list.enemy.card = self.next_add_list.enemy.card + val
    end
    --card_forever
end
function BattleLogic:addNextCardFoever(_flag,val)
    if val == nil then
        val = 1
    end
    if _flag == false then
        self.next_add_list.my_team.card_forever = self.next_add_list.my_team.card_forever + val
    else
        self.next_add_list.enemy.card_forever = self.next_add_list.enemy.card_forever + val
    end
    --card_forever
end

function BattleLogic:checkHeroDeadSwitchTile(_hero)
    
    if self.switchTile ~= nil and _hero.cfg_id ~= nil and self.switchTile["hero_".._hero.cfg_id] ~= nil then
        local switch_list = self.switchTile["hero_".._hero.cfg_id];
        for k,switch_tile in pairs(switch_list) do
            local tile = self.tileManager.tiles[switch_tile.k] --switch_tile.k
            if tile ~= nil then
                tile:setTileInfo(switch_tile.v) --转换地形
            end
        end
    end

end

function BattleLogic:onHeroDead(hero)
    -- body
    self:addDeadHeros(hero)

    self:checkHeroDeadSwitchTile(hero)

    if hero:haveBuffWithType("AddEnemyCost")then
        self:addNextCost(hero.isEnemy)
    end

    if hero:haveBuffWithType("AddEnemyCard")then
        self:addNextCard(hero.isEnemy)
    end 

    --end

    for k, _hero in pairs(self.heros) do
        if _hero.isEnemy == hero.isEnemy then
            _hero:onTeamMateDie(hero)
        else
            _hero:onEnemyMateDie(hero)
        end
    end

    while true do
        local isBreak = true;
        for k,v in pairs(self.cache_skills) do --移除技能卡
            for _k,_v in pairs(v) do
                if _v.hero_id == hero.hero_id then
                    table.remove( v,_k )
                    isBreak = false;
                    break;
                end
            end
        end
        if isBreak then
            break;
        end
    end



    --移除技能卡组
    local _removecards = {}
    for k,skill_card in pairs(self.skill_cards) do

        if skill_card.hero_id == hero.hero_id then
            --table.remove( v,_k )
            table.insert( _removecards,skill_card.no )
            --[[EventDispatcher.instance():dispatchEvent("onSkillCardReleased", {no = skill_card.no}) --技能释放消息
            break;]]
        end
    end
    for k,v in pairs(_removecards) do
        self:removeSkillCardWithNo(v);
    end


    -- 移除队列
    self:removeHeroFromList(hero)
    --[[
    for k,hv in pairs(self.heros) do
        if hv.hero_id == hero.hero_id then
            table.remove( self.heros,k )
            break;
        end
    end

    for k,hv in pairs(self.enemy_team) do
        if hv.hero_id == hero.hero_id then
            table.remove( self.enemy_team,k )
            break;
        end
    end

    for k,hv in pairs(self.my_team) do
        if hv.hero_id == hero.hero_id then
            table.remove( self.my_team,k )
            break;
        end
    end
    ]]
    --AfterSpecAllyAllDeadSelfAddBuff
    for k,hv in pairs(self.heros) do
        if hv.isEnemy == hero.isEnemy then
            local buff = hv:getBuffWithType("AfterSpecAllyAllDeadSelfAddBuff");
            --cfg_id
            if buff ~= nil and buff.cfg.val2 == hero.cfg_id and not self:isNpcExsitWithCFG(hero.isEnemy,hero.cfg_id) then
                local attackpms = {releaser = hv, target = hv}
                hv:addBuffWithBuff(buff, attackpms)
            end

        end
    end
    
    --[[]]
    local dead_buff = hero:getBuffWithType("BeforeDeadSelfAddBuff");
    if dead_buff ~= nil then
        local attackpms = {releaser = hero, target = hero}
        hero:addBuffWithBuff(dead_buff, attackpms)
    end


    --[[local add_buff = BuffConfig.instance():getCfgWithId(dead_buff.cfg.val)
    local dk_cfg = {buff_cfg = add_buff , dhero = hero , x = hero.x , y = hero.y  } 
    --table.insert( self.dead_skills,dk_cfg)
    self:newBoomSkill(dk_cfg)]]


    
    local bb = hero:getBuffWithType("Boom8")
    if bb ~= nil then
        local dk_cfg = {buff_cfg = bb.cfg, dhero = hero , x = hero.x , y = hero.y  } 
        self:newBoomSkill(dk_cfg)
    end
    
    local bb8 = hero:getBuffWithType("Boom8All")
    if bb8 ~= nil then
        local dk_cfg = {buff_cfg = bb8.cfg, dhero = hero , x = hero.x , y = hero.y  } 
        self:newBoomSkill(dk_cfg)
    end

    --炸横着一行， 竖着一行
    local bb_line = hero:getBuffWithType("BoomLine");
    if bb_line ~= nil then
        local dk_cfg = {buff_cfg = bb_line.cfg, dhero = hero , x = hero.x , y = hero.y  } 
        self:newBoomSkill(dk_cfg)
    end

    local dd_summon = hero:getBuffWithType("DeadSummon")
    if dd_summon ~= nil then
        local val = dd_summon.cfg.val
        
        local dd_cfg = {buff_cfg = dd_summon.cfg , dhero = hero , x = hero.x , y = hero.y}
        
        local tmp_tiles = self:getStayAbleEightWithXY(hero.x , hero.y)

        if #tmp_tiles <= val then
            dd_cfg.targets = tmp_tiles
        else

            local _targets = {}

            for i=1,val do
                local rnd = BattleRand.randInt(1,#tmp_tiles)
                local _tgt = tmp_tiles[rnd]

                table.insert(_targets,_tgt)
                table.remove(tmp_tiles,rnd)
            end
            dd_cfg.targets = _targets
        end
        self:newDeadSkill(dd_cfg)
        --[[
        local _newheros = {}
        for i=1,#dd_cfg.targets do
            local _tile = dd_cfg.targets[i];
            local hero_data = NpcConfig.instance():getHeroDataWithId( dd_summon.cfg.val2 ,self.NpcLv,self.vf,nil ,self.attr_rate );
            hero_data.isEnemy = hero.isEnemy
            hero_data.x = _tile.x;
            hero_data.y = _tile.y;
            table.insert( _newheros , self:newHero(hero_data) );

        end
        
        EventDispatcher.instance():dispatchEvent("PlayDeadSummonAnim", {pos = {x = hero.x , y = hero.y  } , newheros = _newheros  })
        ]]
        
        
    end


    EventDispatcher.instance():dispatchEvent("onHeroDead", {hero = hero}) --角色死亡
end

--重新回到队列
function BattleLogic:reliveHeroToList(hero)
    table.insert(self.heros,hero)
    if hero.isEnemy == true then
        table.insert(self.enemy_team,hero)
    end
    if hero.isEnemy == false then
        table.insert(self.my_team,hero)
    end
end

--移除队列
function BattleLogic:removeHeroFromList(hero )
    
    -- 移除队列
    for k,hv in pairs(self.heros) do
        if hv.hero_id == hero.hero_id then
            table.remove( self.heros,k )
            break;
        end
    end

    for k,hv in pairs(self.enemy_team) do
        if hv.hero_id == hero.hero_id then
            table.remove( self.enemy_team,k )
            break;
        end
    end

    for k,hv in pairs(self.my_team) do
        if hv.hero_id == hero.hero_id then
            table.remove( self.my_team,k )
            break;
        end
    end
end

function BattleLogic:getStayAbleEightWithXY(x,y)
    local tiles = {}

    for i=-1,1 do
        for j=-1,1 do
            if i ~= 0 or j ~= 0 then

                local ttile = self.tileManager:getTile(x + i , y + j)
                if ttile ~= nil and ttile:isStayAble() then

                    table.insert(tiles,ttile)

                end

            end
        end
    end
    return tiles;
end

function BattleLogic:isNpcExsitWithCFG( isEnemy, cfg_id )
    for k,hero in pairs(self.heros) do
        if hero.isEnemy == isEnemy and hero.isNPC and hero.cfg_id == cfg_id then
            return true;
        end
    end
    return false
end

function BattleLogic:newBoomSkill(dk_cfg)
    table.insert( self.dead_skills,dk_cfg)
end
function BattleLogic:newDeadSkill(dk_cfg)
    table.insert( self.dead_skills,dk_cfg)
end

function BattleLogic:getReformationInfo(_flag)
    -- body
    local info = {}
    for k,hero in pairs(self.heros) do
        if hero.isEnemy == _flag then
            table.insert( info,{id = hero.hero_id , x = hero.x , y = hero.y } )
        end
    end
    return info;
end

function BattleLogic:changeHeroTile( hero , totile )
    -- body
    local current = hero:getMyTile()
    current:setCurrent(nil,true)

    totile.current = hero
    hero:resetXY(totile.x,totile.y,true);
    if hero.view ~= nil then
        hero.view:moveToTile(current,totile)
    end
end

function BattleLogic:switchHeroTile( hero_a , hero_b )
    -- body
    if hero_a.isEnemy ~= hero_b.isEnemy then
        return;
    end
    
    local current_a = hero_a:getMyTile()
    current_a:setCurrent(nil,true)

    local current_b = hero_b:getMyTile()
    current_b:setCurrent(nil,true)

    current_b.current = hero_a;
    current_a.current = hero_b;

    hero_b:resetXY(current_a.x,current_a.y,true);
    hero_a:resetXY(current_b.x,current_b.y,true);

    if hero_b.view ~= nil then --客户端移动
        hero_a.view:moveToTile(current_a, current_b)
        hero_b.view:moveToTile(current_b, current_a)
    end
    

end

function BattleLogic:isTileInReformationList( flag , tile)

    local _reflist = self.tileManager:getReformationTilesWithFlag(flag)

    for k, ref_tile in pairs(_reflist) do
        if tile.x == ref_tile.x and tile.y == ref_tile.y then
            return true
        end
    end

    return false
    --[[

    if flag then
        if tile.x >= 6 then
            return true;
        end
    else
        if tile.x <= 2 then
            return true;
        end
    end
    return false;
    ]]
end

function BattleLogic:addTutoMana()
    if self.stage1forcetuto then
        local bhero = self:getHeroWithId(1)
        bhero:addMana(500)
    end
end

function BattleLogic:addTutoCards( )
    if self.stage1forcetuto then
        self:newSkillCards(1, 10005)
        self:newSkillCards(1, 20046)
    end
end

function BattleLogic:addTutoHeros( )
    if self.stage1forcetuto then
        
        local arr = {
            {x = 8, y = 0, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 72},
            {x = 8, y = 4, skills = {}, passive = {}, avatarid = 30001, attr = 1 ,hp = 72}
        }
        for k,hero_data in pairs(arr) do
            hero_data.isEnemy = true;
            self:newHero(hero_data);
        end
        
    end
end

function BattleLogic:getBattleResult( )
    local rs = {};
    if self:isWin() or self.isTuto then
        if self.isP1 then
            rs.Winner = self.p1;
            rs.Loser = self.p2;
        else
            rs.Winner = self.p2;
            rs.Loser = self.p1;
        end
    elseif self:isLose() then
        if self.isP1 then
            rs.Winner = self.p2;
            rs.Loser = self.p1;
        else
            rs.Winner = self.p1;
            rs.Loser = self.p2;
        end
    end
    rs.is_boss = self.isBoss
    rs.boss_reduce_hp = self.boss_reduce_hp
    if self.isBoss and math.abs(rs.boss_reduce_hp) > self.boss_hero:getMaxHP()  then
        rs.boss_reduce_hp = -1*self.boss_hero:getMaxHP()
    end

    rs.dps={}
    for k, hero in pairs(self.my_team) do
        if not hero.isSummon then
            local dpsItem={}
            dpsItem.UnitID=hero.sid;
            dpsItem.DmgMake=hero.dps;
            table.insert( rs.dps, dpsItem )
        end
    end
    table.sort(rs.dps , function(a , b)
        return a.DmgMake > b.DmgMake
    end) 
    --[[
    for key, value in pairs(rs.dps) do  
        --print_r()
        print(value.UnitID.." DPS:"..value.DmgMake); 
    end ]]

    rs.surrender = self.surrender;--投降的人

    rs.heros_info = {p1 = {} , p2 = {}}
    rs.round = self.round;
    for k, hero in pairs(self.heros) do
        --rs.hp_heros
        if hero.isEnemy then
            if not hero.isSummon and not hero.isMirror  then
                table.insert(rs.heros_info.p2 , { sid = hero.sid , hppct = hero:getTowerHpPercent() , uppct =  hero:getTowerUpPercent() , ut = hero:haveUTSkill() } )
            end
        else
            if not hero.isSummon and not hero.isMirror   then
                table.insert(rs.heros_info.p1 , { sid = hero.sid , hppct = hero:getTowerHpPercent() , uppct =  hero:getTowerUpPercent() , ut = hero:haveUTSkill() } )
            end
        end
    end

    --[[if GlobalBattleType == BattleType.Tower then
        rs.alive_heros = {}
        rs.tower_dead = {}
        for k, hero in ipairs(self.my_team) do
            if not hero.isSummon then
                if self:isLose() or hero:isDead() then
                    table.insert(rs.tower_dead, hero.sid)
                else
                    local herodata = {
                        sid = hero.sid,
                        hppct = hero:getTowerHpPercent(),
                        uppct = hero:getTowerUpPercent()
                    }
                    table.insert(rs.alive_heros, herodata)
                end
            end
        end
     end]]


    rs.dead_heros = {p1 = {} , p2 = {}}

    for k,team in pairs(self.dead_heros) do
        --[[if k == "p1" then
            for tk,tv in pairs(team) do
                table.insert( rs.dead_heros.p1, tv.sid  )
            end
        else

            for tk,tv in pairs(team) do
                table.insert( rs.dead_heros.p2, tv.sid  )
            end
        end]]
        for tk,tv in pairs(team) do
            if tv.isEnemy then
                if not tv.isSummon then
                    table.insert( rs.dead_heros.p2, tv.sid  )
                end
            else
                if not tv.isSummon then
                    table.insert( rs.dead_heros.p1, tv.sid  )
                    local dpsItem={}
                    dpsItem.UnitID=tv.sid;
                    dpsItem.DmgMake=tv.dps;
                    table.insert( rs.dps, dpsItem )
                end
            end
            
        end
    end

    if self:isWin() then
        rs.state = "win"
    end
    if self:isLose() then
        rs.state = "lose"
    end
    if self:isDrawGame() then
        rs.state = "draw"
    end

    --self.dead_heros
    rs.running_msgs = self.running_msgs;--步骤上传
    if self.isTuto then
        rs.cond1 = true
    elseif self.isPVP then
        rs.cond1 = false
    else
        rs.cond1 = self:checkWinCond(self.cond);
    end
    
    --[[if rs.cond1 then
        print("rs.cond: true")
    else
        print("rs.cond: false");
    end]]

    rs.p1_teaminfo = self.p1_teaminfo;--保存编队信息， 用于异步pvp 保存

    --[[
        self.cache_skills[old_key]
    ]]
    rs.round_skill = self.maxOTS
    rs.round_killed = self.maxOTK
    rs.single_role = self.heroAttrs

    return rs;
end



function BattleLogic:getWinCondMoveTile( )
    local wc = StageCondConfig.instance():getCfgWithID(self.win_cond)
    if wc.type == 4 then --移动到哪一点
        if self.win_cond_pos ~= nil then
            return self.win_cond_pos;
        else

            local arr = nil--self.cond_arr
            if arr == nil then
                arr = string.split( wc.cneed , '|' )
                --self.cond_arr = arr;
            end
            self.win_cond_pos = {x = tonumber( arr[2] ) , y =  tonumber( arr[3] ) }
            return self.win_cond_pos;
        end
    else
        return nil;
    end
end

function BattleLogic:checkLoseCond(cond)
    if cond == nil then
        return false
    end

    local lc = StageCondConfig.instance():getCfgWithID(cond)

    --A|B 死亡
    if lc.type == 101 then
        local cneed = lc.cneed
        local arr = string.split( cneed , '|' )
        local symbol = arr[1]
        local cfgs = string.split( arr[2] , '&' )
        local num = 0
        for k,_hero in pairs( self.dead_heros.t1 ) do
            for _k,v in pairs(cfgs) do
                if tonumber(v) == _hero.cfg_id then
                    num = num + 1
                end
            end
        end

        return self:compareCondNum(symbol , num , arr[3]  )
    elseif lc.type == 102 then
        local cneed = lc.cneed
        local arr = string.split( cneed , '|' )
        local symbol = arr[1]
        local cfgs = string.split( arr[2] , '*' )
        local num = 0
        local isAllIn = true
        for _k,v in pairs(cfgs) do
            local isIn = false
            for k,_hero in pairs( self.dead_heros.t1 ) do
                
                if tonumber(v) ~= _hero.cfg_id then
                    isIn = true
                end
            end
            if isIn == false then
                isAllIn = false
            end
        end
        if isAllIn then
            num = num + 1
        end
        
        return self:compareCondNum(symbol , num , arr[3]  )
    elseif lc.type == 103 then --指定N个角色死亡
        local cneed = lc.cneed
        local arr = string.split( cneed , '|' )
        local symbol = arr[1]
        local num = 0
        for k,v in pairs(self.dead_heros.t1) do
            if v.cfg_id < 20000 and v.isMirror ~= true and v.isObstacle ~= true then
                num = num + 1
            end
        end
        return self:compareCondNum(symbol , num , arr[2]  )
    elseif lc.type == 104 then --指定角色血了少于XX
        local cneed = lc.cneed
        local arr = string.split( cneed , '|' )
        local symbol = arr[1]
        local _hp = tonumber(arr[3])
        if _hp == 100 then --100 不识别
            return false
        end

        local hero = self:getMyHeroWithCfgId(tonumber(arr[2]))
        if hero == nil then
            return false
        end

        if hero:isDead() then
            return true
        end
        
        local _tgtpct = hero:getHPPercent()

        return self:compareCondNum(symbol , _tgtpct , _hp )
    elseif lc.type == 105 then --到达指定位置的敌人
        local cneed = lc.cneed
        local arr = string.split( cneed , '|' )
        local symbol = arr[1]

        local num = 0 

        for k,v in pairs(self.missing_heros) do
            if v.isEnemy then
                num = num + 1
            end
        end

        return self:compareCondNum(symbol , num , arr[2]  )
    elseif lc.type == 106 then

        local cneed = tonumber(lc.cneed)
        for k,v in pairs(self.missing_heros) do
            if cneed == v.cfg_id then
                return true
            end
        end

        return false
    end
    return false
end

function BattleLogic:getMyHeroWithCfgId(_cfgid)
    for k,v in pairs(self.heros) do
        if v.cfg_id == _cfgid then
            return v
        end
    end

    for k,v in pairs(self.dead_heros.t1) do
        if v.cfg_id == _cfgid then
            return v
        end
    end

    return nil

end

function BattleLogic:checkWinCond(cond)
    -- body
    if cond ~= nil then
        local wc = StageCondConfig.instance():getCfgWithID(cond)
        if wc.type == 0 then
            
            local checkTeam = self.enemy_team
            if not self.isP1 then
                checkTeam = self.my_team
            end

            for k, hero in pairs(checkTeam) do
                if hero.isStand ~= 1 and not hero:isDead() and hero.isObstacle ~= true then
                    return false
                end
            end
            return true
        elseif wc.type == 1 then --至少擊敗一名敌人
            local num = #self.dead_heros.t2;
            return self:checkCondNum( num , wc.cneed)
        elseif wc.type == 30 then --至少擊敗一名敌人 包括召唤物 幻象
            local num = #self.dead_heros_all.t2;
            return self:checkCondNum( num , wc.cneed)

        elseif wc.type == 2 then --击败指定敌人
            
            for k,team in pairs(self.dead_heros) do 
                for tk,tv in pairs(team) do
                    if tv.isEnemy then
                        if self:checkCondNum(tv.cfg_id ,wc.cneed ) then
                            return true;
                        end
                    end
                    
                end
            end
            return false;

        elseif wc.type == 3 then--坚守N回合
            local num = math.floor( (self.round - 0.5  )/2 ) - 1;
            return self:checkCondNum( num , wc.cneed)
        elseif wc.type == 4 then --移动到某一点

            for k,hero in pairs(self.heros) do
                if not hero.isEnemy and hero.summonParent == nil then --不能是召唤物
                    if self:checkCondNum({x=hero.x,y=hero.y} ,wc.cneed ) then
                        return true;
                    end
                end
            end
        elseif wc.type == 5 then --在多少回合内通关
            local num = math.ceil( self.round/2 ) --math.floor( (self.round - 0.5  )/2 ) - 1;
            return self:checkCondNum( num , wc.cneed)
        elseif wc.type == 6 then
            local num = 0
            for k,v in pairs(self.dead_heros.t1) do
                if v.cfg_id < 20000 and v.isMirror ~= true and v.isObstacle ~= true then
                    num = num + 1
                end
            end
            --local num = #self.dead_heros.t1;
            return self:checkCondNum( num , wc.cneed)

        elseif wc.type == 21 then --击杀指定目标多少个

            local cneed = string.split(wc.cneed,'|')

            local cfg_id = tonumber(cneed[2]);

            local num = 0
            for k,v in pairs(self.dead_heros.t2) do
                if v.cfg_id == cfg_id then
                    num = num + 1
                end
            end

            return self:compareCondNum(cneed[1],num,cneed[3])

        elseif wc.type == 22 then --击杀A或者B

            local cneed = string.split(wc.cneed,'|')

            local cfg_id_pms = string.split(cneed[2],'&');

            local cfg_arr = {}

            for k,v in pairs(cfg_id_pms) do
                table.insert(cfg_arr , tonumber(v))
            end

            local num = 0
            for k,v in pairs(self.dead_heros.t2) do
                for __k,__v in pairs(cfg_arr) do
                    if __v == v.cfg_id then
                        num = num + 1
                    end
                end
                
            end

            return self:compareCondNum(cneed[1],num,cneed[3])

        elseif wc.type == 24 then
            --30003
            local cneed = string.split(wc.cneed,'|')
            local num = 0
            for k,v in pairs(self.missing_heros) do
                if not v.isEnemy then
                    num = num + 1
                end
            end
            
            return self:compareCondNum(cneed[1],num,cneed[2])
        elseif wc.type == 26 then
            local cneed = string.split(wc.cneed,'|')
            local num = #self.my_team
            return self:compareCondNum(cneed[1]  , num , tonumber(cneed[2])  )
        elseif wc.type == 25 then
            --30003
            local cneed = string.split(wc.cneed,'|')
            

            for i=1,(#cneed)/2 do
                
                local pos = (i * 2) - 1
                local pos1 = tonumber(cneed[pos])
                local pos2 = tonumber(cneed[pos + 1])
                local tile = self.tileManager:getTile(pos1 , pos2)

                if tile == nil then
                    return false;
                end

                if tile.current == nil then
                    return false
                end

                if tile.current.isEnemy == true then
                    return false
                end
                
            end

            return true
        end
    end

    return false;

end

function BattleLogic:compareCondNum(symbol  , num , num1 , num2 )
 
    
    if symbol == "GE" then
        return num >= tonumber(num1);
    elseif symbol == "EQ" then
        return num == tonumber(num1);
    elseif symbol == "GT" then
        return num > tonumber(num1);
    elseif symbol == "V2EQ" then
        return num.x == tonumber(num1) and num.y == tonumber(num2) ;
    elseif symbol == "LE" then
        return num <= tonumber(num1);
    elseif symbol == "LT" then
        return num < tonumber(num1);
    elseif symbol == "LT" then
        return num < tonumber(num1);
    end

end

function BattleLogic:checkCondNum( num , cneed)
    if num == nil then
        return false;
    end
    local arr = nil--self.cond_arr
    if arr == nil then
        arr = string.split( cneed , '|' )
        self.cond_arr = arr;
    end
    local symbol = arr[1]
    --[[
    if symbol == "GE" then
        return num >= tonumber(arr[2]);
    elseif symbol == "EQ" then
        return num == tonumber(arr[2]);
    elseif symbol == "GT" then
        return num > tonumber(arr[2]);
    elseif symbol == "V2EQ" then
        return num.x == tonumber(arr[2]) and num.y == tonumber(arr[3]) ;
    elseif symbol == "LE" then
        return num <= tonumber(arr[2]);
    elseif symbol == "LT" then
        return num < tonumber(arr[2]);
    elseif symbol == "LT" then
        return num < tonumber(arr[2]);
    end
    ]]
    return self:compareCondNum(symbol , num , arr[2] , arr[3] )
end

--自己胜利
function BattleLogic:isWin()

    if self.show_chapter ~= 0 then
        return false
    end


    -- 
    if self.isTuto and self.round >= 5  and self.tuto_stage == 1 then
        
        if #self.enemy_team == 0 then
            return true;
        end
    end
    --if self.isTuto and (self.tuto_stage == 3 or self.tuto_stage == 4) then
    if self.isTuto and ( self.tuto_stage == 4 ) then

        if #self.enemy_team == 0 then
            return true;
        end
    end

    if self.isTuto or self.stage1forcetuto then
        return false;
    end


    if self.isBoss then
        if self.surrender == "p2" or self.surrender == "p1" then
            return true
        end
    end

    --p2投降
    if self.isP1 then
        if self.surrender == "p2" then
            return true
        end
    else
        if self.surrender == "p1" then
            return true
        end
    end

    if self.isBoss then

        if self.round >= self:getMaxRound() then
            return true
        end
        local left_num = 0
        for k,v in pairs(self.heros) do
            if not v.isSummon and v.isStand ~= 1 and v.isEnemy == false then
                left_num = left_num + 1
            end
        end
        if left_num == 0 then
            return true
        end

    end
    
    if self.win_cond ~= nil and self.win_cond ~= 10001 then

        --[[local wc = StageCondConfig.instance():getCfgWithID(self.win_cond)

        if wc.type == 1 then
            
        end]]
        local isWin = self:checkWinCond(self.win_cond);
        if isWin then
            return true;
        end
        
        return false;
    end

    if self:isLose() then
        return false
    end
    
    local checkTeam = self.enemy_team
    if not self.isP1 then
        checkTeam = self.my_team
    end

    for k, hero in pairs(checkTeam) do
        if hero.isStand ~= 1 and not hero:isDead() and hero.isObstacle ~= true then
            return false
        end
    end

    return true

end

function BattleLogic:getMaxRound()
    
    if self.isBoss or self.isAsynPVP then
        return 20
    end
    if self.max_round ~= nil then
        return self.max_round
    end
    return 30;
end

--敌人胜利
function BattleLogic:isLose()
    -- body
    
    if self.show_chapter ~= 0 then
        return false
    end
    
    if self.isTuto or self.stage1forcetuto then
        return false;
    end

    if self.isBoss then
        return false
    end

    --投降
    if self.isP1 then
        if self.surrender == "p1" then
            return true
        end
    else
        if self.surrender == "p2" then
            return true
        end
    end

    
    --30回合条件
    
    if not self.isPVP and self.round >= self:getMaxRound() then
        return true;
    end

    --失败条件
    if self.lose_cond ~= nil then

        if self:checkLoseCond(self.lose_cond) then
            return true;
        end

    end


    
    --全死判断
    local checkTeam = self.my_team
    if not self.isP1 then
        checkTeam = self.enemy_team
    end

    for k, hero in pairs(checkTeam) do
        if hero.isStand ~= 1 and not hero:isDead() then
            return false
        end
    end




    return true
end

--平局
function BattleLogic:isDrawGame()
    
    if self.isTuto or self.stage1forcetuto then
        return false;
    end

    if self.round >= 30 and self.isPVP then
        return true;
    end
    return false;
end

function BattleLogic:onHeroHPChange(cfg_id , hp)

    if not self.isBoss then
        return
    end

    if tonumber(self.boss_id) == tonumber(cfg_id) then
        self.boss_reduce_hp = self.boss_reduce_hp + hp
        
        EventDispatcher.instance():dispatchEvent("RefreshBossHP")

    end

end

function BattleLogic:runLogicStep()
    local next_delegates = self.next_delegates
    self.next_delegates = {}

    for i = 1, #next_delegates do
        local next_delegate = next_delegates[i]
        next_delegate() --执行
    end
end


function BattleLogic:addCallbackFunc(_func)
    -- body
    table.insert(self.next_delegates, _func)
end

function BattleLogic:getTeamTiles(exclude)
    local list = {}
    local t = nil
    for k,u in ipairs(self.heros) do
        if u:isMe() then
            if u:isDead() and u.hero_id == exclude then
            else
                t = self.tileManager:getTile(u.x, u.y)
                table.insert( list, t)
            end
        end
    end
    return list
end

function BattleLogic:debugServerStep(msg)
    if self.debugServerStepDelegate ~= nil then
        local aa = self:printState();
        self.debugServerStepDelegate(aa,msg);
    end
end

function BattleLogic:debugServerPrint( _msg )
    -- body
    if self.debugServerStepDelegate ~= nil then
        self.debugServerStepDelegate(_msg);
    end
end

function BattleLogic:printDebugNum()
    
    local num = ""
    for k,dnum in pairs(BattleRand.debug_nums) do
        --UnityEngine.Debug.Log("dnum:"..dnum);
        num = num..dnum.."\t"
    end
    return num
end

function BattleLogic:printState() --打印状态 用于服务器调试
    -- body
    local print_info = {heroinfo = {},cards = {}}
    for k, hero in pairs(self.heros) do
        print_info.heroinfo["Hero_"..hero.hero_id] = {x=hero.x , y=hero.y , hp=hero.hp}
    end
    for k, card in pairs(self.skill_cards) do
        --aa = aa..("card:" .. card.cfg.id .. "    " );
        table.insert( print_info.cards,  "card:" .. card.cfg.id  )
    end
    return json.encode(print_info)
end

function BattleLogic:checkAttr()
    for k, hero in pairs(self.my_team) do
        if not hero:IsSummon() and not hero:isPhantom() then
            for i = 1, 5 do
                local val = self.heroAttrs[i]
                local val2 = 0
                if i == 1 then
                    val2 = hero:getMaxHP()
                elseif i == 2 then
                    val2 = hero:getAtk()
                elseif i == 3 then
                    val2 = hero:getDef1()
                elseif i == 4 then
                    val2 = hero:getDef2()
                elseif i == 5 then
                    val2 = hero:getLuckNum()
                end

                if val2 > val then
                    self.heroAttrs[i] = val2
                end
            end
        end
    end
end

function BattleLogic:doStatistic(val, statisticType, isEnemy)
    if statisticType == 1 and not isEnemy then
        self.oneTurnDamage = self.oneTurnDamage + val;
        self.totalDamage = self.totalDamage + val;
        EventDispatcher.instance():dispatchEvent("refreshStatistic")
    end
end

function BattleLogic:clearOneTrunStatistic()
    self.oneTurnDamage = 0
    EventDispatcher.instance():dispatchEvent("refreshStatistic")
end 
return BattleLogic

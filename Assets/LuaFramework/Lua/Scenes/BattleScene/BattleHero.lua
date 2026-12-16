local BattleHero = {
    id = nil,
    avatarid = nil,
    _isMoveAble = true,
    _isAttackTime = 1,
    --客户端专用
    view = nil --spine prefab 血条等信息
}

BattleHero.__index = BattleHero

local EventDispatcher = import("...Common.EventDispatcher")
local Buff = import ".Buff"
local BuffConfig = import "...Config.BuffConfig"
local BattleRand = import ".BattleRand"
local RangeConfig = import "...Config.RangeConfig"
local SkillConfig = import "...Config.SkillConfig"
local GameConfig = import "...Config.data.GameConfig"
local NpcConfig = import "...Config.NpcConfig"
local StageConfig = import("Config.StageConfig")

--local UnitConfig = import("Config.UnitConfig")
local NpcConfig = import "Config.NpcConfig"

function BattleHero:New(pms)
    local self = {}
    setmetatable(self, BattleHero)

    self.battleLogic = pms.battleLogic
    self.tileManager = self.battleLogic.tileManager
    self.isBlock = pms.isBlock
    self.hero_id = pms.hero_id --战斗唯一标识符
    self.show_chapter = pms.show_chapter --演出字段
    self.id = pms.id or self.cfg_id or 10001
    self.sid= tonumber(pms.avatarid)      --spineid
    self.cfg_id = pms.cfg_id or pms.id or 10001;
    self.dbId = pms.db_id
    self.hurt_add = pms.hurt_add or 0

    self.ele = tonumber(pms.ele) or 0 --属性

    self.exc_dressid= pms.exc_dressid --专属纪年

    self.x = tonumber(pms.x)
    self.y = tonumber(pms.y)
    self.isEnemy = pms.isEnemy
    self.skinid = tonumber(pms.skinid) or 0
    self.rolename = pms.name or "未填写"
    self.isMirror = pms.isMirror --是否为镜像
    self.summon_list = {}
    self.genphantom_list = {}
    self.manaup = pms.manaup;
    self.moving_step = 0;

    self.base_speed = tonumber(pms.move) or 3
    self.ai_order = pms.ai_order;

    
    self.force_weak = false --虚弱

    self.reset_act_time = 0
    self.GenxingCount = 0
    self.SelfDrawHeroCardCount = 0
    self.DrawCount = 0


    self.dressid = tonumber(pms.dressid) or 0; --纪年
    if self.manaup == nil then
        self.manaup = 255
    end
    self.star = tonumber(pms.star)
    if self.star == nil then
        self.star = 1
    end
    if pms.star2 ~= nil then
        self.star = tonumber(pms.star2)
    end
    self.mana = 0
    if pms.tower_up then
        self.mana = math.floor( self.manaup * ((tonumber(pms.tower_up) or 0)/10000.0) );
    end

    self.ready_tp = nil

    if self.isEnemy then
        self:setMove(false)
        self._isAttackTime = 0
    else
        self:setMove(true)
        self._isAttackTime = 1
    end
    
    self.attack_range = 3
    if pms.attack_range ~= nil then
        self.attack_range = tonumber(pms.attack_range) or 3
    end
    


    self.avatarid = 10001
    if pms.avatarid ~= nil then
        self.avatarid = tonumber( pms.avatarid )
    end
    self.cleanOnceBuffList = {}

    self.released_skill_cache = {}
    self.lv = tonumber(pms.lv) or 50
    self.atk1 = tonumber(pms.atk) or 70
    self.def1 = tonumber(pms.def1) or 30
    self.atk2 = tonumber(pms.atk) or 65
    self.def2 = tonumber(pms.def2) or 25
    self.luk = tonumber(pms.luk) or 10
    self.hp = tonumber(pms.hp) or 300
    self.max_hp = tonumber(pms.hp) or 300
    self.exCritNum = tonumber(pms.crtdmg) or 0
    
    self.isld = pms.leader
    local tower_hp = tonumber(pms.tower_hp) or 10000

    local pct = (tower_hp/10000.0);
    self.hp = math.ceil(  self.hp*pct );

    



    self.attr = 1
    if pms.attr ~= nil then
        self.attr = tonumber(pms.attr)
    end
    
    self.isNPC = pms.isNPC
    
    

    --阻挡箱子
    if self.isBlock == 1 then
        self.isObstacle = true
        self:initBlock()
        --设置为第三方
        self.isEnemy = 2

        if pms.obs_hp ~= nil then
            self.hp = tonumber(pms.obs_hp)
        end
    --
    elseif self.isBlock == 2 then
        
        --初始化箱子属性
        self:initBlock()

        self.force_dontbeattack = true --强制不能被打
        self.light_house_val = tonumber(pms.hval)
        self.tileManager:initLightHouse(self)

        --self.isEnemy = 2
        if pms.obs_hp ~= nil then
            self.hp = tonumber(pms.obs_hp)
        end

    --打3下， 放技能
    elseif self.isBlock == 3 then

        --初始化箱子属性
        self:initBlock()
        --设置为第三方
        self.isEnemy = 2
        self.hit_times = 1
        self.force_dontreduce_hp = true
    

    else
        self.isBlock = 0
    end

    self.fix_skills = pms.fix_skills or {}
    self.skill_cd = {}
    self:initFixSkill();

    self.blockBreak = pms.blockBreak

    self.buffs = {} --所有的BUFF
    --self.extr_speed = 0;--额外速度

    self.skills = pms.skills or {} --装配的技能
    table.sort( self.skills, function (a,b)
        local a_cfg = SkillConfig.instance():getConfigWithId(a);
        local b_cfg = SkillConfig.instance():getConfigWithId(b);
        if a_cfg == nil then
            EventDispatcher.instance():dispatchEvent("miss_cfg", {id=a})
        end
        if b_cfg == nil then
            EventDispatcher.instance():dispatchEvent("miss_cfg", {id=b})
        end
        --cfg.
        local a_rs = string.find(a_cfg.tag,"Ult")
        local b_rs = string.find(b_cfg.tag,"Ult")
        local a_val = 0
        local b_val = 0
        if a_rs then
            a_val = 1
        end

        if b_rs then
            b_val = 1
        end

        return a_val < b_val
    end)
    self.job = tonumber(pms.job) --职业
    self.passive = pms.passive or {} --被动技能

    --table.insert( self.passive,40001 );
    self.state = "idle" --状态

    self.dps=0;

    self.success_removebuff_count = 0;

    --天赋BUFF
    for k,every_buff in pairs(self.battleLogic.teambuff.everyone) do
        if every_buff.target.isEnemy == self.isEnemy then
            self:addBuffToList(every_buff)
        end
    end

    for k,ele_buff in pairs(self.battleLogic.teambuff.ele) do
        if ele_buff.target.isEnemy == self.isEnemy and ele_buff.target:getEle() == ele_buff.share_ele then
            self:addBuffToList(ele_buff)
            if self:isBuffTypeIsImmediately(ele_buff) then
                self:immediatelyExecute(ele_buff) --立即执行
            end
        end
    end

    return self
end

--初始化箱子，障碍物
function BattleHero:initBlock()
    self.force_stable = true --强制不位移
    self.force_range = {} --强制攻击距离为空
    self.force_dontmove = true; --强制不移动
    self.force_dontattack = true; --强制不攻击
    self.force_nobuff = true; --强制不增加buff
end


function BattleHero:isLeader()
    return self.isld == 1;
end

function BattleHero:getEle()
    return self.ele
end

function BattleHero:addSuccessRemoveBuffCount(_count)
    self.success_removebuff_count = self.success_removebuff_count + _count;
end
function BattleHero:getSuccessRemoveBuffCount( )
    --[[if self.success_removebuff_count == 0 then
        return -1;
    end]]
    return self.success_removebuff_count
end

function BattleHero:addReleaseSkillCount(skill_id)
    table.insert( self.released_skill_cache,skill_id )
end

function BattleHero:getSkillCastCount(skill_id )
    local num = 0
    for k,v in pairs(self.released_skill_cache) do
        if v == skill_id then
            num = num + 1
        end
    end
    return num
end

function BattleHero:initFixSkill( )
    self.fix_skill_cards = {}
    --self.fix_skill_cdcache = {} --cd 缓存
    for k,skillid in pairs(self.fix_skills) do

        local card = self.battleLogic:newSkillCard(skillid,self.hero_id)
        card.isEnemy = self.isEnemy
        card.isFixSkill = true --固定技能(NPC)
        -- self:setSkillCD(skillid,1);
        table.insert( self.fix_skill_cards,card )
    end
    
end

function BattleHero:isFixSkillReady()
    for k,skillcard in pairs(self.fix_skill_cards) do

        
        local _num = skillcard.cfg.fix_cd_none
        if _num == nil then
            _num = 0
        end

        if skillcard.cfg.fix_cd ~= nil and skillcard.cfg.fix_cd ~= 0 then
            if _num == 0 then
                return self.battleLogic.round%skillcard.cfg.fix_cd > (1)
            else
                
                return self.battleLogic.round%skillcard.cfg.fix_cd <  _num   --_num - self.battleLogic.round%skillcard.cfg.fix_cd > 2
            end
            
            return true
        end
    end
    
    return false
end

function BattleHero:getFixCDSkill()
    for k,skillcard in pairs(self.fix_skill_cards) do
        if skillcard.cfg.fix_cd ~= nil and skillcard.cfg.fix_cd ~= 0 then
            return skillcard
        end
    end
    return nil
end


function BattleHero:getNextFixSkillCard( )
    
    for k,skillcard in pairs(self.fix_skill_cards) do
        --[[if skillcard.cd <= 0 then
            return skillcard;
        end]]
        if skillcard:isEnable()   then

            local ai = self.battleLogic:aiGetSkillBestTile(self,skillcard)
            if ai.release ~= nil then
                ai.card = skillcard
                
                return skillcard;
            end 
        end
    end

    return nil;
end

function BattleHero:setSkillCD(cfg_id , cd)
    self.skill_cd["skill_"..cfg_id] = cd;
end

function BattleHero:isSkillInCD( cfg_id )
    --start_round
    local cd = self.skill_cd["skill_"..cfg_id] or 0;
    if cd <= 0 then
        return false
    end
    return true;
end



function BattleHero:addMana(_mana)
    --print("add mana:".._mana )
    --_mana = _mana*100;
    --_mana = _mana;
    --[[if self.battleLogic.isTuto and self.battleLogic.round == 3 and self.battleLogic.tuto_stage == 2 then
        _mana = _mana*100;--教程直接加满
    end]]

    if self:haveUTSkill() then
        return;
    end

    local old_mana = self.mana;

    self.mana = self.mana + _mana;
    local _manaup = self:getMaxUp();
    if self.mana > _manaup then
        self.mana = _manaup;
    end

    if old_mana ~= self.mana and not self.battleLogic.isTuto then
        
        if self.mana == _manaup then --抽卡
            local utid = self:getUTSkill()
            if utid ~= nil then
                self.battleLogic:newUltSkill( utid,self.hero_id  )
                self.mana = 0;--清空能量
            end
        end
        EventDispatcher.instance():dispatchEvent("onManaChange", {hero = self, mana = self.mana})
    end
end

function BattleHero:haveUTSkill( )
    return self.battleLogic:isULSkillExsitWithHero(self.hero_id)
end

function BattleHero:getUTSkill()

    for k,v in pairs(self.skills) do
        local cfg = SkillConfig.instance():getConfigWithId(v);
        --cfg.
        local rs = string.find(cfg.tag,"Ult")
        if rs then
            return v;
        end
    end
    return nil;
end



function BattleHero:getAttack1(from_swap)
    -- body SwapAtkDef
    local base_atk = self.atk1

    --base_atk = self:getStageAttrFix("atk") * base_atk

    for k, buff in pairs(self.buffs) do
        local _type = buff:getEffectType()
        if _type == "AddAtk" then --加攻击力buff
            local _num = buff:getVal() * buff:getOverLay();
            if math.abs(_num) > 1 then
                _num = _num/100.0;
            end
            local num = 1 + _num;
            base_atk = math.ceil(  base_atk * num )
        end
    end
    
    local zhaojia = self:getBuffWithType("Zhaojia");
    if zhaojia ~= nil then
        base_atk = math.ceil(  base_atk*( (100 - zhaojia.cfg.val)/100.0) );
    end

    return base_atk
end

function BattleHero:getDef1( return_org , ignore_adddef )
    -- body

    local base_def = self.def1

    --base_def = self:getStageAttrFix("def1") * base_def

    local num = 0

    --if not ignore_adddef then

        for k, buff in pairs(self.buffs) do
            local _type = buff:getEffectType()
            if _type == "AddDef1" then --加物防buff
                local _num = buff:getVal() * buff:getOverLay();
                local isOk = false
                if ignore_adddef and _num > 0 then

                else
                    isOk = true
                end
                if isOk then
                   
                    if math.abs( _num ) < 1 then
                        _num = _num*100.0;
                    end
                    --local num = 1 + _num;
                    num = num + _num;--(buff:getVal() * buff:getOverLay()) 
                end
            end
        end
    --end

    base_def = math.ceil(base_def * ((num + 100) / 100.0))


    local zhaojia = self:getBuffWithType("Zhaojia");
    if zhaojia ~= nil then
        local matk = self:getAtk(true, ignore_adddef)
        base_def = base_def + math.ceil(  matk*( zhaojia.cfg.val /100.0) )
    end

    if return_org then
        return base_def;
    end


    if self:haveBuffWithType("Cuoluan") then
        local def2 = self:getDef2(true);
        if def2 < base_def then
            return def2;
        end
    end


    return base_def
end

function BattleHero:getDef1Add(  )
    local add = 0
    local addDef = 0
    local base_def = self.def1
    for k, buff in pairs(self.buffs) do
        local _type = buff:getEffectType()
        if _type == "AddDef1" then --加物防buff
            add = add + (buff:getVal() * buff:getOverLay())
        end
    end
    addDef = base_def * add

    local zhaojia = self:getBuffWithType("Zhaojia");
    if zhaojia ~= nil then
        local matk = self:getAtk(true, nil)
        addDef = addDef + math.ceil(  matk*( zhaojia.cfg.val /100.0) )
    end

    return addDef
end

function BattleHero:getAttack2()
    -- body
   

    local base_atk = self.atk2

    --base_atk = self:getStageAttrFix("atk") * base_atk

    for k, buff in pairs(self.buffs) do
        local _type = buff:getEffectType()
        if _type == "AddAtk" then --加攻击力buff

            local _num = buff:getVal() * buff:getOverLay();
            if math.abs(_num) > 1 then
                _num = _num/100.0;
            end
            local num = 1 + _num;

            --local num = 1 + ((buff:getVal() * buff:getOverLay())/100.0);
            base_atk =  math.ceil(  base_atk * num )
        end
    end
    
    local zhaojia = self:getBuffWithType("Zhaojia");
    if zhaojia ~= nil then
        base_atk = math.ceil(  base_atk*( (100 - zhaojia.cfg.val)/100.0) );
    end

    return base_atk
end

function BattleHero:getDef2(return_org, ignore_adddef)
    -- body

    local base_def = self.def2

    --base_def = self:getStageAttrFix("def2") * base_def

    local num = 0
    for k, buff in pairs(self.buffs) do
        local _type = buff:getEffectType()
        if _type == "AddDef2" then --加物防buff
            local _num = buff:getVal() * buff:getOverLay();
            local isOk = false
            --num = num + (buff:getVal() * buff:getOverLay())

            if ignore_adddef and _num > 0 then

            else
                isOk = true
            end
            if isOk then
               
                if math.abs( _num ) < 1 then
                    _num = _num*100.0;
                end
                --local num = 1 + _num;
                num = num + _num;--(buff:getVal() * buff:getOverLay()) 
            end
        end
    end

    base_def = math.ceil(base_def * ((num + 100) / 100.0))
    
    local zhaojia = self:getBuffWithType("Zhaojia");
    if zhaojia ~= nil then
        local matk = self:getAtk(true)
        base_def = base_def + math.ceil(  matk*( zhaojia.cfg.val /100.0) )
    end

    if return_org then
        return base_def;
    end
    
    if self:haveBuffWithType("Cuoluan") then
        local def1 = self:getDef1(true);
        if def1 < base_def then
            return def1;
        end
    end

    return base_def;
end

function BattleHero:getDef2Add(  )
    local add = 0
    local addDef = 0
    local base_def = self.def2
    for k, buff in pairs(self.buffs) do
        local _type = buff:getEffectType()
        if _type == "AddDef2" then --加物防buff
            add = add + (buff:getVal() * buff:getOverLay())
        end
    end
    addDef = base_def * add

    local zhaojia = self:getBuffWithType("Zhaojia");
    if zhaojia ~= nil then
        local matk = self:getAtk(true, nil)
        addDef = addDef + math.ceil(  matk*( zhaojia.cfg.val /100.0) )
    end

    return addDef
end

function BattleHero:getLuckNum()
    local base_luck = self.luk
    local lk_list = self:getBuffListWithType("AddLuk")
    for k,v in pairs(lk_list) do
        base_luck = base_luck + (base_luck*(v.cfg.val)/100.0)
    end
    --base_luck = self:getStageAttrFix("luck") * base_luck
    return math.ceil(base_luck)
end

function BattleHero:getMoveStep()
    if self.battleLogic.no_action ~= nil then
        return 0
    end
    local step = self.base_speed

    for k, buff in pairs(self.buffs) do
        local _type = buff:getEffectType()

        if _type == "AddMov" then --加速度的buff
            local count = buff:getVal() * buff:getOverLay()
            step = step + count
        elseif _type == "Wet" then
            local count = buff:getVal() * buff:getOverLay()
            step = step + count;
        end
    end

    --getTerrainCfg

    if self:isMabi() then
        step = step - 2
    end

    if step < 1 and self.base_speed > 0 then
        step = 1
    end

    return step
end

--是否隐身
function BattleHero:isInvisible()
    -- body
    return self:haveBuffWithType( "Invisible") -- or self.isEnemy == true
end

function BattleHero:removeSpecialBuff(  )
    --removeInvisible
    self:removeInvisible()
    --self:removeChaos()

end

--解除隐身
function BattleHero:removeInvisible()
    local buff = self:getBuffWithType("Invisible");
    if buff ~= nil then
        buff.count = -1;
        self:removeBuffs();
    end
end
--解除隐身
function BattleHero:removeChaos()
    local buff = self:getBuffWithType("Chaos");
    if buff ~= nil then
        buff.count = -1;
        self:removeBuffs();
    end
end

function BattleHero:isChaos( )
    
    local buff = self:getBuffWithType("Chaos");
    if buff ~= nil then
        
        local IgnoreChaos = self:getBuffWithType("IgnoreChaos");
        if IgnoreChaos ~= nil then
            return false;
        end
        return true
    end
    return false
end

function BattleHero:isStun()
    if self.force_stun == true then
        return true
    end
    
    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "Stun" then --眩晕
            --NoStun
            --[[local nostun = self:getBuffWithType("NoStun");--不眩晕
            if nostun == nil then
                return true
            else
            end]]
            return true
        elseif buff.cfg.type == "Weak" then
            return true
        end
    end
    return false
end

--Stable 不可被位移
function BattleHero:isStable()
    --强制不位移，用于障碍物血量等
    if self.force_stable == true then
        return true
    end
    local buff = self:getBuffWithType("Stable");
    if buff ~= nil then
        return true;
    end
    return false;
end

--是不是能被移动
function BattleHero:isDisplaceAble( )
    -- body
    return true;
end

function BattleHero:isAssistAtk()
    -- body
    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "AssistAtk" then --合击
            return true
        end
    end
    return false
end

--是否可以反击
function BattleHero:canCounterattack()
    if self:isStun() then
        return false
    end

    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "Juyi" then --惧意
            return false
        end
        
    end
    
    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "Jiaoxie" then --缴械， 无法反击
            return false
        end
    end
    return true
end

--麻痹效果
function BattleHero:isMabi()
    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "Dama" then --眩晕
            return true
        end
    end
    return false
end

function BattleHero:getBaozouEnemy()
    local cfgs = RangeConfig.instance():getRangeWithId(self.isEnemy, 2)
    local enemys = {}
    for k,cfgv in pairs(cfgs) do
        
        local tx = self.x + cfgv.x;
        local ty = self.y + cfgv.y;

        local tt = self.tileManager:getTile(tx,ty);

        if tt ~= nil and tt.current ~= nil and tt.current.isEnemy ~= self.isEnemy then
            table.insert( enemys,tt.current )
        end
    end
    if #enemys == 0 then
        return nil;
    end

    local min_hp = 999999;
    local min_tgt = nil;
    for k,tgt in pairs(enemys) do
        if tgt.hp < min_hp then
            min_hp = tgt.hp;
            min_tgt = tgt;
        end
    end

    return min_tgt;

end

function BattleHero:isReleaseSkillEnable() --释放技能
    --Dama

    --消除塔
    if self.isBlock == 3 then
        if self.hit_times%4 ~= 0 then
            return false
        end
    end
    if self:isMabi() then
        return false
    end
    if self:isStun() then
        return false
    end
    --[[
    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "Jiaoxie" then --缴械， 无法甩技能
            return false
        end
    end
    ]]

    return true
end

function BattleHero:resetXY(x, y , isTest)
    -- body
    self.x = x
    self.y = y
    if isTest == nil then
        if self.view ~= nil then
            self.view:OnResetLogicXY(self.x,self.y);
        end
        if self.isEnemy ~= self.battleLogic.flag then
            local blist = self:getBuffListWithType("AfterBeMovedSelfAddBuff");
            for k,buff in pairs(blist) do
                --local buff = self:getBuffWithType("AfterBeMovedSelfAddBuff")
                if buff ~= nil then
                    local pms = {};
                    pms.releaser = self
                    pms.target = self
                    self.battleLogic:initBuffTargets({
                        mself = self,
                        tar = self,
                        enemy = nil
                    })
                    self:addBuffWithBuff(buff, pms)
                    self.battleLogic:initBuffTargets(nil);
                end
            end
            
        end
    end
end

function BattleHero:getPos()
    return {x = self.x, y = self.y}
end

function BattleHero:getAttackRange()
    -- body
    if self.force_range ~= nil then
        return self.force_range
    end
    local atk_rng_buff = self:getBuffWithType("ModAtkRng")

    local atk_range = self.attack_range
    if atk_rng_buff ~= nil then
        -- body
        atk_range = atk_rng_buff.cfg.val
    end

    return RangeConfig.instance():getRangeWithId(self.isEnemy, atk_range)
end

function BattleHero:checkInMoveArea(tile)
    local path = self:findTargetTilePath(tile)

    if path == nil then
        return false
    end

    return true
end

function BattleHero:checkInAttackArea(tile)
    local path = self:findAttackTilePath(tile)

    if path == nil then
        return false
    end

    return true
end



function BattleHero:getMoveAbleTiles()
    -- body
    return self.tileManager:getMoveAbleTiles(self, self:getMoveStep())
end

function BattleHero:getAttackableTiles()
    return self.tileManager:getAttackableTiles(self, self:getMoveStep(), self:getAttackRange())
end

function BattleHero:getAttackRangeTiles() --获得自己身边可以攻击的瓷砖
    -- body
    local tiles = {}
    local range_tiles = self:getAttackRange()

    for k, tile in pairs(range_tiles) do
        local _tile = self.tileManager:getTile(tile.x + self.x, tile.y + self.y)
        --if _tile ~= nil and (_tile.current == nil or _tile.current.isEnemy ~= self.isEnemy) then
        if self.tileManager:isTileIllegal(_tile) and (_tile.current == nil or _tile.current.isEnemy ~= self.isEnemy) then
            table.insert(tiles, _tile)
        end
    end

    
    self.tileManager:computeBlockAttackTiles(self,tiles)

    return tiles
end




--当前卡牌数量
function BattleHero:getCurrentCardNum()
    local num = 0
    for k,skill_card in pairs(self.battleLogic.skill_cards) do
        if skill_card.hero_id == self.hero_id then
            num = num + 1
        end
    end
    return num
end

function BattleHero:findTargetTilePath(_tile)
    -- body
    --return self.tileManager:findPath(self , _tile , self:getMoveStep() );
    return self.tileManager:findPath(self, _tile, self:getMoveStep())
end

function BattleHero:findAttackTilePath(_tile , pre_tile ,path_arr , pre_weight , aifunc )
    local range_list = self:getAttackRange()
    
    local _path = nil
    
    local path_list = {}
    for _k, range in pairs(range_list) do
        local tgt_tile = self.tileManager:getTile(_tile.x + range.x, _tile.y + range.y)
        
        

        if tgt_tile == self:getMyTile() then --自己就站在这块砖上面
            local isObsIn = self.tileManager:isObstacleExsit({ x = _tile.x , y = _tile.y},{ x = tgt_tile.x , y = tgt_tile.y })
            if not isObsIn then--中间没有障碍物
                table.insert( path_list, {} )  --直接返回目标
            end
        else
            if tgt_tile ~= nil and tgt_tile.current == nil then
                local isObsIn = self.tileManager:isObstacleExsit({ x = _tile.x , y = _tile.y},{ x = tgt_tile.x , y = tgt_tile.y })
                if not isObsIn then--中间没有障碍物
                    local toPath = self.tileManager:findPath(self, tgt_tile, self:getMoveStep())
                    if toPath ~= nil then
                        table.insert( path_list, toPath ) --放入队列中
                    end
                end
            end
        end
    end

    if #path_list == 0 then
        return nil;
    else
        if aifunc == nil then

            local my_tl = self:getMyTile();

            for k,pth in pairs(path_list) do --找最近的
                if _path == nil then
                    _path = pth;
                else
                    if #pth < #_path then
                        _path = pth;
                    end
                end
            end
            if pre_tile ~= nil then --默认选项

                table.sort( path_list, function(pa,pb)
                    
                    local weighta = self:weightWithPathPreTile( pa , pre_tile , path_arr , pre_weight)
                    local weightb = self:weightWithPathPreTile( pb , pre_tile , path_arr , pre_weight)
                    return weighta > weightb;
                end)

                _path = path_list[#path_list];

            end
        else

            table.sort( path_list, function(pa,pb)
                    
                local weighta = aifunc(pa)--self:weightWithPathPreTile( pa , pre_tile , path_arr , pre_weight)
                local weightb = aifunc(pb)--self:weightWithPathPreTile( pb , pre_tile , path_arr , pre_weight)
                return weighta > weightb;
            end)
            _path = path_list[#path_list];
        end

    end
    
    if _path ~= nil then
        table.insert(_path, {x = _tile.x, y = _tile.y})
    end
    return _path
end

function BattleHero:weightWithPathPreTile( path , pre_tile ,path_arr , pre_weight)
    --local weight = -1*#path;

    local end_pos = nil;
    if #path == 0 then
        end_pos = self:getMyTile();
    else
        end_pos = path[#path];
    end
    local dis = ((pre_tile.x - end_pos.x)*(pre_tile.x - end_pos.x) + (pre_tile.y - end_pos.y)*(pre_tile.y - end_pos.y))*10;

    if pre_weight ~= nil then
        --pre_weight = 10;
        if #path > 0 and path[#path].x == pre_tile.x and path[#path].y == pre_tile.y then
            dis = dis + pre_weight;
        end
    end
    --[[if #path == 0 then
        dis = dis - 10;
    else]]
    dis = dis + 10*#path;
    --end

    if path_arr ~= nil then
        local coincideNum = 0;
        for pak,pa in pairs(path_arr) do
            for ptk,ptv in pairs(path) do
                if ptv.x == pa.x and ptv.y == pa.y then
                    coincideNum = coincideNum + 1;
                end
            end
        end
        dis = dis - coincideNum*10;
    end


    return dis;
end

function BattleHero:findAttackEnemyPath()
    -- body
end

function BattleHero:moveToTile(totile, onend)
    -- body
    if not totile:isStayAble() then --这块地板不能去
        
        --[[if onend ~= nil then
            onend() --处理回调
        end]]
        return
    end
    -- addCallbackFunc

    local currenttile = self:getMyTile()
    currenttile:setCurrent(nil) --当前的tile 对象清空
    

    self:setMove(false)

    local onmoveendfunc =
        function()
        -- body
        self:resetXY(totile.x, totile.y) --重新设置自己的位置
        totile:setCurrent(self) --tile 设置成
        if onend ~= nil then
            onend() --处理回调
        end
    end

    if self.view == nil then --单纯逻辑层处理
        self.battleLogic:addCallbackFunc(onmoveendfunc)
    else --显示层处理
        self.view:moveToTile(currenttile, totile, onmoveendfunc)
    end
end

function BattleHero:isSkillEnable(skill_id)
    -- body

    for k, v in pairs(self.skills) do
        --print("isSkillEnable:  ".."typev:"..type(v)..v.."  skill_id:"..skill_id..type(skill_id));
        if skill_id == v then
            return true
        end
    end
    return false
end

-- 设置角色移动状态
function BattleHero:setMove(_move)
    -- body
    if self.battleLogic.um_move and self.isEnemy == false then
        _move = true;
    end
    self._isMoveAble = _move
end

function BattleHero:resetState()
    -- body
    self:setMove(true)
end

-- 角色是否可以移动
function BattleHero:isMoveAble(flag)
    -- body
    if self.force_dontmove then
        return false;
    end
    if self:isStun() then --眩晕
        return false;
    end

    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "Halt" then --定身
            return false
        end
    end
    --Halt
    --用于警告,如果不是自身回合，直接返回true
    if flag ~= nil then
        if flag ~= self.isEnemy then
            return true
        end
    end

    return self._isMoveAble
end

--可以控制
function BattleHero:isControlAble( )
    -- body
    if self.isNPC then
        return false;
    end
    return true;
end

function BattleHero:isAttackAble(flag)
    if self.force_dontattack then
        return false;
    end
    if self:isStun() then --眩晕
        return false
    end
    if self:isDead() then --死了
        return false
    end

    for k, buff in pairs(self.buffs) do
        if buff.cfg.type == "Jiaoxie" then --缴械， 无法攻击
            return false
        end
    end
    --用于警告,如果不是自身回合，直接返回true
    if flag ~= nil then
        if flag ~= self.isEnemy then
            return true
        end
    end

    return self._isAttackTime > 0
end

--如果再能打的范围内能不能打
function BattleHero:isEnemyAttackableWithoutRange( _tgt )
    -- body

    --强制不能被打
    if _tgt.force_dontbeattack then
        return false
    end

    if not self:isAttackAble() then
        return false
    end

    if _tgt:isDead() then --这货已经死了
        return false
    end


    if _tgt.isObstacle then
        if self.blockBreak == 1 then
        
        else
            --障碍物 不能被攻击
            return false
        end
    end

    if _tgt:isInvisible() then --这货隐身中 ，不能被平A
        --IgnoreInvisible
        if not self:isIgnoreInvisible() then
            return false;
        end
        return true;
        
    end

    
    return true;
end

function BattleHero:isIgnoreInvisible( )
    return self:haveBuffWithType("IgnoreInvisible")
end

function BattleHero:isEnemyAttackable(_tgt) --是否能打他
    -- body
    if not self:isEnemyAttackableWithoutRange(_tgt) then
        return false;
    end

    if self:isEnemyInRange(_tgt) then
        return true
    end

    return false
end

function BattleHero:isTargetInTauntRange(_tgt)
    local _tiles = self:getAttackRange()
    for k,v in pairs(_tiles) do
        if _tgt.x == self.x + v.x and _tgt.y == self.y + v.y then
            return true
        end
    end
    return false
end

function BattleHero:isTargetInRange(_tgt) --目标是否在射程范围内
    return self:isEnemyInRange(_tgt)
end

function BattleHero:isEnemyInCounterRng(_tgt)
    local isInAttackRange = self:isTargetInRange(_tgt)
    if isInAttackRange then
        return true
    end
    --ModCounterRng
    local modcount = self:getBuffWithType("ModCounterRng")
    if modcount ~= nil then
        
        local range_tiles = RangeConfig.instance():getRangeWithId(self.isEnemy, modcount.cfg.val)
        for k, tl in pairs(range_tiles) do
            local tx = self.x + tl.x
            local ty = self.y + tl.y
    
            if _tgt.x == tx and _tgt.y == ty then
                return true
            end
        end

    end


    return false
end

function BattleHero:isEnemyInRange(_tgt)
    -- body

    --有阻挡
    local attackable_tiles = self:getAttackRangeTiles()

    for k, tl in pairs(attackable_tiles) do
        if tl.x == _tgt.x and tl.y == _tgt.y then
            return true
        end
    end
    return false
    --老版本， 没有阻挡
    --[[local range_tiles = self:getAttackRange()

    for k, tl in pairs(range_tiles) do
        local tx = self.x + tl.x
        local ty = self.y + tl.y

        if _tgt.x == tx and _tgt.y == ty then
            return true
        end
    end

    return false]]
end

function BattleHero:getTargetsWithCfg(add_target, pms)
    -- body
    local tgts = {}
    if add_target == nil or add_target == 0 then --0和空 都是目标
        table.insert(tgts, pms.target)
    elseif add_target == 1 then
        table.insert(tgts, pms.releaser)
    elseif add_target == 2 then
        if pms.tgts ~= nil then
            
            for k,v in pairs(pms.tgts) do
                if v.current ~= nil then
                    table.insert(tgts, v.current)
                end
            end
        end

    elseif add_target == 3 or add_target == 5 then--全部友军 随机友军
        for k,hr in pairs(self.battleLogic.heros) do
            if hr.isEnemy == self.isEnemy then
                table.insert( tgts,hr );
            end
        end

        if #tgts > 0 and  add_target == 5 then
            local _rdcount = #tgts;
            local _rn = 0
            if pms.RndTarCnt ~= nil and pms.RndTarCnt ~= 0 then
                _rn = pms.RndTarCnt;
            else
                _rn = BattleRand.randInt(1, #tgts)
            end
            if _rn > #tgts then
                _rn = #tgts
            end
            --local _rn = BattleRand.randInt(1, #tgts)
            local _tgts = {}
            for i=1,_rn do
                local nx =  BattleRand.randInt(1, #tgts)
                table.insert( _tgts,tgts[nx] )
                table.remove( tgts,nx )
            end
            tgts = _tgts;
        end

    elseif add_target == 4 or add_target == 6 then --全部敌人
        for k,hr in pairs(self.battleLogic.heros) do
            if hr.isEnemy ~= self.isEnemy then
                table.insert( tgts,hr );
            end
        end
        
        if #tgts > 0 and  add_target == 6 then
            local _rdcount = #tgts;
            local _rn = 0
            if pms.RndTarCnt ~= nil and pms.RndTarCnt ~= 0 and pms.RndTarCnt <= _rdcount then
                _rn = pms.RndTarCnt;
            else
                _rn = BattleRand.randInt(1, #tgts)
            end
            --local _rn = BattleRand.randInt(1, #tgts)
            local _tgts = {}
            for i=1,_rn do
                local nx =  BattleRand.randInt(1, #tgts)
                table.insert( _tgts,tgts[nx] )
                table.remove( tgts,nx )
            end
            tgts = _tgts;
        end
    elseif add_target == 7 then --幻象原型
        local pha = pms.releaser.phantom_org
        if pha ~= nil then
            table.insert(tgts, pha)
        end
    elseif add_target == 8 then --幻象召唤者
        if pms.releaser.genParent ~= nil then
            table.insert(tgts, pms.releaser.genParent)
        end
    elseif add_target == 9 then
        for k,v in pairs(pms.releaser.summon_list) do
            table.insert(tgts, v)
        end
        if pms.releaser.summon ~= nil and not pms.releaser.summon:isDead() then
            table.insert(tgts, pms.releaser.summon)
        end
    elseif add_target == 10 then
        if self.healing_hero ~= nil and not self.healing_hero:isDead() then
            table.insert(tgts, self.healing_hero)
        end
    elseif add_target == 11 then
        local tiles = self.tileManager:getNormalTilesWithoutHero()

        if #tiles > 0 then

            local _rn = pms.RndTarCnt
            if #tiles < pms.RndTarCnt then
                _rn = #tiles
            end

            local _tgts = {}
            for i=1,_rn do
                local nx =  BattleRand.randInt(1, #tiles)
                table.insert( _tgts,tiles[nx] )
                table.remove( tiles,nx )
            end

            tgts = _tgts;
        end
    elseif add_target == 12 then

        if pms.releaser.last_summon ~= nil and not pms.releaser.last_summon:isDead() then
            table.insert(tgts, pms.releaser.last_summon)
        end
    --技能击中敌人
    elseif add_target == 13 then

        if self.battleLogic.buff_target.skiltgts ~= nil then
            
            for k,v in pairs(self.battleLogic.buff_target.skiltgts) do
                if v.current ~= nil and v.current.isEnemy ~= self.isEnemy then
                    table.insert(tgts, v.current)
                end
            end

        end

        --[[if pms.releaser.last_summon ~= nil and not pms.releaser.last_summon:isDead() then
            table.insert(tgts, pms.releaser.last_summon)
        end]]
    --技能击中敌人
    elseif add_target == 14 then
        
        if self.battleLogic.buff_target.skiltgts ~= nil then
            
            for k,v in pairs(self.battleLogic.buff_target.skiltgts) do
                if v.current ~= nil and v.current.isEnemy == self.isEnemy then
                    table.insert(tgts, v.current)
                end
            end

        end
    elseif add_target == 15 then

        if self.saved_allys ~= nil then
            --table.insert(self.saved_allys , corpse)
            for k,v in pairs(self.saved_allys) do
                table.insert(tgts , v)
            end
        end

    else
        table.insert(tgts, pms.target)
        table.insert(tgts, pms.releaser)
    end
    return tgts
end

--buff 触发 buff
function BattleHero:addBuffWithBuff(_buff, pms)
    -- body  executeBuff( skill_cfg , buff_cfg ,idx , _releaser )  {tgts = targets, skillcfg = skill_card.cfg , buff_cfg = buffCfg, idx = _k , rlser = releaser }
    if _buff.cfg.BuffRate ~= nil and _buff.cfg.BuffRate > 0 then --buff 触发概率
        local pctnum = BattleRand.randInt(1, 100)
        if pctnum > _buff.cfg.BuffRate then
            return;
        end
    end
    --加上随机目标参数
    pms.RndTarCnt = _buff.cfg.RndTarCnt
    local _tgts = self:getTargetsWithCfg(_buff.cfg.add_target, pms)

    for k, tgt in pairs(_tgts) do
        --地板
        if tgt:isTile() then
            tgt:setTileInfo(_buff.cfg.val,{releaser = pms.releaser , rls = pms.releaser});
        else
            --isOnceBuffReleased
            local isOnceStop = false
            if _buff.cfg.only_once == 1 then
                isOnceStop = tgt:isOnceBuffReleased( _buff.no )
            end
            if not isOnceStop then
                local _buff_cfg = BuffConfig.instance():getCfgWithId(_buff.cfg.val)
                tgt:executeBuff({tgts = _tgts, skillcfg = _buff.skill_card, buff_cfg = _buff_cfg, idx = 1, rlser = self , attacker = pms.attacker , totgt = tgt}, 1 , _buff) 
            end
        end
        
    end
end


function BattleHero:isTile()
	return false
end

function BattleHero:getCritCfgNums( )
    if self.crt_par == nil then
        self.crt_par = {}
        local crt_par = GameConfig.crt_par

        local crt_arr = string.split(crt_par,'|')
        for k,crt in pairs(crt_arr) do
            table.insert( self.crt_par,tonumber(crt) )
        end

    end
    return self.crt_par;
end

function BattleHero:isCrit(_target,pms) --计算暴击
    -- body
    if self.battleLogic.debug_nocrit or self.battleLogic.isTuto then--调试不暴击 或者教程 都不暴击
        return false;
    end

    for k, buff in pairs(self.buffs) do
        --print("buff type:"..buff.cfg.type );
        if buff.cfg.type == "MustCri" then --100% 暴击
            return true
        end
    end

    for k, buff in pairs(_target.buffs) do --100% 被暴击
        if buff.cfg.type == "Cuiruo" then
            return true
        end
    end
    local luk1 = self:getLuckNum();
    local luk2 = _target:getLuckNum();
    local crt_nums = self:getCritCfgNums();
    local cri = luk1*crt_nums[1]*100/(luk1*crt_nums[2]+luk2*crt_nums[3]) + crt_nums[4]
    local crit_num = BattleRand.randInt(0, 100  )

    
    local SkillCritRateUp = self:getBuffWithType("SkillCritRateUp")
    if SkillCritRateUp ~= nil then
        if self:isBuffEnableWithAttackTypeAndEnableType(pms.from_skill,SkillCritRateUp.cfg.val2 ) then
            crit_num = crit_num - SkillCritRateUp.cfg.val
        end 
    end

    --[[

    SkillCritRateUp
    ]]
    --crit_num = crit_num - 100;

    if crit_num < cri then
        return true
    end
    --[[
    if crit_num < self:getLuckNum() then
        return true
    end]]

    return false
end

function BattleHero:isBuffEnableWithAttackTypeAndEnableType( from_skill , enable_val )
    if enable_val == nil or enable_val == 4 then
        return true
    end
    if from_skill == 1 then
        if enable_val == 0 or enable_val == 4 then
            return true
        end
    --技能
    elseif from_skill == 2 then
        if (enable_val == 1 or enable_val == 3 ) then
            return true
        end
    --大招
    elseif from_skill == 3 then
    
        if (enable_val== 2 or enable_val == 3) then
            return true
        end
    end
    return false
end

function BattleHero:getMaxHP()
    return self.max_hp
end

function BattleHero:getHPPercent()
    -- body
    local pct = (self.hp / self:getMaxHP() * 1.0) * 100
    return pct
end

function BattleHero:getTowerHpPercent()
    local pct = math.floor((self.hp / self:getMaxHP() * 1.0) * 10000)
    return pct
end

function BattleHero:getMaxUp()
    
    local max_mana = self.manaup;
    local pct = 100;

    
    local buff_list = self:getBuffListWithType("AddUPMax");
    for k,buff in pairs(buff_list) do
        pct = pct + buff.cfg.val
    end
    return math.ceil( max_mana * pct/100.0 )
    --return self.manaup
end

function BattleHero:getTowerUpPercent()
    local pct = math.floor((self.mana / self:getMaxUp() * 1.0) * 10000)
    return pct
end

--反伤
function BattleHero:addThorns(_hp)
    -- body
    self.thorns = _hp
end

--处理反伤
function BattleHero:checkThors( )
    -- body
    if self.thorns ~= nil then
        local _thorns = self.thorns;
        self.thorns = nil;
        self:addHp(_thorns,{})
    end
end

function BattleHero:getMyPhantom()
    for k,v in pairs(self.battleLogic.heros) do
        if v.phantom_org == self then
            return v
        end
    end
    return nil
end

function BattleHero:addHp(_hp, pms)
    -- body
    if _hp > 0 then
        --[[HealGedang]]
        local xwbuff = self:getBuffWithType("Xuwu")
        if xwbuff ~= nil then
            _hp = ((xwbuff.cfg.val + 100)/100.0)*_hp;
        end
        local buff_hg = self:getBuffWithType("HealGedang");
        if buff_hg ~= nil then
            --healing was blocked
            buff_hg.count = -1;
            self:removeBuffs();
            EventDispatcher.instance():dispatchEvent("show_hero_effect", {hero_id = self.hero_id, info = buff_hg.cfg.TiggerTxt})
            return nil;
        end

        local hebuff = self:getBuffWithType("HealEffect");
        if hebuff ~= nil then
            _hp = math.ceil(_hp * ((100 + hebuff.cfg.val) / 100.0))
        end

        self.hp = self.hp + _hp
        if self.hp > self:getMaxHP() then
            self.hp = self:getMaxHP()
        end
        EventDispatcher.instance():dispatchEvent("onHeroHpAdd", {hero = self, hp = _hp})


        local hsbuffs = self:getBuffListWithType("AfterHealSelfAddBuff")--
        
        for hbk,hbv in pairs(hsbuffs) do
            
            local hbkpms = {}
            hbkpms.releaser = self
            hbkpms.target = self
            self:addBuffWithBuff(hbv, hbkpms)
            
        end
        
        

    else

        self.thorse_hp = _hp

        --强制不掉血
        if self.force_dontreduce_hp then
            _hp = 0
        end


        --被攻击减掉技能CD
        if self.isBlock == 3 then
            self.hit_times = self.hit_times + 1
        end
        --教程阶段， 不扣血
        if _hp < 0 and self.InvincibleTuto then
            _hp = 0
        end
        
        
        if pms.extra_info ~= nil and pms.extra_info.shieldbuff == 1 then
            local eleShieldBuff = self:getBuffWithType("EleShield");
            if eleShieldBuff ~= nil then
                eleShieldBuff.count = -1;
                self:removeBuffs();
                --_hp = -1
                --self.force_weak = true
            end
        end


        if pms.isPct == 1 then
            if self:haveBuffWithType("ImmunePctHurt") then--免疫百分比伤害
                _hp = 0;
            end
        end

        --ShareDmg getMyPhantom()
        local sharedmg = self:getBuffWithType("ShareDmg")
        if sharedmg ~= nil then
            local myphantom = self:getMyPhantom()
            if myphantom ~= nil then
                local min_hp = math.ceil(_hp*sharedmg.cfg.val/100.0)
                _hp = _hp - min_hp;
                myphantom:addHp( min_hp ,pms)--分担伤害
            end
        end

        --if #self.summon_list > 0 or self.summon ~= nil then

        --end

        local force_add = pms.force
        
        if force_add == nil then

            local skill_card_prefab = "";
            if pms.skill_card ~= nil then
                skill_card_prefab = pms.skill_card.prefab;
            end

            if pms.attacker ~= nil then
                local xwbuff = self:getBuffWithType("Xuwu")
                if xwbuff ~= nil then
                    if pms.attacker.attr == 1 then
                        _hp = 0;
                    else
                        _hp = ((xwbuff.cfg.val + 100)/100.0)*_hp;
                    end
                end
                self:checkBeattackBuff(pms.attacker);
                --_hp = ((xwbuff.cfg.val + 100)/100.0)*_hp;
            end

            local gd = self:getBuffWithType("Gedang")
            
            local ign_gd = false
            if pms.attacker ~= nil then
                pms.attacker.last_hurt = self;
                self.last_attacker = pms.attacker;
                local buff_gd = pms.attacker:getBuffWithType("IgnoreGedang")
                if buff_gd ~= nil then
                    ign_gd = true;
                    --txt_gd = buff_gd.cfg.TiggerTxt
                end
            else
                self.last_attacker = nil
            end
            if gd ~= nil and not ign_gd then
                --be blocked
                _hp = 0;
                gd.count = -1;
                self:removeBuffs();
                EventDispatcher.instance():dispatchEvent("show_hero_effect", {hero_id = self.hero_id, info = gd.cfg.TiggerTxt})

            end

            
            local ly = self:getBuffWithType("Lingyu")
            if ly ~= nil then--减伤
                local rn = ly.reduce_num;
                _hp = _hp + rn;
                if _hp > 0 then
                    _hp = 0
                end
            end

            --免疫伤害
            if self:haveBuffWithType("immunityHurt") then
                _hp = 0
            end
            
            
            --免疫伤害
            if self.isObstacle then
                if self.blockBreak == 1 then
                    
                    _hp = -1
                else
                    _hp = 0
                end
            end
            
            if self.isBlock == 2 then
                _hp = -1
            end



            self:removeSpecialBuff()--解除隐身

            if pms.atkisBack == nil and pms.attacker ~= nil then--反击不充能
                self:addMana(GameConfig.tdmg_up)--受击充能
            end

            for k, buff in pairs(self.buffs) do --伤害前触发
                if buff.cfg.type == "BeforeTakeAttackSelfAddBuff" then
                    --if buff:isConditionSatisfy({attacker = pms.attacker}) then --条件是否符合
                        pms.releaser = self
                        pms.target = self
                        pms.attacker = pms.attacker
                        

                        self.battleLogic:initBuffTargets({
                            mself = self,
                            attacker = pms.attacker
                        })

                        self:addBuffWithBuff(buff, pms)
                        
                        self.battleLogic:initBuffTargets(nil)
                    --end
                else
                end
            end

            for atk_k, atk_buff in pairs(self.buffs) do
                if atk_buff.cfg.type == "AddTakeDmg" then --增加百分比伤害
                    _hp = math.ceil(_hp * ((100 + atk_buff.cfg.val) / 100.0))
                elseif pms.hurt_mode == "SG" and atk_buff.cfg.type == "AddTakeDmgSG" then
                    _hp = math.ceil(_hp * ((100 + atk_buff.cfg.val) / 100.0))
                elseif pms.hurt_mode == "AOE" and atk_buff.cfg.type == "AddTakeDmgAOE" then
                    _hp = math.ceil(_hp * ((100 + atk_buff.cfg.val) / 100.0))
                end
            end

            --end
            --print("_hp2:".._hp);
            local isCrit = false

            local haveNoCri = self:haveBuffWithType("NoCri")

            if pms.attacker ~= nil and not haveNoCri then--不暴击
                isCrit = pms.attacker:isCrit(self,pms)
            end

            if isCrit then
                
                
                local basa_buff = pms.attacker:getBuffWithType("BeforeCriSelfAddBuff")--暴击前给自己加buff
                if basa_buff ~= nil and _hp < 0 then
                    pms.attacker:addBuffWithBuff(basa_buff,{releaser = pms.attacker, target = pms.attacker})
                end

                --通过血量反推血量
                local nddmgbuff = pms.attacker:getBuffWithType("NoDefDmg")

                if nddmgbuff ~= nil then

                    --local my_def = 0;

                    --[[if pms.attacker.attr == 1 then
                        my_def = self:getDef1();
                    else
                        my_def = self:getDef2();
                    end
                    ]]
                    local nddmgbuff_val = 100
                    if nddmgbuff.cfg.val ~= nil then
                        nddmgbuff_val = nddmgbuff.cfg.val
                    end
                    local atker_atk = pms.attacker:getAtk();
                    _hp = -1*math.ceil(atker_atk*nddmgbuff_val/100.0)  --暴击伤害

                    if pms.skill_card ~= nil and pms.skill_card.val1 ~= nil then
                        _hp = math.ceil(_hp*pms.skill_card.val1/100.0)  --暴击伤害
                        if pms.skill_card.ex_dmg ~= nil then
                            _hp = _hp - pms.skill_card.ex_dmg
                        end
                    end

                    --local damage = math.ceil(atk * atk / (atk + def))

                end
                
                local crit_num = 1.5 + self.exCritNum/100;
                local cridmg = pms.attacker:getBuffWithType("CriDmg");
                if cridmg ~= nil then
                    crit_num = crit_num + (cridmg.cfg.val/100);
                end
                _hp = math.ceil(_hp * crit_num) --暴击伤害
                if pms.singleMana == nil then
                    pms.attacker:addMana(GameConfig.cri_up) --暴击加蓝
                else
                    pms.attacker.add_singlemana = GameConfig.cri_up --暴击只加蓝一次
                end
                

                EventDispatcher.instance():dispatchEvent("onHeroCrit", {hero = self, hp = _hp, prefab = skill_card_prefab})

                if _hp < 0 then
                        
                    local acri_buffs = pms.attacker:getBuffListWithType("AfterCriTarAddBuff");--暴击给敌人+buff
                    --if acri_buff ~= nil then
                    for acri_buffs_k,acri_buff in pairs(acri_buffs) do
                        pms.attacker:addBuffWithBuff(acri_buff,{releaser = pms.attacker, target = self})
                    end
                        
                    --end
                    local acsa_buffs = pms.attacker:getBuffListWithType("AfterCriSelfAddBuff")--暴击给自己加buff
                    for acsa_buffs_k,acsa_buff in pairs(acsa_buffs) do

                        if acsa_buff ~= nil then
                            pms.attacker:addBuffWithBuff(acsa_buff,{releaser = pms.attacker, target = pms.attacker})
                        end
                    end


                    local _AfterTakeCriSelfAddBuffs = self:getBuffListWithType("AfterTakeCriSelfAddBuff")--
                    for _AfterTakeCriSelfAddBuffs_k,_AfterTakeCriSelfAddBuff in pairs(_AfterTakeCriSelfAddBuffs) do
                        self:addBuffWithBuff(_AfterTakeCriSelfAddBuff,{releaser = self, target = self})
                    end
                end
                --[[
                if _AfterTakeCriSelfAddBuff ~= nil then
                    self:addBuffWithBuff(_AfterTakeCriSelfAddBuff,{releaser = self, target = self})
                end]]

                -- RndA8Attack
                
                
            else
                local attr = 1
                if pms.attacker ~= nil then
                    attr = pms.attacker.attr
                elseif pms.forceAttr ~= nil then
                    attr = pms.forceAttr
                end
                EventDispatcher.instance():dispatchEvent("onHeroHpReduce", {hero = self, hp = _hp, attr = attr , prefab = skill_card_prefab , rest_type = pms.rest_type})
            end

            

            local gx_buff = self:getBuffWithType("Genxing")
            local igngx = false
            if pms.attacker ~= nil then
                igngx = pms.attacker:haveBuffWithType("IgnoreGenxing")
            end
            --IgnoreGenxing
            if gx_buff ~= nil and -1*_hp > self.hp and not igngx then --根性， 死不了
                _hp = -1*self.hp + 1;


                
                EventDispatcher.instance():dispatchEvent("show_hero_effect", {hero_id = self.hero_id, info = gx_buff.TiggerTxt})

                local gxval2 = gx_buff.cfg.val2
                self.GenxingCount = self.GenxingCount + 1
                if gxval2 ~= nil and self.GenxingCount >= gxval2 then
                    gx_buff.count = -1;
                    self:removeBuffs();
                end

            end

            

            --Gedang
        --强制加血，扣血
        else
                
        end
        self.hp = self.hp + _hp;
        --EventDispatcher.instance():dispatchEvent("onHeroHpAdd", {hero = self, hp = _hp})




        
        if _hp < 0 then
            --_hp
            
            self.battleLogic:initBuffTargets({
                mself = self ,
                tar = pms.attacker,
                attaker = pms.attacker
            })
            
            if pms.attacker ~= nil then
                
                local afterdmgaddbuffs = pms.attacker:getBuffListWithType("AfterDmgAddBuff");--造成伤害后加buff
                for afterdmgaddbuff_k,afterdmgaddbuff_v in pairs(afterdmgaddbuffs) do
                    --afterdmgaddbuff_v
                    pms.attacker:addBuffWithBuff( afterdmgaddbuff_v ,{releaser = pms.attacker, target = self});
                end
            end

            --OnHitSputteringHurtA8
            --非溅射伤害
            --if pms.isSputter == nil then
                local sputterbuffs = self:getBuffListWithType("OnHitSputteringHurtA8");--溅射伤害
                for k,v in pairs(sputterbuffs) do
                    self:runSputteringHurtA8Mate(v,_hp,pms.sputter_tar);
                end
                --self:runSputteringHurtA8Mate
            --end
            
            self.battleLogic:initBuffTargets(nil)
            
        end

        --血量触发器
        self.battleLogic:onHeroHPChange(self.cfg_id , _hp)
        

        if force_add == nil then
            --统计DPS
            if pms.attacker~=nil and _hp<0 then
                pms.attacker:addDps(-_hp);
            end


            if pms.attacker ~= nil then

                self.battleLogic:initBuffTargets({
                    mself = self ,
                    tar = pms.attacker
                })

                local tgtaddbuffs = self:getBuffListWithType("AfterTakeAttackSelfAddBuff")
                for tgtaddbuffk,tgtaddbuff in pairs(tgtaddbuffs) do
                    self:addBuffWithBuff( tgtaddbuff ,{releaser = self, target = self});
                end
                self.battleLogic:initBuffTargets(nil)
            end
            
            if self.hp <= 0 then
                local cdsa = self:getBuffWithType("CancelDeathSelfAddBuff")
                if  cdsa ~= nil then
                    self.hp = 1;--不让死去
                    if cdsa.cfg.val == nil then
                        local _val2 = cdsa.cfg.val2;
                        if _val2 ~= nil then
                            local mhp = self:getMaxHP();
                            --self:addHp(math.ceil(  mhp * (_val2 / 100.0)))
                            self.hp = self.hp + math.ceil(  mhp * (_val2 / 100.0))

                            EventDispatcher.instance():dispatchEvent("show_hero_effect", {hero_id = self.hero_id, info = cdsa.cfg.TiggerTxt})
                        end
                    else
                        self:addBuffWithBuff(cdsa,{releaser = self, target = self})
                    end
                    cdsa.count = -1;
                    self:removeBuffs();
                    
                end
            end

            local hpChangeAddBuff = self:getBuffWithType("HPChangeAddBuff")
            if hpChangeAddBuff ~= nil and hpChangeAddBuff.cfg.val2 ~= nil and hpChangeAddBuff.cfg.val2 > self:getHPPercent() then
                self:addBuffWithBuff(hpChangeAddBuff,{releaser = self, target = pms.attacker})
                hpChangeAddBuff.count = -1;
                self:removeBuffs();
            end

            if pms.attacker ~= nil then
                self.battleLogic:initBuffTargets({
                    mself = self,
                    tar = pms.attacker,
                    heroB = self,
                    heroA = pms.attacker
                })
                for bfk, bufv in pairs(pms.attacker.buffs) do
                    if bufv.cfg.type == "Vampire" then --吸血
                        pms.attacker:addHp(math.ceil(-1 * _hp * (bufv.cfg.val*bufv.overlay / 100.0)) ,{} )
                    elseif bufv.cfg.type == "AfterKillSelfAddBuff" and self.hp <= 0 then --死后加buff
                        pms.attacker:addBuffWithBuff(bufv,{releaser = pms.attacker, target = pms.attacker})
                    elseif bufv.cfg.type == "SputteringHurt" then
                        self:runSputteringHurt(pms.attacker,_hp);
                    end
                end
                self.battleLogic:initBuffTargets(nil)
            end

            
            if pms.attacker ~= nil then
                
                local atkerVampire = self:getBuffWithType("atkerVampire");
                if atkerVampire ~= nil then
                    pms.attacker:addHp( math.ceil( -1*_hp*(atkerVampire.cfg.val*atkerVampire.overlay/100.0 ) ) , {})
                end
            end
            self:onNextTakeDmg()
            

        end
        
        if self.hp <= 0 then
            if pms.attacker ~= nil then
                --AfterKillSelfAddBuff
            end
        end
        --死亡动画
        --[[if (pms.hurttype == "fly") then
            self:onFly(
                pms.flytime,
                function()
                    if self.hp <= 0 then
                        self:onDead()
                    end
                end
            )
        else
        end]]

        if self.hp <= 0 then
            self:onDead()
        else
            self:onHit()
        end

    end

    if self.view ~= nil then
        self.view:KillHp()
    end

	return _hp    
end

function BattleHero:runSputteringHurtA8Mate(buff,hp,tar_from)
    --
    
    local tgts = self:getA8Teamate()
    for k,v in pairs(tgts) do
        --溅射伤害
        if v ~= tar_from then
            v:addHp( math.ceil( hp*buff.cfg.val/100.0 ),{isSputter = 1 , sputter_tar = self , attacker = self })

        end
        
    end
end

function BattleHero:runSputteringHurt(rls,hp)
    local tgts = {}
    if rls.y == self.y then --
        --self.tileManager:getTile(tile.x + tmp.x , tile.y + tmp.y)
        local x = self.x;
        local tt = self.tileManager:getTile(x , self.y + 1)
        if self.tileManager:isTileIllegal(tt) and tt.current ~= nil and tt.current.isEnemy == self.isEnemy then
            table.insert( tgts,tt )
        end
        local tb = self.tileManager:getTile(x , self.y - 1)
        if tb ~= nil and tb.current ~= nil and tb.current.isEnemy == self.isEnemy then
            table.insert( tgts,tb )
        end
    elseif rls.x == self.x then
        local y = self.y
        local tl = self.tileManager:getTile(self.x - 1, y )
        if self.tileManager:isTileIllegal(tl) and tl.current ~= nil and tl.current.isEnemy == self.isEnemy then
            table.insert( tgts,tl )
        end
        local tr = self.tileManager:getTile(self.x + 1 , y )
        if tr ~= nil and tr.current ~= nil and tr.current.isEnemy == self.isEnemy then
            table.insert( tgts,tr )
        end
    elseif rls.x - 1 == self.x and  rls.y - 1 == self.y then

        local st_tgts = { {x = rls.x , y = rls.y - 1} , { x = rls.x - 1 , y = rls.y } }
        for k,v in pairs(st_tgts) do
            local tl = self.tileManager:getTile(v.x, v.y )
            if self.tileManager:isTileIllegal(tl) and tl.current ~= nil and tl.current.isEnemy == self.isEnemy then
                table.insert( tgts,tl )
            end
        end
    elseif rls.x + 1 == self.x and  rls.y + 1 == self.y then

        local st_tgts = { {x = rls.x + 1, y = rls.y } , { x = rls.x , y = rls.y + 1 } }
        for k,v in pairs(st_tgts) do
            local tl = self.tileManager:getTile(v.x, v.y )
            if self.tileManager:isTileIllegal(tl) and tl.current ~= nil and tl.current.isEnemy == self.isEnemy then
                table.insert( tgts,tl )
            end
        end
    elseif rls.x - 1 == self.x and  rls.y + 1 == self.y then

        local st_tgts = { {x = rls.x - 1, y = rls.y } , { x = rls.x , y = rls.y + 1 } }
        for k,v in pairs(st_tgts) do
            local tl = self.tileManager:getTile(v.x, v.y )
            if self.tileManager:isTileIllegal(tl) and tl.current ~= nil and tl.current.isEnemy == self.isEnemy then
                table.insert( tgts,tl )
            end
        end
    elseif rls.x + 1 == self.x and  rls.y - 1 == self.y then

        local st_tgts = { {x = rls.x + 1, y = rls.y } , { x = rls.x , y = rls.y - 1 } }
        for k,v in pairs(st_tgts) do
            local tl = self.tileManager:getTile(v.x, v.y )
            if self.tileManager:isTileIllegal(tl) and tl.current ~= nil and tl.current.isEnemy == self.isEnemy then
                table.insert( tgts,tl )
            end
        end

    end

    for k,v in pairs(tgts) do
        --溅射伤害
        v.current:addHp(hp,{isSputter = 1 , sputter_tar = self})
    end

end

--dps
function BattleHero:addDps(_dps)

    if self.summonParent ~= nil then
        self.summonParent:addDps(_dps);
    else
        self.dps=self.dps+_dps;
        self.battleLogic:doStatistic(_dps, 1, self.isEnemy)
    end
end

--队友挂了
function BattleHero:onTeamMateDie(_hero)
    -- body

    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.type == "AfterAllyDeadSelfAddBuff" then

            if not _hero.isSummon then
                
                local attackpms = {releaser = self, target = self}
                self:addBuffWithBuff(_buff, attackpms) 
            end

        elseif _buff.cfg.type == "AfterSpecAllyAllDeadSelfAddBuff" and _buff.cfg.val2 == _hero.cfg_id then
            
            
            for k,bhero in pairs(self.battleLogic.heros) do
                local npc_count = 0
                if bhero ~= _hero then
                    if bhero.cfg_id == _hero.cfg_id then
                        npc_count = npc_count + 1
                    end
                end
                if npc_count == 0 then
                    self:addBuffWithBuff(_buff, {releaser = self, target = self})
                end
            end
        end

    end
end

--敌人挂了
function BattleHero:onEnemyMateDie(_hero)
    -- body
    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.type == "EmyDeadAddBuff" then
            local attackpms = {releaser = self, target = self}
            self:addBuffWithBuff(_buff, attackpms)
        end
    end
end

function BattleHero:onHit()
    -- body
    if self.view ~= nil then
        self.view:onHit()
    end
end

-- 角色飞起来
function BattleHero:onFly(flytime, onflyend)
    if self.view ~= nil then
        self.view:onFly(flytime, onflyend)
    end
end

function BattleHero:relive()
    if self.state ~= "dead" then
        return
    end
    self.state = "idle"
    self.hp = math.ceil( self:getMaxHP()/2.0 )
    self.battleLogic:reliveHeroToList(self)
    local tile = self.tileManager:getTile(self.x,self.y)
    tile:setCurrent(self)
    
    if self.view ~= nil then
        self.view:updateState()
        self.view:onRelive()
    end
end


function BattleHero:onDead(pms)
    if self.state == "dead" then
        return
    end

    --[[
    if pms ~= nil and pms.ignorebuff == true then
    else

        local deadswitchbuff = self:getBuffWithType("DeadWtichCfg")
        --不允许死亡
        if deadswitchbuff ~= nil then
            
            return
        end

    end
    ]]
    self.state = "dead" --死亡状态

    local isKeepCorpse = false
    --AfterDeadKillerAddBuff
    for k,buff in pairs(self.buffs) do
        if buff.cfg.type == "AfterDeadAllyAddBuff" then
            self:addBuffWithBuff(buff, {releaser = self, target = self })
        elseif buff.cfg.type == "AfterDeadKillerAddBuff" then
            if self.last_attacker ~= nil then
                self.last_attacker:addBuffWithBuff(buff, {releaser = self.last_attacker, target = self.last_attacker })
            end
        elseif buff.cfg.type == "DeadCasterAddBuff" then
            if buff.releaser ~= nil then
                self:addBuffWithBuff(buff, {releaser = self, target = buff.releaser })
            end
        elseif buff.cfg.type == "KeepCorpse" then
            isKeepCorpse = true
        end
    end


    --KeepCorpse

    
    
    --清理功能塔
    if self.isBlock == 2 then
        self.tileManager:clearLightHouseTile(self)
    end
    --BeforeDeadSelfAddBuff

    if self.genParent ~= nil then
        self.genParent:removeGenPhantomHero(self);
        self.genParent = nil
    end

    if self.summonParent ~= nil then
        self.summonParent:setSummonHero(nil)
        self.summonParent = nil
    end

    if self.parent ~= nil then
        self.parent:removeSummonList(self);
        self.parent = nil
    end

    self.battleLogic:onHeroDead(self)

    --AfterDeadAllyAddBuff

    
    local _tile = self:getMyTile()
    _tile:setCurrent(nil)

    if isKeepCorpse then

        --保留尸体
        _tile.corpse = self
        
        if self.view ~= nil then
            --保留尸体
            self.view:onDeadKeepCorpse()
        end
        
    else
        if self.view ~= nil then
            self.view:onDead()
        end
    end

end

function BattleHero:isDead()
    -- body
    return self.state == "dead"
end

--AfterPATarAddBuff
--[[
function BattleHero:getStageAttrFix(attr)
    local fixNum = 1;
    if self.isNPC and self.isEnemy then
        local cfg = StageConfig.instance():getCfgWithId(self.battleLogic.stageID)
        if cfg then
            fixNum = 1 + (cfg.AttrFix[attr] / 100)
        end
    end
    if fixNum < 0 then
        fixNum = 0
    end
    return fixNum
end
]]

function BattleHero:getAtk( return_org )
    -- body
    local atk = nil
    if self.attr == 1 then --属性类型
        atk = self:getAttack1()
    else
        atk = self:getAttack2()
    end
    if return_org then
        return atk;
    end

    return atk
end
--[[
function BattleHero:getDef( )
    local def = nil
    return def;
end]]

function BattleHero:getAttackTargetHp(_tgt,pms)
    

    --isHurt  是否开始打了， false 表示计算伤害
    if pms == nil then
        pms = {}
    end
    
    local atk = self:getAtk();
    local def = nil
    if self.attr == 1 then --属性类型
        --atk = self:getAttack1()
        local ign = self:haveBuffWithType("IgnoreAddDef1")
        def = _tgt:getDef1(nil,ign)
    else
        local ign = self:haveBuffWithType("IgnoreAddDef2")
        --atk = self:getAttack2()
        def = _tgt:getDef2(nil,ign)
    end

    if self.isMirror == true then
        atk = math.ceil( atk*0.5 ) --镜像攻击力为原有的30%
    end
    
    for k, buff in pairs(self.buffs) do
        local _type = buff:getEffectType()
        if _type == "SwapAtkDef" then --攻防转换
            --local tmp = atk;
            atk = self:getDef1();
            --def = tmp;
        end
    end
        

    local addatk = 0
    for k, _buff in pairs(self.buffs) do 
        if _buff.cfg.type == "IgnoreDef" then --破防BUFF
            def = 0 --防御变成0 
        end 
    end

    addatk = (addatk + 100) / 100.0 --攻击乘法

    atk = atk * addatk

    local damage = math.ceil(atk * atk / (atk + def))

    if self.hurt_add ~= 0 then
        damage = damage *  ((100 + self.hurt_add)/100.0)
    end
    if self.isEnemy == false and self.battleLogic.hurt_add ~= nil then
        damage = damage *  ((100 + self.battleLogic.hurt_add)/100.0)
    end

    local AddDmgToCasterBuff = _tgt:getBuffWithType("AddDmgToCaster")
    if AddDmgToCasterBuff ~= nil then --buff 减伤
        damage = math.ceil(damage * ( 100 + _buff:getVal() ) / 100)
    end

    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.type == "AddDmg" then --伤害加深
            damage = math.ceil(damage * ( 100 + _buff:getVal() ) / 100)
        elseif _buff.cfg.type == "Weak" then
            damage = math.ceil(damage * ( 100 + _buff:getVal() ) / 100)
        end
    end

    local hurtbuffs = self:getBuffListWithType("AddHurtWithDistance")
    for k,_buff in pairs(hurtbuffs) do
        damage = math.ceil(damage * ( 100 + ( _buff:getVal()*self:getTileDistance(_tgt.x , _tgt.y) ) ) / 100)
    end

    local my_ele = self:getEle()

    if pms ~= nil and pms.force_ele ~= nil then
        my_ele = pms.force_ele
    end

    local tar_ele = _tgt:getEle()
    local rest_type = 0
    local tmp_ele = 1
    if my_ele == 1 then
        if tar_ele == 2 then
            rest_type = 1
            tmp_ele = self:getEleDmgNum(pms)
        elseif tar_ele == 4 then
            rest_type = 2
            tmp_ele = GameConfig.dmg_coefficient2
        end
    elseif my_ele == 2 then
        if tar_ele == 3 then
            rest_type = 1
            tmp_ele = self:getEleDmgNum(pms)
        elseif tar_ele == 1 then
            rest_type = 2
            tmp_ele = GameConfig.dmg_coefficient2
        end
    elseif my_ele == 3 then
        if tar_ele == 4 then
            rest_type = 1
            tmp_ele = self:getEleDmgNum(pms)
        elseif tar_ele == 2 then
            rest_type = 2
            tmp_ele = GameConfig.dmg_coefficient2
        end
    elseif my_ele == 4 then
        if tar_ele == 1 then
            rest_type = 1
            tmp_ele = self:getEleDmgNum(pms)
        elseif tar_ele == 3 then
            rest_type = 2
            tmp_ele = GameConfig.dmg_coefficient2
        end
    elseif my_ele == 5 then
        if tar_ele == 6 then
            rest_type = 1
            tmp_ele = self:getEleDmgNum(pms)
        end
    elseif my_ele == 6 then
        if tar_ele == 5 then
            rest_type = 1
            tmp_ele = self:getEleDmgNum(pms)
        end
    end
    --EleDmgUp

    tmp_ele = tonumber(tmp_ele) or 1.5
    --PADmgUp
    if pms.from_skill == 1 then
        local PADmgUp = self:getBuffWithType("PADmgUp")
        if PADmgUp ~= nil then
            damage = damage + math.ceil(damage * PADmgUp.cfg.val/100.0)
        end
    end
    damage = math.ceil(damage * tmp_ele)

    


    --[[]]
    local skillupenable = false
    local SkillDmgUp = self:getBuffWithType("SkillDmgUp")

    if SkillDmgUp ~= nil and self:isBuffEnableWithAttackTypeAndEnableType(pms.from_skill,SkillDmgUp.cfg.val2) then
        skillupenable = true
    end

    if skillupenable then
        damage = damage + damage * SkillDmgUp:getVal()/100.0;
    end
    

    --tar_ele
    local ele_defups = _tgt:getBuffListWithType("EleDefUp")
    local max_eledef = 0
    for k,def_up in pairs(ele_defups) do
        if def_up.cfg.val2 == my_ele then
            max_eledef = math.max(max_eledef,def_up.cfg.val)
        end
    end

    damage = math.ceil(damage * (100 - max_eledef)/100.0 )

    local extra_info = {}--额外信息
    local eleShieldBuff = _tgt:getBuffWithType("EleShield");
    if eleShieldBuff ~= nil then
        if self:isEleShieldEnable(eleShieldBuff  , my_ele ) then
            extra_info.shieldbuff = 1
            --extra_info.shieldbuff = 1
        else
            damage = math.floor( damage * (100 - eleShieldBuff.cfg.val2)/100.0 )--异质护盾
            
        end
    end
    
    return damage,rest_type,extra_info

end

function BattleHero:isEleShieldEnable(eleShieldBuff,ele)
    if eleShieldBuff.cfg.val == -1 then
        return true;
    end
    if eleShieldBuff.cfg.val == 0 then
        return false;
    end

    local tmp = self:getElementRelation(eleShieldBuff.cfg.val , ele )
    if tmp == 2 then
        return true;
    end
    if eleShieldBuff.cfg.val == 5 and ele == 6 then
        return true
    end
    if eleShieldBuff.cfg.val == 6 and ele == 5 then
        return true
    end
    return false;
end


function BattleHero:getElementRelationByTarget(target)
    local myEle = self:getEle()
    local tarEle = target:getEle()
    return self:getElementRelation(myEle, tarEle)
end

function BattleHero:getElementRelationByElement(element)
    local myEle = self:getEle()
    local tarEle = element or 0
    return self:getElementRelation(myEle, tarEle)
end


--1 无克制， 2被克制， 3克制
function BattleHero:getElementRelation(myEle, tarEle)
    if myEle == 0 then
        return 1
    elseif myEle == 1 then
        if tarEle == 2 then
            return 3
        elseif tarEle == 4 then
            return 2
        end
    elseif myEle == 2 then
        if tarEle == 3 then
            return 3
        elseif tarEle == 1 then
            return 2
        end
    elseif myEle == 3 then
        if tarEle == 4 then
            return 3
        elseif tarEle == 2 then
            return 2
        end
    elseif myEle == 4 then
        if tarEle == 1 then
            return 3
        elseif tarEle == 3 then
            return 2
        end
    elseif myEle == 5 then
        if tarEle == 6 then
            return 3
        end
    elseif myEle == 6 then
        if tarEle == 5 then
            return 3
        end
    end

    return 1
end

function BattleHero:getEleDmgNum(pms)
    local num = GameConfig.dmg_coefficient1
    --EleDmgUp
    if pms ~= nil then
        local buffeledmgup = self:getBuffWithType("EleDmgUp")
        
        if buffeledmgup ~= nil then
            if self:isBuffEnableWithAttackTypeAndEnableType(pms.from_skill,buffeledmgup.cfg.val2) then
                num = num + buffeledmgup.cfg.val/100.0
            end
            -- 1 普攻 , 2 技能 , 3 终极技能
            -- 0-普攻 1-专属 2-君临 3-专属&君临 4-全部
            --[[if buffeledmgup.cfg.val2 == 0 then
                if pms.from_skill == 1 then
                    num = num + buffeledmgup.cfg.val/100.0
                end
            elseif buffeledmgup.cfg.val2 == 1 then
                if pms.from_skill == 2 then
                    num = num + buffeledmgup.cfg.val/100.0
                end
            elseif buffeledmgup.cfg.val2 == 2 then
                if pms.from_skill == 3 then
                    num = num + buffeledmgup.cfg.val/100.0
                end
            elseif buffeledmgup.cfg.val2 == 3 then
                if pms.from_skill == 3 or pms.from_skill == 2 then
                    num = num + buffeledmgup.cfg.val/100.0
                end
            elseif buffeledmgup.cfg.val2 == 4 then
                num = num + buffeledmgup.cfg.val/100.0
            end]]
            
        end 
    end

    return num
end


function BattleHero:getTileDistance(_x , _y)
    local x = math.abs(self.x - _x);
    local y = math.abs(self.y - _y);
    return x + y
end

function BattleHero:beforeAttack(_tgt , pms)
    -- body

    for k, _buff in pairs(self.buffs) do
        --BeforeAttackSelfAddBuff
        if _buff.cfg.type == "BeforeAttackSelfAddBuff" then --平A前给自己加buff
            local bkpms = {releaser = self, target = self}

            self.battleLogic:initBuffTargets({
                mself = self,
                tar = _tgt
            })

            self:addBuffWithBuff(_buff, bkpms)

            self.battleLogic:initBuffTargets(nil)
        elseif _buff.cfg.type == "BeforeAttackTarAddBuff"  then

            self.battleLogic:initBuffTargets({
                mself = self,
                tar = _tgt
            })
            local bkpms = {releaser = self, target = _tgt}

            if pms ~= nil and self:isBuffEnableWithAttackTypeAndEnableType( pms.from_skill , _buff.cfg.val2 )   then
                self:addBuffWithBuff(_buff, bkpms)
                --[[
                if pms.from_skill == 1 and (_buff.cfg.val2 == 0 or _buff.cfg.val2 == 4) then
                    


                    self:addBuffWithBuff(_buff, bkpms)

                elseif pms.from_skill == 2 and (_buff.cfg.val2 == 1 or _buff.cfg.val2 == 3 or _buff.cfg.val2 == 4) then

                    self:addBuffWithBuff(_buff, bkpms)

                elseif pms.from_skill == 3 and (_buff.cfg.val2 == 2 or _buff.cfg.val2 == 3 or _buff.cfg.val2 == 4) then

                    self:addBuffWithBuff(_buff, bkpms)

                end
                ]]


            end
            


            --self:addBuffWithBuff(_buff, bkpms)

            self.battleLogic:initBuffTargets(nil)
        end
    end
end

function BattleHero:addBuffToList(nbuff)

    --障碍物不加BUFF
    if self.force_nobuff then
        return
    end
    if nbuff.cfg.TeamCond ~= nil and nbuff.cfg.TeamCond ~= "" and nbuff.target == self then
        self.battleLogic:addTeamBuff(nbuff)
    end

    --如果有免疫眩晕， 眩晕就加不上
    if nbuff.cfg.type == "Stun" and self:haveBuffWithType("NoStun") then
        return;
    end

    if nbuff.cfg.type == "Genxing" and self:haveBuffWithType( "GenxingCancel") then
        return;
    end

    if nbuff.cfg.buff_show_type ~= "immediately" then
        local initdebuff = self:getBuffWithType("InitDebuffCount")
        if initdebuff ~= nil then
            local _tag = self:getByffTagWithTag(initdebuff.cfg.val2);
            local rs = string.find(nbuff.cfg.tag,_tag)
            if rs then
                nbuff.count = initdebuff.cfg.val;
            end
        end
        
        local haveAddBuffCount = self:getBuffWithType("AddBuffCount");
        if haveAddBuffCount ~= nil then
            local _tag = self:getByffTagWithTag(haveAddBuffCount.cfg.val2);
            local rs = string.find(nbuff.cfg.tag,_tag)
            if rs then
                nbuff.count = nbuff.count + haveAddBuffCount.cfg.val;
            end
        end
        --AddBuffCount
    end

    --buff 移除
    if not self.battleLogic:isBuffEnable(nbuff.cfg.id) then
        return;
    end
    for k,ibuff in pairs(self.buffs) do
        if ibuff.cfg.type == "ImmuneBuff" then --免疫buff
            if ibuff.cfg.val ~= nil then --免疫值
                if ibuff.cfg.val == nbuff.cfg.id then
                    return;
                end
            end
            if ibuff.cfg.concern_type ~= "" then
                if ibuff.cfg.concern_type == nbuff.cfg.type then
                    return;
                end
            end
        --免疫buff类型
        elseif ibuff.cfg.type == "ImmuneBuffType" then
            local _tag = self:getByffTagWithTag(ibuff.cfg.val);
            local rs = string.find(nbuff.cfg.tag,_tag)
            if rs then
                return;
            end
        end
    end

    table.insert(self.buffs, nbuff);


    EventDispatcher.instance():dispatchEvent("onNewBuffAdd", {buff = nbuff})

    if nbuff.cfg.type == "ModCost" or nbuff.cfg.type == "AllModCost" then

        EventDispatcher.instance():dispatchEvent("refreshCost" )

    end
    if nbuff.cfg.type == "AddUPMax" then
        EventDispatcher.instance():dispatchEvent("OnManaUpMaxChange" )
    end


    
    self:onNewBuffToBuffList(nbuff)

    self.battleLogic:checkAttr()
end

function BattleHero:onNewBuffToBuffList(nbuff)
    
    local AddBuffAftBuffs = self:getBuffListWithType("AddSelfBuffAftBuff")
    for AddBuffAftBuffK,AddBuffAftBuffVal in pairs(AddBuffAftBuffs) do
        --_tgt:addBuffWithBuff( tgtaddbuff ,{releaser = _tgt, target = _tgt});
        if AddBuffAftBuffVal.cfg.val2 == nbuff.cfg.id then
            self.battleLogic:initBuffTargets({
                mself = self
            })
            self:addBuffWithBuff(AddBuffAftBuffVal , {releaser = self, target = self})
            self.battleLogic:initBuffTargets({
                nil
            })
        end
    end

end

function BattleHero:getByffTagWithTag( _tag )
    -- body
    local str_tag = "empty_tag"
    if _tag == 12 then
        str_tag = "Mabi"
    elseif _tag == 11 then
        str_tag = "Debuff"
    elseif _tag == 10 then
        str_tag = "Buff"
    end
    return str_tag
end

function BattleHero:getBuffsWithTag( _tag )
    local str_tag = self:getByffTagWithTag( _tag ) 
    local buffs = {}
    for k, _buff in pairs(self.buffs) do
        local rs = string.find(_buff.cfg.tag,str_tag)
        if rs then
            table.insert( buffs,_buff )
        end
    end
    return buffs;
end

function BattleHero:getBuffsWithTagStr( _tag )
    local str_tag = _tag
    local buffs = {}
    for k, _buff in pairs(self.buffs) do
        local rs = string.find(_buff.cfg.tag,str_tag)
        if rs then
            table.insert( buffs,_buff )
        end
    end
    return buffs;
end


function BattleHero:getDebuffCount()
    return #self:getBuffsWithTagStr( "Debuff")
end

function BattleHero:getBuffCount()
    return #self:getBuffsWithTagStr( "Buff")
end

function BattleHero:haveBuffWithTagStr(str_tag)

    for k, _buff in pairs(self.buffs) do
        local rs = string.find(_buff.cfg.tag,str_tag)
        if rs then
            return true;
        end
    end
    return false;
end

function BattleHero:haveBuffWithTag(_tag)
    local str_tag = self:getByffTagWithTag( _tag ) 
    
    --[["empty_tag"
    if _tag == 12 then
        str_tag = "Mabi"
    end]]
    for k, _buff in pairs(self.buffs) do
        local rs = string.find(_buff.cfg.tag,str_tag)
        if rs then
            return true;
        end
    end
    return false;
end

function BattleHero:haveBuffWithType( _type)
    
    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.type == _type then --有没有BUFF
            return true;
        end
    end
    return false;
end

function BattleHero:getBuffWithID(_id)
    -- body
    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.id == _id then --有没有BUFF
            return _buff;
        end
    end
    return nil;
end

function BattleHero:getBuffWithType(_type)
    
    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.type == _type then --有没有BUFF
            return _buff;
        end
    end
    return nil;
end

function BattleHero:getBuffListWithType(_type)
    local list = {}
    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.type == _type then --有没有BUFF
            --return _buff;
            table.insert( list,_buff )
        end
    end
    return list;
end

--目标， 结束回调， 合击参数， 回手参数
function BattleHero:attackTarget(_tgt, onend, isAssist, isBack , attack_val )
    -- body
    --CounterRepel
    self:cleanOnceBuff()
    _tgt:cleanOnceBuff()

    if attack_val == nil then
        attack_val = 1;
    end
    self.last_attack_target = _tgt;
    if not isBack then
        self:removeSpecialBuff()--解除隐身
    end
    


    --回手  合击 不加能量
    if isBack == nil and isAssist == nil then
        self:addMana(GameConfig.pinga_up)
    end

    --合击不消耗次数和步数
    if isAssist == nil and isBack == nil and self.un_attackable == nil then
        self._isAttackTime = self._isAttackTime - 1 --不能再攻击了
        self:setMove(false) --不能再走了
    end

    --SelfAddUP AfterPASelfAddBuff
    --[[local add_up_buff = self:getBuffWithType("SelfAddUP");
    if add_up_buff ~= nil then
        local isCond = Buff:checkCondition( add_up_buff.cfg.cond ,  {target=_tgt})
        if isCond then
            print("add up buff self add up")
            self:addMana(add_up_buff.cfg.val)
        end
    end]]
    local isMiss = false;
    local blindBuff = self:getBuffWithType("Blind")
    if blindBuff ~= nil then
        local missPct = blindBuff:getVal();
        local _missrnd = BattleRand.randInt(0,  100)
        if _missrnd <= missPct then
            -- body
            isMiss = true;
        end

    end

    local isOnHurtEnd = false;
    local isOnEndEnd = false;
    
    local onhurt = function()
        if isOnHurtEnd then
            return;--不允许重复执行
        end
        isOnHurtEnd = true;

        if not isMiss then --miss
            -- body

            for k, _buff in pairs(self.buffs) do
                if _buff.cfg.type == "BeforePASelfAddBuff" and not isBack then --平A前给自己加buff
                    
                    self.battleLogic:initBuffTargets({
                        mself = self,
                        tar = _tgt
                    })
                    local attackpms = {releaser = self, target = _tgt}
                    self:addBuffWithBuff(_buff, attackpms)
                    
                    self.battleLogic:initBuffTargets(nil)
                end
            end
            

            local _addhp,_rest_type ,_extra_info = self:getAttackTargetHp(_tgt , { from_skill = 1 } );
            _addhp = math.ceil(  -1 * _addhp * attack_val )

            local _hp = _tgt:addHp(_addhp, {attacker = self , atkisBack = isBack , rest_type = _rest_type , extra_info = _extra_info , hurt_mode = "SG"})
            --RndA8Attack
            
            if isBack then
                local _CounterRepel = self:getBuffWithType("CounterRepel")
                if _CounterRepel ~= nil then
                    _tgt.repel = {rx=self.x,ry=self.y, val=_CounterRepel.cfg.val}  --反击击退
                end
            else

            end
            EventDispatcher.instance():dispatchEvent("onCommonAttack", {attacker = self, target = _tgt, isAssist = isAssist, isBack = isBack, val = _hp})
        else

            EventDispatcher.instance():dispatchEvent("onMiss", {hero = _tgt})
        end


    end
    --AfterPAAddBuff
    local onattack_end = function()
        if isOnEndEnd then--不允许重复执行
            return;
        end
        isOnEndEnd = true;
        
        onhurt()--如果 onhurt 未执行， 这里必须先执行

        -- isAssist, isBack
        if not isMiss then

            for k, _buff in pairs(self.buffs) do
                if _buff.cfg.type == "AfterPATarAddBuff" and not isBack then --平A后给他加buff
                    
                    self.battleLogic:initBuffTargets({
                        mself = self,
                        tar = _tgt
                    })
                    local attackpms = {releaser = self, target = _tgt}
                    self:addBuffWithBuff(_buff, attackpms)
                    
                    self.battleLogic:initBuffTargets(nil)
                    
                elseif _buff.cfg.type == "AfterPASelfAddBuff" and not isBack then --平A后给自己 
                    
                    self.battleLogic:initBuffTargets({
                        mself = self,
                        tar = _tgt
                    })
                    self:addBuffWithBuff( _buff ,{releaser = self, target = _tgt });
                    self.battleLogic:initBuffTargets(nil)
                    
                elseif _buff.cfg.type == "AfterAttackTarAddBuff" and not isBack then
                    
                    self.battleLogic:initBuffTargets({
                        mself = self,
                        tar = _tgt
                    })
                    self:addBuffWithBuff(_buff,{releaser = self, target = _tgt })
                    self.battleLogic:initBuffTargets(nil)
                elseif _buff.cfg.type == "AfterCounterAttackerAddBuff" and isBack then
                    self.battleLogic:initBuffTargets({
                        mself = self,
                        tar = _tgt
                    })
                    _tgt:addBuffWithBuff(_buff,{releaser = self, target = _tgt })
                    self.battleLogic:initBuffTargets(nil)
                end
            end

            if not isBack then
                
                local AfterTakePASelfAddBuff_tgtaddbuffs = _tgt:getBuffListWithType("AfterTakePASelfAddBuff")
                for tgtaddbuffk,tgtaddbuff in pairs(AfterTakePASelfAddBuff_tgtaddbuffs) do
                    _tgt:addBuffWithBuff( tgtaddbuff ,{releaser = _tgt, target = _tgt});
                end
            end


            --[[local tgtaddbuffs = _tgt:getBuffListWithType("AfterTakeAttackSelfAddBuff")
            for tgtaddbuffk,tgtaddbuff in pairs(tgtaddbuffs) do
                _tgt:addBuffWithBuff( tgtaddbuff ,{releaser = _tgt, target = _tgt});
            end]]


        end

        self:onNextAtk();
        


        --AfterTakeAttackSelfAddBuff

        --self:onNextDmgSkill();

        self:onNextPA();

        
        

        self:executeMoving()--测位移
        --_tgt:executeMoving()--测位移
        local old_heros = {}
        
        for k, h in pairs(self.battleLogic.heros) do
            table.insert(old_heros , h)
        end
        for k, h in pairs(old_heros) do
            h:executeMoving() --目标执行移动相关操作
        end
        --[[
        for k,v in pairs(self.battleLogic.heros) do
            v:executeMoving()
        end]]
        

        if onend ~= nil then
            onend()
        end
    end

    if not isBack then
        self:beforeAttack(_tgt, {from_skill = 1})
    end
    

    if self.view == nil then
        self.battleLogic:addCallbackFunc(onhurt)
        self.battleLogic:addCallbackFunc(onattack_end)
    else
        self.view:playAttackAnim(_tgt, onhurt, onattack_end, isAssist, isBack)
    end
end


function BattleHero:cleanOnceBuff()
    --self.cleanOnceBuffList["OnceBuff"..org_buff.no] = true
    self.cleanOnceBuffList = {}
end

function BattleHero:isOnceBuffReleased(buffno)
    if buffno == nil then
        return false
    end
    local key = "OnceBuff"..buffno
    if self.cleanOnceBuffList[key] then
        return true
    end
    return false
end

function BattleHero:checkBeattackBuff(_attacker)
    
    for k,_buff in pairs(self.buffs) do
        --TakeAttackAtkerAddBuff
        if _buff.cfg.type == "TakeAttackAtkerAddBuff" then
            --
            self:addBuffWithBuff(_buff,{releaser = self , target = _attacker })
        end
    end
end

function BattleHero:onNextAtk( )
    for k, _buff in pairs(self.buffs) do
        _buff:onNextAtk()
    end
    self:removeBuffs()
end


function BattleHero:onNextDmgSkill( )
    for k, _buff in pairs(self.buffs) do
        _buff:onNextDmgSkill()
    end
    self:removeBuffs()
end

function BattleHero:onNextPA( )
    for k, _buff in pairs(self.buffs) do
        _buff:onNextPA()
    end
    self:removeBuffs()
end

function BattleHero:onNextTakeDmg()
    -- body
    for k, _buff in pairs(self.buffs) do
        _buff:onNextTakeDmg()
    end
    self:removeBuffs()
end

function BattleHero:onRoundEnd()
    if self:isDead() then
        return
    end

    for k, _buff in pairs(self.buffs) do
        _buff:onRoundEnd()
        --RoundEndSelfAddBuff

    end
    local RoundEndBackToPosBuff = self:getBuffWithType("RoundEndBackToPos")
    if RoundEndBackToPosBuff ~= nil then
        local org_x = RoundEndBackToPosBuff.cache_pos.x
        local org_y = RoundEndBackToPosBuff.cache_pos.y
        local org_tile = self.tileManager:getTile(org_x,org_y)
        --老地方可以呆着
        if org_tile:isStayAble() then
            self:tpToTarget(org_tile,nil,true)
        end
    end

    


    local rsbffs = self:getBuffListWithType("RoundEndSelfAddBuff")

    for k,rsv in pairs(rsbffs) do
        self:addBuffWithBuff(rsv,{releaser = self , target = self});
    end

    self:removeBuffs()
    

end

function BattleHero:onRoundStart()
    if self:isDead() then
        return
    end


    self:addMana( GameConfig.round_up );
    --RoundStartSelfAddBuff

   

    for k,mbuff in pairs(self.buffs) do
        if mbuff.cfg.type == "RoundStartA8AllyAddBuff" then
            local stgts = self:getA8Teamate()
            for tk,tgtv in pairs(stgts) do
                tgtv:addBuffWithBuff(mbuff,{releaser = self , target = tgtv});
            end
        end
    end

    --RoundStartA8AllyAddBuff

    if self.isBlock ~= 3 then
        for cdk,cdv in pairs(self.skill_cd) do--每回合开始 cd - 1
            self.skill_cd[cdk] = cdv - 1;
        end
    end

    for k, _buff in pairs(self.buffs) do
        --_buff:onRoundStart()

        if _buff.cfg.type == "Regen" or _buff.cfg.type == "HealOverTime"  then --加血
            local max_hp = 0
            if _buff.cfg.type == "Regen" then
                max_hp = self:getMaxHP()
            else
                if _buff.fix_attack == nil then
                    _buff.fix_attack = _buff.releaser:getAtk()
                end
                max_hp = _buff.fix_attack
            end
            local _hp = math.ceil(max_hp * ((_buff.cfg.val) / 100.0))
            self:addHp(_hp, nil)
        elseif _buff.cfg.type == "RoundStartForceAddHp" then
            
            local max_hp = self:getMaxHP()
            local _hp = math.ceil(max_hp * ((_buff.cfg.val) / 100.0) * _buff:getOverLay() )
            local val = self:addHp(_hp, {force = 1})
            
        elseif _buff.cfg.type == "Burn" then --灼烧 
            self:executeBurnBuff(_buff);
        end
        --self:doexecuteBuff( _buff );
    end
    for k, _buff in pairs(self.buffs) do
        _buff:onRoundStart()
    end

    local rsbuffs = self:getBuffListWithType("RoundStartSelfAddBuff");
    for k,rsbuff in pairs(rsbuffs) do
        --RoundStartSelfAddBuff
        self.battleLogic:initBuffTargets({
            mself = self,
            tar = self
        })
        self:addBuffWithBuff(rsbuff,{releaser = self , target = self })
        self.battleLogic:initBuffTargets(nil)
    end

    local rs_addbuffs = self:getBuffListWithType("RoundStartAddBuff");
    for k,rsbuff in pairs(rs_addbuffs) do
        
        self.battleLogic:initBuffTargets({
            mself = self,
            tar = self
        })
        self:addBuffWithBuff(rsbuff,{releaser = self , target = self })
        
        self.battleLogic:initBuffTargets(nil)
    end

    self:removeBuffs()
end

function BattleHero:executeBurnBuff(_buff)
    -- body
    local haveImmuneBuff = self:haveBuffWithType("ImmuneBuff")
    if not haveImmuneBuff then
        local max_hp = self:getMaxHP()
        local _hp = math.ceil(max_hp * ((_buff.cfg.val) / 100.0))
        self:addHp(-1*_hp, {isPct = 1})
    end
end

function BattleHero:onAnyNextSkill( )
    for k,bhero in pairs(self.battleLogic.heros) do

        if bhero.isEnemy == self.isEnemy then
            --[[local allmodcost = bhero:getBuffWithType("AllModCost");
            if allmodcost ~= nil then
                base_cost = base_cost + allmodcost.cfg.val
            end]]

            for k,buff in pairs(bhero.buffs) do
                buff:onAnyNextSkill();
            end

            bhero:removeBuffs();

        end

    end
end

function BattleHero:onNextSkill(skill_card, targets) --释放完技能后执行
    
    
    self.battleLogic:initBuffTargets({
        mself = self,
        tar = self,
        skiltgts = targets
    })
    for k, _buff in pairs(self.buffs) do
        --[[if _buff.cfg.type == "SpecSkillAddBuff" then
            print('_buff.cfg.type == "SpecSkillAddBuff"');
        end]]
        if _buff.cfg.type == "AfterSkillSelfAddBuff" and not skill_card.isCom  then
            local pms = {}
            pms.releaser = self
            pms.target = self
            self:addBuffWithBuff(_buff, pms)
        elseif (_buff.cfg.type == "SpecSkillAddBuff" and tonumber( skill_card.cfg.prefab ) == _buff.cfg.val2) then
            local pms = {}
            pms.releaser = self
            
            local _tgt = nil
            for k, v in pairs(targets) do--先找非自己
                if v.current ~= nil and v.current.hero_id ~= self.hero_id then
                    _tgt = v.current
                end
            end

            if _tgt == nil then
                for k, v in pairs(targets) do--再自己     
                    if v.current ~= nil then
                        _tgt = v.current
                    end
                end
            end

            pms.target = _tgt
            pms.tgts = targets;--所有目标
            self:addBuffWithBuff(_buff, pms)
        elseif (_buff.cfg.type == "SpecSkillAllEnemyAddBuff" and tonumber( skill_card.cfg.prefab ) == _buff.cfg.val2) then
            for k, _t in pairs(targets) do--先找非自己
                local _hero = _t.current;
                
                if _hero ~= nil and _hero.isEnemy ~= self.isEnemy then
                    
                    self.battleLogic.buff_target.rlser = self;
                    self.battleLogic.buff_target.enemy = _hero;

                    local pms = {}
                    pms.releaser = self
                    pms.target = _hero
                    pms.tgts = targets;--所有目标
                    self:addBuffWithBuff(_buff, pms)
                end
            end
        elseif (_buff.cfg.type == "AfterSkillTarAddBuff") then
            local from_skill = 2
            if skill_card.isUT then
                from_skill = 3
            end
            if self:isBuffEnableWithAttackTypeAndEnableType(from_skill,_buff.cfg.val2) then
                local pms = {}
                pms.releaser = self
                pms.target = _hero
                pms.tgts = targets;--所有目标
                self:addBuffWithBuff(_buff, pms)
            end
        end

        _buff:onNextSkill(skill_card)
    end
    
    self.battleLogic:initBuffTargets(nil)
    self:removeBuffs()
end

function BattleHero:removeBuffWithID(_id)
    
    for k,_buff in pairs(self.buffs) do
        if _buff.cfg.id == _id then
            _buff.count = -1;
        end
    end
    self:removeBuffs()
end

function BattleHero:removeBuffs()
    -- body
    local remove_list = {}
    for k, _buff in pairs(self.buffs) do
        if _buff:getCount() <= 0 then
            table.insert(remove_list, _buff)
        end
    end

    
    self:removeTarBuffs(remove_list)
--[[
    for k, v in pairs(remove_list) do
        for _k, _buff in pairs(self.buffs) do
            if v.no == _buff.no then

                -- AfterRemoveBuffSelfAddBuff

                table.remove(self.buffs, _k)

                local remove_bf_adds = self:getBuffListWithType("AfterRemoveBuffSelfAddBuff") 
                for i=1,#remove_bf_adds do
                    local remove_bf_add = remove_bf_adds[i];
                    
                    if remove_bf_add ~= nil and remove_bf_add.cfg.val2 == v.cfg.id then
                        self:addBuffWithBuff(remove_bf_add,{releaser = self , target = self })
                    end
                end
                
                EventDispatcher.instance():dispatchEvent("onBuffRemove", {no = _buff.no, buff = _buff})
                if _buff.cfg.del_buff ~= nil then
                    --del_buff
                    local del_buff_cfg = BuffConfig.instance():getCfgWithId(_buff.cfg.del_buff)
                    self:executeBuff({skillcfg = nil, buff_cfg = del_buff_cfg, rlser = self}, 1)
                end

                if _buff.cfg.type == "ModCost" or _buff.cfg.type == "AllModCost" then

                    EventDispatcher.instance():dispatchEvent( "refreshCost" )
                end

                if _buff.cfg.type == "AddUPMax" then
                    EventDispatcher.instance():dispatchEvent("OnManaUpMaxChange" )
                end

            end
        end
    end
    ]]
end

--传入技能配置 ， buff配置 ， buff 下标（用于额外参数） releaser 是谁释放的  buff_from 1 表示从buff 来  nil 表示
function BattleHero:executeBuff(pms, buff_from,org_buff)
    --local  ,  skill_cfg , buff_cfg ,idx , _releaser
    --{tgts = targets, skillcfg = skill_card.cfg , buff_cfg = buffCfg, idx = _k , rlser = releaser }\
    if pms.buff_cfg == nil then
        return
    end
    local currentBuff = self:findBuffWithId(pms.buff_cfg.id)

    local next_id = self.battleLogic:getNextBuffId()

        
    local _buff =
        Buff:New(
        {
            cfg = pms.buff_cfg,
            skill = pms.skillcfg,
            buff_idx = pms.idx,
            no = next_id,
            target = self,
            target_logic = self.battleLogic,
            releaser = pms.rlser,
            tgts = pms.tgts,
            release_pos = pms.release_pos,
            base_layer = pms.force_layer
        }
    )
    --_buff.totgt = pms.totgt

    local firstTgt = nil
    if pms.tgts ~= nil and #pms.tgts>=1 then
        --firstTgt = pms.tgts[1].current
        for i=1,#pms.tgts do
            local pmstgt = pms.tgts[i];
            if pmstgt.current ~= nil then
                firstTgt = pmstgt.current;
                break;
            end
        end
    end

    local releaseEnable = false
    local conds = {target = firstTgt , releaser = pms.rlser }
    if conds.releaser == nil then
        conds.releaser = pms.releaser
    end
    conds.attacker = pms.attacker
    conds.tar = _buff.target;
    conds.totgt = pms.totgt
    
    if buff_from == 1 then --来自buff
        --releaseEnable = _buff:isConditionSatisfy(conds)
        if org_buff ~= nil then
            releaseEnable = org_buff:isConditionSatisfy(conds)
        else
            releaseEnable = true;
        end
    else --来自技能等
        releaseEnable = _buff:isReleaseConditionSatisfy(conds)
    end

    if releaseEnable then
        --EventDispatcher.instance():dispatchEvent("onNewBuffAdd", {buff = _buff})
        --table.insert(self.buffs, _buff)

        
        if currentBuff == nil or _buff.cfg.single_hold == 1 then
            --if _buff.overlay > 0 then
                if _buff.cfg.group ~= nil and _buff.cfg.group_weight ~= nil then
                    local groupbuff = self:getBuffWithGroupId(_buff.cfg.group)
                    if groupbuff ~= nil then
                        if groupbuff.cfg.group_weight < _buff.cfg.group_weight then
                            groupbuff.cfg = _buff.cfg
                        end
                        return
                    end
                    
                end


                if org_buff ~= nil then
                    self.cleanOnceBuffList["OnceBuff"..org_buff.no] = true
                    local parent_layer = org_buff:getSubBuffLayer()
                    if parent_layer > 0 then
                        _buff:addOverLay(parent_layer)    
                    end
                    
                end
                self:addBuffToList(_buff)
            --end
                
            --if _buff.cfg.buff_show_type == "immediately" or _buff.cfg.type == "AddHPMax" or _buff.cfg.type == "AddHPMaxPCT" then
            if self:isBuffTypeIsImmediately(_buff) then
                self:immediatelyExecute(_buff) --立即执行
            end

            
        else
            local _layer = pms.force_layer;
            if _layer == nil then
                _layer = 1
            end
            _layer = _layer + currentBuff:getExLayer()
            --if _layer > 0 then
                currentBuff:addOverLay(_layer)
            --end
            _buff = currentBuff
        end 
        --EventDispatcher.instance():dispatchEvent("onNewBuffAdd", {buff = _buff})
    end

end


function BattleHero:isBuffTypeIsImmediately(_buff)
    if _buff.cfg.buff_show_type == "immediately" or _buff.cfg.type == "AddHPMax" or _buff.cfg.type == "AddHPMaxPCT" then
        return true
    end
    return false
end

function BattleHero:haveSkillWithId(_id)
    for k,v in pairs(self.skills) do
        if v == _id then
            return true;
        end
    end
    
    for k,v in pairs(self.passive) do
        if v == _id then
            return true;
        end
    end
    return false;
end

function BattleHero:getMySortPos(releaser , tgts)
    local _x = releaser.x;

    if _x < self.x then
        local num = 0;
        for k,tgt_tile in pairs(tgts) do
            if tgt_tile.current ~= nil and tgt_tile.x < self.x then
                num = num + 1;
            end
        end
        return num + 1;
    else
        
        local num = 0;
        for k,tgt_tile in pairs(tgts) do
            if tgt_tile.current ~= nil and tgt_tile.x > self.x then
                num = num + 1;
            end
        end
        return num + 1;
    end

end

function BattleHero:setReadyTPTile( _tile)
    self.ready_tp = _tile;
end

function BattleHero:doexecuteBuff(buff)
    -- body
    if buff.cfg.type == "AddPA" then --新增平A
        self._isAttackTime = self._isAttackTime + 1
    elseif buff.cfg.type == "AddHPMaxPCT" then

        local _add = math.ceil(  self.max_hp*buff:getOverLay()* ( buff:getVal()/100 ));
        --self.hp
        if self.isBlock ~= nil and self.isBlock > 0 then

        else
            self.max_hp = self.max_hp + _add;
    
            self:addHp(_add , {})

        end

    elseif buff.cfg.type == "AddHPMax" then
        local _add = math.ceil(  self.max_hp*buff:getOverLay()* ( buff:getVal() ));

        self.max_hp = self.max_hp + _add;

        self:addHp(_add , {})

    elseif buff.cfg.type == "MakeFixedDmg" then
        local val = self:addHp(-1*buff.cfg.val , {})
        EventDispatcher.instance():dispatchEvent("onSkillChangeHp", {attacker = buff.releaser, target = self, skill_card = buff.skill_card, buff = buff, val = val})
    elseif buff.cfg.type == "Attack" or buff.cfg.type == "CallWind" then --攻击
        if not self:isDead() then--没死就执行

            --AfterAttackTarAddBuff
            if buff.releaser ~= nil then
                -- body
                buff.releaser:beforeAttack(self, {from_skill = 2})
            end
            
            --getElems()
            
            local _addhp = 0
            local _rest_type = 0
            local _extra_info = nil
            local _hurt_mode = nil
            if buff.skill_card ~= nil then

                local eles = buff:getElems()
                --from_skill = 1
                local _fromskill = 2
                if string.find(buff.skill_card.tag,"Ult") then
                    _fromskill = 3
                end
                if string.find(buff.skill_card.tag,"SG") then
                    _hurt_mode = "SG"
                end
                if string.find(buff.skill_card.tag,"AOE") then
                    _hurt_mode = "AOE"
                end
                if eles ~= nil and #eles > 0 then
                    
                    for __k,__ele in pairs(eles) do
                        local tmphp,rest_type,extra_info = buff.releaser:getAttackTargetHp(self,{ force_ele = __ele , from_skill = _fromskill })  
                        _extra_info = extra_info
                        tmphp = -1 * tmphp 
                        
                        if tmphp < _addhp then
                            _addhp = tmphp
                            _rest_type = rest_type
                        end
                    end
                else
                    _addhp,_rest_type,_extra_info = -1 * buff.releaser:getAttackTargetHp(self,{ from_skill = _fromskill })    
                end
            else
                _addhp = -1 * buff.releaser:getAttackTargetHp(self,{ from_skill = _fromskill })    
            end
            
            local buffval = buff:getVal()
            if buffval > 5 then
                buffval = buffval/100.0
            end
            _addhp = math.ceil(  buffval*_addhp );

            
            local ex_dmg = buff.skill_card.ex_dmg
            if ex_dmg ~= nil then
                _addhp = _addhp - ex_dmg
            end

            --hurt_mode = "SG"

            local val = self:addHp(_addhp, {attacker = buff.releaser , singleMana = true , skill_card = buff.skill_card , rest_type = _rest_type,extra_info = _extra_info,hurt_mode=_hurt_mode})
            EventDispatcher.instance():dispatchEvent("onSkillChangeHp", {attacker = buff.releaser, target = self, skill_card = buff.skill_card, buff = buff, val = val })
            for k,_tbuff in pairs(buff.releaser.buffs) do
                if _tbuff.cfg.type == "AfterAttackTarAddBuff" then
                    
                    self.battleLogic:initBuffTargets({
                        mself = _tbuff.releaser,
                        tar = self
                    })
                    _tbuff.releaser:addBuffWithBuff(_tbuff,{releaser = _tbuff.releaser, target = self })
                    self.battleLogic:initBuffTargets(nil)
                    
                end
            end


            buff.releaser:onNextDmgSkill();
        else
            
            
        end
    elseif buff.cfg.type == "PenetrateAttack" then
        if not self:isDead() then--没死就执行
            local _addhp = -1 * buff.releaser:getAttackTargetHp(self,{ from_skill = 2 })
            local pos = self:getMySortPos(buff.releaser , buff.tgts)
            _addhp = math.ceil(  buff:getVal()*_addhp*(1+(pos*0.1)) );
            val = self:addHp(_addhp, {attacker = buff.releaser})
            EventDispatcher.instance():dispatchEvent("onSkillChangeHp", {attacker = buff.releaser, target = self, skill_card = buff.skill_card, buff = buff, val = val})
        end
    elseif buff.cfg.type == "Pull" then --拖拽
        --[[local rx = buff.releaser.x;
        local ry = buff.releaser.y;]]
        --self:pullToTarget(buff.releaser)
        self.ready_pull = {rls = buff.releaser , step = buff.cfg.val };
    elseif buff.cfg.type == "PullBack" then --拉倒身后
        self.ready_pull_back = {rls = buff.releaser };
    elseif buff.cfg.type == "PullSide" then
        self.ready_pull_side = {rls = buff.releaser };
    elseif buff.cfg.type == "PullWithTileObj" then
        --self:pullTileObj( buff.releaser , buff.cfg.val2 );
        self.ready_pull_tile = {rls = buff.releaser , step = buff.cfg.val ,tile_id = buff.cfg.val2 };
    elseif buff.cfg.type == "TP" then --瞬移
        --buff

        for k, tgt in pairs(buff.tgts) do
            if tgt:isStayAble() then
                --self:tpToTarget(tgt);
                --table.insert(self.ready_tp,tgt);
                self.ready_tp_anim = buff.skill_card.tpNoAnim
                --self.ready_tp = tgt
                self:setReadyTPTile(tgt);
            end
        end
    elseif buff.cfg.type == "TPMove" then
        
        local uptile = self.tileManager:getTile(self.x, self.y + buff.cfg.val)
        if uptile ~= nil then
            self:setReadyTPTile(uptile);
        end

    elseif buff.cfg.type == "AddHP" or buff.cfg.type == "Heal" then
        --print("buff.cfg.typebuff.cfg.typebuff.cfg.typebuff.cfg.typebuff.cfg.typebuff.cfg.type:"..buff.cfg.type);
        self.healing_hero = buff.releaser
        local max_hp = self:getMaxHP()
        local _hp = 0
        if buff.cfg.type == "AddHP" then
            _hp = math.ceil(max_hp * ((buff:getVal()) / 100.0))
        else
            local atk = buff.releaser:getAtk();
            local bfval = ((buff:getVal()) / 100.0);

            _hp = math.ceil(atk * bfval)
        end
        
        local val = self:addHp(_hp, {})
        EventDispatcher.instance():dispatchEvent("onSkillChangeHp", {attacker = buff.releaser, target = self, skill_card = buff.skill_card, buff = buff, val = val})
    
    elseif buff.cfg.type == "ForceAddHP" then
        --print("buff.cfg.typebuff.cfg.typebuff.cfg.typebuff.cfg.typebuff.cfg.typebuff.cfg.type:"..buff.cfg.type);
        local max_hp = self:getMaxHP()
        local _hp = math.ceil(max_hp * ((buff.cfg.val) / 100.0))
        local val = self:addHp(_hp, {force = 1})
        EventDispatcher.instance():dispatchEvent("onSkillChangeHp", {attacker = buff.releaser, target = self, skill_card = buff.skill_card, buff = buff, val = val})
    elseif buff.cfg.type == "Draw" then --抽卡
        local cards_num = buff.cfg.val;
        if cards_num == nil then
            cards_num = 1
        end
        
        local val2 = buff.cfg.val2
        if val2 ~= nil  then
            self.DrawCount = self.DrawCount + 1
            if self.DrawCount > val2 then
                return
            end
        end
        self.battleLogic:newSkillCards(cards_num)
    elseif buff.cfg.type == "CopyBuffToTar" then --复制Buff
        if buff.releaser ~= nil then
            local buffs = buff.releaser:getBuffsWithTag(buff.cfg.val2);
            local copy_num = buff.cfg.val
            --for k,nbuff in pairs(buffs) do
            for i=1,copy_num do
                local nbuff = buffs[i]
                if nbuff ~= nil then
                    local _buff_cfg = BuffConfig.instance():getCfgWithId(nbuff.cfg.id)
                    self:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = self}, 1)
                end
            end
        end
    elseif buff.cfg.type == "CopyBuffToMe" then --复制Buff
        if buff.releaser ~= nil then
            local buffs = self:getBuffsWithTag(buff.cfg.val2);
            local copy_num = buff.cfg.val
            --for k,nbuff in pairs(buffs) do
            for i=1,copy_num do
                local nbuff = buffs[i]
                if nbuff ~= nil then
                    local _buff_cfg = BuffConfig.instance():getCfgWithId(nbuff.cfg.id)
                    buff.releaser:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = buff.releaser}, 1)
                end
            end
        end
    --立即
    elseif buff.cfg.type == "BurnOut" then
        --Burn
        local burnbuff = self:getBuffWithType("Burn")
        if burnbuff ~= nil then
            for i=1,burnbuff.count do
                self:executeBurnBuff(burnbuff)
            end
            burnbuff.count = -1
        end
        --executeBurnBuff
    elseif buff.cfg.type == "CopyHeroCard" then --复制卡
        local hid = self.hero_id;
        if self.summonParent ~= nil then
            hid = self.summonParent.hero_id
        end
        --self.battleLogic:newSkillCards(buff.cfg.val, buff.cfg.val2 , self.hero_id)
        self.battleLogic:newSkillCards(buff.cfg.val, buff.cfg.val2 , hid)
        


    elseif buff.cfg.type == "Charge" then --冲锋
        self.ready_charge = buff.tgts --记录冲锋目标
        local _addhp = -1 * self:getAttackTargetHp(buff.releaser,{ from_skill = 2 })
        _addhp = math.ceil(  buff:getVal()*_addhp );
        self.ready_charge_hp = _addhp;

    elseif buff.cfg.type == "ChargeForward" then --撞击
        self.charge_forward_pms = { releaser = buff.releaser , buff = buff }

    elseif buff.cfg.type == "ChargePullBack" then --冲锋，背回来

        self.ready_charge_pullback = buff.tgts --记录目标
        local chargebackpms = self:getChargeBackPms(self.ready_charge_pullback)
        if chargebackpms.enemy ~= nil then
            
            local _addhp = -1 * self:getAttackTargetHp(chargebackpms.enemy ,{ from_skill = 2 })
            _addhp = math.ceil(  buff:getVal()*_addhp );
            self.ready_charge_pullback_hp = _addhp; 
        end
        
    elseif buff.cfg.type == "Purge" then --进化
        
        for k, _buff in pairs(self.buffs) do
            if _buff.cfg.clear == 2 then
                _buff.count = -1;--移除debuff
            end
        end
    elseif buff.cfg.type == "GenPhantom" then --幻象
        local search = 1;
        if self.isEnemy then
            search = -1;
        end
        local tgt_tile = self.battleLogic:getStayAbleTileWithXY(self.x,self.y,search);
        if tgt_tile ~= nil then
            local genPhantomHero = self.battleLogic:newHero(
                {
                    x=tgt_tile.x,
                    y=tgt_tile.y,
                    isEnemy=buff.releaser.isEnemy,
                    job=self.job,
                    attr=self.attr,
                    avatarid=self.avatarid,
                    attack_range=self.attack_range,
                    isMirror=true,
                    hp=self.max_hp,
                    luk = self.luk,
                    base_speed = self.move,
                    name = self.rolename,
                    id = self.id,
                    cfg_id = self.cfg_id,
                    lv = self.lv,
                    atk = self.atk1,
                    def1 = self.def1,
                    def2 = self.def2 
                })
            if not genPhantomHero:isDead() then
                
                genPhantomHero.genParent = buff.releaser;
                genPhantomHero.phantom_org = self --原型 
                buff.releaser.last_summon = genPhantomHero
                table.insert( buff.releaser.genphantom_list,genPhantomHero );
                self.battleLogic:afterSummonEvent(buff.releaser , genPhantomHero)
            end

        end
    elseif buff.cfg.type == "WhiteHole" then--力场
        self.whol = {x=buff.release_pos.x,y=buff.release_pos.y,skill=buff.skill_card}
    elseif buff.cfg.type == "AddMP" then
        --self.battleLogic.cost = self.battleLogic.cost + buff.cfg.val
        --self.battleLogic:addCost(buff.cfg.val);
        self.battleLogic:addCost(buff:getVal());
    elseif buff.cfg.type == "ResetBuffCount" then--重置buff
        for k,v in pairs(self.buffs) do
            if v ~= buff then
                v:resetBuffCount();
            end
        end
    elseif buff.cfg.type == "AddBuffCountLeft" then--重置buff
        local addcountbuffs = self:getBuffsWithTag(buff.cfg.val2);
        for k,v in pairs(addcountbuffs) do
            v:AddBuffCountLeft(buff.cfg.val);
        end
    elseif buff.cfg.type == "RoundDrawCard" then
        self.battleLogic:addNextCardFoever(self.isEnemy , buff.cfg.val )
        self.battleLogic:addNextCostFoever(self.isEnemy , -1*buff.cfg.val )
    elseif buff.cfg.type == "Repel" then --击退
        self.repel = {rx=buff.releaser.x,ry=buff.releaser.y,val = buff.cfg.val}
    elseif buff.cfg.type == "PurgeSpecTerrain" then
        self.battleLogic:removeTerrainsWithID(buff.cfg.val)
    elseif buff.cfg.type == "TAddTileObj" then
        local tile = self:getMyTile();
        tile:setTileInfo(buff.cfg.val,{rls=self});
    elseif buff.cfg.type == "MAddTileObj" or buff.cfg.type == "SAddTileObj" then
        local tile = self:getMyTile();
        tile:setTileInfo(buff.cfg.val,{rls=self});
        if buff.releaser ~= nil and buff.cfg.val2 == 1 then
            local tmp = {x = tile.x - buff.releaser.x , y = tile.y - buff.releaser.y }
            local next_tile = self.tileManager:getTile(tile.x + tmp.x , tile.y + tmp.y)
            if next_tile ~= nil then
                next_tile:setTileInfo(buff.cfg.val,{rls=self});
            end
        end
    elseif buff.cfg.type == "ResetMove" then
        self:setMove(true)
    elseif buff.cfg.type == "ResetDebuffCount" then

        for k, _buff in pairs(self.buffs) do
            local rs = string.find(_buff.cfg.tag,"Debuff")
            if rs then
                _buff.count = _buff.cfg.count--BUFF 重置
            end
        end
    elseif buff.cfg.type == "AddUP" or buff.cfg.type == "SelfAddUP" then
        local val = buff:getVal() --.cfg.val
        self:addMana(val)
    elseif buff.cfg.type == "AfterSkillRndA8EnemyAddBuff" then
        local stgts = self:getA8Teamate()
        if #stgts > 0 then
            local stgt = stgts[BattleRand.randInt(1,  #stgts)];
            local _buff_cfg = BuffConfig.instance():getCfgWithId(buff.cfg.val)
            stgt:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = self}, 1,buff)
        end
        
    elseif buff.cfg.type == "SpreadAllA8TarBuffWithTag" or buff.cfg.type == "SpreadA8TarBuffWithTag" then--将目标身上有某tag的buff扩散至其周围8格的全部友军

        local stgts = self:getA8Teamate()
        local buffs = self:getBuffsWithTag(buff.cfg.val2);
        local _buffs = {}
        local knum = 3
        if buff.cfg.val ~= nil then
            knum = buff.cfg.val
        end
        for k,nbuff in pairs(buffs) do
            if k <= knum then
                table.insert( _buffs,nbuff )
            end
        end
        if buff.cfg.type == "SpreadA8TarBuffWithTag" then
            local single_tgts = {};
            if #stgts > 0 then
                table.insert( single_tgts, stgts[BattleRand.randInt(1,  #stgts)]  );
            end
            stgts = single_tgts;
        else

        end
        for k,tgt in pairs(stgts) do
            for k2,_buff in pairs(_buffs) do
                local _buff_cfg = BuffConfig.instance():getCfgWithId(_buff.cfg.id)
                tgt:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = self}, 1,buff)
            end
        end
    elseif buff.cfg.type == "Spread1TileObj" then--扩散地形
        local mtile = self:getMyTile();
        if mtile.cfg_id == nil then
            return
        end
        local tt = self.tileManager:getTile(self.x,self.y+1);
        local tb = self.tileManager:getTile(self.x,self.y-1);
        local arr = {tt,tb}
        for k,tile in pairs(arr) do
            if tile ~= nil then
                tile:setTileInfo(mtile.cfg_id);
            end
        end
    --SpreadBadTileObj

    elseif buff.cfg.type == "RmTarBuffWithTag" then--移除增益buff
        local buffs = self:getBuffsWithTag(buff.cfg.val2);
        local max_num = buff.cfg.val;
        local rm_cnt = 0
        for k,_buff in pairs(buffs) do
            if k <= max_num then
                _buff.count = -1;
                rm_cnt = rm_cnt + 1
            end
        end
        if buff.releaser ~= nil then
            buff.releaser:addSuccessRemoveBuffCount(rm_cnt)
        end
        self:removeBuffs();
    elseif buff.cfg.type == "RmSelfBuffID" or buff.cfg.type == "RmTarBuffID" then
        local rmbuff = self:getBuffWithID(buff.cfg.val);
        if rmbuff ~= nil then
            rmbuff.count = -1;
            self:removeBuffs();
        end
    elseif buff.cfg.type == "Suicide" then
        self:onDead();--自杀
    elseif buff.cfg.type == "DrawHeroCard" or buff.cfg.type == "SelfDrawHeroCard" then
        local normals = self:getNormalSkills();
        local normalInBattle = self:getNormalSkillNotInBattle()
        local choose = normalInBattle
        if #normalInBattle == 0 then
            choose = normals
        end

        local val2 = buff.cfg.val2
        if val2 ~= nil then
            if buff.cfg.type == "SelfDrawHeroCard" then
                self.SelfDrawHeroCardCount = self.SelfDrawHeroCardCount + 1
                if self.SelfDrawHeroCardCount > val2 then
                    return
                end
            end
            if buff.cfg.type == "DrawHeroCard" then
                self.DrawHeroCardCount = self.DrawHeroCardCount + 1
                if self.DrawHeroCardCount > val2 then
                    return
                end
            end
        end

        if #choose > 0 then
            for i=1,buff.cfg.val do
                self.battleLogic:newSkillCards(1,choose[BattleRand.randInt(1,  #choose)])
            end
        end
    elseif buff.cfg.type == "SelfAddHP" or buff.cfg.type == "SelfHeal"  then
        local _val = 0;
        if buff.cfg.type == "SelfAddHP" then
            _val = self:getMaxHP()
        else
            
            if buff.fix_attack == nil then
                buff.fix_attack = buff.releaser:getAtk()
            end
            _val = buff.fix_attack
            
            --_val = self:getAtk()  
            --SelfHeal
        end
        local val = self:addHp( math.ceil(  _val*(buff:getVal()/100.0) ), {})
        EventDispatcher.instance():dispatchEvent("onSkillChangeHp", {attacker = buff.releaser, target = self, skill_card = buff.skill_card, buff = buff, val = val})
    elseif buff.cfg.type == "ResetAct" then
        self.reset_act_time = self.reset_act_time + 1
        if self.reset_act_time <= 3 then
            
            self:setMove(true) --重置移动
            if self._isAttackTime == 0 then
                self._isAttackTime = self._isAttackTime + 1;
            end 
        end
        
    elseif buff.cfg.type == "SwapPos2" then--换位置
        if buff.tgts ~= nil and #buff.tgts == 1 then
            self.swap_target = buff.tgts[1].current;
        end
    elseif buff.cfg.type == "AddMultiBuff" then
        local _buff_cfg = BuffConfig.instance():getCfgWithId(buff.cfg.val2)
        self:executeBuff({skillcfg = buff.skill_card, buff_cfg = _buff_cfg, rlser = self , force_layer = buff:getVal() }, 1)
    elseif buff.cfg.type == "AwayAttacker1" then
        --[[if buff.tgts ~= nil and #buff.tgts == 1 then
            self.swap_target = buff.tgts[1].current;
        end]]
        if self.last_attacker ~= nil then
            --self.away_pos = {x=self.last_attacker.x,y=self.last_attacker.y}
            if self.x == self.last_attacker.x then--上面或者下面

                if self.isEnemy then
                    self.away_pos = { x = self.x + 1 , y = self.y };
                else
                    self.away_pos = { x = self.x - 1 , y = self.y };
                end

            else--左右

                if self.last_attacker.x > self.x then
                    self.away_pos = { x = self.x - 1 , y = self.y };
                else
                    self.away_pos = { x = self.x + 1 , y = self.y };
                end

            end
        end
        
    elseif buff.cfg.type == "PlunderTarBuff" then


        local trans_buffs = self:getBuffsWithTag(buff.cfg.val2)
        local val_count = buff.cfg.val
        local trans_buff_tmp = {}
        for i=1,val_count do
            if i <= #trans_buffs then
                table.insert(trans_buff_tmp ,trans_buffs[i] ) 
            end
        end
        self:removeTarBuffs(trans_buff_tmp)
        buff.releaser:addTarBuffs(trans_buff_tmp)
    elseif buff.cfg.type == "BurnBust" then
        --self:executeBurnBuff(_buff);
        local bb_list = self.buffs;
        for bbk,bb in pairs(bb_list) do
            if bb.cfg.type == "Burn" then--灼烧
                self:executeBurnBuff(bb);
            end
        end
    elseif buff.cfg.type == "MoveAllT0DebuffToRndA8Enemy" or  buff.cfg.type == "MoveAllT0DebuffToA8Enemy" then

        local a8enms = self:getA8Enemys();
        
        if #a8enms > 0 then
            local rtgt = a8enms[BattleRand.randInt(1, #a8enms)];

            local _buffs = self:getBuffsWithTag(11);

            local stgts = {rtgt};

            if buff.cfg.type == "MoveAllT0DebuffToA8Enemy" then
                stgts = a8enms;
            end

            for k,tgt in pairs(stgts) do
                for k2,_buff in pairs(_buffs) do
                    local _buff_cfg = BuffConfig.instance():getCfgWithId(_buff.cfg.id)
                    tgt:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = self}, 1,buff)
                end
            end

            for _buffsk,_buffsv in pairs(_buffs) do
                _buffsv.count = -1;
            end
            self:removeBuffs();
        end
    elseif buff.cfg.type == "Zhiheng" then --制衡
        local tmp = {}
        for sk, sv in pairs(self.battleLogic.skill_cards) do
            if not sv.isUT then
                table.insert( tmp,sv.no )
            end
        end
        for k,v in pairs(tmp) do
            self.battleLogic:removeSkillCardWithNo(v)
        end
        self.battleLogic.zhiheng_count = self.battleLogic.zhiheng_count + #tmp
        --新增技能点
        --self.cost = self.max_cost;
        --self.battleLogic:resetCost();
        self.battleLogic:newSkillCards();--新增卡 
    elseif buff.cfg.type == "PurgeAllTerrain" then
        local mtile = self:getMyTile()
        if mtile ~= nil then
            mtile:execuBuff( buff.cfg  ) 
        end
    elseif buff.cfg.type == "SaveCorpse" then
        local corpse_list = self.tileManager:getCorpseListWithTeam(self.isEnemy)
        local num_save = 0
        self.saved_allys = {}
        for k,v in pairs(corpse_list) do

            
            local isOk = false

            if buff.cfg.val2 == nil or (buff.cfg.val2 ~= nil and buff.cfg.val2 == v.corpse.cfg_id) then
                isOk = true
            end
            if isOk then
                    
                if v.corpse ~= nil then
                    local corpse = v.corpse
                    v.corpse = nil
                    corpse:relive() --复活
                    --corpse:addHp(1, {})
                    table.insert(self.saved_allys , corpse)
                end
                
                num_save = num_save + 1
                if num_save >= buff.cfg.val then
                    break
                end
            end
        end
        --getCorpseListWithTeam

    --转npc
    elseif buff.cfg.type == "SwitchNPC" then

        local hero_data = NpcConfig.instance():getHeroDataWithId(buff.cfg.val,self.battleLogic.NpcLv,self.battleLogic.vf);

        self.attack_range = tonumber(hero_data.attack_range) --攻击范围修改
        self.avatarid = tonumber(hero_data.avatarid)
        self.sid = tonumber(hero_data.avatarid)
        self.skinid = tonumber(hero_data.skinid) or 0
        self.cfg_id = hero_data.cfg_id or hero_data.id ;
        self.atk1 = tonumber(hero_data.atk) or 70
        self.def1 = tonumber(hero_data.def1) or 30
        self.atk2 = tonumber(hero_data.atk) or 65
        self.def2 = tonumber(hero_data.def2) or 25
        self.luk = tonumber(hero_data.luk) or 10
        self.isNPC = hero_data.isNPC
        self.fix_skills = hero_data.fix_skills or {}
        self:initFixSkill()

        local blist = self:getBuffListWithType("OnSwitchNPCAddBuff");
        for k,_buff in pairs(blist) do
            self:addBuffWithBuff(_buff , {releaser = self, target = self})
        end
        

        if self.view ~= nil then
            self.view:onSwitchNPC()
        end


    end
end

function BattleHero:addTarBuffs(remove_list)
    for k, v in pairs(remove_list) do
        v.target = self
        self:addBuffToList(v)
    end
end

function BattleHero:isNormalHero()
    if self.isBlock > 0 then
        return false
    end
    return true
end

function BattleHero:removeTarBuffs(remove_list)

    
    for k, v in pairs(remove_list) do
        for _k, _buff in pairs(self.buffs) do
            if v.no == _buff.no then

                -- AfterRemoveBuffSelfAddBuff

                table.remove(self.buffs, _k)

                local remove_bf_adds = self:getBuffListWithType("AfterRemoveBuffSelfAddBuff") 
                for i=1,#remove_bf_adds do
                    local remove_bf_add = remove_bf_adds[i];
                    
                    if remove_bf_add ~= nil and remove_bf_add.cfg.val2 == v.cfg.id then
                        self:addBuffWithBuff(remove_bf_add,{releaser = self , target = self })
                    end
                end
                
                EventDispatcher.instance():dispatchEvent("onBuffRemove", {no = _buff.no, buff = _buff})
                if _buff.cfg.del_buff ~= nil then
                    --del_buff
                    local del_buff_cfg = BuffConfig.instance():getCfgWithId(_buff.cfg.del_buff)
                    self:executeBuff({skillcfg = nil, buff_cfg = del_buff_cfg, rlser = self}, 1)
                end

                if _buff.cfg.type == "ModCost" or _buff.cfg.type == "AllModCost" then

                    EventDispatcher.instance():dispatchEvent( "refreshCost" )
                end

                if _buff.cfg.type == "AddUPMax" then
                    EventDispatcher.instance():dispatchEvent("OnManaUpMaxChange" )
                end

            end
        end
    end

end



function BattleHero:isTileImmuned(_tag)

    local immueds = self:getBuffListWithType("ImmuneTileObjTag")
    for k,v in pairs(immueds) do
        
        if string.find(_tag, v.cfg.concern_type ) then
            return true
        end
        
    end

    return false
end

function BattleHero:getEnemyMoreCount()
    local my_teamcount = 0
    local enemymy_teamcount = 0

    
    for k, _hero in pairs(self.battleLogic.heros) do
        --if _hero ~= self then
            if _hero.isEnemy == self.isEnemy  then
                my_teamcount = my_teamcount + 1
            else
                enemymy_teamcount = enemymy_teamcount + 1
            end 
        --end
    end
    return enemymy_teamcount - my_teamcount
end

function BattleHero:getNormalSkills()
    -- body
    if self.normals ~= nil then
        return self.normals
    end
    local normals = {}
    for k,v in pairs(self.skills) do
        local cfg = SkillConfig.instance():getConfigWithId(v);
        --cfg.
        local rs = string.find(cfg.tag,"Ult")
        if rs then
        else
            table.insert( normals,v )
        end
    end
    self.normals = normals
    return normals
end

function BattleHero:getNormalSkillNotInBattle( )
    local normal = self:getNormalSkills()
    local notInBattle = {}
    local isIn = false
    for i,v in ipairs(normal) do
        for _k,_v in ipairs(self.battleLogic.skill_cards) do
            if _v.id == v then
                isIn = true
                break
            end
        end
        if not isIn then
            table.insert(notInBattle, v)
        end
        isIn = false
    end

    return notInBattle
end

function BattleHero:getSkillInBattle( )
    local skills = self.skills
    local inBattle = {}
    local count = 0
    for i,v in ipairs(skills) do
        for _k,_v in ipairs(self.battleLogic.skill_cards) do
            if _v.id == v then
                count = count + 1
                table.insert( inBattle, v)
                break
            end
        end
    end
    return inBattle, count
end

--炸一行一列 不只是敌人
function BattleHero:getBoomLineHeros()
    local cfgs = RangeConfig.instance():getRangeWithId(self.isEnemy, 10)
    local enemys = {}
    for k,cfgv in pairs(cfgs) do
        
        local tx = self.x + cfgv.x;
        local ty = self.y + cfgv.y;

        local tt = self.tileManager:getTile(tx,ty);

        if tt ~= nil and tt.current ~= nil   then
            table.insert( enemys,tt.current )
        end
    end
    
    return enemys;
end

function BattleHero:getA8Enemys()
    local cfgs = RangeConfig.instance():getRangeWithId(self.isEnemy, 2)
    local enemys = {}
    for k,cfgv in pairs(cfgs) do
        
        local tx = self.x + cfgv.x;
        local ty = self.y + cfgv.y;

        local tt = self.tileManager:getTile(tx,ty);

        if tt ~= nil and tt.current ~= nil and tt.current.isEnemy ~= self.isEnemy then
            table.insert( enemys,tt.current )
        end
    end
    return enemys;
end
function BattleHero:getA8All()
    local cfgs = RangeConfig.instance():getRangeWithId(self.isEnemy, 2)
    local enemys = {}
    for k,cfgv in pairs(cfgs) do
        
        local tx = self.x + cfgv.x;
        local ty = self.y + cfgv.y;

        local tt = self.tileManager:getTile(tx,ty);

        if tt ~= nil and tt.current ~= nil then
            table.insert( enemys,tt.current )
        end
    end
    return enemys;
end

function BattleHero:getA8EnemysTile()
    local enemys = self:getA8Enemys()
    local tiles = {}
    for i,v in ipairs(enemys) do
        table.insert(tiles, v:getMyTile())
    end
    return tiles
end

function BattleHero:getA8Teamate()

    local cfgs = RangeConfig.instance():getRangeWithId(self.isEnemy, 2)
    local teamate = {}
    for k,cfgv in pairs(cfgs) do
        
        local tx = self.x + cfgv.x;
        local ty = self.y + cfgv.y;

        local tt = self.tileManager:getTile(tx,ty);

        if self.tileManager:isTileIllegal(tt) and tt.current ~= nil and tt.current.isEnemy == self.isEnemy then
            table.insert( teamate,tt.current )
        end
    end
    return teamate;
    --[[
    local heros = self.battleLogic.heros;
    local tmp = {}
    for k,hero in pairs(heros) do
        if hero.isEnemy == self.isEnemy and not hero:isDead()   then
            table.insert( tmp,hero )
        end
    end
    return tmp]]
end



function BattleHero:immediatelyExecute(buff)
    self:doexecuteBuff(buff)

    self:removeBuffs() --移除buff
end

--[[
    @desc: 
    author:{author}
    time:2019-02-12 17:51:48
    @ready_charge: targets
    @return: pendx:攻击者最后的tile X
            pmoving_target： 移动的目标 type: BattleHero
            pmoving_to：被攻击者移动的终点 TileLogic
]]
function BattleHero:getChargePms(ready_charge)
    -- body
    local tmp = 1
    if ready_charge[1].x < self.x then
        -- body
        tmp = -1
    end

    table.sort(
        ready_charge,
        function(a, b)
            if tmp == 1 then
                return tonumber(a.x) < tonumber(b.x)
            else
                return tonumber(a.x) > tonumber(b.x)
            end
        end
    )

    --[[for k,v in pairs(ready_charge) do
        print("v.x:"..v.x); isStable 
    end]]
    local end_x = self.x
    local moving_target = nil
    local moving_to = nil
    local stun_buff = false -- 是不是要眩晕

    local isTileFound = false
    local needbreak = false
    for k, charge_tile in pairs(ready_charge) do
        if not charge_tile:isStayAble() then
            isTileFound = true

            --是个障碍物
            if charge_tile.current == nil then
                end_x = charge_tile.x - tmp --移动到这里
                needbreak = true
                break
            else --是个人
                if charge_tile.current.isEnemy == self.isEnemy then --自己人
                    end_x = charge_tile.x - tmp --移动到这里
                    needbreak = true
                    break
                else --敌人
                    local first_enemy = charge_tile.current
                    if first_enemy:isStable() then --幢不动
                        end_x = first_enemy.x - tmp --移动到这里
                        needbreak = true
                        break;
                    end

                    if k == #ready_charge then --已经是最后一个
                        local next_tile_x = first_enemy.x + tmp

                        local next_tile = self.tileManager:getTile(next_tile_x, first_enemy.y)
                        if next_tile == nil or not next_tile:isStayAble() then --无处可退
                            moving_target = first_enemy --移动目标
                            end_x = charge_tile.x - tmp
                            stun_buff = true --是否需要眩晕
                        else
                            moving_target = first_enemy --移动目标
                            moving_to = next_tile --移动到的瓷砖
                            end_x = next_tile.x - tmp
                            stun_buff = false --不需要眩晕
                        end
                    else --不是最后一个
                        local isFindTile = false

                        local next_k = k + 1
                        --local need_break_all = false;
                        for nk = next_k, #ready_charge do
                            local enemy_next_tile = ready_charge[nk]
                            if not enemy_next_tile:isStayAble() then --不能呆着
                                local enemy_stay_tile = ready_charge[nk - 1]
                                moving_target = first_enemy --移动目标
                                moving_to = enemy_stay_tile --移动到的瓷砖
                                end_x = enemy_stay_tile.x - tmp
                                stun_buff = true --是否需要眩晕
                                isFindTile = true

                                --need_break_all = true;
                                break
                            end
                        end

                        if isFindTile == false then --没有找到目标
                            local next_tile_x = ready_charge[#ready_charge].x + tmp

                            local next_tile = self.tileManager:getTile(next_tile_x, first_enemy.y)
                            if next_tile == nil or not next_tile:isStayAble() then --无处可退
                                moving_target = first_enemy --移动目标
                                moving_to = ready_charge[#ready_charge] --移动到的瓷砖
                                end_x = moving_to.x - tmp
                                stun_buff = true --是否需要眩晕
                            else
                                moving_target = first_enemy --移动目标
                                moving_to = next_tile --移动到的瓷砖
                                end_x = moving_to.x - tmp
                                stun_buff = false --不需要眩晕
                            end
                        else
                            break
                        end
                    end
                end
            end
        end
        if needbreak or isTileFound then
            break
        end
    end

    if not isTileFound then
        end_x = ready_charge[#ready_charge].x --移动到这里
    end

    --[[

    local end_x = self.x;
    local moving_target = nil;
    local moving_to = nil;
    local stun_buff = false; -- 是不是要眩晕
    ]]
    return {pend_x = end_x, pmoving_target = moving_target, pmoving_to = moving_to, pstun_buff = stun_buff}
end



function BattleHero:executeMoving() --执行TP操作
    -- body
    -- 死了就不执行了
    if self:isDead() then
        return
    end

    --AfterBeMovedSelfAddBuff
    --local isBeMoved = false
    
    local move_before_pos = { x = self.x , y = self.y }
    local isMoved = true
    if self.ready_charge ~= nil and #self.ready_charge > 0 then --冲锋
        local ready_charge = self.ready_charge
        self.ready_charge = nil
        local ready_charge_hp = self.ready_charge_hp;
        self.ready_charge_hp = nil

        local charge_pms = self:getChargePms(ready_charge)

        local end_x = charge_pms.pend_x
        local moving_target = charge_pms.pmoving_target
        local moving_to = charge_pms.pmoving_to
        local stun_buff = charge_pms.pstun_buff -- 是不是要眩晕

        if moving_target ~= nil then --被移动的目标
            if moving_to ~= nil then --被移动到哪
                local currenttile = moving_target:getMyTile()
                currenttile:setCurrent(nil) --当前的tile 对象清空

                moving_target:resetXY(moving_to.x, moving_to.y) --重新设置自己的位置
                moving_to:setCurrent(moving_target)
                if moving_target.view ~= nil then
                    moving_target.view:resetPosition()
                end
            end

            if stun_buff == true then
                --眩晕
                local _buff_cfg = BuffConfig.instance():getCfgWithId(5000)
                moving_target:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = self}, 1)

                moving_target:addHp( ready_charge_hp   ,{attacker = self} );--attacker
                
            end
        end

        --必须要瞬移
        if end_x ~= self.x then
            local mtile = self:getMyTile()
            mtile:setCurrent(nil) --当前的tile 对象清空
            local totile = self.tileManager:getTile(end_x, self.y)
            self:resetXY(totile.x, totile.y) --重新设置自己的位置
            totile:setCurrent(self)
            if self.view ~= nil then
                self.view:resetPosition()
            end
        end
    --[[
    elseif self.charge_forward_pms ~= nil then
        local charge_forward_pms = self.charge_forward_pms
        self.charge_forward_pms = nil

        local tmp = 1
        if self.x < charge_forward_pms.releaser.x then
            tmp = -1
        end

        local gx = self.tileManager.gridx

        for i=1,gx do

            
        end

    ]]
    elseif self.ready_charge_pullback ~= nil and #self.ready_charge_pullback > 0 then--冲锋并且拉回来
        local ready_charge_pullback_hp = self.ready_charge_pullback_hp
        local ready_charge_pullback = self.ready_charge_pullback
        self.ready_charge_pullback_hp = nil
        self.ready_charge_pullback = nil
        local chargebackpms = self:getChargeBackPms(ready_charge_pullback)
        if self.x ~= chargebackpms.mposx then
            self:tpToTarget(self.tileManager:getTile(chargebackpms.mposx,self.y),nil,false)
        end
        if chargebackpms.enemy ~= nil then
            local pull_tile = self.tileManager:getTile(chargebackpms.tgtx,self.y)
            if pull_tile ~= nil and pull_tile:isStayAble() then
                chargebackpms.enemy:tpToTarget(pull_tile,nil,false)
                if not chargebackpms.enemy:isDead() then 
                    chargebackpms.enemy:addHp( ready_charge_pullback_hp   ,{attacker = self} );--attacker
                    self.battleLogic:checkThors(self,chargebackpms.enemy)
                end
            end
        end
        --{ mposx = end_x , tgtx = pull_to_x , enemy = pull_tgt  };


    elseif self.ready_tp ~= nil then --瞬移
        local ready_tp = self.ready_tp
        self.ready_tp = nil
        
        if ready_tp:isStayAble() then

            local _isTpAnim = true;
            if self.ready_tp_anim == 1 then
                _isTpAnim = false;
            end
            self.ready_tp_anim = nil
            self:tpToTarget(ready_tp,nil,_isTpAnim)
        end
    

        --WhiteHole  排斥力场
    elseif self.whol ~= nil then
        local whol = self.whol;
        self.whol = nil;
        if whol.x == nil or whol.y == nil or self:isStable() then --没有释放信息 ，或者敲稳定， 不能被移动
            --EventDispatcher.instance():dispatchEvent("show_hero_effect", {hero_id = self.hero_id, info = buff_hg.cfg.TiggerTxt})
            return;
        end
        --右边
        if self.x == whol.x + 1 then
            if self:isXYStayble(self.x + 1,self.y) then
                local totile = self.tileManager:getTile(self.x + 1,self.y);
                self:tpToTarget(totile)
            else
                local _buff_cfg = BuffConfig.instance():getCfgWithId(5000)
                self:executeBuff({skillcfg = whol.skill.cfg, buff_cfg = _buff_cfg, rlser = self}, 1)
            end
        end
        --上
        if self.y == whol.y + 1 then
            if self:isXYStayble(self.x ,self.y + 1) then
                local totile = self.tileManager:getTile(self.x ,self.y + 1);
                self:tpToTarget(totile)
            else
                local _buff_cfg = BuffConfig.instance():getCfgWithId(5000)
                self:executeBuff({skillcfg = whol.skill.cfg, buff_cfg = _buff_cfg, rlser = self}, 1)
            end
        end
        --左边
        if self.x == whol.x -1 then
            if self:isXYStayble(self.x -1 ,self.y) then
                local totile = self.tileManager:getTile(self.x -1 ,self.y);
                self:tpToTarget(totile)
            else
                local _buff_cfg = BuffConfig.instance():getCfgWithId(5000)
                self:executeBuff({skillcfg = whol.skill.cfg, buff_cfg = _buff_cfg, rlser = self}, 1)
            end
        end
        --下面
        if self.y == whol.y - 1 then
            if self:isXYStayble(self.x ,self.y - 1) then
                local totile = self.tileManager:getTile(self.x ,self.y - 1);
                self:tpToTarget(totile)
            else
                local _buff_cfg = BuffConfig.instance():getCfgWithId(5000)
                self:executeBuff({skillcfg = whol.skill.cfg, buff_cfg = _buff_cfg, rlser = self}, 1)
            end
        end

    

    --击退
    elseif self.repel ~= nil then
        local repel = self.repel
        self.repel = nil 
        

        local next_tile = self:getRepelTile(repel)--self.tileManager:getTile(tx,ty);
        if not self:isStable() then     
            if next_tile == nil or not next_tile:isStayAble() then
                local _buff_cfg = BuffConfig.instance():getCfgWithId(5000)--晕眩
                self:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = self}, 1)
            else
                -- self:tpToTarget(next_tile)
                self:BackToTarget(next_tile)
            end
            
        end

    elseif self.repel_nostable ~= nil then
        local repel_nostable = self.repel_nostable
        self.repel_nostable = nil 

        local next_tile = self:getRepelTile(repel_nostable)
        if self.tileManager:isTileIllegal(next_tile) or not next_tile:isStayAble() then
            
        else
            -- self:tpToTarget(next_tile)
            self:BackToTarget(next_tile)
        end
        

    elseif self.ready_pull ~= nil then
        local ready_pull = self.ready_pull;
        self.ready_pull = nil;
        self:pullToTarget(ready_pull.rls , ready_pull.step );
    
    elseif self.ready_pull_tile ~= nil then
        local ready_pull_tile = self.ready_pull_tile;
        self.ready_pull_tile = nil;
        self:pullToTarget(ready_pull_tile.rls , ready_pull_tile.step ,ready_pull_tile.tile_id   );


    elseif self.ready_pull_back ~= nil then

        local ready_pull_back = self.ready_pull_back;
        self.ready_pull_back = nil

        self:pullBack(ready_pull_back);
    elseif self.ready_pull_side ~= nil then
        local ready_pull_side = self.ready_pull_side
        self.ready_pull_side = nil
        self:pullSide(ready_pull_side);

    --换位置
    elseif self.swap_target ~= nil then
        local swap_target = self.swap_target;
        self.swap_target = nil;
        if not swap_target:isStable() and not self:isStable() then--不许位移
            local swap_target_tile = swap_target:getMyTile();
            local my_target_tile = self:getMyTile();

            swap_target_tile:setCurrent(nil);
            my_target_tile:setCurrent(nil);
            
            swap_target_tile:setCurrent(self,true)
            my_target_tile:setCurrent(swap_target,true)

            self:resetXY(swap_target_tile.x,swap_target_tile.y)
            swap_target:resetXY(my_target_tile.x,my_target_tile.y)
            if swap_target.view ~= nil then
                swap_target.view:resetPosition();
            end
            if self.view ~= nil then
                self.view:resetPosition();
            end
        end
        

    elseif self.away_pos ~= nil then
        local away_pos = self.away_pos;
        self.away_pos = nil;
        local totile = self.tileManager:getTile(away_pos.x,away_pos.y);
        if totile ~= nil and totile:isStayAble() and not self:isStable() then
            self:tpToTarget(totile,nil ,true , '31003')--瞬移过去
        end
    else
        --没有执行位移动作
        isMoved = false
    end


    --重置所有位移状态
    self.ready_charge = nil
    self.ready_charge_pullback = nil
    self.ready_tp = nil
    self.whol = nil
    self.repel = nil
    self.ready_pull = nil
    self.ready_pull_tile = nil
    self.ready_pull_back = nil
    self.swap_target = nil
    self.away_pos = nil
    self.ready_pull_side = nil


    --move_before_pos
    local move_after_pos = {x = self.x , y = self.y}
    --移动后位置
    if isMoved then --确定执行了位移动作
        --唯一后自己加buff
        local blist = self:getBuffListWithType("AfterMovingCondSelfLEAddBuff");
        for k,buff in pairs(blist) do

            local move_dis = math.abs( move_before_pos.x - move_after_pos.x ) + math.abs( move_before_pos.y - move_after_pos.y )
            --位移小于等于
            if move_dis <= buff.cfg.val2  then
                self:addBuffWithBuff(buff,{releaser = self, target = self})
            end

        end

        local gtblist = self:getBuffListWithType("AfterMovingCondSelfGTAddBuff");
        for k,buff in pairs(gtblist) do

            local move_dis = math.abs( move_before_pos.x - move_after_pos.x ) + math.abs( move_before_pos.y - move_after_pos.y )
            --位移小于等于
            if move_dis > buff.cfg.val2  then
                self:addBuffWithBuff(buff,{releaser = self, target = self})
            end

        end
    end


end

function BattleHero:getChargeBackPms(charge_tgts)
    local tmp = 1
    if charge_tgts[1].x < self.x then
        -- body
        tmp = -1
    end

    table.sort(
        charge_tgts,
        function(a, b)
            if tmp == 1 then
                return tonumber(a.x) < tonumber(b.x)
            else
                return tonumber(a.x) > tonumber(b.x)
            end
        end
    )
    local end_x = self.x;
    local pull_to_x = end_x - tmp;
    local pull_tgt = nil
    for i=1,#charge_tgts do
        local tgt_tile = charge_tgts[i];
        if tgt_tile:isStayAble() then
            end_x = tgt_tile.x;
            pull_to_x = end_x - tmp;
        else
            if i == 1 then --第一个就不能走。。
                --这里有bug
                local tmp_tile = self.tileManager:getTile(pull_to_x,tgt_tile.y)
                if tmp_tile and tmp_tile:isStayAble() then
                    if tgt_tile.current:isStable() then

                    else
                        pull_tgt = tgt_tile.current;
                    end
                    break;
                end
            else
                
                if tgt_tile.current == nil then

                else
                    if tgt_tile.current.isEnemy == self.isEnemy then
                        
                    else
                        if tgt_tile.current:isStable() then--免疫被动位移

                        else
                            pull_tgt = tgt_tile.current;
                        end
                    end
                end
            end

            break;
        end
    end
    local end_pullx = self.tileManager:getTile(pull_to_x , charge_tgts[1].y)

    if end_pullx and (not end_pullx:isStayAble() and self.x ~= pull_to_x and end_x ~= self.x  ) and pull_tgt ~= nil then
        
        return { mposx = end_x , tgtx = pull_tgt.x , enemy = pull_tgt  };
        
        
    end
    return { mposx = end_x , tgtx = pull_to_x , enemy = pull_tgt  };

end

function BattleHero:getBackTile()
    local tgtx = self.x + 1;
    if self.isEnemy == false then
        tgtx = self.x - 1
    end
    return self.tileManager:getTile(tgtx,self.y)
end

function BattleHero:pullBack(pullbackpms)
    if pullbackpms.rls == nil then
        return
    end
    --免疫位移
    if self:isStable() then
        return;
    end
    local gtg_tile = pullbackpms.rls:getBackTile();
    if gtg_tile:isStayAble()  then
        self:tpToTarget(gtg_tile,nil , true );
    end
end

function BattleHero:pullSide(pullpms)
    if pullpms.rls == nil then
        return
    end
    --免疫位移
    if self:isStable() then
        return;
    end

    local search = 1;
    if pullpms.rls.isEnemy then
        search = -1;
    end
    local tgt_tile = self.battleLogic:getStayAbleTileWithXY(pullpms.rls.x,pullpms.rls.y,search);
    if tgt_tile ~= nil then
        self:tpToTarget(tgt_tile,nil , true );
    end

    --local tgt_tile = self:getStayAbleTileWithXY(p.x,p.y);
    --[[
    local gtg_tile = pullpms.rls:getBackTile();
    if gtg_tile:isStayAble()  then
        self:tpToTarget(gtg_tile,nil , true );
    end
    ]]
end

function BattleHero:getHeroCfg()

    if self.cfg_id == nil then
        return nil
    end

    if self.cfg_id >= 30000 then
        return NpcConfig.instance():getNpcBaseDataWithId( self.cfg_id , false )
    else
        return NpcConfig.instance():getNpcBaseDataWithId( self.cfg_id , true )
    end
    
end

function BattleHero:getEnemyMostX()
    local tx = 999
    if self.isEnemy == true then
        tx = -999
    end

    for k,hero in pairs(self.battleLogic.heros) do
        
        if hero.isEnemy ~= self.isEnemy then
            if hero.isEnemy == true then
               
                if hero.x < tx then
                    tx = hero.x
                end 
            else
                
                if hero.x > tx then
                    tx = hero.x
                end 
            end

        end

    end

    return tx

end

--获得自己队友最前面
function BattleHero:getMyTeammostX()
    local myteamx = -999
    if self.isEnemy == true then
        myteamx = 999
    end
    
    for k,hero in pairs(self.battleLogic.heros) do
        if hero.isEnemy == self.isEnemy then

            if self.isEnemy then

                if hero.x < myteamx then
                    myteamx = hero.x
                end

            else

                if hero.x > myteamx then
                    myteamx = hero.x
                end

            end

        end
    end
    
    --[[
    local foremostx = 999
    if self.isEnemy == true then
        foremostx = -999
    end
    for k,hero in pairs(self.battleLogic.heros) do
        if hero.isEnemy ~= self.isEnemy then
            if self.isEnemy then

                if hero.x > foremostx then
                    foremostx = hero.x
                end
            else
                if hero.x < foremostx then
                    foremostx = hero.x
                end

            end
        end
    end]]
    local foremostx = -999
    if self.isEnemy == true then
        foremostx = 999
    end
    for k,hero in pairs(self.battleLogic.heros) do
        if self.isEnemy then
            foremostx = math.min(foremostx , hero.x)
        else
            foremostx = math.max(foremostx , hero.x)
        end
    end

    if self.isEnemy then
        return math.max( myteamx , foremostx )
    else
        return math.min( myteamx , foremostx )
    end
    
    
    --return foremostx
end

function BattleHero:getAIMovePref()
    local cfg = self:getHeroCfg()
    if cfg == nil then
        return 0
    end
    return cfg.ai_move_pref
end

function BattleHero:getAIOrder()

    local ai_order = self.battleLogic:getCustomerHeroOrder(self.cfg_id, self.isEnemy )

    if ai_order ~= 0 then
        return ai_order
    end
    
    if self.ai_order ~= nil then
        return self.ai_order
    end
    
    return 0
end

function BattleHero:getRepelTile( repel )
    local tx = self.x;
    local ty = self.y;
    local rep_val = repel.val
    if rep_val == nil then
        rep_val = 1
    end
    local tmp = 0

    local final_tile = nil
    for i=1,rep_val do
        -- if repel.ry == self.y then
        if repel.rx ~= self.x then
            if repel.rx > self.x then
                tx = self.x - i;
            else
                tx = self.x + i;
                
            end
        else
            --垂直
        -- if repel.rx == self.x then
            if repel.ry > self.y then
                ty = self.y - i;
            else
                ty = self.y + i;
            end
        end
        local next_tile = self.tileManager:getTile(tx,ty); 
        if next_tile ~= nil and next_tile:isStayAble()  then
            final_tile = next_tile
        else
            break
        end
    end


    --local next_tile = self.tileManager:getTile(tx,ty);
    return final_tile
end

function BattleHero:inTileList(x, y, tiles)
    for k, tile in pairs(tiles) do
        if tile.x == x and tile.y == y then
            return true
        end
    end
    return false
end

--黑洞吸附到
function BattleHero:blackHoleToTarget(totile)
    -- body
    self:tpToTarget(totile);
end

function BattleHero:setToTile(totile)
    
    local currenttile = self:getMyTile()
    currenttile:setCurrent(nil) --当前的tile 对象清空

    self:resetXY(totile.x, totile.y) --重新设置自己的位置
    totile:setCurrent(self) --tile 设置成

end

function BattleHero:tpToTarget(totile,onend,withAnim,anim_name)
    -- body
    self:setToTile(totile)

    if self.view ~= nil then
        self.view:tpToTarget(currenttile, totile,withAnim,onend,anim_name)
    else
        if onend ~= nil then--瞬移回调
            self.battleLogic:addCallbackFunc(onend)
        end
    end
end

function BattleHero:BackToTarget(totile,time)
    local currenttile = self:getMyTile()
    currenttile:setCurrent(nil)

    self:resetXY(totile.x, totile.y) --重新设置自己的位置
    totile:setCurrent(self) --tile 设置成


    if self.view ~= nil then
        if time == nil then
            time = 0.2
        end
        self.view:BackToNewPos(totile,time)
    end
end

function BattleHero:pullToTarget(hero,max_step,tile_id)
    -- body

    local tgtx = hero.x
    local tgty = hero.y

    local disx = 1
    if tgtx == self.x then
        disx = 0
    elseif tgtx < self.x then
        disx = -1
    end

    local disy = 1
    if tgty == self.y then
        disy = 0
    elseif tgty < self.y then
        disy = -1
    end

    local current_x = self.x
    local current_y = self.y
    local num = 0;
    local isPullRelease = false;
    local tile_list = {}
    
    while true  do
        if self:isStable() then
            break;
        end

        if not (self:isXYStayble(current_x + disx, current_y + disy)) then
            local pre_tile = self.tileManager:getTile(current_x + disx, current_y + disy);

            if pre_tile ~= nil then
                local pre_tile_current = pre_tile.current;
                if pre_tile_current ~= nil then
                    pre_tile_current:executeMoving();--前面的人是不是要先走
                    if not (self:isXYStayble(current_x + disx, current_y + disy)) then
                        break;
                    end
                else
                    break;
                end
            else
                break;
            end

        end

        current_x = current_x + disx
        current_y = current_y + disy
        num = num + 1;
        
        if tile_id ~= nil then
            local tile = self.tileManager:getTile(current_x,current_y);
            table.insert( tile_list,tile )
        end

        isPullRelease = true;
        if num >= max_step then
            break;
        end
    end
    if not isPullRelease then
        return;
    end

    local currenttile = self:getMyTile()
    currenttile:setCurrent(nil) --当前的tile 对象清空

    local totile = self.tileManager:getTile(current_x, current_y)
    --[[
    local onPullAnimEnd =
        function()
        -- body
    end

    onPullAnimEnd();]]

    self:resetXY(totile.x, totile.y) --重新设置自己的位置
    totile:setCurrent(self) --tile 设置成

    for ttk,tt in pairs(tile_list) do
        tt:setTileInfo(tile_id);
    end

    if self.view ~= nil then
        self.view:pullToTarget(currenttile, totile, nil)
    else
        --self.battleLogic:addCallbackFunc(onPullAnimEnd)
    end
end

function BattleHero:isXYStayble(_x, _y)
    -- body
    local tile = self.tileManager:getTile(_x, _y)
    if tile == nil then
        return false
    end

    return tile:isStayAble()
end

function BattleHero:findBuffWithId(id)
    for k, _buff in pairs(self.buffs) do
        if _buff.cfg.id == id then
            return _buff
        end
    end
    return nil
end

function BattleHero:isTargetRight(_x,with_center)
    -- body
    if with_center and self.x == _x then
        return true;
    end
    
    if self.isEnemy then
        if self.x > _x then
            return true
        else
            return false
        end
    else
        if self.x < _x then
            return true
        else
            return false
        end
    end
end
function BattleHero:isTargetLeft(_x,with_center)
    -- body
    if with_center and self.x == _x then
        return true;
    end
    if self.isEnemy then
        if self.x < _x then
            return true
        else
            return false
        end
    else
        if self.x > _x then
            return true
        else
            return false
        end
    end
end

function BattleHero:getMyTile() --获取自己的Tile
    -- body
    --local key = self.x.."_"..self.y;
    return self.tileManager:getTile(self.x, self.y)
end

--测试移动
function BattleHero:testMove(x,y)

    local mt = self:getMyTile();
    mt.current = nil
    local ttile = self.tileManager:getTile(x,y)

    ttile.current = self;
    self:resetXY(x,y,true);
    
end

--还原移动
function BattleHero:resetMove(_tile,org_tile_current)
    -- body
    local mt = self:getMyTile();
    mt.current = nil;
    self:resetXY(_tile.x,_tile.y,true);
    _tile.current = org_tile_current;
    
end

function BattleHero:setParent( _parent)
    self.parent = _parent;
end
function BattleHero:removeGenPhantomHero(genPhantomHero )
    -- body
    for k,v in pairs(self.genphantom_list) do
        if v == genPhantomHero then
            table.remove( self.genphantom_list  , k )
            break;
        end
    end
    --table.insert( buff.releaser.genphantom_list,genPhantomHero );
end
function BattleHero:removeSummonList(_hero)
    for k,v in pairs(self.summon_list) do
        if v == _hero then
            table.remove( self.summon_list  , k )
            break;
        end
    end
end

function BattleHero:addSummon( _hero)
    _hero:setParent(self);
    table.insert( self.summon_list,_hero )
end



function BattleHero:isMySummonChild(_hero)
    for k,v in pairs(self.summon_list) do
        if v.hero_id == _hero.hero_id then
            return true;
        end
    end
    return false;
end

function BattleHero:getSummonCount( )
    return #self.summon_list;
end

function BattleHero:setSummonHero( _hero )
    self.summon = _hero; 
    if _hero ~= nil then
        _hero.summonParent = self;

        for k,v in pairs(self.battleLogic.teambuff.MySummon) do
            if v.target == self then
                _hero:addBuffToList(v)
                if _hero:isBuffTypeIsImmediately(v) then
                    _hero:immediatelyExecute(v) --立即执行
                end
            end
        end

    end
end

function BattleHero:getSummonHero( )
    return self.summon;
end


function BattleHero:getAIMoveTarget()

    --[[

    
    local AIMoveToBuff = self:getBuffWithType("AIMoveTo")

    local to_tile = AIMoveToBuff.cfg.val_src
    local to_tile_arr = to_tile.split(to_tile,'|')
    local ttile = self:findCloseTileWithTarget( self.tileManager:getTile(  tonumber(to_tile_arr[1]) , tonumber(to_tile_arr[2])));
    return ttile;
    ]]
    local enemy = self:findCloseEnemy()
    if enemy == nil then
        if not self.isEnemy then
            local win_pos = self.battleLogic:getWinCondMoveTile();
            if win_pos ~= nil then
                local ttile = self:findCloseTileWithTarget( self.tileManager:getTile( win_pos.x, win_pos.y) , true);
                return ttile;
            end
        end
        return nil;
    end
    local ttile = self:findCloseTileWithTarget(enemy:getMyTile());

    return ttile;


end

function BattleHero:getDistance( x,y )
    return (self.x - x)*(self.x - x) + (self.y - y)*(self.y - y);
end

--找到最近的敌人
function BattleHero:findCloseEnemy( )
    local enemy = nil;
    local dis = 9999;
    --isObstacle
    for k,hero in pairs(self.battleLogic.heros) do
        if hero.isEnemy ~= self.isEnemy then
            local isCheck = false

            if hero.isObstacle then
                --if self:haveBuffWithType("ignoreImmunityObsHurt") then
                if hero.blockBreak == 1 then
                    isCheck = true
                end
            else
                isCheck = true
            end
            if isCheck then
                local mdis = self:getDistance(hero.x,hero.y);
                if mdis < dis then
                    dis = mdis;
                    enemy = hero;
                end
            end

        end
    end
    return enemy;
end

function BattleHero:findCloseTileWithTarget( _tgt , enable_pathsearch )
    
    local all_tiles = self:getAttackableTiles();
    local moveables = all_tiles.moveables;
    local ttile = nil;
    local mdis = 9999;

    local way_path = nil

    if enable_pathsearch then --性能考虑， 找终点的时候判断
        way_path = self.tileManager:findPath(self, _tgt)
        if way_path ~= nil then
            table.insert(way_path,{x = _tgt.x , y = _tgt.y})
        end
    end
    for k,tile in pairs(moveables) do
        if tile.x == _tgt.x and tile.y == _tgt.y then
            return tile
        end
        if tile:isStayAble() and tile.black_hole == nil then
            
            local dis = _tgt:getDistance(tile.x,tile.y);
            if tile.current ~= nil and tile.current.isEnemy ~= self.isEnemy and self:isEnemyInAttackRangeWithTarTile(tile,_tgt) then
                dis = dis - 100000
            end

            local _ptile = self:getTileInPath(tile,way_path)
            if _ptile ~= nil then
                dis = dis - 10000
            end

            --getTileInPath

            if dis < mdis then
                mdis = dis;
                ttile = tile;
            end
        end
    end
    return ttile;
end

function BattleHero:getTileInPath(_tile , _path)
    if _path == nil then
        return nil
    end
    for k, ptile in pairs(_path) do
        if _tile.x == ptile.x and _tile.y == ptile.y then
            return ptile
        end
    end
    return nil
end

--地板是否在自己的攻击范围内
function BattleHero:isEnemyInAttackRangeWithTarTile(tgt_tile,_tgt)

    local tiles = {}
    local range_tiles = self:getAttackRange()
    if not self.tileManager:isObstacleExsit(tgt_tile,_tgt) then

        for k, tile in pairs(range_tiles) do
            local _tile = self.tileManager:getTile(tile.x + tgt_tile.x, tile.y + tgt_tile.y)
            if _tile ~= nil and _tile.x == _tgt.x and _tile.y == _tgt.y then
                return true
            end
        end
    end
    return false
    
end



function BattleHero:findAIAttackTarget()
    local tiles = {}
    if self:isMoveAble() then --可以移动
        local all_tiles = self:getAttackableTiles();
        tiles = all_tiles.attack_tiles;
    else-- 不可以移动
        tiles = self:getAttackRangeTiles()
    end
    
    if #tiles == 0 then
        return nil;
    else
        local tile_aitargets = {}
        for k,tile in pairs(tiles) do
            if tile.current ~= nil and tile.current.isEnemy ~= self.isEnemy  then

                local obs_attackable = false
                if tile.current.isObstacle then

                    --if self:haveBuffWithType("ignoreImmunityObsHurt") then
                    if tile.current.blockBreak == 1 then
                        obs_attackable = true
                    end
                else
                    obs_attackable = true
                end
                if obs_attackable then
                        
                    local isEna = self:isEnemyAttackableWithoutRange(tile.current)
                    if isEna then
                        --return tile.current
                        table.insert( tile_aitargets, tile.current )
                    end
                end
            end
            
        end
        if #tile_aitargets > 0 then
            table.sort( tile_aitargets, function ( a,b )

                local weight_a = self:getAiAttackWeight(a)
                local weight_b = self:getAiAttackWeight(b)

                return weight_a > weight_b
            end)
            return tile_aitargets[1]
        end
    end
    return nil;
end

function BattleHero:getAiAttackWeight(_tgt)
    local weight = 0
    local hp_attack = self:getAttackTargetHp(_tgt,{ from_skill = 1 })
    if hp_attack > _tgt.hp then
        weight = weight + 100000; --能打死权重最高
    end
    weight = weight + hp_attack

    local AddOauntBuff = _tgt:getBuffWithType("AddOaunt");
    if AddOauntBuff ~= nil then
        weight = weight + AddOauntBuff.cfg.val;--嘲讽值
    end

    weight = weight + (20000 - _tgt.hp)
    --[[
    for i=1,#moveables do
        local move_tile = moveables[i];
        if move_tile:isStayAble() and  then
            
        end
    end]]
    --敌人没办法反击
    if not _tgt:isEnemyInRange(self) then
        weight = weight + 50000; --攻击距离不一样
    end
    --[[
    if self.attack_range ~= _tgt.attack_range then
        weight = weight + 50000; --攻击距离不一样
    end
    ]]
    --getRangeWithId isEnemyInRange
    return weight
end

--角色是否是玩家的
function BattleHero:isMe()
    if self.tileManager:ImP1() then
        return not self.isEnemy
    else
        return self.isEnemy
    end
end

function BattleHero:IsSummon( )
    return self.isSummon
end

function BattleHero:isPhantom()
    return self.isMirror
end
return BattleHero

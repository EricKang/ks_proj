local SkillCard = {
    releaseCache = {}, --缓存技能是否可以释放，避免多次计算  0 or nil ：未存储，1：true， 2： false
    chooseTileCache = nil
}

SkillCard.__index = SkillCard;

local SkillConfig = import "...Config.SkillConfig";
local RangeConfig = import "...Config.RangeConfig";
local BuffConfig = import "...Config.BuffConfig";

function SkillCard:New(pms)
	local self = {}; 
    setmetatable(self, SkillCard); 
    self.no = pms.no;--编号
    self.cd = 0;
    self.logic_skill = pms.logic_skill;--逻辑卡， 没有显示实例
    self.id = pms.id;
    self.isEnemy = pms.isEnemy;
    self.tileManager = pms.tileManager;
    self.battleLogic = pms.battleLogic;
    self.cfg = SkillConfig.instance():getConfigWithId(self.id);
    

    self.aiType =0;
    if self.cfg ~= nil then
        local rs = string.find(self.cfg.tag,"Ult")
        if rs then
            self.isUT = true;--君临技能
        end
        local rs2 = string.find(self.cfg.tag,"Com")
        if rs2 then
            self.isCom = true;--通用
        end
        if self.cfg.ai~= nil then
            self.aiType =self.cfg.ai;
        end
        if self.cfg.auto_aim ~= nil then
            self.autoAimType = self.cfg.auto_aim
        end
    else
        self.cfg = {}
        self.cfg.id = self.id
    end

    self.hero_id = pms.hero_id;--

    self.view = nil;--显示层


    return self;
end

function SkillCard:getSkillElement()
	-- body
	return self.cfg.element or 0;
end


function SkillCard:getSkillName()
	-- body
	return self.cfg.name;
end
function SkillCard:getSkillDesc()
	-- body
	return self.cfg.desc;
end

function SkillCard:getSkillIcon()
	-- body
	return self.cfg.icon;
end

--AI 判断是否不放
function SkillCard:isAICheckEnable()
    return true
end

--判断释放排序
function SkillCard:getAIOrder()

    --玩家自选AI
    local tgt = self:getOrgReleaseTarget();
    if tgt ~= nil then

        
        local ai_order = self.battleLogic:getCustomerAIHeroSkillOrder(tgt.cfg_id, self:getAICfgID() ,tgt.isEnemy)
        if ai_order ~= 0 then
            return ai_order
        end
        
    end

    if self.cfg.ai_order == nil then
        return 0
    end
    return self.cfg.ai_order
end

function SkillCard:getAICfgID()
    if self.cfg.prefab ~= nil and self.cfg.prefab ~= "" then
        return tonumber(self.cfg.prefab)
    end
    return self.cfg.id
end

function SkillCard:isFixCDEnable()

    --fix_cd
    --self.cfg.

    if self.cfg.fix_cd == nil or self.cfg.fix_cd == 0 then
        return true
    end
    local _num = self.cfg.fix_cd_none
    if _num == nil then
        _num = 0
    end
    if self.battleLogic.round % self.cfg.fix_cd == _num then
        return true
    end

    return false

end


--是不是可以释放技能
function SkillCard:isEnable()
    -- body

    --固定CD技能
    if not self:isFixCDEnable() then
        return false
    end
    
    --费不够
    if self:getCost() > self.battleLogic.cost then
        return false;
    end

    
    if self.hero_id == 0 or self.hero_id == nil then
        return true;
    end
    
    local tgt = self:getOrgReleaseTarget();

    if tgt == nil then
        return false;
    end

    if tgt:isDead() or not tgt:isReleaseSkillEnable() then--放不了技能
        return false;
    end

    if self.isFixSkill and tgt:isSkillInCD(self.cfg.id) then--CD中，不能释放
        return false;
    end


    --缴械buff
    if tgt:getBuffWithType("Jiaoxie") ~= nil then
        if string.find(self.cfg.tag, "Dmg") ~= nil then
            return false;
        end
    end


    --Ex_Cond
    if self.cfg.Ex_Cond ~= "" and self.cfg.Ex_Cond ~= nil then
        local Ex_Cond_ORG = self.cfg.Ex_Cond
        local Ex_Cond_Arr = {}
        if string.find(Ex_Cond_ORG, "&") == nil then
            table.insert( Ex_Cond_Arr, Ex_Cond_ORG )
        else
            Ex_Cond_Arr = self:split( Ex_Cond_ORG , "&" );
        end
        
        for Ex_Cond_Arr_k,Ex_Cond in pairs(Ex_Cond_Arr) do
                
            local cond_key = {}
            if string.find(Ex_Cond, "|") == nil then
                cond_key[Ex_Cond] = true;
            else
                local arr = self:split( Ex_Cond , "|" );
                cond_key[arr[1]] = arr[2];
            end

            for cndk,cndv in pairs(cond_key) do
                if cndk == "HasSummon" then
                    local summon = tgt:getSummonHero();
                    if summon == nil then
                        return false;
                    end
                elseif cndk == "MaxSummonObj" then--召唤物最多多少个
                    if #tgt.summon_list >= tonumber(cndv) then
                        return false;
                    end
                elseif cndk == "GenPhantomCount" then --幻象最多多少个
                    if #tgt.genphantom_list >= tonumber(cndv) then
                        return false;
                    end
                    --self.genphantom_list
                elseif cndk == "SelfHPMin" then
                    if tgt:getHPPercent() >= tonumber(cndv) then
                        return false;
                    end
                end
            end

        end

    end
    

    return true;
end

function SkillCard:getCost( )
    -- body
    local base_cost = self.cfg.cost;
    if base_cost == nil then
        base_cost = 0;
    end
    local ot = self:getOrgReleaseTarget();
    if ot ~= nil then
        local modcost = ot:getBuffWithType("ModCost");
        if modcost ~= nil then
            base_cost = base_cost + modcost.cfg.val
        end 
    end

    for k,bhero in pairs(self.battleLogic.heros) do

        if bhero.isEnemy == self.isEnemy then
            local allmodcost = bhero:getBuffWithType("AllModCost");
            if allmodcost ~= nil then
                base_cost = base_cost + allmodcost.cfg.val
            end
        end
    end
    
    --ModCost
    if base_cost < 0 then
        base_cost = 0;
    end
    return base_cost;
end

function SkillCard:setReleasePosition(_x,_y)
    -- body
    self.x = _x;
    self.y = _y;
end


--获取大于某个血量的敌人


--获取选择范围
function SkillCard:getChooseTiles()
    -- if self.chooseTileCache ~= nil then
    --     return self.chooseTileCache
    -- end

    local tiles = {}
    if self.cfg.select_rng == 125 then --全部友军
        tiles = self.tileManager:getTilesWithFlag( self.isEnemy );
        
    elseif self.cfg.select_rng == 160 then --全部角色

        tiles = self.tileManager:getNormalHeroTiles();
    elseif self.cfg.select_rng == 157 then
        local tmp_tiles = self.tileManager:getTilesWithFlag( self.isEnemy );
        local tgt = self:getSkillReleaseTarget();
        for k,v in pairs(tmp_tiles) do
            if tgt.x ~= v.x or tgt.y ~= v.y then
                table.insert( tiles,v )
            end
        end
    elseif self.cfg.select_rng == 138 then --全部敌军周围8格
        local etiles = self.tileManager:getTilesWithFlag( not self.isEnemy );
        
        local rangeCfgs = RangeConfig.instance():getRangeWithId( true, 12 )

        for k,etile in pairs(etiles) do
            for _k,_cfg in pairs(rangeCfgs) do
                local ntile = self.tileManager:getTile(etile.x + _cfg.x , etile.y + _cfg.y  );
                if ntile ~= nil and  not self:isTileIn(tiles,ntile.x,ntile.y) then
                    --table.insert( target_tiles,ntile.current )
                    --target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
                    table.insert( tiles,ntile )
                end
            end
        end
        --self:isTileIn(tiles,x,y)

    elseif self.cfg.select_rng == 0 or self.cfg.select_rng == nil then --自己
        local tgt = self:getSkillReleaseTarget();
        local _mytile = tgt:getMyTile();
        table.insert(tiles,_mytile);

    elseif self.cfg.select_rng == 121 then --全部敌人
        tiles = self.tileManager:getTilesWithFlag( (not self.isEnemy) );
    elseif self.cfg.select_rng == 129 then--具备xx地形的地板
        tiles = self.tileManager:getTilesWithTileCfg( self.cfg.sr_var );
    elseif self.cfg.select_rng == 131 then--上中下3行
        local tgt = self:getSkillReleaseTarget();
        local colomns = {tgt.y , tgt.y - 1 , tgt.y + 1}
        for k,col in pairs(colomns) do
            
            for _x=0,10 do
                
                local tt = self.tileManager:getTile(_x,col);
                if tt ~= nil then
                    table.insert(tiles,tt);
                end

            end

        end

    elseif self.cfg.select_rng == 110 then--全选
        local alltiles = self.tileManager.tiles;
        for k,v in pairs(alltiles) do
            table.insert( tiles,v );
        end
    elseif self.cfg.select_rng == 141 then --站在某个地形上的友军
        
    
        local tmps = self.tileManager:getTilesWithTileCfgId( self.cfg.sr_var );
        for tmpk,tmpv in pairs(tmps) do
            if tmpv.current ~= nil and tmpv.current.isEnemy == self.isEnemy then
                table.insert( tiles,tmpv );
            end
        end
    
    elseif self.cfg.select_rng == 151 then
        local tgt = self:getSkillReleaseTarget();
        local summon = tgt:getSummonHero();
        
        local rangeCfgs = RangeConfig.instance():getRangeWithId( self.isEnemy , self.cfg.sr_var )

        for _k,_cfg in pairs(rangeCfgs) do
            local ntile = self.tileManager:getTile(summon.x + _cfg.x , summon.y + _cfg.y  );
            if ntile ~= nil then
                table.insert( tiles,ntile );
            end
        end
    else

        local rangeCfgs = RangeConfig.instance():getRangeWithId( self.isEnemy, self.cfg.select_rng )
        --作用范围
        local tgt = self:getSkillReleaseTarget()
        for rgk,rgcfg in pairs(rangeCfgs) do
            
            local tx = tgt.x + rgcfg.x;
            local ty = tgt.y + rgcfg.y;

            local _tile = self.tileManager:getTile(tx,ty);

            if _tile ~= nil then
                table.insert(tiles,_tile);
            end

            if self.cfg.select_rotate == 6 or self.cfg.select_rotate == 7 then --左右旋转

                local hcfgx = -1*rgcfg.x; --水平判断
                local hcfgy = rgcfg.y;
                local htx = tgt.x + hcfgx;
                local hty = tgt.y + hcfgy;

                if not self:isTileIn(tiles,htx,hty) then
                    local _htile = self.tileManager:getTile(htx,hty);
                    if _htile ~= nil then 
                        table.insert(tiles,_htile);
                    end
                end
            end

            if self.cfg.select_rotate == 7 then --左右上下翻转

                --self:isTileIn(_blue,mo_tile.x,mo_tile.y)
                
                

                local vcfgx = rgcfg.y;--垂直上面判断
                local vcfgy = rgcfg.x;
                local vtx = tgt.x + vcfgx;
                local vty = tgt.y + vcfgy;
                if not self:isTileIn(tiles,vtx,vty) then
                    local _vtile = self.tileManager:getTile(vtx,vty);
                    if _vtile ~= nil then 
                        table.insert(tiles,_vtile);
                    end
                end

                local vbcfgx = rgcfg.y;--垂直上面判断
                local vbcfgy = -1*rgcfg.x;
                local vbtx = tgt.x + vbcfgx;
                local vbty = tgt.y + vbcfgy;
                if not self:isTileIn(tiles,vbtx,vbty) then
                    local _vbtile = self.tileManager:getTile(vbtx,vbty);
                    if _vbtile ~= nil then 
                        table.insert(tiles,_vbtile);
                    end
                end


            end

        end


    end

    local rs = {}
    if self.cfg.Ex_Cond == "NoSummon" then
        for i,v in ipairs(tiles) do
            if v.current == nil or v.current.isSummon ~= true then
                table.insert( rs, v)
            end
        end
    else
        rs = tiles
        tiles = nil
    end

    --阻挡选择（位移）
    if self.cfg.isBlock == 2 then
        self:blockTargets(rs)
    end

    --
    
    
    --self.tileManager.gridx
    self:removeOuterResult(rs)
    
    --忽略选中
    if self.cfg.ignore_block == 1  then
            --table.insert(removed,v)
        self:removeBlockTars(rs)
    end

    self:removeCommonRs(rs,1)

    --重新排序
    table.sort( rs,function(a,b)
        if a.x > b.x then
            return true
        elseif a.x < b.x then
            return false
        else
            if a.y > b.y then
                return true;
            else
                return false;
            end
        end

    end )

    -- self.chooseTileCache = rs
    return rs;
end

--忽略公用的
function SkillCard:removeCommonRs(rs,_from)
    --1 忽略选择， 2 忽略目标
    if _from == 2 then
        local removed = {}
        for k,v in pairs(rs) do
            if self.tileManager:isTileIllegal(v) and v.current ~= nil and v.current.isBlock == 2 then
                table.insert(removed,v)
            end
        end
        if #removed > 0 then

            for k,block_tile in pairs(removed) do

                for rsk,rsv in pairs(rs) do
                    if rsv.x == block_tile.x and rsv.y == block_tile.y then
                        table.remove(rs,rsk)
                        break;
                    end
                end
            end
        end
    end
end

--移除格子以外的
function SkillCard:removeOuterResult(rs)
    local removed = {}

    for k,v in pairs(rs) do

        --场外的NPC
        if v.x >= self.tileManager.gridx or v.x < 0 or v.y >= self.tileManager.gridy or v.y < 0 then
            table.insert(removed,v)
        end
        --移除选择
        
    end

    if #removed > 0 then

        for k,block_tile in pairs(removed) do

            for rsk,rsv in pairs(rs) do
                if rsv.x == block_tile.x and rsv.y == block_tile.y then
                    table.remove(rs,rsk)
                    break;
                end
            end
        end
    end
end



function SkillCard:getCloseWeight(  x , y  )
    local tgt = self:getSkillReleaseTarget();
    local tile = tgt:getMyTile();
    local weight = ((tile.x - x)*(tile.x - x) + (tile.y - y)*(tile.y - y))*100

    weight = weight + (tile.x - x) + (tile.y - y);

    return weight;
end


--默认的选择配置
function SkillCard:getTIlesWithWorkRngCfgDefault(target_tiles, choos_tiles , select_pos , work_rng )
    local rangeCfgs = RangeConfig.instance():getRangeWithId(self.isEnemy, work_rng )
    for k,sel_tile in pairs(choos_tiles) do
        --print("sel_tile:"..sel_tile.x.."   "..sel_tile.y);
        for _k,_cfg in pairs(rangeCfgs) do
            
            local ntile = self.tileManager:getTile(sel_tile.x + _cfg.x , sel_tile.y + _cfg.y  );

            if ntile ~= nil then
                --table.insert(target_tiles,ntile);
                target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
            end
        end
    end
    return target_tiles;
end

--getTIlesWithTargetCfg
function SkillCard:getTIlesWithWorkRngCfg( choos_tiles , select_pos )
    -- body
    --local tiles = {}

    local target_tiles = {};
    if self.cfg.work_rng == 153 then

        local isIn = self:isTileIn(choos_tiles,select_pos.x,select_pos.y)
        if isIn then
            target_tiles["x_"..select_pos.x.."y_"..select_pos.y] = self.tileManager:getTile(select_pos.x,select_pos.y);
        else
            return {};
        end
        
    --自己以及所有敌人
    elseif self.cfg.work_rng == 170 then

        local isIn = self:isTileIn(choos_tiles,select_pos.x,select_pos.y)
        if isIn then
            target_tiles["x_"..select_pos.x.."y_"..select_pos.y] = self.tileManager:getTile(select_pos.x,select_pos.y);
            local _tiles = self.tileManager:getTilesWithFlag( (not self.isEnemy) );
            for k,v in pairs(_tiles) do
                target_tiles["x_"..v.x.."y_"..v.y] = v
            end
        else
            return {};
        end
    
    elseif self.cfg.work_rng == 155 then -- 选中的点以及正常选项
        local isIn = self:isTileIn(choos_tiles,select_pos.x,select_pos.y)
        if isIn then
            target_tiles = self:getTIlesWithWorkRngCfgDefault(target_tiles, { select_pos } , select_pos ,self.cfg.wr_var )
        else
            return {};    
        end
        
    elseif self.cfg.work_rng == 147 then -- hp最少的友方单位
        local min_hp_tile = nil;
        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current.isEnemy == self.isEnemy then
                if min_hp_tile == nil then
                    min_hp_tile = _tile;
                else
                    if _tile.current:getHPPercent() < min_hp_tile.current:getHPPercent() then
                        min_hp_tile = _tile;
                    end
                end
            end
        end
        if min_hp_tile ~= nil then
            target_tiles["x_"..min_hp_tile.x.."y_"..min_hp_tile.y] = min_hp_tile;
        end
    elseif self.cfg.work_rng == 128 then
        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current.isEnemy ~= self.isEnemy then
                --table.insert(tiles,_tile);
                target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
            end
        end
    elseif self.cfg.work_rng == 154 then --血量低于自身xx数值的单位
        local tgt = self:getSkillReleaseTarget()
        local rlser_hp = tonumber(self.cfg.wr_var/100.0)*tgt:getMaxHP();
        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil then
                --table.insert(tiles,_tile);
                if rlser_hp > _tile.current.hp then
                    target_tiles["x_".._tile.x.."y_".._tile.y] = _tile; 
                end
            end
        end
    elseif self.cfg.work_rng == 101 then--有指定特殊buff的人

        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current:findBuffWithId( tonumber(self.cfg.wr_var) ) ~= nil then
                target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
            end
        end
    elseif self.cfg.work_rng == 150 then --距离最近友军
        
        local tgt = self:getSkillReleaseTarget()
        local max_len = 9999;
        local min_tile = nil;
        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current.isEnemy == self.isEnemy then
                local distance = (_tile.x - tgt.x)*(_tile.x - tgt.x) + (_tile.y - tgt.y)*(_tile.y - tgt.y);
                if distance < max_len then
                    max_len = distance;
                    min_tile = _tile;
                end
            end
        end
        if min_tile ~= nil then
            target_tiles["x_"..min_tile.x.."y_"..min_tile.y] = min_tile;
        end

    elseif self.cfg.work_rng == 120 or self.cfg.work_rng == 144 or self.cfg.work_rng == 145 then --120 距离最近的人    144同行第一个敌人及其上下 145 同行第一个敌人极其周围8格

        local tgt = self:getSkillReleaseTarget()
        local max_len = 9999;
        local min_tile = nil;
        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current.isEnemy ~= self.isEnemy then
                local distance = (_tile.x - tgt.x)*(_tile.x - tgt.x) + (_tile.y - tgt.y)*(_tile.y - tgt.y);
                if distance < max_len then
                    max_len = distance;
                    min_tile = _tile;
                end
            end
        end
        if min_tile ~= nil then
            target_tiles["x_"..min_tile.x.."y_"..min_tile.y] = min_tile;
            if self.cfg.work_rng == 144 then --同行第一个敌人及其上下
                local ty = min_tile.y + 1
                local by = min_tile.y - 1
                local tyt = self.tileManager:getTile(min_tile.x,ty)
                if tyt ~= nil and tyt.current ~= nil and tyt.current.isEnemy ~= self.isEnemy then
                    target_tiles["x_"..tyt.x.."y_"..tyt.y] = tyt;
                end
                local byt = self.tileManager:getTile(min_tile.x,by)
                if byt ~= nil and byt.current ~= nil and byt.current.isEnemy ~= self.isEnemy then
                    target_tiles["x_"..byt.x.."y_"..byt.y] = byt;
                end
            elseif self.cfg.work_rng == 145 then -- 同行第一个敌人极其周围8格
                local rangeCfgs = RangeConfig.instance():getRangeWithId( true, 12 )
                for _k,_cfg in pairs(rangeCfgs) do
                    local ntile = self.tileManager:getTile(min_tile.x + _cfg.x , min_tile.y + _cfg.y  );
                    if ntile ~= nil and ntile.current ~= nil and ntile.current.isEnemy ~= self.isEnemy then
                        --table.insert( target_tiles,ntile.current )
                        target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
                    end
                end
            end
        end
    elseif self.cfg.work_rng == 143 then
        --select_pos
        local select_tile = self.tileManager:getTile(select_pos.x , select_pos.y);
        if select_tile == nil or select_tile.current == nil or (select_tile.current ~= nil and select_tile.current.isEnemy ~= self.isEnemy) then
            return {}
        end
        local rangeCfgs = RangeConfig.instance():getRangeWithId( true, 12 )
        --作用范围
        for _k,_cfg in pairs(rangeCfgs) do
            
            local ntile = self.tileManager:getTile(select_pos.x + _cfg.x , select_pos.y + _cfg.y  );
            if ntile ~= nil and ntile.current ~= nil and ntile.current.isEnemy ~= self.isEnemy then
                --table.insert( target_tiles,ntile.current )
                target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
            end
        end    
        target_tiles["x_"..select_tile.x.."y_"..select_tile.y] = select_tile;

    elseif self.cfg.work_rng == 115 then--距离最近敌人及其面前空格


        local tgt = self:getSkillReleaseTarget()
        local max_len = 9999;
        local min_tile = nil;
        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current.isEnemy ~= self.isEnemy then
                local distance = (_tile.x - tgt.x)*(_tile.x - tgt.x) + (_tile.y - tgt.y)*(_tile.y - tgt.y);
                if distance < max_len then
                    max_len = distance;
                    min_tile = _tile;
                end
            end
        end
        if min_tile ~= nil then
            target_tiles["x_"..min_tile.x.."y_"..min_tile.y] = min_tile;

            local bx = nil;
            if tgt.x > min_tile.x then
                bx = min_tile.x + 1
            else
                bx = min_tile.x - 1
            end


            local btile = self.tileManager:getTile(bx,min_tile.y);

            if btile ~= nil and (btile:isStayAble() or  (btile.current ~= nil and btile.current.hero_id == tgt.hero_id)  ) then
                target_tiles["x_"..btile.x.."y_"..btile.y] = btile;
            else
                return {};--没有位置
            end

        end
    elseif self.cfg.work_rng == 127 then --距离最近的敌人以及后面的空格

        

        local tgt = self:getSkillReleaseTarget()
        --local max_len = 9999;
        local min_tile = nil;
        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current.isEnemy ~= self.isEnemy and select_pos.x == _tile.x and select_pos.y == _tile.y then
                --[[local distance = (_tile.x - tgt.x)*(_tile.x - tgt.x) + (_tile.y - tgt.y)*(_tile.y - tgt.y);
                if distance < max_len then
                    max_len = distance;
                    min_tile = _tile;
                end]]
                min_tile = _tile;
            end
        end
        if min_tile ~= nil then
            target_tiles["x_"..min_tile.x.."y_"..min_tile.y] = min_tile;

            local bx = nil;
            if not tgt.isEnemy then
                bx = min_tile.x + 1
            else
                bx = min_tile.x - 1
            end


            local btile = self.tileManager:getTile(bx,min_tile.y);

            if btile ~= nil and (btile:isStayAble() or  ( btile.current ~= nil and btile.current.hero_id == tgt.hero_id )  ) then
                target_tiles["x_"..btile.x.."y_"..btile.y] = btile;
            else
                return {};--没有位置
            end

        end
    elseif self.cfg.work_rng == 107 then --全选

        for k,_tile in pairs(choos_tiles) do
            target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
        end
    elseif self.cfg.work_rng == 140 then --整行 整列的敌人 和自己


        for k,_tile in pairs(choos_tiles) do
            
            for i=-10,10 do
                local _x = _tile.x + i;
                local _y = _tile.y;

                local tt = self.tileManager:getTile(_x,_y);
                if tt ~= nil and tt.current ~= nil and tt.current.isEnemy ~= self.isEnemy then
                    target_tiles["x_"..tt.x.."y_"..tt.y] = tt;
                end
            end
            for j=-5,5 do
                local _x = _tile.x;
                local _y = _tile.y + j;

                local tt = self.tileManager:getTile(_x,_y);
                if tt ~= nil and tt.current ~= nil and tt.current.isEnemy ~= self.isEnemy then
                    target_tiles["x_"..tt.x.."y_"..tt.y] = tt;
                end
            end
            target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
        end
    elseif self.cfg.work_rng == 133 then--最近的单个敌人

        
        table.sort( choos_tiles,function(ta,tb)
            
            local weight_a = self:getCloseWeight(   ta.x , ta.y  )
            local weight_b = self:getCloseWeight(   tb.x , tb.y  )
            if weight_a == weight_b then --相等取X
                return ta.x < tb.x
            end
            return weight_a < weight_b;
        end)
        target_tiles["x_"..choos_tiles[1].x.."y_"..choos_tiles[1].y] = choos_tiles[1];
        --[[
        for k,_tile in pairs(choos_tiles) do

        end]]

        
    elseif self.cfg.work_rng == 132 then -- 施放者和鼠标之间的敌人
        if #choos_tiles == 0 then
            return choos_tiles;
        end
        local tgt = self:getSkillReleaseTarget()
        --[[if self.cfg.rls_tgt == 1 then
            tgt = tgt:getSummonHero();
        end]]
        local max = -999999;
        local max_tl = nil;

        if choos_tiles[1].y == tgt.y then --同一行
            for tlk,tlv in pairs(choos_tiles) do
                local len = math.abs(  tgt.x - tlv.x );
                if len > max then
                    max = len;
                    max_tl = tlv;
                end
            end
        elseif choos_tiles[1].x == tgt.x then

            for tlk,tlv in pairs(choos_tiles) do
                local len = math.abs(  tgt.y - tlv.y );
                if len > max then
                    max = len;
                    max_tl = tlv;
                end
            end
        end

        for k,_tile in pairs(choos_tiles) do
            --target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
            if _tile.current ~= nil and _tile.current.isEnemy ~= self.isEnemy then
                target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
            end
        end

        target_tiles["x_"..max_tl.x.."y_"..max_tl.y] = max_tl;
        
        --[[if self.cfg.work_rng == 152 then
            --target_tiles["x_"..max_tl.x.."y_"..max_tl.y] = max_tl;
            local rangeCfgs = RangeConfig.instance():getRangeWithId(self.isEnemy,  2 )
            for rgk,rgvv in pairs(rangeCfgs) do
                local tl = self.tileManager:getTile(select_pos.x + rgvv.x , select_pos.y + rgvv.y)
                if tl ~= nil and tl.current ~= nil and tl.current.isEnemy ~= self.isEnemy then
                    target_tiles["x_"..tl.x.."y_"..tl.y] = tl;
                end
            end

        end]]
        

    elseif self.cfg.work_rng == 102 then --选中的目标以及有buff的敌人
        if #choos_tiles == 0 then
            return choos_tiles;
        end

        if choos_tiles[1].current == nil or choos_tiles[1].current.isEnemy == self.isEnemy then
            return {};
        end

        target_tiles["x_"..choos_tiles[1].x.."y_"..choos_tiles[1].y] = choos_tiles[1];
        local ntiles = self.tileManager:findEnemysWithBuffid( self.isEnemy , tonumber(self.cfg.wr_var) );
        for nk,nt in pairs(ntiles) do
            target_tiles["x_"..nt.x.."y_"..nt.y] = nt;
        end
        
    elseif self.cfg.work_rng == 103 then --选择的点和全部敌人
        
        --select_pos
        

        for k,_tile in pairs(choos_tiles) do
            if _tile.current ~= nil and _tile.current.isEnemy ~= self.isEnemy then
                target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
            end
        end
        target_tiles["x_"..select_pos.x.."y_"..select_pos.y] = self.tileManager:getTile(select_pos.x,select_pos.y);
    elseif self.cfg.work_rng == 104 then --选中的点以及上下左右的敌人

        local center_tile = self.tileManager:getTile(select_pos.x,select_pos.y);--选中的点
        target_tiles["x_"..select_pos.x.."y_"..select_pos.y] = center_tile

        local top_tile = self.tileManager:getTile(select_pos.x,select_pos.y + 1);
        local btm_tile = self.tileManager:getTile(select_pos.x,select_pos.y - 1);
        local rht_tile = self.tileManager:getTile(select_pos.x + 1,select_pos.y);
        local lft_tile = self.tileManager:getTile(select_pos.x - 1,select_pos.y);
        local tmps = {top_tile,btm_tile,rht_tile,lft_tile}

        for k,tmp in pairs(tmps) do
            if tmp ~= nil and tmp.current ~= nil and tmp.current.isEnemy ~= self.isEnemy then
                target_tiles["x_"..tmp.x.."y_"..tmp.y] = tmp
            end
        end
    elseif self.cfg.work_rng == 158 then --选择的点和A8+上下左右的敌人

        local center_tile = self.tileManager:getTile(select_pos.x,select_pos.y);--选中的点
        target_tiles["x_"..select_pos.x.."y_"..select_pos.y] = center_tile

        local top_tile = self.tileManager:getTile(select_pos.x,select_pos.y + 2);
        local btm_tile = self.tileManager:getTile(select_pos.x,select_pos.y - 2);
        local rht_tile = self.tileManager:getTile(select_pos.x + 2,select_pos.y);
        local lft_tile = self.tileManager:getTile(select_pos.x - 2,select_pos.y);

        local a81 = self.tileManager:getTile(select_pos.x - 1,select_pos.y + 1);
        local a82 = self.tileManager:getTile(select_pos.x ,select_pos.y + 1);
        local a83 = self.tileManager:getTile(select_pos.x + 1,select_pos.y + 1);
        local a84 = self.tileManager:getTile(select_pos.x - 1,select_pos.y);
        local a85 = self.tileManager:getTile(select_pos.x + 1,select_pos.y);
        local a86 = self.tileManager:getTile(select_pos.x - 1 ,select_pos.y - 1);
        local a87 = self.tileManager:getTile(select_pos.x ,select_pos.y - 1);
        local a88 = self.tileManager:getTile(select_pos.x + 1,select_pos.y - 1);

        local tmps = {top_tile,btm_tile,rht_tile,lft_tile,a81,a82,a83,a84,a85,a86,a87,a88}



        for k,tmp in pairs(tmps) do
            if tmp ~= nil and tmp.current ~= nil and tmp.current.isEnemy ~= self.isEnemy then
                target_tiles["x_"..tmp.x.."y_"..tmp.y] = tmp
            end
        end
    elseif self.cfg.work_rng == 156 then--自己周围8格召唤物以及选中周围以及周围8格敌人

        local tgt = self:getSkillReleaseTarget()

        local center_tile = self.tileManager:getTile(select_pos.x,select_pos.y);--选中的点
        if not center_tile:isStayAble() then
            return {}
        end
        
        local top_tile = self.tileManager:getTile(select_pos.x,select_pos.y + 1);
        local btm_tile = self.tileManager:getTile(select_pos.x,select_pos.y - 1);
        local rht_tile = self.tileManager:getTile(select_pos.x + 1,select_pos.y);
        local lft_tile = self.tileManager:getTile(select_pos.x - 1,select_pos.y);
        local rt_tile = self.tileManager:getTile(select_pos.x + 1,select_pos.y + 1);
        local lt_tile = self.tileManager:getTile(select_pos.x - 1,select_pos.y + 1);
        local rb_tile = self.tileManager:getTile(select_pos.x + 1,select_pos.y - 1);
        local lb_tile = self.tileManager:getTile(select_pos.x - 1,select_pos.y - 1);
        local tmps = {top_tile,btm_tile,rht_tile,lft_tile,rt_tile,lt_tile,rb_tile,lb_tile}
        local enemy_count = 0
        for k,tmp in pairs(tmps) do
            if tmp ~= nil and tmp.current ~= nil and tmp.current.isEnemy ~= self.isEnemy then
                target_tiles["x_"..tmp.x.."y_"..tmp.y] = tmp
                enemy_count = enemy_count + 1
            end
        end
        if enemy_count == 0 then
            return {}
        end

        target_tiles["x_"..tgt.x.."y_"..tgt.y] = tgt:getMyTile()
        target_tiles["x_"..select_pos.x.."y_"..select_pos.y] = center_tile
        
        local mtop_tile = self.tileManager:getTile(tgt.x,tgt.y + 1);
        local mbtm_tile = self.tileManager:getTile(tgt.x,tgt.y - 1);
        local mrht_tile = self.tileManager:getTile(tgt.x + 1,tgt.y);
        local mlft_tile = self.tileManager:getTile(tgt.x - 1,tgt.y);
        local mrt_tile = self.tileManager:getTile(tgt.x + 1,tgt.y + 1);
        local mlt_tile = self.tileManager:getTile(tgt.x - 1,tgt.y + 1);
        local mrb_tile = self.tileManager:getTile(tgt.x + 1,tgt.y - 1);
        local mlb_tile = self.tileManager:getTile(tgt.x - 1,tgt.y - 1);
        local mtmps = {mtop_tile,mbtm_tile,mrht_tile,mlft_tile,mrt_tile,mlt_tile,mrb_tile,mlb_tile}

        for k,tmp in pairs(mtmps) do
            if tmp ~= nil and tmp.current ~= nil and tgt:isMySummonChild(tmp.current) then
                target_tiles["x_"..tmp.x.."y_"..tmp.y] = tmp
            end
        end


    elseif self.cfg.work_rng == 136 then--选中的敌人及离其1格的空格
        local center_tile = self.tileManager:getTile(select_pos.x,select_pos.y);--选中的点
        if center_tile.current ~= nil and center_tile.current.isEnemy ~= self.isEnemy then
            
            local tmpx = -2;
            if self.isEnemy then
                tmpx = 2;
            end


            local tgt = self:getSkillReleaseTarget()
            if not self.isEnemy and center_tile.x < tgt.x then
                tmpx = tmpx*-1;
            elseif self.isEnemy and center_tile.x > tgt.x then
                tmpx = tmpx*-1;
            end
            

            local next_tile = self.tileManager:getTile(select_pos.x + tmpx , select_pos.y );
            if next_tile == nil  then
                return {}
            else
                --or ( not next_tile:isStayAble() and next_tile.current.hero_id ~= self.hero_id  )
                if next_tile:isStayAble() or (next_tile.current ~= nil and next_tile.current.hero_id == self.hero_id) then
                    target_tiles["x_"..center_tile.x.."y_"..center_tile.y] = center_tile
                    target_tiles["x_"..next_tile.x.."y_"..next_tile.y] = next_tile
                else
                    return {}
                end
                
            end
            
        else
            return {};
        end
    elseif self.cfg.work_rng == 124 then--选中的敌人及其面前的空格
        local center_tile = self.tileManager:getTile(select_pos.x,select_pos.y);--选中的点
        if center_tile.current ~= nil and center_tile.current.isEnemy ~= self.isEnemy then
            
            local tmpx = -1;
            if self.isEnemy then
                tmpx = 1;
            end

            local next_tile = self.tileManager:getTile(select_pos.x + tmpx , select_pos.y );
            if next_tile == nil  then
                return {}
            else
                --or ( not next_tile:isStayAble() and next_tile.current.hero_id ~= self.hero_id  )
                if next_tile:isStayAble() or (next_tile.current ~= nil and next_tile.current.hero_id == self.hero_id) then
                    target_tiles["x_"..center_tile.x.."y_"..center_tile.y] = center_tile
                    target_tiles["x_"..next_tile.x.."y_"..next_tile.y] = next_tile
                else
                    return {}
                end
                
            end
            
        else
            return {};
        end

    
    elseif self.cfg.work_rng == 148 then --带有指定tagbuff的单位
        -- 12 Mabi
        for k,sel_tile in pairs(choos_tiles) do
            --print(k,v)
            if sel_tile.current ~= nil and sel_tile.current:haveBuffWithTag(self.cfg.wr_var) then
                target_tiles["x_"..sel_tile.x.."y_"..sel_tile.y] = sel_tile
            end
        end
    else
        
        --[[local rangeCfgs = RangeConfig.instance():getRangeWithId(self.isEnemy, self.cfg.work_rng )
        for k,sel_tile in pairs(choos_tiles) do
            --print("sel_tile:"..sel_tile.x.."   "..sel_tile.y);
            for _k,_cfg in pairs(rangeCfgs) do
                
                local ntile = self.tileManager:getTile(sel_tile.x + _cfg.x , sel_tile.y + _cfg.y  );

                if ntile ~= nil then
                    --table.insert(target_tiles,ntile);
                    target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
                end
            end

        end]]
        target_tiles = self:getTIlesWithWorkRngCfgDefault(target_tiles, choos_tiles , select_pos ,self.cfg.work_rng )
    end

    if self.cfg.wr_var2 ~= "" and self.cfg.wr_var2 ~= nil then
        local arr_var2 = self:split( self.cfg.wr_var2 , "|" );
        if arr_var2[1] == "StandAtTag" then
            local _tag = arr_var2[2]
            --isTag
            
            for k,var2sel_tile in pairs(choos_tiles) do
                --print(k,v)
                if  var2sel_tile.current ~= nil and var2sel_tile:isTag(_tag) then
                    target_tiles["x_"..var2sel_tile.x.."y_"..var2sel_tile.y] = var2sel_tile
                end
            end
        end
    end

    local tmp = {}
    for k,v in pairs(target_tiles) do
        table.insert(tmp,v);
    end
    return tmp;

    --[[
    for k,tile in pairs(choos_tiles) do
            
        if self.cfg.target == 4 then--敌人或者地板

            if tile.current == nil or tile.current.isEnemy ~= self.isEnemy then
                table.insert(tiles,tile);
            end

        elseif self.cfg.target == 5 then --友方或者地板

            if tile.current == nil or tile.current.isEnemy == self.isEnemy then
                table.insert(tiles,tile);
            end
        elseif self.cfg.target == 6 then--地板敌人友方
            table.insert(tiles,tile);
        elseif self.cfg.target == 2 then --友方
            if tile.current ~= nil and tile.current.isEnemy == self.isEnemy then
                table.insert(tiles,tile);
            end
        elseif self.cfg.target == 1 then
            if tile.current ~= nil and tile.current.isEnemy ~= self.isEnemy then
                table.insert(tiles,tile);
            end

        end


    end]]
    --return tiles;
end

function SkillCard:getOrgReleaseTarget( )
    -- body
    local hero = self.battleLogic:getHeroWithId( self.hero_id );
    return hero;
end
--获取释放着
function SkillCard:getSkillReleaseTarget( )
    local hero = self:getOrgReleaseTarget();
    if self.cfg.rls_tgt == 1 then
        return hero:getSummonHero();
    else
        return hero;
    end
    --return tmp;
end

function SkillCard:getWorkTargetsIgnoreFloor(tiles)
    local targets = self:getWorkTargets(tiles)
    local noFloorTargets = {}
    for k, v in pairs(targets) do
        if v.current ~= nil then
            table.insert(noFloorTargets, v)
        end
    end
    return noFloorTargets
end

function SkillCard:getWorkTargets(tiles)--获取目标
    -- body
    local target_tiles = {}

    --[[if self.cfg.work_rng == 128 then --所有敌人
        for k,sel_tile in pairs(tiles) do
            --print("sel_tile:"..sel_tile.x.."  "..sel_tile.y);
            local ntile = self.tileManager:getTile(sel_tile.x , sel_tile.y  );
            if ntile ~= nil and ntile.current ~= nil and ntile.current.isEnemy ~= self.isEnemy then
                --print("target_tiles :"..sel_tile.x.."  "..sel_tile.y);
                target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
            end
        end]]
    if self.cfg.w_target == 4 then --敌人或地板
        --print("self.cfg.w_target == 4");
        for k,effect_tile in pairs(tiles) do
            if effect_tile.current == nil or (effect_tile.current ~= nil and effect_tile.current.isEnemy ~= self.isEnemy) then
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
            end

        end
    elseif self.cfg.w_target == 1 then--敌人
        --print("self.cfg.w_target == 1 then--敌人 ");
        for k,effect_tile in pairs(tiles) do
            --print("x_"..effect_tile.x.."y_"..effect_tile.y);
            if (effect_tile.current ~= nil and effect_tile.current.isEnemy ~= self.isEnemy) then
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
            end
        end
    elseif self.cfg.w_target == 3 then--敌人 或 友方
        --print("self.cfg.w_target == 1 then--敌人 ");
        for k,effect_tile in pairs(tiles) do
            --print("x_"..effect_tile.x.."y_"..effect_tile.y);
            if (effect_tile.current ~= nil ) then
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
            end
        end

    elseif self.cfg.w_target == 2 then--友方
        --local tgt = self:getSkillReleaseTarget();
        for k,effect_tile in pairs(tiles) do

            if (effect_tile.current ~= nil and effect_tile.current.isEnemy == self.isEnemy and effect_tile.current.hero_id ~= self.hero_id ) then
                if self.cfg.Ex_Cond ~= "NoSummon" or effect_tile.current.summonParent == nil then
                    target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
                end
            end
        end
    elseif self.cfg.w_target == 8 then--自身与友方
        local tnum = 0
        for k,effect_tile in pairs(tiles) do

            if (effect_tile.current ~= nil and effect_tile.current.isEnemy == self.isEnemy   ) then
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
                tnum = tnum + 1
            end
        end
        --[[
        if tnum > 0 then
            local tgt = self:getSkillReleaseTarget();
            target_tiles["x_"..tgt.x.."y_"..tgt.y] = tgt:getMyTile();
        end]]


    elseif self.cfg.w_target == 6 then--地板，敌人，友方
        
            for k,effect_tile in pairs(tiles) do
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
            end
    elseif self.cfg.w_target == 5 then--地板 ，友方
        for k,effect_tile in pairs(tiles) do
            if (effect_tile.current == nil or effect_tile.current.isEnemy == self.isEnemy) then
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
            end
        end
    elseif self.cfg.w_target == 7 then --地板
        for k,effect_tile in pairs(tiles) do
            if (effect_tile.current == nil  ) then
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
            end
        end
    elseif self.cfg.w_target == 12 or self.cfg.w_target == 14 then --离自己最远的地板，所有敌人 
        
        local tgt = self:getSkillReleaseTarget()
        --[[local mt = tgt:getMyTile();
        target_tiles["x_"..mt.x.."y_"..mt.y] = mt;]]


        
        local max = -999999;
        local max_tl = nil;

        if tiles[1].y == tgt.y then --同一行
            for tlk,tlv in pairs(tiles) do
                local len = math.abs(  tgt.x - tlv.x );
                if len > max then
                    max = len;
                    max_tl = tlv;
                end
            end
        elseif tiles[1].x == tgt.x then

            for tlk,tlv in pairs(tiles) do
                local len = math.abs(  tgt.y - tlv.y );
                if len > max then
                    max = len;
                    max_tl = tlv;
                end
            end
        end
        if max_tl.current == nil then
            target_tiles["x_"..max_tl.x.."y_"..max_tl.y] = max_tl;--最远的
        end

        
        for k,_tile in pairs(tiles) do
            --target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
            if _tile.current ~= nil and _tile.current.isEnemy ~= self.isEnemy then
                target_tiles["x_".._tile.x.."y_".._tile.y] = _tile;
            end
        end
        
        if self.cfg.w_target == 14 then
            local rangeCfgs = RangeConfig.instance():getRangeWithId(self.isEnemy,  2 )
            for rgk,rgvv in pairs(rangeCfgs) do
                local tl = self.tileManager:getTile(max_tl.x + rgvv.x , max_tl.y + rgvv.y)
                if tl ~= nil and tl.current ~= nil and tl.current.isEnemy ~= self.isEnemy   then
                    target_tiles["x_"..tl.x.."y_"..tl.y] = tl;
                    --table.insert(ntiles,tl);
                end
            end
        end
        

    elseif self.cfg.w_target == 13 then --可以站立的地板
        for k,effect_tile in pairs(tiles) do
            if (effect_tile.current == nil and effect_tile:isStayAble()  ) then
                target_tiles["x_"..effect_tile.x.."y_"..effect_tile.y] = effect_tile;
            end
        end
    else

        --[[local rangeCfgs = RangeConfig.instance():getRangeWithId( self.cfg.work_rng )
        --作用范围
        for k,sel_tile in pairs(tiles) do
            for _k,_cfg in pairs(rangeCfgs) do
                
                local ntile = self.tileManager:getTile(sel_tile.x + _cfg.x , sel_tile.y + _cfg.y  );

                if ntile ~= nil then
                    --table.insert(target_tiles,ntile);
                    target_tiles["x_"..ntile.x.."y_"..ntile.y] = ntile;
                end
            end

        end]]
    end

    local tmp = {}
    for k,v in pairs(target_tiles) do
        table.insert(tmp,v);
    end
    return tmp;
end

--获得有效的瓷砖
function SkillCard:getEffectTiles( )
	-- 选择范围
    local tiles = self:getChooseTiles()--获取选择范围

    print("tiles:#tiles:"..#tiles);

    local target_tiles = self:getWorkTargets(tiles);--获取目标

    
    return target_tiles;
end

function SkillCard:initSkillDisplayTypeDic()
    
end

function SkillCard:getDisplayTiles()--获得技能显示
    -- body
    local rngType = 0
    
    local skill_rng = self.cfg.skill_rng
    local select_rng = self.cfg.select_rng
    local skillid = self.cfg.id
    if skill_rng ~= nil then
        if table.indexOf(skillType1, skill_rng) then
            -- if self:isRockerSkill() then
            --     rngType = 1
            -- else
            --     rngType = 7
            -- end
            rngType = 7
        elseif table.indexOf(skillType2, skill_rng) then
            rngType = 2
        elseif table.indexOf(skillType3, skill_rng) then
            rngType = 3
        elseif table.indexOf(skillType4, skill_rng) then
            rngType = 4
        elseif table.indexOf(skillType5, skill_rng) then
            rngType = 5
        elseif table.indexOf(skillType6, skill_rng) then
            rngType = 6
        elseif table.indexOf(skillType7, skill_rng) then
            rngType = 7
        elseif table.indexOf(skillType8, skill_rng) then
            rngType = 8
        elseif table.indexOf(skillType9, skill_rng) then
            rngType = 9
        end
    end
    if rngType == 1 then
        local dir = "right"
        local mo_tile = self:computeAimTile()
        local rt = self:getSkillReleaseTarget();

        if mo_tile ~= nil then
            --print("mo_tile ~= nil");
            if not rt:isTargetRight(mo_tile.x) then
                dir = "left"
            end
        end

        local _blue = {};
        local _yellow = {};
        local _light_blue = {};
        local _deep_blue = {};



        if dir == "right" then
            _blue = self.tileManager:getRightTiles(self.isEnemy,rt.x,rt.y); 
            _yellow = self:getWorkTargets(_blue);--获取目标
            _light_blue = self.tileManager:getLeftTiles(self.isEnemy,rt.x,rt.y); 
            _deep_blue = self:getWorkTargetsIgnoreFloor(_light_blue)
        else
            _blue = self.tileManager:getLeftTiles(self.isEnemy,rt.x,rt.y); 
            _yellow = self:getWorkTargets(_blue);--获取目标
            _light_blue = self.tileManager:getRightTiles(self.isEnemy,rt.x,rt.y); 
            _deep_blue = self:getWorkTargetsIgnoreFloor(_light_blue)
        end

        --[[_blue = self:getChooseTiles();
        _yellow = self:getEffectTiles();]]

        _blue = self.tileManager:removeSameTiles(_blue,_yellow);--移除相同的


        _blue = self.tileManager:removeSameTiles(_blue,_light_blue);--移除相同的

        _light_blue = self.tileManager:removeSameTiles(_light_blue, _deep_blue)

        return { blue = _blue , yellow = _yellow , light_blue = _light_blue, deep_blue = _deep_blue };
    --elseif self.id == 20085 or self.id == 20125 then--散射箭
    elseif rngType == 2 then
        local _light_blue = self:getChooseTiles();
        local _blue = {};
        local _yellow = {};
        local _deep_blue = {}

        local mo_tile = self:computeAimTile()

        if mo_tile ~= nil then
            _blue = self:getChoosedTilesWithXY( mo_tile.x,mo_tile.y )
            _yellow = self:getSkillTargets(mo_tile.x,mo_tile.y)
        end

        _light_blue = self.tileManager:removeSameTiles(_light_blue,_blue);--移除相同的
        _deep_blue = self:getWorkTargetsIgnoreFloor(_light_blue);
        _light_blue = self.tileManager:removeSameTiles(_light_blue, _deep_blue);
        _blue = self.tileManager:removeSameTiles(_blue,_yellow);--移除相同的
        return { blue = _blue   , light_blue = _light_blue , yellow = _yellow, deep_blue = _deep_blue };
    elseif rngType == 3 then
        local _blue = self:getChooseTiles()
        local _deepBluedge = {}
        local _yellow = {}
        local mo_tile = self:computeAimTile()
        local rt = self:getSkillReleaseTarget();

        if mo_tile ~= nil then
            _yellow = self:getSkillTargets(mo_tile.x,mo_tile.y);
        end

        if #_yellow == 0 then
            if #_blue > 0 then
                -- _deepBluedge = self:getWorkTargets(_blue,true)
                _deepBluedge = self:getSkillTargets(_blue[1].x,_blue[1].y);
            end
        end

        self.tileManager:removeSameTiles(_deepBluedge, _yellow)
        
        return {deepbluedge = _deepBluedge, yellow = _yellow}
    elseif rngType == 4 then
        local _blue = self:getChooseTiles();
        local _deepBluedge = self:getWorkTargetsIgnoreFloor(_blue)
        local _yellow = {}

        local mo_tile = self:computeAimTile()

        if mo_tile ~= nil then
            if self:isTileIn(_blue, mo_tile.x,mo_tile.y) then
                if skillid == 20121 or skillid == 50081 or skillid == 50082 then
                    _yellow = self:getSkillTargets(mo_tile.x, mo_tile.y)
                else
                    _yellow = self:getTIlesWithWorkRngCfg({mo_tile}  , {x=mo_tile.x,y=mo_tile.y} );
                end
            end
        end

        _deepBluedge = self.tileManager:removeSameTiles(_deepBluedge, _yellow)
        _blue = self.tileManager:removeSameTiles(_blue, _deepBluedge)
        _blue = self.tileManager:removeSameTiles(_blue, _yellow)

        return { blue = _blue , yellow = _yellow, deepbluedge = _deepBluedge};
        -- return {blue = _blue , yellow = _yellow};
    --elseif  self.id == 20012 or self.id == 20035 or self.id == 20006 or self.id == 20096 or self.id == 20037 or self.id == 20039  then
    elseif rngType == 5 then
        local _blue = self:getChooseTiles();
        local _yellow = {}
        local _deepBluedge = {}
        local _deep_blue = {}
        _deep_blue = self:getWorkTargets(_blue)
        _deepBluedge = self:getWorkTargetsIgnoreFloor(_blue)

        local mo_tile = self:computeAimTile()
        local rt = self:getSkillReleaseTarget();

        if mo_tile ~= nil then
            if self:isTileIn(_deep_blue, mo_tile.x, mo_tile.y) then
                _yellow = {mo_tile}
            end
        end

        self.tileManager:removeSameTiles(_blue, _deepBluedge)
        self.tileManager:removeSameTiles(_deepBluedge, _yellow)
        self.tileManager:removeSameTiles(_blue, _yellow)
        return {blue = _blue, yellow = _yellow, deepbluedge = _deepBluedge}
    elseif rngType == 6 then
        local _blue = self:getChooseTiles()
        local _deepBluedge = {}
        local _yellow = {}

        local mo_tile = self:computeAimTile()
        local rt = self:getSkillReleaseTarget();

        if mo_tile ~= nil then
            _yellow = {mo_tile}--self:getSkillTargets(mo_tile.x,mo_tile.y);
        end

        -- if #_yellow == 0 then
        if #_blue > 0 then
            _deepBluedge = self:getWorkTargetsIgnoreFloor(_blue)
        end
        -- end
        self.tileManager:removeSameTiles(_deepBluedge, _yellow)
        
        return {deepbluedge = _deepBluedge, yellow = _yellow}
    elseif rngType == 7 then
        local _blue = self:getChooseTiles()

        local mo_tile = self:computeAimTile()
        local rt = self:getSkillReleaseTarget();

        local dir = "right"
        local _yellow = {};
        local _light_blue = {};
        local _deep_blue = {};
        local _deepBluedge = {};

        --test
        -- mo_tile = {x = 8, y = 1}
        if mo_tile ~= nil then
            --print("mo_tile ~= nil");
            -- luaIdePrintWarn("mo_tile's x and y: ".. mo_tile.x .. " && ".. mo_tile.y)
            if not rt:isTargetRight(mo_tile.x) then
                dir = "left"
            end
            _yellow = self:getSkillTargets(mo_tile.x,mo_tile.y);
        end

        local _light_blue = self:getTileOnTargetOneSide(_blue, rt, dir)
        self.tileManager:removeSameTiles(_blue, _light_blue)
        if #_yellow == 0 then
            if #_blue > 0 then
                _deepBluedge = self:getWorkTargetsIgnoreFloor(_blue)
                -- _deepBluedge = self:getSkillTargets(_blue[1].x,_blue[1].y);
            end
        end
        
        if #_light_blue > 0 then
            _deep_blue = self:getWorkTargetsIgnoreFloor(_light_blue)
            -- _deep_blue = self:getSkillTargets(_light_blue[1].x,_light_blue[1].y);
        end

        self.tileManager:removeSameTiles(_blue, _yellow)
        self.tileManager:removeSameTiles(_blue, _deepBluedge)
        self.tileManager:removeSameTiles(_light_blue, _deep_blue)
        return {blue = _blue, yellow = _yellow, light_blue = _light_blue, deep_blue = _deep_blue, deepbluedge = _deepBluedge}
    elseif rngType == 8 then
        local _blue = self:getChooseTiles();
        local _deepBluedge = self:getWorkTargetsIgnoreFloor(_blue)
        local _yellow = {}

        local mo_tile = self:computeAimTile()
        local rt = self:getSkillReleaseTarget(); 

        if mo_tile ~= nil then
            if self:isTileIn(_blue,mo_tile.x,mo_tile.y) then
                _yellow = self:getChoosedTilesWithXY(mo_tile.x ,mo_tile.y );
            end
        end

        _deepBluedge = self.tileManager:removeSameTiles(_deepBluedge, _yellow)
        _blue = self.tileManager:removeSameTiles(_blue, _deepBluedge)
        _blue = self.tileManager:removeSameTiles(_blue, _yellow)

        return { blue = _blue , yellow = _yellow, deepbluedge = _deepBluedge};
    elseif rngType == 9 then
        local _blue = self:getChooseTiles();
        local _yellow = {}

        local mo_tile = self:computeAimTile()

        if mo_tile ~= nil then
            if self:isTileIn(_blue,mo_tile.x,mo_tile.y) then
                -- _yellow = self:getTIlesWithWorkRngCfg(_blue  , {x=mo_tile.x,y=mo_tile.y} );
                _yellow = self:getSkillTargets(mo_tile.x, mo_tile.y)
            end
        end

        _blue = self.tileManager:removeSameTiles(_blue, _yellow)

        return { blue = _blue , yellow = _yellow};
    else
        local _blue = self:getChooseTiles();
        local _yellow = {};

        local mo_tile = self:computeAimTile()

        if mo_tile ~= nil then
            _yellow = self:getSkillTargets(mo_tile.x,mo_tile.y);
        end

        _blue = self.tileManager:removeSameTiles(_blue,_yellow);--移除相同的
        return {blue = _blue, yellow = _yellow};
    end

    -- local _blue = self:getChooseTiles()

    --print("#_blue:"..#_blue);
    return { blue = _blue };--默认显示可以选择的瓷砖
end

function SkillCard:getTileOnTargetOneSide(tiles,target,dir)
    local tmp = {}
    local op = 1
    if dir == "left" then
        op = -1
    end
    for k, v in pairs(tiles) do
        if op * (target.x - v.x) > 0 then
            table.insert( tmp, v)
        end
    end
    return tmp
end

function SkillCard:isRockerSkill()
    -- if self.cfg.select_rng == 111 then
    --     return true
    -- end
    local rotate = self.cfg.select_rotate
    if rotate == 6 or rotate == 7 then
        return true;
    end

    -- local skillRng = self.cfg.skill_rng
    -- local selectRng = self.cfg.select_rng
    -- local workRng = self.cfg.work_rng

    -- if skillRng == 0 or skillRng == 16 or skillRng == 22 or skillRng == 29 or skillRng == 34 then
    --     if selectRng == 111 or selectRng == 7 then
    --         if workRng == 107 or workRng == 115 or workRng == 120 or workRng == 122 or workRng == 128 or workRng == 144 or workRng == 145 then
    --             return true;
    --         end
    --     end
    -- end

    return false
end

function SkillCard:computeAimTile()
    local mo_tile = self.tileManager:getMouseOverTile(self );
    local releaseTile = mo_tile
    if self.cfg.prefab ~= nil and tonumber(self.cfg.prefab) == 20096 then
        self.lastCanReleaseTile = mo_tile
        return releaseTile
    end

    if mo_tile == nil or not self:isTargetInChooseList(mo_tile.x, mo_tile.y) then
        -- 摇杆技能优先摇杆，不判断上一次可释放技能点
        if self:isRockerSkill() then
            if self.rockerAim ~= nil then
                self.lastCanReleaseTile = self.rockerAim
                return self.rockerAim
            end
        else
            if self.lastCanReleaseTile ~= nil then
                return self.lastCanReleaseTile
            end
        end

        if self.autoAim ~= nil then
            return self.autoAim
        end
        --自动瞄准
        local rt = self:getSkillReleaseTarget();
        releaseTile = self.battleLogic:aiGetSkillBestReleaseTile(rt, self)
        if releaseTile ~= nil then
            self.autoAim = releaseTile
            self.lastCanReleaseTile = releaseTile
            --luaIdePrintWarn("computeAimTile: compute and return autoAim x:"..self.autoAim.x.." y:"..self.autoAim.y);
        end 
        
    else
        self.lastCanReleaseTile = mo_tile
        releaseTile = mo_tile
        --luaIdePrintWarn("computeAimTile: return mo_tile x:"..mo_tile.x.." y:"..mo_tile.y);
    end
    return releaseTile
end

--虚拟摇杆技能

function SkillCard:setSkillAimByRocker(dir)
    if dir == nil or dir == self.lastRockerDir then
        return
    end

    self.lastRockerDir = dir

    local rt = self:getSkillReleaseTarget();
    if rt == nil then
        return
    end

    local releasePos = {}
    local dirPara = 1
    if not self.tileManager:ImP1() then
        dirPara = -1
    end
    --only left and right
    if self.cfg.select_rotate == 6 then
        if dir == 1 or dir == 2 or dir == 3 then --right
            -- if dirPara == 1 then
            --     releasePos.x = self.tileManager.gridx - 1
            -- else
            --     releasePos.x = 0
            -- end
            releasePos.x = rt.x + dirPara
            releasePos.y = rt.y
        elseif dir == 5 or dir == 6 or dir == 7 then --left
            -- if dirPara == 1 then
            --     releasePos.x = 0
            -- else
            --     releasePos.x = self.tileManager.gridx - 1
            -- end
            releasePos.x = rt.x - dirPara
            releasePos.y = rt.y
        end
    else --4 directions
        if dir == 0 or dir == 1 or dir == 7 then    --top
            releasePos.x = rt.x 
            releasePos.y = rt.y + 1--self.tileManager.gridy - 1
        elseif dir == 2 then    --right
            -- if dirPara == 1 then
            --     releasePos.x = self.tileManager.gridx - 1
            -- else
            --     releasePos.x = 0
            -- end
            releasePos.x = rt.x + dirPara
            releasePos.y = rt.y
        elseif dir == 3 or dir == 4 or dir == 5 then --down
            releasePos.x = rt.x 
            releasePos.y = rt.y - 1--0
        elseif dir == 6 then --left
            -- if dirPara == 1 then
            --     releasePos.x = 0
            -- else
            --     releasePos.x = self.tileManager.gridx - 1
            -- end
            releasePos.x = rt.x - dirPara
            releasePos.y = rt.y
        end
    end
    if self:isReleaseTargetEnable(releasePos.x,releasePos.y) then
        local rockerAim = self.tileManager:getTile(releasePos.x, releasePos.y)
        self.rockerAim = rockerAim
        -- luaIdePrintWarn("rocker release pos is x:"..releasePos.x.. " y:"..releasePos.y)
    end
end

function SkillCard:clearAutoAim()
    self.autoAim = nil
end

function SkillCard:clearLastAiTile()
    self.lastCanReleaseTile = nil
end

function SkillCard:clearRockerAim( )
    self.rockerAim = nil
end

function SkillCard:clear( )
    self:clearAutoAim()
    self:clearLastAiTile()
    self:clearRockerAim()
end

function SkillCard:getLastCanReleaseTile( )
    return self.lastCanReleaseTile
end

function SkillCard:isTileIn(tiles,x,y)
    -- body
    for k,v in pairs(tiles) do
        if v.x == x and v.y == y then
            return true;
        end
    end
    return false;
end

function SkillCard:isTargetInChooseList( _x,_y )
    -- body
    local tiles = self:getChooseTiles();

    for k,_tile in pairs(tiles) do
        if _tile.x == _x and _tile.y == _y then --再选择范围内
            return true;
        end
    end
    return false;
end

function SkillCard:isChooseTargetEnable( _x,_y )--技能的选择范围是否正确
    -- body

    local inChooseList = self:isTargetInChooseList( _x,_y);

    if not inChooseList then
        return false;
    end

    local targets = self:getSkillTargets( _x,_y)
    --print("targets len:"..#targets);
    if #targets == 0 then
        return false;
    else
        return true;
    end

    --[[
    local tiles = self:getChooseTiles();

    for k,_tile in pairs(tiles) do
        if _tile.x == _x and _tile.y == _y then --再选择范围内

            local targets = self:getSkillTargets( _x,_y)
            print("targets len:"..#targets);
            if #targets == 0 then
                return false;
            else
                return true;
            end

            --return true;
        end
    end
    return false;]]

end

function SkillCard:resetCache()
    for k, v in pairs(self.releaseCache) do
        self.releaseCache[k] = 0
    end
    self.lastRockerDir = nil
    self.chooseTileCache = nil
end

function SkillCard:isReleaseTargetEnable( _x,_y )
    
    if _x == nil or _y == nil then
        return false
    end
    
    --[[可能清缓存时机存在问题
    if self.releaseCache[_x.."_".._y] == 1 then
        return true
    elseif self.releaseCache[_x.."_".._y] == 2 then
        return false
    end
    ]]

    if self.cfg.is_scene == 1 then --场景技能随意
        self.releaseCache[_x.."_".._y] = 1
        return true;
    end

    if not self:isChooseTargetEnable( _x,_y ) then --选择范围不可用
        --print("not self:isChooseTargetEnable( _x,_y )");
        self.releaseCache[_x.."_".._y] = 2
        return false;
    end

    self.releaseCache[_x.."_".._y] = 1
    --[[local targets = self:getSkillTargets(_x,_y);


    if #targets == 0 then

        return false;
    end]]
    return true;
end

--[[
function SkillCard:getSelectedTargetWithXY(_x,_y)--通过坐标获取目标
    -- body
    local tgt = self:getSkillReleaseTarget()

    if self.cfg.select_rng == 111 then --右侧一行

        for k,tgt in pairs(tgts) do
            
            if tgt.y == _y then
                return tgt;
            end

        end

    end

    return nil;
end
]]

function SkillCard:getChoosedTilesWithXY( _x,_y )
    -- body
    if self.cfg.Invisible_tar == 1 then--无视隐身
        return false
    end
    
    if self:checkInvisibleWithXY(_x,_y) then --这个地方不能选
        return {};
    end

    
    local tgt = self:getSkillReleaseTarget();
    if tgt == nil then --没有目标的， 直接返回
        local tgt_tile = self.tileManager:getTile(_x,_y);
        if tgt_tile ~= nil then
            --table.insert(choos_tiles,tgt_tile);
            return {tgt_tile}
        end
    end

    local _tile = tgt:getMyTile()
    local tiles = {};
    if self.cfg.select_rng == 121 then
        tiles = self.tileManager:getTilesWithFlag( (not self.isEnemy) );
    else

        local rangeCfgs = RangeConfig.instance():getRangeWithId( self.isEnemy, self.cfg.select_rng );

        if self.cfg.select_rotate == 0 then -- 不翻转
            for rgk,rgcfg in pairs(rangeCfgs) do
                local tx = tgt.x + rgcfg.x;
                local ty = tgt.y + rgcfg.y;

                local _tile = self.tileManager:getTile(tx,ty);

                if _tile ~= nil then
                    table.insert(tiles,_tile);
                end
            end
        end

            
        if (self.cfg.select_rotate == 6 or self.cfg.select_rotate == 7) and (tgt:isTargetRight(_x) and _y == tgt.y) then --右边

            for rgk,rgcfg in pairs(rangeCfgs) do

                local tx = tgt.x + rgcfg.x;
                local ty = tgt.y + rgcfg.y;

                if tgt:isTargetRight(tx, true) then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end

                tx = tgt.x - rgcfg.x;--反向位置
                if tgt:isTargetRight(tx, true) then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end


            end

        end


        if (self.cfg.select_rotate == 6 or self.cfg.select_rotate == 7) and (tgt:isTargetLeft(_x) and _y == tgt.y) then --左边

            for rgk,rgcfg in pairs(rangeCfgs) do

                local tx = tgt.x + rgcfg.x;
                local ty = tgt.y + rgcfg.y;

                if tgt:isTargetLeft(tx,true) then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end

                tx = tgt.x - rgcfg.x;--反向位置
                if tgt:isTargetLeft(tx,true) then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end

            end

        end


        if ( self.cfg.select_rotate == 7) and (tgt.y < (_y) and _x == tgt.x) then --上面

            for rgk,rgcfg in pairs(rangeCfgs) do

                local tx = tgt.x + rgcfg.y;
                local ty = tgt.y + rgcfg.x;

                if tgt.y <=  ty then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end

                ty = tgt.y - rgcfg.x;--反向位置
                if tgt.y <=  ty then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end

            end

        end

        if ( self.cfg.select_rotate == 7) and (tgt.y > (_y) and _x == tgt.x) then --下面

            for rgk,rgcfg in pairs(rangeCfgs) do

                local tx = tgt.x + rgcfg.y;
                local ty = tgt.y + rgcfg.x;

                if tgt.y >=  ty then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end

                ty = tgt.y - rgcfg.x;--反向位置
                if tgt.y >=  ty then
                    local _tile = self.tileManager:getTile(tx,ty);
                    if _tile ~= nil then
                        table.insert(tiles,_tile);
                    end
                end

            end

        end
    end
    


    if self.cfg.work_rng == 132 then --返回的点跟当前坐标有关
        --_x,_y
        local ntiles = {}
        local _tt = self.tileManager:getTile(_x,_y);
        if not _tt:isStayAble() then--必须能带着
            return {};
        end

        if _y == tgt.y then --同一行
            local tmp = 1;
            if _x < tgt.x then
                tmp = -1;
            end

            local start_x = tgt.x + tmp;

            for i=start_x,_x,tmp do
                local _tile = self.tileManager:getTile(i,tgt.y);
                table.insert(ntiles,_tile);

            end
        elseif _x == tgt.x then --同一竖行
            

            local tmp = 1;
            if _y < tgt.y then
                tmp = -1;
            end

            local start_y = tgt.y + tmp;

            for i=start_y,_y,tmp do
                local _tile = self.tileManager:getTile(tgt.x,i);
                table.insert(ntiles,_tile);

            end


        end
        --[[
        if self.cfg.work_rng == 152 then
            --target_tiles["x_"..max_tl.x.."y_"..max_tl.y] = max_tl;
            local rangeCfgs = RangeConfig.instance():getRangeWithId(self.isEnemy,  2 )
            for rgk,rgvv in pairs(rangeCfgs) do
                local tl = self.tileManager:getTile(_x + rgvv.x , _y + rgvv.y)
                if tl ~= nil and tl.current ~= nil and tl.current.isEnemy ~= self.isEnemy and not self:isTileIn(ntiles,tl.x,tl.y) then
                    --target_tiles["x_"..tl.x.."y_"..tl.y] = tl;
                    table.insert(ntiles,tl);
                end
            end

        end
        ]]
        return ntiles;
    end

    
    
    if self.cfg.work_rng  < 100 or self.cfg.force_return == 1 then --常规 及其蛋疼的点
    --if  self.cfg.force_return == 1 then --常规 及其蛋疼的点
        local normal_tiles = {};
        for k,_tile in pairs(tiles) do
            if _tile.x == _x and _tile.y == _y then
                table.insert(normal_tiles,_tile);
            end
        end
        return normal_tiles;
    end




    return tiles;
    


end


function SkillCard:checkInvisibleWithXY(_x,_y )
    local ttile = self.tileManager:getTile(_x,_y);
    if ttile ~= nil and ttile.current ~= nil and ttile.isEnemy ~= self.isEnemy and ttile.current:isInvisible() and ttile.current.isEnemy ~= self.battleLogic.flag then--隐身，看不见
        local iorg_tgt = self:getOrgReleaseTarget();
        if iorg_tgt ~= nil and iorg_tgt:isIgnoreInvisible() then--无视隐身
            return false;
        end
        return true;
    end
    return false;
end

function SkillCard:getSkillTargets( _x,_y)

    --隐身单位不能选
    if self:checkInvisibleWithXY(_x,_y) then --这个地方不能选
        return {};
    end


    if self.cfg.w_target == 0 then --目标是自己
        --场景技能
        if self.cfg.is_scene == 1 then
            return self.tileManager:getTilesWithFlag( self.isEnemy );
        end
        local tgt = self:getSkillReleaseTarget()
        return { tgt:getMyTile() }
    end



    local inChooseList = self:isTargetInChooseList( _x,_y);
    if not inChooseList then --根本就不再可选择范围内
        return {};
    end

    local choos_tiles = {} --选择范围
    
    if self.cfg.select_rng == 129 then
        choos_tiles = self.tileManager:getTilesWithTileCfg( self.cfg.sr_var );
    elseif self.cfg.select_rng == 110 then
        local alltiles = self.tileManager.tiles;
        for k,v in pairs(alltiles) do
            table.insert( choos_tiles,v );
        end

    elseif self.cfg.select_rng == 131  then
        local tgt = self:getSkillReleaseTarget();
        local colomns = {tgt.y , tgt.y - 1 , tgt.y + 1}
        for k,col in pairs(colomns) do
            
            for _x=0,10 do
                
                local tt = self.tileManager:getTile(_x,col);
                if tt ~= nil then
                    table.insert(choos_tiles,tt);
                end

            end
        end
    elseif self.cfg.select_rng == 141 then
        
        local tmps = self.tileManager:getTilesWithTileCfgId( self.cfg.sr_var );
        for tmpk,tmpv in pairs(tmps) do
            if tmpv.current ~= nil and tmpv.current.isEnemy == self.isEnemy then
                table.insert( choos_tiles,tmpv );
            end
        end
    elseif self.cfg.select_rng == 151 then
        local tgt = self:getSkillReleaseTarget();
        local summon = tgt:getSummonHero();
        
        local rangeCfgs = RangeConfig.instance():getRangeWithId( self.isEnemy , self.cfg.sr_var )

        for _k,_cfg in pairs(rangeCfgs) do
            local ntile = self.tileManager:getTile(summon.x + _cfg.x , summon.y + _cfg.y  );
            if ntile ~= nil then
                table.insert( choos_tiles,ntile );
            end
        end

    elseif self.cfg.select_rng == 125 then --全部友军
        choos_tiles = self.tileManager:getTilesWithFlag( self.isEnemy );
    elseif self.cfg.select_rng == 160 then --全部角色

        choos_tiles = self.tileManager:getNormalHeroTiles();
        
        --isNormalHero()
    elseif self.cfg.select_rng == 157 then
        local tmp_tiles = self.tileManager:getTilesWithFlag( self.isEnemy );
        local tgt = self:getSkillReleaseTarget();
        for k,v in pairs(tmp_tiles) do
            if tgt.x ~= v.x or tgt.y ~= v.y then
                table.insert( choos_tiles,v )
            end
        end

    elseif self.cfg.select_rng == 138 then
        local etiles = self.tileManager:getTilesWithFlag( not self.isEnemy );
            
        local rangeCfgs = RangeConfig.instance():getRangeWithId( true, 12 )

        for k,etile in pairs(etiles) do
            for _k,_cfg in pairs(rangeCfgs) do
                local ntile = self.tileManager:getTile(etile.x + _cfg.x , etile.y + _cfg.y  );
                if ntile ~= nil and  not self:isTileIn(choos_tiles,ntile.x,ntile.y) then
                    table.insert( choos_tiles,ntile )
                end
            end
        end
    else

        --[[local tgt_tile = self.tileManager:getTile(_x,_y);
        if tgt_tile ~= nil then
            table.insert(choos_tiles,tgt_tile);
        end]]
        choos_tiles = self:getChoosedTilesWithXY(_x,_y);
    end


    print("choos_tiles:"..#choos_tiles);


    --移除地图以外的目标
    self:removeOuterResult(choos_tiles)
    
    if #choos_tiles == 0 then
        return {};
    end

    
    local target_tiles = self:getTIlesWithWorkRngCfg( choos_tiles , {x=_x,y=_y} );--选择范围目标
    --
    
    --屏蔽包含箱子
    if self.cfg.ignore_block == 2 then
        for tgt_k,tgt_v in pairs(target_tiles) do
            if self.tileManager:isTileIllegal(tgt_v) and tgt_v.current ~= nil and tgt_v.current.isObstacle == true then
            --if self.tileManager:isTileIllegal(tgt_v) and tgt_v.current ~= nil and tgt_v.current.isBlock > 0 then
                return {};
            end
        end
        --self:removeBlockTars(choos_tiles)
    end
    
    self:removeCommonRs(target_tiles,2)

    print("target_tiles:"..#target_tiles);

    local targets = self:getWorkTargets( target_tiles );--目标范围目标

    print("targets:"..#targets);
    --阻挡选择（伤害）
    if self.cfg.isBlock == 1 then
        self:blockTargets(targets)
    end
    
    --移除地图以外的目标
    self:removeOuterResult(targets)

    table.sort( targets,function(a,b)
        if a.x > b.x then
            return true
        elseif a.x < b.x then
            return false
        else
            if a.y > b.y then
                return true;
            else
                return false;
            end
        end

    end )
    return targets;

end


--移除障碍物
function SkillCard:removeBlockTars(choos_tiles)
    local blockeds = {}

    for bkk,bkv in pairs(choos_tiles) do
        --是障碍物
        if self.tileManager:isTileIllegal(bkv) and bkv.current ~= nil and bkv.current.isObstacle == true then
        --if self.tileManager:isTileIllegal(bkv) and bkv.current ~= nil and bkv.current.isBlock > 0 then
            table.insert(blockeds,bkv)
        end
    end

    if #blockeds > 0 then
        for k,block_tile in pairs(blockeds) do

            for rsk,rsv in pairs(choos_tiles) do
                if rsv.x == block_tile.x and rsv.y == block_tile.y then
                    table.remove(choos_tiles,rsk)
                    break;
                end
            end
        end
    end
end

function SkillCard:blockTargets(targets)
    
    local blockeds = {}
    local tgt = self:getSkillReleaseTarget()
    if tgt ~= nil then
        
        for select_tile_k,select_tile in pairs(targets) do
            if self.tileManager:isObstacleExsit({x = tgt.x , y = tgt.y},{x = select_tile.x , y = select_tile.y}) then
                table.insert(blockeds,{x = select_tile.x , y = select_tile.y})
            end
        end
    end
    --[[
    local block_tiles = self.tileManager:getBlockTiles()
    if tgt ~= nil and #block_tiles > 0 then
        for bkk,bkv in pairs(block_tiles) do
            
            if bkv.y == tgt.y  then
                local isBlockLeft = true
                if bkv.x > tgt.x then
                    isBlockLeft = false
                end
                --isObstacleExsit(from,to)
                for select_tile_k,select_tile in pairs(targets) do

                    if select_tile.y == tgt.y then
                        
                        if isBlockLeft then
                            if select_tile.x < bkv.x then 
                                table.insert(blockeds,{x = select_tile.x , y = select_tile.y})
                            end
                        else
                            if select_tile.x > bkv.x then 
                                table.insert(blockeds,{x = select_tile.x , y = select_tile.y})
                            end
                        end


                    end

                end


            end
            
        end
    end]]
    
    if #blockeds > 0 then

        for k,block_tile in pairs(blockeds) do

            for rsk,rsv in pairs(targets) do
                if rsv.x == block_tile.x and rsv.y == block_tile.y then
                    table.remove(targets,rsk)
                    break;
                end
            end
        end
    end
end

function SkillCard:getBuffCfgs()
    -- body
    --return BuffConfig.instance():getCfgWithId(self.cfg. )
    local cfgs = {};
    if string.find(self.cfg.buff, "|") == nil then

        local cfg = BuffConfig.instance():getCfgWithId(self.cfg.buff);
        table.insert(cfgs,cfg);
    else
        local arr = self:split( self.cfg.buff , "|" );

        for k,v in pairs(arr) do
            --print(k,v)
            local cfg = BuffConfig.instance():getCfgWithId(v);
            table.insert(cfgs,cfg);
        end
        
    end
    return cfgs;
end

--角色当前位置是否可以释放技能
function SkillCard:canReleaseNow()
    local tiles = self:getChooseTiles()
    for k,v in pairs(tiles) do
        if self:isReleaseTargetEnable(v.x, v.y) then
            return true
        end
    end
    return false
end

function SkillCard:split( str,reps )
    local resultStrList = {}
    if str == nil then
        return resultStrList
    end
    string.gsub(str,'[^'..reps..']+',function ( w )
        table.insert(resultStrList,w)
    end)
    return resultStrList
end



return SkillCard;
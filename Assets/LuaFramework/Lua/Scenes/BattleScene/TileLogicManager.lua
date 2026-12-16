local TileLogicManager = {}

TileLogicManager.__index = TileLogicManager
local InitPos = import "...Config.data.InitPos"

local BuffConfig = import "...Config.BuffConfig"
local TileLogic = import(".TileLogic");
local RangeConfig = import "...Config.RangeConfig";
local TelInitConfig = import "...Config.TelInitConfig";
local TileObjConfig = import "...Config.TileObjConfig"
local EventDispatcher = import("...Common.EventDispatcher")

function TileLogicManager:New( pms )
	local self = {}; 
    setmetatable(self, TileLogicManager); 

    self.gridx = pms.gridx;
    self.gridy = pms.gridy;
    self.tile_cfg = tonumber(pms.tile_cfg); --地形配置
    self.isP1 = pms.isP1 --是否是1P
    self.battlelogic = pms.battlelogic
    self.mouseOverTile=nil;
    self.tiles = {}
    self.tile_positions = {} --客户端用于记录位置信息
    
    self.tile_lighthouse_effect = {}

    local posCfg = TelInitConfig:getCfgWithId(self.tile_cfg)
    local _cfg = {};
    if posCfg ~= nil then
        _cfg = self:getPosCfgTable(posCfg.tiles);
    end
    if pms.ex_ter ~= nil and pms.ex_ter ~= "" then
        local ex_ter_tiles = string.split(pms.ex_ter,'#');
        local ex_ter_cfg = self:getPosCfgTable(ex_ter_tiles);
        for ex_ter_cfg_k,ex_ter_cfg_v in pairs(ex_ter_cfg) do
            _cfg[ex_ter_cfg_k] = ex_ter_cfg_v
        end
    end
    --ex_ter --初始化地形

    self.tileNeedInit = {}
    local tile = nil
    --基础地形
    for i=1,self.gridx do
    	
    	for j=1,self.gridy do
            
            local tx = i - 1;
    		local ty = j - 1;
    		local key = tx.."_"..ty;
            tile = TileLogic:New( self, tx,ty , _cfg[key] , self.battlelogic )
    		self.tiles[key] = tile
            if _cfg[key] ~= nil then
                table.insert( self.tileNeedInit, tile)
            end
    	end
    end
    for k,v in pairs(self.battlelogic.outer_npc_list) do
        local key = v.x.."_"..v.y;
        tile = TileLogic:New( self, v.x,v.y , _cfg[key] , self.battlelogic )
        self.tiles[key] = tile
    end
    --outer_npc_list

    tile = nil

    table.sort( self.tiles,function(a,b)
        if a.x == b.x then
            return b.y > a.y;
        else
            return a.x > b.x;
        end
    end)
    return self
end

function TileLogicManager:destruct( )
    self.battlelogic = nil
    table.clearDic(self.tiles)
    table.clearDic(self.tile_positions)
    table.clearDic(self.tile_lighthouse_effect)
    table.clearDic(self.tileNeedInit)
end

function TileLogicManager:getCorpseListWithTeam(flag)
    
    local corpse_list = {}
    for k,_tile in pairs(self.tiles) do
        if _tile.corpse ~= nil and _tile.corpse and _tile.corpse.isEnemy == flag then
            table.insert(corpse_list,_tile)
        end
    end
    
    return corpse_list
end

function TileLogicManager:getLine(x,y)
    local tiles = {}
    if y == nil then
        for k,_tile in pairs(self.tiles) do
            if _tile.x == x and self:isTileIllegal(_tile) then
                table.insert(tiles,_tile)
            end
        end
    elseif x == nil then
        
        for k,_tile in pairs(self.tiles) do
            if _tile.y == y and self:isTileIllegal(_tile) then
                table.insert(tiles,_tile)
            end
        end
    end

    return tiles

end

--初始化灯塔
function TileLogicManager:initLightHouse(_hero)
    
    local rngCfg = RangeConfig.instance():getRangeWithId( false , _hero.attack_range );
    
    --local cfg = TileObjConfig.instance():getCfgWithId( tonumber(  _hero.base_speed ) ) ;
    --local house_cfg = cfg

    for k,v in pairs(rngCfg) do
        local _tgttile = self:getTile(_hero.x + v.x , _hero.y + v.y)
        --这个地板可以用
        if self:isTileIllegal(_tgttile) then
            local key = _tgttile.x.."_".._tgttile.y
            if self.tile_lighthouse_effect[key] == nil then
                self.tile_lighthouse_effect[key] = {}
            end
            table.insert( self.tile_lighthouse_effect[key] , { val = _hero.light_house_val   ,hero_id = _hero.hero_id , tile = _tgttile  }  )
            if _tgttile.view ~= nil then
                _tgttile.view:addLightHouse(_hero.light_house_val)
            end
            --EventDispatcher.instance():dispatchEvent("OnTileEnterLightHouse", {val=_hero.light_house_val , tile = _tgttile})
        end
    end

end

--[[
function TileLogicManager:onLightHouseInited(_tile)

    local house_cfg = _tile.light_cfg;
    
    local rngCfg = RangeConfig.instance():getRangeWithId( false , house_cfg.tcfg.val2 );

    for k,v in pairs(rngCfg) do
        local _tgttile = self:getTile(_tile.x + v.x , _tile.y + v.y)
        --这个地板可以用
        if self:isTileIllegal(_tgttile) then

            local key = _tgttile.x.."_".._tgttile.y

            if self.tile_lighthouse_effect[key] == nil then
                self.tile_lighthouse_effect[key] = {}
            end

            table.insert( self.tile_lighthouse_effect[key] , { cfg = house_cfg }  )

        end
    end

end
]]

function TileLogicManager:clearLightHouseTile(_hero)
    local rngCfg = RangeConfig.instance():getRangeWithId( false , _hero.attack_range );
    for k,v in pairs(rngCfg) do
        local _tgttile = self:getTile(_hero.x + v.x , _hero.y + v.y)
        --这个地板可以用
        if self:isTileIllegal(_tgttile) then

            local key = _tgttile.x.."_".._tgttile.y
            --[[
            if self.tile_lighthouse_effect[key] == nil then
                self.tile_lighthouse_effect[key] = {}
            end

            table.insert( self.tile_lighthouse_effect[key] , { val = _hero.base_speed   ,hero_id = _hero.hero_id }  )
            ]]

            if _tgttile.current ~= nil then
                _tgttile.current:removeBuffWithID(_hero.light_house_val)
                --EventDispatcher.instance():dispatchEvent("OnTileRemoveLightHouse", {val=_hero.light_house_val , tile = _tgttile})
            end

            if self.tile_lighthouse_effect[key] ~= nil then
                for _k,_v in pairs(self.tile_lighthouse_effect[key]) do
                    if _v.hero_id == _hero.hero_id then
                        table.remove(self.tile_lighthouse_effect[key],_k)
                        break;
                    end
                end
            end

        end
    end

end

function TileLogicManager:onHeroEnterLightHouseTile(_tile)
    local hero = _tile.current
    if hero == nil or hero:isDead() then
        return
    end
    local key = _tile.x.."_".._tile.y
    local effects = self.tile_lighthouse_effect[key]
    if effects ~= nil then
        for k,effect in pairs(effects) do
            --local cfg = effect.cfg.tcfg
            local _buff_cfg = BuffConfig.instance():getCfgWithId(effect.val)
            hero:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
        end
    end
end

function TileLogicManager:onHeroLeaveLightHouseTile(_tile,hero)
    
    if hero ~= nil and hero:isDead() then
        return
    end
    local key = _tile.x.."_".._tile.y
    local effects = self.tile_lighthouse_effect[key]
    if effects ~= nil then
        for k,effect in pairs(effects) do
            hero:removeBuffWithID(effect.val)
        end
    end
end




function TileLogicManager:getPosCfgTable( tiles )
    
    local _cfg = {}

    for k,v in pairs(tiles) do
        --'0|4|904','1|4|903','2|4|903','3|4|903','4|4|903','6|4|903','7|4|903','8|4|903','0|3|904','4|3|902','8|3|902','0|2|904','4|2|902','8|2|902','0|1|904','8|1|902','0|0|901','1|0|901','2|0|901','3|0|901','4|0|901','5|0|901','6|0|901','7|0|901','8|0|902'

        local arr = string.split(v,'|');
        _cfg[arr[1].."_"..arr[2]] = tonumber(arr[3]) --TileObjConfig.instance():getCfgWithId( tonumber(arr[3]) ) ;


    end
    return _cfg;

end

function TileLogicManager:getWormholes()
    local tiles = {}
    for k,_tile in pairs(self.tiles) do
        if _tile:isWormhole() then
            table.insert( tiles,_tile )
        end
    end
    return tiles;
end


function TileLogicManager:findEnemysWithBuffid(isEnemy , buffid )
    local _tiles = {}
    for k,_tile in pairs(self.tiles) do
        
        if _tile.current ~= nil and _tile.current.isEnemy ~= isEnemy then
            if _tile.current:findBuffWithId(buffid) ~= nil then
                table.insert( _tiles,_tile );
            end
        end

    end
    return _tiles;
end


-- 路径搜索 英雄， 结束为止， 距离
function TileLogicManager:findPath(battlehero, end_tile, range)
    -- body
    if range == nil then
        range = 10000
    end

    local start_tile = battlehero:getMyTile()

    if start_tile == nil or end_tile == nil then
        return nil
    end

    if not end_tile:isStayAble() then --这块地不能呆
        return nil
    end

    local function resortnode(a, b)
        return tonumber(a.val) < tonumber(b.val)
    end

    local open_nodes = {} --开启节点
    local close_nodes = {} --关闭节点
    local open_cached = {}

    table.insert(
        open_nodes,
        {tile = start_tile, parent = nil, val = self:aStarGVal(start_tile, end_tile), stepcount = 0}
    )
    close_nodes["x__" .. start_tile.x .. "_" .. start_tile.y .. "__y"] = true
    open_cached["x__" .. start_tile.x .. "_" .. start_tile.y .. "__y"] = true

    for i = 1, 500 do
        table.sort(open_nodes, resortnode)

        local current_tile = table.remove(open_nodes, 1) --open_nodes[1] --{tile=start_tile , parent=nil , val = self:aStarGVal(start_tile , end_tile ) };
        if current_tile == nil then
            return nil
        end

        if current_tile.tile.x == end_tile.x and current_tile.tile.y == end_tile.y then
            local path = {}

            local path_tile = current_tile

            while path_tile.parent ~= nil do
                table.insert(path, 1, {x = path_tile.tile.x, y = path_tile.tile.y})
                path_tile = path_tile.parent
            end
            return path
        end

        local new_nodes = {}

        --虫洞寻路逻辑
        if false and self:getTile(current_tile.tile.x,current_tile.tile.y):isWormhole() then
            local wormhose = self:getWormholes()
            local another_worm = nil
            for wormhosek,wormhosev in pairs(wormhose) do
                if wormhosev.x ~= current_tile.x or wormhosev.y ~= current_tile.y then
                    another_worm = wormhosev
                end
            end

            if another_worm ~= nil then
                table.insert(new_nodes, another_worm)
            end


        else

            local up = current_tile.tile.y + 1
            local lf = current_tile.tile.x - 1
            local dn = current_tile.tile.y - 1
            local rt = current_tile.tile.x + 1

            local tl = self.tiles[lf .. "_" .. current_tile.tile.y]
            local tr = self.tiles[rt .. "_" .. current_tile.tile.y]
            local tu = self.tiles[current_tile.tile.x .. "_" .. up]
            local td = self.tiles[current_tile.tile.x .. "_" .. dn]


            if tl ~= nil and tl.x >= 0 and tl.x < self.gridx and tl.y >= 0 and tl.y < self.gridy then
                table.insert(new_nodes, tl)
            end
            if tr ~= nil and tr.x >= 0 and tr.x < self.gridx and tr.y >= 0 and tr.y < self.gridy then
                table.insert(new_nodes, tr)
            end
            if tu ~= nil and tu.x >= 0 and tu.x < self.gridx and tu.y >= 0 and tu.y < self.gridy then
                table.insert(new_nodes, tu)
            end
            if td ~= nil and td.x >= 0 and td.x < self.gridx and td.y >= 0 and td.y < self.gridy then
                table.insert(new_nodes, td)
            end
        end


        for k, new_node in pairs(new_nodes) do
            local _exitkey = "x__" .. new_node.x .. "_" .. new_node.y .. "__y"

            if close_nodes[_exitkey] == nil then
                close_nodes[_exitkey] = true

                if new_node:isMoveAble(battlehero) and open_cached[_exitkey] == nil and current_tile.stepcount < range then
                    local weight = self:aStarGVal(new_node, end_tile)
                    --有敌人的权重高一些
                    if new_node.current ~= nil and new_node.current.isEnemy ~= battlehero.isEnemy and new_node.current.isBlock ~= 3 then
                        weight = weight + 100
                    end
                    table.insert(
                        open_nodes,
                        {tile = new_node, parent = current_tile, val = weight, stepcount = (current_tile.stepcount + 1)}
                    )
                    open_cached[_exitkey] = true
                end
            end
        end
    end
    return nil
end

function TileLogicManager:isTileIllegal(_tile)
    if _tile == nil then
        return false
    end
    if _tile.x < 0 then
        return false
    end
    if _tile.y < 0 then
        return false
    end
    
    if _tile.x >= self.gridx then
        return false
    end
    if _tile.y >= self.gridy then
        return false
    end
    return true
end

--[[
function TileLogicManager:isInOpenList( open_nodes , x , y )
    -- body
    for k,onv in pairs(open_nodes) do
        if onv.tile.x == x and onv.tile.y == y then
            
            return true;
        end
    end
    return false;
end
]]

function TileLogicManager:getNormalTilesWithoutHero()
    local normals = self:getNormalTiles()
    local nohero_tiles = {}

    for k,v in pairs(normals) do
        if v.current == nil then
            table.insert(nohero_tiles,v)
        end
    end
    return nohero_tiles
end



function TileLogicManager:getNormalTiles()
    local normals = {}

    for k,tile in pairs(self.tiles) do
        if tile:isNormalTile()  then
            table.insert(normals,tile)
        end
    end
    
    table.sort( normals,function(a,b)
        if a.x == b.x then
            return b.y > a.y;
        else
            return a.x > b.x;
        end
    end)
    return normals
end


function TileLogicManager:getMoveAbleTiles(battlehero, move_step)
    local current_tile = battlehero:getMyTile()

    local min_x = current_tile.x - move_step
    if min_x < 0 then
        min_x = 0
    end
    local max_x = current_tile.x + move_step

    local min_y = current_tile.y - move_step
    if min_y < 0 then
        min_y = 0
    end
    local max_y = current_tile.y + move_step

    local moveables = {}
    for i = min_x, max_x do
        for j = min_y, max_y do
            local tx = i
            local ty = j

            if tx ~= current_tile.x or ty ~= current_tile.y then
                local tgt_tile = self:getTile(tx, ty)
                if tgt_tile ~= nil then
                    local pth = self:findPath(battlehero, tgt_tile, move_step)

                    if pth ~= nil and #pth <= move_step then
                        table.insert(moveables, tgt_tile)
                    end
                end
            end
        end
    end
    return moveables
end

function TileLogicManager:isObstacleExsit(_from,_to)
    
    if _to.y == _from.y and _to.x ~= _from.x then
        local tmp = 1
        if _to.x > _from.x then
            tmp = 1
        else
            tmp = -1
        end

        local current_x = _from.x + tmp
        while true do
            if _to.x > _from.x then
                if current_x >= _to.x then
                    break;
                end
            else 
                if current_x <= _to.x then
                    break;
                end
            end

            local block_tile = self:getTile(current_x,_from.y)

            if block_tile:isBlock() then
                return true
            end
            current_x = current_x + tmp

        end
    elseif _to.x == _from.x and _to.y ~= _from.y then

        local tmp = 1
        if _to.y > _from.y then
            tmp = 1
        else
            tmp = -1
        end

        local current_y = _from.y + tmp
        while true do
            if _to.y > _from.y then
                if current_y >= _to.y then
                    break;
                end
            else 
                if current_y <= _to.y then
                    break;
                end
            end

            local block_tile = self:getTile(_from.x,current_y)

            if block_tile:isBlock() then
                return true
            end
            current_y = current_y + tmp

        end
    elseif (_to.x - _from.x) == (_to.y - _from.y) then

        local tmp = 1
        if _to.x > _from.x then
            tmp = 1
        else
            tmp = -1
        end

        local current_x = _from.x + tmp
        local current_y = _from.y + tmp

        while true do
            if _to.x > _from.x then
                if current_x >= _to.x then
                    break;
                end
            else 
                if current_x <= _to.x then
                    break;
                end
            end

            local block_tile = self:getTile(current_x,current_y)

            if block_tile:isBlock() then
                return true
            end
            current_x = current_x + tmp
            current_y = current_y + tmp

        end
    elseif (_to.x - _from.x) == -1*(_to.y - _from.y) then
        
        local tmp = 1
        if _to.x > _from.x then
            tmp = 1
        else
            tmp = -1
        end

        local current_x = _from.x + tmp
        local current_y = _from.y - tmp

        while true do
            if _to.x > _from.x then
                if current_x >= _to.x then
                    break;
                end
            else 
                if current_x <= _to.x then
                    break;
                end
            end

            
            if _to.y > _from.y then
                if current_y >= _to.y then
                    break;
                end
            else 
                if current_y <= _to.y then
                    break;
                end
            end

            local block_tile = self:getTile(current_x,current_y)

            if block_tile:isBlock() then
                return true
            end
            current_x = current_x + tmp
            current_y = current_y - tmp

        end
    end
    return false
end
--[[
function TileLogicManager:checkAllBlackHole()
    for k, tile in pairs(self.tiles) do
        tile:checkBlackHoleDead()
    end
end
]]

function TileLogicManager:computeDisableTiles( hero ,  tiles )
    self:computeOuterTiles(tiles)
    self:computeBlockAttackTiles(hero,tiles)
end


function TileLogicManager:computeOuterTiles( tiles )

    local outer_tiles = {}
    for k,_tile in pairs(tiles) do
        --计算是否有障碍物
        if _tile.x > self.gridx or _tile.x < 0 or _tile.y > self.gridy or _tile.y < 0 then
            table.insert(outer_tiles,_tile)
        end

    end

    
    for blockedk,blockedt in pairs(outer_tiles) do
        for k,v in pairs(tiles) do
            if v.x == blockedt.x and v.y == blockedt.y then
                table.remove(tiles,k)
                break
            end
        end
    end

end


function TileLogicManager:computeBlockAttackTiles( hero ,  tiles )


    
    local remove_blockdtiles = {}
    for k,_tile in pairs(tiles) do
        --计算是否有障碍物
        if self:isObstacleExsit( hero , _tile ) then
            table.insert(remove_blockdtiles,_tile)
        end

    end

    for blockedk,blockedt in pairs(remove_blockdtiles) do
        for k,v in pairs(tiles) do
            if v.x == blockedt.x and v.y == blockedt.y then
                table.remove(tiles,k)
                break
            end
        end
    end
    
end

-- 英雄， 移动步骤 ， 攻击距离
function TileLogicManager:getAttackableTiles(battlehero, move_step, attack_range)
    -- body

    local _moveables = self:getMoveAbleTiles(battlehero, move_step)

    local close_nodes = {}
    local compute_moveable = {}
    for k, v in pairs(_moveables) do
        close_nodes[v.x .. "__" .. v.y] = true
        table.insert(compute_moveable, v)
    end

    
    local _attack_tiles = {}
    if battlehero:isAttackAble() then

        local mytile = battlehero:getMyTile()
        table.insert(compute_moveable, mytile)

        for k, mt in pairs(compute_moveable) do
            for ark,arv in pairs(attack_range) do
                
                local tx = mt.x + arv.x;
                local ty = mt.y + arv.y;

                local tgt_tile = self:getTile( tx , ty );

                
                if self:isTileIllegal(tgt_tile) and close_nodes[tx.."__"..ty] == nil then
                    close_nodes[tx.."__"..ty] = true;
                    if (tgt_tile.current == nil or ( tgt_tile.current.isEnemy ~= battlehero.isEnemy ) ) and tgt_tile:isTileAttackAble() and not self:isObstacleExsit({x = mt.x , y = mt.y} , { x = tx , y = ty })  then
                        table.insert(_attack_tiles , tgt_tile)
                    end
                end
            end
        end
    end
    

    return {moveables = _moveables, attack_tiles = _attack_tiles}
end

function TileLogicManager:aStarGVal(start_tile, end_tile)
    -- body
    return (start_tile.x - end_tile.x) * (start_tile.x - end_tile.x) +
        (start_tile.y - end_tile.y) * (start_tile.y - end_tile.y)
end

function TileLogicManager:setCurrent(_x, _y, item)
    local key = _x .. "_" .. _y
    local tile = self.tiles[key]
    tile:setCurrent(item)
end

function TileLogicManager:getTagTilesCount(_tag)
    local num = 0
    for k,tile in pairs(self.tiles) do
        if tile:isTag(_tag) then
            num = num + 1
        end
    end
    return num
end

function TileLogicManager:getTilesWithTileCfgId( cfg_id )
    local _tiles = {};
    for k,tile in pairs(self.tiles) do
        
        if tile.cfg_id == cfg_id then
            table.insert( _tiles, tile )
        end

    end
    return _tiles;
end

function TileLogicManager:getTilesWithTileCfg( cfg_id )
    local _tiles = {};
    for k,tile in pairs(self.tiles) do
        
        if tile:isAnyTileObj(cfg_id) then
            table.insert( _tiles, tile )
        end

    end
    return _tiles;
end

function TileLogicManager:getNormalHeroTiles( )
    local tmp = {}
    for k, _tile in pairs(self.tiles) do
        if _tile.current ~= nil and _tile.current:isNormalHero() then
            table.insert(tmp, _tile)
        end
    end
    return tmp
end

function TileLogicManager:getTilesWithFlag( _isEnemy )
    -- body
    local tmp = {}
    for k, _tile in pairs(self.tiles) do
        if _tile.current ~= nil and _tile.current.isEnemy == _isEnemy then
            table.insert(tmp, _tile)
        end
    end
    return tmp
end

function TileLogicManager:removeSameTiles(list, removed)
    for k, rt in pairs(removed) do
        for _k, _lt in pairs(list) do
            if _lt.x == rt.x and _lt.y == rt.y then
                table.remove(list, _k)
            end
        end
    end
    return list
end

function TileLogicManager:isTileInListWithXY(list, x, y)
    for i,t in ipairs(list) do
        if t.x == x and t.y == y then
            return true
        end
    end
    return false
end

function TileLogicManager:getRightTiles(isEnemy, _x, _y)
    -- body
    local tiles = {}
    if isEnemy == false then
        for i = 1, 9 do
            local tmp = i + _x
            local tgt = self:getTile(tmp, _y)
            if tgt ~= nil then
                table.insert(tiles, tgt)
            end
        end
    else
        for i = 10, 1, -1 do
            local tmp = _x - i
            local tgt = self:getTile(tmp, _y)
            if tgt ~= nil then
                table.insert(tiles, tgt)
            end
        end
    end
    return tiles
end

function TileLogicManager:getLeftTiles(isEnemy, _x, _y) --获得左边的瓷砖
    local tmp = (not isEnemy)
    return self:getRightTiles(tmp, _x, _y)
end

function TileLogicManager:getReformationTilesWithFlag(_flag )
    -- body
    local isPvp = self.battlelogic.isPVP
    if  self.battlelogic.isBigMap and not isPvp then
        if self.battlelogic.lineUpAllow ~= nil and self.battlelogic.lineUpAllow ~= "" then
            local coordinates = {}
            for itemstr in string.gmatch(self.battlelogic.lineUpAllow, "%d+|%d+") do
                local item = {}
                local arr = string.split(itemstr,"|")
                item["x"] = tonumber(arr[1])
                item["y"] = tonumber(arr[2])
                table.insert(coordinates, item)
            end
            local tiles = {}
            for x = coordinates[1].x , coordinates[2].x do
                for y = coordinates[1].y , coordinates[2].y do
                    table.insert( tiles, self:getTile(x,y))
                end
            end
            return tiles
        end
    end

    local empty_pos = {}

    if self.battlelogic.miss_ref ~= nil and self.battlelogic.miss_ref ~= ""  and not isPvp then

        local arr = string.split(self.battlelogic.miss_ref,'|')

        for i=1,#arr do

            if i%2 == 1 then

                empty_pos[arr[i]..'_'..arr[i + 1]] = true
                

            end

        end

    end

    if self.battlelogic.lineUpAllow ~= nil and self.battlelogic.lineUpAllow ~= ""  and not isPvp then
        local tiles = self:getEnableTilesWithLineUpAllow(tonumber(self.battlelogic.lineUpAllow))
        local tar_tiles = {}
        for k,v in pairs(tiles) do
            if empty_pos[v.x..'_'..v.y] == nil then
                table.insert(tar_tiles,self:getTile(v.x,v.y))
            end
        end
        return tar_tiles;
    end

    if not _flag then
        local tiles = {};

        for x=0,2 do
            for y=0,4 do
                if empty_pos[x..'_'..y] == nil then
                    table.insert( tiles, self:getTile(x,y))
                end
            end
        end
        return tiles
    else
        local tiles = {};
        for x=6,8 do
            for y=0,4 do
                if empty_pos[x..'_'..y] == nil then
                    table.insert( tiles, self:getTile(x,y))
                end
            end
        end
        return tiles
    end

end

function TileLogicManager:getEnableTilesWithLineUpAllow(cfg_id)
    local enable_pos = {}
    for posk,pos_cfg in pairs(InitPos) do
        if pos_cfg.id == cfg_id then
            local pos = pos_cfg.pos;
            for posk,posv in pairs(pos) do
                local p_arr = string.split(posv,'|')
                local cfgp = {}
                if isEnemy then
                    cfgp.x = self.gridx - 1 - tonumber(p_arr[1])
                else
                    cfgp.x = tonumber(p_arr[1])
                end
                cfgp.y = tonumber(p_arr[2])
                table.insert( enable_pos,cfgp )
            end
        end
    end
    return enable_pos
end

--阻挡格子
function TileLogicManager:getBlockTiles()
    local tiles = {}
    for k,_tile in pairs(self.tiles) do
        if _tile:isBlock() then
            table.insert( tiles,_tile )
        end
    end
    return tiles;
end


function TileLogicManager:isTargetTileStayable(_x,_y)
    local tile = self:getTile(_x,_y)
    if not self:isTileIllegal(tile) then
        return false
    end

    return tile:isStayAble()
end

function TileLogicManager:getTile(_x, _y)
    --[[if _x < 0 or _x >= self.gridx then
        return nil
    end

    if _y < 0 or _y >= self.gridy then
        return nil
    end]]

    -- body
    local key = _x .. "_" .. _y
    local tile = self.tiles[key]
    return tile
end

function TileLogicManager:getTileByKey(key)
    -- body
    local tile = self.tiles[key]
    return tile
end

--显示层

function TileLogicManager:hideAll()
    -- body

    for k, tile in pairs(self.tiles) do
        tile.view:hide()
    end
end

function TileLogicManager:whiteTiles(_tiles)
    --print("whiteTiles whiteTileswhiteTileswhiteTiles");
    for k, v in pairs(_tiles) do
        v.view:whiteMe()
    end
end

function TileLogicManager:redTiles(_tiles)
    -- body
    for k, v in pairs(_tiles) do
        v.view:redMe()
    end
end

function TileLogicManager:darkYellowTiles(_tiles)
    for k, v in ipairs(_tiles) do
        v.view:darkYellowMe()
    end
end

function TileLogicManager:blueTiles(_tiles)
    -- body

    for k, v in pairs(_tiles) do
        v.view:blueMe()
    end
end

function TileLogicManager:lightBlueTiles(_tiles)
    -- body

    for k, v in pairs(_tiles) do
        v.view:lightBlueMe()
    end
end

function TileLogicManager:yellowTiles(_tiles)
    -- body

    for k, v in pairs(_tiles) do
        v.view:yellowMe()
    end
end

function TileLogicManager:deepBlueTiles(_tiles)
    for i,v in ipairs(_tiles) do
        v.view:deepBlueMe()
    end
end
--约束 青色
function TileLogicManager:cyanTiles(_tiles)
    for i,v in ipairs(_tiles) do
        v.view:cyanMe()
    end
end

--获取当前鼠标悬浮
function TileLogicManager:getMouseOverTile(skillcard)
    if skillcard == nil then
        return self.mouseOverTile;
    else--修正玩家操作

        
        if skillcard.cfg.fix_type ~= nil and skillcard.cfg.fix_type ~= "" and self.mouseOverTile ~= nil then
            
            local fix_arr = {}
            if string.find(skillcard.cfg.fix_type, "|") == nil then
                table.insert( fix_arr,  (skillcard.cfg.fix_type)  )
            else
                fix_arr = string.split( skillcard.cfg.fix_type, "|" );
            end

            for k,v in pairs(fix_arr) do


                if v == "2" then 


                    
                    local tgt = skillcard:getSkillReleaseTarget();
                    local rngCfg = RangeConfig.instance():getMaxRangWithID( skillcard.cfg.select_rng );
                    local max_x = rngCfg.x

                    if math.abs(  self.mouseOverTile.x - tgt.x ) <= max_x and self.mouseOverTile.y ~= tgt.y then

                        local tt = self:getTile(tgt.x,self.mouseOverTile.y);
                        return tt;
                    end

                elseif v == "1" then--左右修正


                    local tgt = skillcard:getSkillReleaseTarget();
                    local rngCfg = RangeConfig.instance():getMaxRangWithID( skillcard.cfg.select_rng );
                    local max_y = rngCfg.y
                    if math.abs(  self.mouseOverTile.y - tgt.y ) <= max_y and self.mouseOverTile.x ~= tgt.x then

                        local tt = self:getTile(self.mouseOverTile.x,tgt.y);
                        return tt;
                    end

                end

            end

            
            return self.mouseOverTile;

        elseif 
            (
                skillcard.cfg.id == 20096
                or skillcard.cfg.id == 50033
                or skillcard.cfg.id == 50034
                -- or skillcard.cfg.id == 20146
                -- or skillcard.cfg.id == 50195
                -- or skillcard.cfg.id == 50196
                or skillcard.cfg.id == 20097
                or skillcard.cfg.id == 50153
                or skillcard.cfg.id == 50154
            )
            and self.mouseOverTile ~= nil 
            and self.mouseOverTile.current ~= nil  then

            local tgt = skillcard:getOrgReleaseTarget()
            if tgt.isEnemy ~= self.mouseOverTile.current.isEnemy then
                if tgt.x == self.mouseOverTile.x then


                    local tmpy = self.mouseOverTile.y
                    if self.mouseOverTile.y < tgt.y then
                        tmpy = tmpy - 1;
                    else
                        tmpy = tmpy + 1;
                    end
                    local tt = self:getTile(self.mouseOverTile.x,tmpy);
                    if tt ~= nil then
                        return tt;
                    end

                elseif tgt.y == self.mouseOverTile.y then

                    local tmpx = self.mouseOverTile.x
                    if self.mouseOverTile.x < tgt.x then
                        tmpx = tmpx - 1;
                    else
                        tmpx = tmpx + 1;
                    end
                    local tt = self:getTile(tmpx,self.mouseOverTile.y);
                    if tt ~= nil then
                        return tt;
                    end

                end
            end

        end

        return self.mouseOverTile;
    end
end

function TileLogicManager:setMouseOver(tile)
    -- body
    --[[print("setMouseOver");
    if tile == nil then
        print("tile is nil");
    end]]
    self.mouseOverTile = tile
end

function TileLogicManager:ImP1()
    return self.isP1
end

function TileLogicManager:getPosWithXY(_x, _y)
    --var dir = CurBattle.ImP1 ? 1 : -1;
    --transform.localPosition = new Vector3((Tile.X * 1.08f - 4.32f) * dir, Tile.Y * 1.08f - 0.34f, 0.5f);

    if not self:ImP1() then
        _x = self.gridx - 1 - _x
    end
    if self.battlelogic.isBigMap then
        
        local _x = (_x * 1.37 - 5.57)
        local _y = (_y * 1.37 - 2.44)
        return {x = _x, y = _y, z = 0.5}
    end
    --print("_x:" .. _x .. "  _y:" .. _y)
    local _x = (_x * 1.08 - 4.32)
    local _y = (_y * 1.08 - 0.34)
    return {x = _x, y = _y, z = 0.5}
end

function TileLogicManager:getUnitPosWithXY(_x, _y)
    --var dir = CurBattle.ImP1 ? 1 : -1;
    --transform.localPosition = new Vector3((Tile.X * 1.08f - 4.32f) * dir, Tile.Y * 1.08f - 0.34f, 0.5f);
    
    
    local key = _x .. "_" .. _y
    if self.tiles[key] ~= nil then
        local uPos = self.tiles[key]:getUnitPos()
        return uPos 
    else
        --self.tile_positions
        if self.tile_positions[key] == nil then
            local key_0_0 = "0_0"
            local v = self.tiles[key_0_0]:getView()
            local org_localposition = v.transform.localPosition
            v.transform.localPosition = self:getPosWithXY(_x,_y)
            self.tile_positions[key] = v.transform.position
            self.tile_positions[key] = self.coverUnityPosition(self.tile_positions[key])
            v.transform.localPosition = org_localposition

        end
        return self.tile_positions[key];
    end
    return nil
end

function TileLogicManager:GetCanWalkNeighbors(t, diagonal)
    local tiles = {}
    local tx = t.x
    local ty = t.y

    local t2 = self:getTile(tx, ty - 1)
    if t2 ~= nil then
        table.insert(tiles, t2)
    end
    t2 = self:getTile(tx, ty + 1)
    if t2 ~= nil then
        table.insert(tiles, t2)
    end
    t2 = self:getTile(tx + 1, ty)
    if t2 ~= nil then
        table.insert(tiles, t2)
    end
    t2 = self:getTile(tx - 1, ty)
    if t2 ~= nil then
        table.insert(tiles, t2)
    end
    if diagonal then
        t2 = self:getTile(tx + 1, ty + 1)
        if t2 ~= nil then
            table.insert(tiles, t2)
        end

        t2 = self:getTile(tx - 1, ty + 1)
        if t2 ~= nil then
            table.insert(tiles, t2)
        end

        t2 = self:getTile(tx - 1, ty - 1)
        if t2 ~= nil then
            table.insert(tiles, t2)
        end

        t2 = self:getTile(tx + 1, ty - 1)
        if t2 ~= nil then
            table.insert(tiles, t2)
        end
    end
    return tiles
end

function TileLogicManager:initTilesInfo()
    for i,v in ipairs(self.tileNeedInit) do
        v:initTileInfo()
    end
    table.Clear(self.tileNeedInit)
end

--显示方法结束

return TileLogicManager

local TileLogic = {
	
	tileManager = nil,
	x = nil,
	y = nil,
	current = nil,--当前再这个层上面的角色 type: BattleHero Logic


	unitPos= nil, --角色坐标
	view = nil, --显示层
	obs = nil, --障碍物
	jufeng_list = nil, --飓风
	terrain = nil --地形
}


TileLogic.__index = TileLogic;
local TileObjConfig = import "...Config.TileObjConfig"
local BattleRand = import ".BattleRand"
local JufengLogic = import ".JufengLogic" 
local EventDispatcher = import("...Common.EventDispatcher");
local BuffConfig = import "...Config.BuffConfig"
local RangeConfig = import "...Config.RangeConfig";
local NpcConfig = import "...Config.NpcConfig"
local GameConfig = import "...Config.data.GameConfig"

function TileLogic:New( tileManager , _x , _y , cfg_id ,battlelogic )
	local self = {}; 
    setmetatable(self, TileLogic); 

    self.tileManager = tileManager;
    self.x = _x;
    self.y = _y;
	self.battlelogic = battlelogic
    self.cfg_id = cfg_id;
	self.round_start_time = 0
	self.jufeng_list = {};
    
    return self;
end

function TileLogic:initTileInfo()
	if self.cfg_id ~= nil then
		self:setTileInfo(self.cfg_id)
    end
end

function TileLogic:checkTerrain(_from)

	if self.terrain ~= nil then

		if self.current ~= nil then
			if (self.terrain.tcfg.tbuff == "" or self.terrain.tcfg.tbuff == nil)  then --正常地形
				--没回合进来的位置， 如果没有进来位置， 就直接往下走
				if _from == "RoundStart" then
					if self.current.isEnemy ~= self.battlelogic.flag then
						return;
					end
				end
				--if ImmuneBadTileObj string.find(self.cfg.buff, "|") == nil
				if self.current:haveBuffWithType("ImmuneBadTileObj") then
					if string.find(self.terrain.tcfg.tag, "Bad") ~= nil then
						return
					end
				end

				if self.current:isTileImmuned(self.terrain.tcfg.tag) then
					return
				end
				
				self.battlelogic:initBuffTargets({mself = self.current})
				if self.terrain.tcfg.val then
					
					local _buff_cfg = BuffConfig.instance():getCfgWithId(self.terrain.tcfg.val )
					self.current:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
				elseif self.terrain.tcfg.buffval then

					local _buffarr = string.split(self.terrain.tcfg.buffval,'|')
					for _buffarrk,_buffarrv in pairs(_buffarr) do
						
						local _buff_cfg = BuffConfig.instance():getCfgWithId( tonumber(_buffarrv) )
						self.current:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
					end


				end
				self.battlelogic:initBuffTargets(nil)
				
			else
				if self.terrain.tcfg.tbuff == "EnvTerrainHeal" and _from == "RoundStart" and self.current.isEnemy == self.battlelogic.flag then --回合开始的时候加血
					local max_hp = self.current:getMaxHP()
					local _hp = math.ceil(max_hp * (self.terrain.tcfg.val/100.0) )
					self.current:addHp( _hp, {})--加血
				end
			end
			--self.current:
		end
	end
	
end

function TileLogic:checkBlackHolde()
	
	
	if self.black_hole ~= nil then
		
		if self.current ~= nil then--黑洞
			if self.current:haveBuffWithType("ImmuneBadTileObj") then
				return
			end
			self.current:onDead()
		end
		

	end
end

function TileLogic:checkMissPoint()

	if self.miss_point ~= nil then

		if self.current ~= nil then
			--移除角色
			local isEffect = false
			if self.miss_point.tcfg.val == 0 then
				isEffect = true
			elseif self.miss_point.tcfg.val == 1 then
				if self.current.isEnemy == false then
					isEffect = true
				end
			elseif self.miss_point.tcfg.val == 2 then
				if self.current.isEnemy == true then
					isEffect = true
				end
			end

			if isEffect then
					
				local _current = self.current
				self.battlelogic:removeHeroInfo(self.current)
				self.battlelogic:onHeroMiss(_current)
				if _current.view ~= nil then
					_current.view:playMissAnim()--移除动画
				end
			end
		end
	end
end

function TileLogic:hurtHero(_from)
	

	self:checkTerrain(_from)
	
	self:checkBlackHolde()

	self:checkMissPoint()


	--[[if _from == "RoundStart"  then
		--self.pre_warning 

		if self.pre_warning ~= nil  and self.pre_warning.isEnemy == self.battlelogic.flag then
		
		end
	end]]
end

--[[
function TileLogic:checkBlackHoleDead()
	if self.black_hole ~= nil then
		if self.current ~= nil then--黑洞
			if self.current:haveBuffWithType("ImmuneBadTileObj") then
				return
			end
			self.current:onDead()
		end
	end
end
]]

function TileLogic:getDistance( x,y )
    return (self.x - x)*(self.x - x) + (self.y - y)*(self.y - y);
end


function TileLogic:isPreWarningReady()
	if self.pre_warning ~= nil  and self.pre_warning.isEnemy == self.battlelogic.flag and self.pre_warning.count <= 0 then
		return true;	
	end
	return false;
end

function TileLogic:playPrewarningAnim(onhurt,onend)

	if self.view ~= nil then
		self.view:playPrewarningAnim(onhurt,onend);
	else
		self.battlelogic:addCallbackFunc(onhurt)
		self.battlelogic:addCallbackFunc(onend)
	end
	
end

function TileLogic:executePreWarning()
	
	local tgts = {}
	if self.pre_warning.tcfg.tbuff == "Boom9"  then
		tgts = self:get9Targets()
	elseif self.pre_warning.tcfg.tbuff == "Boom1" then

		if self.current ~= nil then
			tgts = {self.current}
		end
	end


	if self.pre_warning.tcfg.val ~= nil and self.pre_warning.tcfg.tbuff2 == "" then
		-- body
		
		for k,tgt in pairs(tgts) do
			local releaser = self.pre_warning.releaser;
			local _addhp = -1 *math.ceil(  tgt:getMaxHP() * (self.pre_warning.tcfg.val/100.0) )
			if releaser ~= nil then
				_addhp = -1 *math.ceil(  releaser:getAttackTargetHp(tgt) * (self.pre_warning.tcfg.val/100.0) )
			end

			tgt:addHp(_addhp,{isPct = 1});
		end
	
	end
	
	
	if self.pre_warning.tcfg.tbuff2 == "GenTileObj" then
		self:setTileInfo(self.pre_warning.tcfg.val2)
		--[[for k,tgt in pairs(tgts) do

			local _addhp = -1 *math.ceil(  tgt:getMaxHP() * (self.pre_warning.tcfg.val/100.0) )
			tgt:addHp(_addhp,{});
		end]]
	elseif self.pre_warning.tcfg.tbuff2 == "SummonOrHurt" then

		if self:isStayAble() then

			local hero_data = NpcConfig.instance():getHeroDataWithId(self.pre_warning.tcfg.val,1,nil,nil,nil);
			hero_data.x = self.x;
			hero_data.y = self.y;

			self.battlelogic:newHero(hero_data);

		else
			local _current = self:getCurrent()
			_current:addHp( math.ceil( -1* _current:getMaxHP()*self.pre_warning.tcfg.val2/100.0) , {isPct = 1} )
			
		end

	elseif self.pre_warning.tcfg.tbuff2 == "AddBuff" then --增加buff
		local _current = self:getCurrent()
		self.battlelogic:initBuffTargets({mself = _current})
		if _current ~= nil then
			--_current:
			local _buff_cfg = BuffConfig.instance():getCfgWithId(self.pre_warning.tcfg.val2)
			_current:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
		end
		self.battlelogic:initBuffTargets(nil)
	end
end

function TileLogic:get9Targets()
	-- body
	local rangeCfgs = RangeConfig.instance():getRangeWithId( true, 12 )
	--作用范围
	local target_tiles = {};
	for _k,_cfg in pairs(rangeCfgs) do
		
		local ntile = self.tileManager:getTile(self.x + _cfg.x , self.y + _cfg.y  );
		if ntile ~= nil and ntile.current ~= nil then
			table.insert( target_tiles,ntile.current )
		end
	end
	return target_tiles;
	
end

function TileLogic:isYueshu()--约束地形
	if self.terrain == nil then
		return false;
	end

	if self.terrain.tcfg.tbuff == "Yueshu" then
		return true;
	end

	return false;

end

function TileLogic:setTileInfo(cfg_id,pms)
	if cfg_id == nil then 
		return;
	end
	
	--清理地形
	if cfg_id == -1 then
		self.cfg_id = nil
		self:clearTerrain();
		return;
	end
	self.cfg_id = cfg_id;
	local cfg = TileObjConfig.instance():getCfgWithId( tonumber(  cfg_id ) ) ;

	local releaser =nil;

	if cfg.type == 0 then --地形
		if self.terrain ~= nil then
			if self.view ~= nil then
				self.view:removeTerrain();
			end
		end
		local _count = cfg.count;
		local extra = self.battlelogic:getTerrainExtraCount(cfg.id)

		_count = _count + extra;
		if _count <= 0 then
			return;
		end

		self.terrain = {tcfg = cfg , count = _count }--cfg; --地形

		

		if self.view ~= nil then
			self.view:onNewTerrain()
		end
		self:hurtHero();
	end

	--每回合加血
	if cfg.type == 11 then
		self.round_terrain = {tcfg = cfg } --回合地形
		if self.view ~= nil then
			self.view:showRoundTerrain()
		end
	end

	if cfg.type == 7 then
		
		self:setTpTileCfg(cfg)


	end

	if cfg.type == 8 then
		self.black_hole = {tcfg = cfg }
		if self.view ~= nil then
			self.view:updateBlockHole();
		end
	end

	if cfg.type == 6 then --预警
		if self.pre_warning ~= nil then
			if self.view ~= nil then
				self.view:removePrewarning()
			end
		end
		local pre_warning = {tcfg = cfg , count = cfg.count  }; 
		if pms ~= nil and pms.rls ~= nil then
			pre_warning.releaser = pms.rls;
			pre_warning.isEnemy = pms.rls.isEnemy;
		else
			pre_warning.isEnemy = self.battlelogic.flag;
		end
		self.pre_warning = pre_warning--{tcfg = cfg , count = cfg.count , releaser = pms.rls , isEnemy = pms.rls.isEnemy}
		if self.view ~= nil then
			self.view:onNewPrewarning()
		end
	end

	if cfg.type == 2 then --障碍物
		self.obs = cfg_id;
		self.obs_count = cfg.count;--障碍物生效时间
		--20001
		if self.view ~= nil then
			self.view:setObs() --显示层
		end

		--npc
		--[[
		if cfg.npcid ~= nil then
			
			local hero_data = NpcConfig.instance():getHeroDataWithId(cfg.npcid,1,0,nil,self.battlelogic.attr_rate);

			hero_data.isEnemy = true
			hero_data.x = self.x;
			hero_data.y = self.y;
			local obs_hero = self.battlelogic:newHero(hero_data);
			obs_hero.isSummon = true
			obs_hero.isObstacle = true
			

		end
		]]

	end
	if cfg.type == 3 then --飓风
		
		local jufeng = JufengLogic:New(self.x,self.y)
		jufeng.count = cfg.count; --飓风的持续回合
		
		table.insert( self.jufeng_list,jufeng);

		if pms ~= nil and pms.rls ~= nil then
			--print('pms ~= nil and pms.rls ~= nil');
			releaser = pms.rls;
			jufeng:setFlag(releaser.isEnemy)
			if releaser.x == self.x then
				local tmp = 1;
				
				if self.y < releaser.y then
					tmp = -1;
				end
				local start_y = releaser.y;
				local end_y = self.y;

				for i=start_y + tmp,(end_y - tmp ) ,tmp do
					
					local tile = self.tileManager:getTile(self.x,i);

					if tile.current ~= nil then
						jufeng:hurtHero(tile.current);
					end

				end

				

			elseif releaser.y == self.y then

				local tmp = 1;

				if self.x < releaser.x then
					tmp = -1;
				end
				local start_x = releaser.x;
				local end_x = self.x - tmp;

				for i=start_x + tmp,(end_x  ) ,tmp do
					
					local tile = self.tileManager:getTile(i,self.y);

					if tile.current ~= nil then
						jufeng:hurtHero(tile.current);
					end

				end

			end
			

		end
		
		
		EventDispatcher.instance():dispatchEvent( "onNewJufeng" , {jf=jufeng , releaser = releaser } );--技能释放消息
		
		if self.current ~= nil then
			jufeng:hurtHero(self.current);
		end

	end

	if cfg.type == 9 then --条件节点 ,进入消失
		self.miss_point = {tcfg = cfg}
		if self.view ~= nil then
			self.view:showMissPoint()
		end
	end


	--灯塔
	--[[
	if cfg.type == 10 then
		--
		self.light_cfg = { tcfg = cfg }
		self.tileManager:onLightHouseInited(self)--初始化逻辑层， 触发器
		if self.view ~= nil then
			self.view:showLightHouse()
		end
	end
	]]



end

function TileLogic:setTpTileCfg(cfg)
	
	self.tpTile = {tcfg = cfg , cd = 0 }

	if self.view ~= nil then
		self.view:updateTpTile();
	end
	
end

function TileLogic:getTerrainCfg()
	-- body
	return self.terrain;
end

--设置角色的坐标
function TileLogic:setUnitPos(_unitPos)
	-- body
	-- print("_unitPos:".._unitPos.x.."   ".._unitPos.y)
	self.unitPos = _unitPos;
end
--获取角色的坐标
function TileLogic:getUnitPos()
	-- body
	return self.unitPos;
end
--获取格子x,y
function TileLogic:getPos()
	return {x = self.x,y = self.y}
end

--noaction 没有动作
function TileLogic:setCurrent( _current , noaction)
	-- body

	--[[
10001
10002
10003
10004


	]]

	local old_current = self.current

	local isIn = false
	if old_current == nil and _current ~= nil then
		isIn = true
	end
	if old_current ~= nil and _current == nil then
		isIn = false
	end

	self.current = _current;

	if self.current ~= nil and not noaction then

		for k,jfv in pairs(self.jufeng_list) do --飓风
			jfv:hurtHero(self.current);
		end

		self:hurtHero();--地形伤害英雄
		--self.terrain
		--灯塔触发
		if isIn then
			self.tileManager:onHeroEnterLightHouseTile(self)	
		end
		
	end


	if self.current == nil and not noaction then
		if not isIn then
			self.tileManager:onHeroLeaveLightHouseTile(self,old_current)
		end
	end


	--[[
	self:checkTP(function ()
		print("onTPEnd");
	end);]]

end

--Wormhole

function TileLogic:isWormhole()
	if self.tpTile ~= nil and  string.find(self.tpTile.tcfg.tag ,"Wormhole")  then
		return true;
	end
	return false;
end

--获得上下左右能移动的地板
function TileLogic:getStayAbleTileUDLR()
	
	local tiles = { 
		{ x = self.x + 1 , y = self.y } , 
		{ x = self.x - 1 , y = self.y}, 
		{ x = self.x , y = self.y + 1}, 
		{ x = self.x , y = self.y - 1} 
	}
	local _tiles = {}
	for k,v in pairs(tiles) do
		local n_tile = self.tileManager:getTile(v.x , v.y)
		if n_tile ~= nil and n_tile:isStayAble() then
			table.insert(_tiles,n_tile)
		end
	end

	return _tiles;

end

function TileLogic:isAnyTPExit( )
	if self.tpTile ~= nil and self.current ~= nil and self.tpTile.cd <= 0 then

		--上下左右随机
		if self.tpTile.tcfg.val == 10020 then

			local udlr = self:getStayAbleTileUDLR();
			return #udlr > 0

		end

		local nextCfg = self:getTpToTileWithCfgid(self.tpTile.tcfg.val);

		local next_tile = self.tileManager:getTile(self.current.x + nextCfg.x , self.current.y + nextCfg.y)

		if next_tile ~= nil and next_tile:isStayAble() then
			return true;
		end
	end
	return false
end

function TileLogic:checkTP(onend)
	
	if self:isAnyTPExit() then
		local nextCfg = nil
		local next_tile = nil
		--随机移动，冰块效果
		if self.tpTile.tcfg.val == 10020 then
			local udlr = self:getStayAbleTileUDLR();
			next_tile = udlr[BattleRand.randInt(1,  #udlr)];
		else

			nextCfg = self:getTpToTileWithCfgid(self.tpTile.tcfg.val);
			next_tile = self.tileManager:getTile(self.current.x + nextCfg.x , self.current.y + nextCfg.y)
		end
		
		
		self.tpTile.cd = self.tpTile.tcfg.cd or 0;
		if self.tpTile.cd > 0 then
			EventDispatcher.instance():dispatchEvent( "onTPTileDisable" , self );
		end
		
		--self.current:setMove(true)
		self.current:tpToTarget(next_tile,function() 
			
			if self.tpTile.tcfg.switch_tp ~= nil then
				local cfg = TileObjConfig.instance():getCfgWithId( tonumber(  self.tpTile.tcfg.switch_tp ) ) ;
				--10001,10002,10003,10004
				self:setTpTileCfg(cfg)
			end
			
			if onend ~= nil then
				onend()
			end
			
		end,true)
	end
end



function TileLogic:isTargetTileStayable( x,y)
	-- body
	--[[
	local tgt_tile =  self.tileManager:getTile(x,y)
	if tgt_tile == nil then
		return false
	else
		return tgt_tile:isStayAble();
	end
	]]
	return self.tileManager:isTargetTileStayable(x,y)
end

function TileLogic:getTpToTileWithCfgid( val )
	if val == 10001 then
		return {x = 1, y = 0}
	elseif val == 10002 then
		return {x = 0, y = 1}
	elseif val == 10003 then
		return {x = -1,y = 0}
	elseif val == 10004 then
		return {x = 0,y = -1}
	elseif val == 10011 then --向右到底
		for i=1,10 do
			local stb = self:isTargetTileStayable(self.x + i , self.y)
			if not stb then
				return {x = i - 1 , y = 0}
			end
		end
	elseif val == 10012 then
		for i= -1,-10,-1 do
			local stb = self:isTargetTileStayable(self.x + i , self.y)
			if not stb then
				return {x = i + 1 , y = 0}
			end
		end
	elseif val == 10013 then
		for i=1,10 do
			local stb = self:isTargetTileStayable(self.x , self.y + i)
			if not stb then
				return {x = 0 , y = i - 1}
			end
		end
	elseif val == 10014 then
		for i= -1,-10,-1 do
			local stb = self:isTargetTileStayable(self.x, self.y + i )
			if not stb then
				return {x = 0 , y = i + 1}
			end
		end
	elseif val ~= nil and val ~= "" then

		local buff_cfg = BuffConfig.instance():getCfgWithId( val )
		if buff_cfg ~= nil then
				
			local step = {x = 1, y = 0}
			if buff_cfg.val == 0 then
				step = {x = 1, y = 0}
			elseif buff_cfg.val == 1 then
				step = {x = 0, y = 1}
			elseif buff_cfg.val == 2 then
				step = {x = -1, y = 0}
			elseif buff_cfg.val == 3 then
				step = {x = 0, y = -1}
			end

			local step_val2 = tonumber( buff_cfg.val2 )
			if step_val2 == nil then
				step_val2 = 1
			end
			for i=1,step_val2 do
				local stb = self:isTargetTileStayable(self.x + step.x * i , self.y + step.y * i)
				if not stb then
					local num = i - 1

					return {x = step.x*num , y = step.y*num}

				end
			end
			return {x = step.x*(step_val2) , y = step.y*(step_val2)}
		end


	end
	return {x = 0,y = 0}
end

function TileLogic:getCurrent()
	return self.current;
end

function TileLogic:isNormalTile()
	if (self.cfg_id == nil or self.cfg_id == 0) and self.black_hole == nil then
		return true
	end
	return false
end


function TileLogic:isTileAttackAble()
	if self.obs ~= nil then
		return false
	end
	if self.isBlockTile then
		return false
	end
	return true
end

function TileLogic:isMoveAble( bh ) --是否可以走 ，可以呆
	-- body
	--障碍物不能穿越
	if self.obs ~= nil then
		return false;
	end

	
	if self.isBlockTile then
		return false
	end

	--灯塔不能传过去
	if self.light_cfg ~= nil then
		return false
	end
	--黑洞不能穿越
	if self.black_hole ~= nil then
		return false
	end

	--约束判断
	if bh ~= nil then
		local bhtile = bh:getMyTile();
		if bhtile:isYueshu() then
			if not self:isYueshu() then
				if not bh:haveBuffWithType("ImmuneBadTileObj") then--免疫bad地形
					return false;
				end
			end
		end
	end

	if self.current == nil then
		return true;
	else
		if self.current.isBlock == 3 then
			return true;
		end
	end


	
	if bh and self.current.isEnemy == bh.isEnemy then
		
		return true;
	else

		return false;
	end

	return false;
end

function TileLogic:isAnyTileObj(cfg_id)

	local cfg = TileObjConfig.instance():getCfgWithId( tonumber(  cfg_id ) ) ;
	if cfg.type == 0 then --地形
		
		if self.terrain ~= nil then
			return true;
		end
	elseif cfg.type == 2 then --障碍物
		--self.obs = cfg_id;
		if self.obs ~= nil then
			return true;
		end
	elseif cfg.type == 3 then --飓风
		
		if #self.jufeng_list ~= 0 then
			return true;
		end
	end

	return false;
end

function TileLogic:isTile()
	return true
end

function TileLogic:removeTerrain( )
	
	--清理buff 地形
	if self.terrain ~= nil then
		self.terrain = nil;
		self.cfg_id = nil;
		if self.view ~= nil then
			self.view:removeTerrain();
		end
	end
end

function TileLogic:clearTerrain()

	if self.obs ~= nil then
		self.obs = nil
		if self.view ~= nil then
			self.view:removeObs();
		end
	end
	--飓风清理
	if #self.jufeng_list ~= 0 then
		
		for k,jfv in pairs(self.jufeng_list) do
			EventDispatcher.instance():dispatchEvent( "onJufengMiss" , {jf=jfv} );
		end
		
		self.jufeng_list = {};--重置list
	end
	self:removeTerrain()
end

--执行技能操作（清除地形什么的）
function TileLogic:execuBuff( buffCfg , pms ) 
	-- body
	if buffCfg.type == "PurgeAllTerrain" then --清理地形

		--[[if self.obs ~= nil then
			self.obs = nil
			if self.view ~= nil then
				self.view:removeObs();
			end
		end
		--飓风清理
		if #self.jufeng_list ~= 0 then
			
			for k,jfv in pairs(self.jufeng_list) do
				EventDispatcher.instance():dispatchEvent( "onJufengMiss" , {jf=jfv} );
			end
			
			self.jufeng_list = {};--重置list
		end
		self:removeTerrain()]]
		self:clearTerrain();
	elseif buffCfg.type == "AddTileObj" then --制造地形

		self:setTileInfo(buffCfg.val,pms);

	elseif buffCfg.type == "TAddTileObj" then

		self:setTileInfo(buffCfg.val,pms);

	elseif buffCfg.type == "CallWind" then --唤风

		for k,jfv in pairs(self.jufeng_list) do
			EventDispatcher.instance():dispatchEvent( "onJufengMiss" , {jf=jfv} );
		end
		
		self.jufeng_list = {};--重置list
	elseif buffCfg.type == "Summon" then--可多个召唤
		if self:isStayAble() then
			local releaser = pms.rls;
			if releaser == nil then
				return;
			end
			--ChangeSummon
			local changebuff = releaser:getBuffWithType("ChangeSummon")
			local base_val = buffCfg.val
			if changebuff ~= nil and changebuff.cfg.val2 == base_val then
				base_val = changebuff.cfg.val
			end
			
			local star = 1
			if releaser.star ~= nil then
				star = releaser.star
			end
			local stage_attr = 0
			if star >= 2 then
				local summon_arr = string.split( GameConfig.summon_star , '|')
				
				stage_attr = tonumber(summon_arr[star])
			end
			--[[
			if star == 2 then
				stage_attr = 10;
			elseif star == 3 then
				stage_attr = 20;
			elseif star == 4 then
				stage_attr = 30;
			elseif star == 5 then
				stage_attr = 40
			elseif star == 6 then
				stage_attr = 50
			elseif star == 7 then
				stage_attr = 60
			elseif star == 8 then
				stage_attr = 70
			elseif star == 9 then
				stage_attr = 80
			elseif star == 10 then
				stage_attr = 90
			elseif star == 11 then
				stage_attr = 100
			elseif star == 12 then
				stage_attr = 110
			elseif star == 13 then
				stage_attr = 120
			end
			]]
			local attr_rate = ""
			if base_val < 40000 then
				stage_attr = self.battlelogic.vf
				attr_rate = self.battlelogic.attr_rate
			end

			local hero_data = NpcConfig.instance():getHeroDataWithId(base_val,releaser.lv,stage_attr,nil,attr_rate);

			hero_data.isEnemy = self.battlelogic.flag
			hero_data.x = self.x;
			hero_data.y = self.y;
			hero_data.summonParent = releaser;
			hero_data.skinid = releaser.skinid;

			local summon = self.battlelogic:newHero(hero_data);
			if not summon:isDead() then
				
				summon.luk = releaser.luk;
				summon.hurt_add = releaser.hurt_add;
				summon.isSummon = true
				releaser.last_summon = summon
				--OnSummonAddBuff
				--releaser:addSummon(summon);


				self.battlelogic:afterSummonEvent(releaser , summon)
			end


		end

	elseif buffCfg.type == "Summon2" then --召唤
		if self:isStayAble() then
			
			local releaser = pms.rls;
			if releaser == nil then
				return;
			end
			local current_summon = releaser:getSummonHero()
			if current_summon == nil then
				--releaser.star
				
				local star = 1
				if releaser.star ~= nil then
					star = releaser.star
				end
				local stage_attr = 0
				
				local stage_attr = 0
				if star >= 2 then
					local summon_arr = string.split( GameConfig.summon_star , '|')
					
					stage_attr = tonumber(summon_arr[star])
				end
				--[[
				if star == 2 then
					stage_attr = 10;
				elseif star == 3 then
					stage_attr = 20;
				elseif star == 4 then
					stage_attr = 30;
				elseif star == 5 then
					stage_attr = 40
				elseif star == 6 then
					stage_attr = 50
				elseif star == 7 then
					stage_attr = 60
				elseif star == 8 then
					stage_attr = 70
				elseif star == 9 then
					stage_attr = 80
				elseif star == 10 then
					stage_attr = 90
				elseif star == 11 then
					stage_attr = 100
				elseif star == 12 then
					stage_attr = 110
				elseif star == 13 then
					stage_attr = 120
				end
				]]
				
				local attr_rate = ""
				if buffCfg.val < 40000 then
					stage_attr = self.battlelogic.vf
					attr_rate = self.battlelogic.attr_rate
				end

				local hero_data = NpcConfig.instance():getHeroDataWithId(buffCfg.val,releaser.lv ,stage_attr,nil,attr_rate );
				hero_data.isEnemy = self.battlelogic.flag
				hero_data.x = self.x;
				hero_data.y = self.y;
				
				local summon = self.battlelogic:newHero(hero_data);
				summon.luk = releaser.luk;
				summon.isSummon = true
				if not summon:isDead() then
					
					releaser:setSummonHero(summon);
					releaser.last_summon = summon
				end
				
				self.battlelogic:afterSummonEvent(releaser , summon)
				
			else

				current_summon:tpToTarget(self) --瞬移过来
				current_summon:addHp( math.ceil(  current_summon:getMaxHP()*0.2) , {} )
			end

		end
	elseif buffCfg.type == "PurgeAllObs" then --清理障碍物

		if self.obs ~= nil then
			self.obs = nil
			if pms.rls ~= nil then
				local bob = pms.rls:getBuffWithType("BreakObsSelfAddBuff");
				if bob ~= nil then
					local bpms = {}
					bpms.releaser = pms.rls
                    bpms.target = pms.rls

					pms.rls:addBuffWithBuff(bob, bpms)
					
				end
			end
			--BreakObsSelfAddBuff
			if self.view ~= nil then
				self.view:removeObs();
			end
		end

	elseif buffCfg.type == "WindRepel" then--风力永动
		local releaser = pms.rls;
		if releaser == nil then
			return;
		end
		
		self:WindRepel(releaser);
	elseif buffCfg.type == "SpreadBadTileObj" then
		
		if self.cfg_id == nil or self.cfg_id == 0 then
			return
		end

		--[[
		if string.find(self.terrain.tcfg.tag, "Bad") ~= nil then
			return
		end
		]]
		if not self:isTag("Bad") then
			return
		end
		local rangeCfgs = RangeConfig.instance():getRangeWithId( false, buffCfg.val )
		local arr = {}
		for rangek,rangevv in pairs(rangeCfgs) do
			local ntile = self.tileManager:getTile(self.x + rangevv.x , self.y + rangevv.y  );
			table.insert(arr , ntile)
		end
		
        for k,tile in pairs(arr) do
            if tile ~= nil then
                tile:setTileInfo(self.cfg_id);
            end
        end
	end
end



function TileLogic:WindRepel(releaser)
	local first_hero = nil;
	local step = {};

	
	if releaser.x == self.x then
		local tmp = 1;
		
		if self.y < releaser.y then
			tmp = -1;
		end
		step = {x=0,y=tmp}

		--[[
		local start_y = releaser.y;
		local end_y = self.y;

		for i=start_y + tmp,(end_y - tmp ) ,tmp do
			
			local tile = self.tileManager:getTile(self.x,i);

			if tile.current ~= nil then
				--jufeng:hurtHero(tile.current);
				first_hero = tile.current;
				break;
			end
		end
		]]
	elseif releaser.y == self.y then

		local tmp = 1;

		if self.x < releaser.x then
			tmp = -1;
		end
		step = {x=tmp,y=0}

		--[[
		local start_x = releaser.x;
		local end_x = self.x - tmp;

		for i=start_x + tmp,(end_x  ) ,tmp do
			
			local tile = self.tileManager:getTile(i,self.y);

			if tile.current ~= nil then
				--jufeng:hurtHero(tile.current);
				first_hero = tile.current;
				break;
			end

		end]]

	end 

	local first_hero = self.current;

	if first_hero ~= nil and not first_hero:isStable() then
		local tmp_i = 0;
		for i=1,10 do
			local ttile = self.tileManager:getTile(first_hero.x + i*step.x , first_hero.y + i*step.y);
			if ttile == nil or not ttile:isStayAble() then
				tmp_i = i - 1;
				break;
			end
		end
		local ttile = self.tileManager:getTile(first_hero.x + tmp_i*step.x , first_hero.y + tmp_i*step.y);
		if ttile ~= first_hero:getMyTile() then
			--first_hero:tpToTarget(ttile,nil,true)
			first_hero:setReadyTPTile(ttile)
		end
	end
end

function TileLogic:isStayAbleWithoutBlackhole( )
	return self:isStayAble() and self.black_hole == nil
end

--设置阻挡地形
function TileLogic:initBlockTile()
	self.isBlockTile = true
	if self.view ~= nil then
		self.view:initBlockTile()
	end
end


function TileLogic:isStayAble()
	-- body
	if self.obs ~= nil then
		return false
	end

	if self.light_cfg ~= nil then
		return false
	end

	--尸体
	if self.corpse ~= nil then
		return false
	end

	if self.isBlockTile then
		return false
	end

	if self.current == nil then
		return true;
	end
	


	return false;
end

function TileLogic:isBlock()
	
	if self.isBlockTile then
		return true
	end

	--[[if self.current == nil then
		return false
	end
	
	--阻挡障碍物
	if self.current.isBlock == 1 then
		return true
	end]]

	return false
	
end

function TileLogic:getView( )
	return self.view;
end

function TileLogic:removePrewarningIfNeed( )
	if self.pre_warning.count <= 0 then
		self.pre_warning = nil;
		self.cfg_id = nil
		if self.view ~= nil then
			self.view:removePrewarning();
		end
	end
end

function TileLogic:isTag( _tag)
	if self.cfg_id == nil  then
		return false;
	end

	local cfg = TileObjConfig.instance():getCfgWithId( tonumber(  self.cfg_id ) ) ;
	if cfg == nil then
		return false
	end
	local rs = string.find(cfg.tag,_tag)
	if rs then
		return true;
	end
	return false;

end

function TileLogic:onRoundStart()
	--local tmp = {};
	self.round_start_time = self.round_start_time + 1
	self:hurtHero( "RoundStart" )

	if self.terrain ~= nil and self.terrain.tcfg.buff_show_type == "round" and self.terrain.tcfg.count_ti == "RoundStart" then
		self.terrain.count = self.terrain.count - 1;
		if self.terrain.count <= 0 then
			self.terrain = nil;
			self.cfg_id = nil;
			if self.view ~= nil then
				self.view:removeTerrain();
			end
		end
	end

	if self.pre_warning ~= nil and self.pre_warning.tcfg.buff_show_type == "round" and self.pre_warning.tcfg.count_ti == "RoundStart" and self.pre_warning.isEnemy == self.battlelogic.flag then
		self.pre_warning.count = self.pre_warning.count - 1;
		--[[if self.pre_warning.count <= 0 then
			
			self.pre_warning = nil;
			if self.view ~= nil then
				self.view:removePrewarning();
			end
		end]]
	end

	if self.obs_count ~= nil and self.obs_count > 0 then
		self.obs_count = self.obs_count - 1;
		if self.obs_count <= 0 then
			self.obs = nil;--障碍物移除
			if self.view ~= nil then 
				self.view:removeObs() --移除障碍物表现
			end
		end
	end
	if self.tpTile ~= nil then

		self.tpTile.cd = self.tpTile.cd - 1;
		if self.tpTile.cd == 0 then
			EventDispatcher.instance():dispatchEvent( "onTPTileEnable" , self );
		end
		
	end

	if self.round_terrain ~= nil and self.round_start_time % 2 == 0 then
		if self.current ~= nil then
			
			
			self.battlelogic:initBuffTargets({mself = self.current})
			if self.round_terrain.tcfg.val then
				
				local _buff_cfg = BuffConfig.instance():getCfgWithId(self.round_terrain.tcfg.val )
				self.current:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil} )
			elseif self.round_terrain.tcfg.buffval then

				local _buffarr = string.split(self.round_terrain.tcfg.buffval,'|')
				for _buffarrk,_buffarrv in pairs(_buffarr) do
					
					local _buff_cfg = BuffConfig.instance():getCfgWithId( tonumber(_buffarrv) )
					self.current:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil} )
				end


			end
			self.battlelogic:initBuffTargets(nil)
			--[[
			local _buff_cfg = BuffConfig.instance():getCfgWithId(self.round_terrain.tcfg.val )
			self.current:executeBuff({skillcfg = nil, buff_cfg = _buff_cfg, rlser = nil}, 1)
			]]
		end
		
	end

	--[[if self.terrain.count <= 0 then
		self.terrain = nil;
	end]]
	
end

function TileLogic:moveJufeng(next_tile) 
	
	local cfg_id = self.jufeng;

	self.jufeng = nil;

	if next_tile ~= nil then
		next_tile.jufeng = cfg_id;
	end
end



--显示层方法



--显示层结束



return TileLogic;
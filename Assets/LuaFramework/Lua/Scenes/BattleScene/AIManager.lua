local print_r = import "3rd/sproto/print_r"

local AIManager = {
}
AIManager.__index = AIManager;


function AIManager:New( pms)
	local self = {}; 
    setmetatable(self, AIManager); 

    self.battleLogic = pms.battleLogic;
    self.tileManager = pms.tileManager;


    self.sendToBattle = pms.sendToBattle; --发送消息接口
    
    self.faild_time = 0;
    self.old_skip = 0;

    return self;
end

-- 遍历数组
function AIManager:IsInTable(value, tbl)

	if tbl == nil then

		return false;
	end

	for k,v in pairs(tbl) do
		if v == value then
		return true;
		end
	end

	return false;
end

function AIManager:onUpdate( skip_frame )--每一帧调用
	-- body

	-- return false;

	if self.battleLogic.state ~= "playstate" then

		return;
	end

	local tmp     = skip_frame - self.old_skip; --跳了多少帧
	self.old_skip = skip_frame;

	if tmp == 1 then

		self.faild_time = self.faild_time + 1;
	else

		self.faild_time = 0;
	end

	--失败次数
	if self.faild_time > 10 then --失败10次以上， 发送结束指令
		
	else

		--[[for hero_key, hero_val in pairs( self.battleLogic.my_team ) do
			
			-- 身边是否有可攻击的敌人
			local enemy_val = self:getAttackEnemyID( hero_val.hero_id )

			if enemy_val then

				-- if self:isWin( hero_val, enemy_val ) then

					self:AttackEnemy( hero_val, enemy_val )
				-- end
			else
				
				local enemy_val = self:getLatelyEnemy( hero_val.hero_id )

				if enemy_val ~= nil then

					self:HeroMoveto( hero_val.hero_id, enemy_val.x, enemy_val.y )
				end

				-- print( '角色ID', hero_val.hero_id )
				-- print( '敌人ID', enemy_val.hero_id )
				-- print( 'enemy_x', enemy_val.x )
				-- print( 'enemy_y', enemy_val.y )
			end
			
		end--]]

		--[[for hero_key, hero_val in pairs( self.battleLogic.heros ) do

			-- 移动状态
			local is_move    = true

			
			
			-- 判断是否可以移动
			if is_move then 

				local hero_y = 0;
				local hero_x = hero_val.x;

				-- 获取角色可以移动的瓷砖
				for move_key, move_val in pairs( hero_val:getMoveAbleTiles() ) do

					if self:AttackEnemy( hero_val ) then

						if not hero_val:isMoveAble() then
							
							break;
						end

						-- 获取瓷砖上的物品
						local _tile = self.tileManager:getTile( move_val.x , hero_val.y );

						if _tile ~= nil and _tile.current == nil then

							-- print( '向X移动', _tile.current )

							if hero_val.isEnemy then

								if hero_val.x > 6 then
									
									hero_x = move_val.x
								end
							elseif hero_x < move_val.x then

								hero_x = move_val.x
							end

							hero_y = hero_val.y
						else

							for tile_y = 4, 1, -1 do

								local y_tile = self.tileManager:getTile( ( hero_x + 1 ) , tile_y );

								if hero_val.hero_id == 3 then

									print( 'hero_x: ', hero_x )
									print( 'tile_y: ', tile_y )
									print( 'y_tile: ', y_tile.current )
								end

								
								
								if y_tile == nil or ( y_tile ~= nil and y_tile.current == nil ) then

									hero_y = tile_y

								end

							end

							-- local y_tile = self.tileManager:getTile( ( move_val.x + 1 ) , move_val.y );
								
							-- if y_tile ~= nil and y_tile.current == nil then

							-- 	local c_tile = self.tileManager:getTile( move_val.x , ( move_val.y + 1 ) );

							-- 	if c_tile ~= nil and c_tile.current == nil then

							-- 		hero_y = move_val.y
							-- 	end

								
							-- end

						end

					end

					
					
				end

				self.sendToBattle({
					bcmd    = "moveto",
					hero_id = hero_val.hero_id,
					x       = hero_x,
					y       = hero_y
				})

			end

		end--]]
		
	end

	-- 设置下一回合
	-- for hero_key, hero_val in pairs( self.battleLogic.my_team ) do

	-- 	if not hero_val:isMoveAble() or not hero_val:isAttackAble() then

	-- 		print( '#################################################' )
	-- 		print( '开始新的游戏回合' )
	-- 		print( '#################################################' )

	-- 		-- 开始新的回合
	-- 		self.battleLogic:newRound()
	-- 		self.battleLogic:newRound()
	-- 	end

	-- end

	--print("AIManager:onUpdate");

end

--获取身边可以攻击的敌人ID
function AIManager:getAttackEnemyID( hero_id )

	if hero_id == nil then

		return false
	end

	local hero_info = self.battleLogic:getHeroWithId( hero_id )

	if hero_info == nil then

		-- print('找不到角色ID：', hero_id )
		return false;
	end

	-- 获取可攻击的瓷砖
	local attack_val = hero_info:getAttackRangeTiles();

	for att_key, att_val in pairs( attack_val ) do
		
		if att_val ~= nil and att_val.current ~= nil then

			return att_val.current;
			-- return att_val.current.hero_id;
		end
	end

	return false;
end

-- 是否能打的赢
function AIManager:isWin( hero_info, enemy_info )

	if hero_info == nil or enemy_info == nil then
		
		return false;
	end

	-- local hero_info = self.battleLogic:getHeroWithId( hero_id )

	-- if hero_info == nil then

	-- 	print('找不到角色ID：', hero_id )
	-- 	return false;
	-- end

	-- local enemy_info = self.battleLogic:getHeroWithId( enemy_id )

	-- if enemy_info == nil then

	-- 	print('找不到角色ID：', enemy_id )
	-- 	return false;
	-- end

	-- 判断血量是否足够
	if hero_info.hp >= enemy_info.hp then

		return true;
	end

	return false;
end

-- 角色移动
function AIManager:HeroMoveto( hero_id, x, y )

	local move_x = x;
	local move_y = y;

	-- 获取角色信息
	local hero_info = self.battleLogic:getHeroWithId( hero_id )

	if hero_info == nil then

		-- print('找不到角色ID：', hero_id )
		return false;
	end

	local max_move = 0;

	-- print( 'x', x )
	-- print( 'y', y )

	-- 获取角色可移动的范围
	local move_able = hero_info:getMoveAbleTiles()

	for move_key, move_val in pairs( move_able ) do

		if move_val.y == y and max_move <= move_val.x and hero_info.x <= move_val.x then
			
			max_move = move_val.x;
		end
	end

	-- print( 'max_move', max_move )
	-- print( 'move_y', move_y )
	-- print( '' )

	self.sendToBattle({
		bcmd    = "moveto",
		hero_id = hero_id,
		x       = max_move,
		y       = move_y
	});

	return true
end

-- 攻击敌人
function AIManager:AttackEnemy( hero_info, enemy_info )

	-- if hero_info == nil or enemy_info == nil then
		
	-- 	return false;
	-- end

	if hero_info:isEnemyAttackable( enemy_info ) then

		self.sendToBattle({
			bcmd    = "attack",
			hero_id = hero_info.hero_id,
			tgt_id  = enemy_info.hero_id
		});

		-- print( '发送攻击命令：', enemy_info.hero_id )

		return true
	end

	return false
end

--获取距离最近的敌人坐标
function AIManager:getLatelyEnemy( hero_id )

	if hero_id == nil then

		return false
	end
	
	local hero_info = self.battleLogic:getHeroWithId( hero_id )

	if hero_info == nil then

		-- print('找不到角色ID：', hero_id )
		return false;
	end
	
	--[[local hero_y = 0;
	local hero_x = hero_info.x;

	-- 获取角色可以移动的瓷砖
	for move_key, move_val in pairs( hero_info:getMoveAbleTiles() ) do

		if not hero_info:isMoveAble() then
			
			break;
		end

		-- 获取瓷砖上的物品
		local _tile = self.tileManager:getTile( move_val.x, hero_info.y );

		if _tile ~= nil and _tile.current == nil then

			-- print( '向X移动', _tile.current )

			if hero_x < move_val.x then

				hero_x = move_val.x
			end

			hero_y = hero_info.y
		else

			for tile_y = 1, 4 do

				local y_tile = self.tileManager:getTile( ( hero_x + 1 ), tile_y );

				if y_tile ~= nil and y_tile.current == nil then

					hero_y = tile_y
				end

			end

			-- local y_tile = self.tileManager:getTile( ( move_val.x + 1 ) , move_val.y );
				
			-- if y_tile ~= nil and y_tile.current == nil then

			-- 	local c_tile = self.tileManager:getTile( move_val.x , ( move_val.y + 1 ) );

			-- 	if c_tile ~= nil and c_tile.current == nil then

			-- 		hero_y = move_val.y
			-- 	end

				
			-- end

		end


		
		
	end

	return { x = hero_x, y = hero_y }--]]

	local x_num = hero_info.x
	local y_num = hero_info.y

	for hero_key, hero_val in pairs( self.battleLogic.heros ) do

		if hero_val.hero_id ~= hero_info.hero_id then

			for pms_x = hero_info.x, 8 do

				-- 获取瓷砖上的物品
				local tile_x = self.tileManager:getTile( ( pms_x + 1 ) , y_num );

				if tile_x ~= nil and tile_x.current == nil then

					x_num = pms_x;

				elseif tile_x ~= nil and tile_x.current ~= nil and tile_x.current.isEnemy then

					return tile_x.current
				else

					for pms_y = 1, 4 do

						-- 获取瓷砖上的物品
						local tile_y = self.tileManager:getTile( pms_x , pms_y );

						if tile_y ~= nil and tile_y.current == nil then

							y_num = pms_y;
		
						elseif tile_y ~= nil and tile_y.current ~= nil and tile_y.current.isEnemy then
		
							return tile_y.current
						else

						end

					end

				end

			end
		end
		
	end

	--[[local yx_num     = 0
	local enemy_info = nil

	for enemy_key, enemy_val in pairs( self.battleLogic.enemy_team ) do

		if not enemy_val:isDead() then

			local sum_y = 0

			if hero_info.y >= enemy_val.y then

				sum_y = ( hero_info.y - enemy_val.y )
			else
				sum_y = ( enemy_val.y - hero_info.y )
			end

			local sum_x   = ( enemy_val.x - hero_info.x )

			local emy_num = ( sum_x + sum_y )

			-- print( '敌人ID：', enemy_val.hero_id )
			-- print( 'sum_x', sum_x )
			-- print( 'sum_y：', sum_y )
			-- print( 'emy_num：', emy_num )

			if yx_num == 0 or yx_num >= emy_num then

				yx_num     = emy_num
				enemy_info = enemy_val
			end

		end
	end
	
	print( '-------------------------------' )
	print( 'enemy_id', enemy_info.hero_id )
	print( 'enemy_x', enemy_info.x )
	print( 'enemy_y', enemy_info.y )
	print( 'yx_num', yx_num )
	print( '' )
	
	return { x = enemy_info.x, y = enemy_info.y }--]]

end



return AIManager;
local Buff = {}
Buff.__index = Buff;

local EventDispatcher = import("...Common.EventDispatcher");
local BuffConfig = import "...Config.BuffConfig";
local RangeConfig = import "...Config.RangeConfig"

function Buff:New(pms)
	local self = {}; 
    setmetatable(self, Buff); 

    self.no = pms.no;--id 流水号
	self.overlay = 1;
	if pms.base_layer ~= nil then
		self.overlay = pms.base_layer;
	end
    self.cfg = pms.cfg;
    self.skill_card = pms.skill;
    self.target = pms.target;
    self.battleLogic = pms.target_logic;--
	self.count = self.cfg.count;--计数次数

	self.overlay = self.overlay + self:getExLayer()
	--[[
	if self.skill_card ~= nil and self.skill_card.add_overlay ~= nil then--额外层数
		self.overlay = self.overlay + self.skill_card.add_overlay
	end

	if self.cfg.overlay_src == "RmBuffCnt" then
		self.overlay = self.overlay + self.target:getSuccessRemoveBuffCount()
	end]]

    self.releaser = pms.releaser;--释放人

	self.tgts = pms.tgts;--技能释放目标
	self.release_pos = pms.release_pos;--释放位置， 技能释放的时候会有一个位置信息， buff 触发的没有
	if self.cfg.type == "Lingyu" then --减伤
		self.reduce_num = math.ceil(  self.releaser:getAtk()*self.cfg.val/100.0 );--设定减伤值
	end

	self:cacheTargetPosition()
    --EventDispatcher.instance():dispatchEvent( "onNewBuffAdd" ,  {buff=self}  );
    return self;
end

function Buff:resetBuffCount()
	self.count = self.cfg.count;--计数次数
end

function Buff:AddBuffCountLeft(_count)
	self.count = self.count + _count;--计数次数
end

function Buff:getExLayer( )
	local _layer = 0;
	if self.skill_card ~= nil and self.skill_card.add_overlay ~= nil then--额外层数
		_layer = _layer + self.skill_card.add_overlay;
	end

	if self.cfg.overlay_src == "RmBuffCnt" then
		_layer = _layer + self.target:getSuccessRemoveBuffCount()
	else
	end
	
	return _layer;
end


function Buff:getAllBuffIDCnt()

end

function Buff:getSubBuffLayer()

	if self.cfg.buff_overlay_src ~= nil and string.find(self.cfg.buff_overlay_src, "|") ~= nil then
		local arr = string.split(self.cfg.buff_overlay_src,'|')
		if arr[1] == "AllBuffIDCnt" then
			local count = self.battleLogic:getBuffCountWithID(tonumber(arr[2]))
			return count
		end
	end
	return 0	
end

function Buff:getElems()

	local eles = string.split(self.skill_card.element,'|')
	local tmp = {}
    for k,v in pairs(eles) do
        table.insert( tmp, tonumber(v) )
	end
	if self.releaser ~= nil then

		local mixele = self.releaser:getBuffWithType("MixEle")
		if mixele ~= nil then
			local ele = mixele.cfg.val
			local isIn = false
			for k,v in pairs(tmp) do
				if v == ele then
					isIn = true
				end
			end
			if not isIn then
				table.insert(tmp,ele)
			end
		end

	end
	
    return tmp
end

function Buff:addOverLay(_time)
	
	
	self.overlay = self.overlay + _time;

	if self.cfg.overlay_src == "RmBuffCnt" then
		self.overlay = self.overlay + self.target:getSuccessRemoveBuffCount()
	else
	end

	if self.overlay >= (self.cfg.overlay + 1) then
		self.overlay = (self.cfg.overlay + 1);
	end
	self.count = self.cfg.count;--重置层数
	local _oldcfg=self.cfg;
	EventDispatcher.instance():dispatchEvent( "onBuffOverLayAdd" ,  {buff=self}   );
	--发送消息

	if (self.cfg.type == "Xiaoma" and self.overlay >= 3) then
		--5100
		local _buff_cfg = BuffConfig.instance():getCfgWithId(5100);--麻痹
		self.overlay = 1;
		self.cfg = _buff_cfg;
		self.count = self.cfg.count;
		EventDispatcher.instance():dispatchEvent( "onBuffSwitch" ,  {buff=self,oldcfg=_oldcfg}   );--buff 改变了， 小麻痹，变成麻痹

		self.target:onNewBuffToBuffList(self)
	elseif self.overlay >= (self.cfg.overlay) and self.cfg.overlay_max_add ~= nil then--buff 转换
		--[[]]
		local _buff_cfg = BuffConfig.instance():getCfgWithId(self.cfg.overlay_max_add);
		self.overlay = 1;
		self.count = -1;
		self.target:removeBuffs();
		self.battleLogic:addCost(1)

		--EventDispatcher.instance():dispatchEvent( "onBuffSwitch" ,  {buff=self,oldcfg=_oldcfg}   );--buff 改变了， 小麻痹，变成麻痹
		
	end

	--overlay_max_add



end

function Buff:getName()
	-- body
	return self.cfg.name;
end

function Buff:getOverLay( )
	-- body

	return self.overlay;
end

function Buff:getVal()
	-- body
	if self.cfg.val_src == nil or self.cfg.val_src == "" then
		-- body
		return self.cfg.val;
	end

	local val = self.cfg.val;
	local key = ""
	local _val = nil
	if string.find(self.cfg.val_src , "|") == nil then
		key = self.cfg.val_src
	else
		local src_arr = string.split( self.cfg.val_src , '|' )
		key = src_arr[1];
		_val = src_arr[2];
	end
	if key == "TObjCount" then
		--_val* getTerrainsWithID
		local tiles = self.battleLogic:getTerrainsWithID(tonumber(_val));
		val = val*#tiles;
		return val;
	end

	if key == "SkillVal1" then
		if self.skill_card == nil then
			return 1;
		else
			local val1 = self.skill_card.val1 or 100;
			return (val1/100.0)
		end
	end

	if key == "SelfBuffIDOverlayCnt" then
		if self.target == nil then
			return 0;
		end
		local buff = self.target:getBuffWithID(tonumber(_val))
		if buff == nil then
			return 0;
		end

		local _v = buff.overlay*val;

		return _v;

	end

	if key == "AllBuffIDCnt" then
		--[[local buff = self.target:getBuffWithID(tonumber(_val))
		if buff == nil then
			return 0;
		end]]
		local count = self.battleLogic:getBuffCountWithID(tonumber(_val))
		return count*self.cfg.val;
	end

	if key == "SummonCnt" then
		local count = self.target:getSummonCount()
		return count*self.cfg.val;
	end

	if key == "TarCount" then
		local _count = 0;
		for k,_tgt in pairs(self.tgts) do
			if _tgt.current ~= nil and _tgt.current.hero_id ~= self.target.hero_id then
				_count = _count + 1;
			end
		end
		return _count;
	end

	if key == "A8EnemyCount" then
		--target

		local tmp = self.target:getA8Enemys();

		return (#tmp)*tonumber(val);
	end

	if key == "SkillCastCount" then
		return self.target:getSkillCastCount(tonumber(_val))*tonumber(val);
	end

	if key == "RmBuffCnt" then
		return self.target:getSuccessRemoveBuffCount()*tonumber(val);
	end

	--移動增加傷害
	if key == "MoveDistance" then
		return self.target.moving_step*tonumber(val);
	end

	if key == "EmyMoreCnt" then
		local enemy_more_count = self.target:getEnemyMoreCount();
		if enemy_more_count > 0 then
			return val*enemy_more_count
		else
			return 0;
		end
	end

	if key == "SelfCardLeft" then
		local num = 0
		for k,v in pairs(self.battleLogic.skill_cards) do
			if self.target ~= nil and v.hero_id == self.target.hero_id then
				num = num + 1
			end
		end
		return num;
	end

	--制衡弃牌数
	if key == "ZhihengCardCount" then
		return self.battleLogic.zhiheng_count*self.cfg.val
	end

	return val;
end

function Buff:getCount(  )
	return self.count;
end

--获取buff 类型
function Buff:getEffectType( )
	
	return self.cfg.type;

end

function Buff:cacheTargetPosition()
	self.cache_pos = { x = self.target.x , y = self.target.y }
end

function Buff:onRoundEnd( )--当回合结束的时候调用
	-- body
	--print("Buff:onRoundEnd");
	if self.cfg.buff_show_type == "round" and  self.cfg.count_ti == "RoundEnd"then --回合结束的时候
		self.count = self.count - 1;
	end
	
end

function Buff:onRoundStart( )--当回合开始的时候调用
	-- body
	--print("Buff:onRoundEnd");
	if self.cfg.buff_show_type == "round" and  self.cfg.count_ti == "RoundStart"then --回合结束的时候
		self.count = self.count - 1;
	end

	self:cacheTargetPosition()--保存位置
	--onRoundStart RoundEndBackToPos
end

function Buff:onNextPA( )
	if self.cfg.count_ti == "NextPA"then  
		self.count = self.count - 1;
	end
end

function Buff:onAnyNextSkill( )
	if self.cfg.count_ti == "AnyNextSkill"then  
		self.count = self.count - 1;
	end
end

function Buff:onNextDmgSkill( )
	if self.cfg.count_ti == "NextDmgSkill"then --回合结束的时候
		self.count = self.count - 1;
	end
end

function Buff:onNextAtk( )
	if self.cfg.count_ti == "NextAtk"then --回合结束的时候
		self.count = self.count - 1;
	end
end

function Buff:onNextTakeDmg()
	-- body

	if self.cfg.count_ti == "NextTakeDmg"then --回合结束的时候
		self.count = self.count - 1;
	end
end

function Buff:onNextSkill(skill_card)
	-- body
	if self.cfg.count_ti == "NextSkill"then --技能结束的时候
		self.count = self.count - 1;
	elseif self.cfg.count_ti == "NextMySkill" and skill_card ~= nil then --技能结束的时候
		if skill_card.isUT ~= true and skill_card.isCom ~= true then
			self.count = self.count - 1;
		end
	end
end

--AfterAllyDeadSelfAddBuff

function Buff:checkCondition( condval ,  pms)
	--local condval = self.cfg[key]; [T0HasBuff|Xiaoma]

	if condval == nil or condval == "" then
		return true;
	else
		
		local conds = string.sub(condval, 2, -2)

		local cond_arr = {}
		if string.find(conds, "|") == nil then

	        cond_arr[conds] = 1;
	    else
	        local arr = string.split( conds, "|" );
			cond_arr[arr[1]] = arr[2];
			if #arr == 3 then
				cond_arr[arr[1]] = arr[2].."___"..arr[3];
			end
	    end

	    for cond_k,cond_v in pairs(cond_arr) do
	    	
	    	if cond_k == "AttackerJob" then
	    		if pms.releaser ~= nil and pms.releaser.job == tonumber(cond_v) then--条件判断
	    			--print("cond_k  return true"   );
	    			return true;
				end
			elseif cond_k == "BeAtkTgtStandAtTag" then
				if pms.tar ~= nil and pms.tar.batkTgt ~= nil then

				end
	    	elseif cond_k == "T0HasBuff" then --是不是有目标
				if pms.target ~= nil then
					local buffs = pms.target.buffs;
					for tbk,tbuff in pairs(buffs) do
						
						if tbuff.cfg.type == cond_v then
							return true;
						end
	
					end
				end

			elseif cond_k == "ATKTGTHasBuff" then--攻击目标是否有buff
				if pms.target ~= nil then
					for tbk,tbuff in pairs(pms.target.buffs) do
						if tbuff.cfg.id == tonumber( cond_v) then
							return true;
						end
					end
				end
				return false
			elseif cond_k == "LHTHasBuffType" then
				if self.target.last_hurt ~= nil then
					if self.target.last_hurt:haveBuffWithType(cond_v) then
						return true
					end
					return false;
				end
				return false;
			elseif cond_k == "T0HasBuffType" then
				if pms.target ~= nil then
					for tbk,tbuff in pairs(pms.target.buffs) do
						if tbuff.cfg.type == ( cond_v) then
							return true;
						end
					end
				end
				return false
			elseif cond_k == "LAKHasBuffID" then
				--last_attacker
				local lat = self.target.last_attacker;
				if lat == nil then
					return false
				end
				
				local bf = lat:getBuffWithID(tonumber(cond_v));
				if bf == nil then
					return false
				end
				return true;
			elseif cond_k == "LATHasBuffID" then
				
				local lat = self.target.last_attack_target;
				if lat == nil then
					return false
				end
				
				local bf = lat:getBuffWithID(tonumber(cond_v));
				if bf == nil then
					return false
				end
				return true;
			elseif cond_k == "HasTar" then
				for k,_tgt in pairs(self.tgts) do
					if _tgt.current ~= nil and _tgt.current.hero_id ~= self.target.hero_id then
						return true;
					end
				end

				return false;

	    	elseif cond_k == "BackT0" then --是不是在目标后面

	    		if not self.releaser.isEnemy then
	    			if self.releaser.x == pms.target.x + 1 then
	    				return true;
	    			end
	    		else

	    			if self.releaser.x == pms.target.x - 1 then
	    				return true;
	    			end
	    		end
			elseif cond_k == "BackATKTGT" then
				if pms.target ~= nil then
					if not self.target.isEnemy then
						if self.target.x == pms.target.x + 1 then
							return true;
						end
					else

						if self.target.x == pms.target.x - 1 then
							return true;
						end
					end
				end
				return false
			elseif cond_k == "SideATKTGT" then
				if self.target.x == pms.target.x then
					if self.target.y == pms.target.y + 1 or self.target.y == pms.target.y - 1 then
						return true;
					end
				end
				return false;
			elseif cond_k == "TarHasBuffID" then
				if pms.tar ~= nil and pms.tar:getBuffWithID(tonumber(cond_v)) ~= nil then
					return true;
				end 
			elseif cond_k == "TarHasBuffType" then
				if pms.tar ~= nil and pms.tar:getBuffWithType((cond_v)) ~= nil then
					return true;
				end  
				return false;
			-- HP 小于多少
			elseif cond_k == "T0HPBelow" then
				local pct = pms.target:getHPPercent()
				if pct < tonumber(cond_v) then
					return true;
				end
			elseif cond_k == "LATHPBelow" then
				local lat = self.target.last_attack_target;
				if lat == nil then
					return false
				end
				local pct = lat:getHPPercent()
				if pct < tonumber(cond_v) then
					return true
				end
				return false;
				
			elseif cond_k == "T0StandAt" then
				local ctile = pms.target:getMyTile();
				if ctile.terrain ~= nil and ctile.terrain.tcfg.id == tonumber(cond_v) then
					return true;
				end
			elseif cond_k == "T0HasBuffID" then
				--pms.target: BeforeAttackSelfAddBuff
				if pms.target == nil then
					return false;
				end
				if pms.target:getBuffWithID(tonumber(cond_v)) ~= nil then
					return true
				end
			elseif cond_k == "SelfHPMore" then
				if pms.releaser ~= nil and pms.releaser:getHPPercent() >= tonumber(cond_v) then
					return true
				end
			elseif cond_k == "SelfHasBuffID" then
				if pms.releaser ~= nil and pms.releaser:getBuffWithID(tonumber(cond_v)) ~= nil then
					return true
				end
			elseif cond_k == "SelHaveSkill" then
				if pms.releaser ~= nil then
					return pms.releaser:haveSkillWithId(tonumber(cond_v))
				end
			elseif cond_k == "SelfBuffIDOverlayCntGT" then
				if pms.releaser ~= nil then
					--cond_arr[arr[1]] = arr[2].."___"..arr[3];
					local val_arr = string.split(cond_v,"___")
					local bf = pms.releaser:getBuffWithID(tonumber(val_arr[1]));
					if bf ~= nil and bf.overlay > tonumber(val_arr[2]) then
						return true;
					end
				end
			elseif cond_k == "SelfHPBelow" then
				--[SelfHPBelow|50]
				--getHPPercent
				local self_target = self.target;
				local pct = self_target:getHPPercent()
				if pct < tonumber(cond_v) then
					return true;
				end

				return false;
			elseif cond_k == "SelfStandAt" then
				local self_target = self.target;
				local mtile = self_target:getMyTile();
				return mtile:isAnyTileObj(tonumber(cond_v));
			elseif cond_k == "AttackerFace3" then
				
				local self_target = self.target;
				local attacker = pms.attacker;
				if attacker ~= nil then

					local isRight = self_target:isTargetRight(attacker.x);
					local dis = math.abs( self_target.x - attacker.x )
					if isRight and dis == 1 then
						return true;
					end
					
				end
			elseif cond_k == "NearAlly" then
				local heros = self.battleLogic.heros;
				for hrk,hr in pairs(heros) do
					if hr.hero_id ~= self.target.hero_id and hr.isEnemy == self.target.isEnemy and ( math.abs( self.target.x - hr.x ) <= 1 and math.abs( self.target.y - hr.y ) <= 1 ) then
						return true;
					end
				end
				return false;
			--NoMoveLastTurn
			elseif cond_k == "NoMoveLastTurn" then
				if self.target.NoMoveLastTurn then
					return true;
				end
				return false;
			elseif cond_k == "NoPALastTurn" then
				if self.target.NoPALastTurn then
					return true;
				end
				return false;
			elseif cond_k == "TObjMore" then
				--|12|5 ___
				local val_arr = string.split(cond_v,"___")
				local tiles = self.target.tileManager.tiles;
				local num = 0;
				for k,tile in pairs(tiles) do
					if tile.terrain ~= nil and tile.terrain.tcfg.id == tonumber(val_arr[1]) then
						num = num + 1;
					end
				end
				if num >= tonumber(val_arr[2]) then
					return true;
				end
				return false;
				
				--local tileManager = self.target.tileManager
			elseif cond_k == "TarStandAt" then
				local _tile = self.target:getMyTile();
				if _tile.cfg_id == tonumber(cond_v) then
					return true;
				end

			elseif cond_k == "AllyMore" or cond_k == "EnemyMore" then
				local ally_count = 0;
				local enemy_count = 0;
				for k,hero in pairs(self.battleLogic.heros) do
					if hero.isEnemy == self.target.isEnemy then
						ally_count = ally_count + 1;
					else
						enemy_count = enemy_count + 1;
					end
				end
				if cond_k == "AllyMore" then
					return ally_count > enemy_count;
				else
					return ally_count < enemy_count;
				end
				
			end

	    end

		return false
	end
end

function Buff:debugNewCondition()
	if self.battleLogic.print_targets ~= nil then
		if self.battleLogic.buff_target == nil then
			--buff_target
			self.battleLogic.print_targets("不支持新目标");
		else

			for k,v in pairs(self.battleLogic.buff_target) do
				if v ~= nil and v.x ~= nil and v.y ~= nil then
					self.battleLogic.print_targets( self.cfg.type..":"..k..":"..v.x.."_"..v.y);	
				end
				
			end
			self.battleLogic.print_targets(self.cfg.type..":".."bufftar"..":"..self.target.x.."_"..self.target.y);
		end
	end
end

function Buff:checkNewCondition(tgt_key , tgt_val)
	-- body
	--print_targets
	--[[if self.battleLogic.print_targets ~= nil then
		if self.battleLogic.buff_target == nil then
			--buff_target
			self.battleLogic.print_targets("不支持新目标");
		else
			for k,v in pairs(self.battleLogic.buff_target) do
				self.battleLogic.print_targets(k..":"..v.x.."_"..v.y);
			end
			self.battleLogic.print_targets("bufftar"..":"..self.target.x.."_"..self.target.y);
		end
	end]]
	if self.battleLogic.buff_target == nil then
		return false;
	end
	local tgt = self:getNewCondTgt(tgt_key);
	--[[
	if tgt_key == "mself" then
		tgt = self.battleLogic.buff_target.mself;
	elseif tgt_key == "tar" then 
		tgt = self.battleLogic.buff_target.tar;
	elseif tgt_key == "bufftar" then
		tgt = self.target;
	elseif tgt_key == "mhero" then
		tgt = self.battleLogic.buff_target.mhero;
	elseif tgt_key == "mtile" then
		tgt = self.battleLogic.buff_target.mtile
	end]]

	if tgt == nil then
		return false
	end

	local cond_arr = {}
	if string.find(tgt_val, "|") == nil then

		cond_arr[tgt_val] = 1;
	else
		cond_arr = string.split( tgt_val, "|" );
	end

	if cond_arr[1] == "HasBuffId" then
		local bf = tgt:getBuffWithID(tonumber(cond_arr[2]))
		return bf ~= nil;
	elseif cond_arr[1] == "HasBuffType" then
		local bf = tgt:getBuffWithType( (cond_arr[2]))
		return bf ~= nil;
	elseif cond_arr[1] == "HasBuffTag" then
		local _hbf = tgt:haveBuffWithTagStr( (cond_arr[2]))
		return _hbf ;
	elseif cond_arr[1] == "StandAtTag" then
		local tile = tgt:getMyTile();
		return tile:isTag(cond_arr[2])
	elseif cond_arr[1] == "Job" then
		--204
		return tgt.job == tonumber(cond_arr[2]);
		
	elseif cond_arr[1] == "HpMore" then
		local tgttar = self:getNewCondTgt(cond_arr[2]);
		if tgttar ~= nil then
			if tgt:getHPPercent() > tgttar:getHPPercent() then
				return true;
			end
			return false;
		end
	elseif cond_arr[1] == "EleIs" then
		local ele = tonumber(cond_arr[2])
		return tgt:getEle() == ele
	elseif cond_arr[1] == "HpMorePct" then

		local pct = tonumber(cond_arr[2])
		if tgt:getHPPercent() > pct then
			return true;
		end
		return false
	elseif cond_arr[1] == "HPBelow" then

		local pct = tonumber(cond_arr[2])
		if tgt:getHPPercent() < pct then
			return true;
		end
		return false
	elseif cond_arr[1] == "HeroCardLeftBelow" then
		local left_num = tonumber(cond_arr[2])
		local my_num = tgt:getCurrentCardNum()
		if my_num < left_num then
			return true
		end
		return false
	elseif cond_arr[1] == "HeroCardLeftMore" then
		local left_num = tonumber(cond_arr[2])
		local my_num = tgt:getCurrentCardNum()
		if my_num > left_num then
			return true
		end
		return false
	elseif cond_arr[1] == "MPLeftBelow" then
		local dis_num = tonumber(cond_arr[2])
		--self.battleLogic.cost
		return self.battleLogic.cost < dis_num;
	elseif cond_arr[1] == "SideATKTGT" then

		local tgttar = self:getNewCondTgt(cond_arr[2]);
		if tgttar == nil then
			return false;
		end

		if tgt.x == tgttar.x then
			if tgt.y == tgttar.y + 1 or tgt.y == tgttar.y - 1 then
				return true;
			end
		end


		return false;
	elseif cond_arr[1] == "TileObjBelow" or cond_arr[1] == "TileObjMore" then

		local num = tonumber(cond_arr[3])

		local havecount = self.target.tileManager:getTagTilesCount(cond_arr[2])
		if cond_arr[1] == "TileObjBelow" then
			if havecount < num then
				return true
			end
		else
			if havecount > num then
				return true
			end
		end
		
		return false
		--getTagTilesCount
	elseif cond_arr[1] == "MySummonBelow" or cond_arr[1] == "MySummonMore" then

		local num = tonumber(cond_arr[3])
		local range_num = tonumber(cond_arr[2])

		local cfgs = RangeConfig.instance():getRangeWithId(tgt.isEnemy, range_num)

		--isMySummonChild
		local mynum = 0
		for k,cfgv in pairs(cfgs) do
			local tx = tgt.x + cfgv.x;
			local ty = tgt.y + cfgv.y;

			local tt = self.target.tileManager:getTile(tx,ty);

			if tt ~= nil and tt.current ~= nil then
				--table.insert( enemys,tt.current )
				if tgt:isMySummonChild(tt.current) then
					mynum = mynum + 1
				end
			end
		end
		if cond_arr[1] == "MySummonBelow" then
			
			if mynum < num then
				return true
			end
		else
			
			if mynum > num then
				return true
			end
		end
		--RangeConfig
	elseif cond_arr[1] == "TarBuffTag" then
		--TarBuffTag|BUFFTag|数量
		local _tag = cond_arr[2]
		local num = tonumber(cond_arr[3])

		local mybuffs = tgt:getBuffsWithTag(_tag)

		if #mybuffs < num then
			return true
		end

	elseif cond_arr[1] == "Leader" then
		--TarBuffTag|BUFFTag|数量
		if cond_arr[2] == "True" then
			return tgt:isLeader()
		else
			return not tgt:isLeader()
		end
		

	elseif cond_arr[1] == "Back" then
		local tgttar = self:getNewCondTgt(cond_arr[2]);
		if not tgt.isEnemy then
			if tgt.x == tgttar.x + 1 then
				return true;
			end
		else

			if tgt.x == tgttar.x - 1 then
				return true;
			end
		end
	elseif cond_arr[1] == "BuffTagCnt" then
		local tgtbuffs = tgt:getBuffsWithTagStr(cond_arr[3]);
		local num = tonumber(cond_arr[4]);
		local tmp = cond_arr[2]
		if tmp == "LT" then
			return #tgtbuffs < num
		elseif tmp == "MT" then
			return #tgtbuffs > num
		elseif tmp == "EQ" then
			return #tgtbuffs == num
		end
		return false
	elseif cond_arr[1] == "TarBuffTagBelow" then
		--bufftar

		--local tgtbuffs = tgt:getBuffsWithTagStr(cond_arr[3]);

	elseif cond_arr[1] == "HeroId" then

		return tonumber(tgt.cfg_id) == tonumber(cond_arr[2])

	elseif cond_arr[1] == "AOEHitTarCntBelow" then
		local num = tonumber(cond_arr[2]);
		local _numtgt = 0
		if tgt ~= nil  then

			for i=1,#tgt do
				local ntgt = tgt[i]
				if ntgt.current ~= nil and ntgt.current.isEnemy ~= self.target.isEnemy then
					_numtgt = _numtgt + 1
				end
			end

			--范围技能击中目标数量小于
			return _numtgt < num
		end
		
	elseif cond_arr[1] == "AOEHitTarCntBelowIgnoreTeam" then
		local num = tonumber(cond_arr[2]);
		local _numtgt = 0
		if tgt ~= nil  then

			for i=1,#tgt do
				local ntgt = tgt[i]
				if ntgt.current ~= nil then
					_numtgt = _numtgt + 1
				end
			end

			--范围技能击中目标数量小于
			return _numtgt < num
		end
	elseif cond_arr[1] == "AOEHitTarCntBelow" then
		local num = tonumber(cond_arr[2]);
		local _numtgt = 0
		if tgt ~= nil  then

			for i=1,#tgt do
				local ntgt = tgt[i]
				if ntgt.current ~= nil and ntgt.current.isEnemy ~= self.target.isEnemy then
					_numtgt = _numtgt + 1
				end
			end

			--范围技能击中目标数量小于
			return _numtgt < num
		end
	--[[elseif cond_arr[1] == "AOEHitTarCntBelow" then
		local num = tonumber(cond_arr[2]);
		local _numtgt = 0
		if self.tgts ~= nil  then

			for i=1,#self.tgts do
				local ntgt = self.tgts[i]
				if ntgt.current ~= nil and ntgt.current.isEnemy ~= self.target.isEnemy then
					_numtgt = _numtgt + 1
				end
			end

			--范围技能击中目标数量小于
			return _numtgt < num
		end
		--
		]]
	end
	return false; 
end

function Buff:getNewCondTgt(tgt_key  )
	if tgt_key == "mself" then
		return self.battleLogic.buff_target.mself;
	elseif tgt_key == "tar" then 
		return self.battleLogic.buff_target.tar;
	elseif tgt_key == "bufftar" then
		return self.target;
	elseif tgt_key == "mhero" then
		return self.battleLogic.buff_target.mhero;
	elseif tgt_key == "mtile" then
		return self.battleLogic.buff_target.mtile
	elseif tgt_key == "attacker" then
		return self.battleLogic.buff_target.attacker;
	elseif tgt_key == "rlser" then
		return self.battleLogic.buff_target.rlser;
	elseif tgt_key == "enemy" then
		return self.battleLogic.buff_target.enemy;
	elseif tgt_key == "heroA" then
		return self.battleLogic.buff_target.heroA;
	elseif tgt_key == "heroB" then
		return self.battleLogic.buff_target.heroB;
	elseif tgt_key == "skiltgts" then
		return self.battleLogic.buff_target.skiltgts;
	elseif tgt_key == "totgt" then
		if self.passive_tars ~= nil then
			return self.passive_tars.totgt
		end
	elseif tgt_key == "passive_tar" then
		if self.passive_tars ~= nil then
			return self.passive_tars.tar
		end
	end
	return nil;
end

function Buff:isConditionSatisfy( pms )
	
	self:debugNewCondition()

	if self.cfg.derive_cond_tgt ~= "" and self.cfg.derive_cond_val ~= "" then
		-- body
		self.passive_tars = pms
		return self:checkNewCondition(self.cfg.derive_cond_tgt,self.cfg.derive_cond_val);
	end


	return self:checkCondition(self.cfg.derive_cond ,pms);


end

function Buff:isReleaseConditionSatisfy( pms )
	-- body
	--[[]]
	--UnityEngine.Debug.Log( "isReleaseConditionSatisfy");
	
	self:debugNewCondition()
	
	if self.cfg.cond_tgt ~= "" and self.cfg.cond_val ~= "" then
		-- body
		return self:checkNewCondition(self.cfg.cond_tgt,self.cfg.cond_val);
	end

	return self:checkCondition(self.cfg.cond ,pms);
end



return Buff;
local TileView = {}

TileView.__index = TileView;

local LuaResManager = require("Utils.LuaResManager");

local GameManager = import "Common.GameManager"


function TileView:New(tileLogic,tile_root,isBigMap)
	-- body
	local self = {}; 
    setmetatable(self, TileView); 

    self.tileLogic = tileLogic;
    self.x = self.tileLogic.x;
    self.y = self.tileLogic.y;
    self.tileManager = tileLogic.tileManager;
	self.tileLogic.view = self;
	self.isBigMap = isBigMap;
	
    self.tile_type = 0;--0:啥都没有，1:移动，2:攻击，3:敌人，4:技能选择范围，5:技能作用范围
	self.BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    --地形字典
    self.terrainDic={};
	self.light_house_dic = {}
    LuaResManager:loadRes( "battle_tile" , "TilePrefab" , function ( _prefab ) 
		--self.BHInfo = _prefab;


		local _go = newObject(_prefab);

		_go.transform:SetParent(tile_root)
		_go.transform.localScale = Vector3(0.88,0.88,1)
		self.scaleNum = 1
		if self.isBigMap then
			_go.transform.localScale = Vector3(1.1,1.1,1)
			self.scaleNum = 1.1/0.8
			_go.layer = 0;

		end
		_go.name="tile:"..self.x.."_"..self.y;
		self.gameObject = _go;
		self.transform= self.gameObject.transform;
		self.spriterender = self.gameObject:GetComponent("SpriteRenderer");
		if self.isBigMap then
			local minOrder = 14 - self.tileManager.gridy
			self.spriterender.sortingOrder = minOrder
		end

	end)


    -- if self.tileLogic.obs ~= nil then--有障碍物

    -- 	LuaResManager:loadRes( "obstacle", "buff_zhangai", function ( _prefab ) 
	-- 	--self.BHInfo = _prefab;

	-- 		self.BattleScene = GameManager.instance():getInstanceByKey("BattleScene")


	-- 		local _go = newObject(_prefab);
	-- 		_go.transform:SetParent( self.BattleScene.FxRoot )
	-- 		_go.transform.localScale    = Vector3(0.6,0.6,1)
	-- 		_go.transform.localPosition = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
	-- 		--_go.name="tile:"..self.x.."_"..self.y;
	-- 		self.obs = _go;

	-- 		--self.spriterender = self.gameObject:GetComponent("SpriteRenderer");


	-- 	end)

    -- end


    self:initPosition();


    return self;
end

--set obs
function TileView:setObs( )
	-- body
	if self.tileLogic.obs ~= nil then--有障碍物


		local buffName="zhangai";
		if self.tileLogic.obs==40 then
			buffName="zhangai2";

			LuaResManager:loadBuffRes(
				buffName,
				function(_prefab)
					local _go = newObject(_prefab);
					
					_go.transform:SetParent(self.BattleScene.FxRoot)
					_go.transform.localScale = Vector3(1,1,1)
					_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )

					if self.BattleScene.isBigMap then
						_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
						setLayer(_go, 0, true)
					end

					self.obs = _go;
				end
			)
		else
			LuaResManager:loadBuffRes(
				buffName,
				function(_prefab)
					local _go = newObject(_prefab);
					
					_go.transform:SetParent(self.BattleScene.FxRoot)
					_go.transform.localScale = Vector3(1,1,1)
					-- _go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )


					local t =self.tileManager:getTile(self.tileLogic.x, self.tileLogic.y).view;
					_go.transform.position = t.gameObject.transform.position;
					--_go.name="tile:"..self.x.."_"..self.y;

					if self.BattleScene.isBigMap then
						_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
						setLayer(_go, 0, true)
					end
					self.obs = _go;
				end
			)
		end


    end
end


--移除障碍物
function TileView:removeObs( )
	-- body
	if self.obs ~= nil then
		destroy(self.obs);
		self.obs = nil;
	end
end

function TileView:initJufeng()
	
end

function TileView:initPosition()
	local v2 = self.tileManager:getPosWithXY( self.x , self.y )
	self.gameObject.transform.localPosition = Vector3(v2.x,v2.y,v2.z);

end


function TileView:onNewPrewarning( )
	-- body
	if self.tileLogic.pre_warning ~= nil then --预警
		local tcfg=self.tileLogic.pre_warning.tcfg;

		LuaResManager:loadBuffRes(
            tcfg.prefab,
            function(_prefab)
                local _go = newObject(_prefab);
				
                _go.transform:SetParent(self.BattleScene.FxRoot)
				_go.transform.localScale = Vector3(1,1,1)
				
				if _go.layer==9 then
					_go.transform.position =self.transform.position;
				else
					_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
				end

				if self.BattleScene.isBigMap then
					_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
					setLayer(_go, 0, true)
				end
                
                self.pre_warning = _go;
            end
        )    
	end
end
--TODO 动画播放
function TileView:playPrewarningAnim(onhurt,onend )
	-- body
	local g2 = nil
	local g = self.pre_warning
	if g then
		local fx = g.gameObject:GetComponent("BuffFx")
		if fx ~= nil then
			self:getBuff(fx.DisableEffect, g)
			self:getBuff(fx.DisableEffect2, g)
		end
	end
	
    --携程
    coroutine.start(
        function()
            coroutine.wait(1)
            onhurt()
			coroutine.wait(1)
			onend()
        end, self.transform
    )


end

function TileView:getBuff(path,g)
	if path ~= nil and path ~= "" then
		LuaResManager:loadBuffRes(path, function(_prefab)
			if _prefab then
				local g2 = newObject(_prefab)
				local battleScene = GameManager.instance():getInstanceByKey("BattleScene")
				g2.transform:SetParent(battleScene.FxRoot)
				self:setBuffPosition(g, g2)
			end
		end)
	end
end

function TileView:setBuffPosition(g,g2)
	local battleScene = GameManager.instance():getInstanceByKey("BattleScene")
	if g2.layer == g.layer then
		g2.transform.position = g.transform.position
	-- g2.layer == enumnum of "BattleBG"
	elseif g2.layer == 9 then
		local pos = battleScene.UICam:WorldToScreenPoint(g.transform.position)
		local pos2 = battleScene.BGCam:ScreenToWorldPoint(pos)
		local pos3 = Vector3(pos2.x, pos2.y, pos2.y)
		g2.transform.position = pos3
	else
		local pos = battleScene.BGCam:WorldToScreenPoint(g.transform.position)
		local pos2 = battleScene.UICam:ScreenToWorldPoint(pos)
		local pos3 = Vector3(pos2.x, pos2.y, pos2.y)
		g2.transform.position = pos3
	end

	local fx2 = g2:GetComponent("BuffFx")
	if fx2 and fx2.AutoDestroy >= 0 then
		self:delayDestroy(g2, fx2.AutoDestroy)
	else
		destroy(g2)
	end
end

function TileView:delayDestroy(g, time)
	coroutine.start(function()
		coroutine.wait(time)
		if g then
			destroy(g)
		end
	end, self.transform)
end


function TileView:removePrewarning()
	-- body

	if self.pre_warning ~= nil then
		destroy( self.pre_warning );
	end

end

function TileView:showRoundTerrain( )
	if self.tileLogic.round_terrain ~= nil then --地形

		local tcfg=self.tileLogic.round_terrain.tcfg;

		LuaResManager:loadBuffRes(
			tcfg.prefab,
			function(_prefab)
				local _go = newObject(_prefab);
				
				_go.transform:SetParent(self.BattleScene.TileRoot)
				_go.transform.localScale = Vector3(1,1,1)
				
				if _go.layer==9 then
					_go.transform.position =self.transform.position;
				else
					_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
				end

				if self.BattleScene.isBigMap then
					_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
					setLayer(_go, 0, true)
				end
				
				self.round_terrain = _go;
			end
		)
	end
end

function TileView:onNewTerrain( )
	
	if self.tileLogic.terrain ~= nil then --地形

		if self.tileLogic:isYueshu() then

			
		else


			local tcfg=self.tileLogic.terrain.tcfg;

			LuaResManager:loadBuffRes(
				tcfg.prefab,
				function(_prefab)
					local _go = newObject(_prefab);
					
					_go.transform:SetParent(self.BattleScene.TileRoot)
					_go.transform.localScale = Vector3(1,1,1)
					
					if _go.layer==9 then
						_go.transform.position =self.transform.position;
					else
						_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
					end

					if self.BattleScene.isBigMap then
						_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
						setLayer(_go, 0, true)
					end
					
					self.terrain = _go;
				end
			)
		end

	end
end

--显示灯塔
function TileView:showLightHouse()
	if self.light_house == nil then
			
		local tcfg = self.tileLogic.light_cfg.tcfg;
		if not string.IsNullOrEmpty(tcfg.prefab) then
					
			LuaResManager:loadBuffRes(
					tcfg.prefab,
					function(_prefab)
						local _go = newObject(_prefab);
						
						_go.transform:SetParent(self.BattleScene.TileRoot)
						_go.transform.localScale = Vector3(1,1,1)
						
						if _go.layer==9 then
							_go.transform.position =self.transform.position;
						else
							_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
						end

						if self.BattleScene.isBigMap then
							_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
							setLayer(_go, 0, true)
						end
						
						self.light_house = _go;
					end
				)    
		end
	end

end

function TileView:showMissPoint()
	--胜利点
	if self.misspoint == nil then
		local tcfg=self.tileLogic.miss_point.tcfg;
		if not string.IsNullOrEmpty(tcfg.prefab) then
				
			LuaResManager:loadBuffRes(
					tcfg.prefab,
					function(_prefab)
						local _go = newObject(_prefab);
						
						_go.transform:SetParent(self.BattleScene.TileRoot)
						_go.transform.localScale = Vector3(1,1,1)
						
						if _go.layer==9 then
							_go.transform.position =self.transform.position;
						else
							_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
						end

						if self.BattleScene.isBigMap then
							_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
							setLayer(_go, 0, true)
						end
						
						self.misspoint = _go;
					end
				)    
		end
	end
end

function TileView:removeTerrain()
	-- body

	if self.terrain ~= nil then
		destroy( self.terrain );
		self.terrain = nil;
	end

end

function TileView:updateBlockHole( )
	
	if self.black_hole ~= nil then
		destroy(self.black_hole);
	end
	if self.tileLogic.black_hole ~= nil then
		LuaResManager:loadBuffRes(
            self.tileLogic.black_hole.tcfg.prefab,
            function(_prefab)
                local _go = newObject(_prefab);
				
                _go.transform:SetParent(self.transform)
                _go.transform.localScale = Vector3(1,1,1)
				--_go.name="tile:"..self.x.."_"..self.y;
				if _go.layer == 9 then
					_go.transform.position =self.transform.position;
				else
					_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
				end

				if self.BattleScene.isBigMap then
					_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
					setLayer(_go, 0, true)
				end
				self.black_hole = _go;
            end
		)    
	end

end


function TileView:initBlockTile()
	--isBlockTile
	if self.isBlockTileObj ~= nil then
		destroy(self.isBlockTileObj);
	end
	if self.tileLogic.isBlockTile == nil then
		return
	end

	LuaResManager:loadBuffRes(
		"block2",
		function(_prefab)
			if _prefab then
				local _go = newObject(_prefab);

				_go.transform:SetParent(self.transform)
				_go.transform.localScale = Vector3(0.82,0.82,0.82)
				_go.transform.localPosition = Vector3(0,0,0)
				
				
				self.isBlockTileObj = _go

				
				--_go.transform:SetParent(self.BattleScene.FxRoot)
			else
				
			end
		end)
	
	

end



function TileView:updateTpTile( )
	if self.tptile ~= nil then
		destroy(self.tptile);
	end

	if self.tileLogic.tpTile ~= nil then
		
		LuaResManager:loadBuffRes(
            self.tileLogic.tpTile.tcfg.prefab,
            function(_prefab)
                local _go = newObject(_prefab);
				
                _go.transform:SetParent(self.transform)
                _go.transform.localScale = Vector3(1,1,1)
				--_go.name="tile:"..self.x.."_"..self.y;
				if _go.layer == 9 then
					_go.transform.position =self.transform.position;
				else
					_go.transform.position = self.tileManager:getUnitPosWithXY( self.tileLogic.x, self.tileLogic.y )
				end

				if self.BattleScene.isBigMap then
					_go.transform.localScale = Vector3(self.scaleNum, self.scaleNum, 1)
					setLayer(_go, 0, true)
				end

				if self.tileLogic.tpTile.tcfg.rotation ~= nil then

					
					LuaResManager:loadBuffRes(
						"xuanzhuan",
						function (prefab_val2)
							local val_go = newObject(prefab_val2);
							val_go.transform:SetParent(_go.transform)
							val_go.transform.localScale = Vector3(1,1,1)
							val_go.transform.localPosition = Vector3(0,0,0)
							local rotation = 0
							if self.tileLogic.tpTile.tcfg.rotation == 2 then
								rotation = 180
							end
							val_go.transform.localRotation = Quaternion(0, rotation, 0, 0)

						end
					)
					
				end

				self.tptile = _go;
            end
		)    

	end

end

function TileView:playBoomEffect()

end

function TileView:addWarningGO()
	local warning_go = nil
	LuaResManager:loadBuffRes(
		"tile_warning",
		function(_prefab)
			if _prefab then
				local _go = newObject(_prefab);

				_go.transform:SetParent(self.transform)
				_go.transform.localScale = Vector3(0.82,0.82,0.82)
				_go.transform.localPosition = Vector3(0,0,0)
				
				_go:SetActive(false)
				warning_go = _go
				self.fix_warning_go = warning_go
			else
				
			end
		end)
	return warning_go
end

--增加灯塔的显示
function TileView:addLightHouse(light_house_val)
	local key = "LH_"..light_house_val
	if self.light_house_dic[key] == nil then
		LuaResManager:loadBuffRes(
            "bufftower_"..light_house_val,
			function(_prefab)
				if _prefab then
					local _go = newObject(_prefab);

					_go.transform:SetParent(self.transform)
					_go.transform.localScale = Vector3(0.82,0.82,0.82)
					_go.transform.localPosition = Vector3(0,0,0)
					
					_go:SetActive(true)
					self.light_house_dic[key] = _go
				else
					
				end
			end)
	end
	--self.light_house_dic
end

--移除灯塔的显示
function TileView:removeLightHouse(light_house_val)
	local key = "LH_"..light_house_val
end

function TileView:updateYueshu( )
	if self.yueshu == nil and self.tileLogic:isYueshu() then
		--battle_tile_obs
		LuaResManager:loadBuffRes( self.tileLogic.terrain.tcfg.prefab, function ( _prefab ) 
			local _go = newObject(_prefab);
	 		_go.transform:SetParent( self.transform )
	 		_go.transform.localScale    = Vector3(1,1,1)
	 		_go.transform.localPosition = Vector3(0,0,0)
	 		self.yueshu = _go;
		end)
	end

	if self.yueshu ~= nil and not self.tileLogic:isYueshu() then
		destroy(self.yueshu);
		self.yueshu = nil;
	end

end

function TileView:hide()
	-- body
	self.tile_type=0;
	self.spriterender.color = Color(0,0,0,0.12);
	--self.gameObject:SetActive(false);

end






function TileView:whiteMe()
	-- body
	self.gameObject:SetActive(true);
	self.tile_type=1;
	-- self.spriterender.color = Util.BlueColor();
	self.spriterender.color = Color(0,0,0,0.12);
end

function TileView:redMe()
	-- body
	self.gameObject:SetActive(true);
	self.spriterender.color = Color(1,0.04,0,0.31);
	self.tile_type=2;
	--print("redMeredMeredMeredMeredMeredMeredMe");
end

function TileView:blueMe()
	-- body
	self.gameObject:SetActive(true);
	-- self.spriterender.color = Util.BlueColor();
	self.tile_type=3;
end

function TileView:lightBlueMe()
	-- body
	self.gameObject:SetActive(true);
	self.spriterender.color = Color(0,0.5,1,0.12);
	self.tile_type = 4;
end

function TileView:yellowMe( )
	-- body
	
	self.gameObject:SetActive(true);
	-- self.spriterender.color = Util.YellowColor();
	self.tile_type = 5;
end

function TileView:darkYellowMe()
	-- body
	self.gameObject:SetActive(true);
	self.tile_type=6;
	--print("redMeredMeredMeredMeredMeredMeredMe");
end

function TileView:deepBlueMe()
	self.gameObject:SetActive(true)
	self.spriterender.color = Color(0,0.04,1,0.31);
	self.tile_type = 7
end

function TileView:cyanMe( )
	self.gameObject:SetActive(true)
	self.tile_type = 10
end

function TileView:lightMe()
	
end

function TileView:getPosition()
	return self.gameObject.transform.position;
end

return TileView;
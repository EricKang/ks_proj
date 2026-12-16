local BattleHeroView = {
    HPOffsetY = Vector3(0,1.5,0),
    energyPerNow = 0,
    isBig = false
}

BattleHeroView.__index = BattleHeroView
local EventDispatcher = import "....Common.EventDispatcher"
local LuaResManager = require("Utils.LuaResManager")

local SkillThroughArrow = import(".Skills.SkillThroughArrow")
local SkillFireCharge = import(".Skills.SkillFireCharge")
local SkillTornado = import(".Skills.SkillTornado")
local Skill20093 = import(".Skills.Skill20093")
local Skill20095 = import(".Skills.Skill20095")
local Skill20096 = import(".Skills.Skill20096")
local SkillCommon = import(".Skills.SkillCommon")
local SkillHitEnemyFly = import(".Skills.SkillHitEnemyFly")
local SkillPullEnemy = import(".Skills.SkillPullEnemy")
local SkillFinalFullScreen = import(".Skills.SkillFinalFullScreen")
local SkillTeleport = import(".Skills.SkillTeleport")
local SkillFinalEnemy = import(".Skills.SkillFinalEnemy")
local SkillFinalCopy = import(".Skills.SkillFinalCopy")
local SkillFinal = import(".Skills.SkillFinal")
local Skill20044 = import(".Skills.Skill20044")
local Skill20036 = import(".Skills.Skill20036")
local Skill20037 = import(".Skills.Skill20037")
local Skill20039 = import(".Skills.Skill20039")
local Skill20056 = import(".Skills.Skill20056")
local Skill20100 = import(".Skills.Skill20100")
local Skill20099 = import(".Skills.Skill20099")
local Skill20069 = import(".Skills.Skill20069")
local Skill20070 = import(".Skills.Skill20070")
local Skill20032 = import(".Skills.Skill20032")
local Skill20104 = import(".Skills.Skill20104")
local Skill20106 = import(".Skills.Skill20106")
local SkillCommonTerrain = import(".Skills.SkillCommonTerrain")
local SkillCommonAliy = import(".Skills.SkillCommonAliy")
local Skill20122 = import(".Skills.Skill20122")
local Skill20002 = import(".Skills.Skill20002")
local Skill20003 = import(".Skills.Skill20003")
-- local Skill20158 = import(".Skills.Skill20158")
local Skill20007 = import(".Skills.Skill20007")
local Skill20008 = import(".Skills.Skill20008")
local Skill20009 = import(".Skills.Skill20009")
local Skill20012 = import(".Skills.Skill20012")
local Skill20013 = import(".Skills.Skill20013")
local Skill20050 = import(".Skills.Skill20050")
local Skill20094 = import(".Skills.Skill20094")
local Skill20111 = import(".Skills.Skill20111")
local Skill20115 = import(".Skills.Skill20115")
local Skill20141 = import(".Skills.Skill20141")
local Skill20146 = import(".Skills.Skill20146")
local SkillSummonFianl = import(".Skills.SkillSummonFianl")
local SkillSummonCommon = import(".Skills.SkillSummonCommon")
local SkillFinalMove = import(".Skills.SkillFinalMove")
local Skill20097 = import(".Skills.Skill20097")
local AttackA = import(".Skills.AttackA")
local AttackB = import(".Skills.AttackB")
local AttackH = import(".Skills.AttackH")
local AttackQ = import(".Skills.AttackQ")
local AttackL = import(".Skills.AttackL")
local AttackS = import(".Skills.AttackS")
local SkillCommonFly = import(".Skills.SkillCommonFly")
local SkillCommonMouse = import(".Skills.SkillCommonMouse")
local SkillCommonRun = import(".Skills.SkillCommonRun")
local SkillFinalMouse = import(".Skills.SkillFinalMouse")
local SkillFinalScreenCenter = import(".Skills.SkillFinalScreenCenter")
local Skill20049 = import(".Skills.Skill20049")
local SkillCommonEnemy = import(".Skills.SkillCommonEnemy")
local SkillPullAliy = import(".Skills.SkillPullAliy")
local Skill30002 = import(".Skills.Skill30002")
local Skill30005 = import(".Skills.Skill30005")
local Skill30010 = import(".Skills.Skill30010")
local Skill30015 = import(".Skills.Skill30015")
local GameManager = import "Common.GameManager"
local SkillConfig = import "Config.SkillConfig"
local UnitConfig = import("Config.UnitConfig")
local NpcConfig = import("Config.NpcConfig")

function BattleHeroView:New(bhlogic, hero_root, hpItem, indicator)
    local self = {}
    setmetatable(self, BattleHeroView)

    --buff字典
    self.buffDic={};

    self.bhlogic = bhlogic

    self.now_x = self.bhlogic.x
    self.now_y = self.bhlogic.y

    self.hero_root = hero_root

    self.tileManager = bhlogic.tileManager
    self.BHInfo = nil
    
    local unitCfg = UnitConfig.instance():getCfgWithId(self.bhlogic.cfg_id)

    if self.bhlogic.isEnemy then
        self.initDir = -1
    else
        self.initDir = 1
    end

    if not self.tileManager:ImP1() or self.bhlogic.show_chapter == 1 then
        self.initDir = -1 * self.initDir
    end

    --旋转反向
    if self.bhlogic.reverseDir == true then
        self.initDir = -1 * self.initDir
    end

    self.BattleScene = GameManager.instance():getInstanceByKey("BattleScene")

    LuaResManager:loadRes(
        "battle_info",
        "BHInfo",
        function(_prefab)
            self.BHInfo = _prefab
        end
    )

    local canAttacked = nil
    LuaResManager:loadRes(
        "hero_gongji",
        "gongji",
        function(_prefab)
            canAttacked = _prefab
        end
    )

    local damageUp = nil
    LuaResManager:loadRes(
        "hero_youli",
        "youli",
        function(_prefab)
            damageUp = _prefab
        end
    )

    local damageDown = nil
    LuaResManager:loadRes(
        "hero_buli",
        "buli",
        function(_prefab)
            damageDown = _prefab
        end
    )

    local scenePrefab = nil
    LuaResManager:loadRes(
        "hero_scenego",
        "Scene",
        function(_prefab)
            scenePrefab = _prefab
        end
    )

    local fanjiPrefab = nil
    LuaResManager:loadRes(
        "hero_fanji",
        "fanji",
        function(_prefab)
            fanjiPrefab = _prefab
        end
    )

    local commonrelease = nil
    LuaResManager:loadRes(
        "hero_commonrelease",
        "tongyongshifang",
        function(_prefab)
            commonrelease = _prefab
        end
    )

    local chongnengPrefab = nil
    LuaResManager:loadRes(
        "hero_chonneng",
        "chongneng",
        function(_prefab)
            chongnengPrefab = _prefab
        end
    )

    local movePrefab = nil
    LuaResManager:loadRes(
        "hero_move",
        "jiaoxia",
        function(_prefab)
            movePrefab = _prefab
        end
    )

    local spineId = bhlogic.avatarid
    if bhlogic.skinid > 0 then
        spineId = spineId .. "_" .. bhlogic.skinid
    end



    self.list_warninggo = {}
    --场外机枪塔
    if spineId==42001 then
        --上边
        local warning_tiles = {}
        if self.bhlogic.y <0 then
            spineId=spineId.."_xia"
            warning_tiles = self.tileManager:getLine( self.bhlogic.x , nil )
        --下边
        elseif self.bhlogic.y >= self.bhlogic.tileManager.gridy  then
            spineId=spineId.."_shang"
            warning_tiles = self.tileManager:getLine( self.bhlogic.x , nil )
        --左右两边
        else
            spineId=spineId.."_you"
            warning_tiles = self.tileManager:getLine( nil , self.bhlogic.y )
        end

        for k,v in pairs(warning_tiles) do
            table.insert(self.list_warninggo,{  tile = v , go =  v.view:addWarningGO() })
        end

        --
    end
    local final_spineId = spineId
    local npccfg = NpcConfig.instance():getNpcBaseDataWithId(self.bhlogic.cfg_id)
    if npccfg == nil then
        npccfg = NpcConfig.instance():getNpcBaseDataWithId(self.bhlogic.cfg_id,true)
    end
    local show_buff = ""
    --没有spine
    
    if npccfg.nospine == 1 then
        final_spineId = "41001" 
        show_buff = npccfg.show_buff
    end
    
    LuaResManager:loadHeroRes(
        final_spineId,
        function(_prefab)
            local bhinfo = newObject(self.BHInfo)

            bhinfo.transform:SetParent(hero_root)
            bhinfo.transform.localScale = Vector3(CamHEROScale, CamHEROScale, 1)

            self.gameObject = bhinfo
            self.transform = bhinfo.transform
            self.list_spinego = {}
            local _go = newObject(_prefab) --spine 文件
            self.go_hero = _go
            if (scenePrefab ~= nil) then
                self.SceneGo = newObject(scenePrefab)
                self.SceneGo.transform:SetParent(_go.transform)
                self.SceneGo.transform.localPosition = Vector3(0, 0.59, 0)
                self.SceneGo.transform.localScale = Vector3(1, 1, 1)
                self.SceneGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.SceneGo )
                scenePrefab = nil
            end

            
            if (damageUp ~= nil) then
                self.DamageUpGo = newObject(damageUp)
                self.DamageUpGo.transform:SetParent(_go.transform)
                self.DamageUpGo.transform.localPosition = Vector3(0, 0.61, 0)
                self.DamageUpGo.transform.localScale = Vector3(1, 1, 1)
                self.DamageUpGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.DamageUpGo)
                damageUp = nil
            end

            if (damageDown ~= nil) then
                self.DamageDownGo = newObject(damageDown)
                self.DamageDownGo.transform:SetParent(_go.transform)
                self.DamageDownGo.transform.localPosition = Vector3(0, 0.61, 0)
                self.DamageDownGo.transform.localScale = Vector3(1, 1, 1)
                self.DamageDownGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.DamageDownGo )
                damageDown = nil
            end

            if (canAttacked ~= nil) then
                self.CanAttackedGo = newObject(canAttacked)
                self.CanAttackedGo.transform:SetParent(_go.transform)
                self.CanAttackedGo.transform.localPosition = Vector3(0, 0.61, 0)
                self.CanAttackedGo.transform.localScale = Vector3(1, 1, 1)
                self.CanAttackedGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.CanAttackedGo )
                canAttacked = nil
            end

            self.attackedMarks = {self.CanAttackedGo, self.DamageUpGo, self.DamageDownGo}

            if (fanjiPrefab ~= nil) then
                self.FanjiGo = newObject(fanjiPrefab)
                self.FanjiGo.transform:SetParent(_go.transform)
                self.FanjiGo.transform.localPosition = Vector3(0, 0.61, 0)
                self.FanjiGo.transform.localScale = Vector3(1, 1, 1)
                self.FanjiGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.FanjiGo )
                fanjiPrefab = nil
            end

            if (commonrelease ~= nil) then
                self.CommonGo = newObject(commonrelease)
                self.CommonGo.transform:SetParent(_go.transform)
                self.CommonGo.transform.localPosition = Vector3(0, 0, 0)
                self.CommonGo.transform.localScale = Vector3(1, 1, 1)
                self.CommonGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.CommonGo )
                commonrelease = nil
            end

            if chongnengPrefab ~= nil then
                self.ChongnengGo = newObject(chongnengPrefab)
                self.ChongnengGo.transform:SetParent(_go.transform)
                self.ChongnengGo.transform.localPosition = Vector3(0, 0, 0)
                self.ChongnengGo.transform.localScale = Vector3(1, 1, 1)
                self.ChongnengGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.ChongnengGo )
                chongnengPrefab = nil
            end

            if movePrefab ~= nil then
                self.runPsGo = newObject(movePrefab)
                self.runPsGo.transform:SetParent(_go.transform)
                self.runPsGo.transform.localPosition = Vector3(0, 0, 0)
                self.runPsGo.transform.localScale = Vector3(1, 1, 1)
                self.runPsGo.gameObject:SetActive(false)
                table.insert(self.list_spinego ,self.runPsGo )
                movePrefab = nil
            end

            coroutine.start(function()
                coroutine.step(1)
                if bhlogic:IsSummon() then
                    LuaResManager:loadRes(
                        "hero_intoStage",
                        "IntoStageEffect",
                        function(_prefab)
                            if _prefab then
                                self.intoStageGo = newObject(_prefab)
                                self.intoStageGo.transform:SetParent(_go.transform)
                                self.intoStageGo.transform.localPosition = Vector3(0, 0, 0)
                                self.intoStageGo.transform.localScale = Vector3(1, 1, 1)
                                self.intoStageGo.gameObject:SetActive(true)
                            end
                        end
                    )
                end
            end)
            
            

            if bhlogic.isEnemy == true then
                local cond = bhlogic.battleLogic.win_cond or 10001
                local StageCondConfig = import("Config.StageCondConfig")
                local cnd = StageCondConfig.instance():getCfgWithID(cond or 10001)
                if cnd and cnd.type == 2 then
                    local cneed = cnd.cneed
                    local arr = nil
                    arr = string.split(cneed, "|")
                    if self.bhlogic.cfg_id == tonumber(arr[2]) then
                        LuaResManager:loadRes(
                            "hero_target",
                            "target",
                            function(_prefab)
                                if _prefab then
                                    self.targetGo = newObject(_prefab)
                                    self.targetGo.transform:SetParent(_go.transform)
                                    self.targetGo.transform.localPosition = Vector3(0, 1.76, 0)
                                    self.targetGo.transform.localScale = Vector3(1, 1, 1)
                                    self.targetGo:SetActive(false)
                                    table.insert(self.list_spinego ,self.targetGo )
                                    self.showTargetEvt = EventDispatcher.instance():addEvent("showTarget", handler(self, self.showTarget))
                                end
                            end
                        )
                    end
                end
            end



            bhlogic.view = self

            _go.transform:SetParent(bhinfo.transform)
            _go.transform.localPosition = Vector3.zero
            --
            

            _go.transform.localScale = Vector3(1, 1, 1)
            _go.transform.localPosition = Vector3.zero

            if npccfg and npccfg.nospine == 1 then
                _go.transform.localPosition = Vector3(5000,5000,5000)
            end

            bhinfo.transform.position = self.tileManager:getUnitPosWithXY(bhlogic.x, bhlogic.y) --Vector3(0,0,7000)

            --[[local ld = bhinfo:AddComponent(typeof(LuaFramework.LuaDelegateBehavior)  );
        ld:SetOnDestroyDelegate(handler(self,self.onDestroy)); SetOnDragEndLuaCallback
        ]]
            local ld = bhinfo:AddComponent(typeof(LuaFramework.LuaDelegateBehavior)  );
            ld:SetOnDestroyDelegate(handler(self,self.onDestroy));
            ld:SetOnLastUpdateDelegate(handler(self, self.onLastUpdate))
            --SyncHPPos
            -- SkeletonAnimation


            local spine_go = Util.FindChild(_go.transform, "Spine")
            self.spin_anim = spine_go:GetComponent("SkeletonAnimation")
            self.spine_go = spine_go

            if self.bhlogic.avatarid==42001 then
                self.otherPs=Util.FindChild(_go.transform, "xuli").gameObject;
                self.otherPs:SetActive(false);
            end

            self:setMySortingOrder(self.bhlogic.y)
            --Spine


            self:SetDir(self.initDir)

            Util.FixABSpineShaderBug(_go)
        end
    )

    self:AddBuffEff({prefab = show_buff});


    self.buff_add_evt = EventDispatcher.instance():addEvent("onNewBuffAdd", handler(self, self.onNewBuffAdd))
    self.buff_remove_evt = EventDispatcher.instance():addEvent("onBuffRemove", handler(self, self.onBuffRemove))
    self.buff_switch_evt = EventDispatcher.instance():addEvent("onBuffSwitch", handler(self, self.onBuffSwitch))
    self.mana_change_evt = EventDispatcher.instance():addEvent("onManaChange", handler(self, self.onManaChange))
    self.on_miss_evt= EventDispatcher.instance():addEvent("onMiss", handler(self, self.onMiss))
    self.manaMaxChangeEvt = EventDispatcher.instance():addEvent("OnManaUpMaxChange", handler(self, self.onManaChange))
    self.SyncHPPosEvt = EventDispatcher.instance():addEvent("SyncHPPos", handler(self, self.SyncHPPos))
    --SyncHPPos
    self.hpItem = hpItem
    self.indicator = indicator
    self:SetUnit()

    return self
end

--每一帧都同步位置
function BattleHeroView:onLastUpdate()
    --self:SyncHPPos();
end

function BattleHeroView:showTarget()
    if self.targetGo ~= nil then
        self.targetGo:SetActive(true)
        coroutine.start(function()
            coroutine.wait(2.6)
            if self.targetGo ~= nil then
                self.targetGo:SetActive(false)
            end
        end, self.transform)
    end
end

--断线重连刷新所有buff
function BattleHeroView:onManaChange(pms)
    local per=self.bhlogic.mana/self.bhlogic:getMaxUp();
    self:UpdateEnergy(per);
end

--断线重连刷新所有buff
function BattleHeroView:SyncBuff()

end

function BattleHeroView:OnResetLogicXY(x,y)
    self.now_x = x;
    self.now_y = y;
end

function BattleHeroView:RemoveBuffEff(cfg)
    print("移除特效"..cfg.prefab)
    --移除buff效果
    if cfg.prefab == "" then
        do return; end
    end

    local isHave=false;
    for k,v in pairs(self.buffDic) do
        print("特效:"..k)
        if k == cfg.prefab then
            isHave=true;
        end
    end

    

    if isHave==true then
        
        if self:isHudunEffect( cfg.prefab  ) then
            local _go = self.buffDic[cfg.prefab];
            local bust = Util.FindChild(_go.transform, "bust")
            bust.gameObject:SetActive(true)
            local act = Util.FindChild(_go.transform, "act")
            act.gameObject:SetActive(false)
        else
            
            local g = self.buffDic[cfg.prefab];
            g:SetActive(false);
        end
    end

end

function BattleHeroView:AddBuffEff(cfg)
    --载入buff效果
    if cfg.prefab == "" then
        do return; end
    end

    local isHave=false;
    for k,v in pairs(self.buffDic) do
        if k == cfg.prefab then
            isHave=true;
        end
    end

    if isHave then
        local g = self.buffDic[cfg.prefab];
        g:SetActive(true);
    else
        --加载特效预制体

        print("添加buff:"..cfg.prefab)

        LuaResManager:loadBuffRes(
            cfg.prefab,
            function(_prefab)
                if _prefab then
                    local _go = newObject(_prefab);

                    _go.transform:SetParent(self.transform)
                    _go.transform.localScale = Vector3(1,1,1)
                    -- if cfg.prefab == "gedang" then
                    -- else
                    -- local topos = self.tileManager:getUnitPosWithXY(self.now_x, self.now_y);
                    local topos = self.transform.position
                    _go.transform.position = Vector3(topos.x, topos.y, topos.y)
                    -- end
                    
                    if self.bhlogic.isEnemy ~= self.BattleScene.flag then
                        _go.transform.localEulerAngles = Vector3(0, 180, 0)
                    end

                    self.buffDic[cfg.prefab]=_go;
                    _go:SetActive(true)

                    
                    if self:isHudunEffect( cfg.prefab  ) then
                        
                        local bust = Util.FindChild(_go.transform, "bust")
                        bust.gameObject:SetActive(false)
                        local act = Util.FindChild(_go.transform, "act")
                        act.gameObject:SetActive(true)
                    end

                else
                    print("没有该buff prefab" .. cfg.prefab)
                end
            end
        )        

    end

end

function BattleHeroView:isHudunEffect(str)
    local list_hudun = {"hudun_wind", "hudun_water", "hudun_dark", "hudun_fire", "buff_hudun_light", "hudun_invincibility"}
    for k,v in pairs(list_hudun) do
        if v == str then
            return true
        end
    end
    return false
end


function BattleHeroView:onNewBuffAdd(pms)
    local buff = pms.buff;

    if buff.target ~= self.bhlogic then 
        return;
    end

    print("buff.cfg.name:"..buff.cfg.name );

    if buff.cfg.type == "Stun" or buff.cfg.type == "Display" or buff.cfg.type == "Weak" then --眩晕
        self:updateState();
    end
    
    --添加特效
    self:AddBuffEff(buff.cfg);
    

end

function BattleHeroView:onBuffRemove(pms)
    local buff = pms.buff;
    
    if buff.target ~= self.bhlogic then 
        return;
    end

    if buff.cfg.type == "Stun" or buff.cfg.type == "Display" or buff.cfg.type == "Weak" then --眩晕
        self:updateState();
    end
    --移除特效
    
    self:RemoveBuffEff(pms.buff.cfg);
    
end

function BattleHeroView:onBuffSwitch(pms)
    
    if pms.buff.target ~= self.bhlogic then 
        return;
    end

    self:updateState();
    
    --移除老的特效
    self:RemoveBuffEff(pms.oldcfg);
    --添加新的特效
    self:AddBuffEff(pms.buff.cfg);

end

function BattleHeroView:SetDir(dir)
    if dir == 1 or dir == true then
        self.spine_go.transform.localEulerAngles = Vector3(0, 0, 0)
    else
        self.spine_go.transform.localEulerAngles = Vector3(0, 180, 0)
    end
end

--[[
    @desc: 瞬移
    --@fromTile:
	--@totile: 
]]
function BattleHeroView:tpToTarget(fromTile, totile , withAnim,onend,anim_name,force_time)
    -- body

    local topos = self.tileManager:getUnitPosWithXY(totile.x, totile.y)
    EventDispatcher.instance():dispatchEvent("LockUIMsg","tpToTarget") --锁定UI 操作
    local speed = 5000;
    if withAnim then
        speed = 10;
    end
    if anim_name ~= nil then
        local te = self.spin_anim.state:SetAnimation(0, anim_name, false)
        te:ClearComplete()
        te.Complete = te.Complete + Util.ToSpineEntryDelegate(
                function(_te)
                    -- body
                    self:BackToIdle()
                end
            )
        speed = 2
    end

    local now_pos = self.gameObject.transform.localPosition;

    local dis_t = Vector3.Distance(now_pos, Vector3(topos.x, topos.y, 0) )

    local _time = dis_t/speed;
    if force_time ~= nil then
        _time = force_time
    end

    coroutine.start(
        function()
            -- body
            coroutine.wait(_time)
            self.now_x = totile.x
            self.now_y = totile.y
            EventDispatcher.instance():dispatchEvent("UnLockUIMsg","tpToTarget") --锁定UI 操作
        end, self.transform);

    self.gameObject.transform:DOMove(Vector3(topos.x, topos.y, 0), speed):SetSpeedBased(true):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                --self:BackToIdle();
                if onend ~= nil then
                    onend();--执行回调
                end
                
                EventDispatcher.instance():dispatchEvent("onUnitMoved", self.bhlogic)
                
            end
        )
    )
end

function BattleHeroView:resetPosition()

    -- body -- 
    local topos = self.tileManager:getUnitPosWithXY(self.bhlogic.x, self.bhlogic.y);
    self.gameObject.transform.position = Vector3(topos.x, topos.y, 0);
    self:SyncHPPos()
end

function BattleHeroView:blinkToTile( )
    
end


function BattleHeroView:pullToTarget(fromTile, totile, onend)
    -- body
    local topos = self.tileManager:getUnitPosWithXY(totile.x, totile.y)

    EventDispatcher.instance():dispatchEvent("LockUIMsg","pullToTarget") --锁定UI 操作

    local now_pos = self.gameObject.transform.localPosition;
    local dis_t = Vector3.Distance(now_pos, Vector3(topos.x, topos.y, 0) )
    local _time = dis_t/10.0;

    coroutine.start(
    function()
        -- body
        coroutine.wait(_time)
        EventDispatcher.instance():dispatchEvent("UnLockUIMsg","pullToTarget") --锁定UI 操作
    end, self.transform);
    

    self.gameObject.transform:DOMove(Vector3(topos.x, topos.y, 0), 10):SetSpeedBased(true):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                if onend ~= nil then
                    onend()
                end
                EventDispatcher.instance():dispatchEvent("onUnitMoved", self.bhlogic)
                --EventDispatcher.instance():dispatchEvent("UnLockUIMsg","pullToTarget") --锁定UI 操作
            end
        )
    )
end

function BattleHeroView:playEscapeShowKMoveIn( )
    
    local topos = self.tileManager:getUnitPosWithXY(self.bhlogic.x, self.bhlogic.y)
    local tmppos = {x = topos.x  , y = topos.y}
    self.spin_anim.state:SetAnimation(0,"run",true);
    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.bhlogic.id)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd/30
    end
    
    self.runPsGo:SetActive(true)
    SeManager.Instance:PlayLoopSe("run");
    
    self.gameObject.transform:DOKill()
    self.gameObject.transform:DOMove(Vector3(tmppos.x, tmppos.y, 0), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                --self:setMySortingOrder(totile.y)
                --self.spin_anim.AnimationName = "idle"
                self:BackToIdle();
                self:SetDir(self.initDir)
                self.runPsGo:SetActive(false)
                SeManager.Instance:StopLoopSe("run");
                
            end
        )
    )
end

function BattleHeroView:playEscapeShow()
    local topos = self.tileManager:getUnitPosWithXY(0, self.bhlogic.y)
    local tmppos = {x = topos.x  , y = topos.y}
    tmppos.x = tmppos.x - 8
    self.spin_anim.state:SetAnimation(0,"run",true);
    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.bhlogic.id)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd/30
    end
    
    if self.runPsGo~= nil then
        self.runPsGo:SetActive(true)
    end
    SeManager.Instance:PlayLoopSe("run");
    --EventDispatcher.instance():dispatchEvent("LockUIMsg","escape") --锁定UI 操作
    self.gameObject.transform:DOKill()
    self.gameObject.transform:DOMove(Vector3(tmppos.x, tmppos.y, 0), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                --self:setMySortingOrder(totile.y)
                --self.spin_anim.AnimationName = "idle"
                self:BackToIdle();
                self:SetDir(self.initDir)
                if self.runPsGo~= nil then
                    self.runPsGo:SetActive(false)
                end
                SeManager.Instance:StopLoopSe("run");
                -- destroy(self.gameObject)
                self.gameObject:SetActive(false)
                
                --EventDispatcher.instance():dispatchEvent("UnLockUIMsg","escape") --锁定UI 操作
            end
        )
    )
end

function BattleHeroView:playEscapeAnim(onend)
    --playEscapeAnim
    local max_x = self.tileManager.gridx - 1
    if not self.bhlogic.isEnemy then
        max_x = 0;
    end
    local topos = self.tileManager:getUnitPosWithXY(max_x, self.bhlogic.y)
    local tmppos = {x = topos.x  , y = topos.y}
    if self.bhlogic.isEnemy then
        tmppos.x = tmppos.x + 8
    else
        tmppos.x = tmppos.x - 8
    end
    --topos.x = topos.x + 15;
    self.spin_anim.state:SetAnimation(0,"run",true);
    
    
    if self.bhlogic.isEnemy then
        local dir = 1
        self:SetDir(dir)
    else
        local dir = -1
        self:SetDir(dir)
    end


    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.bhlogic.id)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd/20
    end
    
    self.runPsGo:SetActive(true)
    SeManager.Instance:PlayLoopSe("run");
    EventDispatcher.instance():dispatchEvent("LockUIMsg","escape") --锁定UI 操作
    self.gameObject.transform:DOKill()
    self.gameObject.transform:DOMove(Vector3(tmppos.x, tmppos.y, 0), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                --self:setMySortingOrder(totile.y)
                --self.spin_anim.AnimationName = "idle"
                self:BackToIdle();
                self:SetDir(self.initDir)
                self.runPsGo:SetActive(false)
                SeManager.Instance:StopLoopSe("run");
                -- destroy(self.gameObject)
                self.gameObject:SetActive(false)
                if onend ~= nil then
                    onend()
                end
                EventDispatcher.instance():dispatchEvent("UnLockUIMsg","escape") --锁定UI 操作
            end
        )
    )
end

function BattleHeroView:onSwitchNPC()

    
    local spineId = self.bhlogic.avatarid
    if self.bhlogic.skinid > 0 then
        spineId = spineId .. "_" .. self.bhlogic.skinid
    end

    --场外机枪塔
    if spineId==42001 then
        --上边
        if self.bhlogic.y <0 then
            spineId=spineId.."_xia"
        --下边
        elseif self.bhlogic.y >= self.bhlogic.tileManager.gridy  then
            spineId=spineId.."_shang"
        --左右两边
        else
            spineId=spineId.."_you"
        end
    end

    LuaResManager:loadHeroRes(spineId,
    function(_prefab)
        


        local _go = newObject(_prefab) --spine 文件
        _go.transform:SetParent(self.transform)
        _go.transform.localPosition = Vector3.zero

        _go.transform.localScale = Vector3(1, 1, 1)
        _go.transform.localPosition = Vector3.zero
        
        local old_go_hero = self.go_hero;
        self.go_hero = _go;

        local spine_go = Util.FindChild(_go.transform, "Spine")
        self.spin_anim = spine_go:GetComponent("SkeletonAnimation")
        self.spine_go = spine_go

        self:setMySortingOrder(self.bhlogic.y)
        self:SetDir(self.initDir)

        for k,v in pairs(self.list_spinego) do
            v.transform:SetParent(_go.transform)
        end
        destroy(old_go_hero)

    end)

end

function BattleHeroView:preMoveToTile(totile, onend)
    -- body funcToTweenAction

    if self.now_x == totile.x and self.now_y == totile.y then
        do
            return
        end
    end

    local topos = self.tileManager:getUnitPosWithXY(totile.x, totile.y)

    print("topos.x:" .. topos.x .. "  topos.y:" .. topos.y)

    if self.now_x ~= totile.x then
        local dir = 1
        if self.now_x > totile.x then
            dir = -1
        end
        if not self.tileManager:ImP1() then
            dir = -1 * dir
        end

        self:SetDir(dir)
    end

    self.now_x = totile.x
    self.now_y = totile.y

    self.spin_anim.state:SetAnimation(0,"run",true);--AnimationName = "run"
    
    

    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.bhlogic.id)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd/20
    end
    self.runPsGo:SetActive(true)
    SeManager.Instance:PlayLoopSe("run");

    self.gameObject.transform:DOKill()
    self.gameObject.transform:DOMove(Vector3(topos.x, topos.y, 0), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                self:setMySortingOrder(totile.y)
                --self.spin_anim.AnimationName = "idle"
                self:BackToIdle();
                self:SetDir(self.initDir)
                self.runPsGo:SetActive(false)
                SeManager.Instance:StopLoopSe("run");
                if onend ~= nil then
                    onend()
                end
            end
        )
    )
    --self.gameObject.transform:SetSpeedBased(true);
end


function BattleHeroView:moveToPos(topos, onend)



    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.bhlogic.id)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd/20
    end

    self.runPsGo:SetActive(true)
    SeManager.Instance:PlayLoopSe("run");
    self.spin_anim.state:SetAnimation(0,"run",true);
    self.gameObject.transform:DOKill()
    self.gameObject.transform:DOMove(Vector3(topos.x, topos.y, 0), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                --self.spin_anim.AnimationName = "idle"
                self:BackToIdle();
                if onend ~= nil then 
                    onend()
                end
                self.runPsGo:SetActive(false)
                SeManager.Instance:StopLoopSe("run");
            end
        )
    )
    --self.gameObject.transform:SetSpeedBased(true);
end


function BattleHeroView:moveToTile(fromTile, totile, onend)
    if fromTile.x == totile.x and fromTile.y == totile.y then
        do
            return
        end
    end

    local topos = self.tileManager:getUnitPosWithXY(totile.x, totile.y)

    --print("topos.x:" .. topos.x .. "  topos.y:" .. topos.y)

    EventDispatcher.instance():dispatchEvent("onStartMove", self.bhlogic)
    EventDispatcher.instance():dispatchEvent("LockUIMsg","moveToTile") --锁定UI 操作

    
    if fromTile.x ~= totile.x then
        local dir = 1
        if fromTile.x > totile.x then
            dir = -1
        end

        if not self.tileManager:ImP1() then
            dir = -1 * dir
        end

        self:SetDir(dir)
    end


    self.now_x = totile.x
    self.now_y = totile.y

    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.bhlogic.id)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd/20
    end

    self.runPsGo:SetActive(true)
    SeManager.Instance:PlayLoopSe("run");
    self.spin_anim.state:SetAnimation(0,"run",true);
    
    self.gameObject.transform:DOKill()
    self.gameObject.transform:DOMove(Vector3(topos.x, topos.y, 0), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                --self.spin_anim.AnimationName = "idle"
                self:BackToIdle();
                self:SetDir(self.initDir)
                if onend ~= nil then 
                    onend()
                end
                self.runPsGo:SetActive(false)
                self:setMySortingOrder(totile.y)
                SeManager.Instance:StopLoopSe("run");
                EventDispatcher.instance():dispatchEvent("onUnitMoved", self.bhlogic)
                EventDispatcher.instance():dispatchEvent("onMoveEnd", self.bhlogic)
                EventDispatcher.instance():dispatchEvent("UnLockUIMsg","moveToTile") --锁定UI 操作
            end
        )
    )
    --self.gameObject.transform:SetSpeedBased(true);
end


function BattleHeroView:onMiss(pms)

    if pms.hero == self.bhlogic then
        EventDispatcher.instance():dispatchEvent("onHeroMiss", {hero = pms.hero})
    end
    
end

function BattleHeroView:onHit()
    -- body
    local hit_anim = "hit";

    --[[if self.bhlogic.cfg_id == 30014 then
        hit_anim = "31003";
    end]]

    local te = self.spin_anim.state:SetAnimation(0, hit_anim, false)

    LuaResManager:PlayVoice(self.bhlogic.sid.."_hurt");


    te:ClearComplete()

    te.Complete =
        te.Complete +
        Util.ToSpineEntryDelegate(
            function(_te)
                -- body
                self:BackToIdle()
                te:ClearComplete()
            end
        )
end

function BattleHeroView:onFly(flytime, onflyend)
    local te = self.spin_anim.state:SetAnimation(0, "hit", false)

    local u2 = self.gameObject
    local y = u2.transform.position.y
    u2.transform:DOMoveY(y + 1, flytime):OnUpdate(handler(self,self.SyncHPPos))
    u2.transform:DOMoveY(y, 0.15):SetDelay(flytime):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                te:ClearComplete()

                te.Complete =
                    te.Complete +
                    Util.ToSpineEntryDelegate(
                        function(_te)
                            -- body
                            self:BackToIdle()
                            te:ClearComplete()
                        end
                    )
            end
        )
    )
end

function BattleHeroView:onRelive()
    self.spin_anim.gameObject:SetActive(true)
    self.hpItem.gameObject:SetActive(true)
    self:SyncHp()
    self:RemoveBuffEff({prefab = "mubei"});
end

function BattleHeroView:onDeadKeepCorpse()
    
    --self.spin_anim.state:SetAnimation(0, "death", false)
    self.hpItem.gameObject:SetActive(false)
    self.spin_anim.gameObject:SetActive(false)
    
    self:AddBuffEff({prefab = "mubei"});
    --self:playMissAnim(true)--尸体留着， 不允许死亡
end

function BattleHeroView:onDead()
    -- body
    local have = false
    for k,v in pairs(self.bhlogic.battleLogic.delay_dead_buff) do

        if self.bhlogic:haveBuffWithType(v) then
            have = true;
        end
    end

    if not have then
        self:doOnDead()--执行死亡
    end

    
end

function BattleHeroView:doOnDead( )

    self.spin_anim.state:SetAnimation(0, "death", false)
    self:playMissAnim()
    --[[EventDispatcher.instance():dispatchEvent("onUnitMoved", self.bhlogic)

    coroutine.start(
        function()
            -- body
            self.BattleScene.hpPool:Put(self.hpItem.gameObject);
            if self.indicator then
                self.BattleScene.headIconPool:Put(self.indicator.gameObject);
            end
            self.indicator = nil
            self.hpItem = nil
            coroutine.wait(0.8)
            local deathGo = self.BattleScene.deathPool:Get()
            deathGo.transform.position = self.transform.position

            coroutine.wait(0.6)
            self.gameObject:SetActive(false)
            coroutine.wait(0.4)
            self.BattleScene.deathPool:Put(deathGo)
            --coroutine.wait(0.2)
            --destroy(self.gameObject)
        end, self.transform
    )]]
end

function BattleHeroView:BackToIdle()
    -- body
    

    self:updateState()
    
end

function BattleHeroView:getDisplayAnim( )
    -- body
    local buffs = self.bhlogic.buffs;
    for k,buff in pairs(buffs) do
        if buff.cfg.type == "Display" then
            return buff.skill_card.prefab;
        end
    end

    return nil;
end

function BattleHeroView:onSkillReleaseEnd()
    if self.bhlogic.avatarid==42001 then
        self.otherPs:SetActive(false);
        local next = "idle";
        self.spin_anim.state:SetAnimation(0, next.."", true)
        for k,v in pairs(self.list_warninggo) do
            v.go:SetActive(false)
        end
    end
end

function BattleHeroView:updateState( )
    -- body
    local current_state = self.spin_anim.AnimationName;
    local loop = true;
    local next = ""
    if self.bhlogic:isStun() then--眩晕
        next = "dizzy";
        --self.spin_anim.state:SetAnimation(0, "dizzy", true)
    elseif self:getDisplayAnim() ~= nil then --动画
        next = self:getDisplayAnim();
        loop = false;
    elseif self.bhlogic:isFixSkillReady() then
        next = "death";
        
        --切换
        if self.bhlogic.avatarid==42001 then
            next = "idle2";
            self.otherPs:SetActive(true);

            local fix_skill = self.bhlogic:getFixCDSkill()
            local tar_x = self.bhlogic.x
            local tar_y = self.bhlogic.y

            if self.bhlogic.y < 0 then
                tar_y = 0
            --下边
            elseif self.bhlogic.y >= self.bhlogic.tileManager.gridy  then
                tar_y = self.bhlogic.y - 1
            --左右两边
            elseif self.bhlogic.x < 0 then
                tar_x = 0
            elseif self.bhlogic.x >= self.bhlogic.tileManager.gridx then
                tar_x = self.bhlogic.x - 1
            end

            local tgt_list = fix_skill:getSkillTargets( tar_x,tar_y )
            for k,v in pairs(tgt_list) do
                --[[if v.view.fix_warning_go ~= nil then
                    v.view.fix_warning_go:SetActive(true)
                end]]
                
                for _k,_v in pairs(self.list_warninggo) do
                    if _v.tile == v then
                        _v.go:SetActive(true)
                    end
                    
                end
            end
            
            --self.fix_warning_go
            --[[
            for k,v in pairs(self.list_warninggo) do
                v:SetActive(true)
            end]]
            --self.list_warninggo
        end

    else
        --切换
        --if self.bhlogic.cfg_id==42001 then
            --self.otherPs:SetActive(false);
        --end
        if self.bhlogic.avatarid==42001 then
            
            if current_state == "idle2" then
                next = "idle2";
            else
                next = "idle";
            end

        else
            next = "idle";
        end
        
        --self.spin_anim.state:SetAnimation(0, "idle", true)
    end
    if current_state ~= next then
        local te = self.spin_anim.state:SetAnimation(0, next.."", loop)
        if loop == false then
            te:ClearComplete()
            te.Complete =
            te.Complete +
            Util.ToSpineEntryDelegate(
                function(_te)
                    -- body
                    te:ClearComplete()
                    te = self.spin_anim.state:SetAnimation(0, next.."2", true)
                end
            )

        end
    end
end

function BattleHeroView:doPlayAttackAnim(target, onhurt, onend, isAssist, isBack)
    local heroid = self.bhlogic.avatarid
    local pms = {}
    pms.isAttack = true
    pms.hero = self
    pms.targets = {}
    pms.heroid = heroid
    pms.isAssist = isAssist
    pms.isBack = isBack
    if target ~= nil then
        if type(target) == "table" and #target > 0 then
            pms.targets = target
        else
            table.insert(pms.targets, target)
        end
    end
    --将传入的targets统一成tileLogic类型
    local tileTargets = {}
    for i,v in ipairs(pms.targets) do
        if v:getMyTile() then
            table.insert( tileTargets, v:getMyTile())
        end
    end
    pms.targets = tileTargets

    if self.bhlogic.sid<20000 then
        LuaResManager:PlayVoice(self.bhlogic.sid.."_atk");
    end
    
    local concrete_atk = nil
    local atktab_a = {
        a10001 = "Atk",
        a10002 = "Atk",
        a10003 = "Atk",
        a10005 = "Atk",
        a10006 = "Atk",
        a10007 = "Atk",
        a10008 = "Atk",
        a10009 = "Atk",
        a10012 = "Atk",
        a10014 = "atk",
        a10016 = "atk",
        a10017 = "atk",
        a10021 = "atk",
        a10022 = "atk",
        a10023 = "atk",
        a10024 = "atk",
        a10025 = "atk",
        a10026 = "atk",
        a10027 = "atk",
        a10028 = "atk",
        a10029 = "atk",
        a10045 = "atk",
        a10052 = "atk",
        a10030 = "atk",
        a10031 = "atk",
        a10032 = "atk",
        a30001 = "Atk",
        a30002 = "Atk",
        a30003 = "Atk",
        a30004 = "Atk",
        a30005 = "Atk",
        a30006 = "Atk",
        a30007 = "Atk",
        a30008 = "Atk",
        a30009 = "Atk",
        a30010 = "Atk",
        a30011 = "Atk",
        a30013 = "Atk",
        a30015 = "atk",
        a30016 = "atk",
        a30017 = "atk",
        a30018 = "atk",
        a30020 = "Atk",
        a30022 = "atk",
        a30023 = "atk",
        a30024 = "atk",
        a30025 = "atk",
        a40001 = "atk",
        a35001 = "atk",
        a10051 = "atk",
        a10053 = "atk",
        a10054 = "atk",
        a30048 = "atk",
        a30049 = "atk",
        a30050 = "atk",
        a30051 = "atk",
        a30052 = "atk",
    }
    local atktab_b = {
        a10004 = "Atk",
        a10011 = "Atk",
        a10015 = "atk",
        a10019 = "atk",
        a10020 = "atk",
        a30021 = "atk",
        a30037 = "atk",
    }
    
    if heroid == 10010 then
        pms.atkFile = "Atk"
        

        if pms.hero.bhlogic.skinid==1004 then
            concrete_atk = import("Scenes.BattleScene.BattleSceneView.Skills.AttackQ_2"):New(pms, onhurt, onend)
        else
            concrete_atk = AttackQ:New(pms, onhurt, onend)
        end

    --elseif heroid == 10013 then
    --    pms.atkFile = "Atk"
    --    concrete_atk = AttackS:New(pms, onhurt, onend)
    elseif heroid == 10018 then
        pms.atkFile = "atk"
        concrete_atk = AttackH:New(pms, onhurt, onend)
    elseif heroid == 30014 then
        pms.atkFile = "Atk"
        concrete_atk = AttackL:New(pms, onhurt, onend)
    elseif heroid == 30012 then
        pms.atkFile = "Atk"
        pms.skillid = 31005
        concrete_atk = SkillCommon:New(pms, onhurt, onend)
    elseif atktab_a["a"..heroid] ~= nil then
        pms.atkFile = atktab_a["a"..heroid]
        concrete_atk = AttackA:New(pms, onhurt, onend)
    elseif atktab_b["a"..heroid] ~= nil then 
        pms.atkFile = atktab_b["a"..heroid]
        concrete_atk = AttackB:New(pms, onhurt, onend)
    else
        pms.atkFile = "atk"
        concrete_atk = AttackA:New(pms, onhurt, onend)
    end

    if concrete_atk ~= nil then
        concrete_atk:StartPlay()
    else
        self:BackToIdle()
        -- te.Complete =
        --     te.Complete +
        --     Util.ToSpineEntryDelegate(
        --         function(_te)
        --             -- body
        --             self:BackToIdle()
        --             te:ClearComplete()
        --         end
        --     )

        --self.spin_anim.Loop = false;
        --播动画   ToSpineEntryDelegate

        LuaResManager:loadSkillPrefab(
            "10001/Atk",
            function(_prefab)
                -- body

                local _go = newObject(_prefab)

                _go.transform:SetParent(self.spine_go.transform)
                _go.transform.localScale = Vector3(1, 1, 1)
                _go.transform.localPosition = Vector3.zero
                Util.FixABSpineShaderBug(_go)

                local bust = _go.transform:Find("Bust")
                local actv = bust:GetComponentInChildren(typeof(LG.AutoDeactive))

                actv.transform:SetParent(target.view.spine_go.transform)
                actv.transform.localScale = Vector3(1, 1, 1)
                actv.transform.localPosition = Vector3.zero

                local actvGo = actv.gameObject
                actvGo:SetActive(false)

                --print("actv:"..actv.ActiveDelay);

                EventDispatcher.instance():dispatchEvent("LockUIMsg","playAttackAnim") --锁定UI 操作

                coroutine.start(
                    function()
                        -- body
                        coroutine.wait(actv.ActiveDelay)
                        actvGo:SetActive(true)
                        onhurt() --伤害调用
                    end, self.transform
                )

                coroutine.start(
                    function()
                        -- body
                        coroutine.wait(actv.LifeTime)
                        destroy(_go)
                        destroy(actvGo)
                        EventDispatcher.instance():dispatchEvent("UnLockUIMsg","playAttackAnim") --解锁UI 操作
                        if onend ~= nil then
                            onend()
                        end
                    end, self.transform
                )
            end
        )
    end

end

function BattleHeroView:playAttackAnim(target, onhurt, onend, isAssist, isBack)
    -- body
    -- local str_atk = "attack"
    -- if self.bhlogic.avatarid == 10018 then
    --     str_atk = "attack2"
    -- end
    -- local te = self.spin_anim.state:SetAnimation(0, str_atk, false)
    -- te:ClearComplete()

    if self.now_x ~= self.bhlogic.x or self.now_y ~= self.bhlogic.y then
        -- body

        self:preMoveToTile({x = self.bhlogic.x , y = self.bhlogic.y }, function ( )
            
            self:doPlayAttackAnim(target, onhurt, onend, isAssist, isBack)

        end)
    else

        self:doPlayAttackAnim(target, onhurt, onend, isAssist, isBack)
    end

    
    
end

--发送过来 
function BattleHeroView:playDieVoice() --播放杀人语音
    --杀人语音
    if self.bhlogic.sid<20000 then
        LuaResManager:PlayVoice(self.bhlogic.sid.."_kill");
    end
end

function BattleHeroView:playSkillVoice(skillid) --播放技能施法语音
    --技能语音
    if self.bhlogic.sid<20000 or self.bhlogic.sid==40001  or self.bhlogic.sid==40004 or self.bhlogic.sid==40005 then
        -- logError(self.bhlogic.sid.."  "..skillid)
        if skillid ~= 10000 then
            local skillJo= SkillConfig.instance():getConfigWithId(skillid)
            if skillJo~= nil then
                local voice =skillJo.prefab;
                local sid=self.bhlogic.sid;
                if self.bhlogic.sid==40001 or self.bhlogic.sid==40004 or self.bhlogic.sid==40005 then
                    sid=10025;
                end
                LuaResManager:PlayVoice(sid.."_"..voice);
            end
        else
            LuaResManager:PlayVoice(self.bhlogic.sid.."_atk");
        end
    end
end


--[[
    @desc: 播放技能施法动画
    --@pms:
     --skillcard: skillcard 类型 SkillCard Logic
     --targets:释放目标 类型： BattleHeroLogic
	--@onhurt: 技能伤害回调
	--@onend: 技能结束回调
    @return:
]]
function BattleHeroView:playReleaseSkillAnim(pms, onhurt, onend, isSummon) --播放技能施法动画
    -- body battle_test_skill

    --[[if  skillcard.cfg.id = 20082  then
        Skill1:New(transform ,onend );
    end]]
    local skillcard = pms.skillcard
    pms.hero = self
    if skillcard.cfg then
        self.BattleScene:showSkillName(self.transform.position, skillcard.cfg.name)
    end
    -- print("skill card cfg id is :" .. skillcard.cfg.id)
    local skillid
    if skillcard.cfg == nil then
        skillid = skillcard.id
    else
        skillid = tonumber(skillcard.cfg.prefab)
    end
    pms.skillid = skillid

    if not isSummon then
        self:playSkillVoice(skillid);
    end



    local concrete_skill = nil
    --召唤物释放技能
    if pms.isSummon == true then
        if 20094 == skillid or 200942 == skillid then
            concrete_skill = SkillCommon:New(pms, onhurt, onend)
        elseif 20111 == skillid then
            concrete_skill = Skill20111:New(pms, onhurt, onend)
        elseif 20097 == skillid then
            concrete_skill = Skill20097:New(pms, onhurt, onend)
        end
    elseif 20082 == skillid or 30055 == skillid then
        concrete_skill = SkillThroughArrow:New(pms, onhurt, onend)
    elseif 20006 == skillid then
        concrete_skill = SkillFireCharge:New(pms, onhurt, onend)
    elseif 20041 == skillid then
        concrete_skill = SkillTornado:New(pms, onhurt, onend)
    elseif 20093 == skillid then
        concrete_skill = Skill20093:New(pms, onhurt, onend)
    elseif 20085 == skillid 
        or 30056 == skillid 
        or 20087 == skillid 
        or 20091 == skillid 
        or 20092 == skillid 
        or 20046 == skillid 
        or 30053 == skillid 
        or 20102 == skillid
        or 20103 == skillid 
        or 20101 == skillid 
        or 20105 == skillid 
        or 20072 == skillid 
        or 20011 == skillid
        or 20015 == skillid 
        or 20016 == skillid 
        or 20001 == skillid 
        or 20043 == skillid 
        or 20048 == skillid 
        or 20055 == skillid 
        or 20057 == skillid 
        or 20078 == skillid
        or 30012 == skillid
        or 32001 == skillid
        or 30202 == skillid
        or 20130 == skillid
        or 20133 == skillid 
        or 20134 == skillid
        or 32005 == skillid 
        or 30001 == skillid
        or 30003 == skillid 
        or 30004 == skillid
        or 30006 == skillid
        or 30007 == skillid
        or 30011 == skillid
        -- or 30017 == skillid
        or 30023 == skillid
        or 30031 == skillid
        or 30024 == skillid
        or 30027 == skillid
        or 30028 == skillid
        or 30014 == skillid
        or 30016 == skillid
        or 20157 == skillid
        or 20149 == skillid
        or 20150 == skillid
        or 20165 == skillid
        or 20169 == skillid
        or 20177 == skillid
        or 20173 == skillid
        or 20185 == skillid
        or 20186 == skillid
        or 20201 == skillid
        or 30209 == skillid
        or 20226 == skillid
        or 20230 == skillid
        or 30071 == skillid
        or 30073 == skillid
        or 20221 == skillid
        or 30076 == skillid
        or 30077 == skillid
        or 30078 == skillid
        then
        concrete_skill = SkillCommon:New(pms, onhurt, onend)
    elseif 20033 == skillid then
        concrete_skill = SkillHitEnemyFly:New(pms, onhurt, onend)
    elseif 20035 == skillid then
        concrete_skill = SkillPullEnemy:New(pms, onhurt, onend)
    elseif 20083 == skillid or 30057 == skillid then
        concrete_skill = SkillFinalFullScreen:New(pms, onhurt, onend)
    elseif 20095 == skillid then
        concrete_skill = Skill20095:New(pms, onhurt, onend)
    elseif 20096 == skillid or 30052 == skillid then
        concrete_skill = Skill20096:New(pms, onhurt, onend)
    elseif 20088 == skillid then
        concrete_skill = SkillTeleport:New(pms, onhurt, onend)
    elseif 20211 == skillid or 20183 == skillid or 20179 == skillid or 20086 == skillid or 20045 == skillid or 20063 == skillid or 20139 == skillid then
        concrete_skill = SkillFinalEnemy:New(pms, onhurt, onend)
    elseif 20227 == skillid or 20223 == skillid or 20187 == skillid or 20171 == skillid or 20159 == skillid or 20151 == skillid or 20155 == skillid or 20090 == skillid or 20058 == skillid or 20080 == skillid or 20127 == skillid or 20143 == skillid or 20017 == skillid then
        concrete_skill = SkillFinal:New(pms, onhurt, onend)
    elseif 20044 == skillid or 30054 == skillid then
        concrete_skill = Skill20044:New(pms, onhurt, onend)
    elseif 20037 == skillid then
        concrete_skill = Skill20037:New(pms, onhurt, onend)
    elseif 20039 == skillid then
        concrete_skill = Skill20039:New(pms, onhurt, onend)
    elseif 20036 == skillid then
        concrete_skill = Skill20036:New(pms, onhurt, onend)
    elseif 20056 == skillid then
        concrete_skill = Skill20056:New(pms, onhurt, onend)
    elseif 20100 == skillid then
        concrete_skill = Skill20100:New(pms, onhurt ,onend)
    elseif 20099 == skillid then
        concrete_skill = Skill20099:New(pms, onhurt, onend)
    elseif 20069 == skillid then
        if pms.hero.bhlogic.skinid==1004 then
            concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20069_2"):New(pms, onhurt, onend)
        else
            concrete_skill = Skill20069:New(pms, onhurt, onend)
        end
    elseif 20070 == skillid then
        if pms.hero.bhlogic.skinid==1004 then
            concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20070_2"):New(pms, onhurt, onend)
        else
            concrete_skill = Skill20070:New(pms, onhurt, onend)
        end
    elseif 20032 == skillid then
        concrete_skill = Skill20032:New(pms, onhurt, onend)
    elseif 20104 == skillid then
        concrete_skill = Skill20104:New(pms, onhurt, onend)
    elseif 20106 == skillid then
        concrete_skill = Skill20106:New(pms, onhurt, onend)
    elseif 20222 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20222"):New(pms, onhurt, onend)
   elseif 20071 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20071"):New(pms, onhurt, onend)
    elseif 30079 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill30079"):New(pms, onhurt, onend)
    elseif 30201 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill30201"):New(pms, onhurt, onend)
    elseif 30072 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill30072"):New(pms, onhurt, onend)
    elseif 20203 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20203"):New(pms, onhurt, onend)
    elseif 20202 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20202"):New(pms, onhurt, onend)
    elseif 20178 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20178"):New(pms, onhurt, onend)
    elseif 20182 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20182"):New(pms, onhurt, onend)
    elseif 20158 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20158"):New(pms, onhurt, onend)
    elseif 20162 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20162"):New(pms, onhurt, onend)
    elseif 20167 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20167"):New(pms, onhurt, onend)
    elseif 20170 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20170"):New(pms, onhurt, onend)
    elseif 20145 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20145"):New(pms, onhurt, onend)
    elseif 20147 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20147"):New(pms, onhurt, onend)
    elseif 20135 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.SkillFinalBesideTarget"):New(pms, onhurt, onend)
    elseif 20229 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20229"):New(pms, onhurt, onend)
    elseif 20231 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20231"):New(pms, onhurt, onend)
    elseif 20225 == skillid then
        concrete_skill = import("Scenes.BattleScene.BattleSceneView.Skills.Skill20225"):New(pms, onhurt, onend)
   elseif 20120 == skillid then
        concrete_skill = SkillCommonTerrain:New(pms, onhurt, onend)
    elseif 20121 == skillid or 20174 == skillid then
        concrete_skill = SkillCommonAliy:New(pms, onhurt, onend)
    elseif 20122 == skillid then
        concrete_skill = Skill20122:New(pms, onhurt, onend)
    elseif 20002 == skillid then
        concrete_skill = Skill20002:New(pms, onhurt, onend)
    elseif 20003 == skillid then
        concrete_skill = Skill20003:New(pms, onhurt, onend)
    elseif 20004 == skillid then
        concrete_skill = SkillFinalScreenCenter:New(pms, onhurt, onend)
    elseif 20007 == skillid then
        concrete_skill = Skill20007:New(pms, onhurt, onend)
    elseif 20008 == skillid then
        concrete_skill = Skill20008:New(pms, onhurt, onend)
    elseif 20009 == skillid then
        concrete_skill = Skill20009:New(pms, onhurt, onend)
    elseif 20012 == skillid then
        concrete_skill = Skill20012:New(pms, onhurt, onend)
    elseif 20013 == skillid then
        concrete_skill = Skill20013:New(pms, onhurt, onend)
    elseif 20123 == skillid or 20113 == skillid or 30009 == skillid then
        concrete_skill = SkillCommonFly:New(pms, onhurt, onend)
    elseif 20124 == skillid or 20154 == skillid or 20161 == skillid or 20061 == skillid or 20068 == skillid or 20114 == skillid then
        concrete_skill = SkillCommonMouse:New(pms, onhurt, onend)
    elseif 20163 == skillid or 20125 == skillid or 20076 == skillid then
        concrete_skill = SkillFinalMouse:New(pms, onhurt, onend) 
    elseif 20049 == skillid then 
        concrete_skill = Skill20049:New(pms, onhurt, onend) 
    elseif 20050 == skillid then 
        concrete_skill = Skill20050:New(pms, onhurt, onend)
    elseif 20210 == skillid or 20209 == skillid or 20181 == skillid or 20166 == skillid or 20062 == skillid or 20153 == skillid or 20067 == skillid or 20079 == skillid or 20117 == skillid or 20118 == skillid or 20137 == skillid or 20138 == skillid or 20129 == skillid or 20073 == skillid then 
        concrete_skill = SkillCommonEnemy:New(pms, onhurt, onend)
    elseif 20094 == skillid then
        concrete_skill = Skill20094:New(pms, onhurt, onend)
    elseif 20111 == skillid then
        --技能释放对象转变
        if skillcard.cfg.rls_tgt == 1 then
            pms.hero = pms.hero.bhlogic.summonParent.view
        end
        concrete_skill = SkillSummonFianl:New(pms, onhurt, onend)
    elseif 20097 == skillid then
        if skillcard.cfg.rls_tgt == 1 then
            pms.hero = pms.hero.bhlogic.summonParent.view
        end
        concrete_skill = SkillSummonCommon:New(pms, onhurt, onend)
    elseif 20115 == skillid then
        concrete_skill = Skill20115:New(pms, onhurt, onend)
    elseif 20141 == skillid then
        concrete_skill = Skill20141:New(pms, onhurt, onend)
    elseif 20142 == skillid then
        concrete_skill = SkillPullAliy:New(pms, onhurt, onend)
    elseif 20146 == skillid then
        concrete_skill = Skill20146:New(pms, onhurt, onend)
    elseif 20131 == skillid then
        concrete_skill = SkillFinalMove:New(pms, onhurt, onend)
    elseif 20175 == skillid then
        concrete_skill = SkillFinalCopy:New(pms, onhurt, onend)
    elseif 30002 == skillid then
        concrete_skill = Skill30002:New(pms, onhurt, onend)
    elseif 30005 == skillid then
        concrete_skill = Skill30005:New(pms, onhurt, onend)
    elseif 30008 == skillid then
        concrete_skill = SkillCommonRun:New(pms, onhurt, onend)
    elseif 30010 == skillid then
        concrete_skill = Skill30010:New(pms, onhurt, onend)
    elseif 30015 == skillid then
        concrete_skill = Skill30015:New(pms, onhurt, onend)
    end

    if concrete_skill == nil then
        EventDispatcher.instance():dispatchEvent("LockUIMsg","concrete_skill") --锁定UI 操作
        LuaResManager:loadRes(
            "battle_test_skill",
            "TestSkillPrefab",
            function(_prefab)
                local _go = newObject(_prefab)

                _go.transform:SetParent(self.gameObject.transform)
                _go.transform.localPosition = Vector3.zero
                _go.transform.localScale = Vector3.one

                local txt = _go:GetComponent("Text")

                txt.text = "释放" .. skillcard:getSkillName() .. "特效"

                coroutine.start(
                    function()
                        -- body
                        coroutine.wait(1)
                        --SceneManager.LoadScene(NEXT_SCENE);

                        destroy(_go)

                        onhurt()

                        coroutine.wait(0.5)

                        onend()

                        EventDispatcher.instance():dispatchEvent("UnLockUIMsg","concrete_skill") --解锁UI 操作
                    end, self.transform
                )
            end
        )
    else 
        concrete_skill:StartPlay()
    end
end

function BattleHeroView:BackToNewPos(pos, time, isUpdateBoard)
    self:BackToNewPosOffset(pos, time, Vector3(0, 0, 0), isUpdateBoard)
end

function BattleHeroView:BackToNewPosOffset(pos, time, offsets, isUpdateBoard)
    if (isUpdateBoard == nil) then
        isUpdateBoard = false
    end
    local tile = self.tileManager:getTile(pos.x, pos.y)
    self.MoveNowTile = tile
    local dest = tile:getUnitPos() + offsets

    
    EventDispatcher.instance():dispatchEvent("LockUIMsg","BackToNewPosOffset") --锁定UI 操作
    local tw =
        self.transform:DOMove(dest, time):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                self:setMySortingOrder(pos.y)
                EventDispatcher.instance():dispatchEvent("onUnitMoved", self.bhlogic)
                EventDispatcher.instance():dispatchEvent("UnLockUIMsg","BackToNewPosOffset") --锁定UI 操作
                if true then
                    if isUpdateBoard then
                        self.transform:DOScaleZ(1, 0):SetDelay(0.2):OnComplete(
                            funcToTweenAction(
                                function()
                                    if true then
                                        self:SetDir(self.initDir)
                                    end
                                end
                            )
                        )
                    end
                end
                if self.bhlogic.isEnemy then
                -- RefeshEnemyWarnningRange
                end
            end
        )
    )
end

function BattleHeroView:PreBattleMoveToPos_Skill(pos, spd, callback)
    local dest = self.tileManager:getUnitPosWithXY(pos.x, pos.y)
    

    local tile = self.tileManager:getTile(pos.x, pos.y)
    self.MoveNowTile = tile

    local speed = spd

    if self.tw_move ~= nil then
        self.tw_move:Kill()
    end

    self.tw_move =
        self.transform:DOMove(dest, speed):SetEase(Ease.Linear):SetSpeedBased(true):OnUpdate(handler(self,self.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                self:setMySortingOrder(pos.y)
                if (true) then
                    if (self.bhlogic.isEnemy) then
                    -- BattleController.Instance.RefeshEnemyWarnningRange();
                    end
                    if (callback ~= nil) then
                        callback()
                    end
                end
            end
        )
    )
end

function BattleHeroView:KillHp()
    local bhlogic = self.bhlogic
    if (self.hpTw ~= nil) then
        self.hpTw:Kill()
    end

    self:SyncHp()
end

function BattleHeroView:isHPShow( )
    local isShow = true
    if self.bhlogic.isboss or self.bhlogic.isOuterNpc or self.bhlogic.show_chapter ~= nil or self.bhlogic.isBlock > 0 then
        isShow = false
    end
    return isShow
end

function BattleHeroView:SetUnit()
    self:SyncHp()
    self:UpdateEnergy(0)
    -- 直接做位置调整没有效果，需要延迟一帧··
    self.transform:DOScaleZ(1, 0):SetDelay(0.2):OnComplete(
        funcToTweenAction(
            function()
                
                
                self.hpItem.gameObject:SetActive(self:isHPShow())

                
                self:SyncHPPos()
            end
        )
    )
    
    if self.bhlogic.ele == 0 then

    else
        --self.hpItem.element.sprite =DD.SkillAtlas["attr_"..self.bhlogic.ele]
    end
    --local heroJo = UnitConfig.instance():getCfgWithId(self.bhlogic.cfg_id)
    self.hpItem.element.sprite =DD.SkillAtlas["attr_"..self.bhlogic.ele]
    if self.bhlogic.isEnemy ~= self.BattleScene.flag then
        self.hpItem.HpBarImg.sprite = self.BattleScene.Atlas["HpCover2"]
        self.hpItem.HpBarBgImg.sprite = self.BattleScene.Atlas["HpBg2"]
        self.hpItem.HpTex.color = Color(1, 0.39, 0.36)
    else 
        self.hpItem.HpBarImg.sprite = self.BattleScene.Atlas["HpCover1"]
        self.hpItem.HpBarBgImg.sprite = self.BattleScene.Atlas["HpBg1"]
        self.hpItem.HpTex.color = Color(0.36, 1, 0.7)
    end
    
end



function BattleHeroView:SyncHp()
    if self.bhlogic:isDead() then
        return
    end
    local per = self.bhlogic.hp / self.bhlogic.max_hp
    local h = self.bhlogic.hp
    if (h < 0) then
        h = 0
    end

    self.hpItem.HpTex.text = tostring(h)
    self.hpTw = self.hpItem.HpBarImg:DOFillAmount(per,0.2)
    if self.indicator then
        self.indicator:syncHp(per)
    end
end

function BattleHeroView:ShowHPBar(show)
    if self.bhlogic:isDead() then
        return
    end

    if self.bhlogic.isboss or self.bhlogic.isBlock > 0 then
        self.hpItem.gameObject:SetActive(false)
    else
        self.hpItem.gameObject:SetActive(show)
    end

   

    if show then
        self:SyncHPPos()
    end
end

function BattleHeroView:SyncHPPos()
    --死了就不同步了，回收hpitem
    --UnityEngine.Debug.Log("SyncHPPos()");
    if self.bhlogic:isDead() then
        return
    end
    local pos = self.transform.position + self.HPOffsetY*Cam3DFieldOfView_Scale
    local pos1 = self.BattleScene.UICam:WorldToScreenPoint(pos)
    local pos2 = self.BattleScene.UICam:ScreenToWorldPoint(pos1)
    pos2.z = 0.5
    self.hpItem.transform.position = pos2

    self:setMySortingOrder()
    --同步buff
    local topos = self.transform.position
    for k,v in pairs(self.buffDic) do
        v.transform.position = Vector3(topos.x, topos.y, topos.y)
    end
end

function BattleHeroView:UpdateEnergy(per)
    if self.hpItem then
        self.hpItem.HpEnergyImg.fillAmount = per--Vector2(82 * per, 7)
    end

    if (self.energyPerNow ~= per) then
        self.energyPerNow = per
        self.ChongnengGo:SetActive(false)
        self.ChongnengGo:SetActive(true)
        self.transform:DOScaleZ(1,1):OnComplete(
            funcToTweenAction(
                function()
                    self.ChongnengGo:SetActive(false)
                end
            )
        )
    end
end

function BattleHeroView:showAvatar(visible)
    self.spine_go.gameObject:SetActive(visible)
    if not self.bhlogic:isDead() then
        if self.bhlogic.isboss or self.bhlogic.isBlock > 0 then
            self.hpItem.gameObject:SetActive(false)
        else
            self.hpItem.gameObject:SetActive(visible)
        end
    end
end

function BattleHeroView:MakeCounter( )
    self.FanjiGo:SetActive(false)
    self.FanjiGo:SetActive(true)
    coroutine.wait(0.3)
end

function BattleHeroView:MakeAssist( )
    self.CommonGo:SetActive(false)
    self.CommonGo:SetActive(true)
    coroutine.wait(0.3)
end

function BattleHeroView:playMissAnim(_nomiss)
    

    --self.spin_anim.state:SetAnimation(0, "death", false)
    EventDispatcher.instance():dispatchEvent("onUnitMoved", self.bhlogic)

    coroutine.start(
        function()
            -- body
            self.BattleScene.hpPool:Put(self.hpItem.gameObject);
            if self.indicator then
                self.BattleScene.headIconPool:Put(self.indicator.gameObject);
            end
            self.indicator = nil
            self.hpItem = nil
            coroutine.wait(0.8)
            local deathGo = self.BattleScene.deathPool:Get()
            deathGo.transform.position = self.transform.position

            coroutine.wait(0.6)
            if self.force_nomiss == true or _nomiss == true then
                
            else
                self.gameObject:SetActive(false)
            end
            
            coroutine.wait(0.4)
            self.BattleScene.deathPool:Put(deathGo)
            --coroutine.wait(0.2)
            --destroy(self.gameObject)
        end, self.transform
    )


end

function BattleHeroView:onDestroy(_go)

    --UnityEngine.Debug.LogError("BattleHeroView:onDestroy");

    -- body
    if self.runPsGo then
        destroy(self.runPsGo)
        self.runPsGo = nil
        SeManager.Instance:StopLoopSe("run");
    end

    if self.CommonGo then
        destroy(self.CommonGo)
        self.CommonGo = nil
    end

    if self.ChongnengGo then
        destroy(self.ChongnengGo)
        self.ChongnengGo = nil
    end

    if self.SceneGo then
        destroy(self.SceneGo)
        self.SceneGo = nil
    end

    if self.FanjiGo then
        destroy(self.FanjiGo)
        self.FanjiGo = nil
    end

    if self.targetGo then
        destroy(self.targetGo)
        self.targetGo = nil
    end

    if self.intoStageGo then
        destroy(self.intoStageGo)
        self.intoStageGo = nil
    end
    
    EventDispatcher.instance():removeEvent("onNewBuffAdd", self.buff_add_evt  )--移除事件监听
    EventDispatcher.instance():removeEvent("onBuffRemove", self.buff_remove_evt  )--移除事件监听
    EventDispatcher.instance():removeEvent("onBuffSwitch", self.buff_switch_evt  )--移除事件监听
    EventDispatcher.instance():removeEvent("onManaChange",  self.mana_change_evt )--移除事件监听
    EventDispatcher.instance():removeEvent("onMiss",  self.on_miss_evt )--移除事件监听
    EventDispatcher.instance():removeEvent("SyncHPPos",  self.SyncHPPosEvt )--移除事件监听
    
    if self.showTargetEvt then
        EventDispatcher.instance():removeEvent(self.showTargetEvt.ename, self.showTargetEvt.el)
        self.showTargetEvt = nil
    end
    if self.manaMaxChangeEvt then
        EventDispatcher.instance():removeEvent(self.manaMaxChangeEvt.ename, self.manaMaxChangeEvt.el)
        self.manaMaxChangeEvt = nil
    end
end

function BattleHeroView:doSpineAnim(animname, loop)
    if loop == nil then
        loop = false
    end
    if type(animname) ~= "string" then
        animname = tostring(animname)
    end
    if self.spin_anim == nil then
        return
    end
    local anim = self.spin_anim.skeleton.Data:FindAnimation(tostring(animname))
    if anim then
        local te = self.spin_anim.state:SetAnimation(0, animname, loop)
        te:ClearComplete()
        if not loop then
            te.Complete =
                te.Complete +
                Util.ToSpineEntryDelegate(
                    function(_te)
                        -- body
                        self:BackToIdle()
                        te:ClearComplete()
                    end
                )
        end
    else
        self:BackToIdle()
        luaIdePrintWarn(animname .. " is not exist")
    end
end

function BattleHeroView:Big(b)
    -- luaIdePrintWarn("battle hero view: call Big")
    if self.bhlogic:isDead() then
        return;
    end
    if b and not self.isBig then
        self.isBig = true
        self.transform.localScale = Vector3(1.15, 1.15, 1)
    elseif not b and self.isBig then
        self.isBig = false
        self.transform.localScale = Vector3(1, 1, 1)
    end
end


function BattleHeroView:setMySortingOrder(_y)
    local y = _y or self.bhlogic.y
    local yMax = self.bhlogic.battleLogic.GredY
    local orderNum = 14 - self.bhlogic.y
    self.spin_anim:GetComponent("Renderer").sortingOrder = orderNum  --改变层级
end


function BattleHeroView:CheckCanAttacked(b, element)
    -- luaIdePrintWarn("battle hero view: call Big")
    if self.bhlogic:isDead() then
        return;
    end

    if self.bhlogic.isBlock > 0 then
        return
    end

    for k, v in pairs(self.attackedMarks) do
        v:SetActive(false)
    end

    if b and not self.canAttacked then
        self.canAttacked = true
        local relation = self.bhlogic:getElementRelationByElement(element)
        self.attackedMarks[relation]:SetActive(true)
    elseif not b and self.canAttacked then
        self.canAttacked = false
        self.CanAttackedGo:SetActive(false);
    end
end


return BattleHeroView


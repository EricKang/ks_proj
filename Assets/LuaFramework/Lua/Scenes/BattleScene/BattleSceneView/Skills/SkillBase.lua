local SkillBase = {}

SkillBase.__index = SkillBase

local SkillFx = import(".SkillFx")
local LuaResManager = require("Utils.LuaResManager")
local EventDispatcher = import ".....Common.EventDispatcher"
local GameManager = import ".....Common.GameManager"

--[[
    --@desc: 
    --@pms: 
    --isAttack: 是否是普通攻击
    --hero : 释放者，类型： BattleHeroView
    --targets: 被攻击的,类型 isAttack?[BattleHero]:[TileLogic] 
    --skillcard: 技能 type：skillcardLogic ;if not isAttack then skillcard = nil
    --@concreteSkill: 技能实体
    --@return: self
]]
function SkillBase:New(pms, concreteSkill)
    local self = {}
    setmetatable(self, SkillBase)

    EventDispatcher.instance():dispatchEvent("LockUIMsg","SkillBase") --锁定UI 操作
    self.isTileeffect = false
    self.isAttack = pms.isAttack or false
    self.isAssist = pms.isAssist or false
    self.isBack = pms.isBack or false

    local hero = pms.hero
    local skillcard = pms.skillcard
    self.hero = hero
    self.tileManager = hero.tileManager
    self.battleLogic = self.hero.bhlogic.battleLogic
    self.heroid = hero.bhlogic.avatarid
    local targets = pms.targets
    self.targets = targets
    self.skillcard = skillcard
    self.SkillId = pms.skillid
    local skinId = self.hero.bhlogic.skinid

    local filename = self.heroid .. "/"
    if self.isAttack then
        filename = filename .. pms.atkFile
    else
        filename = filename .. self.SkillId
    end

    

    self.concreteSkill = concreteSkill

    --logError(filename)
    local _go = nil
    local loadSuccess = function(go, fileName)
        go:SetActive(true)
        _go = go
        BattleUsed[fileName] = go
    end


    --场外机枪塔
    if self.heroid==42001 then
        --上边
        if self.hero.bhlogic.y <0 then
            filename=filename.."_xia"
        --下边
        elseif self.hero.bhlogic.y >= self.hero.bhlogic.tileManager.gridy  then
            filename=filename.."_shang"
        --左右两边
        else
            filename=filename.."_you"
        end
        self.isTileeffect = true
    end

    local loadSkillFile = function(fileName, onfaild)
        if BattlePreLoad[fileName] then
            loadSuccess(BattlePreLoad[fileName], fileName)
        elseif BattleUsed[fileName] then
            loadSuccess(BattleUsed[fileName], fileName)
        else
            LuaResManager:loadSkillPrefab(
                fileName,
                function(_prefab)
                    if _prefab then
                        local go = newObject(_prefab)
                        -- GameObject.DontDestroyOnLoad(go);
                        go:SetActive(false)
                        loadSuccess(go, fileName)
                    else
                        if onfaild then
                            onfaild()
                        end
                    end
                end
            )
        end
    end




    if skinId ~= nil and tonumber(skinId) ~= 0 then
        loadSkillFile(filename.."_"..skinId, function()
            loadSkillFile(filename)
        end)
    else
        loadSkillFile(filename)
    end

    if _go then
        local effect_parent = hero.gameObject.transform
        if self.isTileeffect then
            local tile_view = hero.bhlogic:getMyTile()
            tile_view = tile_view.view;
            effect_parent = tile_view.transform
        end
        _go.transform:SetParent(effect_parent)
        _go.transform.localScale = Vector3(1, 1, 1)
        _go.transform.localPosition = Vector3.zero
        if self.SkillId == 32001 then
            _go.transform.localPosition = Vector3(1.36,0.41,0)
        end

        self._go = _go
        self.gameObject = _go
        self.transform = _go.transform
        self._transform = _go.transform

        self.skill_fx = SkillFx:New(self.transform, self)
    end

    self.hurtWait = false
    self.bulletWait = false
    self.bustWait = false
    return self
end
--音效，ACTGO显示
function SkillBase:Play(pms)
    self.skill_fx.ActGO:SetActive(true)

    local animname = nil
    local notPlayMusic = false
    if pms ~= nil then
        animname = pms.animname
        notPlayMusic = pms.nomusic or false
    end

    if not notPlayMusic then
        self.skill_fx:PlaySe()
    end

    self:doStartAnim(animname)
    self:initSkillDirc()

    self.skill_fx:LetsShakeAndFps()
end

--初始化技能朝向
function SkillBase:initSkillDirc()
    local skillpos = self:getSkillReleasePos()
    self:setSkillDirc(skillpos)
end

--设置技能朝向
function SkillBase:setSkillDirc(target)
    if target == nil or target.x == nil then
        return
    end

    local dirc = self.hero.initDir
    if target.x ~= self.hero.bhlogic.x then
        if target.x > self.hero.bhlogic.x then
            dirc = 1
        else
            dirc = -1
        end

        if not self:curIsPlayer1() then
            dirc = -1 * dirc
        end
    end

    if dirc == -1 then
        self.transform.localEulerAngles = Vector3(0, 180, 0)
    else
        self.transform.localEulerAngles = Vector3(0, 0, 0)
    end
end

--播放人物技能开始动画
function SkillBase:doStartAnim(animname)
    if animname == nil then
        animname = tostring(self.SkillId)
    end
    self:doSpineAnim(animname)
end
--人物播放动画
function SkillBase:doSpineAnim(animname, loop)
    if self.hero ~= nil then
        self.hero:doSpineAnim(animname, loop)
    end
end
--放大招效果 一直到cutin
function SkillBase:doFinalSkill(beforeCutin)
    self:SetBlack(true)
    self:doSpineAnim("victory")
    self.hero.SceneGo:SetActive(true)
    coroutine.start(
        function()
            self.skill_fx:makeFps()
        end, self.transform
    )

    if beforeCutin ~= nil then
        beforeCutin()
    end
    -- StartCoroutine(BattleController.Instance.makeBlur_Skill(u1.transform.position + new Vector3(0, 1f, 0)));
    coroutine.wait(0.5)
    self:doCutIn()
    coroutine.wait(1.0)
end
--cutin效果
function SkillBase:doCutIn(pms)
    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")

    SeManager.Instance:PlaySe("battle_ult")

    BattleScene.UltCloseUp:Show(
        nil,
        {spineid = self.heroid, skinid = self.hero.bhlogic.skinid, name = self.rolename},
        {skillId = self.SkillId, name = self.skillcard:getSkillName()}
    )
end
--大招结束
function SkillBase:doFinalEnd()
    self:SetBlack(false)
    self.hero.SceneGo:SetActive(false)
end
--通用展示爆破效果
function SkillBase:ShowBusts(onhurt, loopfunc, endfunc)
    local hitTarget = self:getHitTarget()
    if #hitTarget > 0 then
        for i, di in ipairs(hitTarget) do
            coroutine.start(
                function()
                    self.skill_fx:ShowBusts(self.hero, di)
                    if (i == #hitTarget) then
                        if (onhurt ~= nil) then
                            onhurt()
                        end
                    end
                end, self.transform
            )

            if loopfunc then
                loopfunc(di)
            end
        end
    else
        if (onhurt ~= nil) then
            onhurt()
        end
    end

    if endfunc then
        endfunc()
    end
end
--通用展示子弹
function SkillBase:ShowBullets(onhurt, loopfunc, endfunc, callback)
    local hitTarget = self:getHitTarget()
    if #hitTarget > 0 then
        for key, di in pairs(hitTarget) do
            coroutine.start(
                function()
                    self.skill_fx:ShowBullets(self.hero, di, callback)
                    if (key == #hitTarget) then
                        if (onhurt ~= nil) then
                            onhurt()
                        end
                    end
                end, self.transform
            )

            if loopfunc then
                loopfunc()
            end
        end
    else
        if (onhurt ~= nil) then
            onhurt()
        end
    end

    if endfunc then
        endfunc()
    end
end
--根据敌人位置角色方向
function SkillBase:SetHeroDirc(di)
    if di == nil then
        di = self:getSkillReleasePos()
    end

    if di == nil or di.x == nil then
        return self.hero.initDir
    end

    if self.hero.now_x == di.x then
        return self.hero.initDir
    end

    local dirc = 1
    local isLeft = self.hero.now_x < di.x
    if not self:curIsPlayer1() then -- 玩家不是P1
        isLeft = not isLeft
    end

    if isLeft then
        dirc = 1
    else
        dirc = -1
    end

    self.hero:SetDir(dirc)
    return dirc
end

function SkillBase:FindTransform(path)
    return self.transform:Find(path)
end

--获取技能子对象
function SkillBase:FindChildObject(path)
    local tr = self:FindTransform(path)
    if tr then
        return tr.gameObject
    else
        return nil
    end
end

--技能释放结束调用
function SkillBase:onPlayEnd()
    self.hero:SetDir(self.hero.initDir)
    self.skill_fx.ActGO:SetActive(false)
    self.skill_fx:ReturnCamaraPos()
    
    coroutine.wait(0.3)
    EventDispatcher.instance():dispatchEvent("UnLockUIMsg","SkillBase")
    coroutine.waitWhile(
        function()
            return self.bustWait
        end
    )

    coroutine.waitWhile(
        function()
            return self.bulletWait
        end
    )

    coroutine.waitWhile(handler(self, self.isHurtWait))

    local destroy_delay = 2
    if self.SkillId == 20013 then
        destroy_delay = 3
    end
    coroutine.wait(destroy_delay)
    self.skill_fx:Destroy()
    self._go:SetActive(false)
    
    -- destroy(self._go)
end

--[[
    @desc 获取释放技能后角色新的位置
    return 
]]
function SkillBase:getNewPosTile()
    for i, v in ipairs(self.targets) do
        if v:getCurrent() == nil or v:getCurrent() == self.hero.bhlogic then
            return v
        end
    end

    return self.hero.bhlogic:getMyTile()
end

-- 获取被打击的目标
function SkillBase:getHitTarget()
    local hitTarget = {}

    for i, v in ipairs(self.targets) do
        if v:getCurrent() ~= nil then
            table.insert(hitTarget, v)
        end
    end

    return hitTarget
end

--设置场景是否为黑
function SkillBase:SetBlack(isblack)
    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    BattleScene:SetBgDark(isblack)

end

function SkillBase:getSkillReleasePos()
    if self.isAttack then
        local target = self.targets[1]
        if target then
            return {x = target.x, y = target.y}
        else
            return {x = self.hero.now_x, y = self.hero.now_y}
        end
    else
        return {x = self.skillcard.x, y = self.skillcard.y}
    end
end

function SkillBase:getSkillReleaseUnitPos()
    local skillpos = self:getSkillReleasePos()
    return self.tileManager:getUnitPosWithXY(skillpos.x, skillpos.y)
end

function SkillBase:getSkillReleaseTilePos()
    local skillpos = self:getSkillReleasePos()
    local tile = self.tileManager:getTile(skillpos.x, skillpos.y)
    if tile ~= nil then
        return tile:getView():getPosition()
    else
        return nil
    end
end

function SkillBase:getSkillReleaseTile()
    local skillpos = self:getSkillReleasePos()
    return self.tileManager:getTile(skillpos.x, skillpos.y)
end

function SkillBase:getUnitPosWithXY(_x, _y)
    return self.tileManager:getUnitPosWithXY(_x, _y)
end

function SkillBase:curIsPlayer1()
    return self.tileManager:ImP1()
end

function SkillBase:setFanjiGo(isVisiable)
    if self.hero.FanjiGo then
        self.hero.FanjiGo:SetActive(isVisiable)
    end
end

function SkillBase:setCommonGo(isVisiable)
    if self.hero.CommonGo then
        self.hero.CommonGo:SetActive(isVisiable)
    end
end

--横向冲刺技能
function SkillBase:doChargeSkill(_newPos, _rushDelay, _rushSpd, callback)
    self.transform:DOScaleZ(1, 0):SetDelay(_rushDelay):OnComplete(
        funcToTweenAction(
            function()
                self.hero:PreBattleMoveToPos_Skill(_newPos, _rushSpd, callback)
            end
        )
    )
end

--自身展示buff(有些技能需要提前展示buff，所以单独拿出来做，不去等待onhurt中加buff)
function SkillBase:ShowBuff(buffcfg)
    self.hero:AddBuffEff(buffcfg)

    if buffcfg.autoDestroy ~= nil and buffcfg.autoDestroy > 0 then
        coroutine.start(
            function()
                coroutine.wait(buffcfg.autoDestroy)
                self.hero:RemoveBuffEff(buffcfg)
            end, self.transform
        )
        self:DelayRecycleBuff(buffcfg)
    end
end

--获取幻像位置
function SkillBase:getPhantomPosWithXY(_x, _y)
    local search = -1 --敌人传-1
    if self:curIsPlayer1() then
        search = 1
    end
    return self.battleLogic:getStayAbleTileWithXY(_x, _y, search)
end

--[[
    @desc: 生成幻像
    --@releaseFunc: 技能释放函数，传入幻像位置
	--@genfunc: 生成幻像函数
	--@delay: 生成幻像延迟
    @return:
]]
function SkillBase:genPhantom(releaseFunc, genfunc, delay)
    local skillPos = self:getSkillReleasePos()
    local phantomPos = self:getPhantomPosWithXY(skillPos.x, skillPos.y)


    if (releaseFunc ~= nil) then
        releaseFunc(phantomPos)
    end

    self.transform:DOScaleZ(1, 0):SetDelay(delay):OnComplete(
        funcToTweenAction(
            function()
                if genfunc ~= nil then
                    genfunc()
                    local p_tile = self.tileManager:getTile(phantomPos.x, phantomPos.y)
                    local phantom = p_tile:getCurrent()
                    if phantom then
                        local phantomView = phantom.view
                        if phantomView then
                            phantomView:AddBuffEff({prefab = "huanxiang"})
                        end
                    end
                end
            end
        )
    )
end

--[[
    @desc: 延迟执行动作
    --@scaledelay: DoScaleZ的第二个餐宿
	--@funcdelay: SetDelay的参数
	--@func: 需要执行的函数
    @return:
]]
function SkillBase:delayDo(scaledelay, funcdelay, func)
    if scaledelay == nil then
        scaledelay = 0
    end

    if funcdelay == nil then
        funcdelay = 0
    end

    self.transform:DOScaleZ(1, scaledelay):SetDelay(funcdelay):OnComplete(
        funcToTweenAction(
            function()
                if func ~= nil then
                    func()
                end
            end
        )
    )
end

function SkillBase:ShowBulletToPos(srcPos, desPos)
    coroutine.start(
        function()
            self.skill_fx:ShowBullets_ToPos(srcPos, desPos)
        end, self.transform
    )
end

function SkillBase:getFxRoot()
    local BattleScene = GameManager.instance():getInstanceByKey("BattleScene")
    return BattleScene.FxRoot
end

--[[
    @desc: 击退效果
    --@doDelay:执行延迟
	--@heroview:被击退的英雄
	--@time: 移动的时间
]]
function SkillBase:beatBack(doDelay, heroview, time)
    local bhlogic = heroview.bhlogic
    local toTile = bhlogic:getRepelTile(bhlogic.repel)
    self:delayDo(
        0,
        doDelay,
        function()
            heroview:BackToNewPos(toTile, time)
        end
    )
end

--[[
    @desc: 多段攻击 单段攻击到达位置时将hurtWait设置为false，恢复协程
    hurtFunc: onhurt 函数
    setHurtWait: 设置伤害协程等待
    onHurtEnd: 协程结束调用
    time:2019-02-21 20:16:07
    @return:
]]
function SkillBase:divideHurt(hurtFunc, setHurtWait, onHurtEnd)
    coroutine.start(
        hurtFunc,
        self.transform,
        function()
            return self:isHurtWait()
        end,
        setHurtWait,
        onHurtEnd
    )
end

function SkillBase:isHurtWait()
    return self.hurtWait
end

function SkillBase:MakeUnitMove(unit, offset, flytime, delay, onend, isDest)
    local transform = unit.transform
    if offset == nil then
        offset = Vector3(0, 0, 0)
    end
    local dest = transform.position + offset
    if isDest then
        dest = offset
    end
    transform:DOMove(dest, flytime):OnUpdate(handler(unit, unit.SyncHPPos)):SetDelay(delay):OnComplete(
        funcToTweenAction(
            function()
                EventDispatcher.instance():dispatchEvent("onUnitMoved", unit.bhlogic)
                if (onend ~= nil) then
                    onend()
                end
            end
        )
    )
end

function SkillBase:MoveSpeedBase(unit, dest, movespd, ease, onend)
    unit.transform:DOMove(dest, movespd):SetEase(ease):SetSpeedBased(true):OnUpdate(handler(unit, unit.SyncHPPos)):OnComplete(
        funcToTweenAction(
            function()
                EventDispatcher.instance():dispatchEvent("onUnitMoved", unit.bhlogic)
                if onend ~= nil then
                    onend()
                end
            end
        )
    )
end

function SkillBase:CheckCounterAndAssist()
    -- if self.bhlogic:canCounterattack() then
    if self.isBack then
        self.hero:MakeCounter()
    end

    -- if self.bhlogic:isAssistAtk() then
    if self.isAssist then
        self.hero:MakeAssist()
    end
end

function SkillBase:showHero(heroview, visiable)
    heroview:showAvatar(visiable)

    if heroview.bhlogic.isboss then
        heroview.hpItem.gameObject:SetActive(false)
    else
        heroview.hpItem.gameObject:SetActive(visiable)
    end

    if visiable == true then
        heroview:SetDir(heroview.initDir)
    end
end

function SkillBase:getSummon()
    return self.hero.bhlogic:getSummonHero()
end

function SkillBase:summonForcePlaySkill(summon, pms, onhurt, onend)
    local pms = {
        skillcard = self.skillcard,
        isSummon = true,
        targets = self.targets,
        hero = summon.view
    }
    summon.view:playReleaseSkillAnim(pms, onhurt, onend, true)
end

return SkillBase

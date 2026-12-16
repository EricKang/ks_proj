local SkillFx = {}

SkillFx.__index = SkillFx

local ObjectPool = import(".....Utils.ObjectPool")
local GameManager = import ".....Common.GameManager"

function SkillFx:New(transform, skillbase)
    local self = {}
    setmetatable(self, SkillFx)

    self.transform = transform
    self.skillbase = skillbase

    self.NeedButtleOffset = true
    self.ActGo = nil
    self.BustPoolList = {}
    self.BulletPoolList = {}

    self.bulletHit = 0 -- 已经命中的子弹
    self.bustHit = 0 --已经爆掉的爆点

    --挂在技能上的代码组件
    local fx = transform.gameObject:GetComponent("SkillFx")
    self.fx = fx
    if fx ~= nil then
        self.ske_delay = fx.ske_delay
        self.ske_time = fx.ske_time
        self.ske_dir = fx.ske_dir
        self.ske_num = fx.ske_num

        self.fps_delay = fx.fps_delay
        self.fps_time = fx.fps_time
        self.fps_num = fx.fps_num
    end

    self.tws = {}

    local t = transform:Find("Act")
    if t ~= nil then
        self.ActGO = t.gameObject
        self.ActGO:SetActive(false)

        self.sSound = self.ActGO:GetComponent("SkillSounds")
    end

    t = transform:Find("Bullet") --最上层Bullet
    if (t ~= nil) then
        self.bulletTr = t
        table.Clear(self.BulletPoolList)
        local t2 = nil
        for i = 1, t.childCount do
            t2 = t:GetChild(i - 1)
            t2.gameObject:SetActive(false);
            local template = newObject(t2.gameObject)
            template.transform:SetParent(t)
            local pool = ObjectPool:New(template, 15, t)
            table.insert(self.BulletPoolList, pool)
        end
    end

    t = transform:Find("Bust") --最上层Bust
    if (t ~= nil) then
        self.bustTr = t
        table.Clear(self.BustPoolList)
        local t2 = nil
        for i = 1, t.childCount do
            t2 = t:GetChild(i - 1)
            t2.gameObject:SetActive(false);
            local template = newObject(t2.gameObject)
            template.transform:SetParent(t)
            local pool = ObjectPool:New(template, 15, t)
            table.insert(self.BustPoolList, pool)
        end
    end

    return self
end

function SkillFx:angle_360(from_, to_)
    --两点的x、y插值
    local x = from_.x - to_.x
    local y = from_.y - to_.y

    --斜边长度
    local hypotenuse = math.sqrt(math.pow(x, 2) + math.pow(y, 2))

    --弧度
    local cos = x / hypotenuse
    local radian = math.acos(cos)

    --弧度算角度
    local angle = 180 / (math.pi / radian)

    if (y < 0) then
        angle = -1 * angle
    elseif (y == 0 and x < 0) then
        angle = 180
    end

    return angle
end

function SkillFx:ShowBullets(attacker, target, func)
    -- 有弹道
    if (#self.BulletPoolList > 0) then
        self.skillbase.bulletWait = true

        self.bulletHit = #self.BulletPoolList

        for j = 1, #self.BulletPoolList do
            local pool = self.BulletPoolList[j]
            coroutine.start(
                function()
                    self:ShowBullet(pool, attacker, target, func)
                end, self.transform
            )
        end
        coroutine.waitWhile(
            function()
                return self.bulletHit > 0
            end
        )
    end
end

function SkillFx:ShowBullet(pool, attacker, target, func)
    local g = pool:Get()
    g.transform:SetParent(self.bulletTr)
    g.transform.localPosition = Vector3.zero
    g.transform.localScale = Vector3.one
    local bullet = g.transform:GetChild(0).gameObject
    local bust = g.transform:GetChild(1).gameObject
    bullet:SetActive(false)
    bust:SetActive(false)

    local ad = g:GetComponent("AutoDeactive")
    local da = g:GetComponent("DotweenArgs")
    local delay = 0
    if ad then
        delay = ad.ActiveDelay
    end

    if delay < 0 then
        delay = 0
    end
    coroutine.wait(delay)

    bullet:SetActive(true)
    -- BattleController.hitMgr.MakeAnim(i==max);

    local offset = 0
    if self.NeedButtleOffset then
        offset = 0.8
    end

    g.transform.localPosition = Vector3(0, offset, 0)

    local p1 = attacker.gameObject.transform.position

    --当前目标没有被打死
    -- if target:getCurrent() ~= nil then
    local p2 = target:getUnitPos()

    local tw =
        g.transform:DOMove(target:getUnitPos() + Vector3(0, offset, 0), da.Speed):SetSpeedBased(true):SetEase(da.Ease):OnComplete(
        funcToTweenAction(
            function()
                if func then
                    func()
                end
            end
        )
    )

    coroutine.waitWhile(
        function()
            return tw:IsPlaying()
        end
    )
    -- else
    --     -- 如果已经被打死，直接执行func
    --     if func then
    --         func()
    --     end
    -- end

    bullet:SetActive(false)
    self.bulletHit = self.bulletHit - 1

    local ad = bust:GetComponent("AutoDeactive")
    local delay = 0
    if ad then
        delay = ad.ActiveDelay
    end

    if (delay < 0) then
        delay = 0
    end
    coroutine.wait(delay)
    bust:SetActive(true)

    coroutine.wait(ad.LifeTime)
    g.transform.localPosition = Vector3.zero
    pool:Put(g)
    if self.bulletHit <= 0 then
        self.skillbase.bulletWait = false
    end
end

--[[
    @desc: 显示爆炸bust效果
    --@attacker: 施术方 type: battleHeroView 
	--@target: 目标 type: tilelogic
    @return:
]]
function SkillFx:ShowBusts(attacker, target)
    if #self.BustPoolList > 0 then
        self.skillbase.bustWait = true

        self.bustHit = #self.BustPoolList
        --slice 切割处理
        -- local slice =
        --

        for k, pool in ipairs(self.BustPoolList) do
            coroutine.start(
                function()
                    self:ShowBust(pool, attacker, target)
                end, self.transform
            )
        end

        coroutine.waitWhile(
            function()
                return self.bustHit > 0
            end
        )
    end
end

function SkillFx:ShowBust(pool, attacker, target)
    local ads = pool.prefab:GetComponent("AutoDeactive")
    local delay = 0
    if ads then
        delay = ads.ActiveDelay
    end

    if delay < 0 then
        delay = 0
    end

    coroutine.wait(delay)

    -- BattleController.hitMgr.MakeAnim(i == max);

    if target:getCurrent() == nil then
        return
    end

    local g = pool:Get()
    if g == nil then
        return
    end

    if target:getCurrent() ~= nil then
        g.transform:SetParent(target:getCurrent().view.transform, false)
        g.transform.eulerAngles = Vector3(0, 0, 0)
    end
    self.bustHit = self.bustHit - 1

    -- UnitJO ujo = AssetMgr.UnitDic[u1.Unit.UnitID];
    if (ads.isNeedHitAnim) then
    end

    local ad = g:GetComponent("AutoDeactive")
    -- coroutine.wait(ad.LifeTime)
    if ad then
        local leftTime = ad.LifeTime or 0
        coroutine.wait(leftTime)
    end

    pool:Put(g)
    if self.bustHit <= 0 then
        self.skillbase.bustWait = false
    end
end

function SkillFx:ShowBullets_ToPos(pos1, des)
    if #self.BulletPoolList > 0 then
        self.skillbase.bulletWait = true
        self.bulletHit = #self.BulletPoolList
        for i, pool in ipairs(self.BulletPoolList) do
            coroutine.start(
                function()
                    self:ShowBullets_ToPos_Concrete(pool, pos1, des, i, #self.BulletPoolList - 1)
                end, self.transform
            )
        end
        coroutine.waitWhile(
            function()
                return self.bulletHit > 0
            end
        )
    end
end

function SkillFx:ShowBullets_ToPos_Concrete(pool, pos1, des, index, max)
    local g = pool:Get()
    g.transform:SetParent(self.bulletTr)
    g.transform.localPosition = Vector3.zero
    g.transform.localScale = Vector3.one
    local bullet = g.transform:GetChild(0).gameObject
    local bust = g.transform:GetChild(1).gameObject
    bullet:SetActive(false)
    bust:SetActive(false)

    local ad = g:GetComponent("AutoDeactive")
    local da = g:GetComponent("DotweenArgs")
    local delay = ad.ActiveDelay
    if delay < 0 then
        delay = 0
    end
    coroutine.wait(delay)

    bullet:SetActive(true)
    -- BattleController.hitMgr.MakeAnim(i==max);

    g.transform.localPosition = Vector3(0, 0.8, 0)

    local anlge = self:angle_360(des, pos1)
    bullet.transform.eulerAngles = Vector3(0, 0, angle)

    local tw = g.transform:DOMove(des + Vector3(0, 0.8, 0), da.Speed):SetSpeedBased(true):SetEase(da.Ease)

    coroutine.waitWhile(
        function()
            return tw:IsPlaying()
        end
    )

    bullet:SetActive(false)

    self.bulletHit = self.bulletHit - 1

    local ad = bust:GetComponent("AutoDeactive")
    local delay = 0
    if ad then
        delay = ad.ActiveDelay
    end
    if delay < 0 then
        delay = 0
    end

    coroutine.wait(delay)

    bust:SetActive(true)

    coroutine.wait(ad.LifeTime)

    g.transform.localPosition = Vector3.zero
    pool:Put(g)
    if self.bulletHit == 0 then
        self.skillbase.bulletWait = false
    end
end

function SkillFx:MakeSkeFx(ii)
    -- if (LG.GB.Instance.LockShakeAndFps) then
    --     return
    -- end
    if self.fx == nil then
        return
    end

    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(self.ske_delay[ii]):OnComplete(
        funcToTweenAction(
            function()
                self:ShakeCamera(self.ske_dir[ii], self.ske_num[ii], self.ske_time[ii])
            end
        )
    )
    table.insert(self.tws, tw)
end

function SkillFx:MakeFpsFx(ii)
    if self.fx == nil then
        return
    end

    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(self.fps_delay[ii]):OnComplete(
        funcToTweenAction(
            function()
                if UnityEngine.Application.isEditor and IS_EDITING == true then
                else
                    UnityEngine.Time.timeScale = self.fps_num[ii]
                end

                local tw2 =
                    self.transform:DOScaleZ(1, self.fps_time[ii]):OnComplete(
                    funcToTweenAction(
                        function()
                            local battleScene = GameManager.instance():getInstanceByKey("BattleScene")
                            if UnityEngine.Application.isEditor and IS_EDITING == true then
                            else
                                UnityEngine.Time.timeScale = battleScene.TimeScale
                                SeManager.Instance:SetSkillSePitch(UnityEngine.Time.timeScale)
                            end
                        end
                    )
                )
                table.insert(self.tws, tw2)
            end
        )
    )

    table.insert(self.tws, tw)
end

function SkillFx:ShakeCamera(dir, shakeNum, time)
    if shakeNum == nil then
        shakeNum = 0.08
    end

    if time == nil then
        time = 0.5
    end
    -- if (LG.GB.Instance.LockShakeAndFps) then
    --     return
    -- end
    local battleScene = GameManager.instance():getInstanceByKey("BattleScene")
    local bgCam = battleScene.BGCam
    ShakeManager.ShakeObj(bgCam.gameObject, time, dir, shakeNum)
    if self.tw_ShakeCamera ~= nil then
        self.tw_ShakeCamera:Kill()
        bgCam.transform.position = Vector3(0, 0, -19.4)
        bgCam.fieldOfView = Cam3DFieldOfView
    end

    self.tw_ShakeCamera =
        self.transform:DOScaleZ(1, 0):SetDelay(time):OnComplete(
        funcToTweenAction(
            function()
                bgCam.transform.position = Vector3(0, 0, -19.4)
                bgCam.fieldOfView = Cam3DFieldOfView
            end
        )
    )
end

function SkillFx:LetsShakeAndFps()
    if self.fx == nil then
        return
    end

    for i = 1,self.ske_dir.Count do
        self:MakeSkeFx(i-1)
    end

    for i = 1,self.fps_delay.Count do
        self:MakeFpsFx(i-1)
    end
end

function SkillFx:PlaySe()
    if self.sSound ~= nil then
        self.sSound:PlaySe()
    end
end

function SkillFx:makeFps(t)
    if t == nil then
        t = 0.325
    end

    if UnityEngine.Application.isEditor and IS_EDITING == true then
    else
        UnityEngine.Time.timeScale = 0.45
        SeManager.Instance:SetSkillSePitch(UnityEngine.Time.timeScale)
        coroutine.wait(t)
        local battleScene = GameManager.instance():getInstanceByKey("BattleScene")
        UnityEngine.Time.timeScale = battleScene.TimeScale
        SeManager.Instance:SetSkillSePitch(UnityEngine.Time.timeScale)
    end
end

function SkillFx:Destroy()
    for i, v in ipairs(self.BulletPoolList) do
        v:Clear()
    end

    for i, v in ipairs(self.BustPoolList) do
        v:Clear()
    end
end

function SkillFx:ReturnCamaraPos()
    local battleScene = GameManager.instance():getInstanceByKey("BattleScene")
    battleScene:ClearCritiCamera()

    local bgCam = battleScene.BGCam
    local uiCam = battleScene.UICam
    if not battleScene.isBigMap then
        bgCam.transform.position = Vector3(0, 0, -19.4)
        uiCam.transform.position = Vector3(0, 0, -10)
    end
    
    bgCam.fieldOfView = Cam3DFieldOfView
    
    uiCam.orthographicSize = 5
end

return SkillFx

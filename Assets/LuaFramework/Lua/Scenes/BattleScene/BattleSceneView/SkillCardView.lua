local SkillCardView = {}

SkillCardView.__index = SkillCardView
local EventDispatcher = import "....Common.EventDispatcher"
local UnitConfig = import "Config.UnitConfig"

function SkillCardView:New(bs,_prefab, parentTransform, skillinfo)
    -- body
    local self = {}
    setmetatable(self, SkillCardView)

    self.battleScene=bs;
    self._prefab = _prefab
    self.parentTransform = parentTransform
    self.skillInfo = skillinfo

    self:createGo(self, _prefab, parentTransform)

    return self
end

function SkillCardView:createGo(obj, _prefab, parentTransform)
    local out_go = GameObject.New("SkillClone")
    out_go.transform:SetParent(parentTransform)

    out_go.transform.localPosition = Vector3.zero
    out_go.transform.localScale = Vector3.one

    local _go = newObject(_prefab)
    _go.transform:SetParent(out_go.transform)

    _go:SetActive(true)
    _go.transform.localPosition = Vector3.zero
    _go.transform.localScale = Vector3.one

    self.IsUlt=false;
    self.IsCom=false;
    self.HeroId=0;
    self.SkinId=0;
    self.Sid = 0

    self.disable_bg = _go.transform:Find("down/disable_bg")
    self.isEnemyCard = false;
    self.element=_go.transform:Find("down/element"):GetComponent("Image");--头像
    self.head=_go.transform:Find("down/head/img"):GetComponent("Image");--头像
    self.icon=_go.transform:Find("down/icon"):GetComponent("Image");--技能图标

    self.bg1 = _go.transform:Find("down/bg1").gameObject  --角色技能
    self.bg2 = _go.transform:Find("down/bg2").gameObject  --通用技能
    self.bg3 = _go.transform:Find("down/bg3").gameObject  --君临技能
    
    self.mainBg =  _go.transform:Find("down/mainBg").gameObject
    self.mainBg:SetActive(false)
    self.img_bg1 =  _go.transform:Find("down/bg1"):GetComponent("Image")
    self.img_bg2 =  _go.transform:Find("down/bg2"):GetComponent("Image")
    self.img_bg3 =  _go.transform:Find("down/bg3"):GetComponent("Image")



    self.costBg1 = _go.transform:Find("down/costBg1").gameObject  --非君临费用框
    self.costBg2 = _go.transform:Find("down/costBg2").gameObject  --君临费用框

    self.nameBg1 = _go.transform:Find("down/nameBg1").gameObject    --普通技能
    self.nameBg2 = _go.transform:Find("down/nameBg2").gameObject    --君临

    self.t_skillName1 = _go.transform:Find("down/name2"):GetComponent("Text");
    self.t_skillName2 = _go.transform:Find("down/name1"):GetComponent("Text");



    --费用物体
    self.t_cost = _go.transform:Find("down/costNum"):GetComponent("Text");

    --无法使用物体
    self.go_cantUse1 = _go.transform:Find("down/cantUse").gameObject;

    self.go_light = _go.transform:Find("down/light").gameObject
    self.img_light = self.go_light:GetComponent("Image")
    self.go_arrow = _go.transform:Find("down/arrow").gameObject
    self.go_arrow:SetActive(false)

    local jb = _go:GetComponent("JButton")
    jb:SetOnClickLuaCallback(
        function()
            obj:onClick()
        end
    )
    jb:SetOnDragStartLuaCallback(handler(obj, obj.onDragStart))
    jb:SetOnDragingLuaCallback(handler(obj, obj.onDraging))
    jb:SetOnDragEndLuaCallback(handler(obj, obj.onDragEnd))
    jb:SetOnLongPressDownLuaCallback(handler(obj, obj.onLongPressDown))
    jb:SetOnLongPressUpCallback(handler(obj, obj.onLongPressUp))
    jb:SetOnTouchDownActionLuaCallback(handler(obj, obj.onCardTouchDown))
    jb:SeOnTouchUpActionLuaCallback(handler(obj, obj.onCardTouchUp))
    
    -- self.refreshCostListener = G_EventDispatcher:addEvent("refreshCost", handler(self, self.onRefreshCostMsg))

    self.go_shifang = _go.transform:Find("down/shifang").gameObject
    self.go_shifang:SetActive(false)
    self.go_light = _go.transform:Find("down/light").gameObject

    self.go = out_go
    self.inner_go = _go
    self.tr_down = _go.transform:Find("down")
    self.transform = obj.go.transform

    self.tws = {}
    self.tws3 = {}
end

function SkillCardView:onClick()
    --UnityEngine.Debug.Log("SkillCardView:onClick()");

    if self.onclickdelegate ~= nil then
        self.onclickdelegate(self)
    end
end

function SkillCardView:onDragStart()
    if self.ondragstartdelegate ~= nil then
        self.ondragstartdelegate(self)
    end
end

function SkillCardView:onCardTouchDown()
    if self.ontouchdowndelegate ~= nil then
        self.ontouchdowndelegate(self)
    end
end
function SkillCardView:onCardTouchUp()
    if self.ontouchupdelegate ~= nil then
        self.ontouchupdelegate(self)
    end
end


function SkillCardView:onDraging()
    if self.skillInfo:IsOpen() then
        self.skillInfo:hideSelf()
    end
    if self.ondragingdelegate ~= nil then
        self.ondragingdelegate(self)
    end
end

function SkillCardView:onDragEnd()
    if self.ondragenddelegate ~= nil then
        self.ondragenddelegate(self)
    end
end

function SkillCardView:onLongPressDown( )
    if self.longPressDownDelegate then
        self.longPressDownDelegate(self.HeroId,self.Sid,self.isFinal,self.IsCom,self.SkillId, self.SkinId , self)
    end
end

function SkillCardView:onLongPressUp()
    if self.longPressUpDelegate then
        self.longPressUpDelegate()
    end
end
--非选中状态
function SkillCardView:normalState()
    self.go_light:SetActive(false)
    self.go_arrow:SetActive(false) 
end
--选中状态
function SkillCardView:selectState()
    self.go_light:SetActive(true)
    self.go_arrow:SetActive(true) 
end

--弹起状态，可以使用
function SkillCardView:popState()
    self.inner_go.transform.localPosition = Vector3(0, 0, 0)    
end
--下压状态，不能使用
function SkillCardView:pushState()
    self.inner_go.transform.localPosition = Vector3(0, -15, 0) 
end

--播放技能卡片动画
function SkillCardView:playReleaseAnim(onend)
    -- body
    EventDispatcher.instance():dispatchEvent("LockUIMsg","playReleaseAnim") --锁定UI 操作
    self:MakeRelease()

    local pms = {
        heroName=UnitConfig.instance():getUnitNameWithId(self.HeroId),
        cost=self.skill_card:getCost(),
        title=self.skill_card:getSkillName(),
        content=self.skill_card:getSkillDesc(),
        isFinal=self.IsUlt,
        isCom=self.IsCom,
        head=self.head.sprite,
        icon=self.icon.sprite,
        skinid=self.SkinId,
        heroid=self.HeroId,
        sid = self.Sid,
        skillid = self.skill_card.id,
        isUse = true
    }

    --todo 
    self.skillInfo:UserCard(
        self.transform.localPosition,
        pms,
        function()
            EventDispatcher.instance():dispatchEvent("UnLockUIMsg","playReleaseAnim") --锁定UI 操作
            onend()
        end
    )
end

function SkillCardView:MakeRelease()
    self.go_shifang:SetActive(false)
    self.go_shifang:SetActive(true)
end

function SkillCardView:cardEnter(delay)
    self.go:SetActive(true)

    for k, v in ipairs(self.tws) do
        v:Kill()
    end

    --SeManager.Instance:PlaySe("battle_gacha2");
    table.Clear(self.tws)

    local tw = nil
    tw = self.tr_down:DOAnchorPosY(-177, 0)
    table.insert(self.tws, tw)
    tw = self.tr_down:DOAnchorPosY(-35 + 5, 0.067):SetDelay(delay)
    table.insert(self.tws, tw)
    tw = self.tr_down:DOAnchorPosY(-35, 0.067):SetDelay(delay + 0.067)
    table.insert(self.tws, tw)
end

function SkillCardView:reset(skill_card, delay, isRestart, endFunc)
    self.transform.gameObject:SetActive(true)

    self.skill_card = skill_card
    self.skill_card.view = self


    self.IsUlt=skill_card.isUT;
    self.IsCom=skill_card.isCom;
    self.HeroId=0;
    self.SkinId=0;
    self.Sid = 0
    self.SkillId = skill_card.cfg.id
    local releaser = skill_card:getOrgReleaseTarget()
    if releaser ~= nil then
        if releaser.id~=nil then
            self.HeroId=releaser.id;
        end
        if releaser.skinid~=nil then
            self.SkinId=releaser.skinid;
        end
        if releaser.sid ~= nil then
            self.Sid = releaser.sid
        end
    end

    self.t_cost.text =tostring(self.skill_card:getCost()) ;
    self.t_skillName1.text = self.skill_card:getSkillName();
    self.t_skillName2.text = self.skill_card:getSkillName();
    
    self.t_skillName1.gameObject:SetActive(not skill_card.isUT);
    self.t_skillName2.gameObject:SetActive(skill_card.isUT);

    self.head.gameObject:SetActive(false);
    self.icon.gameObject:SetActive(false);
    self.icon.transform.localScale = Vector3(0.4, 0.4, 1);
    self.icon.transform.localPosition = Vector3(32.1, -6.2, 0);
    
    self.bg1:SetActive(false)
    self.bg2:SetActive(false)
    self.bg3:SetActive(false)
    self.mainBg:SetActive(false)

    self.costBg1:SetActive(false)
    self.costBg2:SetActive(false)

    self.nameBg1:SetActive(false)
    self.nameBg2:SetActive(false)

    self.element.sprite=DD.SkillAtlas["attr_"..self.skill_card:getSkillElement()];

    if self.IsUlt then
        --大招
        self.img_bg3.sprite = DD.SkillAtlas["charSkillBg_"..self.skill_card:getSkillElement()]
        self.mainBg:SetActive(true)
        self.bg3:SetActive(true)
        
        self.costBg2:SetActive(true)
        self.nameBg2:SetActive(true)
        self.head.gameObject:SetActive(true);
        self.head.color = Color(1, 1, 1, 1);

        if self.Sid>0 then
            local skin="";
            if self.SkinId>0 then
                skin = "_"..tostring(self.SkinId);
            end
            local headImg = "ss_"..tostring(self.Sid)..skin;
            if self.battleScene.HeroAtlas and self.battleScene.HeroAtlas:ContainsKey(headImg) then
                self.head.sprite=self.battleScene.HeroAtlas:get_Item(headImg); 
            end
        end

    else
        self.costBg1:SetActive(true)

        self.icon.gameObject:SetActive(true); 
        local icon = self.skill_card:getSkillIcon()
        if self.battleScene.SkillAtlas and self.battleScene.SkillAtlas:ContainsKey(icon) then
            self.icon.sprite=self.battleScene.SkillAtlas:get_Item(icon); 
        end
        if self.IsCom then
            --通用技能
            self.mainBg:SetActive(false)
            self.nameBg1:SetActive(true)
            self.img_bg2.sprite = DD.SkillAtlas["attrBg_"..self.skill_card:getSkillElement()]
            self.bg2:SetActive(true)
            self.icon.transform.localScale = Vector3(0.8, 0.8, 1);
            self.icon.transform.localPosition = Vector3(0, 12, 0);
            
        else
            --普通技能
            self.img_bg1.sprite = DD.SkillAtlas["attrBg_"..self.skill_card:getSkillElement()]
            self.mainBg:SetActive(false)
            self.bg1:SetActive(true)
            self.nameBg1:SetActive(true)
            self.head.gameObject:SetActive(true);
            self.head.color = Color(1, 1, 1, 0.6);

            if tonumber(self.Sid) > 0 then
                local skin="";
                if self.SkinId>0 then
                    skin = "_"..tostring(self.SkinId);
                end
                local headImg = "ss_"..tostring(self.Sid)..skin;
                if self.battleScene.HeroAtlas and self.battleScene.HeroAtlas:ContainsKey(headImg) then
                    self.head.sprite=self.battleScene.HeroAtlas:get_Item(headImg); 
                end
            end

        end
    end

    if isRestart == nil then
        isRestart = false
    end

    self:ChangeCard(isRestart, delay, endFunc)
end

function SkillCardView:ChangeCard(isRestart, delay, endFunc)
    if not isRestart then
        self:getNewCard(delay, endFunc)
    end
end

--pvp 敌人的卡的状态
function SkillCardView:setPvpDisable()
    self.disable_bg.gameObject:SetActive(true);
    self.isEnemyCard = true
end

--非PVP 下的卡的状态
function SkillCardView:setPvpEnable()
    self.disable_bg.gameObject:SetActive(false);
    self.isEnemyCard = false
end


function SkillCardView:getNewCard(delay, endFunc)
    local transform = self.transform
    local aimPos = self.transform.localPosition
    aimPos.y = -42

    for k, v in ipairs(self.tws3) do
        v:Kill()
    end

    table.Clear(self.tws3)

    local tw = nil

    --SeManager.Instance:PlaySe("battle_gacha2");
    self.transform.localScale = Vector3(4, 4, 4)
    self.transform.localEulerAngles = Vector3(62.7, 126.7, -112)
    self.transform.localPosition = Vector3(888, 541, aimPos.z)

    tw = transform:DORotate(Vector3(46, 212, -2), 0.1):SetDelay(delay)
    table.insert(self.tws3, tw)
    tw = transform:DORotate(Vector3(32, 246, 28), 0.1):SetDelay(0.1 + delay)
    table.insert(self.tws3, tw)
    tw = transform:DORotate(Vector3(0, 283, 30), 0.133):SetDelay(0.2 + delay)
    table.insert(self.tws3, tw)
    tw = transform:DORotate(Vector3(-10, 300, 20), 0.033):SetDelay(0.333 + delay)
    table.insert(self.tws3, tw)
    tw = transform:DORotate(Vector3(0, 360, 0), 0.133):SetDelay(0.367 + delay)
    table.insert(self.tws3, tw)

    tw = transform:DOScale(Vector3(1, 1, 1), 0.5):SetDelay(delay)
    table.insert(self.tws3, tw)

    tw = transform:DOLocalMove(aimPos, 0.5):SetDelay(delay)
    table.insert(self.tws3, tw)

    local pos3 = Vector3(aimPos.x, -300, aimPos.z)
    local pos4 = Vector3(aimPos.x, -280, aimPos.z)
    tw = transform:DOLocalMove(pos3, 0.067):SetDelay(0.667 + delay)
    table.insert(self.tws3, tw)
    tw = transform:DOLocalMove(pos4, 0.133):SetDelay(0.733 + delay)
    table.insert(self.tws3, tw)

    transform:DOScaleZ(1, 0.9 + delay):OnComplete(
        funcToTweenAction(
            function()
                if endFunc ~= nil then
                    endFunc()
                end
                self:KillAllTweens()
            end
        ))
end

function SkillCardView:KillAllTweens()
    local transform = self.transform
    transform.localScale = Vector3(1, 1, 1)
    transform.localEulerAngles = Vector3(0, 0, 0)
    for i, v in ipairs(self.tws3) do
        v:Kill()
    end
    table.Clear(self.tws3)
end

function SkillCardView:onuse()
    self.go:SetActive(true)
    if self.refreshCostListener ~= nil then
        self.refreshCostListener = G_EventDispatcher:addEvent("refreshCost", handler(self, self.onRefreshCostMsg))
    end
end

function SkillCardView:unuse()
    self.go:SetActive(false)
    if self.refreshCostListener then
        G_EventDispatcher:removeEvent(self.refreshCostListener.ename, self.refreshCostListener.el)
    end
    self.refreshCostListener = nil
end

function SkillCardView:Clone()
    local cloneObj = clone(self)
    cloneObj:createGo(cloneObj, self._prefab, self.parentTransform)
    return cloneObj
end

function SkillCardView:setEnable()
    if self.skill_card then
        self:SetGrey(not self.skill_card:isEnable())
    end
end

function SkillCardView:SetGrey(b)
    self.go_cantUse1:SetActive(b)
end

function SkillCardView:onRefreshCostMsg()
    if self.skill_card then
        self.t_cost.text = self.skill_card:getCost()
    end
end

function SkillCardView:onDestroy()
    -- destroy(self.go)
    if self.refreshCostListener then
        G_EventDispatcher:removeEvent(self.refreshCostListener.ename, self.refreshCostListener.el)
    end
end

return SkillCardView

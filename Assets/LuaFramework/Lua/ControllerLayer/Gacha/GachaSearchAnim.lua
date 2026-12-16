local AsyncUI = require("Utils.AsyncUI")
local GachaSearchAnim = {}

GachaSearchAnim.__index = GachaSearchAnim

local LuaResManager = require("Utils.LuaResManager")
local GachaSearchItem = import("..Gacha.GachaSearchItem")
local GachaSearchInfo = import("..Gacha.GachaSearchInfo")

local MapCir = import("..Gacha.MapCir")

local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local CardPoolDic = require "Config.CardPoolConfig"
local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local ItemDic = require "Config.ItemDic"

local GachaResultController = import("..Gacha.GachaResultController")

local GachaListController = import "..Gacha.GachaListController"

function GachaSearchAnim:New(cfg, gachaType, parentTransform, onfinished, onfinishallclick, onretry, isretry, onloadcomplete)
    local self = {}
    setmetatable(self, GachaSearchAnim)
    self.cfg = cfg
    self.gachaType = gachaType
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onfinishallclick = onfinishallclick
    self.onretry = onretry
    self.isretry = isretry
    self._uiClass = GachaSearchAnim
    return AsyncUI.begin(self, "ControllerLayer.Gacha.GachaSearchAnim", AsyncUI.pack(cfg, gachaType, parentTransform, onfinished, onfinishallclick, onretry, isretry), onloadcomplete)
end

function GachaSearchAnim:preload(oncomplete)
    AsyncUI.preload(self, {
        "Effect/UI/GachaController/GachaEffectController",
        "UI/Cover/blankborder",
        "UI/Gacha/mapCir",
        "UI/GachaMask/GachaMask",
        "UI/GachaMaskSearchPos/GachaMaskSearchPos"
    }, oncomplete)
end

function GachaSearchAnim:afterpreload(cfg, gachaType, parentTransform, onfinished, onfinishallclick, onretry, isretry)
    DD.CanClickBackBtn = false



    self.isPlayingGacha = false
    self.Tws = {}
    self.onfinished = onfinished
    self.onfinishallclick = onfinishallclick
    self.onretry = onretry
    self.isretry = isretry
    self.parent = parentTransform
    self.cfg = cfg
    self.gachaType = gachaType
    --GachaEffectController
    self.effect_camera = nil

    self.CardPoolDic = CardPoolDic.instance()
    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()
    self.ItemJoDic = ItemDic.instance()

    self.GachaMaskPrefab = nil
    LuaResManager:loadRes(
        "GachaMask",
        "GachaMask",
        AsyncUI.action(function(_prefab)
            self.GachaMaskPrefab = _prefab
        end, true, false)
    )
    self.GachaMaskSearchPrefab = nil
    LuaResManager:loadRes(
        "GachaMaskSearchPos",
        "GachaMaskSearchPos",
        AsyncUI.action(function(_prefab)
            self.GachaMaskSearchPrefab = _prefab
        end, true, false)
    )

    if self.isretry then
        self:onEnterEnd()
    else
        LuaResManager:loadRes(
            "Gacha",
            "GachaEffectController",
            AsyncUI.action(function(_prefab)
                local _go = newObject(_prefab)
                --self.gameObject = _go
                --self.transform = _go.transform
                self.effect_camera = _go
                _go.transform:SetParent(parentTransform)
                _go.transform.localPosition = Vector3.zero
                _go.transform.localScale = Vector3.one
            end, true, false)
        )

        SeManager.Instance:PlaySe("ui_gacha_enter")

        coroutine.start(
            AsyncUI.action(function()
                if not AsyncUI.wait(0.5) then return end

                --self:afterRateEnd()

                local _goMask = newObject(self.GachaMaskPrefab)
                --self.gameObject = _go
                --self.transform = _go.transform
                _goMask.transform:SetParent(self.parent)
                _goMask.transform.localPosition = Vector3.zero
                _goMask.transform.localScale = Vector3.one

                destroy(self.effect_camera)

                local gachaenter = _goMask.transform:Find("GachaEnter")
                local ld = gachaenter.gameObject:GetComponent("LuaDelegateBehavior")

                --英文版适配
                if isENChannel() then
                    if getCurrentLan() == "English" then
                        self.tr_bg2 =  _goMask.transform:Find("GachaEnter/center/b6")
                        self.tr_bg2.transform.localPosition = Vector3(-90, self.tr_bg2.transform.localPosition.y, 0)
                    end
                end

                ld:AddFrameEvent(
                    "onAnimEnd",
                    AsyncUI.action(function()
                        self:onEnterEnd()
                    end, true, false)
                )
                self.goMask = _goMask
                --[[
            coroutine.step(30);
            
            destroy(_goMask)

            local _goMaskSearch = newObject(self.GachaMaskSearchPrefab)
            _goMaskSearch.transform:SetParent(self.parent)
            _goMaskSearch.transform.localPosition = Vector3.zero
            _goMaskSearch.transform.localScale = Vector3.one
            ]]
            end, true, false),
            self.transform
        )
    end

    return self

end

function GachaSearchAnim:onEnterEnd()
    return AsyncUI.run(function()
    if not self.isretry then
        destroy(self.goMask)
    end

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:onBackClick()
        end, true, false)
    )

    DD.CanClickBackBtn = true

    local _goMaskSearch = newObject(self.GachaMaskSearchPrefab)
    _goMaskSearch.transform:SetParent(self.parent)
    _goMaskSearch.transform.localPosition = Vector3.zero
    _goMaskSearch.transform.localScale = Vector3.one

    self.transform = _goMaskSearch.transform

    self.UIObjsCanvas = Util.FindChild(_goMaskSearch.transform, "UIObjs"):GetComponent("CanvasGroup")
    -- copyBlackBorder(Util.FindChild(_goMaskSearch.transform, "UIObjs"));
    self.uiobjs_alpha = 1

    local tokens = self.cfg.Tokens
    if self.gachaType == 1 then
        tokens = self.cfg.Tokens1
    elseif self.gachaType == 10 then
        tokens = self.cfg.Tokens10
    end

    local Items = tokens
    self.Cur2 =
        CurControllerLayer:New(
        GameObject.Instantiate(DD.Cur),
        _goMaskSearch.transform:Find("SearchPos/UIObjs/title"),
        AsyncUI.action(function()
            --self.Cur2:RefeshTitle()
            --self.gameObject:SetActive(true)
        end, true, false),
        AsyncUI.action(function()
            --self:onBackHomeBtnClick()
        end, true, false),
        Items,
        5,
        AsyncUI.action(function()
            --self.gameObject:SetActive(false)
        end, true, false)
    )
    self.Cur2:ShowAddBtn(false)

    --self.GachaResultController = GachaResultController:New(getRootPos(), handler(self, self.MakeGachaDelay), handler(self, self.OnSkipClick))
    --[[self.GachaResultController = GachaResultController:New(getRootPos(), function ()

    end, function ()

    end)]]
    self.skipBtn = Util.FindChild(_goMaskSearch.transform, "skipBtn"):GetComponent("JButton")
    self.skipBtn.gameObject:SetActive(false)

    local ld = _goMaskSearch:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
    self.ld = ld

    local backbtn = Util.FindChild(_goMaskSearch.transform, "backBtn2"):GetComponent("JButton")
    backbtn:SetOnClickLuaCallback(handler(self, self.onBackClick))

    local backHome2 = Util.FindChild(_goMaskSearch.transform, "backHome2"):GetComponent("JButton")
    backHome2:SetOnClickLuaCallback(handler(self, self.onBackHomeClick))

    --backHome2

    local gachaBtn = Util.FindChild(_goMaskSearch.transform, "gachaBtn"):GetComponent("JButton")
    gachaBtn:SetOnClickLuaCallback(handler(self, self.onGachaClick))

    self.gachaBtnCanvas = gachaBtn.gameObject:GetComponent("CanvasGroup")

    self.rect_map = Util.FindChild(_goMaskSearch.transform, "map"):GetComponent("RectTransform")
    self.rect_mapLine = Util.FindChild(_goMaskSearch.transform, "mline"):GetComponent("RectTransform")

    self.ps1 = self.transform:Find("SearchPos/ps1").gameObject
    self.ps2 = self.transform:Find("ps2").gameObject
    self.ps1:SetActive(false)
    self.ps2:SetActive(false)
    self.searchPos = self.transform:Find("SearchPos")

    self.gachaSearchItems_oldPos = {}
    self.gachaSearchItems = {}
    for i = 1, 10 do
        local gsi = GachaSearchItem:Init(Util.FindChild(_goMaskSearch.transform, "GachaSearchItem" .. i), self.rect_map)
        table.insert(self.gachaSearchItems_oldPos, gsi.transform.localPosition)
        table.insert(self.gachaSearchItems, gsi)
    end

    for i = 1, #self.gachaSearchItems do
        self.gachaSearchItems[i].transform.localPosition = self.gachaSearchItems_oldPos[i]
        self.gachaSearchItems[i]:Hide()
    end

    self.lunpan = Util.FindChild(_goMaskSearch.transform, "Lunpan").gameObject
    self.lunpan1 = Util.FindChild(self.lunpan.transform, "lunpanL").gameObject
    self.lunpan2 = Util.FindChild(self.lunpan.transform, "lunpanR").gameObject

    self.l1 = Util.FindChild(self.lunpan.transform, "l1"):GetComponent("Image")
    self.l2 = Util.FindChild(self.lunpan.transform, "l2"):GetComponent("Image")

    self.lunpanL = Util.FindChild(self.lunpan1.transform, "lunpan"):GetComponent("Image")
    self.lunpanR = Util.FindChild(self.lunpan2.transform, "lunpan"):GetComponent("Image")
    self.Lpos = Util.FindChild(self.lunpan1.transform, "npos"):GetComponent("Text")
    self.Rpos = Util.FindChild(self.lunpan2.transform, "spos"):GetComponent("Text")
    self.lunpananim = Util.FindChild(_goMaskSearch.transform, "Lunpan"):GetComponent("Animator")

    self.GSInfoParent = Util.FindChild(_goMaskSearch.transform, "searchinfoParent")

    self.GSInfo = GachaSearchInfo:Init(Util.FindChild(_goMaskSearch.transform, "searchinfo"))
    self.GSInfo:Show(false)

    self.Npos1 = Util.FindChild(_goMaskSearch.transform, "Npos1"):GetComponent("Text")
    self.Spos1 = Util.FindChild(_goMaskSearch.transform, "Spos1"):GetComponent("Text")

    self.Npos2_1 = Util.FindChild(_goMaskSearch.transform, "Npos2_1"):GetComponent("Text")
    self.Spos2_2 = Util.FindChild(_goMaskSearch.transform, "Spos2_2"):GetComponent("Text")

    self.tr_grids = Util.FindChild(_goMaskSearch.transform, "Grid")

    --[[
    self.rect_map = Util.FindChild(_goMaskSearch.transform, "map"):GetComponent("RectTransform")
    self.rect_mapLine = Util.FindChild(_goMaskSearch.transform, "mline"):GetComponent("RectTransform")
    ]]
    self.PressThreshold = 0.1
    self.pTick = 0

    self.sl_length_dir = 0
    self.sl_length = 0
    self.sl_length_min = 0.1
    self.sl_length_max = 0.2
    self.sl_length_spd = 0.005
    self.sl = Util.FindChild(_goMaskSearch.transform, "sl"):GetComponent("Image")

    self.anim = Util.FindChild(_goMaskSearch.transform, "SearchPos"):GetComponent("Animator")
    self.anim:SetInteger("state", 1)
    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim.enabled = true
            end, true, false)
        )
    ):Play()

    local ranges = {}
    table.insert(ranges, Vector4(200, 566, 180, 466))
    table.insert(ranges, Vector4(-566, -200, 180, 466))
    table.insert(ranges, Vector4(-566, -200, -466, -180))
    table.insert(ranges, Vector4(200, 566, -466, -180))
    table.insert(ranges, Vector4(-200, 200, -180, 180))
    LuaResManager:loadRes(
        "Gacha",
        "mapCir",
        AsyncUI.action(function(_prefab)
            self.go_mapDir = newObject(_prefab)
            self.go_mapDir:SetActive(false)
            self.go_mapDir.transform:SetParent(self.transform)
        end, true, false)
    )
    self.go_mapDirs = {}
    for i = 1, 5 do
        local go = newObject(self.go_mapDir)
        go.transform:SetParent(self.rect_map)
        go.transform.localScale = Vector3(1, 1, 1)
        self.go_mapDir.transform.localPosition = Vector3.zero
        go.transform:GetComponent("RectTransform").localPosition = Vector3(math.random(ranges[i].x, ranges[i].y), math.random(ranges[i].z, ranges[i].w), 0)
        local mapCir = MapCir:SetItem(go)
        local size = math.random(150, 300)
        table.insert(self.go_mapDirs, mapCir)
        go:SetActive(false)
    end

    self.map_scale1 = 1.5
    self.map_scale2 = 4

    self.rect_map.pivot = Vector2(0.5, 0.5)
    self.rect_map.localEulerAngles = Vector3(0, 0, 0)
    self.rect_map.localScale = Vector3(self.map_scale1, self.map_scale1, 1)
    self.rect_map.localPosition = Vector2(-227, 418)

    if isENChannel() then
        local curLan = getCurrentLan()
        if curLan == "English" then
            local num = 900
            local screenwidth = UnityEngine.Screen.width
            local screenheight = UnityEngine.Screen.height

            local pct = screenwidth / screenheight
            local num = 900

            local width = pct * 720
            local tmp = (width - 1280) / 2.0
            num = 900 - tmp
            self.rect_map.localPosition = Vector2(num, 50)
        elseif curLan == "Chinese" then
            self.rect_map.localPosition = Vector2(-569, 296)
        elseif curLan == "Thai" then
            self.rect_map.localPosition = Vector2(254, 390)
        end
    end

    self:UpdatePos(self.rect_map.localPosition)

    Util.FindChild(_goMaskSearch.transform, "sliderposbg"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowLunpan()
        end, true, false)
    )
    self.isshowlunpan = false
    self.lunpananim:SetInteger("state", 0)
    --self:CloseLunpan();

    end)
end

function GachaSearchAnim:onBackClick()
    if self.isPlayingGacha then
        return
    end
    --删除一个返回键
    DD:DelOneBackBtn()
    self.onfinished()
    destroy(self.transform.gameObject)
end
function GachaSearchAnim:onBackHomeClick()
    if self.isPlayingGacha then
        return
    end

    --删除所有返回键
    DD:EmptyBackBtn()
    destroy(self.transform.gameObject)
    self.onfinishallclick()
end

function GachaSearchAnim:onGachaClick()
    --print 'onGachaClick';
    if self.isPlayingGacha then
        return
    end

    if self.gachaBtnCanvas.alpha ~= 1 then
        return
    end

    self.GSInfoParent.gameObject:SetActive(false)

    self.isPlayingGacha = true
    FinishBox:closeMe()
    GBIns:gacha(
        {type = self.gachaType, pool = self.cfg.id},
        AsyncUI.action(function(obj)
            --DOTween.To(() => canvasGroup.alpha, x => canvasGroup.alpha = x, 1, 2);
            --self.UIObjsCanvas:DOFade(0, 0.3)
            --self.uiobjs_alpha = 0;
            self.UIObjsCanvas.alpha = 0
            self.ld:SetOnUpdateDelegate(nil)
            self.Cur2.gameObject:SetActive(false)
            --self.searchTitleGo:SetActive(true)
            self.gachaResult = obj.rewards

            --动态卡池概率的变化
            self.old_dynamic_num = obj.old_dynamic_num
            self.new_dynamic_num = obj.new_dynamic_num

            self.herolist = {}
            self.dresslist = {}
            for i, v in ipairs(self.gachaResult) do
                if v < 20000 then
                    local id = v
                    if id > 10000 then
                        table.insert(self.herolist, id)
                    else
                        local itJo = self.ItemJoDic:getItemCfgWithId(id)
                        local hJo = self.UnitJoDic:getCfgWithId(itJo.value)
                        if hJo then
                            table.insert(self.herolist, hJo.id)
                        end
                    end
                end
            end

            for i, v in ipairs(obj.dress) do
                local dress = GBIns:getDressById(v.id)
                table.insert(self.dresslist, dress)
            end

            if obj.ex_rewards ~= nil then
                self.exRewards = {}
                for k, v in pairs(obj.ex_rewards) do
                    self.exRewards.itemId = tonumber(k)
                    self.exRewards.count = tonumber(v)
                end
            end

            self:Gogacha()
        end, true, false),
        AsyncUI.action(function(msg)
            FinishBox:openMe()
            self.isPlayingGacha = false
            logError("失败")
        end, true, false)
    )
end

function GachaSearchAnim:Gogacha()
    self.GSInfo:Show(false)

    if self.gachaType == 1 then
        SeManager.Instance:PlaySkillSe("ui_gacha_1")

        self.gachaSearchItems[1].transform.localPosition = self.gachaSearchItems_oldPos[1] - self.rect_map.localPosition / self.map_scale1
        self:ShowGachaItem(1)
    else
        -- SeManager.Instance:PlaySkillSe("ui_gacha_10")
        SeManager.Instance:PlaySe("ui_gacha_10_start")

        for i = 1, #self.gachaSearchItems do
            self.gachaSearchItems[i].transform.localPosition = self.gachaSearchItems_oldPos[i] - self.rect_map.localPosition / self.map_scale1
            self:ShowGachaItem(i)
        end
    end

    for k, v in pairs(self.go_mapDirs) do
        v.gameObject:SetActive(false)
    end

    self.rect_map.pivot = Vector2(0.5, 0.5)
    self.rect_map.localEulerAngles = Vector3(0, 0, 0)
    self.rect_map.localScale = Vector3(self.map_scale1, self.map_scale1, 1)



    local pos_x = self.rect_map.localPosition.x
    local pos_y = self.rect_map.localPosition.y

    local img_w = self.rect_map.sizeDelta.x * self.map_scale1
    local img_h = self.rect_map.sizeDelta.y * self.map_scale1

    local pivot_x = (img_w / 2 - pos_x) / img_w
    local pivot_y = (img_h / 2 - pos_y) / img_h

    self.rect_map.pivot = Vector2(pivot_x, pivot_y)

    local new_pos_x = (0.5 - pivot_x) * img_w
    local new_pos_y = (0.5 - pivot_y) * img_h
    -- self.rect_map.localPosition = self.rect_map.localPosition - Vector2(new_pos_x, new_pos_y);
    self.rect_map.localPosition = Vector3.zero

    local tw = self.rect_map:DOScale(Vector3(1, 1, 1), 0.067):SetEase(Ease.OutQuad)
    table.insert(self.Tws, tw)
    local tw = self.rect_map:DOScale(Vector3(self.map_scale2 * 0.9, self.map_scale2 * 0.9, 1), 1.43):SetEase(Ease.OutQuad):SetDelay(0.067)
    table.insert(self.Tws, tw)

    local tw = self.rect_map:DOScale(Vector3(self.map_scale2 * 0.9, self.map_scale2, 1), 0.83):SetEase(Ease.OutQuad):SetDelay(1.5)
    table.insert(self.Tws, tw)
    local tw = self.rect_map:DOLocalRotate(Vector3(0, 0, -50), 1.5):SetEase(Ease.Linear)
    table.insert(self.Tws, tw)
    local tw = self.rect_map:DOLocalRotate(Vector3(60, 0, -50), 0.833):SetEase(Ease.OutQuad):SetDelay(1.167)
    table.insert(self.Tws, tw)

    self.anim:SetInteger("state", 4)

    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim.enabled = true
            end, true, false)
        )
    ):Play()

    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(1.5):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:MakeGachaDelay_eff()
            end, true, false)
        )
    )
    table.insert(self.Tws, tw)

    --local skipBtn = Util.FindChild(self.transform, "skipBtn"):GetComponent("JButton")
    self.skipBtn.gameObject:SetActive(true)

    self.skipBtn.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:ShowGachaList()
        end, true, false)
    )
end

function GachaSearchAnim:MakeGachaDelay_eff()
    local delay = 0.5
    local delayAdd = 0
    for i = 1, self.gachaType, 1 do
        local rare = 3
        local Gr = self.gachaResult[i]
        if Gr > 10000 and Gr < 20000 then
            local hJo = self.UnitJoDic:getCfgWithId(Gr)
            rare = hJo.rarity
        elseif Gr > 20000 then
            local dress = GBIns:getDressById(Gr)
            local djo = self.DressJoDic:getDressById(dress.did)
            rare = djo.rarity
        else
            local itemCfg = ItemDic.instance():getItemCfgWithId(Gr)
            if itemCfg then
                if itemCfg.type == 5 then
                    local fragId = itemCfg.Inners[1].id
                    local itJo = ItemDic.instance():getItemCfgWithId(fragId)
                    local hid = itJo.value
                    local hJo = self.UnitJoDic:getCfgWithId(hid)
                    if hJo then
                        rare = hJo.rarity
                    end
                else
                    local hid = itemCfg.value
                    local hJo = self.UnitJoDic:getCfgWithId(hid)
                    if hJo then
                        rare = hJo.rarity
                    end
                end
            end
        end

        local addtime_after = 0.25
        local delayAdd = 0.5

        local addtime_before = 0
        -- local ii = i + 1
        -- if ii < 10 then
        --     local rare2 = 3
        --     local Gr2 = self.gachaResult[i]
        --     if Gr2 > 10000 and Gr2 < 20000 then
        --         local hJo = self.UnitJoDic:getCfgWithId(Gr)
        --         rare2 = hJo.rarity
        --     end

        --     if Gr2 > 20000 then
        --         local dress = GBIns:getDressById(Gr)
        --         local djo = self.DressJoDic:getDressById(dress.did)
        --         rare2 = djo.rarity
        --     end
        -- end

        delay = addtime_before + delay
        self:ShowFinal(i, delay, rare)
        delay = addtime_after + delay
    end

    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(delay + delayAdd + 0.5):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.gachaIndex = 0
                self:MakeGachaDelay(0)
            end, true, false)
        )
    )

    table.insert(self.Tws, tw)
end

function GachaSearchAnim:MakeGachaDelay()
    return AsyncUI.run(function()
    if self.gachaType == 1 then
        if self.gachaIndex >= 1 then
            self:ShowGachaList()
            return
        end
    end
    if self.gachaType == 10 then
        if self.gachaIndex >= 10 then
            self:ShowGachaList()
            return
        end
    end

    self.gachaIndex = self.gachaIndex + 1

    if self.gachaIndex == 1 then
        self.ps1:SetActive(false)
        self.ps2:SetActive(false)
        self.ps1:SetActive(true)
        self.ps2:SetActive(true)

        SeManager.Instance:PlaySe("ui_gacha_flash")

        self.searchPos.localScale = Vector3(1, 1, 1)
        local tw =
            self.searchPos:DOScale(Vector3(1, 1, 1), 1.4):SetDelay(0.4):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    --self.go_GachaPos:SetActive(false)
                    --self:Hide(true)


                    self.GachaResultController = AsyncUI.new(GachaResultController, getRootPos(), handler(self, self.MakeGachaDelay), handler(self, self.OnSkipClick))
    self.transform.gameObject:SetActive(false)
                    self.GachaResultController:SetInfo(self.gachaResult[self.gachaIndex])
                end, true, false)
            )
        )
        table.insert(self.Tws, tw)
    else


        self.GachaResultController = AsyncUI.new(GachaResultController, getRootPos(), handler(self, self.MakeGachaDelay), handler(self, self.OnSkipClick))
    self.transform.gameObject:SetActive(false)
        self.GachaResultController:SetInfo(self.gachaResult[self.gachaIndex])
    end
    --[[]]

    end)
end
function GachaSearchAnim:OnSkipClick()
    self:ShowGachaList()
end

function GachaSearchAnim:ShowGachaList()
    return AsyncUI.run(function()
    self.isPlayingGacha = false
    if #self.Tws ~= 0 then
        for i, v in ipairs(self.Tws) do
            v:Kill()
        end
    end
    self.Tws = {}

    --self:Hide(false)
    self.CanSkip = false

    SeManager.Instance:PlaySe("gacha_result")

    FinishBox:openMe()



    AsyncUI.new(GachaListController, self.cfg, self.gachaType, self.gachaResult, self.exRewards, self.parent, AsyncUI.action(function()
            self:onBackClick()
            --[[GBIns:getIsGetShiliReward(function(obj)
        end ,NOP)   ]]
        end, true, false), AsyncUI.action(function()
            self:onBackClick()
            self.onretry() --再来一次
        end, true, false), self.old_dynamic_num, self.new_dynamic_num)
    self.transform.gameObject:SetActive(false)

    --[[
    self.go_gachaCardList:SetActive(true)
    self.AgainGachaBtn.gameObject:SetActive(true)
    self.backBtn3.position = self.btnOrgPos
    local cfg = CardPoolDic.instance():getCfgWithId(self.poolIndex)
    if not string.IsNullOrEmpty(cfg.enable_times) and GBIns:getPoolCountById(cfg.id) >= tonumber(cfg.enable_times) then
        self.AgainGachaBtn.gameObject:SetActive(false)
        self.backBtn3.position = self.btnCenterPos
    end

    if self.exRewards ~= nil and self.exRewards.itemId ~= nil then
        local curItem = self.Cur3:getCurItemByItemid(self.exRewards.itemId)
        if curItem then
            self.exRewardsGo:SetActive(true)
            self.exRewardsGo.transform:SetParent(curItem.transform)
            self.exRewardsGo.transform.localPosition = Vector3(0, -46, 0)
            self.exRewardsGo.transform.localScale = Vector3(1, 1, 1)
            self.exRewardsNum.text = ""..self.exRewards.count
        else
            self.exRewardsGo:SetActive(false)
        end
        self.exRewards = nil
    else
        self.exRewardsGo:SetActive(false)
    end

    self.anim_list:SetInteger("state", 1)
    self.anim_list.enabled = false
    self.anim_list:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            function()
                self.anim_list.enabled = true
                --OnShowGachaList
                EventDispatcher.instance():dispatchEvent("OnShowGachaList")
            end
        )
    ):Play()
    ]]

    end)
end

function GachaSearchAnim:ShowFinal(index, delay, rare)
    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(delay):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.gachaSearchItems[index]:CloseFinal(rare)

                --OnShowGachaList
            end, true, false)
        )
    )
    table.insert(self.Tws, tw)
end

function GachaSearchAnim:ShowGachaItem(i)
    local tw =
        self.transform:DOScaleZ(1, 0):SetDelay(0.3 + 0.15 * i):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.gachaSearchItems[i]:Show(3)
            end, true, false)
        )
    )
    table.insert(self.Tws, tw)
end

function GachaSearchAnim:onUpdate()
    self.UIObjsCanvas.alpha = self.UIObjsCanvas.alpha + ((self.uiobjs_alpha - self.UIObjsCanvas.alpha) / 4)

    if self.isPlayingGacha then
        return
    end
    self:UpdateSl()

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.movepos = self.rect_map.localPosition - UnityEngine.Input.mousePosition
        self.OldPos = self.rect_map.localPosition

        if not self.ismove then
            self.ismove = true
            self.anim:SetInteger("state", 2)
            self.anim.enabled = false
            self.anim:Update(0)
            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.anim.enabled = true
                    end, true, false)
                )
            ):Play()
        end
    end
    --[[
    if UnityEngine.Input.GetMouseButtonUp(0) then
        self.anim:SetInteger("state", 3)
        self.anim.enabled = false
        self.anim:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                function()
                    self.anim.enabled = true
                end
            )
        ):Play()
        self.ismove = false
    end]]
    --按下移动

    if UnityEngine.Input.GetMouseButton(0) then
        --记录鼠标按下的位置
        local p = UnityEngine.Input.mousePosition + self.movepos
        if self.isshowlunpan then
            local ww = UnityEngine.Screen.width
            local move = p.y - self.OldPos.y
            if UnityEngine.Input.mousePosition.x > ww / 6 and UnityEngine.Input.mousePosition.x < ww / 6 * 5 then
                -- p = UnityEngine.Input.mousePosition + self.movepos
            elseif UnityEngine.Input.mousePosition.x <= ww / 6 then
                self.lunpanL.transform.eulerAngles = Vector3.forward * move
                p.x = move * 0.5 + p.x
                p.y = self.OldPos.y
            elseif UnityEngine.Input.mousePosition.x >= ww / 6 * 5 then
                self.lunpanR.transform.eulerAngles = Vector3.forward * move
                p.y = move * 0.5 + p.y
                p.x = self.OldPos.x
            end
        else
            p = UnityEngine.Input.mousePosition + self.movepos
        end
        --p = UnityEngine.Input.mousePosition + self.movepos

        local screenwidth = UnityEngine.Screen.width
        local screenheight = UnityEngine.Screen.height

        local pct = screenwidth / screenheight
        local org_pct = pct
        local num = 900

        local width = pct * 720
        local tmp = (width - 1280) / 2.0
        num = 900 - tmp

        if p.x < -1 * num then
            p.x = -1 * num
        end
        if p.x > num then
            p.x = num
        end
        if p.y < -750 then
            p.y = -750
        end
        if p.y > 750 then
            p.y = 750
        end

        p.x = tonumber(string.format("%.1f", p.x))
        p.y = tonumber(string.format("%.1f", p.y))

        self:UpdatePos(p)

        self.rect_map.localPosition = p
        self.rect_mapLine.localPosition = Vector2(p.x * 0.2, -1.2)

        self.GSInfo:Show(false)
    end
    --[[]]
    if UnityEngine.Input.GetMouseButtonUp(0) then
        --if not (self.isshowlunpan)   then
        for i, v in ipairs(self.go_mapDirs) do
            if v:GetDisType(self.rect_map.localPosition) == 4 then
                -- self.GB.Es:SetActive(false);
                self.GSInfo:SetInfo(v)
                self.rect_map.transform:DOLocalMove(v.rect3, 0.2, false):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self.anim:SetInteger("state", 3)
                            self.anim.enabled = false
                            self.anim:Update(0)
                            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                funcToTweenAction(
                                    AsyncUI.action(function()
                                        self.anim.enabled = true
                                    end, true, false)
                                )
                            ):Play()
                            --self.GB.Es:SetActive(true)
                            self.GSInfo:Show(true)
                        end, true, false)
                    )
                ):Play()
            end
        end
        --end

        if not (self.IsChange) and not (self.isSearched) and self.ismove then
            self.anim:SetInteger("state", 3)
            self.anim.enabled = false
            self.anim:Update(0)
            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.anim.enabled = true
                    end, true, false)
                )
            ):Play()
        end

        self.ismove = false
    end
    --]]
end

function GachaSearchAnim:CheckWarning(mapPos)
    self.pTick = Time.deltaTime + self.pTick
    if self.pTick > self.PressThreshold then
        self.pTick = 0

        self.sl_length_spd = 0.005
        self.sl_length_min = 0.1
        self.sl_length_max = 0.2

        local isFind = false
        for k, v in pairs(self.go_mapDirs) do
            local type = v:GetDisType(mapPos)
            if type > -1 then
                self.IsWarning = true
                self.NowmapPos = v
                isFind = true
                if not self.isenter then
                    self.anim:SetInteger("state", 7)
                    self.anim.enabled = false
                    self.anim:Update(0)
                    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                self.anim.enabled = true
                            end, true, false)
                        )
                    ):Play()
                    self.transform:DOScaleZ(1, 0):SetDelay(0.4):OnComplete(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                self.anim:SetInteger("state", 8)
                                self.anim.enabled = false
                                self.anim:Update(0)
                                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                    funcToTweenAction(
                                        AsyncUI.action(function()
                                            self.anim.enabled = true
                                        end, true, false)
                                    )
                                ):Play()
                            end, true, false)
                        )
                    )
                end
                self.isenter = true
                -- self.anim:SetBool("isenter", true);
                v.gameObject:SetActive(true)

                if type == 0 then
                    self.sl_length_spd = 0.018
                    self.sl_length_min = math.random(0.28, 0.32)
                    self.sl_length_max = math.random(0.38, 0.42)
                elseif type == 1 then
                    self.sl_length_spd = 0.016
                    self.sl_length_min = math.random(0.48, 0.52)
                    self.sl_length_max = math.random(0.58, 0.62)
                elseif type == 2 then
                    self.sl_length_spd = 0.014
                    self.sl_length_min = math.random(0.68, 0.72)
                    self.l_length_max = math.random(0.78, 0.82)
                elseif type == 3 then
                    self.IsChange = true
                    self.sl_length_spd = 0.012
                    if not self.isSearched then
                        self.sl_length_min = math.random(0.88, 0.92)
                        self.sl_length_max = 1
                        self.isSearched = true
                        self.anim:SetInteger("state", 6)
                        self.anim.enabled = false
                        self.anim:Update(0)
                        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                            funcToTweenAction(
                                AsyncUI.action(function()
                                    self.anim.enabled = true
                                end, true, false)
                            )
                        ):Play()
                        self.transform:DOScaleZ(1, 0):SetDelay(1.2):OnComplete(
                            funcToTweenAction(
                                AsyncUI.action(function()
                                    self.sl_length_dir = 0
                                    self.sl_length = 0
                                    self.sl_length_min = 0.1
                                    self.sl_length_max = 0.2
                                    self.sl_length_spd = 0.005
                                    v:MakeLock(mapPos, tonumber(self.Npos1.text), tonumber(self.Spos1.text))
                                    self.GSInfo:SetInfo(v)
                                    self.transform:DOScaleZ(1, 0):SetDelay(0.4):OnComplete(
                                        funcToTweenAction(
                                            AsyncUI.action(function()
                                                self.anim:SetInteger("state", 5)
                                                self.anim.enabled = false
                                                self.anim:Update(0)
                                                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                                    funcToTweenAction(
                                                        AsyncUI.action(function()
                                                            self.anim.enabled = true
                                                            self.isSearched = false
                                                            self.IsChange = false
                                                        end, true, false)
                                                    )
                                                ):Play()
                                            end, true, false)
                                        )
                                    )
                                end, true, false)
                            )
                        )
                    end
                end
                break
            end
        end

        if not isFind then
            for k, v in pairs(self.go_mapDirs) do
                if not v.IsLock then
                    v.gameObject:SetActive(false)
                end
            end
        end
    end

    if self.NowmapPos ~= nil and self.NowmapPos:GetDisType(mapPos) == -1 and self.isenter then
        self.anim:SetInteger("state", 2)
        self.anim.enabled = false
        self.anim:Update(0)
        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.anim.enabled = true
                end, true, false)
            )
        ):Play()
        self.ismove = true
        self.isenter = false
        self.IsWarning = false
    end
end

function GachaSearchAnim:UpdatePos(mapPos)
    self:CheckWarning(mapPos)
    local x = (mapPos.x * 10) / 10.0
    local y = (mapPos.y * 10) / 10.0
    self.Npos1.text = "" .. x
    self.Spos1.text = "" .. y

    self.Npos2_1.text = "" .. x
    self.Spos2_2.text = "" .. y

    self.Lpos.text = "" .. x
    self.Rpos.text = "" .. y
end

function GachaSearchAnim:UpdateSl()
    --变长
    if self.sl_length_dir == 0 then
        self.sl_length = self.sl_length + self.sl_length_spd
        if self.sl_length >= self.sl_length_max then
            self.sl_length_dir = 1
            self.sl_length = self.sl_length_max
        end
        self.sl.fillAmount = self.sl_length
    end
    --变短
    if self.sl_length_dir == 1 then
        self.sl_length = self.sl_length - self.sl_length_spd
        if self.sl_length <= self.sl_length_min then
            self.sl_length_dir = 0
            self.sl_length = self.sl_length_min
        end
        self.sl.fillAmount = self.sl_length
    end
end

function GachaSearchAnim:ShowLunpan()
    if self.isshowlunpan then
        self.lunpananim:SetInteger("state", 2)
        self.lunpananim.enabled = false
        self.lunpananim:Update(0)

        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.lunpananim.enabled = true
                end, true, false)
            )
        ):Play()

        self.isshowlunpan = false
        self.GSInfo:Show(false)
    else
        SeManager.Instance:PlaySe("gacha_lunpan")

        self.lunpananim:SetInteger("state", 1)
        self.lunpananim.enabled = false
        self.lunpananim:Update(0)

        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.lunpananim.enabled = true
                end, true, false)
            )
        ):Play()

        self.isshowlunpan = true
    end
end

function GachaSearchAnim:CloseLunpan()
    self.lunpananim:SetInteger("state", 2)
    self.lunpananim.enabled = false
    self.lunpananim:Update(0)

    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.lunpananim.enabled = true
            end, true, false)
        )
    ):Play()

    self.isshowlunpan = false
    self.GSInfo:Show(false)
end


AsyncUI.install(GachaSearchAnim, "ControllerLayer.Gacha.GachaSearchAnim", 8, true)
return GachaSearchAnim

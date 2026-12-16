local AsyncUI = require("Utils.AsyncUI")
local GachaCharInfo = {
    heroId = 0
}

GachaCharInfo.__index = GachaCharInfo

local UnitConfig = require "Config.UnitConfig"
local BattleData = require "Scenes.BattleScene.BattleData"
local TeamSelectSkill = import("..Char.TeamSelectSkill")
local LuaResManager = require("Utils.LuaResManager")
local GuidePreviewItem = import ("ControllerLayer.Guide.GuidePreviewItem");

function GachaCharInfo:New(parent, gachaController, onBack, onloadcomplete)
    local self = {}
    setmetatable(self, GachaCharInfo)
    self.parent = parent
    self.gachaController = gachaController
    self.onBack = onBack
    self._uiClass = GachaCharInfo
    return AsyncUI.begin(self, "ControllerLayer.Gacha.GachaCharInfo", AsyncUI.pack(parent, gachaController, onBack), onloadcomplete)
end

function GachaCharInfo:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/TwoStage/GachaCharInfo"
    }, oncomplete)
end

function GachaCharInfo:afterpreload(parent, gachaController, onBack)



    self.onBack = onBack
    self.gachaController = gachaController

    LuaResManager:loadRes(
        "TwoStage",
        "GachaCharInfo",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)

            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)

            local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
        end, true, false)
    )

    self.img_move = self.transform:Find("Move/img"):GetComponent("Image")
    self.img_move2 = self.transform:Find("Move/img2"):GetComponent("Image")
    self.img_atk = self.transform:Find("Atk/img"):GetComponent("Image")
    self.img_atk2 = self.transform:Find("Atk/img2"):GetComponent("Image")

    self.skills = {}
    local go_ms = self.transform:Find("skill/finalskill").gameObject
    local ms = TeamSelectSkill:New(go_ms, true)
    table.insert(self.skills, ms)
    local go_s1 = self.transform:Find("skill/skill1").gameObject
    local s1 = TeamSelectSkill:New(go_s1, false)
    table.insert(self.skills, s1)
    local go_s2 = self.transform:Find("skill/skill2").gameObject
    local s2 = TeamSelectSkill:New(go_s2, false)
    table.insert(self.skills, s2)

    local btnBack = self.transform:Find("title/backBtn"):GetComponent("JButton")
    btnBack:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackClick()
        end, true, false)
    )

    self.skinRoot = self.transform:Find("skinMask")
    self.qRoot = self.transform:Find("Qbg")
    self.qRoot:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onQheroClick))
    self.desc = self.transform:Find("Desc"):GetComponent("Text")
    self.img_job = self.transform:Find("jobImg"):GetComponent("Image")
    self.img_element = self.transform:Find("element"):GetComponent("Image")
    self.img_rarity = self.transform:Find("rarityImg"):GetComponent("Image")
    self.nameTxt = self.transform:Find("name"):GetComponent("Text")

    --左下角预览
    self.NowIndex = self.transform:Find("HeroListInfo/nowindex"):GetComponent("Text")
    self.IndexNum = self.transform:Find("HeroListInfo/num"):GetComponent("Text")
    self.PreviewList = {}
    for i=1,14 do
        local go = GuidePreviewItem:SetItem(self.transform:Find("HeroListInfo/heros/heroItem" .. i), AsyncUI.action(function ( )
            
            self.index=i;
            self:changeInfo( 0)

            --[[
            if i == 1 then
                self:changeInfo(-1)
            elseif i == 3 then
                self:changeInfo(1)
            end
            ]]


        end, true, false))
        table.insert( self.PreviewList, go ) 
    end

    for k, v in pairs(self.PreviewList) do
        v:SetNull()
    end

    if gachaController then
        -- self.transform:Find("btnPractice"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onPracticeClick))
    end

    self.index = 0
    self:show(false)
    return self

end

function GachaCharInfo:onBackClick()
    if self.gachaController== nil then
        destroy(self.gameObject);
    else
        self:show(false)
    end
    if self.onBack ~= nil then
        self.onBack()
    end
end

function GachaCharInfo:onQheroClick( )
    if self.qSpine ~= nil then
        local actionName = {"attack", "run", "victory", "fail"}
        local unitJo = UnitConfig.instance():getHeroCfgById(self.heroId)
        if unitJo then
            table.insert(actionName, unitJo.Skills[1])
            table.insert(actionName, unitJo.Skills[2])
            table.insert(actionName, unitJo.ult)
        end

        local anim = tostring(actionName[math.random(#actionName)])
        if self.qSpine.skeleton.Data:FindAnimation(anim) then
            if anim ~= "run" then
                local te2 = self.qSpine.state:SetAnimation(0, anim, false);
                te2:ClearComplete();
                te2.Complete =
                    te2.Complete +
                    Util.ToSpineEntryDelegate(
                        AsyncUI.action(function(_te)
                            local te3 = self.qSpine.state:SetAnimation(0, "idle", true);
                            te3:ClearComplete();
                        end, true, false)
                    )
            else
                self.qSpine.state:SetAnimation(0, anim, true);
            end
        else
            self:onQheroClick()
        end
    end
end

function GachaCharInfo:show(b, heroArr)
    if heroArr == nil or #heroArr == 0 then
        b = false
    end
    self.gameObject:SetActive(b)
    if b then
        self.index = 1
        self.heroArr = {}
        for k, v in pairs(heroArr) do
            if UnitConfig.instance():getCfgWithId(v) then
                table.insert( self.heroArr, tonumber(v))
            end
        end

        self.onlyone = #heroArr == 1


        for i = 1, #self.PreviewList do
            self.PreviewList[i]:SetNull()
        end

        for i = 1, #self.heroArr do
            local hid = tonumber(self.heroArr[i])
            if hid ~= nil and hid > 0 then
                self.PreviewList[i]:SetIcon(1, hid)
            else
                self.PreviewList[i]:SetNull()
            end
        end

        self.IndexNum.text = "/" .. #heroArr

        self:refreshInfo(tonumber(heroArr[1]))
    else
        self.heroArr = {}
        self.index = 0
        self.heroId = 0
    end
end

function GachaCharInfo:refreshInfo(heroId)
    if heroId == 0 or heroId == nil then
        return
    end
    local heroJo = UnitConfig.instance():getCfgWithId(heroId)
    if heroJo then
        self.heroId = tonumber(heroId)
        self.img_job.sprite = DD.Atlas["b" .. heroJo.job]
        self.img_element.sprite =DD.SkillAtlas["attr_" .. heroJo.element]
        self.img_rarity.sprite = DD.Atlas["rare" .. (heroJo.rarity - 2)]
        self.nameTxt.text = heroJo.name
        self.desc.text = heroJo.short_desc

        self.skills[1]:SetSkill(heroJo.ult, heroJo.id, nil)
        local ss = string.split(heroJo.active, "|")
        self.skills[2]:SetSkill(ss[1], heroJo.id, nil)
        self.skills[3]:SetSkill(ss[2], heroJo.id, nil)

        self.img_move.sprite = DD.Atlas["mov_" .. heroJo.move]
        self.img_move2.sprite = DD.Atlas["mov_" .. heroJo.move]
        self.img_atk.sprite = DD.Atlas["atk_" .. heroJo.job]
        self.img_atk2.sprite = DD.Atlas["atk_" .. heroJo.job]
        self.img_move:SetNativeSize()
        self.img_move2:SetNativeSize()
        self.img_atk:SetNativeSize()
        self.img_atk2:SetNativeSize()

        --[[
        local heroIds = {self:getNextHeroId(self.index, -1), self.heroArr[self.index], self:getNextHeroId(self.index, 1)}
        if self.onlyone then
            heroIds = {0, self.heroArr[1], 0}
        elseif #self.heroArr == 2 then
            heroIds[3] = 0
        end
        for i = 1, 3 do
            local hid = tonumber(heroIds[i])
            if hid ~= nil and hid > 0 then
                self.PreviewList[i]:SetIcon(1, hid)
            else
                self.PreviewList[i]:SetNull()
            end
        end
        ]]


        for k, v in pairs(self.PreviewList) do
            v:MakeSelectScale(v.heroId == heroId)
        end

        self.NowIndex.text = table.indexOf(self.heroArr, heroId)
        local fgName = heroId

        self:UnLoadHeroFg()

        resMgr:LoadFgHeroSelectAysn(
            fgName,
            AsyncUI.action(function(go)
                -- body
                self:AfterLoadSelectFg(go)
            end, true, false)
        )

        newSpine("battle", fgName,
            AsyncUI.action(function(spineObject)
                self.QHero = spineObject
                self.QHero.transform:SetParent(self.qRoot)
                self.QHero.transform.localScale = Vector3(70, 70, 1)
                self.QHero.transform.localPosition = Vector3(0, -57, 0)

                local spine = self.QHero.transform:Find("Spine"):GetComponent("SkeletonAnimation")
                self.qSpine = spine
                spine:GetComponent("Renderer").sortingOrder = 12
                self.QHero.transform:Find("Shadow"):GetComponent("SpriteRenderer").sortingOrder = 12
                spine.state:SetAnimation(0, "idle", true)
            end, true, false)
        )
    end
end

function GachaCharInfo:changeInfo(num)
    if self.onlyone then
        return
    end

    local heroId, index = self:getNextHeroId(self.index, num)
    self.index = index
    self:refreshInfo(heroId)
end

function GachaCharInfo:getNextHeroId(curIndex, num)
    local min = 1
    local max = #self.heroArr
    local index = curIndex + num
    if index > max then
        index = min
    elseif index < min then
        index = max
    end

    local heroId = self.heroArr[index]
    local heroJo = UnitConfig.instance():getCfgWithId(heroId)
    if heroJo then
        return heroId, index
    --else
    --    self:getNextHeroId(index, num)
    end
end

function GachaCharInfo:AfterLoadSelectFg(go)
    if go ~= nil then
        self.go_fg = go
        self.go_fg:SetActive(true)
        self.go_fg.transform:SetParent(self.skinRoot)
        self.go_fg.name = self.transform.parent.name
        self.go_fg.transform.localPosition = Vector3(0, 0, 0)
        self.go_fg.transform.localScale = Vector3(1, 1, 1)
        self.go_fg.transform:SetAsFirstSibling()
        self.LoopShowold = self.go_fg.transform.localPosition
    end
end

function GachaCharInfo:UnLoadHeroFg()
    if self.go_fg ~= nil then
        destroy(self.go_fg)
    end
    self.go_fg = nil

    if self.QHero ~= nil then
        destroy(self.QHero)
    end
    self.QHero = nil
    self.qSpine = nil
end

function GachaCharInfo:onPracticeClick()
    if self.heroId ~= 0 then
        GBIns:startBattle(
            self.heroId,
            15,
            AsyncUI.action(function(data)
                -- body
                BattleSceneFrom = "gachaController" .. "|" .. self.gachaController.select_index
                BattleData.pms = data
                BattleData.pms.testMode = 2
                SwitchToScene("BattleScene") --跳转到战斗场景
            end, true, false),
            AsyncUI.action(function()
                -- body
            end, true, false)
        )
    end
end

function GachaCharInfo:onUpdate()
    if self.go_fg == nil then
        return
    end

    local spineTransform = self.go_fg.transform

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.mouseDownPosX = UnityEngine.Input.mousePosition.x
        self.mouseMove = self.LoopShowold.x - self.mouseDownPosX
    end

    if self.mouseDownPosX==nil or (self.mouseDownPosX > UnityEngine.Screen.width * 0.5) then
        return
    end
    --拖动
    if UnityEngine.Input.GetMouseButton(0) then
        local p = spineTransform.localPosition
        p.x = UnityEngine.Input.mousePosition.x + self.mouseMove
        spineTransform.localPosition = p
        local x = spineTransform.localPosition.x - self.LoopShowold.x
    end
    --松开
    if UnityEngine.Input.GetMouseButtonUp(0) then
        if Vector3.Distance(spineTransform.localPosition, self.LoopShowold) < UnityEngine.Screen.width * 0.08 then
            spineTransform.localPosition = self.LoopShowold
        elseif self.onlyone then
            spineTransform.localPosition = self.LoopShowold
            PopBox:ShowPopID(20021)
        elseif spineTransform.localPosition.x < self.LoopShowold.x then
            --下一个
            spineTransform.localPosition = self.LoopShowold
            self:changeInfo(1)
        elseif spineTransform.localPosition.x > self.LoopShowold.x then
            --上一个
            spineTransform.localPosition = self.LoopShowold
            self:changeInfo(-1)
        end
    end
end


AsyncUI.install(GachaCharInfo, "ControllerLayer.Gacha.GachaCharInfo", 4, true)
return GachaCharInfo

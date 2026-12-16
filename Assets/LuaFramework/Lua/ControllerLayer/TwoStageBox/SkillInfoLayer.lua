local AsyncUI = require("Utils.AsyncUI")
local SkillInfoLayer = {}

SkillInfoLayer.__index = SkillInfoLayer

local SkillInfo = import("Scenes.BattleScene.BattleSceneView.SkillInfo")
local LuaResManager = require("Utils.LuaResManager")
local SkillConfig = import("Config.SkillConfig")
local UnitConfig = import("Config.UnitConfig")

SkillInfoBox = nil

function SkillInfoLayer.instance()
    if SkillInfoLayer._instance == nil then
        SkillInfoLayer._instance = SkillInfoLayer:New(GameObject.Find("GB/GBCVS").transform)
        SkillInfoBox = SkillInfoLayer._instance
    end

    return SkillInfoLayer._instance
end

function SkillInfoLayer:New(parent, onloadcomplete)
    local self = {}
    setmetatable(self, SkillInfoLayer)
    self.parent = parent
    self._uiClass = SkillInfoLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.SkillInfoLayer", AsyncUI.pack(parent), onloadcomplete)
end

function SkillInfoLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/SkillInfo"
    }, oncomplete)
end

function SkillInfoLayer:afterpreload(parent)



    LuaResManager:loadRes(
        "TwoStage",
        "SkillInfo",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.skillInfo = SkillInfo:New(nil, self.transform,AsyncUI.action(function (  )
        self:hideSelf()
    end, true, false))

    return self

end

function SkillInfoLayer:Show(heroid, skillid)
    local hero = GBIns:getHeroWithHeroId(heroid)
    local skinid = nil
    if hero ~= nil then
        skinid = hero.skin
    end
    local pms = {
        heroName = UnitConfig.instance():getUnitNameWithId(heroid),
        isFinal = SkillConfig.instance():isUTSkill(skillid),
        isCom = SkillConfig.instance():isCommonSkill(skillid),
        skillid = skillid,
        sid = heroid,
        skinid = skinid,
        heroid = heroid
    }

    self.skillInfo:Show(Vector3(-69, 19, 0), pms)

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:hideSelf()
        end, true, false)
    )
    enableUICameraBlur(true)
end

function SkillInfoLayer:Show2(heroid, skillid1, skillid2)
    local hero = GBIns:getHeroWithHeroId(heroid)
    local skinid = nil
    if hero ~= nil then
        skinid = hero.skin
    end
    local pms1 = {
        heroName = UnitConfig.instance():getUnitNameWithId(heroid),
        isFinal = SkillConfig.instance():isUTSkill(skillid1),
        isCom = SkillConfig.instance():isCommonSkill(skillid1),
        skillid = skillid1,
        sid = heroid,
        skinid = skinid,
        heroid = heroid
    }
    local pms2 = {
        heroName = UnitConfig.instance():getUnitNameWithId(heroid),
        isFinal = SkillConfig.instance():isUTSkill(skillid2),
        isCom = SkillConfig.instance():isCommonSkill(skillid2),
        skillid = skillid2,
        sid = heroid,
        skinid = skinid,
        heroid = heroid
    }
    self.skillInfo:Show2(pms1, pms2)

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:hideSelf()
        end, true, false)
    )
    enableUICameraBlur(true)
end

function SkillInfoLayer:ShowPms(pms)
    self.skillInfo:Show(Vector3(-69, 19, 0), pms)
    enableUICameraBlur(true)
end

function SkillInfoLayer:hideSelf()
    self.skillInfo:hideSelf()
    enableUICameraBlur(false)
    --删除一个返回键
    if DD ~= nil then
        DD:DelOneBackBtn()
    end
end

function SkillInfoLayer:IsOpen()
    return self.skillInfo:IsOpen()
end


AsyncUI.install(SkillInfoLayer, "ControllerLayer.TwoStageBox.SkillInfoLayer", 2, true)
return SkillInfoLayer

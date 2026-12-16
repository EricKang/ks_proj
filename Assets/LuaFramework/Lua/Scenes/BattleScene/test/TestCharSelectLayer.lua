local AsyncUI = require("Utils.AsyncUI")
local TestCharSelectLayer = {}


TestCharSelectLayer.__index = TestCharSelectLayer

local SelectHeroInfo = import("ControllerLayer.Team.SelectHeroInfo")
local LuaResManager = import("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")
local TestHeroItem = import("Scenes.BattleScene.test.TestHeroItem")

function TestCharSelectLayer:New(tr, onloadcomplete)
    local self = {}
    setmetatable(self, TestCharSelectLayer)
    self.tr = tr
    self._uiClass = TestCharSelectLayer
    return AsyncUI.begin(self, "Scenes.BattleScene.test.TestCharSelectLayer", AsyncUI.pack(tr), onloadcomplete)
end

function TestCharSelectLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Team/TeamHeroItem"
    }, oncomplete)
end

function TestCharSelectLayer:afterpreload(tr)



    self.transform = tr
    self.gameObject = tr.gameObject

    self.tr_HeroRoot = Util.FindChild(self.transform, "TeamListHeros").gameObject
    LuaResManager:loadRes(
        "Team",
        "TeamHeroItem",
        AsyncUI.action(function(_prefab)
            self.go_HeroItem = newObject(_prefab)
        end, true, false)
    )

    Util.FindChild(self.transform, "TeamListbackBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function()
        self:Show(false)
    end, true, false))

    self.HeroItems = {}
    self.heroList = {}
    self.SCView = self.tr_HeroRoot:GetComponent("SuperScrollViewController")
    self.SCView:NewScroll(
        self.go_HeroItem,
        0,
        AsyncUI.action(function(Tr_item, _ItemId)
            self:OnRefeshHero(Tr_item, _ItemId + 1)
        end, true, false)
    )

    return self

end

function TestCharSelectLayer:Show(b, roleItem)
    self.roleItem = roleItem
    self.gameObject:SetActive(b)
    if b then
        self:refreshScroll()
    end
end

function TestCharSelectLayer:refreshScroll()
    self:getHeroList()
    self.SCView:ContinueScroll(#self.heroList)
end

function TestCharSelectLayer:getHeroList()
    if #self.heroList == 0 then
        local cfgs = CloneTable(UnitConfig.instance():getHeroCfgs())
        for k, v in pairs(cfgs) do
            table.insert(self.heroList, v)
        end
        table.sort(self.heroList, AsyncUI.action(function(a, b)
            local aVal = a.id
            local bVal = b.id
    
            return aVal < bVal
        end, true, false))
    end
end

--刷新单个角色
function TestCharSelectLayer:OnRefeshHero(_transform, ID)
    for k, v in pairs(self.HeroItems) do
        if v.transform == _transform then
            v:refreshMe(self.heroList[ID])
            return
        end
    end

    local qi =
    TestHeroItem:New(
        _transform,
        AsyncUI.action(function(_hi)
            self:ChoseHero(_hi)
        end, true, false),
        NOP
    )
    qi:refreshMe(self.heroList[ID])
    table.insert(self.HeroItems, qi)
end

function TestCharSelectLayer:ChoseHero(heroItem)
    self.roleItem:setHid(heroItem.HJO.id)
    self:Show(false)
end


AsyncUI.install(TestCharSelectLayer, "Scenes.BattleScene.test.TestCharSelectLayer", 2, true)
return TestCharSelectLayer
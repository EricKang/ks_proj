local AsyncUI = require("Utils.AsyncUI")
local CharFetter = {}


CharFetter.__index = CharFetter
local CharPowerFetterListItem = import("..Char.CharPowerFetterListItem")
local CharFetterListItem = import("..Char.CharFetterListItem")
local UnitJoConfig = require "Config.UnitConfig"
local Relation2Config = import("Config.Relation2Config")
local FetterControllerLayer = require "ControllerLayer.FetterControllerLayer"


function CharFetter:New(go,onfinished,onAllFinish,showfinish) 
    local self = {};    
    setmetatable(self, CharFetter);

    self.gameObject = go;
    self.transform = go.transform;
    self.onfinished = onfinished
    self.onAllFinish = onAllFinish
    self.ShowFinish = showfinish
    self:InitUI();

    self:Show(false);
    return self
end


function CharFetter:InitUI()

    local go_power = self.transform:Find("List/Mask/List/heroinfo/fetterItem").gameObject
    self.feetPower = CharPowerFetterListItem:New(go_power)

    self.fetterlist = {}
    self.tr_fetterRoot = self.transform:Find("List/Mask/List")
    self.go_fetterItem = self.tr_fetterRoot:Find("List/fetterItem").gameObject
    for i = 0, 5 do
        local go = newObject(self.go_fetterItem)
        go:SetActive(false)
        go.transform:SetParent(self.go_fetterItem.transform.parent)
        go.transform.localScale = Vector3(1, 1, 1)
        local pci = CharFetterListItem:New(go)
        table.insert(self.fetterlist, pci)
    end
    self.go_fetterItem:SetActive(false)
    self.fetter_redPoint = self.transform:Find("bot/redpoint").gameObject

    self.fetterBtn = self.transform:Find("bot"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function ()
            self.ShowFinish()
            local dl = AsyncUI.new(FetterControllerLayer, getRootPos(), function()
            self:onfinished() 
            self:CheckRedPoint()
            end, function()
                self:onAllFinish();
            end);
        end, true, false)
    )
    self:CheckRedPoint()

end

function CharFetter:leftmove(x)

end

function CharFetter:returninit()

end

function CharFetter:CheckRedPoint()
 
    if GBIns:CheckShiliRewardRedPoint() then
        self.fetter_redPoint:SetActive(true)
    else
        self.fetter_redPoint:SetActive(false)
    end
end
function CharFetter:RefeshInfo()
    if self.HInfo == nil then
        return
    end
    self.UnitJoDic = UnitJoConfig.instance()

    for i = 1, #self.fetterlist do
        self.fetterlist[i].gameObject:SetActive(false)
    end

    local fetters = GBIns.shili

    local index = 1
    local UJO = self.UnitJoDic:getCfgWithId(self.HInfo.hid)
    local Relations = UJO.Relations
    for i = 1, #Relations do
        local item = Relations[i]
        if item ~= 0 then
            local RJO = Relation2Config.instance():getCfgById(item)
            local hero = self.HInfo
            
            if RJO and RJO.type == 2 then
                self.fetterlist[index]:SetCharHero(RJO)
                local skin =""
                if hero and hero.skin>0 then
                    skin = "_" .. hero.skin
                end
                    local id = "s_" .. UJO.sid..skin
             
                --self.fetterlist[index]:SetIcon("s_" .. self.HInfo.hid)
                self.fetterlist[index]:SetIcon(id)
                index = index + 1
            end
        end
    end

    for i = 1, #self.fetterlist do
        if self.fetterlist[i].IsOpen == false then
            self.fetterlist[i].transform:SetAsLastSibling()
        end
    end

    local RJO2 = Relation2Config.instance():getCfgById(UJO.influence_id)
    self.feetPower:SetCharPower(RJO2)
    self.feetPower:SetIcon("Camp_" .. UJO.influence_id)
end


function CharFetter:SetHeroInfo(info)
    self.HInfo=info;
    self:RefeshInfo();
end
function CharFetter:Show(bool)
    self.gameObject:SetActive(bool);
end

return CharFetter
local AsyncUI = require("Utils.AsyncUI")
local ComponentBase = import("Others.ComponentBase")

local SortScreen = {
    SortIndexH = 1,
    SortIndexD = 1,
    SortIndexS = 1,
    SortUpdown = 1,
    heroScreen = {},
    dressScreen = {},
    stoneScreen = {},
    Change = false,
    newList = {},
    HDSort = 1,
    UDSort = 1,
    SDSort = 1
}

SortScreen.__index = SortScreen

local UIDropDown = import(".SortScreen.UIDropDown")
local ScreenListCon = import(".SortScreen.ScreenListCon")
local LuaResManager = require("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")
local DressConfig = import("Config.DressConfig")
local Parameter = require "Config.Parameter"
local StarUpConfig = import("Config.StarUpConfig")

SortScreenBox = nil

function SortScreen.instance()
    if SortScreen.__instance == nil then
        SortScreen.__instance = SortScreen:New(GameObject.Find("GB/GBCVS").transform)
        SortScreenBox = SortScreen.__instance
    end

    return SortScreen.__instance
end

function SortScreen:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, SortScreen)
    self.parentTransform = parentTransform
    self._uiClass = SortScreen
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.SortScreen", AsyncUI.pack(parentTransform), onloadcomplete)
end

function SortScreen:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/SortScreenBox"
    }, oncomplete)
end

function SortScreen:afterpreload(parentTransform)

    local transform = nil
    LuaResManager:loadRes(
        "TwoStage",
        "SortScreenBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            transform = _go.transform
            AsyncUI.inherit(self, ComponentBase:New(transform, "SortScreen"))

            transform:SetParent(parentTransform)
            transform.localPosition = Vector3.zero
            transform.localScale = Vector3.one
            transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    local super_mt = self._uiSuper
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(SortScreen, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)



    self.GoSortBtn = Util.FindChild(self.transform, "confirmBtn"):GetComponent("JButton")
    local cancelBtn = self.transform:Find("cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onClose))

    local oldHero = self.transform:Find("content/Screen/HeroScreenDown")
    local newHero = self.transform:Find("content/Screen/HeroScreenDownNew")
    
    self.tr_HeroScreen = newHero

    oldHero.gameObject:SetActive(false)
    newHero.gameObject:SetActive(true)
    self.tr_DressScreen = self.transform:Find("content/Screen/DressScreenDown")
    self.tr_StoneScreen = self.transform:Find("content/Screen/StoneScreenDown")

    self.HeroDropDown = UIDropDown:New(transform:Find("content/Sort/HeroDropDown"), {GetUITransTex(10046), GetUITransTex(10047), GetUITransTex(10050), GetUITransTex(10049)})
    self.HeroDropDown:Init(handler(self, self.setHeroSortIndex))
    self.DressDropDown = UIDropDown:New(transform:Find("content/Sort/DressDropDown"), {GetUITransTex(10046), GetUITransTex(10047), GetUITransTex(10050), GetUITransTex(10049)})
    self.DressDropDown:Init(handler(self, self.setDressSortIndex))
    self.StoneDropDown = UIDropDown:New(transform:Find("content/Sort/StoneDropDown"), {GetUITransTex(10046), GetUITransTex(10047), GetUITransTex(10048), GetUITransTex(10049)})
    self.StoneDropDown:Init(handler(self, self.setStoneSortIndex))
    self.DropUpDown = UIDropDown:New(transform:Find("content/Sort/DropUpDown"), {GetUITransTex(10052), GetUITransTex(10053)})
    self.DropUpDown:Init(handler(self, self.setOrder))

    self.dressBelongNode = self.tr_DressScreen:Find("Job").gameObject

    self.HeroscreenList = {}
    self.DressscreenList = {}
    self.StoneScreenList = {}
    local heroSelects = {
        {1, 2, 3, 4, 5, 6},
        {7, 8, 9, 10},
        {11, 12, 13, 14, 15, 16, 17},
        {18, 19, 20, 21},
        {22, 23, 24, 25, 26, 27, 28}
    }

    for i = 0, self.tr_HeroScreen.childCount - 1 do
        local slo = ScreenListCon:New(self.tr_HeroScreen:GetChild(i), heroSelects[i + 1])
        slo:Init()
        table.insert(self.HeroscreenList, slo)
    end

    local dressSelects = {
        {1, 2},
        {3, 4, 5, 6},
        {7, 8, 9, 10, 11, 12}
    }
    for i = 0, self.tr_DressScreen.childCount - 1 do
        local slo = ScreenListCon:New(self.tr_DressScreen:GetChild(i), dressSelects[i + 1])
        slo:Init()
        table.insert(self.DressscreenList, slo)
    end

    local stoneSelects = {
        {1, 2, 3, 4, 5, 6},         --星级
        {7, 8, 9},                  --类别（红黄蓝）
        {10, 11, 12, 13, 14, 15},   --职业（201， 202， 203，204，206，205）
        {16, 17, 18, 19, 20, 21}    --属性 (生命，攻击，物防， 魔抗， 幸运， 爆伤)
    }
    for i = 0, self.tr_StoneScreen.childCount - 1 do
        local slo = ScreenListCon:New(self.tr_StoneScreen:GetChild(i), stoneSelects[i + 1])
        slo:Init()
        table.insert(self.StoneScreenList, slo)
    end

    self.gameObject:SetActive(false)

    return self

end

function SortScreen:Awake()
    self:SetLocalInfo()
    self:RefeshSortItem()
    self.ShowType = 0
    self:setHero()
    self.ShowType = 1
    self:setDress()
    self.ShowType = 2
    self:setStone()
    self.ShowType = 0
    self.SortUpdown = self.DropUpDown.IndexNow
    self:resetHeroScreen()
    self:resetDressScreen()
    self:SaveLocalInfo()
end

function SortScreen:Show(_bool, _type, onFinished, sortByFavor, hideBelong)
    self.gameObject:SetActive(_bool)
    self.ShowType = _type
    self.onFinished = onFinished
    self.canSortByFavor = sortByFavor
    self.hideBelong = hideBelong or false
    if _bool then
        enableUICameraBlur(true)
        self:CloseAllType()
        self:SetLocalInfo()
        self:RefeshSortItem()

        if self.ShowType == 0 then
            self:setHero()
        elseif self.ShowType == 1 then
            self:setDress()
        elseif self.ShowType == 2 then
            self:setStone()
        end

        self.SortUpdown = self.DropUpDown.IndexNow

        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onClose();
        end, true, false));

        if hideBelong then
            self.dressBelongNode:SetActive(false)
        else
            self.dressBelongNode:SetActive(true)
        end        
    else
        enableUICameraBlur(false)

        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function SortScreen:setHero()
    self.HeroDropDown.gameObject:SetActive(true)
    self.tr_HeroScreen.gameObject:SetActive(true)

    if self.canSortByFavor then
        if #self.HeroDropDown.selects ~= 5 then
            self.HeroDropDown:resetOptions({GetUITransTex(10046), GetUITransTex(10047), GetUITransTex(10050), GetUITransTex(10049), GetUITransTex(10908)})
            self.HeroDropDown:OnItemClick(1)
        end
    else
        if #self.HeroDropDown.selects ~= 4 then
            self.HeroDropDown:resetOptions({GetUITransTex(10046), GetUITransTex(10047), GetUITransTex(10050), GetUITransTex(10049)})
            self.HeroDropDown:OnItemClick(1)
        end
    end
    self.SortIndexH = self.HeroDropDown.IndexNow

    self.GoSortBtn:SetOnClickLuaCallback(handler(self, self.ScreenAllHero))
    for i, v in ipairs(self.HeroscreenList) do
        v.ConScreenList = {}
        v:RefeshItem()
        v:SetItemImg()
    end
    
end

function SortScreen:setDress()
    self.DressDropDown.gameObject:SetActive(true)
    self.tr_DressScreen.gameObject:SetActive(true)

    self.GoSortBtn:SetOnClickLuaCallback(handler(self, self.ScreenAllDress))
    for i, v in ipairs(self.DressscreenList) do
        v.ConScreenList = {}
        v:RefeshItem()
        v:SetItemImg()
    end
    self.SortIndexD = self.DressDropDown.IndexNow
end

function SortScreen:setStone()
    self.StoneDropDown.gameObject:SetActive(true)
    self.tr_StoneScreen.gameObject:SetActive(true)

    self.GoSortBtn:SetOnClickLuaCallback(handler(self, self.ScreenAllStone))
    for i, v in ipairs(self.StoneScreenList) do
        v.ConScreenList = {}
        v:RefeshItem()
        v:SetItemImg()
    end
    self.SortIndexS = self.StoneDropDown.IndexNow
end

function SortScreen:CloseAllType()
    self.HeroDropDown.gameObject:SetActive(false)
    self.DressDropDown.gameObject:SetActive(false)
    self.StoneDropDown.gameObject:SetActive(false)
    self.tr_HeroScreen.gameObject:SetActive(false)
    self.tr_DressScreen.gameObject:SetActive(false)
    self.tr_StoneScreen.gameObject:SetActive(false)
end

function SortScreen:SetLocalInfo()
    LG.LocalInfoMgr.Info:Awake()

    if LG.LocalInfoMgr.Info.UG_SortH ~= 0 then
        self.SortIndexH = LG.LocalInfoMgr.Info.UG_SortH
    end

    if LG.LocalInfoMgr.Info.UG_SortD ~= 0 then
        self.SortIndexD = LG.LocalInfoMgr.Info.UG_SortD
    end

    if LG.LocalInfoMgr.Info.SortS ~= 0 then
        self.SortIndexS = LG.LocalInfoMgr.Info.SortS
    end

    if LG.LocalInfoMgr.Info.UG_SortUD ~= 0 then
        self.SortUpdown = LG.LocalInfoMgr.Info.UG_SortUD
    end

    if LG.LocalInfoMgr.Info.UG_ScreenH ~= nil then
        self.heroScreen = LG.LocalInfoMgr.Info.UG_ScreenH
    end

    if LG.LocalInfoMgr.Info.UG_ScreenD ~= nil then
        self.dressScreen = LG.LocalInfoMgr.Info.UG_ScreenD
    end

    if LG.LocalInfoMgr.Info.ScreenS ~= nil then
        self.stoneScreen = LG.LocalInfoMgr.Info.ScreenS
    end

    LG.LocalInfoMgr.Save()
end

function SortScreen:RefeshSortItem()
    self.HeroDropDown.IndexNow = LG.LocalInfoMgr.Info.UG_SortH
    self.DressDropDown.IndexNow = LG.LocalInfoMgr.Info.UG_SortD
    self.StoneDropDown.IndexNow = LG.LocalInfoMgr.Info.SortS
    self.DropUpDown.IndexNow = LG.LocalInfoMgr.Info.UG_SortUD
    self.HeroDropDown:SetSelect()
    self.DressDropDown:SetSelect()
    self.DropUpDown:SetSelect()
    self.StoneDropDown:SetSelect()
end

function SortScreen:setHeroSortIndex(index)
    self.SortIndexH = index
end

function SortScreen:setDressSortIndex(index)
    self.SortIndexD = index
end

function SortScreen:setStoneSortIndex(index)
    self.SortIndexS = index
end

function SortScreen:setOrder(index)
    self.SortUpdown = index
end

function SortScreen:ScreenAllHero()
    self.heroScreen:Clear()
    for i, v in ipairs(self.HeroscreenList) do
        for _i, _v in ipairs(v.ConScreenList) do
            self.heroScreen:Add(_v)
        end
    end
    self:SaveLocalInfo()

    if self.onFinished then
        self.onFinished()
    end

    self:onClose()
end

function SortScreen:screenHero(HeroList)
    if HeroList == nil then
        HeroList = GBIns:getHeroList()
    end

    local jobFliter = {}
    local allJob = (#self.HeroscreenList[1].ConScreenList == 6)
    --职业
    if not allJob then
        for i, _type in ipairs(self.HeroscreenList[1].ConScreenList) do
            --重装
            if _type == 6 then
                table.insert(jobFliter, 201)
            elseif _type == 1 then
                table.insert(jobFliter, 202)
            elseif _type == 3 then
                table.insert(jobFliter, 204)
            elseif _type == 5 then
                table.insert(jobFliter, 205)
            elseif _type == 2 then
                table.insert(jobFliter, 203)
            elseif _type == 4 then
                table.insert(jobFliter, 206)
            end
        end
    else
        jobFliter = {201, 202, 203, 204, 205, 206}
    end
    jobFliter = revtab(jobFliter)

    --稀有度
    local rarityFliter = {}
    local allRarity = (#self.HeroscreenList[2].ConScreenList == 4)
    if not allRarity then
        for i, v in ipairs(self.HeroscreenList[2].ConScreenList) do
            table.insert(rarityFliter, tostring(v - 4))
        end
    else
        rarityFliter = {"3", "4", "5", "6"}
    end
    rarityFliter = revtab(rarityFliter)

    --星级
    local starFliter = {}
    local allStar = (7 == #self.HeroscreenList[3].ConScreenList)
    if not allStar then
        for i, v in ipairs(self.HeroscreenList[3].ConScreenList) do
            table.insert(starFliter, v - 10)
        end
    else
        starFliter = {1, 2, 3, 4, 5, 6, 7}
    end
    starFliter = revtab(starFliter)

    --势力
    local groupFliter = {}
    local allGroup = (4 == #self.HeroscreenList[4].ConScreenList)
    if not allGroup then
        for i, v in ipairs(self.HeroscreenList[4].ConScreenList) do

            if v == 18 then
                table.insert(groupFliter, 2)
            elseif v == 19 then
                table.insert(groupFliter, 3)
            elseif v == 20 then
                table.insert(groupFliter, 1)
            elseif v == 21 then
                table.insert(groupFliter, 4)
            end
            
        end
    else
        groupFliter = {1, 2, 3, 4}
    end
    groupFliter = revtab(groupFliter)

    --元素
    local elementFliter = {}
    local allGroup = (7 == #self.HeroscreenList[5].ConScreenList)
    if not allGroup then
        for i, v in ipairs(self.HeroscreenList[5].ConScreenList) do
            table.insert(elementFliter, v - 22)
        end
    else
        elementFliter = {0, 1, 2, 3, 4, 5, 6}
    end
    elementFliter = revtab(elementFliter)

    local screenList = {}

    local heroJo = nil
    local star = nil
    local groupId = nil
    local rarity = nil
    local jobId = nil
    local element = nil

    for k, v in pairs(HeroList) do
        heroJo = UnitConfig.instance():getCfgWithId(v.hid)
        star = tostring(StarUpConfig.instance():getCfgById(v.star2).star)
        groupId = tostring(heroJo.influence_id)
        jobId = tostring(heroJo.job)
        rarity = tostring(heroJo.rarity)
        element = tostring(heroJo.element)
        if jobFliter[jobId] and starFliter[star] and rarityFliter[rarity] and groupFliter[groupId] and elementFliter[element] then
            table.insert(screenList, v)
        end
    end
    return screenList
end

function SortScreen:sortHero(srcList, checkFunc)
    local by = self.SortIndexH

    local sortType = {"CName", "lv", "Rarity", "id", "love_lv"}

    table.sort(
        srcList,
        AsyncUI.action(function(a, b)
            return a.CName < b.CName
        end, true, false)
    )

    local sortFunc = AsyncUI.action(function(a, b)
        if a["" .. sortType[by]] == b["" .. sortType[by]] then
            if by == 5 then
                if a["love_exp"] == b["love_exp"] then
                    return a.CName < b.CName
                else
                    return a["love_exp"] < b["love_exp"]
                end
            else
                return a.CName < b.CName
            end
        end
        return a["" .. sortType[by]] < b["" .. sortType[by]]
    end, true, false)

    if by ~= 1 then
        table.sort(
            srcList,
            sortFunc
        )
    end

    local list = {}
    --默认排序方式
    --会把在队伍中的放前面
    if checkFunc == nil then
        checkFunc = AsyncUI.action(function(v)
            return v:isInTeam()
        end, true, false)
    end

    for i, v in pairs(srcList) do
        if checkFunc(v) then
            table.insert(list, v)
        end
    end

    if by ~= 1 then
        table.sort(list, sortFunc)
    end

    sortFunc = nil

    --升序
    if self.SortUpdown == 1 then
        for i, v in ipairs(srcList) do
            if checkFunc(v) == false then
                table.insert(list, v)
            end
        end
    else
        list = reverseTable(list)

        for i = #srcList, 1, -1 do
            if checkFunc(srcList[i]) == false then
                table.insert(list, srcList[i])
            end
        end
    end

    if GBIns:isRunningTeamTutorial() or GBIns:isRunningTeam3Edit() then
        
        local _tmplist = {};
        local _tmpFinallist = {};

        for k,v in pairs(list) do
            if v.hid ~= 10003 then
                table.insert( _tmplist,v )
            else
                table.insert( _tmpFinallist,v)
            end
        end
        for k,v in pairs(_tmpFinallist) do
            table.insert( _tmplist,v )
        end

        return _tmplist
    elseif GBIns:isRunningRoleLvupTuto() then
        
        local _tmplist = {};
        local _tmpFinallist = {};

        for k,v in pairs(list) do
            if v.hid ~= 10001 then
                table.insert( _tmplist,v )
            else
                table.insert( _tmpFinallist,v)
            end
        end
        for k,v in pairs(_tmpFinallist) do
            table.insert( _tmplist,1,v )
        end

        return _tmplist
    end


    return list
end

function SortScreen:screenDress(DressList, hideBelong)
    if DressList == nil then
        DressList = GBIns:getDressList()
    end

    --专属 or 通用
    local belongFliter = {}
    if not hideBelong and 2 ~= #self.DressscreenList[1].ConScreenList then
        for i, v in ipairs(self.DressscreenList[1].ConScreenList) do
            if v == 1 then
                table.insert(belongFliter, 2)
            else
                table.insert(belongFliter, 1)
                table.insert(belongFliter, 3)
                table.insert(belongFliter, 5)
            end
        end
    else
        belongFliter = {1, 2, 3, 5}
    end
    belongFliter = revtab(belongFliter)

    --稀有度
    local rarityFliter = {}
    local allRarity = (#self.DressscreenList[2].ConScreenList == 4)
    if not allRarity then
        for i, v in ipairs(self.DressscreenList[2].ConScreenList) do
            table.insert(rarityFliter, v)
        end
    else
        rarityFliter = {3, 4, 5, 6}
    end
    rarityFliter = revtab(rarityFliter)

    --星级
    local starFliter = {}
    local allStar = (6 == #self.DressscreenList[3].ConScreenList)
    if not allStar then
        for i, v in ipairs(self.DressscreenList[3].ConScreenList) do
            table.insert(starFliter, v - 6)
        end
    else
        starFliter = {1, 2, 3, 4, 5, 6}
    end
    starFliter = revtab(starFliter)

    local dressJo = nil
    local belong = nil
    local rarity = nil
    local star = nil
    local dressList = {}
    for i, v in pairs(DressList) do
        dressJo = DressConfig.instance():getDressById(v.did)
        belong = tostring(dressJo.p1_type)
        rarity = tostring(v.Rarity)
        star = tostring(v.star)
        if belongFliter[belong] and rarityFliter[rarity] and starFliter[star] then
            table.insert(dressList, v)
        end
    end



    return dressList
end

function SortScreen:sortDress(srcList, checkFunc, by)
    if by == nil then
        by = self.SortIndexD
    end

    local sortType = {"CName", "lv", "Rarity", "id"}

    table.sort(
        srcList,
        AsyncUI.action(function(a, b)
            return a.CName < b.CName
        end, true, false)
    )

    local sortFunc = AsyncUI.action(function(a, b)
        if a["" .. sortType[by]] == b["" .. sortType[by]] then
            return a.CName < b.CName
        end
        return a["" .. sortType[by]] < b["" .. sortType[by]]
    end, true, false)

    if by ~= 1 then
        table.sort(
            srcList,
            sortFunc
        )
    end

    local list = {}

    if checkFunc == nil then
        checkFunc = AsyncUI.action(function(v)
            return v.heroid ~= nil
        end, true, false)
    end

    for i, v in ipairs(srcList) do
        if checkFunc(v) then
            table.insert(list, v)
        end
    end

    if by ~= 1 then
        table.sort(list, sortFunc)
    end

    sortFunc = nil

    --升序
    if self.SortUpdown == 1 then
        for i, v in ipairs(srcList) do
            if not checkFunc(v) then
                table.insert(list, v)
            end
        end
    else
        list = reverseTable(list)
        
        for i = #srcList, 1, -1 do
            if not checkFunc(srcList[i]) then
                table.insert(list, srcList[i])
            end
        end
    end

    
    --纪年升级教程
    if GBIns:isRunningDressLvup() then
        local tutodress = nil;
        local tutodress_list = {};
        for k,v in pairs(list) do
            if v.did == 20021 and tutodress == nil then
                tutodress = v;
            else
                table.insert( tutodress_list,v )
            end
        end
        if tutodress ~= nil then
            table.insert( tutodress_list,1 ,  tutodress )
        end
        return tutodress_list
    end

    return list
end

function SortScreen:ScreenAllDress()
    self.dressScreen:Clear()
    for i, v in ipairs(self.DressscreenList) do
        for _i, _v in ipairs(v.ConScreenList) do
            self.dressScreen:Add(_v)
        end
    end
    self:SaveLocalInfo()

    if self.onFinished then
        self.onFinished()
    end

    self:onClose()
end

function SortScreen:resetHeroScreen( )
    self.heroScreen:Clear()
    local max = 28
    for i = 1, max do
        self.heroScreen:Add(i)
    end
    for i, v in ipairs(self.HeroscreenList) do
        v.ConScreenList = {}
        v:RefeshItem()
        v:SetItemImg()
    end
end

function SortScreen:resetDressScreen()
    self.dressScreen:Clear()
    for i = 1, 12 do
        self.dressScreen:Add(i)
    end
    for i, v in ipairs(self.DressscreenList) do
        v.ConScreenList = {}
        v:RefeshItem()
        v:SetItemImg()
    end
end


function SortScreen:ScreenAllStone()
    self.stoneScreen:Clear()
    for i, v in ipairs(self.StoneScreenList) do
        for _i, _v in ipairs(v.ConScreenList) do
            self.stoneScreen:Add(_v)
        end
    end
    self:SaveLocalInfo()

    if self.onFinished then
        self.onFinished()
    end

    self:onClose()
end

function SortScreen:screenStone(StoneList)
    if StoneList == nil then
        return nil
        -- StoneList = GBIns:getStoneList()
    end

    --等级
    local lvFliter = {}
    local allStar = (6 == #self.StoneScreenList[1].ConScreenList)
    if not allStar then
        for i, v in ipairs(self.StoneScreenList[1].ConScreenList) do
            table.insert(lvFliter, v)
        end
    else
        lvFliter = {1, 2, 3, 4, 5, 6}
    end
    lvFliter = revtab(lvFliter)

    --颜色和职业需要取并集。都读类型字段
    --颜色
    local typeFliter = {}
    local allColor = (3 == #self.StoneScreenList[2].ConScreenList)
    if not allColor then
        for i, v in ipairs(self.StoneScreenList[2].ConScreenList) do
            if v == 7 then
                table.insert(typeFliter, "Red")
            elseif v == 8 then
                table.insert(typeFliter, "Tellow")
            elseif v == 9 then
                table.insert(typeFliter, "Blue")
            end
        end
    else
        typeFliter = {"Red", "Yellow", "Blue"}
    end
    typeFliter = revtab(typeFliter)

    local jobFliter = {}
    local allJob = (#self.StoneScreenList[3].ConScreenList == 6)
    --职业
    if not allJob then
        for i, _type in ipairs(self.StoneScreenList[3].ConScreenList) do
            --重装
            if _type == 10 then
                table.insert(jobFliter, 201)
            elseif _type == 11 then
                table.insert(jobFliter, 202)
            elseif _type == 12 then
                table.insert(jobFliter, 203)
            elseif _type == 13 then
                table.insert(jobFliter, 204)
            elseif _type == 14 then
                table.insert(jobFliter, 206)
            elseif _type == 15 then
                table.insert(jobFliter, 205)
            end
        end
    else
        jobFliter = {201, 202, 203, 204, 205, 206}
    end

    jobFliter = revtab(jobFliter)

    --属性
    local attrFliter = {}
    local allAttr = (#self.StoneScreenList[4].ConScreenList == 6)
    if not allAttr then
        for i, v in ipairs(self.StoneScreenList[4].ConScreenList) do
            table.insert(attrFliter, tostring(v - 15))
        end
    else
        attrFliter = {1, 2, 3, 4, 5, 6}
    end
    attrFliter = revtab(attrFliter)

    local screenList = {}

    local sJo = nil
    local lv = nil
    local stype = nil
    local job = nil
    local attrs = nil

    for k, v in pairs(StoneList) do
        local stone = v.Mingwen or v
        if stone.mid ~= nil then
            local sJo = Parameter.instance():getItemCfgWithId(stone.mid)
            lv = tostring(stone.lv)
            stype = tostring(sJo.stype)
            job = sJo.Jobs
            attrs = {}
            local attrsArr = sJo.ParameterAttr[stone.lv].Attrs
            for k, v in pairs(attrsArr) do
                if v > 0 then
                    table.insert(attrs, k)
                end
            end
            if lvFliter[lv] then
                local nextCheck = false
                if stype == "Blue" or stype == "Red" or stype == "Yellow" then
                    if typeFliter[stype] then
                        nextCheck = true
                    end
                else
                    for i, _v in ipairs(job) do
                        if jobFliter["".._v] then
                            nextCheck = true
                            break
                        end
                    end
                end
                if nextCheck then
                    for i, _v in ipairs(attrs) do
                        if attrFliter["".._v] then
                            table.insert(screenList, v)
                            break
                        end
                    end
                end
            end
        end
    end

    return screenList
end

function SortScreen:SaveLocalInfo()
    LG.LocalInfoMgr.Info.UG_SortH = self.SortIndexH
    LG.LocalInfoMgr.Info.UG_SortD = self.SortIndexD
    LG.LocalInfoMgr.Info.SortS = self.SortIndexS
    LG.LocalInfoMgr.Info.UG_SortUD = self.SortUpdown
    LG.LocalInfoMgr.Info.UG_ScreenH = self.heroScreen
    LG.LocalInfoMgr.Info.UG_ScreenD = self.dressScreen
    LG.LocalInfoMgr.Info.ScreenS = self.stoneScreen;

    -- if self.Change then
    --     if self.ShowType == 1 then
    --         LG.LocalInfoMgr.Info.UG_ScreenH:Clear()
    --         for i=1,#self.newList do
    --             LG.LocalInfoMgr.Info.UG_ScreenH:Add(self.newList[i])
    --         end
    --         LG.LocalInfoMgr.Info.UG_SortH = self.HDSort;
    --     elseif self.ShowType == 2 then
    --         LG.LocalInfoMgr.Info.UG_ScreenD:Clear()
    --         for i=1,#self.newList do
    --             LG.LocalInfoMgr.Info.UG_ScreenD:Add(self.newList[i])
    --         end
    --         LG.LocalInfoMgr.Info.UG_SortD = self.HDSort;
    --     elseif self.ShowType == 3 then
    --         LG.LocalInfoMgr.Info.ScreenS:Clear()
    --         for i=1,#self.newList do
    --             LG.LocalInfoMgr.Info.ScreenS:Add(self.newList[i])
    --         end
    --         LG.LocalInfoMgr.Info.SortS = self.SDSort;
    --     end

    --     LG.LocalInfoMgr.Info.UG_SortUD = self.UDSort;

    --     self.Change = false;
    -- end
    LG.LocalInfoMgr.Save()
end

function SortScreen:RefeshScreenItemH()
    self:SetLocalInfo()
    self:RefeshSortItem()

    self.HeroDropDown.gameObject:SetActive(true)
    self.DressDropDown.gameObject:SetActive(false)
    self.tr_HeroScreen.gameObject:SetActive(true)
    self.tr_DressScreen.gameObject:SetActive(false)

    for i, v in ipairs(self.HeroscreenList) do
        v.ConScreenList = {}
        v:RefeshItem()
        v:SetItemImg()
    end
end

function SortScreen:onClose()
    self:Show(false)
    -- destroy(self.gameObject)
end


AsyncUI.install(SortScreen, "ControllerLayer.TwoStageBox.SortScreen", 2, true)
return SortScreen

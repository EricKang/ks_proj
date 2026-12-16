local AsyncUI = require("Utils.AsyncUI")
local CommonSkillEditPage = {}

CommonSkillEditPage.__index = CommonSkillEditPage

local GameConfig = require "Config.GameConfig"
local SkillConfig = import("Config.SkillConfig")
local Relation2Config = import("Config.Relation2Config")
local UnitConfig = import("Config.UnitConfig")
local LuaResManager = require("Utils.LuaResManager")
local ModuleSkillItem = import("ControllerLayer.Team.ModuleSkill")
local CommonSkillConfig = import("Config.CommonSkillConfig")
local MenuTagItem = import("ControllerLayer.MenuTag.MenuTagItem")
local researchUnlockBox = import("ControllerLayer.TwoStageBox.researchUnlockBox")
local researchLvupBox = import("ControllerLayer.TwoStageBox.researchLvupBox")
local BuildingUpPanel = import("ControllerLayer.NewBase.BuildingUpPanel")
local NewBaseBuildConfig = import("Config.NewBaseBuildConfig")

-- _type: 页面类型
function CommonSkillEditPage:New(tr, onBack, onHomeBack, teamList, onloadcomplete)
    local self = {}
    setmetatable(self, CommonSkillEditPage)
    self.tr = tr
    self.onBack = onBack
    self.onHomeBack = onHomeBack
    self.teamList = teamList
    self._uiClass = CommonSkillEditPage
    return AsyncUI.begin(self, "ControllerLayer.Team.CommonSkillEditPage", AsyncUI.pack(tr, onBack, onHomeBack, teamList), onloadcomplete)
end

function CommonSkillEditPage:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Team/ModuleSkillItem"
    }, oncomplete)
end

function CommonSkillEditPage:afterpreload(tr, onBack, onHomeBack, teamList)



    self.transform = tr
    self.gameObject = tr.gameObject

    self.teamList = teamList or {1, 2, 3, 4}
    self.nowIndex = 1
    self.limit = 0
    -- self.type = _type

    self.onBack = onBack
    self.onHomeBack = onHomeBack

    self:initTeam()

    Util.FindChild(self.transform, "ModuleConfirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            -- self:OnModuleCloseClick()
            self:SaveModule(NOP)
        end, true, false)
    )

    Util.FindChild(self.transform, "moduleCloseBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnModuleCloseClick()
        end, true, false)
    )

    Util.FindChild(self.transform, "modulebackHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onModulebackHomeBtnClick()
        end, true, false)
    )

    Util.FindChild(self.transform, "ModuleRuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnRuleClick2()
        end, true, false)
    )

    self.tr_ModuleSkillRoot = Util.FindChild(self.transform, "ModuleSkillItemList").gameObject
    LuaResManager:loadRes(
        "Team",
        "ModuleSkillItem",
        AsyncUI.action(function(_prefab)
            self.go_ModuleSkillItem = newObject(_prefab)
            self.go_ModuleSkillItem.transform:SetParent(self.transform)
            self.go_ModuleSkillItem.transform.localScale = Vector3(1, 1, 1)
            self.go_ModuleSkillItem:SetActive(false)
        end, true, false)
    )

    self.lvTxt2 = self.transform:Find("type1/bg2/lv"):GetComponent("Text")
    self.descTxt = self.transform:Find("type1/bg2/desc"):GetComponent("Text")

    --泰文版适配
    if isENChannel() then
        if getCurrentLan() == "Thai" then
            self.tr_lvTxt2 = self.transform:Find("type1/bg2/lv")
            self.tr_descTxt = self.transform:Find("type1/bg2/desc")
            self.tr_lvTxt2.transform.localPosition =  Vector3(self.tr_lvTxt2.transform.localPosition.x,self.tr_lvTxt2.transform.localPosition.y-49,0)
            self.tr_descTxt.transform.localPosition =  Vector3(self.tr_lvTxt2.transform.localPosition.x,self.tr_lvTxt2.transform.localPosition.y-29,0)
            self.tr_btnInfo_t = self.transform:Find("btnbg/btnInfo/Text")
            self.tr_btnInfo_t.transform.localPosition = Vector3(self.tr_btnInfo_t.transform.localPosition.x+73,self.tr_btnInfo_t.transform.localPosition.y,0)
            self.tr_btnInfo_lv = self.transform:Find("btnbg/btnInfo/lv")
            self.tr_btnInfo_lv.transform.localPosition = Vector3(self.tr_btnInfo_lv.transform.localPosition.x+161,self.tr_btnInfo_lv.transform.localPosition.y,0)
        end
    
    end

    --升级管理
    self.infoPanel =
        BuildingUpPanel:New(
        self.transform:Find("Info"),
        108,
        NOP,
        handler(self, self.refreshMe)
    )
    self.btnBg = self.transform:Find("btnbg").gameObject
    self.btnBg:SetActive(true)
    self.btnInfoGo = self.transform:Find("btnbg/btnInfo").gameObject
    self.btnInfoGo:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.infoPanel:Show(true)
        end, true, false)
    )
    if isENChannel() then
        if getCurrentLan() =="English" then
            self.tr_nameTxt = self.btnInfoGo.transform:Find("Text")
            self.tr_lvTxt = self.btnInfoGo.transform:Find("lv")
            self.tr_enTxt = self.btnInfoGo.transform:Find("t1")
            self.tr_enTxt.gameObject:SetActive(false)
            self.tr_nameTxt.transform.localPosition = Vector3(self.tr_nameTxt.transform.localPosition.x+10,self.tr_nameTxt.transform.localPosition.y,self.tr_nameTxt.transform.localPosition.z)
            self.tr_lvTxt.transform.localPosition = Vector3(self.tr_lvTxt.transform.localPosition.x+10,self.tr_lvTxt.transform.localPosition.y,self.tr_lvTxt.transform.localPosition.z)
            self.tr_enTxt.transform.localPosition = Vector3(self.tr_enTxt.transform.localPosition.x+10,self.tr_enTxt.transform.localPosition.y,self.tr_enTxt.transform.localPosition.z)
        end

    end
    self.lvTxt = self.btnInfoGo.transform:Find("lv"):GetComponent("Text")
    self.infoPanel.gameObject:SetActive(false)
    self:refreshMe()

    self.showMenuBtn = self.transform:Find("showBtn").gameObject
    self.showMenuBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.btnBg.activeSelf then
                self.btnBg:SetActive(false)
            else
                self.btnBg:SetActive(true)
            end
        end, true, false)
    )

    self.ModuleSkills = {}
    self.SC = self.tr_ModuleSkillRoot:GetComponent("SuperScrollViewController")
    self.SC:NewScroll(
        self.go_ModuleSkillItem,
        0,
        AsyncUI.action(function(tr, id)
            self:OnRefeshModuleSkill(tr, id + 1)
        end, true, false)
    )

    self.team_name = self.transform:Find("type1/teamName"):GetComponent("Text")
    self.transform:Find("type1/teamBtnArrowL"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSwipTeam(-1)
        end, true, false)
    )
    self.transform:Find("type1/teamBtnArrowR"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSwipTeam(1)
        end, true, false)
    )

    self.tags = {}
    for i = 1, 2 do
        local tag = MenuTagItem:SetItem(self.transform:Find("bg/tags/tag" .. i).gameObject)
        tag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:changeType(i)
            end, true, false)
        )
        table.insert(self.tags, tag)
    end

    self.moduleNum = self.transform:Find("type1/num"):GetComponent("Text")

    self.unlockNum = self.transform:Find("type2/num"):GetComponent("Text")

    self.type1Go = self.transform:Find("type1").gameObject
    self.type2Go = self.transform:Find("type2").gameObject

    self.gameObject:SetActive(false)

    return self

end

function CommonSkillEditPage:initTeam()
    self.TeamTags = {}
    self.tr_teamRoot = self.transform:Find("type1/grid")
    self.go_teamTag = self.transform:Find("type1/MenuTag").gameObject
    self.go_teamTag:SetActive(false)

    for i = 1, #self.teamList do
        local new = newObject(self.go_teamTag)
        new:SetActive(true)
        new.transform:SetParent(self.tr_teamRoot)
        new.transform.localPosition = Vector3.zero
        new.transform.localScale = Vector3.one
        new:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:toIndexTeam(i)
            end, true, false)
        )
        local newTag = MenuTagItem:CustemItem(new, i)
        newTag:MakeSelected(false)
        table.insert(self.TeamTags, newTag)
    end
end

function CommonSkillEditPage:refreshMe()
    local building = GBIns:getBuildingByBid(108)

    self.limit = 0

    if building then
        self.lvTxt.text = "LV-" .. building.lv
        self.lvTxt2.text = string.format(GetUITransTex(11199), building.lv)
        local buildFunc = NewBaseBuildConfig.instance():getFuncByLv(108, building.lv)
        self.limit = buildFunc.ex_fun
        self.descTxt.text = string.format(GetUITransTex(11200), buildFunc.ex_fun)
    else
        self.lvTxt.text = ""
        self.descTxt.text = ""
    end
end

function CommonSkillEditPage:OnRuleClick2()
    -- TutoInfoBox:ShowMultiTutoImg({38}, nil)
    TutoInfoBox:ShowMultiTutoImg2({"model1", "model2", "model3"}, nil)
end

function CommonSkillEditPage:Show(b, teamIdx)
    self.gameObject:SetActive(b)

    if teamIdx ~= nil then
        local idx = table.indexOf(self.teamList, teamIdx)
        if idx ~= nil then
            self:toIndexTeam(idx)
        else
            self:changeTeam(teamIdx)
        end
        self:changeType(1)
    else
        self:changeTeam(nil)
        self:changeType(2)
    end

    if b then
        self:refreshModuleSkills()
        self:refreshModuleCount()
        self:refreshUnlockNum()

        DD:AddBackBtn(
            AsyncUI.action(function()
                self:OnModuleCloseClick()
            end, true, false)
        )
    else
        DD:DelOneBackBtn()
    end
end

function CommonSkillEditPage:changeType(_type)
    self.type = _type
    if _type == 2 then
        self:changeTeam(nil)
        self:refreshUnlockNum()
    else
        self:toIndexTeam(self.nowIndex)
    end

    self.type1Go:SetActive(_type == 1)
    self.type2Go:SetActive(_type == 2)

    for k, v in pairs(self.tags) do
        v:MakeSelected(k == _type)
    end
end

function CommonSkillEditPage:changeTeam(_teamIndex)
    self.teamIdx = _teamIndex
    if self.teamIdx ~= nil then
        self.team = CloneTable(GBIns:GetTeam(self.teamIdx))
        self.teamSkill = CloneTable(GBIns:getTeamSkill(self.teamIdx))
    else
        self.team = {}
        self.teamSkill = {}
    end

    self:refreshModuleSkills()
    self:refreshModuleCount()
end
--左右切换队伍
function CommonSkillEditPage:OnSwipTeam(num)
    self.nowIndex = self.nowIndex + num
    if self.nowIndex > #self.teamList then
        self.nowIndex = 1
    elseif self.nowIndex < 1 then
        self.nowIndex = #self.teamList
    end

    self:toIndexTeam(self.nowIndex)
end
--根据按钮index来切换队伍
function CommonSkillEditPage:toIndexTeam(idx)
    self.nowIndex = idx
    self.team_name.text = GBIns:getTeamNameByIdx(self.teamList[self.nowIndex])
    for k, v in pairs(self.TeamTags) do
        v:MakeSelected(k == self.nowIndex)
    end

    self:changeTeam(self.teamList[self.nowIndex])
end

--从表里拿模块
function CommonSkillEditPage:GetModuleSkillList()
    self.ShowList_ModuleSkill = {}
    -- self.ModuleSkills = {}
    -- local GameConfig = GameConfig.instance()
    -- local HeroList = GameConfig.CommonCards
    self.OpenList = {}

    --已解锁技能
    for k, v in pairs(GBIns.common_skills) do
        local cfg = CommonSkillConfig.instance():getConfigById(v.module_id)
        table.insert(self.OpenList, cfg)
        table.insert(self.ShowList_ModuleSkill, cfg)
    end
    if self.type == 2 then
        --全部
        for k, v in pairs(CommonSkillConfig.instance().cfgs) do
            if not GBIns:isModuleUnlock(v.id) then
                table.insert(self.ShowList_ModuleSkill, v)
            end
        end
    end
--[[
    table.sort(
        self.ShowList_ModuleSkill,
        function(a, b)
            local havea = a.id
            local haveb = b.id
            if self.type == 1 then
                local Skills = self.teamSkill
                for i = 1, #Skills do
                    if Skills[i] == havea then
                        havea = havea - 10000
                    end
                    if Skills[i] == haveb then
                        haveb = haveb - 10000
                    end
                end
            end

            if GBIns:isModuleUnlock(a.id) then
                havea = havea - 500
            end

            if GBIns:isModuleUnlock(b.id) then
                haveb = haveb - 500
            end
            return havea < haveb
        end
    )
    ]]
end

--刷新模块
function CommonSkillEditPage:refreshModuleSkills()
    self:GetModuleSkillList()

    self.SC:ContinueScroll(#self.ShowList_ModuleSkill)
end

function CommonSkillEditPage:OnRefeshModuleSkill(tr, ID)
    local qi = nil
    for k, v in pairs(self.ModuleSkills) do
        if v.transform == tr then
            qi = v
        end
    end

    if qi == nil then
        qi = ModuleSkillItem:New(tr, handler(self, self.ChoseModuleSkill))
        table.insert(self.ModuleSkills, qi)
    end

    --是否使用
    qi:refreshMe(self.ShowList_ModuleSkill[ID])
    for k, v in pairs(self.teamSkill) do
        if v == qi.SID then
            qi:MakeSelect(true)
        end
    end
end

function CommonSkillEditPage:checkModuleSkill(sid)
    for k, v in ipairs(self.OpenList) do
        if v == sid then
            return true
        end
    end
    return false
end

function CommonSkillEditPage:ChoseModuleSkill(_hi)
    return AsyncUI.run(function()
    if _hi.IsLock then
        AsyncUI.new(researchUnlockBox, AsyncUI.action(function(onend)
                GBIns:unlockCommonSkill(
                    AsyncUI.action(function()
                        self:refreshModuleSkills()
                        if onend then
                            onend()
                        end
                        self:refreshUnlockNum()
                    end, true, false),
                    NOP
                )
            end, true, false))
        return
    end

    if self.type == 2 then
        --升级技能
        local userM = GBIns:getModule(_hi.mid)
        local skillId = CommonSkillConfig.instance():getSkillByLv(_hi.mid, userM.lv + 1)
        if skillId then
            AsyncUI.new(researchLvupBox, _hi.mid, AsyncUI.action(function(onend)
                    GBIns:lvUpCommonSkill(
                        _hi.mid,
                        AsyncUI.action(function()
                            _hi:refreshMe(_hi.MJO)
                            self:refreshUnlockNum()
                            if onend ~= nil then
                                onend()
                            end
                        end, true, false),
                        NOP
                    )
                end, true, false))
        else
            PopBox:ShowPopID(20234)
        end
    elseif self.type == 1 then
        --选择技能
        local isIn = false
        for k, v in pairs(self.teamSkill) do
            if v == _hi.SID then
                _hi:MakeSelect(false)
                isIn = true
                table.remove(self.teamSkill, k)
                break
            end
        end

        if not isIn then
            if #self.teamSkill >= self.limit then
                PopBox:ShowPopTex(string.format(GetUITransTex(11200), self.limit))
            else
                table.insert(self.teamSkill, _hi.SID)
                _hi:MakeSelect(true)
            end
        end

        self:refreshModuleCount()
    end

    end)
end

function CommonSkillEditPage:refreshModuleCount()
    self.moduleNum.text = "0" .. #self.teamSkill
end

function CommonSkillEditPage:refreshUnlockNum()
    self.unlockNum.text = formatNum(table.length(GBIns.common_skills))
end

--关闭模块
function CommonSkillEditPage:OnModuleCloseClick()
    self:SaveModule(
        AsyncUI.action(function()
            self:Show(false)
            if self.onBack ~= nil then
                self.onBack()
            end
        end, true, false)
    )
end

function CommonSkillEditPage:onModulebackHomeBtnClick()
    if self.onHomeBack ~= nil then
        self.onHomeBack()
    end
end

function CommonSkillEditPage:SaveModule(back)
    local TeamJS = {}
    local needSaveTeam = false

    local GBTeam = GBIns:getTeamSkill(self.teamIdx)
    local myTeam = self.teamSkill
    local max = #myTeam

    -- for j = max, 1, -1 do
    --     --check fetter skill is in now list
    --     if myTeam[j] > 10005 and table.indexOf(self.OpenList, myTeam[j]) == nil then
    --         table.remove(myTeam, j)
    --     end
    -- end

    if #GBTeam ~= #myTeam then
        needSaveTeam = true
    else
        local num = 0
        for j = 1, #myTeam do
            if table.indexOf(GBTeam, myTeam[j]) == nil then
                needSaveTeam = true
                break
            end
        end
    end

    if needSaveTeam then
        GBIns:equipCommonSkill(self.teamIdx, self.teamSkill, AsyncUI.action(function()
            PopBox:ShowPopID(20238)
            if back then
                back()
            end
        end, true, false), NOP)
    else
        if back then
            back()
        end
    end
end


AsyncUI.install(CommonSkillEditPage, "ControllerLayer.Team.CommonSkillEditPage", 5, true)
return CommonSkillEditPage

local AsyncUI = require("Utils.AsyncUI")
local TeamAIManual = {}

TeamAIManual.__index = TeamAIManual

local LuaResManager = require("Utils.LuaResManager")
local TeamAIRoleItem = import(".AIManual.TeamAIRoleItem")
local SkillSortLayer = import(".AIManual.SkillSortLayer")
local UnitConfig = import("Config.UnitConfig")

function TeamAIManual:New(root, onfinished, onAllFinished, teamIndex, aiData, testTeam, onloadcomplete)
    local self = {}
    setmetatable(self, TeamAIManual)
    self.root = root
    self.onfinished = onfinished
    self.onAllFinished = onAllFinished
    self.teamIndex = teamIndex
    self.aiData = aiData
    self.testTeam = testTeam
    self._uiClass = TeamAIManual
    return AsyncUI.begin(self, "ControllerLayer.Team.TeamAIManual", AsyncUI.pack(root, onfinished, onAllFinished, teamIndex, aiData, testTeam), onloadcomplete)
end

function TeamAIManual:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Team/TeamAIManual"
    }, oncomplete)
end

function TeamAIManual:afterpreload(root, onfinished, onAllFinished, teamIndex, aiData, testTeam)



    self.onFinish = onfinished
    self.onAllFinish = onAllFinished
    self.teamIndex = teamIndex
    self.testTeam = testTeam
    local manualData = self:handlerData(aiData)

    LuaResManager:loadRes(
        "Team",
        "TeamAIManual",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(root)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end, true, false)
    )

    self.roleItems = {}
    for i = 1, 4 do
        local pp = TeamAIRoleItem:New(self.transform:Find("roles/role" .. i), manualData[i], i)
        pp:setBtnFunc(handler(self, self.onRoleDragStart), handler(self, self.onRoleDraging), handler(self, self.onRoleDragEnd), handler(self, self.openSortLayer))
        table.insert(self.roleItems, pp)
    end

    self.sortLayer =
        SkillSortLayer:New(
        self.transform:Find("PopCVS/SkillSortLayer"),
        AsyncUI.action(function(data)
            self.settingRole:changeData(data)
        end, true, false)
    )

    self.transform:Find("Hometitle/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:saveData(
                AsyncUI.action(function(data)
                    self.sortLayer:destoryMe()
                    destroy(self.gameObject)
                    if self.onFinish ~= nil then
                        self.onFinish(data)
                    end
                end, true, false)
            )
        end, true, false)
    )

    self.transform:Find("Hometitle/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:saveData(
                AsyncUI.action(function(data)
                    self.sortLayer:destoryMe()
                    destroy(self.gameObject)
                    if self.onAllFinish ~= nil then
                        self.onAllFinish(data)
                    end
                end, true, false)
            )
        end, true, false)
    )

    self.transform:Find("Hometitle/RuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onRuleClick))
    --self.transform:Find("Hometitle/RuleBtn").gameObject:SetActive(false)

    if UnityEngine.PlayerPrefs.GetInt("AIManualState", 0) == 0 then
        UnityEngine.PlayerPrefs.SetInt("AIManualState", 1)
        self:onRuleClick()
    end

    return self

end

function TeamAIManual:onRuleClick( )
    TutoInfoBox:ShowMultiTutoImg2({"order1", "order2", "order3", "order4", "order5"}, nil)
end

function TeamAIManual:handlerData(data)
    local team = nil
    if self.teamIndex ~= nil then
        team = GBIns:GetTeam(self.teamIndex)
    else
        team = self.testTeam.team
    end

    local aiData = data or {}
    local handleredData = {}

    for k, v in pairs(aiData) do
        if table.indexOf(team, tonumber(v.hid)) then
            --处理通用技能
            table.insert(handleredData, v)
            v.common_skill = self:handlerCommonSkill(v.common_skill)
        else
            --不在当前队伍的角色存到本地。
        end
    end

    table.sort(
        handleredData,
        AsyncUI.action(function(a, b)
            return a.order < b.order
        end, true, false)
    )

    local order = 1
    for k, v in pairs(handleredData) do
        v.order = order
        order = order + 1
    end

    for k, v in pairs(team) do
        if tonumber(v) > 0 then
            local handlered = false
            for _, data in pairs(handleredData) do
                if data.hid == tonumber(v) then
                    handlered = true
                    break
                end
            end
            if not handlered then
                local genData = self:generateDefaultRoleData(tonumber(v), order)
                genData.order = order
                table.insert(handleredData, genData)
                order = order + 1
            end
        end
    end

    return handleredData
end

function TeamAIManual:handlerCommonSkill(commonSkills)
    local teamCommon
    if self.testTeam then
        teamCommon = self.testTeam.skill or {}
    else
        teamCommon = GBIns:getTeamSkill(self.teamIndex)
    end
    local handleredArr = {}
    if commonSkills == nil then
        commonSkills = {}
    end
    for k, v in pairs(commonSkills) do
        if table.indexOf(teamCommon, tonumber(v)) ~= nil then
            table.insert(handleredArr, tonumber(v))
        end
    end
    return handleredArr
end

function TeamAIManual:openSortLayer(roleItem, isCom)
    self.settingRole = roleItem
    self.sortLayer:Show(true, roleItem.data, isCom, self.teamIndex, self.testTeam)
end

function TeamAIManual:changeRole(dragHero, switchHero)
    local tempData = dragHero.data
    local tempView = dragHero.roleView
    dragHero:changeData(switchHero.data)
    dragHero:refreshView(switchHero.roleView)
    switchHero:changeData(tempData)
    switchHero:refreshView(tempView)
end

function TeamAIManual:saveData(onend)
    local data = {}
    for k, v in pairs(self.roleItems) do
        data["hero_" .. v.hid] = v.data
    end

    if self.testTeam then
        if onend then
            onend(data)
        end
    else
        GBIns:saveTeamAI(
            self.teamIndex,
            data,
            AsyncUI.action(function()
                if onend then
                    onend()
                end
            end, true, false),
            NOP
        )
    end
end

function TeamAIManual:generateDefaultRoleData(hid)
    local data = nil
    if false then
        --检查本地有没有存该角色的档案
    else
        data = {
            hid = hid,
            common_release_type = 2,
            common_skill = {},
            skill = {}
        }
        local unitCfg = UnitConfig.instance():getHeroCfgById(hid)
        local skills = {}
        for k, v in pairs(unitCfg.Skills) do
            table.insert(skills, v)
        end
        table.insert(skills, unitCfg.ult)
        table.insert(skills, -1000) --普通攻击
        for k, v in pairs(skills) do
            table.insert(data.skill, {id = v, order = -1})
        end
    end

    return data
end

function TeamAIManual:onRoleDragStart(ri)
    if ri.hid ~= nil and ri.hid > 0 then
        self.dragRole = ri
    end
end

function TeamAIManual:onRoleDraging()
    if self.dragRole then
        local mousePos = UnityEngine.Input.mousePosition
        local wPos = getUICamera():GetComponent("Camera"):ScreenToWorldPoint(mousePos)
        self.dragRole.roleView.transform.position = Vector3(wPos.x, wPos.y, 0)
    end
end

function TeamAIManual:onRoleDragEnd(ri)
    if self.dragRole then
        local mousePos = UnityEngine.Input.mousePosition
        local switchRole = nil

        for k, v in pairs(self.roleItems) do
            if
                v.hid ~= nil and v.hid > 0 and UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(v.transform, Vector2(mousePos.x, mousePos.y), getUICamera():GetComponent("Camera")) and
                    v ~= self.dragRole
             then
                switchRole = v
                break
            end
        end

        if switchRole ~= nil then
            self:changeRole(self.dragRole, switchRole)
        else
            self.dragRole.roleView.localPosition = self.dragRole.roleOrgPos
            self.dragRole = nil
        end
    end
end


AsyncUI.install(TeamAIManual, "ControllerLayer.Team.TeamAIManual", 7, true)
return TeamAIManual

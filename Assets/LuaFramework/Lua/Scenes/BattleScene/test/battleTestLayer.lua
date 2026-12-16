local AsyncUI = require("Utils.AsyncUI")
local battleTestLayer = {}

battleTestLayer.__index = battleTestLayer

local testRole = import("Scenes.BattleScene.test.testRole")
local TestCharSelectLayer = import("Scenes.BattleScene.test.TestCharSelectLayer")
local SkillSetLayer = import(".SkillSetLayer")
local TestDressSelectLayer = import(".TestDressSelectLayer")
local BattleData = import("Scenes.BattleScene.BattleData")
local BattleLogic = import("Scenes.BattleScene.BattleLogic")
local TeamAIManual = import("ControllerLayer.Team.TeamAIManual")

myHeros = {}
enemyHeros = {}

LuaFramework.FileUtil.Instance:LoadFile(
    "myHeros.txt",
    function(str)
        if not string.IsNullOrEmpty(str) then
            local data = json.decode(str)
            for k, v in pairs(data) do
                myHeros[tostring(v.hid)] = v
            end
        end
    end
)

LuaFramework.FileUtil.Instance:LoadFile(
    "enemyHeros.txt",
    function(str)
        if not string.IsNullOrEmpty(str) then
            local data = json.decode(str)
            for k, v in pairs(data) do
                enemyHeros[tostring(v.hid)] = v
            end
        end
    end
)

function saveHero(data, isMe)
    if data.hid then
        local dic = nil
        local fileName = nil
        if isMe then
            dic = myHeros
            fileName = "myHeros.txt"
        else
            dic = enemyHeros
            fileName = "enemyHeros.txt"
        end
        dic[tostring(data.hid)] = data
        LuaFramework.FileUtil.Instance:SaveFile(json.encode(dic), fileName)
    end
end

function getHeroByHid(hid, isMe)
    local dic = nil
    local fileName = ""
    if isMe then
        dic = myHeros
    else
        dic = enemyHeros
        fileName = "enemyHeros.txt"
    end
    return dic[tostring(hid)]
end

function battleTestLayer:New(tr)
    return AsyncUI.run(function()
    local self = {}
    setmetatable(self, battleTestLayer)

    self.transform = tr
    self.gameObject = tr.gameObject

    local teamTr = self.transform:Find("TeamList")
    self.charSelect = AsyncUI.new(TestCharSelectLayer, teamTr)
    self.charSelect:Show(false)

    self.skillUp = SkillSetLayer:New(self.transform:Find("SkillUp"), nil, NOP, NOP)
    self.skillUp:Show(false)

    self.dressSelect = TestDressSelectLayer:New(self.transform:Find("DressList"))
    self.dressSelect:Show(false)

    self.myTeamGo = self.transform:Find("myTeam").gameObject
    self.enemyTeamGo = self.transform:Find("enemyTeam").gameObject

    self.commonSkill1 = self.myTeamGo.transform:Find("commonSkill"):GetComponent("InputField")
    self.commonSkill2 = self.enemyTeamGo.transform:Find("commonSkill"):GetComponent("InputField")
    self.myTeamGo.transform:Find("btnAI"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:openAIManual(1)
        end
    )

    self.enemyTeamGo.transform:Find("btnAI"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:openAIManual(2)
        end
    )

    self.myTeamGo.transform:Find("btnClearAI"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:clearAI(1)
        end
    )

    self.enemyTeamGo.transform:Find("btnClearAI"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:clearAI(2)
        end
    )

    self.isFirstTxt = self.transform:Find("isFirst"):GetComponent("InputField")

    self.showTeamFlag = 0
    self.myTeamGo:SetActive(true)
    self.enemyTeamGo:SetActive(false)

    local switchBtn = self.transform:Find("switchBtn")
    switchBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.switchPage))

    local startBtn = self.transform:Find("startBtn")
    startBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:onStartClick(true)
    end)
    local manualBtn = self.transform:Find("manualBtn")
    manualBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:onStartClick(false)
    end)
    local saveBtn = self.transform:Find("saveBtn")
    saveBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.saveData))
    local quickBtn = self.transform:Find("quickBtn")
    quickBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onQuickBattle))

    self.countInput = self.transform:Find("countInput"):GetComponent("InputField")
    self.statisticTxt = self.transform:Find("statisticTxt"):GetComponent("Text")

    self.myTeamRole = {}
    self.enemyTeamRole = {}
    for i = 1, 4 do
        local myRoleItem = self.transform:Find("myTeam/scroll/Mask/List/role" .. i)
        local pp1 =
            testRole:New(
            myRoleItem,
            function(item)
                self.charSelect:Show(true, item)
            end,
            function(item)
                self.dressSelect:Show(true, item)
            end,
            function(item)
                self.skillUp:Show(true, item)
            end,
            i,
            true
        )
        table.insert(self.myTeamRole, pp1)
        local enemyRoleItem = self.transform:Find("enemyTeam/scroll/Mask/List/role" .. i)
        local pp2 =
            testRole:New(
            enemyRoleItem,
            function(item)
                self.charSelect:Show(true, item)
            end,
            function(item)
                self.dressSelect:Show(true, item)
            end,
            function(item)
                self.skillUp:Show(true, item)
            end,
            i,
            false
        )
        table.insert(self.enemyTeamRole, pp2)
    end

    self.transform:Find("backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    self:loadData()

    return self

    end)
end

function battleTestLayer:Show(b)
    self.gameObject:SetActive(b)
end

function battleTestLayer:clearAI(id)
    if id == 1 then
        self.myTeamAIData = nil
    else
        self.enemyTeamAIData = nil
    end

    self:saveData()
end

function battleTestLayer:switchPage()
    self.showTeamFlag = (self.showTeamFlag + 1) % 2
    self.myTeamGo:SetActive(self.showTeamFlag == 0)
    self.enemyTeamGo:SetActive(self.showTeamFlag == 1)
end

function battleTestLayer:openAIManual(id)
    return AsyncUI.run(function()
    self:saveData()
    local teamRoles = nil
    local commonSkillTxt = nil
    if id == 1 then
        teamRoles = self.myTeamRole
        commonSkillTxt = self.commonSkill1
    else
        teamRoles = self.enemyTeamRole
        commonSkillTxt = self.commonSkill2
    end

    local teamData = {}
    teamData.team = {}
    for k, v in pairs(teamRoles) do
        if v.hid == nil then
            table.insert(teamData.team, -1)
        else
            table.insert(teamData.team, v.hid)
        end
    end
    teamData.skill = {}
    local str2 = commonSkillTxt.text or ""
    for itemstr in string.gmatch(str2, "%d+") do
        table.insert(teamData.skill, tonumber(itemstr))
    end
    AsyncUI.new(TeamAIManual, self.transform.parent, function(data)
            self:saveAIData(data, id)
        end, NOP, nil, self:getAIData(id), teamData)

    end)
end

function battleTestLayer:getAIData(id)
    if id == 1 then
        return self.myTeamAIData
    else
        return self.enemyTeamAIData
    end
end

function battleTestLayer:saveAIData(data, id)
    if id == 1 then
        self.myTeamAIData = data
    else
        self.enemyTeamAIData = data
    end

    self:saveData()
    -- local filename = ""
    -- if id == 1 then
    --     filename = "myteamAI.txt"
    -- else
    --     filename = "enemyTeamAI.txt"
    -- end

    -- LuaFramework.FileUtil.Instance:SaveFile(json.encode(data), filename)
end

function battleTestLayer:saveData()
    local data = {}
    data.my_team_pms = {}
    for k, v in pairs(self.myTeamRole) do
        local tmp = v:generateData()
        if tmp then
            table.insert(data.my_team_pms, tmp)
        end
    end

    data.enemy_team_pms = {}
    for k, v in pairs(self.enemyTeamRole) do
        local tmp = v:generateData()
        if tmp then
            table.insert(data.enemy_team_pms, tmp)
        end
    end

    data.my_common_skills = {}
    data.enemy_common_skills = {}
    local str1 = self.commonSkill1.text or ""
    for itemstr in string.gmatch(str1, "%d+") do
        table.insert(data.my_common_skills, tonumber(itemstr))
    end

    local str2 = self.commonSkill2.text or ""
    for itemstr in string.gmatch(str2, "%d+") do
        table.insert(data.enemy_common_skills, tonumber(itemstr))
    end

    data.myTeamAIData = self.myTeamAIData
    data.enemyTeamAIData = self.enemyTeamAIData

    LuaFramework.FileUtil.Instance:SaveFile(json.encode(data), "test.txt")
end

function battleTestLayer:getBattleData()
    local data = {}
    data.my_team_pms = {}
    for k, v in pairs(self.myTeamRole) do
        local tmp = v:generateBattleData()
        if tmp then
            table.insert(data.my_team_pms, tmp)
        end
    end

    data.enemy_team_pms = {}
    for k, v in pairs(self.enemyTeamRole) do
        local tmp = v:generateBattleData()
        if tmp then
            table.insert(data.enemy_team_pms, tmp)
        end
    end

    data.my_common_skills = {}
    data.enemy_common_skills = {}
    data.my_common_skills = {}
    data.enemy_common_skills = {}
    local str1 = self.commonSkill1.text or ""
    for itemstr in string.gmatch(str1, "%d+") do
        table.insert(data.my_common_skills, tonumber(itemstr))
    end

    local str2 = self.commonSkill2.text or ""
    for itemstr in string.gmatch(str2, "%d+") do
        table.insert(data.enemy_common_skills, tonumber(itemstr))
    end

    data.customer_ai_myteam = self.myTeamAIData
    data.customer_ai_enemy = self.enemyTeamAIData

    data.map = 17
    data.ball = 1
    data.seed = os.time() % 1000
    data.buff = {}
    data.isPVP = false
    data.cond1 = nil
    data.first = 2
    --tonumber(self.isFirstTxt) or 2
    data.summon = nil
    data.stageID = 4
    data.cond1 = nil
    data.weather = 2001
    data.win_cond = 10001
    data.att_rate = "0|0|0|0|0"
    data.map_max_x = 9
    data.map_max_y = 5
    data.is_bigmap = false
    data.tile_config = nil
    data.lineup_allow = 195
    data.miss_ref = nil
    data.value_factor = nil
    data.is_boss = false
    data.boss_id = 0
    data.hurt_add = 0
    data.max_round = nil
    data.lose_cond = 20001
    data.pre_warning_cfg = nil
    data.outer_npc = nil
    data.mirror = nil
    data.enemy_buff = nil
    data.enemy_drawcard = true
    data.no_action = nil
    data.no_ref = nil
    data.isMyTeamAI = true
    data.scheck = false
    data.isAsynPVP = true

    return data
end

function battleTestLayer:onStartClick(isAuto)
    self:saveData()
    self:startBattle(isAuto)
end

function battleTestLayer:startBattle(isAuto)
    BattleSceneFrom = "PUPPETTEST"
    BattleData.pms = self:getBattleData()
    BattleData.pms.isMyTeamAI = isAuto or false
    SwitchToScene("BattleScene") --跳转到战斗场景
end

function battleTestLayer:onQuickBattle()
    self.statisticTxt.text = ""
    self:saveData()
    BattleData.pms = self:getBattleData()
    local reformationInfo = {}
    local id = 1
    for k, v in pairs(BattleData.pms.my_team_pms) do
        local tmp = {}
        tmp.x = v.x
        tmp.y = v.y
        tmp.id = id
        id = id + 1
        table.insert(reformationInfo, tmp)
    end

    local cmds = {
        {info = reformationInfo, flag = false, current_round = 0, cmd = "battleMsg", team = false, bcmd = "reformation"}
    }

    -- coroutine.start(function()
    local startTime = os.time()
    local winCnt = 0
    local loseCnt = 0
    local cnt = 0
    local total = tonumber(self.countInput.text) or 1
    local onVerifyEnd = function(b)
        if b then
            winCnt = winCnt + 1
        else
            loseCnt = loseCnt + 1
        end
        cnt = cnt + 1
        self.statisticTxt.text = "当前场次:" .. cnt .. "/" .. total .. "  胜利场数：" .. winCnt
    end
    coroutine.start(
        function()
            for i = 1, total do
                local inTime = os.time()
                BattleData.pms.seed = math.random(1000)
                luaIdePrintWarn("BattleData.pms.seed " .. BattleData.pms.seed)

                self:VerifyBattle(cmds, BattleData.pms, onVerifyEnd)
                if not AsyncUI.step(2) then return end
            end
            local finishTime = os.time()

            self.statisticTxt.text = "胜率: " .. winCnt / (winCnt + loseCnt) .. "  场次:" .. winCnt .. "/" .. (winCnt + loseCnt) .. "   用时：" .. (finishTime - startTime)
        end
    )

    -- end)
end

function battleTestLayer:VerifyBattle(opstr, _data, onend)
    local printOrgFunc = print
    print = NOP

    local deepcopy = function(object)
        local lookup_table = {}
        local function _copy(object)
            if type(object) ~= "table" then
                return object
            elseif lookup_table[object] then
                return lookup_table[object]
            end
            local new_table = {}
            lookup_table[object] = new_table
            for index, value in pairs(object) do
                new_table[_copy(index)] = _copy(value)
            end
            return setmetatable(new_table, getmetatable(object))
        end

        return _copy(object)
    end

    local data = deepcopy(_data)
    data.isP1 = true
    local _battleLogic = BattleLogic:New(data)
    -- xpcall(
    --     function()
            _battleLogic.debugServerStepDelegate = function(info, msg)
                if msg ~= nil then
                end
            end
        
            _battleLogic:startBattle()
            local cmds = opstr --json.decode(opstr);
        
            while (#_battleLogic.next_delegates > 0) do
                _battleLogic:runLogicStep()
            end
        
            for i = 1, #cmds do
                local cmd = cmds[i]
                _battleLogic:executeMsg(cmd)
                while (#_battleLogic.next_delegates > 0) do
                    _battleLogic:runLogicStep()
                end
            end
        
            print = printOrgFunc
        
            local res = _battleLogic:getBattleResult()
        
            onend(_battleLogic:isWin())
    --     end,
    --     function()
    --         luaIdePrintWarn("error is seed is " .. data.seed)
    --         self:saveRecord(data, _battleLogic)
    --     end
    -- )
end

function battleTestLayer:saveRecord(pms, battleLogic)
    local base_pms = json.decode(CloneTable(pms))
    base_pms.seed = battleLogic.base_seed
    local battledata = {data = base_pms, cmds = battleLogic.running_msgs}
    local _jsData = json.encode(battledata)

    local _id = GBIns.id

    NetMgr:RequestAPI(
        "BattleRecording/saveRecording",
        {
            jsData = _jsData,
            uid = _id,
            ver = Ver.version()
        },
        function(resp)
            --print("data_txt:"..resp.DataAsText);
            if UnityEngine.Application.isEditor and IS_EDITING == true then
                local data_txt = Util.Decompress(resp.Data)
                UnityEngine.Debug.Log("data_txt:" .. data_txt)
                --print("data_txt:"..data_txt)
                local data = json.decode(data_txt)
                luaIdePrintWarn("record id is " .. data.obj)
            end
        end,
        function()
        end
    )
end

function battleTestLayer:loadData()
    LuaFramework.FileUtil.Instance:LoadFile(
        "test.txt",
        function(str)
            if not string.IsNullOrEmpty(str) then
                local data = json.decode(str)
                for k, v in pairs(data.my_team_pms) do
                    self.myTeamRole[k]:initByData(v)
                end

                for k, v in pairs(data.enemy_team_pms) do
                    self.enemyTeamRole[k]:initByData(v)
                end

                local str1 = ""
                for k, v in pairs(data.my_common_skills) do
                    str1 = str1 .. v .. "|"
                end
                self.commonSkill1.text = str1

                local str2 = ""
                for k, v in pairs(data.enemy_common_skills) do
                    str2 = str2 .. v .. "|"
                end
                self.commonSkill2.text = str2

                self.myTeamAIData = data.myTeamAIData
                self.enemyTeamAIData = data.enemyTeamAIData
            end
        end
    )
end

return battleTestLayer

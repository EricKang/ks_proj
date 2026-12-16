--print("lua battle start");
package.path = package.path ..';lua\\?.lua';

require "Common.functions"
function import(moduleName, currentModuleName)
    local currentModuleNameParts
    local moduleFullName = moduleName
    local offset = 1 
    while true do
        if string.byte(moduleName, offset) ~= 46 then -- .
            moduleFullName = string.sub(moduleName, offset)
            if currentModuleNameParts and #currentModuleNameParts > 0 then
                moduleFullName = table.concat(currentModuleNameParts, ".") .. "." .. moduleFullName
            end
            break
        end
        --print("moduleName:"..moduleName)
        --print("###"..string.byte(moduleName, offset))
        offset = offset + 1
        --print("currentModuleNameParts:"..currentModuleNameParts)
        --print("currentModuleName"..currentModuleName)
        if not currentModuleNameParts then
            if not currentModuleName then
                local n,v = debug.getlocal(3, 1)
                currentModuleName = v
            end
            currentModuleNameParts = string.split(currentModuleName, ".")
        end
        table.remove(currentModuleNameParts, #currentModuleNameParts)
    end
    return require(moduleFullName)


    --[[local ss = debug.getinfo(2, "S").source:sub(1)
    -- print(ss)
    -- print(moduleName)
    if ss ~= nil then
        ss1 = ss
        ss = string.match(ss, "^.*/") 
        if ss == nil then
            ss = string.match(ss1, "^.*\\")
        end
        if string.find(ss, ".\\") ~= nil then
            ss = string.sub(ss, -(#ss-2))
        end
        if string.sub(moduleName, 1,1) == "."  then
            moduleName = string.sub(moduleName, 1-#moduleName)
        end
        while string.sub(moduleName, 1,1) == "." do
            moduleName = string.sub(moduleName, 1-#moduleName)
            -- print("pre"..ss)
            ss = string.sub(ss, 1, #ss-1)
            ss1 = ss
            ss = string.match(ss, "^.*/") 
            if ss == nil then
                ss = string.match(ss1, "^.*\\")
            end
            -- print("after"..ss)
        end
        moduleName = "."..moduleName
        ss = string.sub(ss, 1, #ss-1)
    else 
        ss = ""
    end
    -- print("end"..ss)
    return require(ss..moduleName)]]
end

--require "Common.define"
require "ServerEnd.json"

local BattleLogic = import ".Scenes.BattleScene.BattleLogic" ; --核心游戏类


org_print = print;
print = function() end
server_print = org_print
--操作指令
local cmds = {}

function VerifyBattle( opstr, data )
    -- body
    -- print(opstr)
    -- print(data)
    local _battleLogic = BattleLogic:New(data);
    _battleLogic.isP1 = true;
    _battleLogic.debugServerStepDelegate = function(info,msg) 
        if msg ~= nil then
            --org_print(json.encode(msg))
        end
        --org_print(info)
    end;

    _battleLogic:startBattle();
    cmds = opstr --json.decode(opstr);



    while( #_battleLogic.next_delegates > 0 )
    do
        _battleLogic:runLogicStep()
    end

    for i=1,#cmds do
        local cmd = cmds[i];
        _battleLogic:executeMsg(cmd);
        while( #_battleLogic.next_delegates > 0 )
        do
            _battleLogic:runLogicStep()
        end
    end

    --local aa = _battleLogic:printState()

    --print("lua battle end:"..aa);
    --local num = _battleLogic:printDebugNum();
    --org_print("rand num:"..num);
	
	local res = _battleLogic:getBattleResult();
	org_print(json.encode(res));

    --[[
    if _battleLogic:isWin() then
        org_print("_battleLogic is win");
        return true
    else
        org_print("_battleLogic is not win");
        return false
    end]]
    

end

if true then
    --org_print(arg[1]);
    --org_print(arg[2]);
    --return
end
local file_name = arg[1]
local cfgdata = require(file_name)
local json_str = json.decode(cfgdata.cmds) --'[{"info":[{"y":2,"x":2,"id":1},{"y":2,"x":1,"id":2},{"y":3,"x":1,"id":3},{"y":1,"x":1,"id":4}],"flag":false,"cmd":"battleMsg","team":false,"bcmd":"reformation"},{"x":2,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-1,"sk_no":11},{"x":4,"team":false,"hero_id":1,"y":2,"cmd":"battleMsg","ai":-2,"bcmd":"moveto"},{"x":3,"team":false,"hero_id":2,"y":2,"cmd":"battleMsg","ai":-3,"bcmd":"moveto"},{"x":4,"team":false,"hero_id":3,"y":3,"cmd":"battleMsg","ai":-4,"bcmd":"moveto"},{"x":6,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-5,"sk_no":12},{"x":5,"team":false,"hero_id":3,"y":1,"cmd":"battleMsg","ai":-6,"bcmd":"moveto"},{"team":false,"hero_id":3,"tgt_id":8,"cmd":"battleMsg","ai":-7,"bcmd":"attack"},{"x":4,"team":false,"hero_id":4,"y":1,"cmd":"battleMsg","ai":-8,"bcmd":"moveto"},{"team":false,"cmd":"battleMsg","ai":-9,"bcmd":"roundend"},{"x":4,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-10,"sk_no":14},{"x":4,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-11,"sk_no":15},{"x":4,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-12,"sk_no":16},{"x":4,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-13,"sk_no":18},{"x":5,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-14,"sk_no":19},{"x":5,"team":false,"hero_id":1,"y":2,"cmd":"battleMsg","ai":-15,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":7,"cmd":"battleMsg","ai":-16,"bcmd":"attack"},{"x":4,"team":false,"hero_id":2,"y":2,"cmd":"battleMsg","ai":-17,"bcmd":"moveto"},{"team":false,"hero_id":2,"tgt_id":7,"cmd":"battleMsg","ai":-18,"bcmd":"attack"},{"x":6,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-19,"sk_no":20},{"x":3,"team":false,"hero_id":3,"y":3,"cmd":"battleMsg","ai":-20,"bcmd":"moveto"},{"team":false,"hero_id":3,"tgt_id":5,"cmd":"battleMsg","ai":-21,"bcmd":"attack"},{"x":6,"bcmd":"release_skill","team":false,"y":1,"cmd":"battleMsg","ai":-22,"sk_no":17},{"x":5,"team":false,"hero_id":4,"y":1,"cmd":"battleMsg","ai":-23,"bcmd":"moveto"},{"team":false,"hero_id":4,"tgt_id":5,"cmd":"battleMsg","ai":-24,"bcmd":"attack"},{"team":false,"cmd":"battleMsg","ai":-25,"bcmd":"roundend"},{"x":5,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-26,"sk_no":25},{"x":5,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-27,"sk_no":26},{"x":6,"team":false,"hero_id":1,"y":2,"cmd":"battleMsg","ai":-28,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":8,"cmd":"battleMsg","ai":-29,"bcmd":"attack"}]';
local battle_data = json.decode(cfgdata.battledata)--'{"my_team_pms":[{"lv":2,"hp":244,"atk":107,"luk":20,"job":201,"def1":130,"def2":64,"name":"unit_name_10012","attr":1,"move":2,"db_id":372500001,"cfg_id":10012,"skills":[20104,20105,20106],"dressid":20055,"passive":[21011,40013],"manaup":180,"tower_hp":10000,"tower_up":0,"avatarid":10012,"attack_range":1,"x":1,"y":3},{"lv":2,"hp":218,"atk":109,"luk":18,"job":202,"def1":112,"def2":105,"name":"unit_name_10006","attr":1,"move":2,"db_id":372400001,"cfg_id":10006,"skills":[20096,20046,20044],"dressid":20034,"passive":[20042,40007],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10006,"attack_range":2,"x":1,"y":2},{"lv":2,"hp":235,"atk":108,"luk":19,"job":204,"def1":112,"def2":66,"name":"unit_name_10001","attr":1,"move":3,"db_id":372300001,"cfg_id":10001,"skills":[20082,20085,20083],"dressid":20047,"passive":[21012,40009],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10001,"attack_range":3,"x":2,"y":2},{"lv":2,"hp":202,"atk":119,"luk":19,"job":204,"def1":96,"def2":70,"name":"unit_name_10016","attr":1,"move":3,"db_id":372900001,"cfg_id":10016,"skills":[20011,20012,20013],"dressid":20070,"passive":[21030,40007],"manaup":180,"tower_hp":10000,"tower_up":0,"avatarid":10016,"attack_range":3,"x":1,"y":1}],"NpcLv":2,"p2":1,"p1":55700001,"map":"2","ball":3,"seed":414,"buff":[],"isPVP":false,"cond1":10002,"first":1,"summon":null,"stageID":"105","weather":"1001","win_cond":10001,"isEnemyAI":true,"map_max_x":8,"map_max_y":4,"tile_config":null,"lineup_allow":195,"value_factor":null,"enemy_team_pms":[{"isNPC":true,"attack_range":1,"luk":20,"passive":[],"lv":2,"avatarid":30016,"attr":1,"def1":73,"atk":63,"id":30028,"job":206,"fix_skills":[],"name":"腐狼","def2":73,"move":2,"isStand":0,"skills":[],"hp":145,"cfg_id":30028,"x":7,"y":3},{"isNPC":true,"attack_range":1,"luk":20,"passive":[],"lv":2,"avatarid":30016,"attr":1,"def1":73,"atk":63,"id":30028,"job":206,"fix_skills":[],"name":"腐狼","def2":73,"move":2,"isStand":0,"skills":[],"hp":145,"cfg_id":30028,"x":7,"y":2},{"isNPC":true,"attack_range":1,"luk":20,"passive":[],"lv":2,"avatarid":30016,"attr":1,"def1":73,"atk":63,"id":30028,"job":206,"fix_skills":[],"name":"腐狼","def2":73,"move":2,"isStand":0,"skills":[],"hp":145,"cfg_id":30028,"x":6,"y":2},{"isNPC":true,"attack_range":1,"luk":20,"passive":[],"lv":2,"avatarid":30016,"attr":1,"def1":73,"atk":63,"id":30028,"job":206,"fix_skills":[],"name":"腐狼","def2":73,"move":2,"isStand":0,"skills":[],"hp":145,"cfg_id":30028,"x":7,"y":1}],"my_common_skills":[10001,10003,10004,10005]}';

local ver_num = cfgdata.ver
local isP1 = true

if tonumber(isP1) == 1 then
    battle_data.isP1 = true
end

local Ver = require "Scenes.BattleScene.Ver"

local snum = Ver.version()

if ver_num ~= snum then
    --org_print(json.encode({ ver_faild=1 }));--版本号不一致
    --return
end

VerifyBattle(json_str,battle_data);

--org_print(json_str);
--org_print(battle_data);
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
	--org_print('aaa');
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
	--org_print(#cmds);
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


local json_str = json.decode( '[{"info":[{"y":3,"x":2,"id":1},{"y":4,"x":2,"id":2},{"y":2,"x":2,"id":3},{"y":1,"x":2,"id":4}],"flag":false,"cmd":"battleMsg","team":false,"bcmd":"reformation"},{"x":2,"bcmd":"release_skill","team":false,"y":4,"cmd":"battleMsg","ai":-1,"sk_no":12},{"x":2,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-2,"sk_no":10},{"x":8,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-3,"sk_no":13},{"team":false,"hero_id":1,"tgt_id":5,"cmd":"battleMsg","ai":-4,"bcmd":"attack"},{"x":5,"team":false,"hero_id":1,"y":2,"cmd":"battleMsg","ai":-5,"bcmd":"moveto"},{"x":4,"team":false,"hero_id":2,"y":4,"cmd":"battleMsg","ai":-6,"bcmd":"moveto"},{"x":5,"team":false,"hero_id":3,"y":2,"cmd":"battleMsg","ai":-7,"bcmd":"moveto"},{"x":7,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-8,"sk_no":11},{"x":5,"team":false,"hero_id":3,"y":1,"cmd":"battleMsg","ai":-9,"bcmd":"moveto"},{"team":false,"hero_id":3,"tgt_id":5,"cmd":"battleMsg","ai":-10,"bcmd":"attack"},{"x":4,"team":false,"hero_id":4,"y":1,"cmd":"battleMsg","ai":-11,"bcmd":"moveto"},{"team":false,"cmd":"battleMsg","ai":-12,"bcmd":"roundend"},{"x":6,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-13,"sk_no":20},{"x":6,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-14,"sk_no":22},{"x":6,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-15,"sk_no":24},{"x":5,"team":false,"hero_id":1,"y":3,"cmd":"battleMsg","ai":-16,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":8,"cmd":"battleMsg","ai":-17,"bcmd":"attack"},{"x":5,"bcmd":"release_skill","team":false,"y":4,"cmd":"battleMsg","ai":-18,"sk_no":23},{"team":false,"hero_id":2,"tgt_id":8,"cmd":"battleMsg","ai":-19,"bcmd":"attack"},{"x":4,"team":false,"hero_id":2,"y":3,"cmd":"battleMsg","ai":-20,"bcmd":"moveto"},{"team":false,"hero_id":3,"tgt_id":8,"cmd":"battleMsg","ai":-21,"bcmd":"attack"},{"x":5,"team":false,"hero_id":3,"y":1,"cmd":"battleMsg","ai":-22,"bcmd":"moveto"},{"x":4,"bcmd":"release_skill","team":false,"y":1,"cmd":"battleMsg","ai":-23,"sk_no":21},{"x":4,"team":false,"hero_id":4,"y":3,"cmd":"battleMsg","ai":-24,"bcmd":"moveto"},{"team":false,"hero_id":4,"tgt_id":8,"cmd":"battleMsg","ai":-25,"bcmd":"attack"},{"team":false,"cmd":"battleMsg","ai":-26,"bcmd":"roundend"},{"x":5,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-27,"sk_no":31},{"x":5,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-28,"sk_no":32},{"x":5,"team":false,"hero_id":1,"y":1,"cmd":"battleMsg","ai":-29,"bcmd":"moveto"},{"x":6,"bcmd":"release_skill","team":false,"y":1,"cmd":"battleMsg","ai":-30,"sk_no":34},{"x":5,"team":false,"hero_id":1,"y":2,"cmd":"battleMsg","ai":-31,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":6,"cmd":"battleMsg","ai":-32,"bcmd":"attack"},{"x":4,"team":false,"hero_id":2,"y":2,"cmd":"battleMsg","ai":-33,"bcmd":"moveto"},{"x":8,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-34,"sk_no":30},{"x":7,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-35,"sk_no":35},{"x":7,"team":false,"hero_id":2,"y":1,"cmd":"battleMsg","ai":-36,"bcmd":"moveto"},{"team":false,"hero_id":2,"tgt_id":5,"cmd":"battleMsg","ai":-37,"bcmd":"attack"},{"x":4,"bcmd":"release_skill","team":false,"y":3,"cmd":"battleMsg","ai":-38,"sk_no":33},{"x":4,"team":false,"hero_id":4,"y":1,"cmd":"battleMsg","ai":-39,"bcmd":"moveto"},{"x":5,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-40,"sk_no":36},{"x":4,"team":false,"hero_id":4,"y":2,"cmd":"battleMsg","ai":-41,"bcmd":"moveto"},{"team":false,"hero_id":4,"tgt_id":6,"cmd":"battleMsg","ai":-42,"bcmd":"attack"},{"team":false,"cmd":"battleMsg","ai":-43,"bcmd":"roundend"},{"x":8,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-44,"sk_no":41},{"x":8,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-45,"sk_no":43},{"x":8,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-46,"sk_no":44},{"x":6,"team":false,"hero_id":1,"y":1,"cmd":"battleMsg","ai":-47,"bcmd":"moveto"},{"team":false,"hero_id":1,"tgt_id":6,"cmd":"battleMsg","ai":-48,"bcmd":"attack"},{"x":6,"team":false,"hero_id":2,"y":3,"cmd":"battleMsg","ai":-49,"bcmd":"moveto"},{"x":7,"bcmd":"release_skill","team":false,"y":4,"cmd":"battleMsg","ai":-50,"sk_no":45},{"team":false,"hero_id":2,"tgt_id":6,"cmd":"battleMsg","ai":-51,"bcmd":"attack"},{"x":5,"team":false,"hero_id":2,"y":2,"cmd":"battleMsg","ai":-52,"bcmd":"moveto"},{"x":6,"bcmd":"release_skill","team":false,"y":1,"cmd":"battleMsg","ai":-53,"sk_no":42},{"x":5,"team":false,"hero_id":4,"y":1,"cmd":"battleMsg","ai":-54,"bcmd":"moveto"},{"team":false,"hero_id":4,"tgt_id":6,"cmd":"battleMsg","ai":-55,"bcmd":"attack"},{"team":false,"cmd":"battleMsg","ai":-56,"bcmd":"roundend"},{"x":6,"bcmd":"release_skill","team":false,"y":1,"cmd":"battleMsg","ai":-57,"sk_no":50},{"x":6,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-58,"sk_no":53},{"team":false,"hero_id":1,"tgt_id":7,"cmd":"battleMsg","ai":-59,"bcmd":"attack"},{"x":5,"team":false,"hero_id":1,"y":0,"cmd":"battleMsg","ai":-60,"bcmd":"moveto"},{"x":6,"team":false,"hero_id":2,"y":2,"cmd":"battleMsg","ai":-61,"bcmd":"moveto"},{"team":false,"cmd":"battleMsg","ai":-62,"bcmd":"roundend"},{"x":6,"bcmd":"release_skill","team":false,"y":2,"cmd":"battleMsg","ai":-63,"sk_no":57},{"x":5,"team":false,"hero_id":1,"y":0,"cmd":"battleMsg","ai":-64,"bcmd":"moveto"},{"x":8,"bcmd":"release_skill","team":false,"y":0,"cmd":"battleMsg","ai":-65,"sk_no":56}]');
local battle_data = json.decode( '{"my_team_pms":[{"lv":1,"hp":282,"atk":92,"luk":16,"job":201,"def1":145,"def2":44,"name":"unit_name_10012","attr":1,"move":2,"db_id":379100001,"cfg_id":10012,"skills":[20104,20105,20106],"dressid":20067,"passive":[21027,40017],"manaup":180,"tower_hp":10000,"tower_up":0,"avatarid":10012,"attack_range":1,"x":1,"y":3},{"lv":1,"hp":213,"atk":101,"luk":14,"job":202,"def1":117,"def2":101,"name":"unit_name_10006","attr":1,"move":2,"db_id":379000001,"cfg_id":10006,"skills":[20096,20046,20044],"dressid":20020,"passive":[20021,40009],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10006,"attack_range":2,"x":1,"y":2},{"lv":1,"hp":213,"atk":113,"luk":16,"job":204,"def1":97,"def2":79,"name":"unit_name_10001","attr":1,"move":3,"db_id":374900001,"cfg_id":10001,"skills":[20082,20085,20083],"dressid":20032,"passive":[20038,40001],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10001,"attack_range":3,"x":2,"y":2},{"lv":1,"hp":229,"atk":89,"luk":16,"job":206,"def1":123,"def2":85,"name":"unit_name_10004","attr":2,"move":2,"db_id":379200001,"cfg_id":10004,"skills":[20091,20092,20090],"dressid":20033,"passive":[20040,40007],"manaup":140,"tower_hp":10000,"tower_up":0,"avatarid":10004,"attack_range":3,"x":1,"y":1}],"my_common_skills":[10001,10003,10004,10005],"p2":-140001,"p1":56000001,"p1_name":"梵蒂冈电饭锅的","map":null,"ball":1,"seed":54,"buff":[],"isPVP":false,"cond1":null,"first":null,"summon":null,"stageID":"4","weather":"2001","win_cond":10001,"isEnemyAI":true,"map_max_x":8,"map_max_y":4,"tile_config":null,"lineup_allow":195,"value_factor":null,"enemy_team_pms":[{"def1":116,"avatarid":10011,"hp":234,"def2":111,"attack_range":3,"luk":69,"attr":2,"cfg_id":10011,"atk":93,"passive":[],"move":2,"lv":13,"skills":[20072,20073],"job":206,"isNPC":false,"id":10011,"name":"魏子鱼","fix_skills":[],"x":6,"y":2},{"def1":83,"avatarid":10005,"hp":207,"def2":125,"attack_range":3,"luk":46,"attr":2,"cfg_id":10005,"atk":128,"passive":[],"move":2,"lv":13,"skills":[20041,20093],"job":205,"isNPC":false,"id":10005,"name":"苏苏","fix_skills":[],"x":7,"y":2},{"def1":120,"avatarid":10010,"hp":244,"def2":77,"attack_range":3,"luk":71,"attr":1,"cfg_id":10010,"atk":144,"passive":[],"move":3,"lv":13,"skills":[20069,20070],"job":204,"isNPC":false,"id":10010,"name":"K","fix_skills":[],"x":7,"y":1},{"def1":121,"avatarid":10004,"hp":234,"def2":120,"attack_range":3,"luk":67,"attr":2,"cfg_id":10004,"atk":99,"passive":[],"move":2,"lv":13,"skills":[20091,20092],"job":206,"isNPC":false,"id":10004,"name":"依依","fix_skills":[],"x":7,"y":3}],"isMyTeamAI":false,"rev_id":null,"p2_name":"随机名字:14","isAsynPVP":true,"enemy_drawcard":true,"enemy_common_skills":[10001,10003,10004,10005]}');



VerifyBattle(json_str,battle_data);

--org_print(json_str);
--org_print(battle_data);
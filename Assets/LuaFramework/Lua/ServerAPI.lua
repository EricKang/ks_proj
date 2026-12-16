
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
        
        offset = offset + 1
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
end


require "Common.functions"
require "Common.ApiFunctions"

--testCalculation
api_print = print
print = function ( ) 
end
local cmd = arg[1];

if cmd == nil then
	return;
end

if cmd == "testCalculation" then
	local rs = testCalculation(tonumber(arg[2]),tonumber(3))
	api_print (rs);
elseif cmd == "CalcDressProp" then
    --local rs = CalcDressProp( dressid , orgstar , org_lv ,  gt , rank  , lv , star)
    local rs = CalcDressProp( tonumber(arg[2]) , tonumber(arg[3]) , tonumber(arg[4]) ,  arg[5] , tonumber(arg[6])   , 0 , 0 )
    api_print (rs);
elseif cmd == "CalcHeroProp" then
    --local rs = CalcDressProp( dressid , orgstar , org_lv ,  gt , rank  , lv , star)
    local rs = CalcHeroProp( tonumber(arg[2]), tonumber(arg[3]) , arg[4],tonumber(arg[5]),tonumber(arg[6]),tonumber(arg[7])  )
    api_print (rs);
elseif cmd == "GetBattleVer" then
    local Ver = require "Scenes.BattleScene.Ver"
	local snum = Ver.version()
    api_print (snum);
elseif cmd == "NpcConfig" then
    require "ServerEnd.json"

    local NpcConfig = require("Config.NpcConfig");

    local _from_unit = tonumber(arg[5]);
    local from_unit = false
    if  _from_unit == 1 then
        from_unit = true
    end
    local rs = NpcConfig.instance():getHeroDataWithId( tonumber(arg[2]) , tonumber(arg[3]) , arg[4], from_unit )
    --GameConfig getHeroDataWithId( _id , lv , stage_attr)
    api_print (json.encode(rs));
end
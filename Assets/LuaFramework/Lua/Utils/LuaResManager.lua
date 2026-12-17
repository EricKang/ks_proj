local LuaResManager = {}

function LuaResManager:deliverPrefab(prefab, oncallback)
    if prefab == nil then
        oncallback(nil)
        return
    end
    LuaFramework.AsyncSpine.WhenPrefabReady(prefab, oncallback)
end
local util = require "3rd/cjson/util"
--local json = require "cjson"
local print_r = require "3rd/sproto/print_r"


function LuaResManager:loadRes(filename, prefabname, oncallback)
    return require("Utils.AsyncUI").loadRes(filename, prefabname, oncallback)
end


--Data 目录下的文件

--buff
function LuaResManager:loadBuffRes(name, oncreated, onloadcomplete, onerror)
    return newEffect("buff", name, oncreated, onloadcomplete, onerror)
end

function LuaResManager:loadBuffWeather(name, oncreated, onloadcomplete, onerror)
    return newEffect("weather", name, oncreated, onloadcomplete, onerror)
end
--atlas图集
function LuaResManager:loadAtlas(ats, oncallback)
    return require("Utils.AsyncUI").loadAtlas(ats, oncallback)
end

--背景
function LuaResManager:loadBg(bgid, oncallback)
    return require("Utils.AsyncUI").loadContent(
        "Assets/LuaFramework/AB_Datas/Bg/Bg"..bgid..".prefab", oncallback)
end

function LuaResManager:LoadFilesTxt()
    if self.updatefiles == nil then
        self.updatefiles = string.split(LuaFramework.RuntimeAssets.GetResourceFiles(), "\n")
    end
end

function LuaResManager:PlayVoice(name, onstarted, onfinished)
    LuaFramework.RuntimeAssets.PlayVoice(name, onstarted, onfinished)
    return 0
end

function LuaResManager:loadHeroRoomRes( heroid , oncallback )
	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SpineRoom/RoomHero"..heroid..".prefab");
		self:deliverPrefab(prefab, oncallback);

	else
		resMgr:LoadPrefab( "spineroom_roomhero"..heroid ,{ "RoomHero"..heroid } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
		end);
	end
end

--加载图片
function LuaResManager:LoadAbSprite(target, name, oncomplete, onerror)
    loadEventSprite(target, name, oncomplete, onerror)
end
function LuaResManager:loadHeroRes( heroid , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SpineHero/Hero"..heroid..".prefab");
		
		self:deliverPrefab(prefab, oncallback);

	else
		local prefab =LG.AssetMgr.LoadBattleHero(heroid);
		self:deliverPrefab(prefab, oncallback);

		--[[
		resMgr:LoadPrefab( "spinehero_hero"..heroid ,{ "Hero"..heroid } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
		end);
		]]


		--spines_spinehero_hero10013

	end

end

--大Spine
function LuaResManager:loadHeroFgRes( heroid , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then

		if AppConst.IsHexie then
			local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/FgSpine_hexie/SelectSpine"..heroid..".prefab");
			self:deliverPrefab(prefab, oncallback);
		else
			local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/FgSpine/SelectSpine"..heroid..".prefab");
			self:deliverPrefab(prefab, oncallback);
		end



	else

		local prefab =LG.AssetMgr.LoadHomeFg(heroid);
		self:deliverPrefab(prefab, oncallback);

		--[[
		resMgr:LoadPrefab( "fgspine_selectspine"..heroid ,{ "SelectSpine"..heroid } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
		end);
		]]

		--logError(Error)
	end

end




function LuaResManager:loadSkillPrefab(path, oncreated, onloadcomplete, onerror)
    return newEffect("skill", path, oncreated, onloadcomplete, onerror)
end
function LuaResManager:split( str,reps )
    local resultStrList = {}
    string.gsub(str,'[^'..reps..']+',function ( w )
        table.insert(resultStrList,w)
    end)
    return resultStrList
end

function LuaResManager:loadCommonRes(path, oncallback)
    local fullPath = "Assets/LuaFramework/AB_Datas/"..path
    if not string.match(fullPath, "%.prefab$") then fullPath = fullPath..".prefab" end
    return require("Utils.AsyncUI").loadContent(fullPath, function(prefab)
        self:deliverPrefab(prefab, oncallback)
    end)
end

return LuaResManager
local LuaResManager = {}
local util = require "3rd/cjson/util"
--local json = require "cjson"
local print_r = require "3rd/sproto/print_r"


function LuaResManager:loadRes( filename , prefabname , oncallback )
	-- body

	--if false then
	if UnityEngine.Application.isEditor and IS_EDITING == true then

		if LuaResManager.MAPPING == nil then
			local path = Util.DebugLuaPath().."Lua/Utils/ExportResMapping.json";
    		local text = util.file_load(path);

    		

    		LuaResManager.MAPPING = json.decode(text);
		end
		--print_r(LuaResManager.MAPPING);
		--print("filename:"..filename)
		local _mp = LuaResManager.MAPPING[filename]

		local prefab = Util.CreatePrefabWithEditorEnv(_mp[1].."/"..prefabname..".prefab");
		
		oncallback( prefab );
		
	else

		resMgr:LoadPrefab( filename ,{ prefabname } ,function ( _prefabs )
			oncallback( _prefabs[0] );
		end);

	end

end


--Data 目录下的文件

--buff
function LuaResManager:loadBuffRes( buffname , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SkillFx/Buff/buff_"..buffname..".prefab");
		
		oncallback( prefab );

	else
		resMgr:LoadPrefab( "skillfx_buff_buff_"..buffname ,{ "buff_"..buffname } ,function ( _prefabs )
			if _prefabs then
				oncallback( _prefabs[0] );
			else
				luaIdePrintErr("no prefab for buff:" .. buffname)
			end
		end);

		--skillfx_buff_buff_chongdong.unity3d

	end

end

--buff
function LuaResManager:loadBuffWeather( weather_prefab , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then
 
		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SkillFx/Weather/"..weather_prefab..".prefab".."" );
		
		oncallback( prefab );

	else
		resMgr:LoadPrefab( "skillfx_weather_"..weather_prefab,{ ""..weather_prefab } ,function ( _prefabs )
			oncallback( _prefabs[0] );
		end);

		--skillfx_buff_buff_chongdong.unity3d

	end

end

--atlas图集
function LuaResManager:loadAtlas( ats , oncallback )



	if UnityEngine.Application.isEditor and IS_EDITING == true then

		if AppConst.IsHexie then
			local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/Atlas_hexie/"..ats..".prefab");
			oncallback( prefab );
		else
			local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/Atlas/"..ats..".prefab");
			oncallback( prefab );
		end

	else
		resMgr:LoadPrefab( "atlas_"..ats ,{ ats } ,function ( _prefabs )
			oncallback( _prefabs[0] );
		end);

		--spines_spinehero_hero10013

	end

end

--背景
function LuaResManager:loadBg( bgid , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/Bg/Bg"..bgid..".prefab");
		
		oncallback( prefab );

	else

		local prefab =LG.AssetMgr.LoadBgAb(bgid);
		oncallback( prefab );

		--[[
		resMgr:LoadPrefab( "bg_bg"..bgid ,{ "Bg"..bgid } ,function ( _prefabs )
			oncallback( _prefabs[0] );
		end);
		]]

		--spines_spinehero_hero10013
	end

end

--加载file.txt
function LuaResManager:LoadFilesTxt()


	if LuaResManager.updatefiles== nil then
		LuaResManager.updatefiles={};
		
		LuaFramework.FileUtil.Instance:LoadFile(
			"luaframework/files.txt",
			function(_data)

				local str=_data;

				if str=="" or str==nil then
					str=LuaFramework.FileUtil.Instance:LoadFileInPackage("files.txt");
				end

				local temp=string.split(str,'\n');
				for i=1,#temp do

					local name=string.split(temp[i],'|')[1];
					table.insert( LuaResManager.updatefiles,name);
				end


				

			end
		);



	end

end


--播放语音
function LuaResManager:PlayVoice(name)

	local ishave=false;
	if UnityEngine.Application.isEditor then
		ishave=true;
	else
		local tempname=string.format( "sound_voice_jp_%s.unity3d",name );
		for i=1,#LuaResManager.updatefiles do
			if LuaResManager.updatefiles[i]==tempname then
				ishave=true;
				break;
			end
		end
	end

	if ishave then
		return VoiceManager.Instance:PlayVoice(name,function (  )
			
		end);
	else
		return 0;
	end

end

--房间的spine
function LuaResManager:loadHeroRoomRes( heroid , oncallback )
	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SpineRoom/RoomHero"..heroid..".prefab");
		oncallback( prefab );

	else
		resMgr:LoadPrefab( "spineroom_roomhero"..heroid ,{ "RoomHero"..heroid } ,function ( _prefabs )
			oncallback( _prefabs[0] );
		end);
	end
end

--加载图片
function LuaResManager:LoadAbSprite(name)

	local ishave=false;
	if UnityEngine.Application.isEditor then
		ishave=true;
	else
		local tempname=string.format( "eventbanner_%s.unity3d",name );
		for i=1,#LuaResManager.updatefiles do
			if LuaResManager.updatefiles[i]==tempname then
				ishave=true;
				break;
			end
		end
	end

	if ishave then
		return LG.AssetMgr.LoadAbSprite("eventbanner_"..name, name, "EventBanner");
	else
		return nil;
	end

end


--小Spine
function LuaResManager:loadHeroRes( heroid , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SpineHero/Hero"..heroid..".prefab");
		
		oncallback( prefab );

	else
		local prefab =LG.AssetMgr.LoadBattleHero(heroid);
		oncallback(prefab);

		--[[
		resMgr:LoadPrefab( "spinehero_hero"..heroid ,{ "Hero"..heroid } ,function ( _prefabs )
			oncallback( _prefabs[0] );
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
			oncallback( prefab );
		else
			local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/FgSpine/SelectSpine"..heroid..".prefab");
			oncallback( prefab );
		end



	else

		local prefab =LG.AssetMgr.LoadHomeFg(heroid);
		oncallback(prefab);

		--[[
		resMgr:LoadPrefab( "fgspine_selectspine"..heroid ,{ "SelectSpine"..heroid } ,function ( _prefabs )
		 	oncallback( _prefabs[0] );
		end);
		]]

		--logError(Error)
	end

end




function LuaResManager:loadSkillPrefab( path ,oncallback )
	-- body
	if UnityEngine.Application.isEditor and IS_EDITING == true then
		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SkillFx/"..path..".prefab");
		oncallback(prefab)
	else
		local arr = self:split( path,"/" )
		local fn = arr[#arr];
		path = string.lower(path);
		path = string.gsub(path,"/","_");
		path = "skillfx_"..path
		local isHave = false
		local tempname = path.. ".unity3d"--string.format( "sound_voice_jp_%s.unity3d",name );
		for i=1,#LuaResManager.updatefiles do
			if LuaResManager.updatefiles[i]==tempname then
				isHave=true;
				break;
			end
		end
		
		if isHave then
			resMgr:LoadPrefab( path,{ fn } ,function ( _prefabs )
				oncallback( _prefabs[0] );
			end);
		else
			oncallback(nil)
		end
	end
	
end

function LuaResManager:split( str,reps )
    local resultStrList = {}
    string.gsub(str,'[^'..reps..']+',function ( w )
        table.insert(resultStrList,w)
    end)
    return resultStrList
end

function LuaResManager:loadCommonRes(path,oncallback)
	if UnityEngine.Application.isEditor and IS_EDITING == true then
		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/"..path..".prefab");
		oncallback(prefab)
	else
		local arr = self:split( path,"/" )
		local fn = arr[#arr];
		path = string.lower(path);
		path = string.gsub(path,"/","_");
		--path = "skillfx_"..path
		
		resMgr:LoadPrefab( path,{ fn } ,function ( _prefabs )
			oncallback( _prefabs[0] );
		end);
	end
end


return LuaResManager;
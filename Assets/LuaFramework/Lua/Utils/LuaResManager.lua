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
		
		self:deliverPrefab(prefab, oncallback);
		
	else

		resMgr:LoadPrefab( filename ,{ prefabname } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
		end);

	end

end


--Data 目录下的文件

--buff
function LuaResManager:loadBuffRes( buffname , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SkillFx/Buff/buff_"..buffname..".prefab");
		
		self:deliverPrefab(prefab, oncallback);

	else
		resMgr:LoadPrefab( "skillfx_buff_buff_"..buffname ,{ "buff_"..buffname } ,function ( _prefabs )
			if _prefabs then
                        self:deliverPrefab(_prefabs[0], oncallback);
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
		
		self:deliverPrefab(prefab, oncallback);

	else
		resMgr:LoadPrefab( "skillfx_weather_"..weather_prefab,{ ""..weather_prefab } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
		end);

		--skillfx_buff_buff_chongdong.unity3d

	end

end

--atlas图集
function LuaResManager:loadAtlas( ats , oncallback )



	if UnityEngine.Application.isEditor and IS_EDITING == true then

		if AppConst.IsHexie then
			local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/Atlas_hexie/"..ats..".prefab");
			self:deliverPrefab(prefab, oncallback);
		else
			local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/Atlas/"..ats..".prefab");
			self:deliverPrefab(prefab, oncallback);
		end

	else
		resMgr:LoadPrefab( "atlas_"..ats ,{ ats } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
		end);

		--spines_spinehero_hero10013

	end

end

--背景
function LuaResManager:loadBg( bgid , oncallback )

	if UnityEngine.Application.isEditor and IS_EDITING == true then

		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/Bg/Bg"..bgid..".prefab");
		
		self:deliverPrefab(prefab, oncallback);

	else

		local prefab =LG.AssetMgr.LoadBgAb(bgid);
		self:deliverPrefab(prefab, oncallback);

		--[[
		resMgr:LoadPrefab( "bg_bg"..bgid ,{ "Bg"..bgid } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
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
		self:deliverPrefab(prefab, oncallback);

	else
		resMgr:LoadPrefab( "spineroom_roomhero"..heroid ,{ "RoomHero"..heroid } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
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




function LuaResManager:loadSkillPrefab( path ,oncallback )
	-- body
	if UnityEngine.Application.isEditor and IS_EDITING == true then
		local prefab = Util.CreatePrefabWithEditorEnv("Assets/LuaFramework/AB_Datas/SkillFx/"..path..".prefab");
		self:deliverPrefab(prefab, oncallback)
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
                        self:deliverPrefab(_prefabs[0], oncallback);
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
		self:deliverPrefab(prefab, oncallback)
	else
		local arr = self:split( path,"/" )
		local fn = arr[#arr];
		path = string.lower(path);
		path = string.gsub(path,"/","_");
		--path = "skillfx_"..path
		
		resMgr:LoadPrefab( path,{ fn } ,function ( _prefabs )
                        self:deliverPrefab(_prefabs[0], oncallback);
		end);
	end
end


return LuaResManager;
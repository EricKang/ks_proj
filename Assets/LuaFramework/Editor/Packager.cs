using UnityEditor;
using UnityEngine;
using System.IO;
using System.Text;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using LuaFramework;
using System.Text.RegularExpressions;
using System;
using Debug = UnityEngine.Debug;

public class Packager {
    public static string platform = string.Empty;
    static List<string> paths = new List<string>();
    static List<string> files = new List<string>();
    static List<AssetBundleBuild> maps = new List<AssetBundleBuild>();
    static List<AssetBundleBuild> maps2 = new List<AssetBundleBuild>();
	///-----------------------------------------------------------
	static string[] exts = { ".txt", ".xml", ".lua", ".assetbundle", ".json" };
    static bool CanCopy(string ext) {   //能不能复制
        foreach (string e in exts) {
            if (ext.Equals(e)) return true;
        }
        return false;
    }

    /// <summary>
    /// 载入素材
    /// </summary>
    static UnityEngine.Object LoadAsset(string file) {
        if (file.EndsWith(".lua")) file += ".txt";
        return AssetDatabase.LoadMainAssetAtPath("Assets/LuaFramework/Examples/Builds/" + file);
    }

    [MenuItem("LuaFramework/Build iPhone Resource", false, 100)]
    public static void BuildiPhoneResource() {
        //AppConst.LuaBundleMode = true;


        if (!GetCurrentPlatform().Equals("IOS"))
        {
            return;
        }


        AppConst.LuaBundleMode = false;

		BuildTarget target;
#if UNITY_5
        target = BuildTarget.iOS;
#else
        target = BuildTarget.iOS;
#endif
        BuildAssetResource(target);

        PlayerSettings.aotOptions = "";
    }

    [MenuItem("LuaFramework/Build Android Resource", false, 101)]
    public static void BuildAndroidResource() {
        //AppConst.LuaBundleMode = true;
        if (!GetCurrentPlatform().Equals("Android")) {
            return;
        }
        AppConst.LuaBundleMode = false;
		BuildAssetResource(BuildTarget.Android);

    }

    [MenuItem("LuaFramework/Build Windows Resource", false, 102)]
    public static void BuildWindowsResource() {

        if (!GetCurrentPlatform().Equals("Windows"))
        {
            return;
        }
        BuildAssetResource(BuildTarget.StandaloneWindows);
    }

    [MenuItem("LuaFramework/Build Tmp Windows Resource", false, 103)]
    public static void BuildTmpWindowsResource()
    {

    }


    [MenuItem("LuaFramework/Build EN Android Resource", false, 103)]
    public static void BuildENAndroidResource()
    {

        if (!GetCurrentPlatform().Equals("Android"))
        {
            return;
        }

        SwitchLan("en");
        BuildAndroidResource();

    }

    [MenuItem("LuaFramework/Build EN IOS Resource", false, 103)]
    public static void BuildENIOSResource()
    {

        if (!GetCurrentPlatform().Equals("IOS"))
        {
            return;
        }

        SwitchLan("en");
        BuildiPhoneResource();

    }

    [MenuItem("LuaFramework/Build EN TL Android Resource", false, 103)]
    public static void BuildENTlAndroidResource()
    {

        if (!GetCurrentPlatform().Equals("Android"))
        {
            return;
        }


        SwitchLan("th");
        BuildAndroidResource();
    }

    [MenuItem("LuaFramework/Build EN TL IOS Resource", false, 103)]
    public static void BuildENTLIOSResource()
    {

        if (!GetCurrentPlatform().Equals("IOS"))
        {
            return;
        }

        SwitchLan("th");
        BuildiPhoneResource();

    }


    [MenuItem("LuaFramework/Build EN CN Android Resource", false, 103)]
    public static void BuildENCNAndroidResource()
    {
        if (!GetCurrentPlatform().Equals("Android"))
        {
            return;
        }
        SwitchLan("en_cn");
        BuildAndroidResource();

    }


    [MenuItem("LuaFramework/Build EN CN IOS Resource", false, 103)]
    public static void BuildENCNIOSResource()
    {

        if (!GetCurrentPlatform().Equals("IOS"))
        {
            return;
        }

        SwitchLan("en_cn");
        BuildiPhoneResource();

    }

    public static void SwitchLan(string lan) {

        string srcpath = AppDataPath + "/../MultipleLanguageFiles/"+ lan+"/data/";
        string topath = AppDataPath + "/" + "LuaFramework/Lua/Config/data/";

        CopyDirContentIntoDestDirectory(srcpath, topath, true);


        string srcpathassets = AppDataPath + "/../MultipleLanguageFiles/" + lan + "/AssetFiles/";
        string topathassets = AppDataPath + "/";
        CopyDirContentIntoDestDirectory(srcpathassets, topathassets, true);
    }

    public static void CopyDirContentIntoDestDirectory(string srcdir, string dstdir, bool overwrite)
    {
        /*if (!Directory.Exists(dstdir))
            Directory.CreateDirectory(dstdir);
            */
        foreach (var s in Directory.GetFiles(srcdir))
            File.Copy(s, Path.Combine(dstdir, Path.GetFileName(s)), overwrite);

        foreach (var s in Directory.GetDirectories(srcdir))
            CopyDirContentIntoDestDirectory(s, Path.Combine(dstdir, Path.GetFileName(s)), overwrite);
    }


    public static string GetCurrentPlatform() {

#if UNITY_ANDROID
        return "Android";
#endif

#if UNITY_IOS
        return "IOS";
#endif

        return "Windows";
    }

    /// <summary>
    /// 生成绑定素材
    /// </summary>
    public static void BuildAssetResource(BuildTarget target) {
        //打包版本号
        File.WriteAllText(AppDataPath + "/" + "LuaFramework/Lua/Scenes/BattleScene/Ver.lua", "local Ver = {main = 1 , sub = 0 , fix = " + DateTime.Now.ToString("MdHmm") + "};Ver.version = function()return Ver.main..'.'..Ver.sub..'.'..Ver.fix;end;return Ver;");
        if (Directory.Exists(Util.DataPath))
		{
			//Directory.Delete(Util.DataPath, true);
		}

		//不要全部删光
		string streamPath = Application.streamingAssetsPath;
        if (Directory.Exists(streamPath)) {
            //Directory.Delete(streamPath, true);
        }
        //Directory.CreateDirectory(streamPath);
        AssetDatabase.Refresh();

        maps2.Clear();
        maps.Clear();
        if (AppConst.LuaBundleMode) {
            HandleLuaBundle();
        } else {
            HandleLuaFile();
        }
        if (AppConst.ExampleMode) {
            HandleExampleBundle();
        }

        HandleGameBundle();//处理ab包

        string resPath = "Assets/" + AppConst.AssetDir;


		for (int i = 0; i < maps.Count; i++) {
            var mab = maps[i];
            UnityEngine.Debug.Log("abname:"+mab.assetBundleName);
        }

		//视频不需要压缩
		BuildPipeline.BuildAssetBundles(resPath, maps2.ToArray(), BuildAssetBundleOptions.UncompressedAssetBundle, target);
		//非视频需要压缩
		BuildPipeline.BuildAssetBundles(resPath, maps.ToArray(), BuildAssetBundleOptions.None, target);

		


		BuildFileIndex();

        string streamDir = Application.dataPath + "/" + AppConst.LuaTempDir;
        if (Directory.Exists(streamDir)) Directory.Delete(streamDir, true);
        AssetDatabase.Refresh();
    }

    static void AddBuildMap(string bundleName, string pattern, string path) {
        string[] files = Directory.GetFiles(path, pattern);
        if (files.Length == 0) return;

        for (int i = 0; i < files.Length; i++) {
            files[i] = files[i].Replace('\\', '/');
        }
        AssetBundleBuild build = new AssetBundleBuild();
        build.assetBundleName = bundleName;
        build.assetNames = files;
        for (int j = 0; j < files.Length; j++) {
            //UnityEngine.Debug.Log("files abfiles:"+files[j]);
        }
        maps.Add(build);
    }

    static void AddSingleBuildMap(string bundleName , string filename , string path) {
        /*AssetBundleBuild build = new AssetBundleBuild();
        build.assetBundleName = bundleName;
        build.assetNames = files;
        maps.Add(build);*/
    }

    /// <summary>
    /// 处理Lua代码包
    /// </summary>
    static void HandleLuaBundle() {


        string streamDir = Application.dataPath + "/" + AppConst.LuaTempDir;
        if (!Directory.Exists(streamDir)) Directory.CreateDirectory(streamDir);

        string[] srcDirs = { CustomSettings.luaDir, CustomSettings.FrameworkPath + "/ToLua/Lua" };
        for (int i = 0; i < srcDirs.Length; i++) {
            if (AppConst.LuaByteMode) {
                string sourceDir = srcDirs[i];
                string[] files = Directory.GetFiles(sourceDir, "*.lua", SearchOption.AllDirectories);
                int len = sourceDir.Length;

                if (sourceDir[len - 1] == '/' || sourceDir[len - 1] == '\\') {
                    --len;
                }
                for (int j = 0; j < files.Length; j++) {
                    string str = files[j].Remove(0, len);

                    UnityEngine.Debug.Log("file[j:]:"+str);

                    string dest = streamDir + str + ".bytes";
                    string dir = Path.GetDirectoryName(dest);
                    Directory.CreateDirectory(dir);
                    EncodeLuaFile(files[j], dest);
                }    
            } else {
                ToLuaMenu.CopyLuaBytesFiles(srcDirs[i], streamDir);
            }
        }
        string[] dirs = Directory.GetDirectories(streamDir, "*", SearchOption.AllDirectories);
        for (int i = 0; i < dirs.Length; i++) {
            string name = dirs[i].Replace(streamDir, string.Empty);
            name = name.Replace('\\', '_').Replace('/', '_');
            name = "lua/lua_" + name.ToLower() + AppConst.ExtName;

            string path = "Assets" + dirs[i].Replace(Application.dataPath, "");
            AddBuildMap(name, "*.bytes", path);
        }
        AddBuildMap("lua/lua" + AppConst.ExtName, "*.bytes", "Assets/" + AppConst.LuaTempDir);

        //-------------------------------处理非Lua文件----------------------------------
        string luaPath = AppDataPath + "/StreamingAssets/lua/";
        for (int i = 0; i < srcDirs.Length; i++) {
            paths.Clear(); files.Clear();
            string luaDataPath = srcDirs[i].ToLower();
            Recursive(luaDataPath);
            foreach (string f in files) {
                if (f.EndsWith(".meta") || f.EndsWith(".lua")) continue;
                string newfile = f.Replace(luaDataPath, "");
                string path = Path.GetDirectoryName(luaPath + newfile);
                if (!Directory.Exists(path)) Directory.CreateDirectory(path);

                string destfile = path + "/" + Path.GetFileName(f);
                File.Copy(f, destfile, true);
            }
        }
        AssetDatabase.Refresh();
    }

    /// <summary>
    /// 处理框架实例包
    /// </summary>
    static void HandleExampleBundle() {
        string resPath = AppDataPath + "/" + AppConst.AssetDir + "/";
        if (!Directory.Exists(resPath)) Directory.CreateDirectory(resPath);

        AddBuildMap("prompt" + AppConst.ExtName, "*.prefab", "Assets/LuaFramework/Examples/Builds/Prompt");
        AddBuildMap("message" + AppConst.ExtName, "*.prefab", "Assets/LuaFramework/Examples/Builds/Message");

        AddBuildMap("prompt_asset" + AppConst.ExtName, "*.png", "Assets/LuaFramework/Examples/Textures/Prompt");
        AddBuildMap("shared_asset" + AppConst.ExtName, "*.png", "Assets/LuaFramework/Examples/Textures/Shared");
    }


    static void HandleGameBundle() {


        string jsonPath = AppDataPath + "/" + "LuaFramework/Lua/Utils/ExportResMapping.json";
        UnityEngine.Debug.Log("jsonPath: " + jsonPath);

        string _json = File.ReadAllText(jsonPath);

        //UnityEngine.Debug.Log("_json: " + _json);

        Dictionary<string, List<string>> dic_exports = LitJson.JsonMapper.ToObject<Dictionary<string, List<string>>>(_json);

        foreach (var item in dic_exports)
        {
            //UnityEngine.Debug.Log(item.Key + ":" + item.Value);

            if (item.Value[1].EndsWith(".prefab"))
            {
                AssetBundleBuild build = new AssetBundleBuild();
                build.assetBundleName = item.Key + AppConst.ExtName;
                string[] arr_files = { item.Value[0] + "/" + item.Value[1] };
                build.assetNames = arr_files;
				//Debug.LogError(build.assetBundleName);


				if (build.assetBundleName == "RetimeEngineMovie.unity3d")
				{
					Debug.LogError(build.assetBundleName);
					maps2.Add(build);
				}
				else
				{
					maps.Add(build);
				}

            }
            else {

                AddBuildMap(item.Key + AppConst.ExtName, "*." + item.Value[1], item.Value[0]);
            }

            

        }
		//AddBuildMap("spine_shaders" + AppConst.ExtName, "*.shader", "Assets/OtherTools/Spine/spine-unity/Shaders");// spine shader 打包 

		string hexie = "";
		if (AppConst.IsHexie)
		{
			hexie = "_hexie";
		}


		//音频文件导出
		ExportSounds();


        //技能特效导出
        ExportEffects();

		//角色spine立绘导出
		ExportFgSpine();

        //spine 文件导出
        ExportCommonAb("SpineHero");

		//Prefabs 文件导出
		ExportCommonAb("Prefabs");

		//RoomSpine 文件导出
		ExportCommonAb("SpineRoom");

        //图集导出
        ExportCommonAb("Atlas"+ hexie);

        //背景导出
        ExportCommonAb("Bg");

        
        //调查任务图片加载
        ExportCommonPng("Inquiry");
        //教程动画
        ExportCommonAb("Common/TutoAnim");

        //教程动画
        ExportCommonPng("Common/TutoImg");
        //轮播banner图
        ExportCommonPng("EventBanner");
        //礼装导出
        ExportCommonPng("Dress" + hexie);

		//角色半身像导出
	    ExportCommonPng("HeroList"+hexie);

	    //角色立绘导出
	    ExportCommonAb("HeroSelect" + hexie);

		//故事背景
	    ExportCommonPng("StoryBg");

		//故事角色
	    ExportCommonPng("StoryHero" + hexie);

	    //故事Lay
	    ExportCommonPng("StoryLay");

	    //故事Cutin
	    ExportCommonPng("StoryCutIn");

	    //故事rule
	    ExportCommonPng("StoryRule");
	}


	static void ExportFgSpine()
	{
		string hexie = "";
		if (AppConst.IsHexie)
		{
			hexie = "_hexie";
		}
        string path = "FgSpine" + hexie;
        //spine 文件导出
        string spine_heros = AppDataPath + "/" + "LuaFramework/AB_Datas/"+ path;
		string[] files = Directory.GetFiles(spine_heros, "*.prefab");
		if (files.Length == 0) return;
		for (int i = 0; i < files.Length; i++)
		{
			files[i] = files[i].Replace('\\', '/');
			string[] sArray = Regex.Split(files[i], "/AB_Datas/", RegexOptions.None);
			string abName = sArray[1].Replace("/", "_");
			abName = abName.Replace("_hexie_", "_");
			abName = abName.Replace(".prefab", "") + AppConst.ExtName;
			abName = abName.ToLower();
			AssetBundleBuild build = new AssetBundleBuild();
			build.assetBundleName = abName;
			string[] files_arr = Regex.Split(files[i], "/assets/", RegexOptions.IgnoreCase);


            string file_path = files_arr[1];
            if (AppConst.IsSpecial)
            {
                string new_path = file_path.Replace(path, path + "_special");
                if (File.Exists(AppDataPath + "/" + new_path))
                {
                    file_path = new_path;
                }
            }

            string[] arr_files = { "Assets/" + file_path  };
			build.assetNames = arr_files;
			UnityEngine.Debug.Log("arr_files:" + abName + "  " + arr_files[0]);
			maps.Add(build);
		}
	}



    static void ExportCommonAbTest(string path)
    {
        //spine 文件导出
        string spine_heros = AppDataPath + "/" + "LuaFramework/AB_Datas/" + path;
        string[] files = Directory.GetFiles(spine_heros, "*.prefab");
        //Debug.LogError(path+"files.Length:" + files.Length);
        if (files.Length == 0) return;
        for (int i = 0; i < files.Length; i++)
        {
            files[i] = files[i].Replace('\\', '/');
            string[] sArray = Regex.Split(files[i], "/AB_Datas/", RegexOptions.None);
            string abName = sArray[1].Replace("/", "_");
            abName = abName.Replace("_hexie_", "_");
            abName = abName.Replace(".prefab", "") + AppConst.ExtName;
            abName = abName.ToLower();
            
            
            string[] files_arr = Regex.Split(files[i], "/assets/", RegexOptions.IgnoreCase);

            string file_path = files_arr[1];
            if (AppConst.IsSpecial)
            {
                string new_path = file_path.Replace(path, path + "_special");
                if (File.Exists(AppDataPath + "/" + new_path))
                {
                    file_path = new_path;
                }
            }



            string[] arr_files = { "Assets/" + file_path };
            
            UnityEngine.Debug.Log("arr_files:" + abName + "  " + file_path);


        }
    }

    static void ExportCommonAb(string path) {
        //spine 文件导出
        string spine_heros = AppDataPath + "/" + "LuaFramework/AB_Datas/"+ path;
        string[] files = Directory.GetFiles(spine_heros, "*.prefab");
		//Debug.LogError(path+"files.Length:" + files.Length);
        if (files.Length == 0) return;
        for (int i = 0; i < files.Length; i++)
        {
            files[i] = files[i].Replace('\\', '/');
            string[] sArray = Regex.Split(files[i], "/AB_Datas/", RegexOptions.None);
            string abName = sArray[1].Replace("/", "_");
			abName = abName.Replace("_hexie_", "_");
			abName = abName.Replace(".prefab", "") + AppConst.ExtName;
            abName = abName.ToLower();
            AssetBundleBuild build = new AssetBundleBuild();
            build.assetBundleName = abName;
            string[] files_arr = Regex.Split(files[i], "/assets/", RegexOptions.IgnoreCase);




            string file_path = files_arr[1];
            if (AppConst.IsSpecial)
            {
                string new_path = file_path.Replace(path, path + "_special");
                if (File.Exists(AppDataPath + "/" + new_path))
                {
                    file_path = new_path;
                }
            }


            string[] arr_files = { "Assets/" + file_path };
            build.assetNames = arr_files;
            UnityEngine.Debug.Log("arr_files:" + abName + "  " + arr_files[0]);

            if (abName == "prefabs_storymovie.unity3d" || abName.Contains("prefabs_tutomov_")) 
            {
	            Debug.LogError(abName);
	            maps2.Add(build);
			}
            else
            {
	            maps.Add(build);
			}
        }
    }

	static void ExportEffects()
	{

		string sound_files = AppDataPath + "/" + "LuaFramework/AB_Datas/SkillFx";
		//string sound_files = AppDataPath + "/" + "Data/Resources/SkillFx";
		List<string> sounds_list = new List<string>();
		string[] music_exts = { "*.prefab" };
		for (int i = 0; i < music_exts.Length; i++)
		{
			string[] _files = Directory.GetFiles(sound_files, music_exts[i], SearchOption.AllDirectories);
			for (int j = 0; j < _files.Length; j++)
			{
				sounds_list.Add(_files[j]);
			}
		}

		for (int i = 0; i < sounds_list.Count; i++)
		{
			sounds_list[i] = sounds_list[i].Replace('\\', '/');
			UnityEngine.Debug.Log("sounds_list[i]: " + sounds_list[i]);
			string[] sArray = Regex.Split(sounds_list[i], "/AB_Datas/", RegexOptions.None);
			string abName = sArray[1].Replace("/", "_");

			var file_arr = abName.Split('.');
			abName = file_arr[0];

			abName = abName + AppConst.ExtName;
			abName = abName.ToLower();

			string[] files_arr = Regex.Split(sounds_list[i], "/assets/", RegexOptions.IgnoreCase);
			string[] arr_files = { "Assets/" + files_arr[1] };


			AssetBundleBuild build = new AssetBundleBuild();
			build.assetBundleName = abName;
			build.assetNames = arr_files;
			maps.Add(build);

			UnityEngine.Debug.Log("abName: " + abName + "  arr_files:" + arr_files[0]);


		}


	}


	static void ExportCommonPng(string path)
	{
		//spine 文件导出
		string spine_heros = AppDataPath + "/" + "LuaFramework/AB_Datas/" + path;
		string[] files = Directory.GetFiles(spine_heros, "*.png");
		if (files.Length == 0) return;
		for (int i = 0; i < files.Length; i++)
		{
			files[i] = files[i].Replace('\\', '/');
			string[] sArray = Regex.Split(files[i], "/AB_Datas/", RegexOptions.None);
			string abName = sArray[1].Replace("/", "_");
			abName = abName.Replace("_hexie_", "_");
			abName = abName.Replace(".png", "") + AppConst.ExtName;
			abName = abName.ToLower();
			AssetBundleBuild build = new AssetBundleBuild();
			build.assetBundleName = abName;
			string[] files_arr = Regex.Split(files[i], "/assets/", RegexOptions.IgnoreCase);

            string file_path = files_arr[1];
            if (AppConst.IsSpecial)
            {
                string new_path = file_path.Replace(path, path + "_special");
                if (File.Exists(AppDataPath + "/" + new_path))
                {
                    file_path = new_path;
                }
            }
            string[] arr_files = { "Assets/" + file_path };
			build.assetNames = arr_files;
			UnityEngine.Debug.Log("arr_files:" + abName + "  " + arr_files[0]);
			maps.Add(build);
		}
	}

	static void ExportSounds() {

        string sound_files = AppDataPath + "/" + "LuaFramework/AB_Datas/Sound";
        List<string> sounds_list = new List<string>();
        string[] music_exts = { "*.mp3", "*.wav" };
        for (int i = 0; i < music_exts.Length; i++)
        {
            string[] _files = Directory.GetFiles(sound_files, music_exts[i], SearchOption.AllDirectories);
            for (int j = 0; j < _files.Length; j++)
            {
                sounds_list.Add(_files[j]);
            }
        }
        for (int i = 0; i < sounds_list.Count; i++)
        {
            sounds_list[i] = sounds_list[i].Replace('\\', '/');
            UnityEngine.Debug.Log("sounds_list[i]: " + sounds_list[i]);
            string[] sArray = Regex.Split(sounds_list[i], "/AB_Datas/", RegexOptions.None);
            string abName = sArray[1].Replace("/", "_");

            var file_arr = abName.Split('.');
            abName = file_arr[0];

            abName = abName + AppConst.ExtName;
            abName = abName.ToLower();

            string[] files_arr = Regex.Split(sounds_list[i], "/assets/", RegexOptions.IgnoreCase);
            string[] arr_files = { "Assets/" + files_arr[1] };


            AssetBundleBuild build = new AssetBundleBuild();
            build.assetBundleName = abName;
            build.assetNames = arr_files;
            maps.Add(build);

            UnityEngine.Debug.Log("abName: " + abName + "  arr_files:" + arr_files[0]);


        }

    }

    /// <summary>
    /// 处理Lua文件
    /// </summary>
    static void HandleLuaFile() {
        UnityEngine.Debug.Log("Handle Lua File ");
        string resPath = AppDataPath + "/StreamingAssets/";
        string luaPath = resPath + "lua/";

        //----------复制Lua文件----------------
        if (!Directory.Exists(luaPath)) {
            Directory.CreateDirectory(luaPath); 
        }
        string[] luaPaths = { AppDataPath + "/LuaFramework/lua/", 
                              AppDataPath + "/LuaFramework/Tolua/Lua/" };

        for (int i = 0; i < luaPaths.Length; i++) {
            paths.Clear(); files.Clear();
            string luaDataPath = luaPaths[i].ToLower();
            Recursive(luaDataPath);
            int n = 0;
            foreach (string f in files) {
                if (f.EndsWith(".meta")) continue;
                string newfile = f.Replace(luaDataPath, "");
                string newpath = luaPath + newfile;
                string path = Path.GetDirectoryName(newpath);
                UnityEngine.Debug.Log("newpath: "+newpath);
                if (!Directory.Exists(path)) Directory.CreateDirectory(path);

                if (File.Exists(newpath)) {
                    File.Delete(newpath);
                }
                if (AppConst.LuaByteMode) {
                    EncodeLuaFile(f, newpath);
                } else {
	                CryptLuaFile(f, newpath);

					//File.Copy(f, newpath, true);
                }
                UpdateProgress(n++, files.Count, newpath);
            } 
        }
        EditorUtility.ClearProgressBar();
        AssetDatabase.Refresh();
    }

    static void BuildFileIndex() {
        string resPath = AppDataPath + "/StreamingAssets/";
        ///----------------------创建文件列表-----------------------
        string newFilePath = resPath + "/files.txt";
        if (File.Exists(newFilePath)) File.Delete(newFilePath);

        paths.Clear(); files.Clear();
        Recursive(resPath);

        FileStream fs = new FileStream(newFilePath, FileMode.CreateNew);
        StreamWriter sw = new StreamWriter(fs);
        for (int i = 0; i < files.Count; i++) {
            string file = files[i];
            string ext = Path.GetExtension(file);
            if (file.EndsWith(".meta") || file.Contains(".DS_Store")) continue;

			
            FileInfo fileInfo = new FileInfo(file);
            string fileSize = fileInfo.Length.ToString();

			string md5 = Util.md5file(file);
            string value = file.Replace(resPath, string.Empty);
            sw.WriteLine(value + "|" + md5+ "|"+ fileSize);
        }
        sw.Close(); fs.Close();
    }

    /// <summary>
    /// 数据目录
    /// </summary>
    static string AppDataPath {
        get { return Application.dataPath.ToLower(); }
    }

    /// <summary>
    /// 遍历目录及其子目录
    /// </summary>
    static void Recursive(string path) {
        string[] names = Directory.GetFiles(path);
        string[] dirs = Directory.GetDirectories(path);
        foreach (string filename in names) {
            string ext = Path.GetExtension(filename);
            if (ext.Equals(".meta")) continue;
            files.Add(filename.Replace('\\', '/'));
        }
        foreach (string dir in dirs) {
            paths.Add(dir.Replace('\\', '/'));
            Recursive(dir);
        }
    }

    static void UpdateProgress(int progress, int progressMax, string desc) {
        string title = "Processing...[" + progress + " - " + progressMax + "]";
        float value = (float)progress / (float)progressMax;
        EditorUtility.DisplayProgressBar(title, desc, value);
    }

    public static void CryptLuaFile(string srcFile, string outFile)
    {
	    if (!srcFile.ToLower().EndsWith(".lua"))
	    {
		    File.Copy(srcFile, outFile, true);
		    return;
	    }

		string tex = File.ReadAllText(srcFile);
		tex=CryptClass.EncryptDES(tex, CryptClass.EncryptKey);
		File.WriteAllText(outFile, tex);
    }

	public static void EncodeLuaFile(string srcFile, string outFile) {
        if (!srcFile.ToLower().EndsWith(".lua")) {
            File.Copy(srcFile, outFile, true);
            return;
        }
        bool isWin = true; 
        string luaexe = string.Empty;
        string args = string.Empty;
        string exedir = string.Empty;
        string currDir = Directory.GetCurrentDirectory();
        if (Application.platform == RuntimePlatform.WindowsEditor) {
            isWin = true;
            luaexe = "luajit.exe";
            args = "-b -g " + srcFile + " " + outFile;
            exedir = AppDataPath.Replace("assets", "") + "LuaEncoder/luajit/";
        } else if (Application.platform == RuntimePlatform.OSXEditor) {
            isWin = false;
            luaexe = "./luajit";
            args = "-b -g " + srcFile + " " + outFile;
            exedir = AppDataPath.Replace("assets", "") + "LuaEncoder/luajit_mac/";
        }
        Directory.SetCurrentDirectory(exedir);
        ProcessStartInfo info = new ProcessStartInfo();
        info.FileName = luaexe;
        info.Arguments = args;
        info.WindowStyle = ProcessWindowStyle.Hidden;
        info.UseShellExecute = isWin;
        info.ErrorDialog = true;
        Util.Log(info.FileName + " " + info.Arguments);

        Process pro = Process.Start(info);
        pro.WaitForExit();
        Directory.SetCurrentDirectory(currDir);
    }



    [MenuItem("LuaFramework/Build Protobuf-lua-gen File")]
    public static void BuildProtobufFile() {
        if (!AppConst.ExampleMode) {
            UnityEngine.Debug.LogError("若使用编码Protobuf-lua-gen功能，需要自己配置外部环境！！");
            return;
        }
        string dir = AppDataPath + "/Lua/3rd/pblua";
        paths.Clear(); files.Clear(); Recursive(dir);

        //string protoc = "d:/protobuf-2.4.1/src/protoc.exe";
        // F:\LuaPB\protobuf-2.4.1

        string protoc = "F:/LuaPB/protobuf-2.4.1/protoc.exe";
        string protoc_gen_dir = "\"F:/LuaPB/protoc-gen-lua/plugin/protoc-gen-lua.bat\"";
        
        foreach (string f in files) {
            string name = Path.GetFileName(f);
            string ext = Path.GetExtension(f);
            if (!ext.Equals(".proto")) continue;

            ProcessStartInfo info = new ProcessStartInfo();
            info.FileName = protoc;
            info.Arguments = " --lua_out=./ --plugin=protoc-gen-lua=" + protoc_gen_dir + " " + name;
            info.WindowStyle = ProcessWindowStyle.Hidden;
            info.UseShellExecute = true;
            info.WorkingDirectory = dir;
            info.ErrorDialog = true;
            Util.Log(info.FileName + " " + info.Arguments);

            Process pro = Process.Start(info);
            pro.WaitForExit();
        }
        AssetDatabase.Refresh();
    }







    static string ReplaceWholeWord(string original, string wordToFind, string replacement, RegexOptions regexOptions = RegexOptions.None)
    {
        string pattern = String.Format(@"\b{0}\b", wordToFind);
        string ret = Regex.Replace(original, pattern, replacement, regexOptions);
        return ret;
    }

    static void GeneratorTable(string path)
    {
        path = path.Replace("\\", "/");
        string filename = path.Substring(path.LastIndexOf('/') + 1, path.Length - path.LastIndexOf('/') - 1);
        filename = filename.Substring(0, filename.LastIndexOf('.'));
        string tablename = filename + "Table";

        //创建新目录;
        string dirpath = path.Substring(0, path.LastIndexOf('/')) + "/fixed";
        DirectoryInfo dirinfo = new DirectoryInfo(dirpath);
        if (!dirinfo.Exists)
        {
            dirinfo.Create();
        }

        string newfilename = filename + ".lua";
        string newfilepath = dirpath + "/" + newfilename;

        List<string> linelist = new List<string>();
        List<string> msgNameList = new List<string>();

        StreamReader reader = new StreamReader(path);
        while (!reader.EndOfStream)
        {
            string line = reader.ReadLine();
            linelist.Add(line);
        }

        //判断第一行;
        if (linelist[0] != "-- Generated By protoc-gen-lua Do not Edit")
        {
            return;
        }

        //修改第一行  添加local表;
        linelist[0] = linelist[0] + "\n\nlocal " + tablename + " = {}\n\n";

        //寻找"protobuf.Message"
        for (int index = 0; index < linelist.Count; index++)
        {
            string line = linelist[index];

            if (line.StartsWith("local ") && (
                line.EndsWith(" = protobuf.Descriptor();") ||
                line.EndsWith(" = protobuf.FieldDescriptor();") ||
                line.EndsWith("protobuf.EnumDescriptor();") ||
                line.EndsWith(" = protobuf.EnumValueDescriptor();")))
            {
                //找到这一行中 括号中的值;
                string begintag = "local ";
                string endtag = " = protobuf.";
                int begintagindex = line.IndexOf(begintag);

                //后半段;
                string part2 = line.Substring(begintagindex + begintag.Length);
                int endtagindex = part2.IndexOf(endtag);

                //获取到需要的;
                string messageName = part2.Substring(0, endtagindex);
                msgNameList.Add(messageName);
            }
        }

        //寻找 protobuf.Descriptor();
        for (int index = 0; index < linelist.Count; index++)
        {
            string line = linelist[index];
            if (line.StartsWith("local ") && (
                line.EndsWith(" = protobuf.Descriptor();") ||
                line.EndsWith(" = protobuf.FieldDescriptor();") ||
                line.EndsWith(" = protobuf.EnumDescriptor();") ||
                line.EndsWith(" = protobuf.EnumValueDescriptor();")))
            {
                linelist[index] = line.Replace("local ", "");
            }
        }

        //全局替换;
        for (int index = 0; index < linelist.Count; index++)
        {
            for (int msgNameindex = 0; msgNameindex < msgNameList.Count; msgNameindex++)
            {
                string msgname = msgNameList[msgNameindex];
                if (linelist[index].Contains(msgname))
                {
                    //不是完整单词不能替换
                    linelist[index] = ReplaceWholeWord(linelist[index], msgname, tablename + "." + msgname);
                }
            }
        }
        //存储;
        StreamWriter writer = new StreamWriter(newfilepath);
        for (int index = 0; index < linelist.Count; index++)
        {
            writer.WriteLine(linelist[index]);
        }
        writer.Flush();
    }




    [MenuItem("LuaFramework/Fix Lua Gen File")]
    public static void FixLuaGenFile()
    {

        string resPath = AppDataPath + "/LuaFramework/Lua/3rd/pblua";
        DirectoryInfo info = new DirectoryInfo(resPath);
        FileInfo[] filelist = info.GetFiles("*.lua");
        for (int index = 0; index < filelist.Length; index++)
        {
            GeneratorTable(filelist[index].FullName);
        }


    }
}
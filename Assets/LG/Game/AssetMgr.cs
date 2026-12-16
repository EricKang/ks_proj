using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using LuaFramework;
using UnityEditor;
using UnityEngine;
using UnityEngine.Events;

namespace LG
{

    public class AssetMgr
    {

        private static Dictionary<string, AssetBundle> _binCache = new Dictionary<string, AssetBundle>();     //  バイナリのキャッシュ

		/// <summary>
		/// 加载windows的sprite
		/// </summary>
		/// <param name="path"></param>
		/// <returns></returns>
		public static Sprite LoadWindowsSprite(string path)
        {
			Sprite prefab = null;
#if UNITY_EDITOR
			prefab = AssetDatabase.LoadAssetAtPath<Sprite>(path);
#endif
	        return prefab;
		}
		/// <summary>
		/// 加载下载文件夹下的手机端ab sprite
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static Sprite LoadMobileSprite(string bname, string abname)
        {
            
            AssetBundle ret = null;

	        bname = bname.ToLower();
	        if (_binCache.ContainsKey(bname))
            {
                
                ret = _binCache[bname];
	        }
	        else
            {
                
                var path_ = string.Format("{0}{1}",
			        LuaFramework.Util.DataPath,
			        bname);

		        if (File.Exists(path_))
                {
                    
                    /*byte[] data = File.ReadAllBytes(path_);
			        ret = AssetBundle.LoadFromMemory(data);*/

                    ret = AssetBundle.LoadFromFile(path_);
                    _binCache[bname] = ret;
		        }
		        else
                {
                    
                    //安卓
                    if (Application.platform == RuntimePlatform.Android)
                    {
                       
                      
				        string path = Application.dataPath + "!assets/" + bname;
				        try
                        {
                            
                            ret = AssetBundle.LoadFromFile(path);
					        _binCache[bname] = ret;
                            
                        }
				        catch (Exception e)
                        {
                           
                            Debug.LogError(e);
				        }    
			        }
			        //ios
			        else
			        {
						
				        
				        string path = Application.dataPath + "/Raw/" + bname;
				        try
				        {
					        ret = AssetBundle.LoadFromFile(path);
					        _binCache[bname] = ret;
				        }
				        catch (Exception e)
				        {
					        Debug.LogError(e);
				        }
					}
					
				}
	        }
	        if (ret == null)
            {

	            Debug.LogError(string.Format("AB加载了错误的Spine:{0}", abname));
            }
           
            Sprite sp = ret.LoadAsset<Sprite>(abname);
            

            return sp;
        }


		/// <summary>
		/// 加载windows的sprite
		/// </summary>
		/// <param name="path"></param>
		/// <returns></returns>
		public static Texture LoadWindowsTexture(string path)
		{
			Texture prefab = null;
#if UNITY_EDITOR
			prefab = AssetDatabase.LoadAssetAtPath<Texture2D>(path);
#endif
			return prefab;
		}

		/// <summary>
		/// 加载下载文件夹下的手机端ab sprite
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static Texture LoadMobileTexture(string bname, string abname)
		{
			AssetBundle ret = null;

			bname = bname.ToLower();

			Debug.Log("LoadMobileTexture:" + bname);
			if (_binCache.ContainsKey(bname))
			{
				ret = _binCache[bname];
			}
			else
			{
				var path_ = string.Format("{0}{1}",
					LuaFramework.Util.DataPath,
					bname);

				if (File.Exists(path_))
				{
					byte[] data = File.ReadAllBytes(path_);
					ret = AssetBundle.LoadFromMemory(data);
					_binCache[bname] = ret;
				}
				else
				{
					string path = Application.streamingAssetsPath + "/" + bname;

					try
					{
						ret = AssetBundle.LoadFromFile(path);
						_binCache[bname] = ret;
					}
					catch (Exception e)
					{
						Debug.LogError(e);
					}

				}
			}
			if (ret == null)
			{
				Debug.LogError(string.Format("AB加载了错误的Spine:{0}", abname));
			}
			Texture2D sp = ret.LoadAsset<Texture2D>(abname);

			return sp;
		}

		/// <summary>
		/// 加载windows的prefab
		/// </summary>
		/// <param name="path"></param>
		/// <returns></returns>
		public static GameObject LoadWindowsPrefab(string path)
		{
            GameObject emptySpine;
            if (AsyncSpineCatalog.TryGetTemplate(path, out emptySpine)) return emptySpine;
			GameObject prefab = null;
#if UNITY_EDITOR
			prefab = AssetDatabase.LoadAssetAtPath<GameObject>(path);
#endif
	        return prefab;
		}
		/// <summary>
		/// 加载下载文件夹下的手机端ab prefab
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static GameObject LoadMobilePrefab(string bname, string abname,bool needAddToCache=true)
        {
            GameObject emptySpine;
            if (AsyncSpineCatalog.TryGetBundleTemplate(bname, abname, out emptySpine)) return emptySpine;

            
            AssetBundle ret = null;

			bname = bname.ToLower();
			if (_binCache.ContainsKey(bname))
			{
                
                ret = _binCache[bname];
			}
			else
			{
                
                var path_ = string.Format("{0}{1}",
					LuaFramework.Util.DataPath,
					bname);

				if (File.Exists(path_))
				{
                   
                    /*byte[] data = File.ReadAllBytes(path_);
					ret = AssetBundle.LoadFromMemory(data);
                    */
                    ret = AssetBundle.LoadFromFile(path_);
                    if (needAddToCache)
						_binCache[bname] = ret;
				}
				else
				{
                    
                    //安卓
                    if (Application.platform == RuntimePlatform.Android)
					{
                        
                        
						string path = Application.dataPath + "!assets/" + bname;
						try
						{
                            
                            ret = AssetBundle.LoadFromFile(path);
							if (needAddToCache)
								_binCache[bname] = ret;
						}
						catch (Exception e)
						{
							Debug.LogError(e);
						}
                        
                    }
					//ios
					else
					{
						
						
						string path = Application.dataPath + "/Raw/" + bname;
						try
						{
							ret = AssetBundle.LoadFromFile(path);
							if (needAddToCache)
								_binCache[bname] = ret;
						}
						catch (Exception e)
						{
							Debug.LogError(e);
						}
						
					}
				}
			}
			if (ret == null)
			{
                
                Debug.LogError(string.Format("AB加载了错误的Spine:{0}", abname));
				return null;
            }
            
            GameObject go = ret.LoadAsset<GameObject>(abname);
            

            return go;
		}
		/// <summary>
		/// 异步加载下载文件夹下的手机端ab prefab
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static IEnumerator LoadMobilePrefabAsny(string bname, string abname, UnityAction<GameObject> afterLoad)
		{
            GameObject emptySpine;
            if (AsyncSpineCatalog.TryGetBundleTemplate(bname, abname, out emptySpine)) {
                afterLoad(emptySpine);
                yield break;
            }
           
            AssetBundle ret = null;
			if (_binCache.ContainsKey(bname))
			{
				ret = _binCache[bname];
			}
			else
			{
                
                var path_ = string.Format("{0}{1}",
					LuaFramework.Util.DataPath,
					bname);
				if (File.Exists(path_))
				{
                    
                    var bundleLoadRequest = AssetBundle.LoadFromFileAsync(path_);
					yield return bundleLoadRequest;
					ret = bundleLoadRequest.assetBundle;
				}
				else
				{
					//安卓
					if (Application.platform == RuntimePlatform.Android)
					{
                        
                        string path = Application.dataPath + "!assets/" + bname;
						var bundleLoadRequest = AssetBundle.LoadFromFileAsync(path);
						yield return bundleLoadRequest;
						ret = bundleLoadRequest.assetBundle;
                    }
					//ios
					else
					{
						

						string path = Application.dataPath + "/Raw/" + bname;
						var bundleLoadRequest = AssetBundle.LoadFromFileAsync(path);
						yield return bundleLoadRequest;
						ret = bundleLoadRequest.assetBundle;
						
					}
				}

				if (ret == null)
				{
					Debug.Log("Failed to load AssetBundle!");
					yield break;
				}
				_binCache[bname] = ret;
			}
            
            var assetLoadRequest = ret.LoadAssetAsync<GameObject>(abname);
			yield return assetLoadRequest;
            
            GameObject prefab = assetLoadRequest.asset as GameObject;
			GameObject go = GameObject.Instantiate(prefab);
			go.SetActive(false);
			afterLoad.Invoke(go);
            
        }


		/// <summary>
		/// 加载图集
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="prefabName"></param>
		/// <returns></returns>
		public static void LoadAtlasAb(string atlasName, UnityAction<GameObject> callback = null)
		{
#if UNITY_EDITOR


			if (AppConst.DebugMode)
			{
				var bname2 = string.Format("atlas_{0}.unity3d", atlasName);
				var abname2 = atlasName;
				callback.Invoke(LoadMobilePrefab(bname2, abname2, false));
			}
			else
			{
				string hexie = "";
				if (AppConst.IsHexie)
				{
					hexie = "_hexie";
				}
				string path = "Assets/LuaFramework/AB_Datas/Atlas"+ hexie + "/" + atlasName + ".prefab";
				callback.Invoke(LoadWindowsPrefab(path));

			}
			return;
#endif
            
            var bname = string.Format("atlas_{0}.unity3d", atlasName);
			var abname = atlasName; 
            callback.Invoke(LoadMobilePrefab(bname, abname,false)); 
        }


		/// <summary>
		/// 加载角色spine
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="prefabName"></param>
		/// <returns></returns>
		public static GameObject LoadBattleHero(string spineId)
        {
#if UNITY_EDITOR

	        if (AppConst.DebugMode)
	        {
		        var bname2 = string.Format("spinehero_hero{0}.unity3d", spineId);
		        var abname2 = string.Format("Hero{0}", spineId);
		        return LoadMobilePrefab(bname2, abname2);
			}
	        else
	        {
		        string path = "Assets/LuaFramework/AB_Datas/SpineHero/Hero" + spineId + ".prefab";
		        return LoadWindowsPrefab(path);
			}
#endif
            
            var bname = string.Format("spinehero_hero{0}.unity3d", spineId);
	        var abname = string.Format("Hero{0}", spineId);
            
            return LoadMobilePrefab(bname, abname);
        }


		/// <summary>
		/// 加载背景
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="prefabName"></param>
		/// <returns></returns>
		public static GameObject LoadBgAb(string bgId)
        {
#if UNITY_EDITOR

	        if (AppConst.DebugMode)
	        {
		        var bname2 = string.Format("bg_bg{0}.unity3d", bgId);
		        var abname2 = string.Format("Bg{0}", bgId);
		        return LoadMobilePrefab(bname2, abname2);
			}
	        else
	        {
		        string path = "Assets/LuaFramework/AB_Datas/Bg/Bg" + bgId + ".prefab";
		        return LoadWindowsPrefab(path);
			}
#endif
			var bname = string.Format("bg_bg{0}.unity3d", bgId);
			var abname = string.Format("Bg{0}", bgId);
	        return LoadMobilePrefab(bname, abname);
        }



		/// <summary>
		/// 加载替换预制体
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="prefabName"></param>
		/// <returns></returns>
		public static GameObject LoadChangePrefab(string pName)
		{


			GameObject go = null;

#if UNITY_EDITOR
			if (AppConst.DebugMode)
			{
				var bname2 = string.Format("prefabs_{0}.unity3d", pName);
				var abname2 = pName;
				go = LoadMobilePrefab(bname2, abname2);
			}
			else
			{
				string path = "Assets/LuaFramework/AB_Datas/Prefabs/" + pName + ".prefab";
				go = LoadWindowsPrefab(path);
			}
#else
			var bname = string.Format("prefabs_{0}.unity3d", pName);
			var abname = pName;
			go = LoadMobilePrefab(bname, abname);
            
            
#endif

            if (go == null)
            {
                
                return Resources.Load<GameObject>("ComicBox");
			}
			else
            {
                
                return go;
			}

		}

		/// <summary>
		/// 加载SkillSpine
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="prefabName"></param>
		/// <returns></returns>
		public static GameObject LoadSkillFgHero(string spineId)
	    {
#if UNITY_EDITOR
		    if (AppConst.DebugMode)
		    {
			    var bname2 = string.Format("fgspine_skillspine{0}.unity3d", spineId);
			    var abname2 = string.Format("SkillSpine{0}", spineId);
			    return LoadMobilePrefab(bname2, abname2);
			}
		    else
		    {
			    string hexie = "";
			    if (AppConst.IsHexie)
			    {
				    hexie = "_hexie";
			    }
				string path = "Assets/LuaFramework/AB_Datas/FgSpine"+ hexie + "/SkillSpine" + spineId + ".prefab";
			    return LoadWindowsPrefab(path);
			}

#endif
		    var bname = string.Format("fgspine_skillspine{0}.unity3d", spineId);
			var abname = string.Format("SkillSpine{0}", spineId);
            
            return LoadMobilePrefab(bname, abname);
	    }




	    /// <summary>
		/// 加载ab包中的精灵
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="imgName"></param>
		/// <returns></returns>
		public static Sprite LoadAbSprite(string bundleName, string imgName,string p="")
		{
#if UNITY_EDITOR
			if (AppConst.DebugMode)
			{
				var bname2 = string.Format("{0}.unity3d", bundleName);
				var abname2 = imgName;
				return LoadMobileSprite(bname2, abname2);
			}
			else
			{

				if (p == "HeroList" || p == "StoryHero" || p == "Dress")
				{
					if (AppConst.IsHexie)
					{
						p+= "_hexie";
					}
				}

				string path = "Assets/LuaFramework/AB_Datas/" + p + "/" + imgName + ".png";
				return LoadWindowsSprite(path);
			}

#endif
			var bname = string.Format("{0}.unity3d", bundleName);
            
            var abname = imgName;
			return LoadMobileSprite(bname, abname);
        }



        /// <summary>
        /// 加载FgSpine
        /// </summary>
        /// <param name="bundleName"></param>
        /// <param name="prefabName"></param>
        /// <returns></returns>
        public static GameObject LoadHomeFg(string spineId)
        {
#if UNITY_EDITOR

            if (AppConst.DebugMode)
            {
                var bname2 = string.Format("fgspine_selectspine{0}.unity3d", spineId);
                var abname2 = string.Format("SelectSpine{0}", spineId);
                return LoadMobilePrefab(bname2, abname2);
            }
            else
            {
                string hexie = "";
                if (AppConst.IsHexie)
                {
                    hexie = "_hexie";
                }
                string path = "Assets/LuaFramework/AB_Datas/FgSpine" + hexie + "/SelectSpine" + spineId + ".prefab";
                return LoadWindowsPrefab(path);
            }
#endif

            
            var bname = string.Format("fgspine_selectspine{0}.unity3d", spineId);
            var abname = string.Format("SelectSpine{0}", spineId);

            
            return LoadMobilePrefab(bname, abname);
        }


        /// <summary>
        /// 异步加载主页角色
        /// </summary>
        /// <param name="spineId"></param>
        /// <param name="afterLoad"></param>
        /// <returns></returns>
        public static IEnumerator LoadHomeFgAnsy(string spineId, UnityAction<GameObject> afterLoad)
		{
#if UNITY_EDITOR

			if (AppConst.DebugMode)
			{
				var bname2 = string.Format("fgspine_selectspine{0}.unity3d", spineId);
				var abname2 = string.Format("SelectSpine{0}", spineId);
				yield return LoadMobilePrefabAsny(bname2, abname2, afterLoad);
			}
			else
			{
				string hexie = "";
				if (AppConst.IsHexie)
				{
					hexie = "_hexie";
				}
				GameObject gotemp2 = LoadWindowsPrefab("Assets/LuaFramework/AB_Datas/FgSpine"+ hexie + "/SelectSpine" + spineId + ".prefab");
				if (gotemp2 != null)
				{
					GameObject go2 = GameObject.Instantiate(gotemp2);
					//Debug.LogError(go2.name);
					go2.SetActive(false);
					afterLoad(go2);
				}
				else
				{
					afterLoad(null);
				}
			}




			yield break;
#endif

           
            var bname = string.Format("fgspine_selectspine{0}.unity3d", spineId);
			var abname = string.Format("SelectSpine{0}", spineId);
			yield return LoadMobilePrefabAsny(bname, abname,afterLoad);



		}



		/// <summary>
		/// 异步加载预制体
		/// <returns></returns>
		///  LoadGameResAnsy("spinehero_hero10019", "Hero10019","SpineHero",false)
		public static IEnumerator LoadGameResAnsy(string _abname, string _prefabname,string _flodername, UnityAction<GameObject> afterLoad, bool needHexie=false)
        {
#if UNITY_EDITOR

	        if (AppConst.DebugMode)
	        {
		        var bname2 = string.Format("{0}.unity3d", _abname);
		        var abname2 = _prefabname;
		        yield return LoadMobilePrefabAsny(bname2, abname2, afterLoad);
	        }
	        else
	        {
		        string hexie = "";
		        if (needHexie)
		        {
			        if (AppConst.IsHexie)
			        {
				        hexie = "_hexie";
			        }
				}
		        GameObject gotemp2 = LoadWindowsPrefab("Assets/LuaFramework/AB_Datas/"+ _flodername + hexie + "/" + _prefabname + ".prefab");
		        if (gotemp2 != null)
		        {
			        GameObject go2 = GameObject.Instantiate(gotemp2);
			        //Debug.LogError(go2.name);
			        go2.SetActive(false);
			        afterLoad(go2);
		        }
		        else
		        {
			        afterLoad(null);
		        }
	        }




	        yield break;
#endif


	        var bname = string.Format("{0}.unity3d", _abname);
	        var abname = _prefabname;
	        yield return LoadMobilePrefabAsny(bname, abname, afterLoad);



        }



		/// <summary>
		/// 异步加载角色静态立绘
		/// </summary>
		/// <param name="spineId"></param>
		/// <param name="acterLoad"></param>
		/// <returns></returns>
		public static GameObject LoadFgHeroSelect(string spineId)
        {

#if UNITY_EDITOR

            if (AppConst.DebugMode)
            {
                var bname2 = string.Format("heroselect_heroselect{0}.unity3d", spineId);
                var abname2 = string.Format("HeroSelect{0}", spineId);
                GameObject go = GameObject.Instantiate(LoadMobilePrefab(bname2, abname2));
                return go;
            }
            else
            {
                string hexie = "";
                if (AppConst.IsHexie)
                {
                    hexie = "_hexie";
                }
                string path = "Assets/LuaFramework/AB_Datas/HeroSelect" + hexie + "/HeroSelect" + spineId + ".prefab";
                return GameObject.Instantiate(LoadWindowsPrefab(path));
            }
#endif

           
            var bname = string.Format("heroselect_heroselect{0}.unity3d", spineId);
     
            
            var abname = string.Format("HeroSelect{0}", spineId);

            
            return GameObject.Instantiate(LoadMobilePrefab(bname, abname));


        }


        /// <summary>
        /// 异步加载角色静态立绘
        /// </summary>
        /// <param name="spineId"></param>
        /// <param name="acterLoad"></param>
        /// <returns></returns>
        public static IEnumerator LoadFgHeroSelectAysn(string spineId, UnityAction<GameObject> acterLoad)
		{
			//Debug.LogError("LoadFgHeroSelectAysn");
#if UNITY_EDITOR
			//yield return new WaitForSeconds(0.2f);


			if (AppConst.DebugMode)
			{
				var bname2 = string.Format("heroselect_heroselect{0}.unity3d", spineId);
				var abname2 = string.Format("HeroSelect{0}", spineId);
				yield return LoadMobilePrefabAsny(bname2, abname2, acterLoad);
			}
			else
			{
				string hexie = "";
				if (AppConst.IsHexie)
				{
					hexie = "_hexie";
				}
				GameObject gotemp2 = LoadWindowsPrefab("Assets/LuaFramework/AB_Datas/HeroSelect"+ hexie + "/HeroSelect" + spineId + ".prefab");
				if (gotemp2 != null)
				{
					GameObject go2 = GameObject.Instantiate(gotemp2);
					go2.SetActive(false);
					acterLoad(go2);
				}
				else
				{
					acterLoad(null);
				}
			}


			yield break;
#endif

			var bname = string.Format("heroselect_heroselect{0}.unity3d", spineId);

            
            var abname = string.Format("HeroSelect{0}", spineId);
			yield return LoadMobilePrefabAsny(bname, abname, acterLoad);

		}


		/// <summary>
		/// 加载ab包中的精灵
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="imgName"></param>
		/// <returns></returns>
		public static Sprite LoadRetimeSprite(string bundleName, string imgName, string p = "")
		{
#if UNITY_EDITOR
			if (AppConst.DebugMode)
			{
				var bname2 = string.Format("{0}.unity3d", bundleName);
				var abname2 = imgName;
				return LoadMobileSprite(bname2, abname2);
			}
			else
			{
				string path = "Assets/LuaFramework/AB_Datas/" + p + "/" + imgName + ".png";
				if (!File.Exists(path))
				{
					path = "Assets/LuaFramework/AB_Datas/" + p + "/" + imgName + ".jpg";
				}
				return LoadWindowsSprite(path);
			}
#endif



			var bname = string.Format("{0}.unity3d", bundleName);
			var abname = imgName;
			return LoadMobileSprite(bname, abname);
		}


		/// <summary>
		/// 加载ab包中的精灵
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="imgName"></param>
		/// <returns></returns>
		public static Texture LoadRetimeTexture(string bundleName, string imgName, string p = "")
		{
#if UNITY_EDITOR
			if (AppConst.DebugMode)
			{
				var bname2 = string.Format("{0}.unity3d", bundleName);
				var abname2 = imgName;
				return LoadMobileTexture(bname2, abname2);
			}
			else
			{
				string path = "Assets/LuaFramework/AB_Datas/" + p + "/" + imgName + ".png";
				if (!File.Exists(path))
				{
					path = "Assets/LuaFramework/AB_Datas/" + p + "/" + imgName + ".jpg";
				}
				return LoadWindowsTexture(path);
			}
#endif


			var bname = string.Format("{0}.unity3d", bundleName);
			var abname = imgName;
			return LoadMobileTexture(bname, abname);
		}



		public static void UnloadAllAb()
        {
            AsyncSpineCatalog.ReleasePreparedTemplates();


			foreach (var ab in _binCache)
            {
				if(ab.Value!=null)
					ab.Value.Unload(true);
            }
            _binCache.Clear();
        }

		

    }
}

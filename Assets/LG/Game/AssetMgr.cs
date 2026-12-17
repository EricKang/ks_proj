using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using LuaFramework;
#if UNITY_EDITOR
using UnityEditor;
#endif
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
            return LuaFramework.RuntimeResourceCache.Load<Sprite>(path);
        }
		/// <summary>
		/// 加载下载文件夹下的手机端ab sprite
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static Sprite LoadMobileSprite(string bname, string abname)
        {
            return LuaFramework.RuntimeAssets.GetCached<Sprite>(LuaFramework.RuntimeLegacyResources.Key(bname,abname));
        }


		/// <summary>
		/// 加载windows的sprite
		/// </summary>
		/// <param name="path"></param>
		/// <returns></returns>
		public static Texture LoadWindowsTexture(string path)
		{
            return LuaFramework.RuntimeResourceCache.Load<Texture2D>(path);
        }

		/// <summary>
		/// 加载下载文件夹下的手机端ab sprite
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static Texture LoadMobileTexture(string bname, string abname)
		{
            return LuaFramework.RuntimeAssets.GetCached<Texture2D>(LuaFramework.RuntimeLegacyResources.Key(bname,abname));
        }

		/// <summary>
		/// 加载windows的prefab
		/// </summary>
		/// <param name="path"></param>
		/// <returns></returns>
		public static GameObject LoadWindowsPrefab(string path)
		{
            GameObject template;
            if(AsyncSpineCatalog.TryGetTemplate(path,out template))return template;
            return LuaFramework.RuntimeResourceCache.Load<GameObject>(path);
        }
		/// <summary>
		/// 加载下载文件夹下的手机端ab prefab
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static GameObject LoadMobilePrefab(string bname, string abname,bool needAddToCache=true)
        {
            GameObject template;
            if(AsyncSpineCatalog.TryGetBundleTemplate(bname,abname,out template))return template;
            return LuaFramework.RuntimeAssets.GetCached<GameObject>(LuaFramework.RuntimeLegacyResources.Key(bname,abname));
        }
		/// <summary>
		/// 异步加载下载文件夹下的手机端ab prefab
		/// </summary>
		/// <param name="bname"></param>
		/// <param name="abname"></param>
		/// <returns></returns>
		public static IEnumerator LoadMobilePrefabAsny(string bname, string abname, UnityAction<GameObject> afterLoad)
		{
            yield return LuaFramework.RuntimeLegacyResources.Instance(bname,abname,afterLoad);
        }


		/// <summary>
		/// 加载图集
		/// </summary>
		/// <param name="bundleName"></param>
		/// <param name="prefabName"></param>
		/// <returns></returns>
		public static void LoadAtlasAb(string atlasName, UnityAction<GameObject> callback = null)
		{
            LuaFramework.LuaHelper.GetResManager().LoadPrefab("atlas_"+atlasName,new[]{atlasName},new Action<UnityEngine.Object[]>(values=>{if(callback!=null)callback(values.Length>0?values[0] as GameObject:null);}));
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
            return LuaFramework.RuntimeAssets.GetCached<GameObject>(LuaFramework.AsyncUICatalog.Resolve("@change",pName));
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
            yield return RuntimeLegacyResources.InstancePath(RuntimeLegacyResources.PrefabPath("FgSpine","SelectSpine"+spineId,true),afterLoad);
        }



		/// <summary>
		/// 异步加载预制体
		/// <returns></returns>
		///  LoadGameResAnsy("spinehero_hero10019", "Hero10019","SpineHero",false)
		public static IEnumerator LoadGameResAnsy(string _abname, string _prefabname,string _flodername, UnityAction<GameObject> afterLoad, bool needHexie=false)
        {
            yield return RuntimeLegacyResources.InstancePath(RuntimeLegacyResources.PrefabPath(_flodername,_prefabname,needHexie),afterLoad);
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
            yield return RuntimeLegacyResources.InstancePath(RuntimeLegacyResources.PrefabPath("HeroSelect","HeroSelect"+spineId,true),acterLoad);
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

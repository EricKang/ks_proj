using System;
using System.Collections;
using UnityEngine;
using UnityEngine.Events;

namespace LuaFramework {
    public static class RuntimeLegacyResources {
        public static string Key(string bundle,string asset) {
            return bundle.Replace(".unity3d","")+"|"+asset;
        }
        public static string PrefabPath(string folder,string asset,bool variant=false) {
            var root="Assets/LuaFramework/AB_Datas/";
            var selected=root+folder+(variant&&AppConst.IsHexie?"_hexie":"")+"/"+asset+".prefab";
            string address;
            if(RuntimeAssets.TryResolve(selected,out address))return selected;
            return root+folder+"/"+asset+".prefab";
        }
        public static IEnumerator Instance(string bundle,string asset,UnityAction<GameObject> complete) {
            GameObject template;
            AsyncSpineCatalog.TryGetBundleTemplate(bundle,asset,out template);
            return InstantiateAsset(Key(bundle,asset),template,complete);
        }
        public static IEnumerator InstancePath(string path,UnityAction<GameObject> complete) {
            GameObject template;
            AsyncSpineCatalog.TryGetTemplate(path,out template);
            return InstantiateAsset(path,template,complete);
        }
        static IEnumerator InstantiateAsset(string key,GameObject template,UnityAction<GameObject> complete) {
            if(template) {
                var placeholder=UnityEngine.Object.Instantiate(template);placeholder.SetActive(false);
                AsyncSpineCatalog.InitializeEmptySpines(placeholder);
                if(complete!=null)complete(placeholder);
                yield break;
            }
            var request=new GameObject("LegacyAddressableRequest").AddComponent<RuntimeLegacyRequest>();
            bool done=false;
            RuntimeAssets.Load<GameObject>(request,"prefab",key,prefab=>{
                var go=UnityEngine.Object.Instantiate(prefab);go.SetActive(false);
                RuntimeAssets.Retain(go.transform,prefab);
                try{if(complete!=null)complete(go);}
                finally{done=true;if(request)UnityEngine.Object.Destroy(request.gameObject);}
            },error=>{
                Debug.LogError(error);
                try{if(complete!=null)complete(null);}
                finally{done=true;if(request)UnityEngine.Object.Destroy(request.gameObject);}
            });
            while(!done&&request)yield return null;
        }
    }
    public sealed class RuntimeLegacyRequest:MonoBehaviour {}
}

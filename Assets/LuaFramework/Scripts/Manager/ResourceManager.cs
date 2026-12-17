using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using LuaInterface;
using UnityEngine;
using UObject=UnityEngine.Object;
namespace LuaFramework {
    // Compatibility facade: old callbacks now use Addressables; direct access is cache-only.
    public class ResourceManager:Manager {
        int requestId;
        readonly HashSet<LuaFunction> callbacks=new HashSet<LuaFunction>();
        public void Initialize(){if(!RuntimeAssets.IsReady)throw new InvalidOperationException("Await RuntimeAssets.Initialize first.");}
        public void Initialize(string manifestName,Action initialized){StartCoroutine(InitializeRoutine(initialized));}
        IEnumerator InitializeRoutine(Action initialized){yield return RuntimeAssets.Initialize();if(RuntimeAssets.IsReady&&initialized!=null)initialized();}
        static string Key(string bundle,string asset){string address;if(RuntimeAssets.TryResolve(bundle,out address))return address;return bundle.Replace(".unity3d","")+"|"+asset;}
        public T LoadAsset<T>(string bundle,string asset) where T:UObject {
            GameObject template;
            if((typeof(T)==typeof(GameObject)||typeof(T)==typeof(UObject))&&AsyncSpineCatalog.TryGetBundleTemplate(bundle,asset,out template))
                return (T)(UObject)template;
            return RuntimeAssets.GetCached<T>(Key(bundle,asset));
        }
        public void LoadPrefab(string bundle,string asset,Action<UObject[]> complete){LoadPrefab(bundle,new[]{asset},complete);}
        public void LoadPrefab(string bundle,string[] names,Action<UObject[]> complete) {
            StartCoroutine(LoadGroup<GameObject>(bundle,names,values=>{if(complete!=null)complete(values.Cast<UObject>().ToArray());}));
        }
        public void LoadPrefab(string bundle,string[] names,LuaFunction complete) {
            callbacks.Add(complete);StartCoroutine(LuaGroup<GameObject>(bundle,names,complete));
        }
        public void LoadSprite(string bundle,string[] names,LuaFunction complete) {
            callbacks.Add(complete);StartCoroutine(LuaGroup<Sprite>(bundle,names,complete));
        }
        IEnumerator LuaGroup<T>(string bundle,string[] names,LuaFunction complete) where T:UObject {
            try{yield return LoadGroup<T>(bundle,names,values=>{if(complete!=null&&complete.IsAlive)complete.Call((object)values);});}
            finally{callbacks.Remove(complete);if(complete!=null)complete.Dispose();}
        }
        IEnumerator LoadGroup<T>(string bundle,string[] names,Action<T[]> complete) where T:UObject {
            var result=new T[names.Length];int request=++requestId;
            for(int i=0;i<names.Length;i++) {
                GameObject template;
                if(typeof(T)==typeof(GameObject)&&(AsyncSpineCatalog.TryGetTemplate(bundle,out template)||AsyncSpineCatalog.TryGetBundleTemplate(bundle,names[i],out template))) {
                    result[i]=(T)(UObject)template;continue;
                }
                bool done=false;int index=i;string slot="legacy/"+request+"/"+i;
                RuntimeAssets.Load<T>(this,slot,Key(bundle,names[i]),value=>{
                    result[index]=value;RuntimeAssets.Retain(this,value);done=true;
                },error=>{Debug.LogError(error);done=true;});
                while(!done&&this)yield return null;
                if(!this)yield break;
                RuntimeAssets.Cancel(this,slot);
            }
            complete(result);
        }
        public AssetBundle LoadAssetBundle(string bundle) {
            throw new NotSupportedException("Direct AssetBundle access was retired. Load an asset asynchronously through Addressables.");
        }
        public AudioClip LoadAudioClip(string bundle,string asset){return LoadAsset<AudioClip>(bundle,asset);}
        public void LoadFgHeroSelectAysn(string id,LuaFunction complete){StartCoroutine(InstancePath(RuntimeLegacyResources.PrefabPath("HeroSelect","HeroSelect"+id,true),complete));}
        public void LoadHomeFgAnsy(string id,LuaFunction complete){StartCoroutine(InstancePath(RuntimeLegacyResources.PrefabPath("FgSpine","SelectSpine"+id,true),complete));}
        public void LoadMobilePrefabAsny(string bundle,string asset,LuaFunction complete){StartCoroutine(Instance(bundle,asset,complete));}
        public void LoadGameResAnsy(string bundle,string asset,string folder,LuaFunction complete,bool needHexie=false){StartCoroutine(InstancePath(RuntimeLegacyResources.PrefabPath(folder,asset,needHexie),complete));}
        IEnumerator Instance(string bundle,string asset,LuaFunction complete) {
            callbacks.Add(complete);
            try {
                yield return LoadGroup<GameObject>(bundle,new[]{asset},values=>{
                    var prefab=values[0];GameObject go=null;
                    if(prefab){go=Instantiate(prefab);go.SetActive(false);if(go.GetComponent<AsyncSpineInstance>())AsyncSpineCatalog.InitializeEmptySpines(go);RuntimeAssets.Retain(go.transform,prefab);}
                    if(complete!=null&&complete.IsAlive)complete.Call(go);
                });
            } finally {callbacks.Remove(complete);if(complete!=null)complete.Dispose();}
        }
        IEnumerator InstancePath(string path,LuaFunction complete) {
            yield return Instance(path,path,complete);
        }
        public void UnloadAssetBundle(string bundle,bool thorough=false){UnLoadAllAB(null);}
        public void UnLoadAllAB(LuaTable ignored) {
            StopAllCoroutines();
            foreach(var fn in callbacks.ToArray())if(fn!=null)fn.Dispose();
            callbacks.Clear();RuntimeAssets.ReleaseOwner(this);
        }
        void OnDestroy(){UnLoadAllAB(null);}
    }
}

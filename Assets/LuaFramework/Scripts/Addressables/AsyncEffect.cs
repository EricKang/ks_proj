using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

namespace LuaFramework {
    [Serializable] public sealed class AsyncEffectEntry {
        public string path,address;public int layer;public bool rect,active=true;
        public Vector3 position,scale;public Quaternion rotation;
        public Vector2 anchorMin,anchorMax,pivot,sizeDelta,anchoredPosition;
    }
    [Serializable] public sealed class AsyncEffectCatalog {public AsyncEffectEntry[] entries;}
    public static class AsyncEffect {
        static Dictionary<string,AsyncEffectEntry> catalog;
        static AsyncEffectHost host;
        public static int ActiveHandleCount {get;internal set;}
        public static string PathFor(string kind,string id) {
            switch(kind) {
                case "buff":return "Assets/LuaFramework/AB_Datas/SkillFx/Buff/buff_"+id+".prefab";
                case "weather":return "Assets/LuaFramework/AB_Datas/SkillFx/Weather/"+id+".prefab";
                case "skill":return "Assets/LuaFramework/AB_Datas/SkillFx/"+id+".prefab";
                case "path":return (id.StartsWith("Assets/")?id:"Assets/LuaFramework/AB_Datas/"+id)+(id.EndsWith(".prefab")?"":".prefab");
                default:throw new ArgumentException("Unknown effect kind: "+kind);
            }
        }
        public static AsyncEffectEntry Find(string kind,string id) {
            if(catalog==null) {
                catalog=new Dictionary<string,AsyncEffectEntry>(StringComparer.OrdinalIgnoreCase);
                var json=RuntimeAssets.GetCached<TextAsset>("AsyncEffectCatalog");
                if(json!=null)foreach(var entry in JsonUtility.FromJson<AsyncEffectCatalog>(json.text).entries)catalog[entry.path]=entry;
            }
            AsyncEffectEntry result;catalog.TryGetValue(PathFor(kind,id).Replace('\\','/'),out result);return result;
        }
        public static GameObject Create(string kind,string id) {
            var entry=Find(kind,id);var path=PathFor(kind,id);
            var go=entry!=null&&entry.rect?new GameObject("Effect_"+System.IO.Path.GetFileNameWithoutExtension(path),typeof(RectTransform)):
                new GameObject("Effect_"+System.IO.Path.GetFileNameWithoutExtension(path));
            if(entry!=null) {
                go.layer=entry.layer;go.transform.localPosition=entry.position;
                go.transform.localRotation=entry.rotation;go.transform.localScale=entry.scale;
                var rect=go.transform as RectTransform;
                if(rect!=null){rect.anchorMin=entry.anchorMin;rect.anchorMax=entry.anchorMax;rect.pivot=entry.pivot;rect.sizeDelta=entry.sizeDelta;rect.anchoredPosition=entry.anchoredPosition;}
                go.SetActive(entry.active);
            }
            var owner=go.AddComponent<AsyncEffectInstance>();
            owner.Begin(entry,path);
            EnsureHost();host.Track(owner);
            return go;
        }
        static void EnsureHost() {
            if(host!=null)return;
            var go=new GameObject("AsyncEffectHost");UnityEngine.Object.DontDestroyOnLoad(go);host=go.AddComponent<AsyncEffectHost>();
        }
        internal static void Start(IEnumerator routine){EnsureHost();host.StartCoroutine(routine);}
        internal static Transform Staging {get{EnsureHost();return host.Staging;}}
        public static AsyncEffectInstance Owner(GameObject root){return root==null?null:root.GetComponent<AsyncEffectInstance>();}
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        static void Reset(){catalog=null;host=null;ActiveHandleCount=0;}
    }
    public sealed class AsyncEffectHost:MonoBehaviour {
        readonly List<AsyncEffectInstance> owners=new List<AsyncEffectInstance>();
        Transform staging;
        public Transform Staging {
            get{if(staging==null){var go=new GameObject("EffectStaging");go.SetActive(false);go.transform.SetParent(transform,false);staging=go.transform;}return staging;}
        }
        public void Track(AsyncEffectInstance owner){owners.Add(owner);}
        void LateUpdate(){
            for(int i=owners.Count-1;i>=0;i--){
                var owner=owners[i];
                if(owner==null){if(!ReferenceEquals(owner,null))owner.DisposeResources();owners.RemoveAt(i);}
                else owner.CheckLifecycle();
            }
        }
        void OnDestroy(){foreach(var owner in owners)if(!ReferenceEquals(owner,null))owner.DisposeResources();owners.Clear();}
    }
}

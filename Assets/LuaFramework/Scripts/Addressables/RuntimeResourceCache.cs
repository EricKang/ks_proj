using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;
namespace LuaFramework {
    public static class RuntimeResourceCache {
        sealed class Pending {public Behaviour target;public string method;public Action callback;public int order;}
        static readonly Dictionary<string,Pending> waiting=new Dictionary<string,Pending>();
        static bool starting;static int next;
        public static T Load<T>(string name) where T:UnityEngine.Object {
#if UNITY_EDITOR
            if(!Application.isPlaying) {
                if(name.StartsWith("Assets/",StringComparison.Ordinal))return UnityEditor.AssetDatabase.LoadAssetAtPath<T>(name);
                return Resources.Load<T>(name);
            }
#endif
            return RuntimeAssets.GetCached<T>(name);
        }
        public static bool Defer(Behaviour target,string method,Action callback) {
            if(!Application.isPlaying)return false;
            string key=target.GetInstanceID()+"|"+method;
            if(RuntimeAssets.IsReady){waiting.Remove(key);return false;}
            waiting[key]=new Pending{target=target,method=method,callback=callback,order=++next};
            if(!starting){starting=true;RuntimeAssets.Run(Wait());}
            return true;
        }
        static int Priority(string method){return method=="Awake"?0:method=="OnEnable"?1:method=="Start"?2:3;}
        public static void Flush() {
            if(!RuntimeAssets.IsReady)return;
            var calls=waiting.Values.OrderBy(p=>Priority(p.method)).ThenBy(p=>p.order).ToArray();
            waiting.Clear();
            foreach(var p in calls) {
                if(!p.target)continue;
                if(p.method=="Start"&&!p.target.isActiveAndEnabled){RuntimeAssets.Run(WhenActive(p));continue;}
                if(p.method!="Awake"&&!p.target.isActiveAndEnabled)continue;
                try{p.callback();}catch(Exception error){Debug.LogException(error);}
            }
        }
        static IEnumerator WhenActive(Pending p){while(p.target&&!p.target.isActiveAndEnabled)yield return null;if(p.target)p.callback();}
        static IEnumerator Wait(){yield return RuntimeAssets.Initialize();starting=false;Flush();}
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        static void Reset(){waiting.Clear();starting=false;next=0;}
    }
}

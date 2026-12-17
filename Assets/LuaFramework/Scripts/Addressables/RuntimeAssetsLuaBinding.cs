using System;
using System.Collections.Generic;
using LuaInterface;
using UnityEngine;

namespace LuaFramework {
    public static class RuntimeAssetsLuaBinding {
        public static void Register(LuaState state) {
            state.BeginModule(null);state.BeginModule("LuaFramework");
            state.BeginStaticLibs("RuntimeScenes");state.RegFunction("Load",LoadScene);state.EndStaticLibs();
            state.BeginStaticLibs("RuntimeAssets");state.RegFunction("LoadMaterialTexture",LoadTexture);state.RegFunction("GetResourceFiles",GetResourceFiles);state.RegFunction("PlayVoice",PlayVoice);state.EndStaticLibs();
            state.EndModule();state.EndModule();
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int LoadScene(IntPtr l) {
            try{RuntimeScenes.Load(ToLua.CheckString(l,1));return 0;}
            catch(Exception e){return LuaDLL.toluaL_exception(l,e);}
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int PlayVoice(IntPtr l) {
            LuaFunction started=null,finished=null;
            try{var name=ToLua.CheckString(l,1);if(!LuaDLL.lua_isnoneornil(l,2))started=ToLua.CheckLuaFunction(l,2);if(!LuaDLL.lua_isnoneornil(l,3))finished=ToLua.CheckLuaFunction(l,3);global::VoiceManager.Instance.PlayVoiceAsync(name,started,finished);started=null;finished=null;return 0;}
            catch(Exception e){if(started!=null)started.Dispose();if(finished!=null)finished.Dispose();return LuaDLL.toluaL_exception(l,e);}
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int GetResourceFiles(IntPtr l) {
            try {LuaDLL.lua_pushstring(l,RuntimeAssets.ResourceFiles());return 1;}catch(Exception e){return LuaDLL.toluaL_exception(l,e);}
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int LoadTexture(IntPtr l) {
            LuaFunction callback=null;
            try {
                var material=(Material)ToLua.CheckObject<Material>(l,1);
                var property=ToLua.CheckString(l,2);var key=ToLua.CheckString(l,3);
                callback=ToLua.CheckLuaFunction(l,4);
                RuntimeMaterialTexture.Load(material,property,key,callback);callback=null;return 0;
            }catch(Exception e){if(callback!=null)callback.Dispose();return LuaDLL.toluaL_exception(l,e);}
        }
    }
    public static class RuntimeMaterialTexture {
        static readonly Dictionary<string,RuntimeMaterialTarget> targets=new Dictionary<string,RuntimeMaterialTarget>();
        public static void Load(Material material,string property,string key,LuaFunction callback) {
            if(!material){callback.Dispose();return;}
            string id=material.GetInstanceID()+"|"+property;
            RuntimeMaterialTarget target;
            if(!targets.TryGetValue(id,out target)||!target) {
                target=new GameObject("AddressableMaterialTexture").AddComponent<RuntimeMaterialTarget>();
                targets[id]=target;target.Destroyed=()=>targets.Remove(id);
            }
            target.Begin(material,property,key,callback);
        }
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.SubsystemRegistration)]
        static void Reset(){targets.Clear();}
    }
    public sealed class RuntimeMaterialTarget:MonoBehaviour {
        LuaFunction callback;
        int version;
        Material material;
        public Action Destroyed;
        public void Begin(Material material,string property,string key,LuaFunction complete) {
            Finish(false,"superseded");
            this.material=material;callback=complete;int request=++version;
            RuntimeAssets.Load<Texture2D>(this,"texture",key,texture=>{
                if(!this||request!=version)return;
                if(!material){Finish(false,"material destroyed");return;}
                material.SetTexture(property,texture);Finish(true,null);
            },error=>Finish(false,error));
        }
        void Finish(bool success,string error) {
            var fn=callback;callback=null;if(fn==null)return;
            try{if(fn.IsAlive)fn.Call(success,error);}finally{fn.Dispose();}
        }
        void LateUpdate(){if(!material)Destroy(gameObject);}
        void OnDestroy(){version++;Finish(false,"cancelled");if(Destroyed!=null)Destroyed();}
    }
}

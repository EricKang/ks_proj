using System;
using LuaInterface;
using UnityEngine;
namespace LuaFramework {
    public static class AsyncEffectLuaBinding {
        public static void Register(LuaState state){
            state.BeginModule(null);state.BeginModule("LuaFramework");state.BeginStaticLibs("AsyncEffect");
            state.RegFunction("Create",Create);state.RegFunction("Exists",Exists);state.RegFunction("WhenReady",WhenReady);
            state.RegFunction("SetLayer",SetLayer);state.RegFunction("KeepChild",KeepChild);
            state.EndStaticLibs();state.EndModule();state.EndModule();
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int Create(IntPtr state){try{ToLua.Push(state,AsyncEffect.Create(ToLua.CheckString(state,1),ToLua.CheckString(state,2)));return 1;}catch(Exception error){return LuaDLL.toluaL_exception(state,error);}}
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int Exists(IntPtr state){try{LuaDLL.lua_pushboolean(state,AsyncEffect.Find(ToLua.CheckString(state,1),ToLua.CheckString(state,2))!=null);return 1;}catch(Exception error){return LuaDLL.toluaL_exception(state,error);}}
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int WhenReady(IntPtr state){
            LuaFunction ready=null,failure=null;
            try{
                var root=(GameObject)ToLua.CheckObject<GameObject>(state,1);
                if(!LuaDLL.lua_isnil(state,2))ready=ToLua.CheckLuaFunction(state,2);
                if(!LuaDLL.lua_isnil(state,3))failure=ToLua.CheckLuaFunction(state,3);
                var owner=AsyncEffect.Owner(root);
                if(root==null){if(ready!=null)ready.Dispose();if(failure!=null)failure.Dispose();return 0;}
                if(owner!=null){var owned=ready;var ownedError=failure;ready=null;failure=null;owner.WhenReady(owned,ownedError);}
                else {try{if(ready!=null)ready.Call(root,root);}finally{if(ready!=null)ready.Dispose();if(failure!=null)failure.Dispose();ready=null;failure=null;}}
                return 0;
            }catch(Exception error){if(ready!=null)ready.Dispose();if(failure!=null)failure.Dispose();return LuaDLL.toluaL_exception(state,error);}
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int SetLayer(IntPtr state){
            try{
                var root=(GameObject)ToLua.CheckObject<GameObject>(state,1);var layer=(int)LuaDLL.lua_tointeger(state,2);
                var owner=AsyncEffect.Owner(root);if(owner!=null)owner.SetRecursiveLayer(layer);return 0;
            }catch(Exception error){return LuaDLL.toluaL_exception(state,error);}
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int KeepChild(IntPtr state){
            try{
                var root=(GameObject)ToLua.CheckObject<GameObject>(state,1);
                var child=(GameObject)ToLua.CheckObject<GameObject>(state,2);
                var owner=AsyncEffect.Owner(root);if(owner==null)throw new ArgumentException("Not an async effect root.");
                owner.KeepChild(child);return 0;
            }catch(Exception error){return LuaDLL.toluaL_exception(state,error);}
        }
    }
}

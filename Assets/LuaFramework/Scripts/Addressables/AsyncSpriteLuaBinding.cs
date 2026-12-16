using System;
using LuaInterface;
using UnityEngine;
namespace LuaFramework {
    public static class AsyncSpriteLuaBinding {
        public static void Register(LuaState state) {
            state.BeginModule(null); state.BeginModule("LuaFramework");
            state.BeginStaticLibs("AsyncSprite");state.RegFunction("Load",Load);state.RegFunction("Exists",Exists);state.RegFunction("Copy",Copy);
            state.EndStaticLibs();state.EndModule();state.EndModule();
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int Copy(IntPtr state) {
            try {
                var target=(Component)ToLua.CheckObject<Component>(state,1);
                var source=(Component)ToLua.CheckObject<Component>(state,2);
                if(target==null || (!(target is UnityEngine.UI.Image) && !(target is SpriteRenderer)))
                    throw new ArgumentException("Invalid sprite copy target.");
                var owner=Array.Find(target.GetComponents<AsyncSpriteTarget>(),x=>x.Target==target);
                if(owner==null){owner=target.gameObject.AddComponent<AsyncSpriteTarget>();owner.Target=target;}
                AsyncSprite.Register(owner);owner.CopyFrom(source);return 0;
            }catch(Exception exception){return LuaDLL.toluaL_exception(state,exception);}
        }        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int Exists(IntPtr state) {
            try {
                bool exists;
                try { AsyncSprite.Resolve(ToLua.CheckString(state,1),ToLua.CheckString(state,2),ToLua.CheckString(state,3));exists=true; }
                catch(ArgumentException) {exists=false;}
                LuaDLL.lua_pushboolean(state,exists);return 1;
            } catch(Exception exception) {return LuaDLL.toluaL_exception(state,exception);}
        }
        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        static int Load(IntPtr state) {
            LuaFunction complete=null,failure=null;
            try {
                var target=(Component)ToLua.CheckObject<Component>(state,1);
                var bundle=ToLua.CheckString(state,2);var name=ToLua.CheckString(state,3);
                var folder=ToLua.CheckString(state,4);
                if(!LuaDLL.lua_isnil(state,5))complete=ToLua.CheckLuaFunction(state,5);
                if(!LuaDLL.lua_isnil(state,6))failure=ToLua.CheckLuaFunction(state,6);
                var ownedComplete=complete;var ownedFailure=failure;
                complete=null;failure=null;
                AsyncSprite.Load(target,bundle,name,folder,ownedComplete,ownedFailure);
                return 0;
            }catch(Exception exception) {
                if(complete!=null)complete.Dispose();if(failure!=null)failure.Dispose();
                return LuaDLL.toluaL_exception(state,exception);
            }
        }
    }
}

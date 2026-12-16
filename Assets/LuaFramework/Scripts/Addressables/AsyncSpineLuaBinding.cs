using System;
using LuaInterface;
using UnityEngine;

namespace LuaFramework {
    public static class AsyncSpineLuaBinding {
        public static void Register(LuaState state) {
            state.BeginModule(null);
            state.BeginModule("LuaFramework");
            state.BeginStaticLibs("AsyncSpine");
            state.RegFunction("Create", Create);
            state.RegFunction("WhenReady", WhenReady);
            state.RegFunction("WhenPrefabReady", WhenPrefabReady);
            state.RegFunction("IsReady", IsReady);
            state.EndStaticLibs();
            state.EndModule();
            state.EndModule();
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int Create(IntPtr state) {
            try {
                ToLua.CheckArgsCount(state, 2);
                var kind = ToLua.CheckString(state, 1);
                var id = ToLua.CheckString(state, 2);
                ToLua.Push(state, AsyncSpineFactory.Create(kind, id));
                return 1;
            } catch (Exception exception) { return LuaDLL.toluaL_exception(state, exception); }
        }

        private static AsyncSpineInstance FindOwner(UnityEngine.Object value) {
            var go = value as GameObject;
            var component = value as Component;
            if (go == null && component != null) go = component.gameObject;
            return go == null ? null : go.GetComponentInParent<AsyncSpineInstance>(true);
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int WhenReady(IntPtr state) {
            LuaFunction callback = null;
            try {
                ToLua.CheckArgsCount(state, 2);
                var value = (UnityEngine.Object)ToLua.CheckObject<UnityEngine.Object>(state, 1);
                callback = ToLua.CheckLuaFunction(state, 2);
                var owner = FindOwner(value);
                if (owner == null) {
                    try { callback.Call(value); }
                    finally { callback.Dispose(); callback = null; }
                } else {
                    owner.WhenReady(callback);
                    callback = null;
                }
                return 0;
            } catch (Exception exception) {
                if (callback != null) callback.Dispose();
                return LuaDLL.toluaL_exception(state, exception);
            }
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int WhenPrefabReady(IntPtr state) {
            LuaFunction callback = null;
            try {
                ToLua.CheckArgsCount(state, 2);
                var prefab = (GameObject)ToLua.CheckObject<GameObject>(state, 1);
                callback = ToLua.CheckLuaFunction(state, 2);
                var owner = prefab.GetComponent<AsyncSpineInstance>();
                if (owner != null && owner.catalogPath.Contains("/SkillFx/")) {
                    owner.PrepareAsPrefab(callback);
                    callback = null;
                } else {
                    try { callback.Call(prefab); }
                    finally { callback.Dispose(); callback = null; }
                }
                return 0;
            } catch (Exception exception) {
                if (callback != null) callback.Dispose();
                return LuaDLL.toluaL_exception(state, exception);
            }
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int IsReady(IntPtr state) {
            try {
                ToLua.CheckArgsCount(state, 1);
                var value = (UnityEngine.Object)ToLua.CheckObject<UnityEngine.Object>(state, 1);
                var owner = FindOwner(value);
                LuaDLL.lua_pushboolean(state, value != null && (owner == null || owner.IsReady));
                return 1;
            } catch (Exception exception) { return LuaDLL.toluaL_exception(state, exception); }
        }
    }
}
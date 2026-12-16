using System;
using LuaInterface;
using UnityEngine;

namespace LuaFramework
{
    // Explicit AOT-compatible bindings; independent of generated ToLua source.
    public static class AddressableResourcesLuaBinding
    {
        public static void Register(LuaState state)
        {
            state.BeginModule(null);
            state.BeginModule("LuaFramework");
            state.BeginStaticLibs("AddressableResources");
            state.RegFunction("Preload", Preload);
            state.RegFunction("GetPrefab", GetPrefab);
            state.RegFunction("Bind", Bind);
            state.RegFunction("Release", Release);
            state.EndStaticLibs();
            state.EndModule();
            state.EndModule();
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int Preload(IntPtr state)
        {
            LuaFunction callback = null;
            try
            {
                ToLua.CheckArgsCount(state, 3);
                var owner = (GameObject)ToLua.CheckObject<GameObject>(state, 1);
                var addresses = ToLua.CheckStringArray(state, 2);
                callback = ToLua.CheckLuaFunction(state, 3);
                var id = AddressableResources.Preload(owner, addresses, callback);
                callback = null; // the resource scope now owns the Lua reference
                LuaDLL.lua_pushinteger(state, id);
                return 1;
            }
            catch (Exception exception)
            {
                if (callback != null)
                    callback.Dispose();
                return LuaDLL.toluaL_exception(state, exception);
            }
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int GetPrefab(IntPtr state)
        {
            try
            {
                ToLua.CheckArgsCount(state, 2);
                var id = (int)LuaDLL.luaL_checknumber(state, 1);
                var address = ToLua.CheckString(state, 2);
                ToLua.Push(state, AddressableResources.GetPrefab(id, address));
                return 1;
            }
            catch (Exception exception)
            {
                return LuaDLL.toluaL_exception(state, exception);
            }
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int Bind(IntPtr state)
        {
            try
            {
                ToLua.CheckArgsCount(state, 2);
                var id = (int)LuaDLL.luaL_checknumber(state, 1);
                var view = (GameObject)ToLua.CheckObject<GameObject>(state, 2);
                AddressableResources.Bind(id, view);
                return 0;
            }
            catch (Exception exception)
            {
                return LuaDLL.toluaL_exception(state, exception);
            }
        }

        [MonoPInvokeCallback(typeof(LuaCSFunction))]
        private static int Release(IntPtr state)
        {
            try
            {
                ToLua.CheckArgsCount(state, 1);
                AddressableResources.Release((int)LuaDLL.luaL_checknumber(state, 1));
                return 0;
            }
            catch (Exception exception)
            {
                return LuaDLL.toluaL_exception(state, exception);
            }
        }
    }
}
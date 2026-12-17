using UnityEngine;
using System.Collections;
using LuaInterface;
using System;
using DG.Tweening;
using System.IO;

namespace LuaFramework {
    public class LuaManager : Manager {
        private LuaState lua;
        private LuaLoader loader;
        private LuaLooper loop = null;

        public static LuaState _lua;
        // Use this for initialization
        void Awake() {
        }

        public void InitStart() {



            loader = new LuaLoader();
            lua = new LuaState();
            _lua = lua;
            this.OpenLibs();
            lua.LuaSetTop(0);

            LuaBinder.Bind(lua);
            AddressableResourcesLuaBinding.Register(lua);
            RuntimeAssetsLuaBinding.Register(lua);
            AsyncSpineLuaBinding.Register(lua);
            AsyncSpriteLuaBinding.Register(lua);
            AsyncEffectLuaBinding.Register(lua);
            DelegateFactory.Init();
            LuaCoroutine.Register(lua, this);


            InitLuaPath();
            InitLuaBundle();
            this.lua.Start();    //启动LUAVM
            this.StartMain();
            this.StartLooper();
        }

        void StartLooper() {
            loop = gameObject.AddComponent<LuaLooper>();
            loop.luaState = lua;
        }

        //cjson 比较特殊，只new了一个table，没有注册库，这里注册一下
        protected void OpenCJson() {
            lua.LuaGetField(LuaIndexes.LUA_REGISTRYINDEX, "_LOADED");
            lua.OpenLibs(LuaDLL.luaopen_cjson);
            lua.LuaSetField(-2, "cjson");

            lua.OpenLibs(LuaDLL.luaopen_cjson_safe);
            lua.LuaSetField(-2, "cjson.safe");
        }

        void StartMain() {
            lua.DoFile("Main.lua");
            LuaFunction main = lua.GetFunction("Main");
            main.Call();
            main.Dispose();
            main = null;    
        }

        #region luaide 调试库添加
        //如果项目中没有luasocket 请打开
        [MonoPInvokeCallbackAttribute(typeof(LuaCSFunction))]
        static int LuaOpen_Socket_Core(IntPtr L)
        {
            return LuaDLL.luaopen_socket_core(L);
        }
        protected void OpenLuaSocket()
        {
            LuaConst.openLuaSocket = true;
            lua.BeginPreLoad();
            lua.RegFunction("socket.core", LuaOpen_Socket_Core);
            lua.EndPreLoad();
        }
        #endregion
        
        /// <summary>
        /// 初始化加载第三方库
        /// </summary>
        void OpenLibs() {
            lua.OpenLibs(LuaDLL.luaopen_pb);      
            //lua.OpenLibs(LuaDLL.luaopen_sproto_core);
            //lua.OpenLibs(LuaDLL.luaopen_protobuf_c);
            lua.OpenLibs(LuaDLL.luaopen_lpeg);
            //lua.OpenLibs(LuaDLL.luaopen_bit);
            if (Application.isEditor) {
                //lua.OpenLibs(LuaDLL.luaopen_snapshot);
            }

            //luaide socket 开启
            lua.OpenLibs(LuaDLL.luaopen_socket_core); 
            this.OpenLuaSocket();
            //end luaide

            this.OpenCJson();
        }

        /// <summary>
        /// 初始化Lua代码加载路径
        /// </summary>
        void InitLuaPath() {
#if UNITY_EDITOR
            lua.AddSearchPath(Application.dataPath+"/LuaFramework/Lua");
            lua.AddSearchPath(Application.dataPath+"/LuaFramework/ToLua/Lua");
#endif
        }

        /// <summary>
        /// 初始化LuaBundle
        /// </summary>
        void InitLuaBundle() {
            // Runtime/Lua is loaded before creating the VM.
        }

        public void DoFile(string filename) {
            lua.DoFile(filename);
        }

        public void DoString(string s)
        {
            lua.DoString(s);
        }

        // Update is called once per frame
        public object[] CallFunction(string funcName, params object[] args) {
            LuaFunction func = lua.GetFunction(funcName);
            if (func != null) {
                return func.LazyCall(args);
            }
            return null;
        }

        public void LuaGC() {
            lua.LuaGC(LuaGCOptions.LUA_GCCOLLECT);
        }

        public void Close() {
            AddressableResources.Shutdown();
            if (loop != null) loop.Destroy();
            loop = null;

            if (lua != null) lua.Dispose();
            lua = null;
            loader = null;
        }
    }
}
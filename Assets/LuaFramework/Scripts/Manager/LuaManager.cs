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
            if (!AppConst.LuaBundleMode && !AppConst.UpdateMode) {
                lua.AddSearchPath(AppConst.FrameworkRoot + "/Lua");
                lua.AddSearchPath(AppConst.FrameworkRoot + "/ToLua/Lua");
                return;
            }
#endif
            //if (AppConst.DebugMode) {
            //    string rootPath = AppConst.FrameworkRoot;
            //    lua.AddSearchPath(rootPath + "/Lua");
            //    lua.AddSearchPath(rootPath + "/ToLua/Lua");
            //} else {

                string dataPath = Util.DataPath;  //数据目录

				//Debug.LogError(dataPath);
                if (!Directory.Exists(dataPath))
                {
                    Directory.CreateDirectory(dataPath);
                }
                lua.AddSearchPath(dataPath + "lua");
                //lua.AddSearchPath(Util.DataPath + "lua");
            //}
        }

        /// <summary>
        /// 初始化LuaBundle
        /// </summary>
        void InitLuaBundle() {
            if (loader.beZip)
            {
                Debug.Log("loader.beZip  load unity files");
                loader.AddBundle("lua/lua.unity3d");
                loader.AddBundle("lua/lua_math.unity3d");
                loader.AddBundle("lua/lua_system.unity3d");
                loader.AddBundle("lua/lua_system_reflection.unity3d");
                loader.AddBundle("lua/lua_unityengine.unity3d");
                loader.AddBundle("lua/lua_common.unity3d");
                loader.AddBundle("lua/lua_logic.unity3d");
                loader.AddBundle("lua/lua_view.unity3d");
                loader.AddBundle("lua/lua_controller.unity3d");
                loader.AddBundle("lua/lua_misc.unity3d");


                loader.AddBundle("lua/lua_controllerlayer.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_fetter.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_bag.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_cash.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_dorm.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_dressitem.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_email.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_friend.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_gacha.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_guide.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_heroitem.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_menutag.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_quest.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_team.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_twostagebox.unity3d");
				loader.AddBundle("lua/lua_controllerlayer_twostagebox_sortscreen.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_upgrade.unity3d");
                loader.AddBundle("lua/lua_controllerlayer_userinfo.unity3d");

				loader.AddBundle("lua/lua_entity.unity3d");

                loader.AddBundle("lua/lua_scenes.unity3d");
				loader.AddBundle("lua/lua_scenes_battlescene.unity3d");
				loader.AddBundle("lua/lua_scenes_battlescene_battlesceneview.unity3d");
				loader.AddBundle("lua/lua_scenes_battlescene_battlesceneview_skills.unity3d");

				loader.AddBundle("lua/lua_others.unity3d");
                loader.AddBundle("lua/lua_utils.unity3d");
                loader.AddBundle("lua/lua_config_data.unity3d");
                loader.AddBundle("lua/lua_config.unity3d");



                loader.AddBundle("lua/lua_protobuf.unity3d");
                loader.AddBundle("lua/lua_3rd_cjson.unity3d");
                loader.AddBundle("lua/lua_3rd_luabitop.unity3d");
                loader.AddBundle("lua/lua_3rd_pbc.unity3d");
                loader.AddBundle("lua/lua_3rd_pblua.unity3d");
                loader.AddBundle("lua/lua_3rd_sproto.unity3d");
            }
            else {
                Debug.Log("loader.beZip not  load unity files");
            }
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
using UnityEngine;
using System;
using System.Collections;
using System.Collections.Generic;

namespace LuaFramework {
    public class AppConst {


#if UNITY_IOS
#if BILIBILI_IOS || BILIBILI_QA || BILIBILI || BiliBiliAndroid || BiliBiliIOSRelease || BiliBiliAndroidRelease || EN_IOS
			    public static bool IsHexie =  false;  //是否和谐
#else
			    public static bool IsHexie =  true;  //是否和谐
#endif

#else
#if CnAndroidRelease
            public static bool IsHexie =  true;  //是否和谐

#else
        public static bool IsHexie = false;  //是否和谐
	#endif
#endif



		public const bool DebugMode = false;  //调试模式-用于内部测试,true的时候加载ab包，false的时候不加载

        /// <summary>
        /// 如果想删掉框架自带的例子，那这个例子模式必须要
        /// 关闭，否则会出现一些错误。
        /// </summary>
        public const bool ExampleMode = true;                       //例子模式 

        /// <summary>
        /// 如果开启更新模式，前提必须启动框架自带服务器端。
        /// 否则就需要自己将StreamingAssets里面的所有内容
        /// 复制到自己的Webserver上面，并修改下面的WebUrl。
        /// </summary>
#if UNITY_EDITOR
        public const bool UpdateMode = false;                       //更新模式-默认关闭 
#else
        public const bool UpdateMode = true;                       //更新模式-默认关闭 
#endif

        public const bool LuaByteMode = false;                        //Lua字节码模式-默认关闭 
#if UNITY_EDITOR
        public static bool LuaBundleMode = false;                          //Lua代码AssetBundle模式
#else
        public static bool LuaBundleMode = false;                          //Lua代码AssetBundle模式
		//public static bool LuaBundleMode = true;
#endif


		public const int TimerInterval = 1;
        public const int GameFrameRate = 60;                        //游戏帧频

        public const string AppName = "LuaFramework";               //应用程序名称 
        public const string LuaTempDir = "Lua/";                    //临时目录
        public const string AppPrefix = AppName + "_";              //应用程序前缀
        public const string ExtName = ".unity3d";                   //素材扩展名
        public const string AssetDir = "StreamingAssets";           //素材目录 



#if UNITY_EDITOR
        public const string UPDATE_URL = "http://192.168.2.99:22111/version";//控制是否更新 以及最新的地址 用于审核 ， 以及更新
#else
        //正式
		//public const string UPDATE_URL = "http://122.152.200.14:22111/version";//控制是否更新 以及最新的地址 用于审核 ， 以及更新 
		//开发服
		public const string UPDATE_URL = "http://118.25.78.137:22111/version";//控制是否更新 以及最新的地址 用于审核 ， 以及更新 
#endif




        //内网下载public static string WebUrl = "http://192.168.2.25:6005";      //默认更新地址 会随着 CFG_URL 的配置改变 避免cdn 缓存
        public static string WebUrl = "http://47.245.28.252:90";      //默认更新地址 会随着 CFG_URL 的配置改变 避免cdn 缓存

        public static string WebURLBack = "http://47.245.28.252:90"; //备用线路

        public static string Channel = "dev";



		public static string UserId = string.Empty;                 //用户ID
        public static int SocketPort = 0;                           //Socket服务器端口
        public static string SocketAddress = string.Empty;          //Socket服务器地址

        public static string FrameworkRoot {
            get {
                return Application.dataPath + "/" + AppName;
            }
        }

        public static bool IsSpecial {
            get {
#if UNITY_IOS
                return false;
#else
                return false;

#endif


            }
        }
    }
}
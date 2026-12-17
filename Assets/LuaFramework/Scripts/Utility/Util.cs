using UnityEngine; 
using System;
using System.IO;
using System.Text;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using LuaInterface;
using LuaFramework;
using BestHTTP;
using BestHTTP.WebSocket;
using BestHTTP.WebSocket.Frames;
using CS;
using HedgehogTeam.EasyTouch;
using LG;
using UnityEngine.Events;
using UnityEngine.UI;
using Unity.IO.Compression;
using DG.Tweening;
using com.adjust.sdk;
using ICSharpCode.SharpZipLib.Zip;
using Enjoy.SDK;
#if UNITY_EDITOR
using UnityEditor;
#endif

namespace LuaFramework {
    public class Util {
        private static List<string> luaPaths = new List<string>();

        public static bool isMainRoteError = false;//主线路是否异常

        private static List<LuaFunction> luafunctionlist = new List<LuaFunction>();

        public static bool LockUI;
        public static int lockUINum;
        public static int LockUINum {
            get {
                //Debug.LogWarning("get lockui num");
                return lockUINum;
            }
            set {
                //Debug.LogWarning("set lockui num" + value);
                lockUINum = value;
            }
        }


		public static string GetChannel()
        {
#if DEV
	        AppConst.Channel = "dev";
#elif JP
			AppConst.Channel = "jp";
#elif JP_IOS
			AppConst.Channel = "jp_ios";
#elif CJ
			AppConst.Channel = "cj";
#elif SW
			AppConst.Channel = "sw";
#elif LOCAL_TEST
			AppConst.Channel = "SC";
#elif IOS_TEST
			AppConst.Channel = "ios_test";
#elif BILIBILI
            AppConst.Channel = "BiliBili";
#elif BILIBILI_IOS
            AppConst.Channel = "BiliBili_ios";
#elif BiliBiliAndroid
			AppConst.Channel = "BiliBili_android";
#elif BiliBiliIOSRelease
			AppConst.Channel = "BiliBiliIOSRelease";
#elif BiliBiliAndroidRelease
            AppConst.Channel = "BiliBiliAndroidRelease";
#elif BiliBiliOnestore
            AppConst.Channel = "BiliBiliOnestore";
#elif BILIBILI_QA
            AppConst.Channel = "BiliBiliQA";
#elif QH360
            AppConst.Channel = "qh360";
#elif CnIOSRelease
			AppConst.Channel = "CnIOSRelease";
#elif CnAndroidRelease
			AppConst.Channel = "CnAndroidRelease";
#elif EN 
            AppConst.Channel = "EN";
#elif EN_IOS
            AppConst.Channel = "EN_IOS";
#endif
            return AppConst.Channel;
		}



        public static bool IsBiliBiliChannel()
        {
            bool isBiliChannel = false;
#if BILIBILI || BiliBiliAndroid || BILIBILI_IOS || BILIBILI_QA || BILIBILI_QA || BiliBiliIOSRelease || BiliBiliAndroidRelease || BiliBiliOnestore
            isBiliChannel = true; 
#endif
            return isBiliChannel;
        }


            public static string GetWebUrl()
        {
            if (isMainRoteError) {//主线路异常
                return GetBackURL();//返回备用线路
            }
            //读meta属性
            string meta_url = NativeCenter.Instance.ReadMeta("WEB_URL");
            if (!meta_url.Equals(""))
            {
                return meta_url;
            }
#if LOCAL_TEST
            return "http://192.168.2.25:6005";
#elif BILIBILI || BiliBiliAndroid || BILIBILI_IOS || BILIBILI_QA || BILIBILI_QA || BiliBiliIOSRelease || BiliBiliAndroidRelease || BiliBiliOnestore
            //return "http://192.168.2.25:6005";
            return "http://l3-prod-bgapi-jlzj.bilibiligame.kr";
#elif QH360
            return "http://47.245.28.252:90";
#elif CnIOSRelease || CnAndroidRelease
            return "http://tgjy.jiayigames.com:81";
            //return "http://192.168.2.25:6005";
#elif JP || JP_IOS
            return "http://bg2.borderreign.com:90";
            //return "http://192.168.2.25:6005";
#elif EN || EN_IOS
            return "http://43.128.7.162:81";
#else
            return AppConst.WebUrl;
#endif
        }

        //备用线路
        public static string GetBackURL()
        {
            //读meta属性
            string meta_url = NativeCenter.Instance.ReadMeta("BACK_URL");
            if (!meta_url.Equals("")) {
                return meta_url;
            }

#if LOCAL_TEST
            return "http://192.168.2.25:6005";
#elif BILIBILI || BiliBiliAndroid || BILIBILI_IOS || BILIBILI_QA || BILIBILI_QA || BiliBiliIOSRelease || BiliBiliAndroidRelease || BiliBiliOnestore
            return "http://l13-prod-bgapi-jlzj.bilibiligame.krr";
#elif QH360
            return "http://47.245.28.252:90";
#elif CnIOSRelease || CnAndroidRelease
            return "http://tgjy.jiayigames.com:81";
#elif JP || JP_IOS
            return "http://bg2.borderreign.com:90";
#elif EN || EN_IOS
            return "http://43.128.7.162:81";
#else
            return AppConst.WebUrl;
#endif
        }



        public static int Int(object o) {
            return Convert.ToInt32(o);
        }

        public static Text VerticalWrapMode(Text tex,int Type){
            if(Type==1){   
              tex.verticalOverflow = UnityEngine.VerticalWrapMode.Overflow;
             return tex;
            }
            if(Type==0){   
              tex.verticalOverflow = UnityEngine.VerticalWrapMode.Truncate;
              return tex;
            }
            return tex;
        }


        public static Vector2 GetScreenPosToCanvasPos(RectTransform rect, Vector2 screenPos)
        {
	        Vector2 outPos = Vector2.zero;
	        RectTransformUtility.ScreenPointToLocalPointInRectangle(rect, screenPos, null, out outPos);
			return outPos;
        }

		public static float Float(object o) {
            return (float)Math.Round(Convert.ToSingle(o), 2);
        }

        public static long Long(object o) {
            return Convert.ToInt64(o);
        }

        public static int Random(int min, int max) {
            return UnityEngine.Random.Range(min, max);
        }

        public static float Random(float min, float max) {
            return UnityEngine.Random.Range(min, max);
        }

        public static void RunUnityAction(UnityAction UA)
        {
            UA.Invoke();
        }

        public static void SetMonoState(Behaviour mono,bool isEnable) {
            mono.enabled = isEnable;
        }

        public static string Uid(string uid) {
            int position = uid.LastIndexOf('_');
            return uid.Remove(0, position + 1);
        }

        public static long GetTime() {
            TimeSpan ts = new TimeSpan(DateTime.UtcNow.Ticks - new DateTime(1970, 1, 1, 0, 0, 0).Ticks);
            return (long)ts.TotalMilliseconds;
        }


        /// <summary>
        /// 搜索子物体组件-GameObject版
        /// </summary>
        public static T Get<T>(GameObject go, string subnode) where T : Component {
            if (go != null) {
                Transform sub = go.transform.Find(subnode);
                if (sub != null) return sub.GetComponent<T>();
            }
            return null;
        }

        /// <summary>
        /// 搜索子物体组件-Transform版
        /// </summary>
        public static T Get<T>(Transform go, string subnode) where T : Component {
            if (go != null) {
                Transform sub = go.Find(subnode);
                if (sub != null) return sub.GetComponent<T>();
            }
            return null;
        }

        /// <summary>
        /// 搜索子物体组件-Component版
        /// </summary>
        public static T Get<T>(Component go, string subnode) where T : Component {
            return go.transform.Find(subnode).GetComponent<T>();
        }

        /// <summary>
        /// 添加组件
        /// </summary>
        public static T Add<T>(GameObject go) where T : Component {
            if (go != null) {
                T[] ts = go.GetComponents<T>();
                for (int i = 0; i < ts.Length; i++) {
                    if (ts[i] != null) GameObject.Destroy(ts[i]);
                }
                return go.gameObject.AddComponent<T>();
            }
            return null;
        }

        /// <summary>
        /// 添加组件
        /// </summary>
        public static T Add<T>(Transform go) where T : Component {
            return Add<T>(go.gameObject);
        }

        /// <summary>
        /// 查找子对象
        /// </summary>
        public static GameObject Child(GameObject go, string subnode) {
            return Child(go.transform, subnode);
        }

        /// <summary>
        /// 查找子对象
        /// </summary>
        public static GameObject Child(Transform go, string subnode) {
            Transform tran = go.Find(subnode);
            if (tran == null) return null;
            return tran.gameObject;
        }

        /// <summary>
        /// 取平级对象
        /// </summary>
        public static GameObject Peer(GameObject go, string subnode) {
            return Peer(go.transform, subnode);
        }

        /// <summary>
        /// 取平级对象
        /// </summary>
        public static GameObject Peer(Transform go, string subnode) {
            Transform tran = go.parent.Find(subnode);
            if (tran == null) return null;
            return tran.gameObject;
        }

        /// <summary>
        /// 计算字符串的MD5值
        /// </summary>
        public static string md5(string source) {
            MD5CryptoServiceProvider md5 = new MD5CryptoServiceProvider();
            byte[] data = System.Text.Encoding.UTF8.GetBytes(source);
            byte[] md5Data = md5.ComputeHash(data, 0, data.Length);
            md5.Clear();

            string destString = "";
            for (int i = 0; i < md5Data.Length; i++) {
                destString += System.Convert.ToString(md5Data[i], 16).PadLeft(2, '0');
            }
            destString = destString.PadLeft(32, '0');
            return destString;
        }

        /// <summary>
        /// 计算文件的MD5值
        /// </summary>
        public static string md5file(string file) {
            try {
                FileStream fs = new FileStream(file, FileMode.Open);
                System.Security.Cryptography.MD5 md5 = new System.Security.Cryptography.MD5CryptoServiceProvider();
                byte[] retVal = md5.ComputeHash(fs);
                fs.Close();

                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < retVal.Length; i++) {
                    sb.Append(retVal[i].ToString("x2"));
                }
                return sb.ToString();
            } catch (Exception ex) {
                throw new Exception("md5file() fail, error:" + ex.Message);
            }
        }

        /// <summary>
        /// 清除所有子节点
        /// </summary>
        public static void ClearChild(Transform go) {
            if (go == null) return;
            for (int i = go.childCount - 1; i >= 0; i--) {
                GameObject.Destroy(go.GetChild(i).gameObject);
            }
        }

        /// <summary>
        /// 清理内存
        /// </summary>
        public static void ClearMemory()
        {
            GC.Collect(); Resources.UnloadUnusedAssets();
            LuaManager mgr = AppFacade.Instance.GetManager<LuaManager>(ManagerName.Lua);
            if (mgr != null) mgr.LuaGC();
        }
       
        /// <summary>
        /// 取得数据存放目录
        /// </summary>
        public static string DataPath {
            get {

				string game = AppConst.AppName.ToLower();
                if (Application.isMobilePlatform) {
                    return Application.persistentDataPath + "/" + game + "/";
                }
                if (AppConst.DebugMode) {
                    return Application.dataPath + "/" + AppConst.AssetDir + "/";
                }
                if (Application.platform == RuntimePlatform.OSXEditor) {
                    int i = Application.dataPath.LastIndexOf('/');
                    return Application.dataPath.Substring(0, i + 1) + game + "/";
                }
                return "c:/" + game + "/";
            }
        }

        /// <summary>
        /// 取得数据存放目录
        /// </summary>
        public static string DataPath2
        {
	        get
	        {

		        string game = AppConst.AppName.ToLower();
				return Application.persistentDataPath + "/" + game + "/";
			}
        }

		public static string GetRunningPlatform() {

            if (Application.platform == RuntimePlatform.Android)
            {
                return "Android";
            }
            else if (Application.platform == RuntimePlatform.IPhonePlayer) {
                return "IOS";
            }

            return "Editor";
        }

        public static string DebugLuaPath()
        {
#if UNITY_EDITOR
            return  System.Environment.CurrentDirectory.Replace("\\", "/") + "/Assets/LuaFramework/";
#else
            return "";
#endif

        }

        public static string GetRelativePath() {
            if (Application.isEditor)
                return "file://" + System.Environment.CurrentDirectory.Replace("\\", "/") + "/Assets/" + AppConst.AssetDir + "/";
            else if (Application.isMobilePlatform || Application.isConsolePlatform)
                return "file:///" + DataPath;
            else // For standalone player.
                return "file://" + Application.streamingAssetsPath + "/";
        }

        /// <summary>
        /// 取得行文本
        /// </summary>
        public static string GetFileText(string path) {
#if UNITY_EDITOR
            if(!Application.isPlaying)return File.ReadAllText(path);
#endif
            var data=RuntimeAssets.ReadLua(path);if(data!=null)return System.Text.Encoding.UTF8.GetString(data);
            string value;if(RuntimeTextFiles.TryGetCached(path,out value))return value;
            string address;if(RuntimeAssets.TryResolve(path,out address))return RuntimeAssets.GetCached<TextAsset>(address).text;
            throw new InvalidOperationException("Preload text asynchronously with FileUtil.LoadFile before reading its cached value: "+path);
        }

        /// <summary>
        /// 取得行文本
        /// </summary>
        public static Rect GetRect(float x,float y,float w,float h)
        {
	        return new Rect(x,y,w,h);
        }

		/// <summary>
		/// 网络可用
		/// </summary>
		public static bool NetAvailable {
            get {
                return Application.internetReachability != NetworkReachability.NotReachable;
            }
        }

        /// <summary>
        /// 是否是无线
        /// </summary>
        public static bool IsWifi {
            get {
                return Application.internetReachability == NetworkReachability.ReachableViaLocalAreaNetwork;
            }
        }

        /// <summary>
        /// 应用程序内容路径
        /// </summary>
        public static string AppContentPath() {
            string path = string.Empty;
            switch (Application.platform) {
                case RuntimePlatform.Android:
                    path = "jar:file://" + Application.dataPath + "!/assets/";
                break;
                case RuntimePlatform.IPhonePlayer:
                    path = Application.dataPath + "/Raw/";
                break;
                default:
                    path = Application.dataPath + "/" + AppConst.AssetDir + "/";
                break;
            }
            return path;
        }

        public static void Log(string str)
        {
            Debug.Log(str);
        }

        public static void LogWarning(string str) {
            Debug.LogWarning(str);
        }

        public static void LogError(string str) {
            Debug.LogError(str);
        }

        /// <summary>
        /// 防止初学者不按步骤来操作
        /// </summary>
        /// <returns></returns>
        public static int CheckRuntimeFile() {
            if (!Application.isEditor) return 0;
            if (AppConst.LuaBundleMode || AppConst.UpdateMode)
            {
                string streamDir = Application.dataPath + "/StreamingAssets/";
                if (!Directory.Exists(streamDir)) {
                    return -1;
                } else {
                    string[] files = Directory.GetFiles(streamDir);
                    if (files.Length == 0) return -1;

                    if (!File.Exists(streamDir + "files.txt")) {
                        return -1;
                    }
                }
            }
            string sourceDir = AppConst.FrameworkRoot + "/ToLua/Source/Generate/";
            if (!Directory.Exists(sourceDir)) {
                return -2;
            } else {
                string[] files = Directory.GetFiles(sourceDir);
                if (files.Length == 0) return -2;
            }
            return 0;
        }

        /// <summary>
        /// 执行Lua方法
        /// </summary>
        public static object[] CallMethod(string module, string func, params object[] args) {
            LuaManager luaMgr = AppFacade.Instance.GetManager<LuaManager>(ManagerName.Lua);
            if (luaMgr == null) return null;
            return luaMgr.CallFunction(module + "." + func, args);
        }

                /// <summary>
        /// 检查运行环境
        /// </summary>
        public static bool CheckEnvironment() {
#if UNITY_EDITOR
            int resultId = Util.CheckRuntimeFile();
            if (resultId == -1) {
                Debug.LogError("没有找到框架所需要的资源，单击Game菜单下Build xxx Resource生成！！");
                EditorApplication.isPlaying = false;
                return false;
            } else if (resultId == -2) {
                Debug.LogError("没有找到Wrap脚本缓存，单击Lua菜单下Gen Lua Wrap Files生成脚本！！");
                EditorApplication.isPlaying = false;
                return false;
            }
            if (Application.loadedLevelName == "Test" && !AppConst.DebugMode) {
                Debug.LogError("测试场景，必须打开调试模式，AppConst.DebugMode = true！！");
                EditorApplication.isPlaying = false;
                return false;
            }
#endif
            return true;
        }

		public static OnWebSocketClosedDelegate ToWSCloseDelegate(LuaFunction _luafunc)
		{

            //_luafunc.AddRef();
            OnWebSocketClosedDelegate del = (WebSocket webSocket, ushort code, string message) => {
                try
                {
                    _luafunc.Call(webSocket, code, message);
                }
                catch (Exception e)
                {
                }

            };

            return del;

        }
		public static OnWebSocketMessageDelegate ToWSMessageDelegate(LuaFunction _luafunc)
		{
            //_luafunc.AddRef();
            return (WebSocket webSocket, string message) => {
				_luafunc.Call(webSocket, message);

            };
		}
		public static OnWebSocketBinaryDelegate ToWSBinaryDelegate(LuaFunction _luafunc)
		{
            //_luafunc.AddRef();
            return (WebSocket webSocket, byte[] data) => {
				_luafunc.Call(webSocket, data);
			};
		}
		public static OnWebSocketErrorDelegate ToWSErrorDelegate(LuaFunction _luafunc)
		{
            //_luafunc.AddRef();
            return (WebSocket webSocket, Exception ex) => {
				try
				{
					_luafunc.Call(webSocket, ex);
				}
				catch (Exception e)
				{

				}

			};
		}
		public static OnWebSocketErrorDescriptionDelegate ToWSErrorDescription(LuaFunction _luafunc)
		{
            //_luafunc.AddRef();
            return (WebSocket webSocket, string reason) => {
				_luafunc.Call(webSocket, reason);
			};
		}
		public static OnWebSocketIncompleteFrameDelegate ToWSIncompleteFrameDelegate(LuaFunction _luafunc)
		{
            //_luafunc.AddRef();
            return (WebSocket webSocket, WebSocketFrameReader frame) => {
				_luafunc.Call(webSocket, frame);
			};
		}
		public static OnWebSocketOpenDelegate ToWSOpenDelegate(LuaFunction _luafunc)
		{
            /*WebSocket _ws = null;
            _ws.OnMessage
             public OnWebSocketOpenDelegate OnOpen;
            public OnWebSocketMessageDelegate OnMessage;
            public OnWebSocketBinaryDelegate OnBinary;
            public OnWebSocketClosedDelegate OnClosed;
            public OnWebSocketErrorDelegate OnError;
            public OnWebSocketErrorDescriptionDelegate OnErrorDesc;
            public OnWebSocketIncompleteFrameDelegate OnIncompleteFrame;*/
            //_luafunc.AddRef();
            return (WebSocket webSocket) => {
                try
                {
                    _luafunc.Call(webSocket);
                }
                catch (Exception e) {
                }
				
			};
		}

		public static Uri StringToURI(string url)
		{
			return new Uri(url);
		}




		//table 转 dic
		public static Dictionary<string, string> TableToDic(LuaTable _ltable)
        {
            return _ltable.ToDictTable<string, string>().ToDictionary();
        }

        public static string ByteToString(byte[] byteArray ) {
            return System.Text.Encoding.Default.GetString(byteArray);
        }


        public static void CreateHttpDelegate( string _url ,  LuaTable _posts  , LuaTable headers ,  LuaFunction _luafunc , byte[] body = null ) {

            //_luafunc.AddRef();
            var req = new HTTPRequest(new Uri(string.Format("{0}/", _url)) , HTTPMethods.Post , (reqorg, resp) =>
            {
                // Debug.Log("resp.Data.Length:" + resp.Data.Length);
                _luafunc.Call<HTTPRequest, HTTPResponse>(reqorg, resp);
                _luafunc.Dispose();
            });
            if (headers != null)
            {
                Dictionary<string, string> _dicheaders = TableToDic(headers);
                foreach (var kv in _dicheaders)
                {
                    req.AddHeader(kv.Key, kv.Value);
                }
            }
            if (_posts != null)
            {
                Dictionary<string, string> _dicposts = TableToDic(_posts);
                foreach (var kv in _dicposts)
                {
                    req.AddField(kv.Key, kv.Value);
                }
            }
            req.RawData = body;
            req.Send();

        }

        public static string MPackKeyToString(MPack mp , string key) {

            return mp[key][key].To<string>();
        }


        public static Transform FindChild(Transform trans, string goName)
        {
            Transform child = trans.Find(goName);
            if (child != null)
                return child;
            
            Transform go = null;
            for (int i = 0; i < trans.childCount; i++)
            {
                child = trans.GetChild(i);
                go = FindChild(child, goName);
                if (go != null)
                    return go;
            }
            return null;
        }

        public static bool CopyText(String tex)
        {
#if UNITY_EDITOR
		    GUIUtility.systemCopyBuffer = tex;
#else
			//GHome.GetInstance().CopyTextToClipboard(tex);
#endif
			return true;
        }

        //修复 shader bug 
        public static void FixABSpineShaderBug(GameObject obj) {
            List<Material> listMat = new List<Material>();

            listMat.Clear();


            Renderer[] rends = obj.GetComponentsInChildren<Renderer>();

            if (null != rends)

            {

                foreach (Renderer item in rends)

                {

                    Material[] materialsArr = item.sharedMaterials;

                    foreach (Material m in materialsArr)

                        listMat.Add(m);

                }

            }
            for (int i = 0; i < listMat.Count; i++)

            {

                Material m = listMat[i];

                if (null == m)

                    continue;

                var shaderName = m.shader.name;

                var newShader = Shader.Find(shaderName);

                if (newShader != null)

                    m.shader = newShader;

            }

        }

        public static UnityEngine.Object CreatePrefabWithEditorEnv(string filepath ) {
            GameObject template;
            if(AsyncSpineCatalog.TryGetTemplate(filepath,out template))return template;
            return RuntimeResourceCache.Load<UnityEngine.Object>(filepath);
        }

        public static Color RedColor()
        {
            return Color.red;
        }

        public static Color WhiteColor()
        {
            return Color.white;
        }


        public static Color BlackColor()
        {
            return Color.black;
        }

        public static Color BlueColor()
        {
            return Color.blue;
        }

        public static Color YellowColor()
        {
            return Color.yellow;
        }
        public static Color LightBlueColor()
        {
            return Color.green;
        }

        public static Color32 GetColor32(int r , int g , int b , int a) {
            return new Color32((byte)r, (byte)g, (byte)b, (byte)a);
        }

        public static void SetColor(Image img, Color c)
        {
            img.color = c;
        }

        

	    public static DG.Tweening.TweenCallback ToTweenCallback(LuaFunction _luafunc)
	    {
            luafunctionlist.Add(_luafunc);
            //_luafunc.AddRef();
            DG.Tweening.TweenCallback tc = () => {
                try
                {
                    _luafunc.Call();
                }
                catch (Exception _e)
                {

                }
            };
            
            return tc;

        }

        public static void RegisterSliderChangeFunc(Slider slider, UnityEngine.Events.UnityAction<float> func)
        {
            slider.onValueChanged.AddListener(func);
        }

        public static UnityEngine.Events.UnityAction<float> ToSliderChangeCallBack(LuaFunction _luafunc)
        {
            //_luafunc.AddRef();
            luafunctionlist.Add(_luafunc);
            return (float v) => {
                _luafunc.Call(v);
            };
        }

        public static UnityEngine.Events.UnityAction ToUnityAction(LuaFunction _luafunc) {

            //_luafunc.AddRef();
            luafunctionlist.Add(_luafunc);
            return () => {
                _luafunc.Call();
            };
        }



        public static void AddInputFieldEndEditHandler(GameObject go, LuaFunction luafunc)
        {
            if (go == null || luafunc == null) return;
            //luafunc.AddRef();
            InputField input = go.GetComponent<InputField>();

            if (input == null) {
                Debug.LogError(go.name + "找不到InputField组件");
                return;
            }

            go.GetComponent<InputField>().onEndEdit.AddListener(
                delegate (string text) {
                    luafunc.Call(text);
                }
            );
        }

	    public static EasyTouch.DragStartHandler EasyTouchDragStartCallback(LuaFunction _luafunc)
        {
            luafunctionlist.Add(_luafunc);
            //_luafunc.AddRef();
            return (Gesture g) => {
			    _luafunc.Call(g);
		    };
	    }
	    public static EasyTouch.DragHandler EasyTouchDragCallback(LuaFunction _luafunc)
        {
            luafunctionlist.Add(_luafunc);
            //_luafunc.AddRef();
            return (Gesture g) => {
			    _luafunc.Call(g);
		    };
	    }
		public static EasyTouch.DragEndHandler EasyTouchDragEndCallback(LuaFunction _luafunc)
        {
            luafunctionlist.Add(_luafunc);
            //_luafunc.AddRef();
            return (Gesture g) => {
			    _luafunc.Call(g);
		    };
	    }
	    public static EasyTouch.TouchDownHandler EasyTouchTouchDownCallback(LuaFunction _luafunc)
        {
            luafunctionlist.Add(_luafunc);
            //_luafunc.AddRef();
            return (Gesture g) => {
			    _luafunc.Call(g);
		    };
	    }
	    public static EasyTouch.TouchStartHandler EasyTouchTouchStartCallback(LuaFunction _luafunc)
        {
            luafunctionlist.Add(_luafunc);
            //_luafunc.AddRef();
            return (Gesture g) => {
			    _luafunc.Call(g);
		    };
	    }
	    public static EasyTouch.TouchUpHandler EasyTouchTouchUpCallback(LuaFunction _luafunc)
        {
            luafunctionlist.Add(_luafunc);
            //_luafunc.AddRef();
            return (Gesture g) => {
			    _luafunc.Call(g);
		    };
        }

        public static Action<AdjustEventSuccess> LuaFunctionToAdjustEventSuccess(LuaFunction _luafunc)
        {
            //_luafunc.AddRef();
            return (AdjustEventSuccess evt) =>
            {
                _luafunc.Call(evt);
            };
        }

        public static Action<AdjustEventFailure> LuaFunctionToAdjustEventFailure(LuaFunction _luafunc)
        {
            //_luafunc.AddRef();
            return (AdjustEventFailure evt) =>
            {
                _luafunc.Call(evt);
            };
        }

        public static Action<AdjustSessionSuccess> LuaFunctionToAdjustSessionSuccess(LuaFunction _luafunc)
        {
            _luafunc.AddRef();
            return (AdjustSessionSuccess evt) =>
            {
                _luafunc.Call(evt);
            };
        }

        public static Action<AdjustSessionFailure> LuaFunctionToAdjustSessionFailure(LuaFunction _luafunc)
        {
            _luafunc.AddRef();
            return (AdjustSessionFailure evt) =>
            {
                _luafunc.Call(evt);
            };
        }

        public static Action<string> LuaFunctionToDeferredDeeplinkCallback(LuaFunction _luafunc)
        {
           // _luafunc.AddRef();
            return (string evt) =>
            {
                _luafunc.Call(evt);
            };
        }

        public static Action<AdjustAttribution> LuaFunctionToAttributionChangedDelegate(LuaFunction _luafunc)
        {
           // _luafunc.AddRef();
            return (AdjustAttribution evt) =>
            {
                _luafunc.Call(evt);
            };
        }

        public static EnjoyLoginCallback LuaFunctionToEnjoyLoginCallback(LuaFunction _luafunc) {


            EnjoyLoginCallback mLoginCallback = new EnjoyLoginCallback();
            mLoginCallback.OnLoginSuccess += (object sender, EventArgsString e) => {
                _luafunc.Call(0, e.value);
            };

            mLoginCallback.OnLoginFailed += (object sender, EnjoyError e) => {
                _luafunc.Call(  e.errorCode , e.errorMsg);
            };

            return mLoginCallback;
        }


        public static BuyProductCallback LuaFunctionToEnjoyBuyProductCallback(LuaFunction _luafunc)
        {
            BuyProductCallback buyProductCallback = new BuyProductCallback();
            buyProductCallback.OnBuySuccess += (object sender, EventArgsString e) => {
                _luafunc.Call(0, e.value);
            };

            buyProductCallback.OnBuyFailed += (object sender, EnjoyError e) => {
                //购买失败时回调
                //print("errorCode:" + e.errorCode + ",ErrorMsg:" + e.errorMsg);
                _luafunc.Call(e.errorCode, e.errorMsg);
            };

            buyProductCallback.OnUserCanceled += (sender, e) => {
                //用户取消支付时回调
                //print("user canceled -------");
                _luafunc.Call(2000, "Canceld");
            };


            return buyProductCallback;
        }

        public static void FixAnimationFrame(Animator anim) {
            anim.enabled = false;
            anim.Update(0f);
            DOTween.Sequence().AppendInterval(0).AppendCallback(() => {
                anim.enabled = true;
            }).Play();
        }



        //垃圾回收
        public static void GCCollect() {

            DisposeAllLuafun();

            System.GC.Collect();
            
            //Application.LowMemoryCallback = ()=> { };
        }





		public static Spine.AnimationState.TrackEntryDelegate  ToSpineEntryDelegate(LuaFunction _luafunc) {
           // _luafunc.AddRef();
            return (Spine.TrackEntry trackEntry) =>
            {
                _luafunc.Call(trackEntry);
            };
        }
        public static string DecompressStr(string compressed)
        {
            byte[] compressedBytes = Encoding.ASCII.GetBytes(compressed);
            MemoryStream mem = new MemoryStream();
            mem.Write(new byte[] { 0x1f, 0x8b, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00 }, 0, 8);
            mem.Write(compressedBytes, 0, compressedBytes.Length);

            mem.Position = 0;


            //MemoryStream mem = new MemoryStream(compressedBytes);

            GZipStream gzip = new GZipStream(mem, CompressionMode.Decompress);
            StreamReader reader = new StreamReader(gzip);
            return reader.ReadToEnd();
        }

        public static string Decompress(byte[] zippedData)
        {
            
            MemoryStream ms = new MemoryStream(zippedData);
            GZipStream compressedzipStream = new GZipStream(ms, CompressionMode.Decompress);
            MemoryStream outBuffer = new MemoryStream();
            byte[] block = new byte[1024];
            while (true)
            {
                int bytesRead = compressedzipStream.Read(block, 0, block.Length);
                if (bytesRead <= 0)
                    break;
                else
                    outBuffer.Write(block, 0, bytesRead);
            }

            compressedzipStream.Close();
            return System.Text.Encoding.Default.GetString(outBuffer.ToArray());
        }



        public static void DisposeAllLuafun() {

            for (int i = 0; i < luafunctionlist.Count; i++) {
                luafunctionlist[i].Dispose();
            }
            luafunctionlist.Clear();
        }

    public static void CreateOrOPenFile(string path, string name, byte[]  info)
        {          //路径、文件名、写入内容
                   /*StreamWriter sw;
                   FileInfo fi = new FileInfo(path + "//" + name);
                   sw = fi.CreateText();        //直接重新写入，如果要在原文件后面追加内容，应用fi.AppendText()
                   sw.WriteLine(info);
                   sw.Close();
                   sw.Dispose();*/
#if UNITY_EDITOR
            FileStream fs2 = new FileStream(path+name, FileMode.Create, FileAccess.Write, FileShare.None);
            byte[] new_b = new byte[1024];
            const int rbuffer = 1024;
            //fs1.ReadByte(); //读取单个字节，返回-1表示读完  
            fs2.Write(info, 0, rbuffer); 
            fs2.Close();
#endif
        }


        public static void CreateOrOPenFileStr(string path, string name, string info)
        {
            //路径、文件名、写入内容
#if UNITY_EDITOR
            StreamWriter sw;
                FileInfo fi = new FileInfo(path + "//" + name);
                sw = fi.CreateText();        //直接重新写入，如果要在原文件后面追加内容，应用fi.AppendText()
                sw.WriteLine(info);
                sw.Close();
                sw.Dispose();
#endif

        }

        public static Vector3[] TableToArray(LuaTable LuaT)
        {

	        var luat = LuaT.ToArray();

	        List<Vector3> vv = new List<Vector3>();
	        for (int i = 0; i < luat.Length; i++)
	        {
		        Vector3 tt = (Vector3)luat[i];
		        vv.Add(tt);
	        }

	        return vv.ToArray();
        }

	}
    }
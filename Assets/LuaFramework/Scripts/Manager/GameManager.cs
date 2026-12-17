using UnityEngine;
using System;
using System.Collections;
using System.Collections.Generic;
using LuaInterface;
using System.Reflection;
using System.IO;
using System.IO.Compression;
using Ionic.Zip;
using LG;

using LitJson;
using System.Threading;
using UnityEngine.Events;
using BestHTTP;
using System.Net;
using UnityEngine.Networking;
using UnityEngine.SceneManagement;

namespace LuaFramework
{
	public class GameManager : Manager
    {
        Dictionary<string, string> org_file_dic;
        Dictionary<string, string> new_file_dic;
        List<string> update_list = null;
        private long update_list_size = 0;
        private object update_list_o = new object();

        private long total_obbsize = 0;
        private long current_total_obbsize = 0;
        private long show_total_obbsize = 0;
        bool isRestart = false;


        string thread_dataPath;
        Dictionary<string, string> thread_update_file_dic;
        int check_update_count = 0;

        protected static bool initialize = false;
		private List<string> downloadFiles = new List<string>();
        int downloadedcount = 0;
		private static GameManager _instance;
        private static bool finishDL;
        private static bool finishPms;
        bool needBreak;



        //清理数据
        public List<AsynDownloadMono> asyndownload_list = new List<AsynDownloadMono>();
        private bool isDownloadPause = false;
        private bool isDownloadStop = false;
        Coroutine running_cor;
        private bool isCleanning = false;
        private bool isDeleting = false;
        private float deleting_pct = 0;
        private float delet_filescount = 0;
        private float current_delet_filescount = 0;
        string thread_dir;
        //private List<>

        /// <summary>
        /// 初始化游戏管理器
        /// </summary>
        void Awake()
		{
            thread_dir = Util.DataPath;

            _instance = this;
			Init();
		}

		private GameObject go_android;
		private GameObject go_ios;

        public static GameManager GetInstance() {
            return _instance;
        }
		/// <summary>
		/// 初始化
		/// </summary>
		void Init()
		{
			DontDestroyOnLoad(gameObject);  //防止销毁自己

			go_android = GameObject.Find("Main/CVS/LogoController/Info_Android");
			go_ios = GameObject.Find("Main/CVS/LogoController/Info_Ios");
			go_android.SetActive(false);
			go_ios.SetActive(false);





            StartGame();

        }

		public void StartGame()
		{

			if (LuaFramework.Util.IsBiliBiliChannel())
			{
				int lawState = PlayerPrefs.GetInt("FirstOpen", 0);
				if (lawState == 0)
				{
					go_ios.SetActive(false);
					go_android.SetActive(false);
	#if UNITY_IOS
					go_ios.SetActive(true);
	#endif

	#if UNITY_ANDROID
					go_android.SetActive(true);
	#endif

	#if UNITY_EDITOR
					go_android.SetActive(true);
	#endif
					//第一次进游戏弹出条款



					go_android.transform.Find("confirm").GetComponent<JButton>().OnClick = OnGetClick;
					go_ios.transform.Find("confirm").GetComponent<JButton>().OnClick = OnGetClick;
				}
				else
				{
					CheckNativePermission();

	            }
			}
			else
			{
				StartCheckResource();
			}

		}

        public void CheckNativePermission() {

            if (NativeCenter.Instance.CheckStoragePermission())
            {
                StartCheckResource();
            }
            else {

                //设置代理
                NativeCenter.Instance._onpmssuccess = this.OnPermissionSuccess;
                NativeCenter.Instance.RequestStoragePermission();//要求权限
            }
            
        }

        public void OnPermissionSuccess() {
            NativeCenter.Instance._onpmssuccess = null;
            StartCheckResource();
        }

        public void StartCheckResource() {
            Debug.Log("StartCheckResource");
            CheckExtractResource(); //释放资源
            Screen.sleepTimeout = SleepTimeout.NeverSleep;
            Application.targetFrameRate = AppConst.GameFrameRate;
        }

		public void OnGetClick(GameObject go)
		{
			go_android.SetActive(false);
			go_ios.SetActive(false);
			PlayerPrefs.SetInt("FirstOpen", 1);

            /*
			CheckExtractResource(); //释放资源
			Screen.sleepTimeout = SleepTimeout.NeverSleep;
			Application.targetFrameRate = AppConst.GameFrameRate;*/
            CheckNativePermission();
            //StartCheckResource();
        }

		/// <summary>
		/// 释放资源
		/// </summary>
		public void CheckExtractResource()
		{
            DownloadBox.Insatnce.showRepair();

            isDownloadStop = false;
            isDownloadPause = false;
            running_cor = StartCoroutine(OnUpdateResource());

		}

		static void SetLebianFlag(bool bOpen)
		{
			try
			{
				AndroidJavaClass jc = new AndroidJavaClass("com.unity3d.player.UnityPlayer");
				AndroidJavaObject jo = jc.GetStatic<AndroidJavaObject>("currentActivity");
				AndroidJavaClass lebian = new AndroidJavaClass("com.excelliance.lbsdk.LebianSdk");
				if (lebian != null)
					lebian.CallStatic("setResExtracting", jo, bOpen);
			}
			catch (System.Exception e)
			{
			}
		}


        void OnPermissionForceSuccess() {
            if (NativeCenter.Instance.CheckStoragePermission()) {
                DBox.CloseB1UI();//关掉
                needBreak = true;
                finishPms = true;
            }
            
        }

        //暂停下载
        public void PauseDownload() {

            isDownloadPause = true;//设置暂停
            Debug.Log("PauseDownload");
            for (int i = 0; i < asyndownload_list.Count; i++) {
                asyndownload_list[i].Pause(true);
            }

        }

        public void ResumeDownload() {
            isDownloadPause = false;
            for (int i = 0; i < asyndownload_list.Count; i++)
            {
                asyndownload_list[i].Pause(false);
            }
        }

		//停止线下载
        public void StopAndCleanDownload()
        {

            Debug.Log("StopAndCleanDownload");
            //正在执行中， 不允许多次执行
            if (isCleanning)
                return;
            for (int i = 0; i < asyndownload_list.Count; i++)
            {
                asyndownload_list[i].Stop(true);
            }

            if (running_cor != null) {
                StopCoroutine(running_cor);
            }
            //lock (this.update_list_o) {
            isCleanning = true;
            isDownloadStop = true;

            //}

            StartCoroutine(DoStopAndCleanDownload(OnCleanEnd));

        }

        void OnCleanEnd() {

            isDownloadPause = false;
            isDownloadStop = false;
            running_cor = StartCoroutine(OnUpdateResource());
        }

        IEnumerator DoStopAndCleanDownload(UnityAction oncleanend) {


            if (HotupdateBridge.Instance != null)
            {
                HotupdateBridge.Instance.SetUpdateType(3);
            }

            yield return new WaitForSeconds(0.5f);
            isDeleting = true;
            var wait_deleting = new WaitUntil(() => isDeleting);


            Thread recvThread = new Thread(this.ExcuseDeleteCachFile);
            recvThread.IsBackground = true;
            recvThread.Start();


            while (true) {
                lock (this.update_list_o)
                {
                    DownloadBox.UpgradeProgress2(deleting_pct);
                    if (isDeleting == false) {
                        break;
                    }
                }
                yield return new WaitForSeconds(0.1f);
            }


            isCleanning = false;
            oncleanend.Invoke();

        }

        void ExcuseDeleteCachFile() {

            //deleting_pct
            delet_filescount = 0;
            current_delet_filescount = 0;
            DirectoryInfo file1 = new DirectoryInfo(thread_dir);

            
            GetDirFilesCount( file1 );
            DeleteDirFiles( file1 );



            lock (this.update_list_o)
            {
                isDeleting = false;
            }
        }

        private void DeleteDirFiles(DirectoryInfo dirs) {
            if (dirs == null || (!dirs.Exists))
            {
                return;
            }
            DirectoryInfo[] subDir = dirs.GetDirectories();
            if (subDir != null)
            {
                for (int i = 0; i < subDir.Length; i++)
                {
                    if (subDir[i] != null)
                    {
                        DeleteDirFiles(subDir[i]);
                    }
                }
                subDir = null;
            }
            FileInfo[] files = dirs.GetFiles();
            if (files != null)
            {
                for (int i = 0; i < files.Length; i++)
                {
                    if (files[i] != null)
                    {
                        Debug.Log("删除文件:" + files[i].FullName + "__over");
                        files[i].Delete();/**/
                        files[i] = null;

                        current_delet_filescount = current_delet_filescount + 1;

                        lock (this.update_list_o)
                        {
                            deleting_pct = (current_delet_filescount * 1.0f)/ (delet_filescount * 1.0f);

                        }
                    }
                }
                files = null;
            }
        }


        private void GetDirFilesCount(DirectoryInfo dirs) {

            //delet_filescount
            if (dirs == null || (!dirs.Exists))
            {
                return;
            }
            DirectoryInfo[] subDir = dirs.GetDirectories();
            if (subDir != null)
            {
                for (int i = 0; i < subDir.Length; i++)
                {
                    if (subDir[i] != null)
                    {
                        GetDirFilesCount(subDir[i]);
                    }
                }
                subDir = null;
            }
            FileInfo[] files = dirs.GetFiles();
            if (files != null)
            {
                for (int i = 0; i < files.Length; i++)
                {
                    if (files[i] != null)
                    {
                        /*Debug.Log("删除文件:" + files[i].FullName + "__over");
                        files[i].Delete();*/
                        //files[i] = null;
                        delet_filescount = delet_filescount + 1;
                    }
                }
                files = null;
            } 

        }


        /// <summary>
        /// 启动更新下载，这里只是个思路演示，此处可启动线程下载更新
        /// </summary>
        IEnumerator OnUpdateResource()
		{
            yield return RuntimeAssets.Initialize();
            if(!RuntimeAssets.IsReady) yield break;
            org_file_dic=new Dictionary<string,string>();
            ProviderService.Instance.setOrgFileDic(org_file_dic);
            OnResourceInited();
        }

        void AsyncDownloadFile(object filemixlist )
        {
            List<string> filemixlistres = (List<string>)filemixlist;

            Debug.Log("filemixlistres.Count:" + filemixlistres.Count);

            for (int i = 0; i < filemixlistres.Count; i++) {


                string tmpfile = filemixlistres[i];

                string[] arr = tmpfile.Split('|');
                string fileUrlStr = arr[0];
                string localfileStr = arr[1];


                UnityWebRequest webRequest = UnityWebRequest.Get(fileUrlStr);
                Debug.Log("fileUrlStr:" + fileUrlStr); 

                while (true) {

                    if (webRequest.error != null) {
                        webRequest = UnityWebRequest.Get(fileUrlStr);
                        continue;
                    }

                    if (webRequest.isDone) {
                        File.WriteAllBytes(localfileStr, webRequest.downloadHandler.data );

                        lock (update_list_o)
                        {
                            downloadedcount = downloadedcount + 1;
                        }

                        break;
                    }

                }
                /*
                WWW t_WWW = new WWW(fileUrlStr);
                while (true)
                {
                    

                    if (t_WWW.error != null)
                    {
                        Debug.Log("fileUrlStr Error:" + fileUrlStr);
                        t_WWW = new WWW(fileUrlStr);
                        continue;
                    }

                    if (t_WWW.isDone)
                    {
                        
                        //File.WriteAllBytes(localfileStr, t_WWW.bytes);

                        lock (update_list_o)
                        {
                            downloadedcount = downloadedcount + 1;
                        }

                        break;
                    }

                }*/

                /*
                bool bWhile = true;
                while (bWhile)
                {


                    try
                    {
                        Debug.Log("fileUrlStr:" + fileUrlStr);
                        Debug.Log("localfileStr:" + localfileStr);

                        //var req = new HTTPRequest(new Uri(fileUrlStr), HTTPMethods.Get);
                         

                        HttpWebRequest request = (HttpWebRequest)WebRequest.Create(fileUrlStr);
                        WebResponse response = request.GetResponse();

                         

                        Stream stream = response.GetResponseStream(); 
                        byte[] bytes = new byte[stream.Length]; 
                        stream.Read(bytes, 0, bytes.Length); 
                        //stream.Seek(0, SeekOrigin.Begin);
                        
                        File.WriteAllBytes(localfileStr, bytes);
                        Debug.Log("666:");
                        lock (update_list_o)
                        {
                            downloadedcount = downloadedcount + 1;
                        }

                        bWhile = false;
                    }
                    catch (Exception ex)
                    {
                        Debug.LogError("down load err:" + ex.Message);
                    }
                }*/

            }

            //string fileUrlStr = (string)fileUrl;
            //string localfileStr = (string)localfile;



            /*StreamReader reader = new StreamReader(response.GetResponseStream());
            string text = reader.ReadToEnd();*/


            /*
            ResDownloadMgr.ResDownloadReq(fileUrlStr, (req, resp) =>
            {
                if (resp != null && resp.IsSuccess)
                {
                    var data = resp.Data;
                    File.WriteAllBytes(localfileStr, data);
                    //Debug.Log(filesText);
                    //finishDL = true;
                }
                else
                {
                    //EBox.ShowContent("Connection Error", -1f);
                    //EBox.ShowB1(() => { ResDownloadMgr.ReSendResReq(); }, "Retry");
                }
            });*/

        }

        void GetUpdateList() {
            List<string> update_list = new List<string>();
            this.update_list_size = 0;//本次需要更新的资源的大小

			foreach (var up_dic in thread_update_file_dic)
            {
                string localfile = (thread_dataPath + up_dic.Key).Trim();
                string[] temp = up_dic.Value.Split('|');
                string md5 = temp[0].Trim();
                long fsize = 0;
                if (temp.Length > 1)
                {
	                fsize = long.Parse(temp[1]);
				}
				if (File.Exists(localfile))
                {
                    string localMd5 = Util.md5file(localfile);
					if (!md5.Equals(localMd5.Trim()))
					{
						this.update_list_size += fsize;
						update_list.Add(up_dic.Key);
                    }
                }
                else
                {
	                this.update_list_size += fsize;
					update_list.Add(up_dic.Key);
                }
                lock (update_list_o)
                {
                    
                    check_update_count = check_update_count + 1;//监测下载进度条
                }
                
                    /*while (true) {
                        
                        if (!isDownloadPause)
                        {

                            break;

                        }
                        
                    }*/

                    if (isDownloadStop)
                    {
                        //Debug.Log("isDownloadStop isDownloadStopisDownloadStopisDownloadStopisDownloadStop");
                        return;
                    }

                //Thread.Sleep(100);

            }
            lock (update_list_o) {
                this.update_list = update_list;
            }
            
        }


        void OnUpdateFailed(string file)
		{
			string message = "更新失败!>" + file;
			facade.SendMessageCommand(NotiConst.UPDATE_MESSAGE, message);
		}

		/// <summary>
		/// 是否下载完成
		/// </summary>
		bool IsDownOK(string file)
		{
			return downloadFiles.Contains(file);
		}

		/// <summary>
		/// 线程下载
		/// </summary>
		void BeginDownload(string url, string file, float per)
		{     //线程下载
			object[] param = new object[2] { url, file };
			//object[] param = new object[2] { url, per.ToString() };

			ThreadEvent ev = new ThreadEvent();
			ev.Key = NotiConst.UPDATE_DOWNLOAD;
			ev.evParams.AddRange(param);
			ThreadManager.AddEvent(ev, OnThreadCompleted);   //线程下载
		}

		/// <summary>
		/// 线程完成
		/// </summary>
		/// <param name="data"></param>
		void OnThreadCompleted(NotiData data)
		{
			switch (data.evName)
			{
				case NotiConst.UPDATE_EXTRACT:  //解压一个完成
												//
					break;
				case NotiConst.UPDATE_DOWNLOAD: //下载一个完成
					downloadFiles.Add(data.evParam.ToString());
					break;
			}
		}

		/// <summary>
		/// 资源初始化结束
		/// </summary>
		public void OnResourceInited()
		{
            this.PreloadEnd();
        }

        void PreloadEnd() {
            StartCoroutine(DeleteVedeoContinue());
        }

        IEnumerator DeleteVedeoContinue() {
            yield return null;
            this.OnInitialize();
            if(HotupdateBridge.Instance!=null)HotupdateBridge.Instance.SetCanClick();
        }


        //加载脚本
        public static void DoFile(string str)
		{
			_instance.LuaManager.DoFile(str);
		}
		//加载脚本方法
		public static void CallMethod(string c, string f)
		{
			Util.CallMethod(c, f);
		}

		void OnInitialize()
		{
            if (LuaFramework.Util.IsBiliBiliChannel())
                NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_37\"}");

			LuaManager.InitStart();
			LuaManager.DoFile("RetimeEngine/RetimeLogic");  //加载引擎指令集
			LuaManager.DoFile("Logic/Game");         //加载游戏
			LuaManager.DoFile("Logic/Network");      //加载网络
			NetManager.OnInit();

            //ProviderService.CleanCacheFile();
            initialize = true;
            if (LuaFramework.Util.IsBiliBiliChannel())
                NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_38\"}");

		}

		/// <summary>
		/// 当从池子里面获取时
		/// </summary>
		/// <param name="obj"></param>
		void OnPoolGetElement(TestObjectClass obj)
		{
			Debug.Log("OnPoolGetElement--->>>" + obj);
		}

		/// <summary>
		/// 当放回池子里面时
		/// </summary>
		/// <param name="obj"></param>
		void OnPoolPushElement(TestObjectClass obj)
		{
			Debug.Log("OnPoolPushElement--->>>" + obj);
		}

		/// <summary>
		/// 析构函数
		/// </summary>
		void OnDestroy()
		{
			if (NetManager != null)
			{
				NetManager.Unload();
			}
			if (LuaManager != null)
			{
				LuaManager.Close();
			}
			Debug.Log("~GameManager was destroyed");
		}
	}
}
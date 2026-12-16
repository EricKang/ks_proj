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


#if UNITY_EDITOR
            if (!AppConst.LuaBundleMode && !AppConst.UpdateMode)
            {
                org_file_dic = new Dictionary<string, string>();
                ProviderService.Instance.setOrgFileDic(org_file_dic);
                OnResourceInited();
                yield break;
            }
#endif

			//读取files.txt
			byte[] file_bytes = new byte[1];
			//读取包内的
			file_bytes = ProviderService.Instance.ReadBytes("files.txt");

			string str_files = System.Text.Encoding.UTF8.GetString(file_bytes);
			Debug.Log("str_files:" + str_files);

			this.org_file_dic = new Dictionary<string, string> ();

			if (!string.IsNullOrEmpty(str_files))
			{
				//Debug.Log("str_files1:" + str_files);
				string[] files_org = str_files.Split('\n');//File.ReadAllLines(str_files);
				//Debug.Log("files_org length:" + files_org.Length);
				foreach (var file in files_org)
				{
					if (string.IsNullOrEmpty(file)) continue;
					string[] fs = file.Split('|');

					if (fs.Length > 2)
					{
						org_file_dic[fs[0]] = fs[1] + '|' + fs[2];
					}
					else
					{
						org_file_dic[fs[0]] = fs[1];
					}
				}
			}

			ProviderService.Instance.setOrgFileDic(org_file_dic);

			//yield break;
#if UNITY_EDITOR
			if (!AppConst.UpdateMode)
			{
				OnResourceInited();
				yield break;
			}
#endif

            
            var wait_pause = new WaitUntil(() => !isDownloadPause);
            downloadedcount = 0;


            //暂停下载
            yield return wait_pause;



            //判断存储权限是否打开
            //if (!NativeCenter.Instance.CheckStoragePermission()  )
            if(false)
            {
                while (true) {
                    var wait_pms = new WaitUntil(() => finishPms);
                    finishPms = false;
                    needBreak = false;

                    string channel = Util.GetChannel();
                    //中文
                    string str1 = "已禁用存储权限，请授权。";
                    string str2 = "确认";

                    //韩文
                    if (LuaFramework.Util.IsBiliBiliChannel())
                    {
	                    str1 = "기기의 저장 권한이 거부되었습니다.\n원활한 게임 이용을 위해 해당 권한을\n허용해 주시기 바랍니다.";
	                    str2 = "확인";
                    }

                    //日文
                    if (channel == "jp" || channel == "jp_ios")
                    {
	                    str1 = "已禁用存储权限，请授权。";
	                    str2 = "確認";
                    }

#if EN || EN_IOS
                    str1 = "Storage permissions have been disabled, please authorize.";
                    str2 = "Confirm";
                        
#endif

                    DBox.ShowContent2("");
					DBox.ShowContent(str1, 0);
                    DBox.ShowB1(() =>
                    {
                         
                        finishPms = true;
                        needBreak = false;
                        NativeCenter.Instance._onpmssuccess = this.OnPermissionForceSuccess;
                        NativeCenter.Instance.RequestStoragePermission();//要求权限

                    }, str2);
                     
                    yield return wait_pms;

                    if (needBreak)
                    {
                        break;
                    }
                    else {
                        continue;
                    }
                }
                
                 
            }
            else
            {

            }



            string dataPath = Util.DataPath;  //数据目录
			string url =Util.GetWebUrl() + "/index.php/Index/Api/getGameConfig?channel_key="+ Util.GetChannel();

            string hot_url = "";
            bool withHotUrl = false;

            Debug.Log("url:" + url);


			//新的下载方法开始
			var wait = new WaitUntil(() => finishDL);
			finishDL = false;
            int thread_count = 5;// 5个线程下载
			string update_text = null;


			ResDownloadMgr.ResDownloadReq(url, (req, resp) =>
            {
                if (resp != null && resp.IsSuccess)
                {
                    update_text = resp.DataAsText;
                    Debug.Log(update_text);
                    finishDL = true;
                }
                else
                {
                    //主线路异常 
                    Util.isMainRoteError = true;
                    url = Util.GetWebUrl() + "/index.php/Index/Api/getGameConfig?channel_key=" + Util.GetChannel();//使用备用线路
                    ResDownloadMgr.ResDownloadReq(url, (req1, resp1) =>
                    {
                        if (resp1 != null && resp1.IsSuccess)
                        {
                            update_text = resp1.DataAsText;
                            Debug.Log(update_text);
                            finishDL = true;
                        }
                        else
                        {

                            #if CnIOSRelease || CnAndroidRelease
                                EBox.ShowContent("网络连接错误", -1f);
                            #else 
                                EBox.ShowContent("Connection Error", -1f);
                            #endif
                            EBox.ShowB1(() =>
                            {
                                ResDownloadMgr.ReSendResReq();
                            }, "Retry");
                        }
                    });
                }
            });
            Debug.Log("before wait");
			yield return wait;
            //新的下载方法结束

            Debug.Log("before wait pause"); 
            //暂停下载
            yield return wait_pause;


            Debug.Log("before wait pause");
            bool isReviewState = false;
            if (update_text != null)
            {
                JsonData jd =JsonMapper.ToObject(update_text)["obj"];
                if (LuaFramework.Util.IsBiliBiliChannel())
                    NativeCenter.Instance.TrackEvent("{\"event\":\"gameevnt_11\"}");



                //#if UNITY_ANDROID && ANDROID_OBB  
#if TRUE
                //使用OBB
                string obb_path = NativeCenter.Instance.CallStrAndroidNative("{\"cmd\":\"getObbPath\"}");
                Debug.Log("OBB Path:"+ obb_path);
                //Util.DataPath + "obb.obb";
                if (!File.Exists(obb_path))
                //if(true)
                {
                    Debug.Log("OBB Not Exist");

                    string channel = Util.GetChannel();
                    float obb_size = 723.0f;
                    if (jd.Keys.Contains("OBB_Size")) {
                        obb_size = float.Parse(jd["OBB_Size"].ToString());
                    }
                    bool showPopBoxObb = false;
                    var waitPopBox = new WaitUntil(() => showPopBoxObb);
                    //中文
                    string str1 = "检测到额外资源 (约 " + (obb_size).ToString("#0.00") + "MB ) 是否进行下载？";
                    string str2 = "下载";
                    string str3 = "取消";
                    string str4 = "请在wifi的情况下下载。";

                    //韩文
                    if (LuaFramework.Util.IsBiliBiliChannel())
                    {
                        str1 = "추가 패치 파일이 있습니다. (용량 " + (obb_size).ToString("#0.00") + "MB ) 다운로드 하시겠습니까?";
                        str2 = "다운로드";
                        str3 = "취소";
                        str4 = "주의: Wi-Fi 연결이 아닌 경우 별도의 데이터 요금이 발생할 수 있습니다.";
                    }

                    //日文
                    if (channel == "jp" || channel == "jp_ios")
                    {
                        str1 = "追加データ（約 " + (obb_size).ToString("#0.00") + "MB ）をダウンロードします。";
                        str2 = "ダウンロード";
                        str3 = "キャンセル";
                        str4 = "Wi-Fi環境でのダウンロードを推奨します。";
                    }

#if EN || EN_IOS 
                    if (NativeCenter.Instance.GetCurrentLan().Equals("Chinese"))
                    {

                        str1 = "检测到额外资源 (约 " + (obb_size).ToString("#0.00") + "MB ) 是否进行下载？";
                        str2 = "下载";
                        str3 = "取消";
                        str4 = "请在wifi的情况下下载。";
                    }
                    else if (NativeCenter.Instance.GetCurrentLan().Equals("Thai"))
                    {

                        str1 = "ตรวจพบทรัพยากรเพิ่มเติม (ประมาณ " + (obb_size).ToString("#0.00") + "MB ) ดาวน์โหลดหรือไม่?";
                        str2 = "ดาวน์โหลด";
                        str3 = "ยกเลิก";
                        str4 = "โปรดใช้ wifi ในการดาวน์โหลด";
                    }
                    else
                    {

                        str1 = "Additional resources (about " + (obb_size).ToString("#0.00") + "MB) detected. Download?";
                        str2 = "Download";
                        str3 = "Cancel";
                        str4 = "Only download via Wi-Fi.";
                    }
#endif


                    DBox.ShowContent2(str4);
                    DBox.ShowContent(str1, 0);
                    DBox.ShowB1(() =>
                    {
                        //开始下载
                        showPopBoxObb = true;
                    }, str2);
                    DBox.ShowB2(() =>
                    {
                        Application.Quit();
                    }, str3);

                    yield return waitPopBox;

                    //jd.
                    string lan_path = "";
#if EN 
                    string current_lanpath = NativeCenter.Instance.GetCurrentLan();
                    if (current_lanpath.Equals("Chinese"))
                    {
                        lan_path = "/en_cn";
                    }
                    else if (current_lanpath.Equals("Thai"))
                    {
                        lan_path = "/th";
                    }
                    else
                    {
                        lan_path = lan_path + "/en";
                    }
#endif
                    string obb_url = jd["update_url"].ToString()+ lan_path + "/Android/" + Application.version + ".obb";

                    Debug.Log("obb_url:"+ obb_url);

                    List <Downloader.DownloadUnit> list = new List<Downloader.DownloadUnit>();
                    list.Add(new Downloader.DownloadUnit(obb_url, obb_path));


                    Downloader.BatchDownload(list, (currentSize, totalSize, unit) =>
                    {
                        float percent = (currentSize / (float)totalSize) * 100;
                        //Debug.Log("percent:" + percent.ToString("F2") + "  file:" + unit.savePath);
                        lock (update_list_o)
                        {
                            this.current_total_obbsize = currentSize;
                            this.total_obbsize = totalSize;


                        }
                        if (currentSize == totalSize)
                        {
                            Debug.Log("------------下载完成-----------");
                        }
                    },
                    (downUnit) =>
                    {
                        Debug.Log("------------下载出错-----------");
                    });

                    while (true)
                    {
                        lock (update_list_o)
                        {

                            if (this.total_obbsize != 0 && this.show_total_obbsize == 0)
                            {
                                this.show_total_obbsize = this.total_obbsize;
                                int size = (int)(show_total_obbsize / 1024.0 / 1024.0);
                                DownloadBox.ShowContent(size);
                            }
                            if (this.current_total_obbsize != 0)
                            {
                                DownloadBox.UpgradeProgress((int)(this.current_total_obbsize / 1024.0 / 1024.0));
                            }
                        }

                        if (this.current_total_obbsize == this.total_obbsize && this.current_total_obbsize != 0)
                        {
                            if (isRestart == false)
                            {
                                isRestart = true;
                                yield return new WaitForSeconds(0.05f);
                                //重启项目
                                NativeCenter.Instance.CallStrAndroidNative("{\"cmd\":\"RestartApp\"}");

                                //break;
                            }
                        }

                        yield return new WaitForSeconds(0.05f);
                    }

                }
                else {

                    Debug.Log("OBB Exist");
                }



#endif


                //审核
                string check_status = jd["check_status"].ToString();
	            if (check_status == "1")
	            {
		            string check_version = jd["check_version"].ToString();

		            if (check_version == Application.version)
		            {
                        string cnname = NativeCenter.Instance.ReadMeta("IsChannelName");
                        if (jd.Keys.Contains("SubReview") && !cnname.Equals(""))//如果有子渠道配置
                        {   
                            string SubReview = jd["SubReview"].ToString();

                            string[] arr_sub = SubReview.Split(',');
                            for (int k = 0; k < arr_sub.Length; k++) {
                                if (arr_sub[k].Equals(cnname)) {
                                    isReviewState = true;
                                }
                            }

                        }
                        else {
                            isReviewState = true;
                        }

                        
                        //IOS 强制不更新
#if UNITY_IOS
                        //OnResourceInited();
			            //yield break;
#endif

                        //hot_url
                    }
	            }

                if (jd.Keys.Contains("hot_url") && jd["hot_url"] != null)
                {
                    hot_url = jd["hot_url"].ToString();
                    withHotUrl = true;
                    if (isReviewState == true && jd.Keys.Contains("review_url"))
                    {
                        //审核环境使用审核补丁
                        hot_url = jd["review_url"].ToString();
                    }

                }

                //包体强更
                if (LuaFramework.Util.IsBiliBiliChannel())
                    NativeCenter.Instance.TrackEvent("{\"event\":\"gameevnt_21\"}");

				if (jd.Keys.Contains("force_update_version") && !isReviewState)
				{
					string force_update_version = jd["force_update_version"].ToString();
					if (!string.IsNullOrEmpty(force_update_version))
					{
						var temp = force_update_version.Split('.');
						int force_version = int.Parse(temp[0]) * 100 + int.Parse(temp[1]) * 10 + int.Parse(temp[2]);
						var temp2 = Application.version.Split('.');
						int application_version = int.Parse(temp2[0]) * 100 + int.Parse(temp2[1]) * 10 + int.Parse(temp2[2]);
						Debug.Log("force_version:" + force_version+ "  application_version" + application_version);
						if (force_version > application_version)
						{

							string channel = Util.GetChannel();
							//中文
							string str1 = "检测到新版本，将打开浏览器进行下载。";
							string str2 = "确认";

							//韩文
							if (LuaFramework.Util.IsBiliBiliChannel())
							{
								str1 = "새로운 버전을 사용하실 수 있습니다. 스토어로 이동하여 업데이트를 시작합니다.";
								str2 = "확인";
							}

							//日文
							if (channel == "jp" || channel == "jp_ios")
							{
								str1 = "新たなアップデートがありました、ブラウザを開いてⅮⅬします。";
								str2 = "確認";
							}

#if EN || EN_IOS

                            if (NativeCenter.Instance.GetCurrentLan().Equals("Chinese"))
                            {
                                str1 = "检测到新版本，将打开浏览器进行下载。";
                                str2 = "确认";
                            }
                            else if (NativeCenter.Instance.GetCurrentLan().Equals("Thai"))
                            {
                                str1 = "ตรวจพบเวอร์ชันใหม่ กำลังจะเปิดเบราว์เซอร์เพื่อดาวน์โหลด";
                                str2 = "ยืนยัน";
                            }
                            else
                            {
                                str1 = "A new patch is detected. Please open your browser to download it.";
                                str2 = "Confirm";
                            }
#endif
                            DBox.ShowContent2("");
							DBox.ShowContent(str1, 0);
							DBox.ShowB1(() =>
							{
								Application.OpenURL(jd["force_update_url"].ToString());
								Application.Quit();
							}, str2);
							
							yield break;
						}
					}
				}

                if (LuaFramework.Util.IsBiliBiliChannel())
                    NativeCenter.Instance.TrackEvent("{\"event\":\"gameevnt_21\"}");

                //是否热更
                int needUpdate = 1;
				if (jd.Keys.Contains("is_update"))
	            {
		            needUpdate = Int32.Parse(jd["is_update"].ToString());
				}


				if (needUpdate == 0)//强制不更新
                {
                    OnResourceInited();
                    yield break;
                }
                else
                {

					url = jd["update_url"].ToString();

                    if (isReviewState == true && jd.Keys.Contains("review_url") ) {//审核环境使用审核补丁
                        url = jd["review_url"].ToString();
                    }

                }
                
                if (jd.Keys.Contains("ThreadCount")) {
                    thread_count = Int32.Parse(jd["ThreadCount"].ToString());//下载线程数量
                }
            }
            else {
                OnResourceInited();
                yield break;
            }



#if EN || EN_IOS
            // GetCurrentLan()
            string current_lan = NativeCenter.Instance.GetCurrentLan();
            if (current_lan.Equals("Chinese"))
            {
                url = url + "/en_cn";
                hot_url = hot_url + "/en_cn";
            }
            else if (current_lan.Equals("Thai"))
            {
                url = url + "/tl";
                hot_url = hot_url + "/tl";
            }
            else {
                url = url + "/en";
                hot_url = hot_url + "/en";
            }

#endif


            //Debug.Log("before wait pause 22");
#if UNITY_ANDROID
            url = url + "/Android/";
#endif

#if UNITY_IOS
            url = url + "/IOS/";
#endif



#if UNITY_EDITOR
            url = url + "";
#endif




#if UNITY_ANDROID
            hot_url = hot_url + "/Android/";
#endif

#if UNITY_IOS
            hot_url = hot_url + "/IOS/";
#endif

            if (LuaFramework.Util.IsBiliBiliChannel())
                NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_31\"}");



            
            while (true) {

    //新的下载方法开始

			    finishDL = false;
			    string listUrl = url + "files.txt";
			    string filesText = null;
                Debug.Log("listUrl:" + listUrl);
				ResDownloadMgr.ResDownloadReq(listUrl, (req, resp) =>
			    {
				    if (resp != null && resp.IsSuccess)
				    {
                        if (LuaFramework.Util.IsBiliBiliChannel())
                            NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_32\"}");

					    filesText = resp.DataAsText;
					    Debug.Log(filesText);
					    finishDL = true;
				    }
				    else
				    {
					    #if CnIOSRelease || CnAndroidRelease
					        EBox.ShowContent("网络连接错误", -1f);
                        #else 
                            EBox.ShowContent("Connection Error", -1f);
                        #endif
					    EBox.ShowB1(() =>
					    {
						    ResDownloadMgr.ReSendResReq();
					    }, "Retry");
				    }
			    });
			    yield return wait;


                //暂停下载
                yield return wait_pause;

                string filesText_hot = null;
                //新的下载方法结束
                if (withHotUrl) {
                    finishDL = false;

                    



                    string listHotUrl = hot_url + "files.txt";


                    ResDownloadMgr.ResDownloadReq(listHotUrl, (req, resp) =>
                    {
                        if (resp != null && resp.IsSuccess)
                        {

                            filesText_hot = resp.DataAsText;
                            Debug.Log("filesText_hot:"+ filesText_hot);//预热地址
                            finishDL = true;
                        }
                        else
                        {
                            #if CnIOSRelease || CnAndroidRelease
                                EBox.ShowContent("网络连接错误", -1f);
                            #else 
                                EBox.ShowContent("Connection Error", -1f);
                            #endif
                            EBox.ShowB1(() =>
                            {
                                ResDownloadMgr.ReSendResReq();
                            }, "Retry");
                        }
                    });
                    yield return wait;
                }
                



                //暂停下载
                yield return wait_pause;

                NativeCenter.Instance.TrackGameUpdateAssetEvent("gameUpdateAssetBegin", "http://a.b", "");
                //TrackGameUpdateAssetEvent

                string[] files_new = filesText.Split('\n');
                new_file_dic = new Dictionary<string, string>();
                foreach (var file in files_new)
                {
                    if (string.IsNullOrEmpty(file)) continue;
                    string[] fs = file.Split('|');
                    if (fs.Length > 2)
                    {
	                    new_file_dic[fs[0]] = fs[1] + '|' + fs[2];
					}
					else
                    {
	                    new_file_dic[fs[0]] = fs[1];
                    }
                }

                //预热文件不为空
                Dictionary<string, string> new_file_hot_dic = new Dictionary<string, string>();
                if (filesText_hot != null) {
                    string[] files_hot_new = filesText_hot.Split('\n');
                    foreach (var file in files_hot_new)
                    {
                        if (string.IsNullOrEmpty(file)) continue;
                        string[] fs = file.Split('|');
                        if (fs.Length > 2)
                        {
                            new_file_hot_dic[fs[0]] = fs[1] + '|' + fs[2];
                        }
                        else
                        {
                            new_file_hot_dic[fs[0]] = fs[1];
                        }
                    }

                }


                //Debug.Log("before wait pause 33");
                if (LuaFramework.Util.IsBiliBiliChannel())
                    NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_33\"}");

                Dictionary<string, string> update_file_dic =  new Dictionary<string, string>();

                foreach (var new_dic in new_file_dic)
                {
				
                    if (!org_file_dic.ContainsKey(new_dic.Key))
                    {
                        update_file_dic[new_dic.Key] = new_dic.Value;
                    }
                    else
                    {

                        if (!org_file_dic[new_dic.Key].Equals(new_dic.Value))
                        {
                            update_file_dic[new_dic.Key] = new_dic.Value;
                        }
                    }
				
                    //update_file_dic[new_dic.Key] = new_dic.Value;//临时
			    } 
                //string dataPath = Util.DataPath;  //数据目录
                if (!Directory.Exists(dataPath))
                {
                    Directory.CreateDirectory(dataPath);
                }

                //filesText_hot


                this.update_list = null;


                this.thread_dataPath = dataPath;
                this.thread_update_file_dic = update_file_dic;
                check_update_count = 0; 
                if (HotupdateBridge.Instance != null)
                {
	                HotupdateBridge.Instance.SetUpdateType(1);
                }
                Thread recvThread = new Thread(this.GetUpdateList);
                recvThread.IsBackground = true;
                recvThread.Start();




                Debug.Log("before wait pause 44");
                //资源监测路径
                DownloadBox.ShowContent(update_file_dic.Count);
                
                while (true)
                {
                    lock (this.update_list_o) {
                        if (this.update_list != null)
                        {
                            break;
                        }
                        DownloadBox.UpgradeProgress(check_update_count);
                    }

                    yield return new WaitForSeconds(0.05f);

                    //Debug.Log("check up list" );
                }

                Debug.Log("before wait pause 44 1");

                //暂停下载
                yield return wait_pause;




                Debug.Log("before wait pause 55");
                if (update_list.Count > 0)
                {
                    //Debug.Log("before wait pause 55 1");
                    if (HotupdateBridge.Instance != null)
                    {
                        //Debug.Log("before wait pause 55 2");
                        HotupdateBridge.Instance.SetUpdateType(2);
                        //Debug.Log("before wait pause 55 3");
                    }
                    //Debug.Log("before wait pause 55 4");
                    //新的下载方法开始
                    DownloadBox.ShowContent(update_list.Count);

                    //Debug.Log("before wait pause 55 5");
                    //需要更新
                    bool showPopBox = false;
					var waitPopBox = new WaitUntil(() => showPopBox);
                    float update_list_size_f = update_list_size / 1024.0f / 1024.0f;
                    if (update_list_size_f < 0.01) {
                        update_list_size_f = 0.01f;
                    }

                    //Debug.Log("before wait pause 55 6");

                    string channel = Util.GetChannel();
					//中文
					string str1 = "检测到额外资源 (约 " + (update_list_size_f).ToString("#0.00") + "MB ) 是否进行下载？";
                    string str2 = "下载";
                    string str3 = "取消";
                    string str4 = "请在wifi的情况下下载。";

                    //Debug.Log("before wait pause 55 7");
                    //韩文
                    if (LuaFramework.Util.IsBiliBiliChannel())
                    {
	                    str1 = "추가 패치 파일이 있습니다. (용량 " + (update_list_size_f).ToString("#0.00") + "MB ) 다운로드 하시겠습니까?";
	                    str2 = "다운로드";
	                    str3 = "취소";
	                    str4 = "주의: Wi-Fi 연결이 아닌 경우 별도의 데이터 요금이 발생할 수 있습니다.";
					}

					//日文
					if (channel == "jp" || channel == "jp_ios")
					{
						str1 = "追加データ（約 " + (update_list_size_f).ToString("#0.00") + "MB ）をダウンロードします。";
						str2 = "ダウンロード";
						str3 = "キャンセル";
						str4 = "Wi-Fi環境でのダウンロードを推奨します。";
                    }



#if EN || EN_IOS



                    if (NativeCenter.Instance.GetCurrentLan().Equals("Chinese"))
                    {

                        str1 = "检测到额外资源 (约 " + (update_list_size_f).ToString("#0.00") + "MB ) 是否进行下载？";
                        str2 = "下载";
                        str3 = "取消";
                        str4 = "请在wifi的情况下下载。";
                    }
                    else if (NativeCenter.Instance.GetCurrentLan().Equals("Thai"))
                    {

                        str1 = "ตรวจพบทรัพยากรเพิ่มเติม (ประมาณ " + (update_list_size_f).ToString("#0.00") + "MB ) ดาวน์โหลดหรือไม่?";
                        str2 = "ดาวน์โหลด";
                        str3 = "ยกเลิก";
                        str4 = "โปรดใช้ wifi ในการดาวน์โหลด";
                    }
                    else
                    {

                        str1 = "Additional resources (about " + (update_list_size_f).ToString("#0.00") + "MB) detected. Download?";
                        str2 = "Download";
                        str3 = "Cancel";
                        str4 = "Only download via Wi-Fi.";
                    }
#endif
                    //Debug.Log("before wait pause 55 8");


                    DBox.ShowContent2(str4);
                    //Debug.Log("before wait pause 55 9");
                    DBox.ShowContent(str1, 0);
                    //Debug.Log("before wait pause 55 10");
                    DBox.ShowB1(() =>
					{
                        Debug.Log("before wait pause 55 ShowB1");
                        //开始下载
                        showPopBox = true;
					}, str2);
                    //Debug.Log("before wait pause 55 11");
                    DBox.ShowB2(() =>
					{
						Application.Quit();
					}, str3);

                    Debug.Log("before wait pause 55 12");

                    yield return waitPopBox;
                    //新的下载方法结束

                    Debug.Log("before wait pause 55 13");


                    //B站事件
                    if (LuaFramework.Util.IsBiliBiliChannel())
                    {
                        NativeCenter.Instance.TrackEvent("{\"event\":\"af_update1\"}");
                        NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_34\"}");
                    }

                    List<List<string>> threadlist = new List<List<string>>();

                    for (int i = 1; i <= thread_count; i++)
                    {

                        threadlist.Add(new List<string>());
                    }

                    int thread_idx = 0;
                    for (int i = 0; i < update_list.Count; i++)
                    {
                        //var wait = new WaitUntil(() => finishDL);
                        finishDL = false;


                        string tmp = update_list[i];
                        //Debug.Log("tmp>>>:" + tmp);

                        //new_file_hot_dic

                        string fileUrl = url + tmp + "";
                        if (new_file_hot_dic.ContainsKey(tmp) &&  new_file_hot_dic[tmp].Equals(new_file_dic[tmp]) )//预热目录和新目录一样， 使用预热目录
                        {
                            //预热目录和最新目录一致
                            fileUrl = hot_url + tmp + "";

                        }
                        string localfile = (dataPath + tmp).Trim();



                        string path = Path.GetDirectoryName(localfile);
                        if (!Directory.Exists(path))
                        {
                            Directory.CreateDirectory(path);
                        }

                        threadlist[thread_idx].Add(fileUrl + "|" + localfile);


                        thread_idx = thread_idx + 1;
                        if (thread_idx >= thread_count)
                        {
                            thread_idx = 0;
                        }
                    }

                    for (int i = 1; i <= thread_count; i++)
                    {

                        AsynDownloadMono adm = this.gameObject.AddComponent<AsynDownloadMono>();
                        asyndownload_list.Add(adm);
                        adm.DownLoadList(threadlist[i - 1], () =>
                        {
                            downloadedcount = downloadedcount + 1;
                        });
                    }

                    while (true)
                    {


                        lock (update_list_o)
                        {
                            if (downloadedcount >= update_list.Count)
                            {
                                break;
                            }
                        }
                        DownloadBox.UpgradeProgress(downloadedcount);

                        //Debug.Log("WaitForSeconds() :"+ downloadedcount+" / "+ update_list.Count);

                        yield return new WaitForSeconds(0.1f);

                    }




                    //暂停下载
                    yield return wait_pause;

                    //B站事件
                    if (LuaFramework.Util.IsBiliBiliChannel())
                    {
                        NativeCenter.Instance.TrackEvent("{\"event\":\"af_update2\"}");
                        NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_36\"}");
                    }

                }
                else {


                    Debug.Log("OnResourceInited()");

                    //下载files.txt存储到本地（新加）
                    File.WriteAllText(Util.DataPath + "files.txt", filesText);

                    break;
                }



            }


			DownloadBox.Hide();
            //新的下载方法结束


            NativeCenter.Instance.TrackGameUpdateAssetEvent("gameUpdateAssetSuccess", "http://a.b", "");



            yield return new WaitForSeconds(0.5f);


            

            //清理垃圾
            //System.GC.Collect();

            yield return new WaitForSeconds(0.5f);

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

            int isFirstEnter = PlayerPrefs.GetInt("CLEAN_DATA_" + Application.version, 0);

            if (org_file_dic != null && new_file_dic != null && isFirstEnter == 0 ) {
                string dataPath = Util.DataPath;  //数据目录
                foreach (var org_dic in org_file_dic)
                {//
                 //org_file_dic
                    if (new_file_dic.ContainsKey(org_dic.Key) && org_dic.Value.Equals(new_file_dic[org_dic.Key]))
                    {
                        //org_file_dic[new_dic.Key].Equals(new_dic.Value)
                        string filename = org_dic.Key;
                        string localfile = (dataPath + filename).Trim();
                        if (File.Exists(localfile))
                        {//有文件的话， 删除
                            File.Delete(localfile);
                        }
                    }
                }
                PlayerPrefs.SetInt("CLEAN_DATA_" + Application.version, 1);
            }



#if UNITY_EDITOR
            this.PreloadEnd();
#else
            ProviderService.Instance.CacheFiles(()=> { this.PreloadEnd(); });
#endif



        }

        void PreloadEnd() {
            StartCoroutine(DeleteVedeoContinue());
        }

        IEnumerator DeleteVedeoContinue() {

            yield return new WaitForSeconds(0.5f);



            //yield return new WaitForSeconds(2f);



#if ASYNC_MODE
            ResManager.Initialize(AppConst.AssetDir, delegate() {
                Debug.Log("Initialize OK!!!");
                this.OnInitialize();
            });
#else
            ResManager.Initialize();
            this.OnInitialize();
#endif
            if (HotupdateBridge.Instance != null)
                HotupdateBridge.Instance.SetCanClick();


            if (LuaFramework.Util.IsBiliBiliChannel())
                NativeCenter.Instance.TrackEvent("{\"event\":\"gameevent_41\"}");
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
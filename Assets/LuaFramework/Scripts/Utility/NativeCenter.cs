//using Facebook.Unity;
using LuaFramework;
using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

#if TAPDB

#endif

public class NativeCenter : MonoBehaviour
{
    public static NativeCenter _Instance;

    public Action _onpmssuccess = null;
    private AndroidJavaObject aj;
    public static NativeCenter Instance
    {
        get
        {
            if (_Instance == null) {
                GameObject _go = new GameObject();
                _go.name = "NativeCenter";
                _Instance = _go.AddComponent<NativeCenter>();

#if UNITY_ANDROID
                _Instance.getJavaClass();
#endif

                DontDestroyOnLoad(_go);  //防止销毁自己
            }
            return _Instance;
        }
    }
    // Use this for initialization
    void Awake()
    {
        _Instance = this;

    }
    // Start is called before the first frame update
    void Start()
    {
        //TapDB.onStart(rk83v84j6g2dhko1);
    }

    // Update is called once per frame
    void Update()
    {
        
    }

    void OnMsg(string str) {
        //Debug.Log("NativeCenter:"+str);

        Util.CallMethod("Game", "OnNativeMsg" , str);
    }

    void OnPermissionAgreed(string str) {
        if (_onpmssuccess != null) {
            _onpmssuccess.Invoke();
        }
    }

    private void getJavaClass() {
        if (aj == null) {

            var jc = new AndroidJavaClass("com.unity3d.player.UnityPlayer");
            aj = jc.GetStatic<AndroidJavaObject>("currentActivity");
        }
        //return aj;
    }

    public void Login() {
        /*mShowToastBtn.onClick.AddListener(ShowToastBtnClick);
        mAddBtn.onClick.AddListener(AddBtnClick);*/
        
        aj.Call("Login");
    }


    public void IsLogin()
    {
	    /*mShowToastBtn.onClick.AddListener(ShowToastBtnClick);
        mAddBtn.onClick.AddListener(AddBtnClick);*/

	    aj.Call("IsLogin");
    }


	public void OpenWebviewUrl(string _url) {
        aj.Call("OpenWebviewUrl", _url);
    }

    public void LoadBilibiliCustomerPage() {
        aj.Call("LoadCustomerPage");
    }

    public void BindUser() {
        aj.Call("BindUser");
    }

    public void CreateRole(String role, String role_id)
    {
	    aj.Call("CreateRole", role,role_id);
    }

    

    public void SwitchAccount()
    {
	    aj.Call("SwitchAccount");
    }


    //读取Meta 标签
    public string ReadMeta(string _metaname) {

#if UNITY_ANDROID && !UNITY_EDITOR
        return aj.Call<string>("readMeta", _metaname);
#else
        return "";
#endif
    }

	public bool CheckStoragePermission() {


#if UNITY_EDITOR

#else

#if UNITY_ANDROID
            int bck = aj.Call<int>("checkStoragePermission"); 
            return bck == 1;

#endif
#endif

        return true;

    }


	public void RequestStoragePermission()
	{

#if UNITY_EDITOR

#else
#if UNITY_ANDROID
		aj.Call("requestStoragePermission");
#endif

#endif

	}


	public void TrackEvent(string _str) {
#if UNITY_EDITOR

#else

#if UNITY_ANDROID
        aj.Call("trackEvent", _str);
#endif

#endif

    }


    IEnumerator ShareScreeshot(string _platform, string title, string text, string _url)
    {
        //图片大小  
        DateTime dt = DateTime.Now;
        string name = "ks_screeshot_" + dt.Ticks + ".jpg";
        Texture2D tex = new Texture2D(Screen.width, Screen.height, TextureFormat.RGB24, true);
        yield return new WaitForEndOfFrame();
        tex.ReadPixels(new Rect(0, 0, Screen.width, Screen.height), 0, 0, true);
        tex.Apply();
        yield return tex;
        //byte[] byt = tex.EncodeToPNG();
        byte[] byt = tex.EncodeToJPG();
        //string path = Application.persistentDataPath.Substring(0, Application.persistentDataPath.IndexOf("Android"));
        Debug.Log("Path:" + Application.persistentDataPath + "/" + name);
        File.WriteAllBytes(Application.persistentDataPath + "/" + name, byt);

		//aj.Call("showShare", "{\"title\":\""++"\"}");
		/*if (_platform.Equals("Facebook"))
        {
            FB.ShareLink(
                new Uri(_url),
                callback: ShareCallback,
                contentTitle: title,
                contentDescription: text,
                photoURL: new Uri(Application.persistentDataPath + "/" + name)
            );
        }
        else {
            NativeShare("{\"title\":\"" + title + "\",\"Text\":\"" + text + "\",\"url\":\"" + _url + "\",\"imagePath\":\"" + Application.persistentDataPath + "/" + name + "\",\"platform\":\"" + _platform + "\"}");
        }*/

		string cmd = "NativeShare";
		NativeShare("{\"title\":\"" + title + "\",\"Text\":\"" + text + "\",\"cmd\":\"" + cmd + "\",\"url\":\"" + _url + "\",\"imagePath\":\"" + Application.persistentDataPath + "/" + name + "\",\"platform\":\"" + _platform + "\"}");



	}
	/*

    private void ShareCallback(IShareResult result)
    {
        if (result.Cancelled || !String.IsNullOrEmpty(result.Error))
        {
            Debug.Log("ShareLink Error: " + result.Error);
        }
        else if (!String.IsNullOrEmpty(result.PostId))
        {
            // Print post identifier of the shared content
            Debug.Log(result.PostId);
        }
        else
        {
            // Share succeeded without postID
            Debug.Log("ShareLink success!");

            Util.CallMethod("Game", "OnNativeMsg", "{\"cmd\":\"OnShareSuccess\"}");

        }
    }*/

	public void ShareScreenshoot(string _platform, string title, string text, string _url)
    {
        StartCoroutine(ShareScreeshot(_platform, title, text, _url));
    }

    public void LogOut() {
        aj.Call("Logout");
    }

    public void NativeShare(string _str)
    {



#if UNITY_EDITOR

#else

#if UNITY_ANDROID

	aj.Call("showShare", _str);
#elif UNITY_IOS
	CallIosNative(_str);
#endif

#endif

	}



	public void NotyfyZone(string server_name, string server_id, string role_id, string role_name)
    {
        aj.Call("NotyfyZone", server_name, server_id,role_id,role_name);
    }

    public void DoCash(string _jsonstr) {

        aj.Call("doCash", _jsonstr);



    }

#if UNITY_IOS
    [System.Runtime.InteropServices.DllImport("__Internal")]
    public static extern bool IsMessageNotificationServiceOpen();
#endif
    public bool IsNotifiAllow() {
        if (true) {
#if UNITY_IOS
        return IsMessageNotificationServiceOpen();
#endif

#if UNITY_ANDROID
            int allow = aj.Call<int>("checkNotiAllowPermission");
            return allow == 1;
#endif
        }
        return false;
    }

#if UNITY_IOS
    [System.Runtime.InteropServices.DllImport("__Internal")]
    public static extern void UnityCallNative(string data);
#endif

    public void CallAndroidNative(string _str) {
        aj.Call("CallAndroidNative", _str);
    }


    public string CallStrAndroidNative(string json_str)
    {
#if UNITY_ANDROID
        return aj.Call<string>("CallStrAndroidNative", json_str);
#else
        return "";
#endif

    }


    public void CallIosNative(string _str) {

#if UNITY_IOS
        UnityCallNative(_str);
#endif
    }


    public void TrackGameUpdateAssetEvent(string state , string url , string errorMsg ) {
#if EN || EN_IOS
        //GlobalSDKGamePlatform.getInstance().trackGameUpdateAssetEvent(mContext, jobj.getString("state"), jobj.getString("url"), jobj.getString("errorMsg"));
        string _str = "{\"cmd\":\"trackGameUpdateAssetEvent\" , \"state\":\"" + state + "\"  , \"url\":\"" + url + "\" , \"errorMsg\":\"" + errorMsg + "\"   }";
#if UNITY_ANDROID
        CallAndroidNative(_str);
#else

#endif

#endif
    }


    //获取系统语言
    public string GetSystemLan() {
        string sys_lan = Application.systemLanguage.ToString();
        //Debug.Log("sys_lan:"+sys_lan);
        if (sys_lan.Equals("ChineseSimplified")) {
            sys_lan = "Chinese";
        }
        return "English";
    }

    /*
    public bool isThai() {
        return this.GetSystemLan().Equals("Thai");
    }*/


    public string GetCurrentLan() {

        //string default_lan = "English";
        return "English";
        //IOS 默认使用英语
#if UNITY_ANDROID
        //default_lan = GetSystemLan();
#endif
        //GetSystemLan()
        //string lan = PlayerPrefs.GetString("SELECT_LAN", default_lan );
        //Debug.Log("GetCurrentLan:" + lan);
        //return lan;
    }

}

using System.Collections;
using System.Collections.Generic;
using DG.Tweening;
using LG;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Util = LuaFramework.Util;

public class HotupdateBridge : MonoBehaviour
{
    public SenceType SenceTypes;

    public enum SenceType : byte
    {
        战斗测试,
        外围系统
    }
    //Animator anim;

	private bool can_click = false;
	private JButton btn_click;

	public Text tex_info;

	private Text tex_next;
	private Tweener tw_next;

	public List<GameObject> gos;


	public static HotupdateBridge Instance;

	public static GameObject go_tt;

    public GameObject go_ComicBox;
    bool isSwitchScene = false;

    public CanvasScaler cs;

	//public GameObject go_gb;

	void Awake()
	{
		Instance = this;
	}




	// Start is called before the first frame update
	void Start()
	{

#if CnIOSRelease || CnAndroidRelease

#else
/*
        GameObject go = AssetMgr.LoadChangePrefab("ComicBox");
        GameObject ComicBoxGo = Instantiate(go);
        ComicBoxGo.transform.SetParent(transform);
        ComicBoxGo.transform.SetAsFirstSibling();
        ComicBoxGo.transform.localPosition = new Vector3(0, 0, 0);
        ComicBoxGo.transform.localScale = new Vector3(1, 1, 1);
        ComicBoxGo.transform.rectTransform().offsetMin = new Vector2(0.0f, 0.0f);
        ComicBoxGo.transform.rectTransform().offsetMax = new Vector2(0.0f, 0.0f);*/
#endif
        Debug.Log("Resouce Load ComicBox");
        //GameObject go = Resources.Load<GameObject>("ComicBox"); //AssetMgr.LoadChangePrefab("ComicBox");
		GameObject ComicBoxGo = Instantiate(go_ComicBox);
		ComicBoxGo.transform.SetParent(transform);
		ComicBoxGo.transform.SetAsFirstSibling();
		ComicBoxGo.transform.localPosition=new Vector3(0,0,0);
		ComicBoxGo.transform.localScale = new Vector3(1, 1, 1);
		ComicBoxGo.transform.rectTransform().offsetMin = new Vector2(0.0f, 0.0f);
		ComicBoxGo.transform.rectTransform().offsetMax = new Vector2(0.0f, 0.0f);


		float rate = (float) Screen.width / (float) Screen.height;
		if (rate >= 1280.0 / 720.0)
		{
			cs.matchWidthOrHeight = 1;
		}
		else
		{
			cs.matchWidthOrHeight = 0;
		}


		/*anim = transform.GetComponent<Animator>();
	    anim.SetInteger("state", 1);
        */
		can_click = false;

	    /*btn_click = transform.Find("bg").GetComponent<JButton>();
	    btn_click.OnClick = OnChangeSenceClick;
        */
		//UI模块
		//tex_next = transform.Find("bg/t").GetComponent<Text>();
	    SetCantClick();

	    tex_next = transform.Find("tt").GetComponent<Text>();
        //韩国不允许bugly
#if !BILIBILI_IOS && !BILIBILI_QA && !BILIBILI 

#if UNITY_IOS && !UNITY_EDITOR
// 开启SDK的日志打印，发布版本请务必关闭
			BuglyAgent.ConfigDebugMode(true);
	        // 注册日志回调，替换使用 'Application.RegisterLogCallback(Application.LogCallback)'注册日志回调的方式
	        // BuglyAgent.RegisterLogCallback (CallbackDelegate.Instance.OnApplicationLogCallbackHandler);
			BuglyAgent.InitWithAppId("eacc172b3e");
	        // 如果你确认已在对应的iOS工程或Android工程中初始化SDK，那么在脚本中只需启动C#异常捕获上报功能即可
	        BuglyAgent.EnableExceptionHandler();
#elif UNITY_ANDROID
        /*
        // 开启SDK的日志打印，发布版本请务必关闭
        BuglyAgent.ConfigDebugMode(true);
	    // 注册日志回调，替换使用 'Application.RegisterLogCallback(Application.LogCallback)'注册日志回调的方式
	    // BuglyAgent.RegisterLogCallback (CallbackDelegate.Instance.OnApplicationLogCallbackHandler);
	    BuglyAgent.InitWithAppId("110421d2d1");
	    // 如果你确认已在对应的iOS工程或Android工程中初始化SDK，那么在脚本中只需启动C#异常捕获上报功能即可
	    BuglyAgent.EnableExceptionHandler();
        */
#endif

        
#endif

        go_tt = transform.Find("tt").gameObject;
		go_tt.SetActive(true);
	}





    public void SetUpdate()
	{
		for (int i = 0; i < gos.Count; i++)
		{
			gos[i].SetActive(false);
		}
		can_click = false;
	}

	public void SetUpdateType(int type)
	{
		string channel = Util.GetChannel();

        if (type == 1)
        {
            //中文
            string str1 = "资源检测中（不消耗流量）";

            //韩文
            if (LuaFramework.Util.IsBiliBiliChannel())
            {
                str1 = "리소스 확인 중...（데이터를 소비하지 않습니다）";
            }

            //日文
            if (channel == "jp" || channel == "jp_ios")
            {
                str1 = "アップデートを確認中……（この操作は、回線データ量を使用しません）";
            }
#if EN || EN_IOS
            if (NativeCenter.Instance.GetCurrentLan().Equals("Chinese"))
            {
                str1 = "资源检测中（不消耗流量）";

            }
            else if (NativeCenter.Instance.GetCurrentLan().Equals("Thai"))
            {
                str1 = "กำลังตรวจสอบทรัพยากร (ไม่เสียความเร็วอินเตอร์เน็ต)";

            }
            else {
                str1 = "Checking resources (no cellular data used)";
            }
            
#endif
            tex_info.text = str1;//资源检测中（不消耗流量）

        }
        else if (type == 3)
        {
            //中文
            string str1 = "资源修复中（不消耗流量）";

            //韩文
            if (LuaFramework.Util.IsBiliBiliChannel())
            {
                str1 = "패치 복구 중(데이터를 소모하지 않습니다)";
            }

            //日文
            if (channel == "jp" || channel == "jp_ios")
            {
                str1 = "データ修復中 （この操作は、回線データ量を使用しません）";
            }

#if EN || EN_IOS


            if (NativeCenter.Instance.GetCurrentLan().Equals("Chinese"))
            {
                str1 = "资源修复中（不消耗流量）";

            }
            else if (NativeCenter.Instance.GetCurrentLan().Equals("Thai"))
            {
                str1 = "กำลังซ่อมแซมทรัพยากร (ไม่เสียความเร็วอินเตอร์เน็ต)";

            }
            else
            {
                str1 = "Fixing resources (no cellular data used)";
            }


#endif
            tex_info.text = str1;//资源检测中（不消耗流量）
        }
        else if (type == 4) {

            //中文
            string str1 = "资源解压中（不消耗流量）";

            //韩文
            if (LuaFramework.Util.IsBiliBiliChannel())
            {
                str1 = "패치 복구 중(데이터를 소모하지 않습니다)";
            }

            //日文
            if (channel == "jp" || channel == "jp_ios")
            {
                str1 = "リソースの解凍 （この操作は、回線データ量を使用しません）";
            }
#if EN || EN_IOS
            str1 = "Resouce Unzip...";
#endif
            tex_info.text = str1;//资源检测中（不消耗流量）
        }
        else
        {
            //中文
            string str1 = "资源下载中...";

            //韩文
            if (LuaFramework.Util.IsBiliBiliChannel())
            {
                str1 = "다운로드 중...（통신 요금이 발생될 수 있으니  wifi 다운로드를 권장드립니다.）";
            }

            //日文
            if (channel == "jp" || channel == "jp_ios")
            {
                str1 = "データダウンロード中……";
            }
#if EN || EN_IOS


            if (NativeCenter.Instance.GetCurrentLan().Equals("Chinese"))
            {
                str1 = "资源下载中...";

            }
            else if (NativeCenter.Instance.GetCurrentLan().Equals("Thai"))
            {
                str1 = "กำลังดาวน์โหลดทรัพยากร...";

            }
            else
            {
                str1 = "Downloading resources……";
            }
#endif
            tex_info.text = str1;//资源检测中（不消耗流量）

        }
	}

	public void SetCantClick()
	{
		for (int i = 0; i < gos.Count; i++)
		{
			//gos[i].SetActive(false);
		}
		can_click = false;
	}
	public void SetCanClick()
	{


		if (!can_click)
		{
			//if (tw_next != null)
			//	tw_next.Kill();
			//tex_next.color = new Color(1, 1, 1, 0);
			//tw_next = tex_next.DOFade(1f, 2).SetLoops(-1, LoopType.Yoyo).SetDelay(1.05f);
			
			//for (int i = 0; i < gos.Count; i++)
			//{
			//	gos[i].SetActive(true);
			//}
			//can_click = true;
			go_tt.SetActive(false);
            if (isSwitchScene == false) {
                isSwitchScene = true;
                LuaFramework.RuntimeScenes.Load("LoginScene");
            }

		}
	}

	public void OnChangeSenceClick(GameObject go)
	{
        if (can_click)
        {
	        //LuaFramework.RuntimeScenes.Load("LoginScene");
		}
    }
}

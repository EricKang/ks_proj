using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;
using DG.Tweening;

namespace LG
{
    public class DownloadBox : GBehaviour
    {
        public static DownloadBox Insatnce { get; set; }

        private static int total;

        

        private static Text progress;
	    private static Slider slider;

	    private static JButton btnRepair;

        //public LuaFramework.GameManager gamemanager;

        // Use this for initialization
        void Awake()
        {
            //var eb = GB.Instance.transform.Find("EBox").GetComponent<EBox>();
            Insatnce = this;

	        progress = transform.Find("Time/Handle Slide Area/Handle/progress").GetComponent<Text>();
			slider = transform.Find("Time").GetComponent<Slider>();
			btnRepair = transform.Find("repaire").GetComponent<JButton>();
			btnRepair.OnClick = OnRepaireClick;
            //btnRepair.gameObject.SetActive(true);
            hideRepair();

            Text btnRepairTex = transform.Find("repaire/title").GetComponent<Text>();
			string channel = LuaFramework.Util.GetChannel();
			//中文
			string str1 = "资源修复";
			//韩文
			if (LuaFramework.Util.IsBiliBiliChannel())
			{
				str1 = "패치 복구";
			}


			//日文
			if (channel == "jp" || channel == "jp_ios")
			{
				str1 = "復元";
			}

			btnRepairTex.text = str1;


			gameObject.SetActive(false);
        }

		public void OnRepaireClick(GameObject go)
		{
			string channel = LuaFramework.Util.GetChannel();
			//中文
			string str1 = "若出现下载失败现象，可点击确认按钮重新 下载资源，\n是否进行重新下载？ ";
			string str2 = "确认";
			string str3 = "如多次下载失败请联系客服。 \n客服QQ号：2318573251 \n24小时在线支持 ";
			string str4 = "取消";

			//韩文
			if (LuaFramework.Util.IsBiliBiliChannel())
			{
				str1 = "다운로드 오류로 인해 게임 접속이 불가능할 \n경우 복구 후 리소스 파일을 다시 다운로드 \n하실 수 있습니다. 진행하시겠습니까? ";
				str2 = "확인";
				str3 = "여러 번 복구 진행 후에도 여전히 동일 현상이 발생될 경우 \n고객센터로 문의 접수해주시기 바랍니다.\n고객센터 메일: kingsense@biligame.com ";
				str4 = "취소";
			}

			//日文
			if (channel == "jp" || channel == "jp_ios")
			{
				str1 = "若出现下载失败现象，可点击确认按钮重新下载资源，\n是否进行重新下载？ ";
				str2 = "确认";
				str3 = "如多次下载失败请联系客服。";
				str4 = "取消";
			}

			DBox.ShowContent2(str3);
			DBox.ShowContent(str1, 0);
            LuaFramework.GameManager gm = LuaFramework.GameManager.GetInstance();
            gm.PauseDownload();
            DBox.ShowB1(() =>
			{
                //重新下载
                //btnRepair.gameObject.SetActive(false);
                this.hideRepair();
                gm.StopAndCleanDownload();


            }, str2);
			DBox.ShowB2(() =>
			{
                gm.ResumeDownload();
            }, str4);

		}

        public void hideRepair()
        {
            btnRepair.gameObject.SetActive(false);
            //Insatnce
        }
        public void showRepair()
        {
            //btnRepair.gameObject.SetActive(true);
            //Insatnce
        }

        public static void ShowContent(int t)
        {
	        if (Insatnce == null)
		        return;

			Insatnce.gameObject.SetActive(true);
            total = t;

	        progress.text = "0%";
	        slider.value = 0;

		}

	    public static void UpgradeProgress(float i)
	    {
		    if (Insatnce == null)
			    return;

			if (!Insatnce.gameObject.activeSelf)
		    {
			    Insatnce.gameObject.SetActive(true);
		    }

		    float t = Mathf.Round((i / total) * 100);

		    progress.text = "" + t + "%";

		    slider.value = (float)i/total;

	    }

		public static void UpgradeProgress2(float i)
	    {
		    if (Insatnce == null)
			    return;

			if (!Insatnce.gameObject.activeSelf)
		    {
				Insatnce.gameObject.SetActive(true);
			}

			//float t = Mathf.Round((i / total) * 100);

		    float t = Mathf.Round(i * 100);
			progress.text = ""+ t + "%";
			
			//slider.value = (float)i/total;

		    slider.value = i;

	    }

		public static void Hide()
		{
			if(Insatnce==null)
				return;

			Insatnce.gameObject.SetActive(false);
		}
	}
}

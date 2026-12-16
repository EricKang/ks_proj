using HedgehogTeam.EasyTouch;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

namespace LG
{
    public class DBox : GBehaviour
    {
        public static DBox Insatnce { get; set; }
        private static Text title;
		private static Text content;
        private static Text content2;
		private static float autoCloaseTick = -1f;

		private static JButton b1;
        private static JButton b2;
        private static UnityAction onClickB1;
        private static UnityAction onClickB2;


        // Use this for initialization
        public void Awake()
        {
            //var eb = GB.Instance.transform.Find("EBox").GetComponent<EBox>();
            Insatnce = this;
			title = transform.Find("title").GetComponent<Text>();
			content = transform.Find("t1").GetComponent<Text>();
            content2 = transform.Find("t2").GetComponent<Text>();
			b1 = transform.Find("confirmBtn").GetComponent<JButton>();
            b2 = transform.Find("cancelBtn").GetComponent<JButton>();

            b1.OnClick = CloseB1;
            b2.OnClick = CloseB2;


            b1.gameObject.SetActive(false);
            b2.gameObject.SetActive(false);
            gameObject.SetActive(false);
        }

        public static void ShowTitle(string str)
        {
	        title.text = str;
        }

		public static void ShowContent2(string str)
        {
			content2.text = str;
		}



		public static void ShowContent(string c,float tick = 1f)
        {

	        EasyTouch.SetEnabled(true);

			Insatnce.gameObject.SetActive(true);
            content.text = c;
            autoCloaseTick = tick;


			//BattleController.ShowAllClider(false);
            GB.LockUI = true;
//            if (tick <= 0f)
//            {
//               
//            }

        }

        /// <summary>
        /// 显示弹出字体
        /// </summary>
        public static void ShowB1(UnityAction action, string s)
        {
	        b1.transform.localPosition=new Vector3(0, -141, 0);

			b1.gameObject.SetActive(true);
            b1.Lb.text = s;
            onClickB1 = action;
        }

        public static void ShowB2(UnityAction action, string s)
        {
	        b1.transform.localPosition = new Vector3(156, -141, 0);
			b2.gameObject.SetActive(true);
            b2.Lb.text = s;
            onClickB2 = action;
        }

        public static void CloseB1UI() {
            b1.gameObject.SetActive(false);
            b2.gameObject.SetActive(false);
            GB.LockUI = false;
            //BattleController.ShowAllClider(false);
            Insatnce.gameObject.SetActive(false);

        }
        private static void CloseB1(GameObject arg0)
        {
            b1.gameObject.SetActive(false);
            b2.gameObject.SetActive(false);

            if (onClickB1 != null)
            {
                onClickB1.Invoke();
                onClickB1 = null;
                onClickB2 = null;
            }
            GB.LockUI = false;
	        //BattleController.ShowAllClider(false);
			Insatnce.gameObject.SetActive(false);
        }

        private static void CloseB2(GameObject arg0)
        {
            b1.gameObject.SetActive(false);
            b2.gameObject.SetActive(false);

            if (onClickB2 != null)
            {
                onClickB2.Invoke();
                onClickB1 = null;
                onClickB2 = null;
            }
            GB.LockUI = false;
	        //BattleController.ShowAllClider(false);

			Insatnce.gameObject.SetActive(false);
        }

        protected void Update()
        {
            if (autoCloaseTick > 0f)
            {
                autoCloaseTick -= Time.deltaTime;
                if (autoCloaseTick < 0)
                {
                    GB.LockUI = false;
	                //BattleController.ShowAllClider(false);

					gameObject.SetActive(false);
                }
            }
        }


        // Update is called once per frame



    }
}

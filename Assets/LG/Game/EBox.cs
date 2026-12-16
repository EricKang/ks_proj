using HedgehogTeam.EasyTouch;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

namespace LG
{
    public class EBox : GBehaviour
    {
        public static EBox Insatnce { get; set; }
        private static Text content;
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
        
            content = transform.Find("t").GetComponent<Text>();
            b1 = transform.Find("btns/b1").GetComponent<JButton>();
            b2 = transform.Find("btns/b2").GetComponent<JButton>();

            b1.OnClick = CloseB1;
            b2.OnClick = CloseB2;


            b1.gameObject.SetActive(false);
            b2.gameObject.SetActive(false);
            gameObject.SetActive(false);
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
            b1.gameObject.SetActive(true);
            b1.Lb.text = s;
            onClickB1 = action;
        }

        public static void ShowB2(UnityAction action, string s)
        {
            b2.gameObject.SetActive(true);
            b2.Lb.text = s;
            onClickB2 = action;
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

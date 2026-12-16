using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace LG
{
	public class EventpointBtn : JButton
	{

		private GameObject go_select;
		private GameObject go_notSelect;

		private Text name;
		private Text name2;


        // Use this for initialization
        public void Init()
		{
			go_select = transform.Find("selsect").gameObject;
			go_notSelect = transform.Find("notSelected").gameObject;
            go_select.SetActive(false);
            go_notSelect.SetActive(false);
        }

		public void MakeSelected(bool b)
		{
			go_select.SetActive(b);
			go_notSelect.SetActive(!b);
		}
        public void MakeSelected2(bool b)
        {
            go_notSelect.SetActive(true);
            go_select.SetActive(b);
        }
    }
}

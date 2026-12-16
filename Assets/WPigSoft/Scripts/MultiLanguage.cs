using UnityEngine;
using System.Collections;

namespace WPigSoft
{
	public class MultiLanguage : MonoBehaviour
	{
		private Popopo_text po;
		public SystemLanguage SystemLanguage;
		public bool BesidesThat;
		[Space(10)]
		//public bool AutoStart=false;
		public Messages[] ChangeText;
		// Use this for initialization
		void Start ()
		{
			po = GetComponent<Popopo_text> ();
			if (!BesidesThat) {
				if (Application.systemLanguage == SystemLanguage) {
					po.Messages = ChangeText;
				}
			} else {
				if (Application.systemLanguage != SystemLanguage) {
					po.Messages = ChangeText;
				}
			}
			/*
			if (AutoStart) {
				po.enabled = true;
				po.MessageStart ();
			} else {
				po.enabled = false;
			}
			*/
		}
	}
}
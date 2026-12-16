using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;


public class TextPartial:MonoBehaviour
{
	public string uid;
	public Text tex;

	void Start()
	{
		tex = transform.GetComponent<Text>();

		if (!string.IsNullOrEmpty(uid))
		{           
			//初始化文本
			string id = uid.Trim();
			LuaFramework.Util.CallMethod("Game", "SetUIText", tex, id);
		}


	}
}




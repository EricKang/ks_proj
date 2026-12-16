using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class TestSc : MonoBehaviour
{
	public Image img_sc;

	// Use this for initialization
	void Start ()
	{
		//Texture2D tt= ScreenShootManger.GetScreenTexture();
		//img_sc.sprite = Sprite.Create(tt, new Rect(0, 0, tt.width, tt.height), Vector2.zero);
	}

	void Update()
	{
		if (Input.GetMouseButtonDown(1))
		{
			StartCoroutine(ScreenShootManger.GetScreenTexture(img_sc,null));
		}
	}
}

using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
public class ScreenShootManger : MonoBehaviour
{

	public static IEnumerator GetScreenTexture(Image img,Action finish)
	{
		yield return new WaitForEndOfFrame();
		//需要正确设置好图片保存格式
		Texture2D t = new Texture2D(Screen.width, Screen.height, TextureFormat.RGB24, true);
		//按照设定区域读取像素；注意是以左下角为原点读取
		t.ReadPixels(new Rect(0, 0, Screen.width, Screen.height), 0, 0, false);
		t.Apply();
		img.sprite = Sprite.Create(t, new Rect(0, 0, t.width,t.height), Vector2.zero);

		if(finish!=null)
			finish.Invoke();
		//二进制转换
		//byte[] byt = t.EncodeToPNG();
		//System.IO.File.WriteAllBytes(Application.dataPath + Time.time + ".png", byt);
	}
	public static void TakeScreenTexture(Image img)
	{
		img.sprite = null;

		//需要正确设置好图片保存格式
		Texture2D t = new Texture2D(Screen.width, Screen.height, TextureFormat.RGB24, true);
		//按照设定区域读取像素；注意是以左下角为原点读取
		t.ReadPixels(new Rect(0, 0, Screen.width, Screen.height), 0, 0, false);
		t.Apply();
		img.sprite = Sprite.Create(t, new Rect(0, 0, t.width, t.height), Vector2.zero);
		t = null;
		//二进制转换
		//byte[] byt = t.EncodeToPNG();
		//System.IO.File.WriteAllBytes(Application.dataPath + Time.time + ".png", byt);

	}


}

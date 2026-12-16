using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class HeroSelect : MonoBehaviour
{

	private Material mat;

	// Use this for initialization
	void Awake ()
	{
		mat = transform.GetComponent<Image>().material;
	}



	/// <summary>
	/// 0.没有渐变 1.左右都渐变 2.左边渐变 3.右边渐变
	/// </summary>
	public void SetType(int type)
	{
		if (type == 0)
		{
			mat.SetFloat("_AlphaLX", 0);
			mat.SetFloat("_AlphaRX", 1.0f);
		}

		if (type == 1)
		{
			mat.SetFloat("_AlphaLX", 0.4f);
			mat.SetFloat("_AlphaRX", 0.6f);
		}

		if (type == 2)
		{
			mat.SetFloat("_AlphaLX", 0.4f);
			mat.SetFloat("_AlphaRX", 1);
		}

		if (type == 3)
		{
			mat.SetFloat("_AlphaLX", 0);
			mat.SetFloat("_AlphaRX", 0.6f);
		}
	}

}

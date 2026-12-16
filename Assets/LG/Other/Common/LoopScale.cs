using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class LoopScale : MonoBehaviour
{
	public float sl_length = 0;

	private float sl_length_spd = 0.1f;
	private int sl_length_dir = 0;
	private float sl_length_max =1f;
	private float sl_length_min = 0f;

	public Image sl;

	// Update is called once per frame
	void Update () {
		//变长
		if (sl_length_dir == 0)
		{
			sl_length += sl_length_spd;
			if (sl_length >= sl_length_max)
			{
				sl_length_dir = 1;
				sl_length = sl_length_max;
			}
			sl.fillAmount = sl_length;
		}
		//变短
		if (sl_length_dir == 1)
		{
			sl_length -= sl_length_spd;
			if (sl_length <= sl_length_min)
			{
				sl_length_dir = 0;
				sl_length = sl_length_min;
			}
			sl.fillAmount = sl_length;
		}
	}
}

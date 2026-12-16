using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class LoopScale1 : MonoBehaviour
{
	private float alpha = 0;

    private float alpha_spd = 7;
	private int alpha_dir = 0;
	private float alpha_max = 255;
	private float alpha_min = 100;

	private Image s;
    private void Awake()
    {
        s = GetComponent<Image>();
    }

    // Update is called once per frame
    void Update () {
		//变长
		if (alpha_dir == 0)
		{
            alpha += alpha_spd;
			if (alpha >= alpha_max)
			{
                alpha_dir = 1;
                alpha = alpha_max;
                
            }
		}
		//变短
		if (alpha_dir == 1)
		{
            alpha -= alpha_spd;
			if (alpha <= alpha_min)
			{
                alpha_dir = 0;
                alpha = alpha_min;
            }
		}
        s.color = new Color(54f / 255f, 202f / 255f, 244f / 255f, alpha / 255f);
    }
}

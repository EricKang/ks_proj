using System.Collections;
using System.Collections.Generic;
using DG.Tweening;
using UnityEngine;

public class ShakePsObj : MonoBehaviour
{

	public float shake_time;
	public int shake_dir;
	public float shake_hard;

	void Start()
	{
	}

	// Start is called before the first frame update
	void OnEnable()
    {
		/*
		if(shake_dir==0)
	    {
		    transform.DOShakePosition(shake_time, new Vector3(shake_hard, shake_hard, 0)).SetEase(Ease.Linear);
	    }
		if (shake_dir == 1)
		{
			transform.DOShakePosition(shake_time, new Vector3(0, shake_hard, 0)).SetEase(Ease.Linear);
		}
		if (shake_dir == 2)
		{
			transform.DOShakePosition(shake_time, new Vector3(shake_hard, 0, 0)).SetEase(Ease.Linear);
		}
		*/
	}

}

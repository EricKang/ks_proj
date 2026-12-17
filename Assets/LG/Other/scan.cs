using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using DG.Tweening;

public class scan : MonoBehaviour {
    private GameObject cube;
    private List<GameObject> cubes1;
	private List<GameObject> cubes2;
	public int cubeNum = 20;
    public float cubeLenth = 1;
    public float attenuation = 2f;
    public float onceTime = 0.5f;
    public float delayTime = 0.03f;
    private float rndDelay;

	private List<Tweener> tws;
    
    // Use this for initialization
    public void Init () {
        if(LuaFramework.RuntimeResourceCache.Defer(this,"Init",()=>Init()))return;

        cubes1 = new List<GameObject>();
		cubes2 = new List<GameObject>();
		cube = LuaFramework.RuntimeResourceCache.Load<GameObject>("scan/cube");

		Transform tr1 = transform.Find("scans1");
		Transform tr2 = transform.Find("scans2");

		for (int i = 0; i < cubeNum; i++)
        {

            var go = Instantiate(cube, tr1);
            cubes1.Add(go);
            go.name = i + "";
            go.transform.localPosition = new Vector3(i * 10f, 0, 0);
            go.transform.localScale = new Vector3(1, 0, 1);
        }
		for (int i = 0; i < cubeNum; i++)
		{
			var go = Instantiate(cube, tr2);
			cubes2.Add(go);
			go.name = i + "";
			go.transform.localPosition = new Vector3(i * 10f, 0, 0);
			go.transform.localScale = new Vector3(1, 0, 1);
		}

		tws = new List<Tweener>();


	}

	public void Show(bool b)
	{
		for (int i = 0; i < tws.Count; i++)
		{
			tws[i].Kill();
		}
		tws.Clear();

		if (b)
		{
			for (int i = 0; i < cubeNum; i++)
			{
				cubes1[i].transform.localScale = new Vector3(1, 0, 1);
				cubes2[i].transform.localScale = new Vector3(1, 0, 1);
			}

			Tweener tw = transform.DOScaleZ(1.0f, 0).SetDelay(1.2f).OnComplete(() =>
			{
				endMove();
			});
			tws.Add(tw);
		}

	}

	public void SetWave(int i)
	{
		if (i == 1)
		{
			cubeLenth = 2.75f;
			attenuation = 0.5f;
			onceTime = 0.5f;
			delayTime = 0.035f;
		}
		if (i == 2)
		{
			cubeLenth = 2.75f;
			attenuation = 0.2f;
			onceTime = 0.2f;
			delayTime = 0.035f;
		}
		if (i == 3)
		{
			cubeLenth = 2.75f;
			attenuation = 0.2f;
			onceTime = 0.2f;
			delayTime = 0.015f;
		}
		if (i == 4)
		{
			cubeLenth = 3.25f;
			attenuation = 0.5f;
			onceTime = 0.2f;
			delayTime = 0.01f;
		}
		if (i == 5)
		{
			cubeLenth = 3.25f;
			attenuation = 0.2f;
			onceTime = 0.3f;
			delayTime = 0.01f;
		}
	}

	public void ShowTween(int i,bool isEndmOVE)
	{
		rndDelay = Random.Range(1 * delayTime / 3, 5 * delayTime / 3);
		Tweener tw = cubes1[i].transform.DOScaleY(cubeLenth / (attenuation * i + 1f), onceTime).SetLoops(2, LoopType.Yoyo).SetDelay(rndDelay * i).OnComplete(() => {
			if(isEndmOVE)
				endMove();
		});
		tws.Add(tw);

		tw = cubes2[i].transform.DOScaleY(cubeLenth / (attenuation * i + 1f), onceTime).SetLoops(2, LoopType.Yoyo).SetDelay(rndDelay * i);
		tws.Add(tw);
	}


    void endMove()
    {
        for (int i = 0; i < cubeNum; i++)
        {
			cubes1[i].transform.localScale = new Vector3(1, 0, 1);
			cubes2[i].transform.localScale = new Vector3(1, 0, 1);
			if (i == cubeNum / 2 + 1)
            {

				ShowTween(i,true);
			}
            else
            {
				ShowTween(i, false);
			}

		}

    }


}

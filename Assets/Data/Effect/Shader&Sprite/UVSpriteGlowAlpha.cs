using UnityEngine;
using System.Collections;
using DG.Tweening;

public class UVSpriteGlowAlpha : MonoBehaviour 
{


    public float time1;
    public float time2;
    public float time3;


    void OnEnable() 
	{


        StartCoroutine(GlowColor());
	}

	void OnDisable()
	{
		StopAllCoroutines();
	}

    void OnDestory()
    {
        StopAllCoroutines();
        GetComponent<Renderer>().sharedMaterial.SetColor("_GlowColor", new Color(0,0,0,0));
    }


    void setColor(float a)
    {
        if (Application.isEditor)
        {
            Color tempC = GetComponent<Renderer>().sharedMaterial.GetColor("_GlowColor");
            Color cc = new Color(tempC.r, tempC.g, tempC.b, a);
            GetComponent<Renderer>().sharedMaterial.SetColor("_GlowColor", cc);
        }
        else
        {
            Color tempC = GetComponent<Renderer>().material.GetColor("_GlowColor");
            Color cc = new Color(tempC.r, tempC.g, tempC.b, a);
            GetComponent<Renderer>().material.SetColor("_GlowColor", cc);

        }
    }

	IEnumerator GlowColor()
	{

        float v = 0;
        DOTween.To(() => v, x => v = x, 1.0f, time1).OnUpdate(() =>
        {
            setColor(v);
        });
        yield return new WaitForSeconds(time1);
        yield return new WaitForSeconds(time2);
        DOTween.To(() => v, x => v = x, 0, time3).OnUpdate(() =>
        {
            setColor(v);
        });
        yield return new WaitForSeconds(time3);



        setColor(1.0f);

        yield return null;			
	}
}
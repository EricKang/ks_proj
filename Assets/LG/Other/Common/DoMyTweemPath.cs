using UnityEngine;
using DG.Tweening;
using LG;

public class DoMyTweemPath : MonoBehaviour
{


    public DOTweenPath doPath;


    void OnEnable()
    {
	    GB.LogError("play");
        doPath.DORestart();
        //doPath.DOPlay();
    }

}

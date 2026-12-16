using UnityEngine;
using System.Collections;
using DG.Tweening;

public class DoTweemPosition : MonoBehaviour {

    public float Time;
    public float Delay;
    public Vector3 PosFrom;
    public Vector3 PosTo;
    public float xw;
    public float yh;

    float x_w, y_h;

    // Use this for initialization
    void Start () {
        x_w = Random.Range(-xw, xw);
        y_h = Random.Range(-yh, yh);

        PosFrom = PosFrom + new Vector3(x_w,y_h,0);
        PosTo = PosTo + new Vector3(x_w, y_h, 0);

        Play();
    }
	

    public void Play()
    {
        transform.localPosition = PosFrom;
        StartCoroutine(OnDelay());
    }

    IEnumerator OnDelay()
    {
        yield return new WaitForSeconds(Delay);

        transform.DOLocalMove(PosTo, Time).OnComplete(() =>
        {
            if(gameObject!=null)
                Destroy(gameObject);
        });
    }
}

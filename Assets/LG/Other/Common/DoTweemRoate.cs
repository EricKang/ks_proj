using UnityEngine;
using System.Collections;
using DG.Tweening;

public class DoTweemRoate : MonoBehaviour {

    public float Time;
    public float Delay;
    public Vector3 RoateFrom;
    public Vector3 RoateTo;

	public bool Loop;
    Tweener tw;


    // Use this for initialization
    void Start () {

        //Play();
    }

    void OnEnable()
    {
        Play();
    }
    public void Play()
    {
        if (tw != null)
            tw.Kill();
        transform.localEulerAngles = RoateFrom;
        StartCoroutine(OnDelay());
    }

	void OnDisable()
	{
		if (tw != null)
			tw.Kill();
	}

	IEnumerator OnDelay()
    {
        yield return new WaitForSeconds(Delay);

	    if (Loop)
	    {
			tw=transform.DOLocalRotate(RoateTo, Time).SetLoops(-1,LoopType.Yoyo).OnComplete(() =>
			{
				//Destroy(gameObject);
			});
		}
	    else
	    {
			tw=transform.DOLocalRotate(RoateTo, Time).OnComplete(() =>
			{
				//Destroy(gameObject);
			});
		}



    }
}

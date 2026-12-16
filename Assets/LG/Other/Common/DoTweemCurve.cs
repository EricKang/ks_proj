using UnityEngine;
using System.Collections;
using DG.Tweening;

public class DoTweemCurve : MonoBehaviour {

    public float Time;
    public float Delay;

    /// <summary>
    /// 曲线起点
    /// </summary>
    public Vector3 CurveFrom;
    /// <summary>
    /// 曲线终点
    /// </summary>
    public Vector3 CurveTo;
    /// <summary>
    /// 曲线高度
    /// </summary>
    public float CurveHight;

    /// <summary>
    /// 段数
    /// </summary>
    public float Count_Hight;

    /// <summary>
    /// 最大段数
    /// </summary>
    public float Count_Max;

    void OnEnable()
    {
        Play();
    }
    public void Play()
    {
        transform.localPosition = CurveFrom;
        StartCoroutine(OnDelay());
    }

    IEnumerator OnDelay()
    {
        yield return new WaitForSeconds(Delay);

        Vector3[] path = new Vector3[3];
        path[0] = CurveFrom;
        path[1] = (CurveFrom+ CurveTo)/ Count_Max * Count_Hight + new Vector3(0, CurveHight, 0);
        path[2] = CurveTo;

        transform.DOLocalPath(path, Time, PathType.CatmullRom);

    }
}

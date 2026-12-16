using DG.Tweening;
using UnityEngine;

public class DotweenTool : MonoBehaviour
{
    public float Delay = 0f;
    public float StartAngel = 0f;
    public float Angel = 30f;
    public float Dur = 10;
    public DG.Tweening.LoopType Type = DG.Tweening.LoopType.Restart;
    public RotateMode Mode = RotateMode.Fast;
    private Tweener tweener;
    protected void OnEnable()
    {
        transform.localEulerAngles = new Vector3(0, 0, StartAngel);
		tweener = transform.DOLocalRotate(new Vector3(0, 0, Angel), Dur, Mode)

            .SetDelay(Delay)
            .SetLoops(-1, Type);
    }

    protected void OnDisable()
    {
        if (tweener != null)
        {
            tweener.Kill();
        }
    }


}


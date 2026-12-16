using UnityEngine;
using DG.Tweening;
using System.Collections.Generic;
using LG;

public class DragLineManager : MonoBehaviour
{

    public GameObject go_arrow;
    public Transform tr_root;

    private GameObject obj;
    private Vector3 initPoint;
    private Vector3 realPoint;
    private float dot;
    private float delta;
    private float alpha;
    private int duanshuNew;
    private int duanshuOld;
    private float incLenth;
    private float r;
    private float Sita;

    public float unitLenth;


    List<Tweener> tws;
    Vector3 oldPos = new Vector3(0, 0, 0);

    public static DragLineManager Insatnce { get; set; }

    private void Awake()
    {
        Insatnce = this;
        Init();
    }

    public void Init()
    {
        tws = new List<Tweener>();
        r = 1f;
        unitLenth = 0.8f;
        Sita = 60;
    }

    /// <summary>
    /// 开始拖拽
    /// </summary>
    /// <param name="sPos"></param>
    public void StartDrag(Vector3 sPos)
    {
        duanshuNew = 0;
        initPoint = sPos;
	    GB.LogError("初始位置：" + initPoint);
    }

    /// <summary>
    /// 松手处理
    /// </summary>
    public void EndDrag()
    {
        for (int i = 0; i < tws.Count; i++)
        {
            tws[i].Kill();
        }
        tws.Clear();

        for (int i = 0; i < tr_root.childCount; i++)
        {
            Destroy(tr_root.GetChild(i).gameObject);
        }
        duanshuOld = 0;
    }

    /// <summary>
    /// 更新拖拽
    /// </summary>
    public void UpdateDrag(Vector3 uPos)
    {
        if (oldPos == uPos)
        {
            return;
        }
        oldPos = uPos;


        realPoint = uPos;
        float lenth = Mathf.Pow((Mathf.Pow((realPoint.x - initPoint.x), 2) + Mathf.Pow((realPoint.y - initPoint.y), 2)), 0.5f);
        Sita = 6 * (realPoint.x - initPoint.x) + 0.1f;
        r = lenth / (2 * Mathf.Sin(Sita * Mathf.PI / 360));
        duanshuNew = (int)((2 * Mathf.PI * r * Sita / 360) / unitLenth);
        dot = Mathf.Atan2((realPoint.y - initPoint.y), (realPoint.x - initPoint.x)) * 180 / Mathf.PI;
        delta = (180 - Sita) / 2 - dot;

        if (tr_root.childCount == 0)
        {
            obj = Instantiate(go_arrow, tr_root);
            obj.SetActive(true);
            obj.transform.position = uPos;
        }
        if (duanshuNew != duanshuOld)
        {
            if (duanshuNew > duanshuOld)
            {
                for (int i = 1; i <= (duanshuNew - duanshuOld); i++)
                {
                    obj = Instantiate(go_arrow, tr_root);
                    obj.SetActive(true);
                }
            }
            if (duanshuNew < duanshuOld)
            {
                for (int i = 0; i < (duanshuOld - duanshuNew); i++)
                {
                    Destroy(tr_root.GetChild(tr_root.childCount - 1 - i).gameObject);
                }
            }
        }

        //更新位置
        if (duanshuNew != 0)
        {
            for(int i=0;i<tws.Count;i++)
            {
                tws[i].Kill();
            }
            tws.Clear();

            for (int i = 0; i < tr_root.childCount; i++)
            {
                var realdot = (Sita / duanshuNew) * i;
                alpha = ((180 - realdot) / 2) - delta;
                var qiejiao = ((180 - 2 * realdot) / 2) - delta;
                incLenth = Mathf.Sin(realdot * Mathf.PI / 360) * r * 2;
                Transform tr_item = tr_root.GetChild(i);
                tr_item.rotation = Quaternion.Euler(0, 0, qiejiao);
                tr_item.position = new Vector3(initPoint.x + incLenth * Mathf.Cos(alpha * Mathf.PI / 180), initPoint.y + incLenth * Mathf.Sin(alpha * Mathf.PI / 180), 0);

                //当他们动起来
                if(i< tr_root.childCount-1)
                {
                    Transform tr_itemAim = tr_root.GetChild(i + 1);
                    Tweener tw = tr_item.DOMove(tr_itemAim.position, 0.4f).SetLoops(-1);
                    Tweener tw2 = tr_item.DORotate(tr_itemAim.eulerAngles, 0.4f).SetLoops(-1);
                    tws.Add(tw);
                    tws.Add(tw2);
                }

            }
        }
        // Debug.LogError("实时位置："+ realPoint);
        //Debug.LogError("实时长度：" + duanshuNew);

        duanshuOld = (int)((2 * Mathf.PI * r * Sita / 360) / unitLenth); ;
        
    }



    // Update is called once per frame
    void Update()
    {
        //点击按下
        if (Input.GetMouseButtonDown(0))
        {
            Ray ray = Camera.main.ScreenPointToRay(Input.mousePosition);//从摄像机发出到点击坐标的射线
            RaycastHit hitInfo;
            if (Physics.Raycast(ray, out hitInfo))
            {
                StartDrag(hitInfo.point);
            }
        }

        //松手销毁
        if (Input.GetMouseButtonUp(0))
        {
            EndDrag();
        }
        
        //按住拖拽
        if (Input.GetMouseButton(0))
        {
            Ray ray = Camera.main.ScreenPointToRay(Input.mousePosition);//从摄像机发出到点击坐标的射线
            RaycastHit hitInfo;
            if (Physics.Raycast(ray, out hitInfo))
            {
                UpdateDrag(hitInfo.point);
            }
        }
    }
}
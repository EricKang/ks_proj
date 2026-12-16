using UnityEngine;
using System.Collections;
using DG.Tweening;
using System.Collections.Generic;
using UnityEngine.UI;
public class DragLineManagerUgui : MonoBehaviour
{
    public bool NeedTween = false;

    //箭头物体
    public GameObject go_arrow;

    public List<Sprite> arrows;
    
    //箭头根目录
    public Transform tr_root;



    public List<GameObject> go_arrowList;
    public List<GameObject> go_arrowShowList;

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
    private int arrowType;

    public float unitLenth;

    public Color32 lineColor;
    private Sprite arrowSprite;


    List<Tweener> tws;
    Vector3 oldPos = new Vector3(0, 0, 0);

    public static DragLineManagerUgui Insatnce { get; set; }


    private void Awake()
    {
        Insatnce = this;
        Init();
    }

    public void Init()
    {
        go_arrowList = new List<GameObject>();
        go_arrowShowList = new List<GameObject>();

        tws = new List<Tweener>();
        r = 1f;
        unitLenth = 0.7f;
        Sita = 60;
        arrowType = 0;
    }


    /// <summary>
    /// 获得箭头
    /// </summary>
    public GameObject GetArrow()
    {
        for(int i=0;i< go_arrowList.Count;i++)
        {
            if(!go_arrowList[i].activeSelf)
            {
                go_arrowList[i].SetActive(true);
                go_arrowShowList.Add(go_arrowList[i]);
                go_arrowList[i].GetComponent<Image>().sprite = arrowSprite;
                return go_arrowList[i];
            }
        }

        GameObject gobj = Instantiate(go_arrow, tr_root);
        gobj.GetComponent<Image>().sprite = arrowSprite;
		gobj.SetActive(true);
        go_arrowList.Add(gobj);
        go_arrowShowList.Add(gobj);
        return gobj;
    }

    public static void StaticStartDrag(Vector3 sPos,int color = 0){
        Insatnce.StartDrag(sPos, color);
    }

    /// <summary>
    /// 开始拖拽
    /// </summary>
    /// <param name="sPos"></param>
    public void StartDrag(Vector3 sPos,int color=0)
    {
		// //黄色
	    // if (color == 0)
	    // {
		//     lineColor=new Color32(255,243,71,255);
		// }
		// //绿色
		// if (color == 1)
		// {
		// 	lineColor = new Color32(114, 255, 71, 255);
		// }
		// //红色
		// if (color == 2)
		// {
		// 	lineColor = new Color32(255, 72, 110, 255);
		// }
        arrowType = color;
        arrowSprite = arrows[color - 1];

		duanshuNew = 0;
        initPoint = sPos;

        for (int i = 0; i < tws.Count; i++)
        {
            tws[i].Kill();
        }
        tws.Clear();

        for (int i = 0; i < go_arrowShowList.Count; i++)
        {
            go_arrowShowList[i].SetActive(false);
        }
        go_arrowShowList.Clear();
    }

    /// <summary>
    /// 松手处理
    /// </summary>

    public static void StaticEndDrag(){
        Insatnce.EndDrag();
    }
    public void EndDrag()
    {

        for (int i = 0; i < tws.Count; i++)
        {
            tws[i].Kill();
        }
        tws.Clear();

        for (int i = 0; i < go_arrowShowList.Count; i++)
        {
            go_arrowShowList[i].SetActive(false);
        }
        go_arrowShowList.Clear();

        duanshuOld = 0;
    }

    /// <summary>
    /// 更新拖拽
    /// </summary>
    public static void StaticUpdateDrag(Vector3 uPos){
        Insatnce.UpdateDrag(uPos);
    }
    public void UpdateDrag(Vector3 uPos)
    {

        if (oldPos == uPos)
        {
            return;
        }
        oldPos = uPos;


        realPoint = uPos;
        float lenth = Mathf.Pow((Mathf.Pow((realPoint.x - initPoint.x), 2) + 
            Mathf.Pow((realPoint.y - initPoint.y), 2)), 0.5f);
        Sita = 6 * (realPoint.x - initPoint.x) + 0.1f;
        r = lenth / (2 * Mathf.Sin(Sita * Mathf.PI / 360));
        duanshuNew = (int)((2 * Mathf.PI * r * Sita / 360) / unitLenth);
        dot = Mathf.Atan2((realPoint.y - initPoint.y), (realPoint.x - initPoint.x)) * 180 / Mathf.PI;
        delta = (180 - Sita) / 2 - dot;

        if (go_arrowShowList.Count == 0)
        {
            obj = GetArrow();
            obj.transform.position = uPos;
        }
        if (duanshuNew != duanshuOld)
        {
            if (duanshuNew > duanshuOld)
            {
                for (int i = 1; i <= (duanshuNew - duanshuOld); i++)
                {
                    obj = GetArrow();
                }
            }
            if (duanshuNew < duanshuOld)
            {

                for (int i = 0; i < tws.Count; i++)
                {
                    tws[i].Kill();
                }
                tws.Clear();

                for (int i = 0; i < (duanshuOld - duanshuNew); i++)
                {

                    go_arrowShowList[go_arrowShowList.Count - 1].SetActive(false);
                    go_arrowShowList.RemoveAt(go_arrowShowList.Count - 1 );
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

            for (int i = 0; i < go_arrowShowList.Count; i++)
            {
                var realdot = (Sita / duanshuNew) * i;
                alpha = ((180 - realdot) / 2) - delta;
                var qiejiao = ((180 - 2 * realdot) / 2) - delta;
                incLenth = Mathf.Sin(realdot * Mathf.PI / 360) * r * 2;
                Transform tr_item = go_arrowShowList[i].transform;
                tr_item.rotation = Quaternion.Euler(0, 0, qiejiao);
                tr_item.position = new Vector3(initPoint.x + incLenth * 
                    Mathf.Cos(alpha * Mathf.PI / 180), 
                    initPoint.y + incLenth * Mathf.Sin(alpha * Mathf.PI / 180), 0);


                if(NeedTween)
                {
                    //当他们动起来
                    if (i < go_arrowShowList.Count - 1)
                    {
                        Transform tr_itemAim = go_arrowShowList[i + 1].transform; ;
                        Tweener tw = tr_item.DOMove(tr_itemAim.position, 0.4f).SetLoops(-1);
                        Tweener tw2 = tr_item.DORotate(tr_itemAim.eulerAngles, 0.4f).SetLoops(-1);
                        tws.Add(tw);
                        tws.Add(tw2);
                    }
                }


            }
        }

        duanshuOld = (int)((2 * Mathf.PI * r * Sita / 360) / unitLenth); ;
        
    }
}
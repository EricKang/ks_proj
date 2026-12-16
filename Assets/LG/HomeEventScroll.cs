using UnityEngine;
using System.Collections;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using System.Collections.Generic;
using System;
using DG.Tweening;
using LG;

public class HomeEventScroll : MonoBehaviour, IBeginDragHandler, IEndDragHandler,IDragHandler
{
    private bool isDrag;
    private Vector3 touchdown;
    private float movepos;

    private Transform LoopShow;
    private Vector3 LoopShownew;
    private Vector3 LoopShowold;
    private List<Vector3> listItem;
    private float Timer = 0;

    void Awake()
    {
        LoopShow = transform.Find("Mask/List");
        LoopShow.localPosition = new Vector3(-343, 0, 0);
        LoopShowold = new Vector3(-343, 0, 0);
		listItem = new List<Vector3>();
        setItemList();
	}
    private PointerEventData ed;
    public void CantMoveLoop(GameObject go)
    {
        isDrag = true;
        ed = null;
    }

    bool isMoving = false;

    public void OnBeginDrag(PointerEventData eventData)
    {
        Timer = 0;
        movepos = LoopShowold.x - Input.mousePosition.x;
        if (isDrag)
        {
            return;
        }
        isDrag = true;
    }

    public void OnDrag(PointerEventData eventData)
    {
        var p = LoopShow.localPosition;
        p.x = Input.mousePosition.x + movepos;
        LoopShow.localPosition = p;
        LoopShownew = LoopShow.localPosition;
    }

    public void OnEndDrag(PointerEventData eventData)
    {
        if (!isDrag)
        {
            LoopShow.transform.DOLocalMove(LoopShowold, 0.1f, false).OnComplete(() => {
                isDrag = false;
            });
            return;
        }
        //LoopShownew = LoopShow.localPosition;

        if (Vector3.Distance(LoopShownew, LoopShowold) < 50)
        {
            LoopShow.transform.DOLocalMove(LoopShowold, 0.1f, false).OnComplete(()=> {
                isDrag = false;
            });
        }
        else
        {
            //==>>
            if (LoopShownew.x < LoopShowold.x)
            {
                LoopShow.transform.DOLocalMove(new Vector3(-686, 0, 0), 0.1f, false).OnComplete(() =>
                {
                    BtnRightGo();
                    isDrag = false;
                });
            }
            //<<==
            else if (LoopShownew.x > LoopShowold.x)
            {
                LoopShow.transform.DOLocalMove(new Vector3(0, 0, 0), 0.1f, false).OnComplete(() =>
                {
                    BtnLeftGo();
                    isDrag = false;
                });
            }
        }
    }

    private void Update()
    {
        if (true)
        {
            Timer += Time.deltaTime;
            if (Timer >= 4)
            {
                isDrag = true;

                LoopShow.transform.DOLocalMove(LoopShowold - new Vector3(343, 0, 0), 0.3f, false).OnComplete(() =>
                {
                    BtnRightGo();
                    isDrag = false;
                });

                Timer = 0;
            }
        }
        //HomeController.Instance.SetEventPoint(int.Parse(LoopShow.GetChild(1).name));
    }

    public void BtnLeftGo()
    {
        LoopShow.GetChild(listItem.Count-1).SetAsFirstSibling();
        LoopShow.localPosition = LoopShowold;
    }

    public void BtnRightGo()
    {
        LoopShow.GetChild(0).SetAsLastSibling();
        LoopShow.localPosition = LoopShowold;
    }

    public void clearItemlist()
    {
        listItem.Clear();
    }

    public void setItemList()
    {
        for (int i = 0; i < LoopShow.childCount; i++)
		{
			listItem.Add(LoopShow.GetChild(i).localPosition);
		}
    }
}
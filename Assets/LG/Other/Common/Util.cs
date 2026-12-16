//using System;
//using System.Collections.Generic;
//using System.Linq;
//using System.Text;
//using System.Text.RegularExpressions;
//using DG.Tweening;
//using UnityEngine;
//using UnityEngine.Events;
//using UnityEngine.EventSystems;
//using UnityEngine.UI;
//using Random = UnityEngine.Random;
//
//public static class Util
//{
//    public static void AddListener(this EventTrigger trigger, EventTriggerType type,
//        UnityAction<PointerEventData> action, bool clear = true)
//    {
//        if (action == null) return;
//        var entry = new EventTrigger.Entry { eventID = type };
//        entry.callback.AddListener(arg0 =>
//        {
//            action.Invoke((PointerEventData)arg0);
//        });
//        //if (trigger.triggers!= null)trigger.triggers.Clear();
//        if (clear) trigger.triggers.Clear();
//        trigger.triggers.Add(entry);
//    }
//
//
//    public static void AddScaleClick(this EventTrigger trigger,
//        UnityAction<PointerEventData> action)
//    {
//        trigger.AddListener(EventTriggerType.PointerClick, ed =>
//        {
//            trigger.transform.DOScale(new Vector3(.9f, .9f, .9f), 0.1f)
//                .SetLoops(2, DG.Tweening.LoopType.Yoyo)
//                .OnComplete(
//                    () =>
//                    {
//                        action.Invoke(ed);
//                    });
//
//        });
//    }
//
//
//
//
//}
//
//

//此脚本用于运行时，重置播放动画和特效，支持加了延迟脚本的特效;支持对目标旋转角度便于观看;自动重复播放；
using UnityEngine;
using System.Collections;
using System.Collections.Generic;
public class FXplay_control : MonoBehaviour {

    public GameObject taget;
    public float replaytime = 3f;
    public bool isloop = false;

    float rotate1=0f;
    GUIStyle style1;
    float temptime = 0f;

    void Start()
    {
        style1 = new GUIStyle();
        style1.normal.textColor = Color.white;
        style1.fontSize = 18;
    }



    void Replay()
    {
        if (taget != null)
        {
            taget.SetActive(false);
            taget.SetActive(true);

            Delay[] delays = taget.GetComponentsInChildren<Delay>();//获取所有延迟脚本，重置延迟;              
            for (int i = 0; i < delays.Length; i++)
            {
                delays[i].Invoke("Start", 0f);
            }

        }

    }
    void Update()
    {
        if (isloop)
        {
            if (temptime < replaytime)
            {
                temptime += Time.deltaTime;
            }
            else
            {
                temptime = 0f;
                Replay();
            }
        }
    }

    void OnGUI()
    {
     
       //点击重播按钮做以下动作;
        if (GUI.Button(new Rect(5,Screen.height-55,100,50),"重播一次"))
        {
            isloop = false;
            Replay();
        }

        //自动重播开关;
        isloop = GUI.Toggle(new Rect(140, Screen.height - 40, 120, 30), isloop, "");
      

        //自动重播标签;
        GUI.Label(new Rect(160, Screen.height - 40, 100, 30), "自动重播"+replaytime+"秒",style1);
        //播放进度条：
        GUI.HorizontalSlider(new Rect(140, Screen.height - 15, 120, 50), temptime, 0f, replaytime);
  
        //滑动条控制目标旋转，便于观察：
        rotate1= GUI.HorizontalSlider(new Rect(300, Screen.height - 15, 200, 50), rotate1, 0f, 360f);
        if (!Mathf.Approximately(taget.transform.rotation.y,rotate1))
        {
           taget.transform.rotation = Quaternion.Euler(0f,rotate1,0f);
        }

        GUI.Label(new Rect(300, Screen.height - 40, 200, 50), "目标旋转：" + (int)rotate1, style1);
    }


}

using System;
using System.Collections;
using System.Collections.Generic;
using LuaFramework;
using UnityEngine;
using UnityEngine.SceneManagement;

public class DoNotDestroy : MonoBehaviour
{


    private void Awake()
    {
		DontDestroyOnLoad(this.gameObject);

    }
    TimeSpan ts;
    // Use this for initialization
    void Start ()
    {



    }
	
	// Update is called once per frame
	void Update () {
        
    }

    private void OnGUI()
    {


        //神秘防止闪退代码， 
        Color c = GUI.color;
        GUI.color = Color.black;
        GUI.Label(new Rect(0, 0, 25, 25), ".");
        //GUI.color = Color.black;
        //GUI.Label(new Rect(100,100,250,250),"tryTimes:"+tryTimes + " ");
        GUI.color = c;

        if (Input.anyKeyDown)
        {
            Event e = Event.current;
            if (e.isKey)
            {
                if ("Minus".Equals(e.keyCode.ToString()))
                {
                    Time.timeScale = Time.timeScale - 1.0f;
                    //Equals
                    Debug.Log("Time.timeScale：" + Time.timeScale);
                }
                if ("Equals".Equals(e.keyCode.ToString()))
                {
                    Time.timeScale = Time.timeScale + 1.0f;
                    //Equals
                    Debug.Log("Time.timeScale：" + Time.timeScale);
                }
                if ("Backspace".Equals(e.keyCode.ToString()))
                {
                    Time.timeScale = 1.0f;
                    Debug.Log("Time.timeScale：" + Time.timeScale);

                }


                    
                //Equals
                // Debug.Log("Time.timeScale：" + Time.timeScale);
            }
        }
    }
}

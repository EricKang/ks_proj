using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class LocalNotificationDelegate : MonoBehaviour
{
    public static LocalNotificationDelegate _Instance;


    public static LocalNotificationDelegate Instance
    {
        get
        {
            if (_Instance == null) {
                GameObject go = new GameObject();
                _Instance = go.AddComponent<LocalNotificationDelegate>();
            }
            return _Instance;
        }
    }

    void Awake()
    {
        //LocalNotification.ClearNotifications();
        DontDestroyOnLoad(gameObject);
    }


    public void SendNotification(TimeSpan delay, string title, string message, Color32 bgColor, bool sound = true, bool vibrate = true, bool lights = true, string bigIcon = "", String soundName = null, string channel = "default", params LocalNotification.Action[] actions) {
        LocalNotification.SendNotification(
            delay,title,message,bgColor,sound,vibrate,lights,bigIcon,soundName,channel, actions
        );
    }

    public int SendRepeatingNotification(TimeSpan delay, TimeSpan timeout, string title, string message, Color32 bgColor, bool sound = true, bool vibrate = true, bool lights = true, string bigIcon = "", String soundName = null, string channel = "default", params LocalNotification.Action[] actions)
    {
        //return 0;
        return LocalNotification.SendRepeatingNotification(delay, timeout, title, message, bgColor, sound, vibrate, lights, bigIcon, soundName, channel, actions);
    }



}

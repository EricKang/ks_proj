using System;
using System.IO;
using System.Xml;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using System.Text.RegularExpressions;
using UnityEngine;
using UnityEditor;
using UnityEditor.Callbacks;
#if UNITY_IOS
using UnityEditor.iOS.Xcode;
#endif

public class AOPEditor
{
	
    [MenuItem("AOPEditor/SetAOP")]
    public static void SetAOP()
    {
		PlayerSettings.aotOptions = "nrgctx-trampolines=4096,nimt-trampolines=1024,ntrampolines=4096";
        EditorUtility.DisplayDialog("[AOPEditor]", "SetAOP OK", "OK");
    }


    [MenuItem("Tools/检测Prefab对齐")]
    public static void CheckTextFont()
    {
        string[] allPath = AssetDatabase.FindAssets("t:Prefab", new string[] { "Assets/LuaFramework/Prefabs" });
        for (int i = 0; i < allPath.Length; i++)
        {
            string path = AssetDatabase.GUIDToAssetPath(allPath[i]);
            var obj = AssetDatabase.LoadAssetAtPath(path, typeof(GameObject)) as GameObject;
            if (obj != null)
            {
                /*
                var texts = obj.GetComponentsInChildren<Text>();
                foreach (var text in texts)
                {
                    if (text.font.name == "RADIO" || text.font.name == "eurostile" || text.font.name == "Arial")
                    {
                        Debug.Log("预制体：[" + obj.name + "] 的组件 [" + text.name + "] 有误");
                        //                        break;
                    }
                }*/
                var rcts = obj.GetComponentsInChildren<RectTransform>();
                if (rcts.Length > 0) {
                    foreach (RectTransform rct in rcts)
                    {
                        if (rct.offsetMin.x == 0 || rct.offsetMin.y == 0)
                        {
                            UnityEngine.Debug.Log("预制体：[" + obj.name + "] 的组件 [" + rct.name + "] 有误");
                        }
                    }
                }
                
            }
        }
    } 
}

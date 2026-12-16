
using UnityEngine;
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEditor;
using System.Reflection;

namespace LG
{
    public class AccountMgrWindow : EditorWindow
    {
        [MenuItem("Tools/帐号管理")]
        public static void Init()
        {
            var window = (AccountMgrWindow) GetWindow(typeof(AccountMgrWindow));
            window.Show();
        }

        protected void Awake()
        {
#if UNITY_5_0
            title = "帐号管理";
#else
            titleContent = new GUIContent("帐号管理");
#endif
            name = "帐号管理";
            autoRepaintOnSceneChange = true;

//            List<Type> types = FindDerivedClasses.GetAllDerivedClasses(typeof(SplineTool));
//            tools = new SplineTool[types.Count];
//            int count = 0;
//            foreach (Type t in types)
//            {
//                tools[count] = (SplineTool) Activator.CreateInstance(t);
//                count++;
//            }
//            if (toolIndex >= 0 && toolIndex < tools.Length) tools[toolIndex].Open(this);
        }

        protected void OnDestroy()
        {
            //if (toolIndex >= 0 && toolIndex < tools.Length) tools[toolIndex].Close();
        }

       protected  void OnGUI()
        {
            //if (tools == null) Awake();
//            GUI.color = new Color(0f, 0f, 0f, 0.15f);
//            GUI.DrawTexture(new Rect(0, 0, menuWidth, position.height), SplineEditorGUI.white, ScaleMode.StretchToFill);
//            GUI.color = Color.white;
//            GUILayout.BeginHorizontal();
//            GUILayout.BeginScrollView(scroll, GUILayout.Width(menuWidth), GUILayout.Height(position.height - 10));
//            if (tools == null) Init();
//            for (int i = 0; i < tools.Length; i++)
//            {
//                if (SplineEditorGUI.EditorLayoutSelectableButton(new GUIContent(tools[i].GetName()), true,
//                    toolIndex == i))
//                {
//                    if (toolIndex >= 0 && toolIndex < tools.Length) tools[toolIndex].Close();
//                    toolIndex = i;
//                    if (toolIndex < tools.Length) tools[toolIndex].Open(this);
//                }
//            }
//            GUILayout.EndScrollView();
//
//
//            if (toolIndex >= 0 && toolIndex < tools.Length)
//            {
//                GUILayout.BeginVertical();
//                tools[toolIndex].Draw(new Rect(menuWidth, 0, position.width - menuWidth - 5f, position.height - 10));
//                GUILayout.EndVertical();
//            }
//            GUILayout.EndHorizontal();
        }

    }
}
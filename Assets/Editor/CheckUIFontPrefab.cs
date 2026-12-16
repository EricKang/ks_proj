using System.Collections;
using System.Collections.Generic;
using UnityEditor;
using UnityEngine;
using UnityEngine.UI;

public class CheckUIFontPrefab
{
	[MenuItem("Tools/检查UI字体")]
	public static void CheckTextFont()
	{

		Font oldFont= (AssetDatabase.LoadAssetAtPath("Assets/OldFont/Font.prefab", typeof(GameObject)) as GameObject).GetComponent<Text>().font;
		Debug.LogError(oldFont.fontNames[0]);

		string[] allPath = AssetDatabase.FindAssets("t:Prefab", new string[] { "Assets/LuaFramework/Prefabs" });
		for (int i = 0; i < allPath.Length; i++)
		{
			string path = AssetDatabase.GUIDToAssetPath(allPath[i]);
			var obj = AssetDatabase.LoadAssetAtPath(path, typeof(GameObject)) as GameObject;
			if (obj != null)
			{
				bool isNeedLoad = false;
				var texts2 = obj.GetComponentsInChildren<Text>(true);
				foreach (var text in texts2)
				{
					if (text.font == oldFont)
					{
						Debug.Log("预制体：[" + obj.name + "] 的组件 [" + text.name + "] 需要修改字体");
					}
				}

			}
		}

		Debug.LogError("执行完毕！");
	}
}
